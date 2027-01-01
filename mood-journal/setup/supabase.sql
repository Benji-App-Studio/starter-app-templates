-- Daymood: the Supabase tables for everything the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.
-- Moods, notes, journals and test answers tell how a person feels: read the privacy part of SETUP.md before you send them.

-- 1. One row per user: the onboarding answers and the app's settings. -------------------------------------

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  -- The onboarding answers (AppModel). The first mood is a row in check_ins.
  profile_name text not null default '' check (char_length(profile_name) <= 80),
  age_range text check (age_range in ('Under 18', '18-24', '25-34', '35-44', '45-54', '55-64', '65+')),
  liked_tests text[] not null default '{}',        -- test ids, in the order they were liked
  onboarding_done_at timestamptz,
  avatar_path text not null default '',            -- file in the "photos" bucket, empty for no photo (ProfileStore)
  -- Settings that should follow the person to a new phone.
  appearance text not null default 'system' check (appearance in ('system', 'light', 'dark')),
  routine_tip_seen boolean not null default false,
  starters_added boolean not null default false,   -- the first routine is there, do not add it again
  celebrated_day date,                             -- the last day the streak page showed
  plant_stage smallint not null default 0 check (plant_stage >= 0),
  inbox_seen_at timestamptz,
  reminder_on boolean not null default false,      -- ReminderStore
  reminder_hour smallint not null default 20 check (reminder_hour between 0 and 23),
  feelings_positive text[] not null default '{}',  -- FeelingStore: the words on offer, in the person's order
  feelings_negative text[] not null default '{}',
  breathing_pattern text not null default 'even',  -- even, unwind, box
  breathing_minutes smallint not null default 1 check (breathing_minutes > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Moods and journals. ---------------------------------------------------------------------------------

-- CheckIn: one mood card. A day can have several.
create table if not exists public.check_ins (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  date timestamptz not null,
  mood smallint not null check (mood between 0 and 4),  -- 0 awful, 4 happy
  note text not null default '',
  feelings text[] not null default '{}',                -- words, also the person's own
  activities text[] not null default '{}',              -- activity ids
  photo_path text not null default '',                  -- file in the "photos" bucket, empty for no photo
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists check_ins_user_date on public.check_ins (user_id, date desc);

-- JournalEntry: one guided journal, with one answer for each of its four questions.
create table if not exists public.journal_entries (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  date timestamptz not null,
  kind text not null check (kind in ('gratitude', 'anxiety', 'worry')),
  answers text[] not null default '{}',
  updated_at timestamptz not null default now()
);
create index if not exists journal_entries_user_date on public.journal_entries (user_id, date desc);

-- 3. The routine. ----------------------------------------------------------------------------------------

-- RoutineTask: one task of the daily routine.
create table if not exists public.routine_tasks (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  title text not null check (char_length(title) <= 200),
  category text not null default '',
  action text not null check (action in ('mood', 'gratitude', 'anxiety', 'worry', 'breathing', 'test', 'check')),
  symbol text not null,
  start_date timestamptz not null,
  times_per_day smallint not null default 1 check (times_per_day between 1 and 10),
  active_days smallint[] not null default '{1,2,3,4,5,6,7}',  -- 1 is Sunday
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- RoutineLog: what happened to one task on one day. task_id has no link to routine_tasks on purpose:
-- the logs of a deleted task stay (the streak needs them), and breathing without a task has an id of its own.
create table if not exists public.routine_logs (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  task_id uuid not null,
  day date not null,
  count smallint not null default 0 check (count >= 0),
  skipped boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, task_id, day)
);

-- 4. Tests and the notifications list. -------------------------------------------------------------------

-- TestRecord: one try at a test or a quiz. A new try is a new row.
create table if not exists public.test_records (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  test_id text not null,
  answers smallint[] not null default '{}',  -- one per question: the option's number, -1 for not answered
  started_at timestamptz not null,
  completed_at timestamptz,
  outcome_id text,
  updated_at timestamptz not null default now()
);
create index if not exists test_records_user_started on public.test_records (user_id, started_at desc);

-- InboxItem: a line in the app's own notifications list. The id is the remoteID that you add to the model.
create table if not exists public.inbox_items (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  date timestamptz not null,
  title text not null,
  body text not null default '',
  symbol text not null default 'bell',
  updated_at timestamptz not null default now()
);

-- 5. Who may read and change what. ------------------------------------------------------------------------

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
    'profiles', 'check_ins', 'journal_entries', 'routine_tasks', 'routine_logs', 'test_records', 'inbox_items'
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

-- 6. Photos: a private bucket. Each user has one folder, named with their user id. --------------------------

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', false, 5242880, array['image/jpeg'])
on conflict (id) do nothing;

drop policy if exists "own photos" on storage.objects;
create policy "own photos" on storage.objects for all to authenticated
  using (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

-- 7. Delete my account: App Review asks for it in every app with accounts. ----------------------------------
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
