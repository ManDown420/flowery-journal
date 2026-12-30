-- The Flowery Staff Stash Journal: Supabase setup
-- Paste all of this into Supabase > SQL Editor > New query, then press Run.

-- 1. Staff profiles (name shown on community posts)
create table if not exists public.profiles (
  id uuid primary key references auth.users on delete cascade,
  display_name text,
  updated_at timestamptz default now()
);

-- 2. Private journal entries (only the owner can see them)
create table if not exists public.entries (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  data jsonb not null,
  updated_at timestamptz default now()
);

-- 3. Community feed (shared copies, price and store left out by the app)
create table if not exists public.feed (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  data jsonb not null,
  updated_at timestamptz default now()
);
create index if not exists feed_updated_idx on public.feed (updated_at desc);

-- Let signed-in staff use the tables (newer Supabase projects don't grant this automatically)
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.profiles, public.entries, public.feed to authenticated;

alter table public.profiles enable row level security;
alter table public.entries  enable row level security;
alter table public.feed     enable row level security;

-- Profiles: any signed-in staff member can read; you can only write your own
create policy "profiles read" on public.profiles for select to authenticated using (true);
create policy "profiles write own" on public.profiles for insert to authenticated with check (id = auth.uid());
create policy "profiles update own" on public.profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

-- Entries: owner only
create policy "entries owner" on public.entries for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Feed: all signed-in staff can read; only the author can add, change or remove
create policy "feed read" on public.feed for select to authenticated using (true);
create policy "feed insert own" on public.feed for insert to authenticated with check (user_id = auth.uid());
create policy "feed update own" on public.feed for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "feed delete own" on public.feed for delete to authenticated using (user_id = auth.uid());

-- Live updates for the community feed
alter publication supabase_realtime add table public.feed;

-- 4. Photo storage: anyone with a photo's link can view it; staff upload only into their own folder
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

create policy "photos upload own" on storage.objects for insert to authenticated
  with check (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "photos read" on storage.objects for select to authenticated
  using (bucket_id = 'photos');
create policy "photos update own" on storage.objects for update to authenticated
  using (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "photos delete own" on storage.objects for delete to authenticated
  using (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);
