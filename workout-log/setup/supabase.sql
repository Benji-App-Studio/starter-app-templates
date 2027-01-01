-- Setlog: the Supabase tables for everything the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.
-- These tables hold body weight, height, age, sex and food. Read "Privacy" in SETUP.md before you fill them.

-- 1. One row per user: the onboarding answers and the app's settings. ------------------------------------

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  -- The onboarding answers (ProfileKey). Weights are always kilograms, heights centimetres.
  name text check (char_length(name) <= 80),
  experience text check (experience in ('never', 'beginner', 'intermediate', 'advanced')),
  goal text check (goal in ('muscle', 'lose', 'consistent', 'ranks', 'stronger')),
  attribution text check (attribution in ('friends', 'tiktok', 'instagram', 'facebook', 'youtube', 'app-store', 'other')),
  other_apps text check (other_apps in ('yes', 'no')),
  sex text check (sex in ('male', 'female')),
  age integer check (age between 13 and 99),
  height_cm double precision check (height_cm > 0),
  weight_kg double precision check (weight_kg > 0),  -- follows the newest weigh-in
  avatar integer check (avatar between 1 and 6),
  target_kg double precision check (target_kg > 0),
  pace_weeks integer check (pace_weeks > 0),
  blockers text[] not null default '{}' check (blockers <@ array['consistency', 'eating', 'support', 'schedule', 'plan']),
  diet text check (diet in ('classic', 'vegetarian', 'pescatarian', 'keto', 'vegan', 'paleo', 'mediterranean')),
  location text check (location in ('large-gym', 'small-gym', 'garage-gym', 'home', 'bodyweight')),
  equipment text[] not null default '{}',            -- ids from OnboardingConfig.equipment, such as dumbbell
  last_muscles text[] not null default '{}' check (last_muscles <@ array['Chest', 'Back', 'Shoulders', 'Arms', 'Legs', 'Core']),
  duration_minutes integer check (duration_minutes > 0),
  days_per_week integer check (days_per_week between 1 and 7),
  specific_days integer[] not null default '{}' check (specific_days <@ array[1, 2, 3, 4, 5, 6, 7]),  -- 1 = Sunday
  reminder_minutes integer check (reminder_minutes between 0 and 1439),                               -- after midnight
  onboarding_done_at timestamptz,
  -- Settings that should follow the person to a new phone (AppModel).
  appearance text not null default 'dark' check (appearance in ('system', 'light', 'dark')),
  units text not null default 'kg' check (units in ('kg', 'lb')),
  rest_seconds integer not null default 90 check (rest_seconds > 0),
  weekly_goal integer not null default 0 check (weekly_goal between 0 and 7),  -- 0 = days_per_week
  reminders_on boolean not null default false,
  trial_reminder_days integer not null default 2 check (trial_reminder_days between 1 and 30),
  pro_border boolean not null default false,
  -- The game. Claimed quests cannot be worked out again, so their rewards are kept.
  coins integer not null default 0 check (coins >= 0),
  bonus_xp integer not null default 0 check (bonus_xp >= 0),
  claimed_quests text[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Training. --------------------------------------------------------------------------------------------
-- exercise_id, here and below, is an id from ExerciseLibrary (such as bench-press) or the slug of a custom exercise.
-- The built-in exercises live in the app, so it is no foreign key.

-- CustomExercise: an exercise that the person made. The slug never changes, so it is the key.
create table if not exists public.custom_exercises (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  slug text not null,
  name text not null check (char_length(name) <= 200),
  muscle text not null check (muscle in ('Chest', 'Back', 'Shoulders', 'Arms', 'Legs', 'Core')),  -- CustomExercise.muscleRaw
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, slug)
);

-- Routine: a saved list of exercises. id is Routine.remoteID.
create table if not exists public.routines (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (char_length(name) <= 200),
  sort_order integer not null default 0,             -- Routine.order ("order" is a reserved word in SQL)
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, id)                               -- lets the tables below check that a routine has the same owner
);

-- RoutineEntry: one exercise in a routine. Deleting the routine deletes its entries, as in the app.
create table if not exists public.routine_entries (
  routine_id uuid not null,
  position integer not null check (position >= 0),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  exercise_id text not null,
  target_sets integer not null check (target_sets > 0),
  updated_at timestamptz not null default now(),
  primary key (routine_id, position),
  foreign key (user_id, routine_id) references public.routines (user_id, id) on delete cascade
);
create index if not exists routine_entries_user_routine on public.routine_entries (user_id, routine_id);

-- Workout: a finished session. id is Workout.remoteID. An open one stays on the phone.
-- Deleting a routine empties routine_id and keeps the workout, as in the app.
create table if not exists public.workouts (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  routine_id uuid,
  name text not null check (char_length(name) <= 200),
  started_at timestamptz not null,
  finished_at timestamptz not null,
  notes text not null default '',
  updated_at timestamptz not null default now(),
  unique (user_id, id),
  foreign key (user_id, routine_id) references public.routines (user_id, id) on delete set null (routine_id)
);
create index if not exists workouts_user_started on public.workouts (user_id, started_at desc);
create index if not exists workouts_user_routine on public.workouts (user_id, routine_id);

-- WorkoutSet: one checked set. Deleting the workout deletes its sets, as in the app.
-- Two values of the model are no columns: completed is always true here, and isPR is worked out again from all sets.
create table if not exists public.workout_sets (
  workout_id uuid not null,
  position integer not null check (position >= 0),   -- the place in Workout.orderedSets, over all exercises
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  exercise_id text not null,
  exercise_position integer not null check (exercise_position >= 0),
  set_number integer not null check (set_number >= 1),
  weight_kg double precision check (weight_kg >= 0),  -- empty for a set without weight
  reps integer not null check (reps >= 0),
  updated_at timestamptz not null default now(),
  primary key (workout_id, position),
  foreign key (user_id, workout_id) references public.workouts (user_id, id) on delete cascade
);
create index if not exists workout_sets_user_workout on public.workout_sets (user_id, workout_id);

-- 3. Food and body weight. ---------------------------------------------------------------------------------

-- Meal: one logged food entry, typed in by hand.
create table if not exists public.meals (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  date timestamptz not null,
  slot text not null check (slot in ('breakfast', 'lunch', 'dinner', 'snack')),
  name text not null check (char_length(name) <= 200),
  kcal integer not null check (kcal >= 0),
  protein_g double precision not null default 0 check (protein_g >= 0),
  carbs_g double precision not null default 0 check (carbs_g >= 0),
  fat_g double precision not null default 0 check (fat_g >= 0),
  updated_at timestamptz not null default now()
);
create index if not exists meals_user_date on public.meals (user_id, date desc);

-- BodyWeightEntry: one weigh-in.
create table if not exists public.body_weight_entries (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  date timestamptz not null,
  kg double precision not null check (kg > 0),
  updated_at timestamptz not null default now()
);
create index if not exists body_weight_entries_user_date on public.body_weight_entries (user_id, date desc);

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
  foreach t in array array['profiles', 'custom_exercises', 'routines', 'routine_entries', 'workouts', 'workout_sets', 'meals',
                          'body_weight_entries'] loop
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

-- 5. Delete my account: App Review asks for it in every app with accounts. ----------------------------------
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
