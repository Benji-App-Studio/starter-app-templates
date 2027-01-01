-- Nestling: the Supabase tables for everything the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.
-- These tables hold the health of a child and of a parent. Read "Privacy" in SETUP.md before you fill them.

-- 1. One row per user: the parent from the onboarding, and the app's settings. ----------------------------

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  -- The onboarding answers (AppModel). The babies have their own table.
  parent_name text check (char_length(parent_name) <= 80),
  relationship text check (relationship in ('mother', 'father', 'family', 'nanny', 'other', 'unsaid')),
  tracks_postpartum boolean not null default false,  -- the page about the parent's own recovery
  activities text[] not null default '{}',           -- what the family tracks: TrackedActivity ids, for baby and parent
  onboarding_done_at timestamptz,
  -- Settings that should follow the person to a new phone.
  appearance text not null default 'system' check (appearance in ('system', 'light', 'dark')),
  volume_unit text not null default 'ml' check (volume_unit in ('ml', 'oz')),
  body_unit text not null default 'metric' check (body_unit in ('metric', 'us')),
  temperature_unit text not null default 'celsius' check (temperature_unit in ('celsius', 'fahrenheit')),
  day_start_minutes integer not null default 420 check (day_start_minutes between 0 and 1439),  -- after midnight
  day_end_minutes integer not null default 1140 check (day_end_minutes between 0 and 1439),
  trial_started_at timestamptz,                      -- the app's own free week. It says nothing about who has paid
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. The children, and everything that is logged. ----------------------------------------------------------

-- Baby: a child, or a baby on the way. (Baby.sexRaw and Baby.isFirst are left over from older versions and stay out.)
create table if not exists public.babies (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (char_length(name) <= 80),
  birth_date date not null,                          -- the due date while is_born is false
  is_born boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists babies_user_created on public.babies (user_id, created_at);

-- LogEntry: one logged moment. Each kind fills the columns it needs and leaves the others empty.
-- profile_id is a baby's id, or 00000000-0000-0000-0000-0000000000aa for the parent's own page (Profile.parentID).
-- That is why it is no foreign key: when a child is deleted, the app deletes the entries with that profile_id.
create table if not exists public.log_entries (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  kind text not null check (kind in (
    'breastfeed', 'bottle', 'solids', 'combo', 'pump', 'diaper', 'sleep', 'routine', 'first', 'growth', 'milestone', 'medical', 'vaccine',
    'hydration', 'nutrition', 'parentHealth', 'mood', 'journal', 'parentRoutine', 'parentSleep')),
  profile_id uuid not null,
  started_at timestamptz not null,                   -- LogEntry.start
  ended_at timestamptz,                              -- LogEntry.end ("end" is a reserved word in SQL)
  -- Timers. While one runs, timer_side and timer_started_at are set.
  left_seconds integer not null default 0 check (left_seconds >= 0),
  right_seconds integer not null default 0 check (right_seconds >= 0),
  timer_side text check (timer_side in ('left', 'right', 'single')),
  timer_started_at timestamptz,
  last_side text check (last_side in ('left', 'right', 'single')),
  -- Amounts, always in millilitres.
  amount_ml double precision check (amount_ml >= 0),
  left_ml double precision check (left_ml >= 0),
  right_ml double precision check (right_ml >= 0),
  subtype text,                                      -- the main choice: milk, meal, routine, mood
  tags text[] not null default '{}',                 -- the other choices: diaper, symptoms, vaccines
  foods jsonb not null default '[]',                 -- a list of FoodLog: name, category, amount, reaction, texture, notes, allergic
  medications jsonb not null default '[]',           -- a list of MedicationDose: id, name, dose
  blowout boolean not null default false,            -- LogEntry.flagA
  diaper_rash boolean not null default false,        -- LogEntry.flagB
  intensity text,                                    -- mild, moderate, severe
  -- Always kilograms, centimetres and degrees Celsius.
  weight_kg double precision check (weight_kg >= 0),
  height_cm double precision check (height_cm >= 0),
  head_cm double precision check (head_cm >= 0),
  temperature_c double precision,
  title text not null default '',                    -- a baby first, a milestone id, a journal title
  notes text not null default '',
  photo_path text,                                   -- file in the "photos" bucket
  updated_at timestamptz not null default now()
);
create index if not exists log_entries_user_profile_started on public.log_entries (user_id, profile_id, started_at desc);

-- 3. Reminders. --------------------------------------------------------------------------------------------

-- Reminder: a notification that the parent set up. The phone plans it; the row is only a copy of the settings.
create table if not exists public.reminders (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  type text not null check (type in ('feed', 'nap', 'pump', 'custom')),
  is_recurring boolean not null default true,
  is_on boolean not null default true,
  profile_id uuid not null,                          -- as in log_entries
  title text not null default '',
  interval_minutes integer not null default 180 check (interval_minutes > 0),  -- feed and pump
  times integer[] not null default '{}',             -- custom and fixed naps: minutes after midnight
  date timestamptz,                                  -- a one-time reminder
  wake_minutes integer not null default 420 check (wake_minutes between 0 and 1439),
  bed_minutes integer not null default 1140 check (bed_minutes between 0 and 1439),
  naps_per_day integer not null default 3 check (naps_per_day between 1 and 5),
  uses_wake_windows boolean not null default false,
  wake_windows integer[] not null default '{}',      -- minutes awake before each nap
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists reminders_user_profile on public.reminders (user_id, profile_id);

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
  foreach t in array array['profiles', 'babies', 'log_entries', 'reminders'] loop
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
