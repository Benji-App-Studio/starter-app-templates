-- Lithe: the Supabase tables for everything the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.

-- 1. One row per user: the answers, the profile and the app's settings. ---------------------------------

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  -- The answers, from AppModel. Empty when the person did not choose one.
  goal text check (goal in ('health', 'aches', 'splits', 'flexibility', 'performance', 'stiffness', 'young', 'stress', 'happier')),
  start_focus text check (start_focus in ('fullBody', 'hips', 'back', 'sleep', 'work', 'posture', 'exercise')),
  familiarity text check (familiarity in ('never', 'recently', 'onAndOff', 'sixMonths', 'overYear')),
  flexibility text check (flexibility in ('notAtAll', 'somewhat', 'pretty')),
  routine text check (routine in ('office', 'home', 'moving')),
  exercise text check (exercise in ('rarely', 'walk', 'oneTwo', 'threeFour', 'fiveSeven')),
  preferences text[] not null default '{}',     -- gym, yoga, dance, running, weights, martialArts, gymnastics, skating, crossTraining, other
  sleep text check (sleep in ('underFive', 'fiveSix', 'sevenEight', 'overEight')),
  onboarding_done_at timestamptz,               -- the last step, after the paywall
  -- Profile. All of it is about the person or the body, and all of it may stay empty: see SETUP.md.
  name text not null default '' check (char_length(name) <= 200),
  water text check (water in ('underTwo', 'twoFour', 'fiveSeven', 'overSeven')),
  sex text check (sex in ('female', 'male', 'other')),
  birth_date date,
  weight_kg double precision check (weight_kg between 20 and 400),
  height_cm double precision check (height_cm between 90 and 250),
  -- Settings that should follow the person to a new phone.
  practice_level smallint not null default 1 check (practice_level between 1 and 3),  -- AppModel.level: 1 beginner, 2 intermediate, 3 advanced
  active_program_id text,                       -- "My program" on Home
  uses_metric boolean not null default true,
  tracks_calories boolean not null default true,
  voice_level text not null default 'full' check (voice_level in ('full', 'counts', 'off')),
  voice_volume double precision not null default 1 check (voice_volume between 0 and 1),
  shows_class_tips boolean not null default true,
  reminder_on boolean not null default false,
  reminder_minutes smallint not null default 1140 check (reminder_minutes between 0 and 1439),  -- minutes after midnight
  health_on boolean not null default false,     -- the switch for Apple Health. Nothing is ever read from it
  appearance text not null default 'system' check (appearance in ('system', 'light', 'dark')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Classes, plans, milestones and photos. -------------------------------------------------------------

-- ClassSession: a class that was finished, or ended early with at least one hold done.
-- Points, streaks, the mat, earned achievements and program progress are worked out from these rows.
create table if not exists public.class_sessions (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  class_id text not null,
  title text not null,
  started_at timestamptz not null,
  ended_at timestamptz not null,
  seconds integer not null check (seconds >= 0),  -- time spent stretching, without pauses
  points integer not null default 0 check (points >= 0),
  calories integer not null default 0 check (calories >= 0),  -- an estimate, not from Apple Health
  program_id text,                              -- set when the class was a day of a program
  program_day smallint check (program_day >= 1),
  saved_to_health boolean not null default false,
  updated_at timestamptz not null default now()
);
create index if not exists class_sessions_user_started on public.class_sessions (user_id, started_at desc);

-- ScheduledClass: a class planned for a day and time.
create table if not exists public.scheduled_classes (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  class_id text not null,
  date timestamptz not null,
  remind boolean not null default false,
  updated_at timestamptz not null default now()
);
create index if not exists scheduled_classes_user_date on public.scheduled_classes (user_id, date);

-- FavoriteClass: a hearted class. A heart that is taken off has no row.
create table if not exists public.favorite_classes (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  class_id text not null,
  added_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, class_id)
);

-- ReportedAchievement: a milestone the person reports, such as a left split.
create table if not exists public.reported_achievements (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  kind text not null check (kind in ('leftSplit', 'rightSplit', 'middleSplit', 'touchToes', 'palmsFlat', 'deepSquat')),
  date timestamptz not null,
  photo_path text,                              -- the file in the bucket "photos", empty without a photo
  updated_at timestamptz not null default now()
);
create index if not exists reported_achievements_user on public.reported_achievements (user_id);

-- ProgressPhoto: a photo of the body. Only the path is here; the picture is in the bucket "photos".
create table if not exists public.progress_photos (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  taken_at timestamptz not null,
  photo_path text not null,
  updated_at timestamptz not null default now()
);
create index if not exists progress_photos_user_taken on public.progress_photos (user_id, taken_at desc);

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
    'profiles', 'class_sessions', 'scheduled_classes', 'favorite_classes', 'reported_achievements',
    'progress_photos'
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

-- 4. Photos: a private bucket. Each user has one folder, named with their user id. --------------------------

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', false, 5242880, array['image/jpeg'])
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
