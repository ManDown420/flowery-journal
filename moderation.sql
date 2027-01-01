-- Stash Journal v1.0: moderators, reports, hidden posts, activity log, staff list
-- Paste into Supabase > SQL Editor (clear out anything already there first), then press Run.
-- The last line makes you the first admin: put your sign-in email there before running.

-- ---------- roles
alter table public.profiles add column if not exists role text not null default 'staff';
alter table public.profiles drop constraint if exists profiles_role_check;
alter table public.profiles add constraint profiles_role_check check (role in ('staff', 'moderator', 'admin'));

create or replace function public.my_role() returns text language sql stable security definer set search_path = public as $$
  select coalesce((select role from public.profiles where id = auth.uid()), 'staff') $$;
create or replace function public.my_store() returns text language sql stable security definer set search_path = public as $$
  select store from public.profiles where id = auth.uid() $$;
-- admins moderate every store; moderators only their own
create or replace function public.can_moderate(s text) returns boolean language sql stable security definer set search_path = public as $$
  select public.my_role() = 'admin' or (public.my_role() = 'moderator' and s is not distinct from public.my_store()) $$;

-- nobody can raise their own role; only an admin can change roles
create or replace function public.profiles_guard() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then return new; end if;   -- changes made here in the SQL Editor
  if tg_op = 'INSERT' then
    if public.my_role() <> 'admin' then new.role := 'staff'; end if;
  elsif new.role is distinct from old.role and public.my_role() <> 'admin' then
    new.role := old.role;
  end if;
  return new;
end $$;
drop trigger if exists profiles_guard on public.profiles;
create trigger profiles_guard before insert or update on public.profiles for each row execute function public.profiles_guard();

-- ---------- hidden posts
alter table public.feed add column if not exists hidden boolean not null default false;
alter table public.feed add column if not exists hidden_reason text;
alter table public.feed add column if not exists hidden_by uuid;
alter table public.feed add column if not exists hidden_at timestamptz;

-- authors can't un-hide their own posts; only moderators change these fields
create or replace function public.feed_guard() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then return new; end if;
  if tg_op = 'INSERT' then
    if not public.can_moderate(new.store) then new.hidden := false; new.hidden_reason := null; new.hidden_by := null; new.hidden_at := null; end if;
  elsif not public.can_moderate(old.store) then
    new.hidden := old.hidden; new.hidden_reason := old.hidden_reason; new.hidden_by := old.hidden_by; new.hidden_at := old.hidden_at;
  end if;
  return new;
end $$;
drop trigger if exists feed_guard on public.feed;
create trigger feed_guard before insert or update on public.feed for each row execute function public.feed_guard();

-- hidden posts are seen only by their author and by moderators of that store
drop policy if exists "feed read" on public.feed;
create policy "feed read" on public.feed for select to authenticated
  using (not hidden or user_id = auth.uid() or public.can_moderate(store));

-- ---------- reports
create table if not exists public.reports (
  id bigserial primary key,
  post_id text not null,
  post_author uuid not null,
  store text,
  reporter uuid not null default auth.uid() references auth.users on delete cascade,
  reason text not null,
  note text,
  status text not null default 'open' check (status in ('open', 'dismissed', 'actioned')),
  created_at timestamptz not null default now(),
  resolved_by uuid,
  resolved_at timestamptz
);
create unique index if not exists reports_once on public.reports (post_id, post_author, reporter);
create index if not exists reports_open on public.reports (status, store);
alter table public.reports enable row level security;
grant select, insert on public.reports to authenticated;
grant usage, select on sequence public.reports_id_seq to authenticated;
drop policy if exists "reports insert own" on public.reports;
create policy "reports insert own" on public.reports for insert to authenticated with check (reporter = auth.uid() and status = 'open');
drop policy if exists "reports read" on public.reports;
create policy "reports read" on public.reports for select to authenticated using (reporter = auth.uid() or public.can_moderate(store));

-- ---------- activity log (written only by the functions below)
create table if not exists public.mod_log (
  id bigserial primary key,
  at timestamptz not null default now(),
  actor uuid,
  action text not null,
  post_id text,
  post_author uuid,
  store text,
  target_user uuid,
  reporters uuid[],
  report_reasons text,
  detail text
);
create index if not exists mod_log_at on public.mod_log (at desc);
alter table public.mod_log enable row level security;
grant select on public.mod_log to authenticated;
drop policy if exists "log read" on public.mod_log;
create policy "log read" on public.mod_log for select to authenticated using (public.can_moderate(store));

-- ---------- moderator actions
create or replace function public.mod_hide(p_id text, p_author uuid, p_hide boolean, p_reason text default null)
returns void language plpgsql security definer set search_path = public as $$
declare s text; t text; rep uuid[]; why text;
begin
  select store, data->>'product' into s, t from public.feed where id = p_id and user_id = p_author;
  if not found then raise exception 'Post not found'; end if;
  if not public.can_moderate(s) then raise exception 'Not allowed'; end if;
  select array_agg(distinct reporter), string_agg(distinct reason, ', ') into rep, why
    from public.reports where post_id = p_id and post_author = p_author and status = 'open';
  update public.feed set hidden = p_hide, hidden_reason = case when p_hide then p_reason end,
    hidden_by = case when p_hide then auth.uid() end, hidden_at = case when p_hide then now() end
    where id = p_id and user_id = p_author;
  update public.reports set status = 'actioned', resolved_by = auth.uid(), resolved_at = now()
    where post_id = p_id and post_author = p_author and status = 'open' and p_hide;
  insert into public.mod_log (actor, action, post_id, post_author, store, reporters, report_reasons, detail)
    values (auth.uid(), case when p_hide then 'hide' else 'restore' end, p_id, p_author, s, case when p_hide then rep end, case when p_hide then why end, coalesce(t, '') || case when p_hide and p_reason is not null then ' — ' || p_reason else '' end);
