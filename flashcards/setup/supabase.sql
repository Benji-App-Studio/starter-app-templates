-- Recallo: the Supabase tables for everything the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.

-- 1. One row per user: the onboarding answers and the app's settings. -------------------------------------

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  -- The onboarding answers (AppModel.answers). The habit cards are settings of each deck.
  goal text check (goal in ('languages', 'exam', 'other')),
  language text check (language in ('spanish', 'french', 'german', 'italian', 'hiragana', 'portuguese')),
  level text check (level in ('new', 'some')),
  -- Settings that should follow the person to a new phone (AppModel).
  daily_goal smallint not null default 20 check (daily_goal > 0),             -- cards a day: 5, 10, 20, 30, 50
  types_answers boolean not null default false,                               -- study opens with the keyboard
  reminders_on boolean not null default false,
  reminder_minutes smallint not null default 1140 check (reminder_minutes between 0 and 1439),  -- after midnight
  haptics_on boolean not null default true,
  appearance text not null default 'system' check (appearance in ('system', 'light', 'dark')),
  last_celebration date,                                                      -- the last day the streak page showed
  sessions_completed integer not null default 0 check (sessions_completed >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Folders, decks and cards. ---------------------------------------------------------------------------
-- A deck points to its folder and a card to its deck, always together with the user. So a row can never
-- point to something of another person. Save in this order: folder, deck, card.

-- Folder: a group of decks.
create table if not exists public.folders (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (char_length(name) <= 200),
  emoji text not null default '📁',
  created_at timestamptz not null default now(),
  sort_index integer not null default 0,
  updated_at timestamptz not null default now(),
  unique (user_id, id)
);

-- Deck: a box of cards with its own settings. When its folder is deleted, the deck stays and moves to Home.
create table if not exists public.decks (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  folder_id uuid,                                  -- empty: the deck is on Home
  name text not null,
  emoji text not null default '📘',                -- the icon of decks without a cover
  cover_id text,                                   -- the box front, empty for a starter deck with its own
  library_id text,                                 -- the starter deck it came from, empty for an own deck
  created_at timestamptz not null default now(),
  sort_index integer not null default 0,
  is_archived boolean not null default false,
  algorithm text not null default 'general' check (algorithm in ('fast', 'general', 'language', 'medical')),
  shuffle boolean not null default false,
  front_language text not null default 'en-US',    -- the voice for each side
  back_language text not null default 'en-US',
  speak_whole_card boolean not null default false,
  autoplay boolean not null default false,
  style text not null default 'classic' check (style in ('classic', 'paper', 'lilac', 'night')),
  font text not null default 'system' check (font in ('system', 'rounded', 'serif', 'mono')),
  text_size real not null default 28 check (text_size > 0),
  centered boolean not null default true,
  updated_at timestamptz not null default now(),
  unique (user_id, id),
  foreign key (user_id, folder_id) references public.folders (user_id, id) on delete set null (folder_id)
);
create index if not exists decks_user_folder on public.decks (user_id, folder_id);

-- Card: two sides, and when the card comes back. When its deck is deleted, the card goes too.
create table if not exists public.cards (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  deck_id uuid not null,
  front text not null default '',
  back text not null default '',
  front_photo text not null default '',            -- file name in the person's folder of the "photos" bucket, or empty
  back_photo text not null default '',
  created_at timestamptz not null default now(),
  is_frozen boolean not null default false,
  -- The schedule. The app works it out, and keeps it here because each answer builds on the last one.
  ease double precision not null default 2.5,
  interval_days double precision not null default 0 check (interval_days >= 0),
  reps integer not null default 0 check (reps >= 0),        -- right answers in a row
  lapses integer not null default 0 check (lapses >= 0),
  due timestamptz,                                          -- empty for a card that was never studied
  last_reviewed timestamptz,
  last_grade smallint check (last_grade in (0, 1)),         -- 0 not quite, 1 got it
  updated_at timestamptz not null default now(),
  foreign key (user_id, deck_id) references public.decks (user_id, id) on delete cascade
);
create index if not exists cards_user_deck on public.cards (user_id, deck_id);

-- 3. The answers. ----------------------------------------------------------------------------------------

-- ReviewLog: one answer. The id is the remoteID that you add to the model. card_id and deck_id have no link to
-- the tables above on purpose: the answers of a deleted card stay, because the streak and the calendar count them.
create table if not exists public.review_logs (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  date timestamptz not null,
  grade smallint not null check (grade in (0, 1)),          -- 0 not quite, 1 got it
  card_id uuid not null,
  deck_id uuid not null,
  updated_at timestamptz not null default now()
);
create index if not exists review_logs_user_date on public.review_logs (user_id, date desc);

-- 4. Who may read and change what. ------------------------------------------------------------------------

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
  foreach t in array array['profiles', 'folders', 'decks', 'cards', 'review_logs'] loop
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

-- 5. Photos: a private bucket. Each user has one folder, named with their user id. --------------------------

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', false, 5242880, array['image/jpeg'])
on conflict (id) do nothing;

drop policy if exists "own photos" on storage.objects;
create policy "own photos" on storage.objects for all to authenticated
  using (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

-- 6. Delete my account: App Review asks for it in every app with accounts. ----------------------------------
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
