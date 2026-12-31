-- Stash Journal v0.9: stores
-- Paste into Supabase > SQL Editor (clear out anything already there first), then press Run.

-- which store each person works in
alter table public.profiles add column if not exists store text;

-- which store each shared post came from, so the feed can show one store or all of them
alter table public.feed add column if not exists store text;
create index if not exists feed_store_updated_idx on public.feed (store, updated_at desc);

-- everything so far was posted during the East Village test
update public.feed set store = 'East Village', data = data || '{"store":"East Village"}'::jsonb where store is null;
update public.profiles set store = 'East Village' where store is null;
