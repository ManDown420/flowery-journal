-- Stash Journal v1.4: the activity log records who reported a post
-- Paste into Supabase > SQL Editor (clear out anything already there first), then press Run.

alter table public.mod_log add column if not exists reporters uuid[];
alter table public.mod_log add column if not exists report_reasons text;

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

-- fill in the reporters for actions already in the log (reports resolved by that same action)
update public.mod_log l set
  reporters = x.rep, report_reasons = x.why
from (
  select r.post_id, r.post_author, r.resolved_at, array_agg(distinct r.reporter) rep, string_agg(distinct r.reason, ', ') why
  from public.reports r where r.resolved_at is not null group by r.post_id, r.post_author, r.resolved_at
) x
where l.action in ('hide', 'remove', 'dismiss') and l.reporters is null
  and x.post_id = l.post_id and x.post_author = l.post_author and x.resolved_at = l.at;
