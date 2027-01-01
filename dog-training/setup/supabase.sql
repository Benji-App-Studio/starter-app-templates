-- Goodpup: the Supabase tables for everything the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.

-- 1. One row per user: the dog from the onboarding, and the app's settings. ------------------------------

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  -- The onboarding answers (AppModel.answers, read through DogProfile). Lists hold option ids.
  dog_name text check (char_length(dog_name) <= 60),
  gender text,                                  -- girl, boy
  age text,                                     -- puppy, young, adolescent, adult, senior
  breed text check (char_length(breed) <= 80),  -- from the list, or typed by the owner
  from_shelter boolean,
  birthday date,                                -- set later, on the dog's profile
  known_commands text[] not null default '{}',  -- command ids from both command pages
  issues text[] not null default '{}',          -- barking, pulling, alone, potty, chewing, nipping, jumping, recall
  daily_time text,                              -- tiny, short, medium, long
  role text,                                    -- friend, kid, family, guard
  onboarding_done_at timestamptz,
  -- Settings that should follow the person to a new phone.
  uses_kilometres boolean,
  favorites text[] not null default '{}',       -- course, command and article ids with a heart
  passport_issued_at timestamptz,
  seen_stamps text[] not null default '{}',
  reminder_on boolean not null default false,
  reminder_time time not null default '18:00',
  reminder_weekdays smallint[] not null default '{1,2,3,4,5,6,7}',  -- 1 is Sunday
  avatar_path text,                             -- file in the "photos" bucket
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Training. -----------------------------------------------------------------------------------------

-- LessonRecord: a finished lesson. One row per lesson.
create table if not exists public.lesson_records (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  lesson_id text not null,
  completed_at timestamptz not null,
  rating smallint check (rating between -1 and 1),  -- -1 not helpful, 0 not sure, 1 helpful, null skipped
  updated_at timestamptz not null default now(),
  primary key (user_id, lesson_id)
);

-- ChecklistTick: a ticked row on a checklist lesson. Unticking deletes the row.
create table if not exists public.checklist_ticks (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  lesson_id text not null,
  item text not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, lesson_id, item)
);

-- MasteredCommand: a command the dog knows.
create table if not exists public.mastered_commands (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  command_id text not null,
  mastered_at timestamptz not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, command_id)
);

-- TrainingSession: one timed practice.
create table if not exists public.training_sessions (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  command_id text not null,
  date timestamptz not null,
  seconds integer not null check (seconds >= 0),
  successes integer not null default 0 check (successes >= 0),
  attempts integer not null default 0 check (attempts >= successes),
  updated_at timestamptz not null default now()
);
create index if not exists training_sessions_user_date on public.training_sessions (user_id, date desc);

-- 3. Walks, calendar, health and photos. -----------------------------------------------------------------

-- Walk: tracked live or added by hand. The route is where the person walked: see SETUP.md before you send it.
create table if not exists public.walks (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (char_length(name) <= 120),
  started_at timestamptz not null,
  seconds integer not null check (seconds >= 0),
  meters double precision not null check (meters >= 0),
  route double precision[] not null default '{}',  -- latitude, longitude, latitude, longitude, …
  updated_at timestamptz not null default now()
);
create index if not exists walks_user_started on public.walks (user_id, started_at desc);

-- CareEvent: a calendar event. The id is the app's CareEvent.reminderID.
create table if not exists public.care_events (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  title text not null check (char_length(title) <= 200),
  kind text not null check (kind in ('custom', 'vet', 'grooming', 'vaccination', 'medicine', 'walk')),
  date timestamptz not null,
  repeats text not null default 'none' check (repeats in ('none', 'daily', 'weekly', 'monthly', 'yearly')),
  notify_minutes integer check (notify_minutes >= 0),  -- null for no notification
  note text not null default '',
  updated_at timestamptz not null default now()
);
create index if not exists care_events_user_date on public.care_events (user_id, date);

-- HealthCheck: one check-in a day.
create table if not exists public.health_checks (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  day date not null,
  mood text not null,
  activity text not null,
  symptoms text[] not null default '{}',
  feeding text not null,
  note text not null default '',
  updated_at timestamptz not null default now(),
  primary key (user_id, day)
);

-- Moment: a photo with a caption. The picture is a file in the "photos" bucket, never a column.
create table if not exists public.moments (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  date timestamptz not null,
  caption text not null default '' check (char_length(caption) <= 500),
  photo_path text not null,
  updated_at timestamptz not null default now()
);
create index if not exists moments_user_date on public.moments (user_id, date desc);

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
  foreach t in array array[
    'profiles', 'lesson_records', 'checklist_ticks', 'mastered_commands', 'training_sessions',
    'walks', 'care_events', 'health_checks', 'moments'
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
