-- Grainbox: the Supabase tables for what the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.
-- The photos stay on the phone at first. Read "Where the photos live" in SETUP.md before you send one.

-- 1. One row per user: the app's settings. The onboarding asks no questions. -------------------------------

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  onboarding_done_at timestamptz,
  -- Settings that should follow the person to a new phone (AppModel).
  favorite_films text[] not null default '{}',       -- film ids from FilmCatalog, such as 'honey200'
  camera_body text not null default 'pocket' check (camera_body in ('pocket', 'ranger', 'instant', 'twin')),
  appearance text not null default 'system' check (appearance in ('system', 'light', 'dark')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. What the person makes. --------------------------------------------------------------------------------
-- A "recipe" is the app's own EditRecipe: film, strength, ten adjustments, light, border and crop. It is one value that
-- only the app reads, so it is one jsonb column. To count films: select recipe->>'presetID', count(*) ... group by 1.

-- Mix: a look with a name.
create table if not exists public.mixes (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (char_length(name) <= 200),
  recipe jsonb not null check (jsonb_typeof(recipe) = 'object'),     -- Mix.recipeData
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists mixes_user_created on public.mixes (user_id, created_at desc);

-- RollItem: one print or collage. Send a row only together with its picture: without it there is nothing to show.
-- The picture is a file in the "photos" bucket, never a column.
create table if not exists public.roll_items (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  kind text not null check (kind in ('photo', 'collage')),           -- RollItem.kindRaw
  recipe jsonb check (jsonb_typeof(recipe) = 'object'),              -- RollItem.recipeData, empty for a collage
  is_favorite boolean not null default false,
  photo_path text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists roll_items_user_created on public.roll_items (user_id, created_at desc);

-- 3. Who may read and change what. ------------------------------------------------------------------------

create or replace function public.set_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  return new;
end $$;

-- The same four rules on every table. When you add a table, add its name to this list and run the file again.
do $$
declare t text;
begin
  foreach t in array array['profiles', 'mixes', 'roll_items'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on public.%I from anon', t);
    execute format('grant select, insert, update, delete on public.%I to authenticated', t);
    execute format('drop policy if exists "own rows" on public.%I', t);
    execute format('create policy "own rows" on public.%I for all to authenticated
                    using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id)', t);
    execute format('drop trigger if exists set_updated_at on public.%I', t);
    execute format('create trigger set_updated_at before update on public.%I
                    for each row execute function public.set_updated_at()', t);
  end loop;
end $$;

-- 4. Photos: a private bucket. Each user has one folder, named with their user id. --------------------------
-- It stays empty until you decide to send pictures. One file may be 10 MB at most: a print is 3000 pixels long.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', false, 10485760, array['image/jpeg'])
on conflict (id) do nothing;

drop policy if exists "own photos" on storage.objects;
create policy "own photos" on storage.objects for all to authenticated
  using (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

-- 5. Delete my account: App Review asks for it in every app with accounts. ----------------------------------
-- It removes the user, and with the user every row above. Delete the photos from the app first (see SETUP.md).

create or replace function public.delete_my_account() returns void
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then
    raise exception 'Not signed in';
  end if;
  delete from auth.users where id = auth.uid();
end $$;
revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