end $$;

create or replace function public.mod_remove(p_id text, p_author uuid, p_reason text default null)
returns void language plpgsql security definer set search_path = public as $$
declare s text; t text; rep uuid[]; why text;
begin
  select store, data->>'product' into s, t from public.feed where id = p_id and user_id = p_author;
  if not found then raise exception 'Post not found'; end if;
  if not public.can_moderate(s) then raise exception 'Not allowed'; end if;
  select array_agg(distinct reporter), string_agg(distinct reason, ', ') into rep, why
    from public.reports where post_id = p_id and post_author = p_author and status = 'open';
  delete from public.feed where id = p_id and user_id = p_author;
  -- keep the author's private journal entry, but stop it from being shared again
  update public.entries set data = data || '{"shared": false, "pick": false}'::jsonb where id = p_id and user_id = p_author;
  update public.reports set status = 'actioned', resolved_by = auth.uid(), resolved_at = now()
    where post_id = p_id and post_author = p_author and status = 'open';
  insert into public.mod_log (actor, action, post_id, post_author, store, reporters, report_reasons, detail)
    values (auth.uid(), 'remove', p_id, p_author, s, rep, why, coalesce(t, '') || case when p_reason is not null then ' — ' || p_reason else '' end);
end $$;

create or replace function public.mod_dismiss(p_id text, p_author uuid)
returns void language plpgsql security definer set search_path = public as $$
declare s text; t text; rep uuid[]; why text;
begin
  select store, data->>'product' into s, t from public.feed where id = p_id and user_id = p_author;
  if s is null then select store into s from public.reports where post_id = p_id and post_author = p_author limit 1; end if;
  if not public.can_moderate(s) then raise exception 'Not allowed'; end if;
  select array_agg(distinct reporter), string_agg(distinct reason, ', ') into rep, why
    from public.reports where post_id = p_id and post_author = p_author and status = 'open';
  update public.reports set status = 'dismissed', resolved_by = auth.uid(), resolved_at = now()
    where post_id = p_id and post_author = p_author and status = 'open';
  insert into public.mod_log (actor, action, post_id, post_author, store, reporters, report_reasons, detail) values (auth.uid(), 'dismiss', p_id, p_author, s, rep, why, coalesce(t, ''));
end $$;

-- ---------- staff list (includes emails, so moderators and admins only)
create or replace function public.staff_list(p_store text default null)
returns table (id uuid, display_name text, store text, role text, email text, last_active timestamptz)
language plpgsql stable security definer set search_path = public, auth as $$
begin
  if public.my_role() = 'admin' then
    return query select p.id, p.display_name, p.store, p.role, u.email::text, u.last_sign_in_at
      from public.profiles p join auth.users u on u.id = p.id
      where p_store is null or p.store = p_store order by p.store, p.display_name;
  elsif public.my_role() = 'moderator' then
    return query select p.id, p.display_name, p.store, p.role, u.email::text, u.last_sign_in_at
      from public.profiles p join auth.users u on u.id = p.id
      where p.store = public.my_store() order by p.display_name;
  else
    raise exception 'Not allowed';
  end if;
end $$;

-- admins change anyone's store or role; moderators can move people from their own store
create or replace function public.set_staff(p_user uuid, p_store text, p_role text default null)
returns void language plpgsql security definer set search_path = public as $$
declare old_store text; old_role text; nm text;
begin
  select store, role, display_name into old_store, old_role, nm from public.profiles where id = p_user;
  if not found then raise exception 'Staff member not found'; end if;
  if public.my_role() = 'admin' then
    null;
  elsif public.my_role() = 'moderator' and old_store is not distinct from public.my_store() and (p_role is null or p_role = old_role) and old_role = 'staff' then
    null;
  else
    raise exception 'Not allowed';
  end if;
  if p_user = auth.uid() and p_role is not null and p_role <> 'admin' and old_role = 'admin' then
    raise exception 'You can''t remove your own admin role';
  end if;
  update public.profiles set store = coalesce(p_store, store), role = coalesce(p_role, role) where id = p_user;
  if p_store is distinct from old_store and p_store is not null then
    insert into public.mod_log (actor, action, store, target_user, detail) values (auth.uid(), 'store', old_store, p_user, coalesce(nm, '') || ': ' || coalesce(old_store, '—') || ' → ' || p_store);
  end if;
  if p_role is not null and p_role is distinct from old_role then
    insert into public.mod_log (actor, action, store, target_user, detail) values (auth.uid(), 'role', coalesce(p_store, old_store), p_user, coalesce(nm, '') || ': ' || old_role || ' → ' || p_role);
  end if;
end $$;

revoke all on function public.mod_hide(text, uuid, boolean, text), public.mod_remove(text, uuid, text), public.mod_dismiss(text, uuid),
  public.staff_list(text), public.set_staff(uuid, text, text) from public, anon;
grant execute on function public.mod_hide(text, uuid, boolean, text), public.mod_remove(text, uuid, text), public.mod_dismiss(text, uuid),
  public.staff_list(text), public.set_staff(uuid, text, text), public.my_role(), public.my_store(), public.can_moderate(text) to authenticated;

-- live badge updates for moderators
do $$ begin alter publication supabase_realtime add table public.reports; exception when duplicate_object then null; end $$;

-- ---------- make yourself the first admin
update public.profiles set role = 'admin' where id = (select id from auth.users where lower(email) = lower('YOUR-EMAIL@example.com'));
