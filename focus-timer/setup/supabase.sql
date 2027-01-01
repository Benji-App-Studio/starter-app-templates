-- Deepflow: the Supabase tables for everything the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.

-- 1. One row per user: the pet, the wallet, what is owned, and the app's settings. -----------------------

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  -- RoomState, kept by RoomStore. The app stores it as one value on the phone; here each part is a column.
  pet_name text not null default 'PIP' check (char_length(pet_name) <= 24),  -- the one answer of the story
  onboarding_done_at timestamptz,               -- the last step of the story
  cookies integer not null default 0 check (cookies >= 0),
  pies integer not null default 0 check (pies >= 0),
  owned_items text[] not null default '{}',     -- furniture ids from Catalog
  owned_places text[] not null default '{bakery}',
  owned_skins text[] not null default '{sourdough}',
  place text not null default 'bakery',         -- the room on show: bakery, garden
  skin text not null default 'sourdough',       -- sourdough, blueberry, matcha, choco, strawberry
  gifted boolean not null default false,        -- the present in a new bakery is opened
  -- Settings that should follow the person to a new phone.
  sounds boolean not null default true,
  ambience text not null default 'off',         -- off, rain, oven, garden, music
  ambience_volume double precision not null default 0.6 check (ambience_volume between 0 and 1),
  strict boolean not null default false,
  keep_baking boolean not null default false,
  screen_always_on boolean not null default false,
  alerts boolean not null default false,
  focus_minutes smallint not null default 25 check (focus_minutes between 5 and 120),
  break_minutes smallint not null default 5 check (break_minutes between 5 and 30),
  tags text[] not null default '{WORK,STUDY,READING,CREATIVE,CHORES}',  -- the person's own words, at most 8
  tag text not null default '',                 -- the tag for the next session, empty for none
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. The rooms and the bakery book. ----------------------------------------------------------------------

-- RoomState.rooms: a piece of furniture in its spot. One row per spot of a room. An emptied spot has no row.
create table if not exists public.placed_items (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  place text not null,                          -- bakery, garden
  slot text not null,                           -- garland, window, wallArt, backCorner, leftWall, rightWall, rug, frontLeft, frontRight
  item_id text not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, place, slot)
);

-- FocusSession: a finished session and what it baked. Two sessions never start at the same moment.
create table if not exists public.focus_sessions (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  started_at timestamptz not null,
  ended_at timestamptz not null,
  minutes integer not null check (minutes > 0),  -- with the extra minutes the oven stayed on
  cookies integer not null default 0 check (cookies >= 0),
  pies integer not null default 0 check (pies >= 0),
  tag text not null default '' check (char_length(tag) <= 24),  -- empty for none
  updated_at timestamptz not null default now(),
  primary key (user_id, started_at)
);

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
  foreach t in array array[
    'profiles', 'placed_items', 'focus_sessions'
  ] loop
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

-- 4. Delete my account: App Review asks for it in every app with accounts. ----------------------------------
-- It removes the user, and with the user every row above.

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
