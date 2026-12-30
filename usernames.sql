-- Stash Journal v0.6: usernames for password sign-in
-- Paste into Supabase > SQL Editor (clear out anything already in the editor first), then press Run.

alter table public.profiles add column if not exists username text;
alter table public.profiles drop constraint if exists profiles_username_format;
alter table public.profiles add constraint profiles_username_format check (username ~ '^[a-z0-9._-]{3,20}$');
create unique index if not exists profiles_username_key on public.profiles (lower(username));

-- Sign-in screen looks up the email that belongs to a username
create or replace function public.email_for_username(u text)
returns text
language sql
stable
security definer
set search_path = public, auth
as $$
  select au.email from public.profiles p join auth.users au on au.id = p.id
  where lower(p.username) = lower(trim(u)) limit 1
$$;
revoke all on function public.email_for_username(text) from public;
grant execute on function public.email_for_username(text) to anon, authenticated;
