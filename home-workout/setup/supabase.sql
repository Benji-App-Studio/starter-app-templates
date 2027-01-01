-- Rally: the Supabase tables for everything the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.

-- 1. One row per user: the onboarding answers and the app's settings. -----------------------------------

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  -- The answers, from AppModel.
  name text not null default '' check (char_length(name) <= 200),  -- empty when the person skipped it
  goal text not null check (goal in ('loseWeight', 'getStrong', 'getFit')),  -- it also picks the plan
  partner text not null check (partner in ('juno', 'remy')),
  fitness_level smallint not null check (fitness_level between 0 and 2),  -- 0 beginner, 1 intermediate, 2 advanced
  limitations text[] not null default '{}'      -- wrists, jumps, knees. About the body: see SETUP.md
    check (limitations <@ array['wrists', 'jumps', 'knees']),
  workout_days smallint[] not null default '{2,4,6}'  -- 1 is Sunday, 7 is Saturday
    check (workout_days <@ array[1, 2, 3, 4, 5, 6, 7]::smallint[]),
  plan_start timestamptz not null default now(),  -- a new plan starts again from here
  onboarding_done_at timestamptz,               -- "Start training" on the last step
  -- Settings that should follow the person to a new phone.
  move_seconds smallint not null default 30 check (move_seconds between 20 and 90),
  rest_seconds smallint not null default 10 check (rest_seconds between 10 and 60),
  reminder_on boolean not null default false,
  reminder_minutes smallint not null default 1080 check (reminder_minutes between 0 and 1439),  -- minutes after midnight
  coach_level text not null default 'full' check (coach_level in ('full', 'counts', 'off')),
  coach_volume double precision not null default 1 check (coach_volume between 0 and 1),
  auto_continue boolean not null default true,
  health_on boolean not null default false,     -- the switch for Apple Health. Nothing is ever read from it
  appearance text not null default 'system' check (appearance in ('system', 'light', 'dark')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Workouts and awards. --------------------------------------------------------------------------------

-- WorkoutSession: a workout that was finished, or ended early with at least one move done.
-- Streaks, hearts, totals and the plan's progress are worked out from these rows, so they have no columns.
create table if not exists public.workout_sessions (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  started_at timestamptz not null,
  ended_at timestamptz not null,
  workout_id text not null,                     -- classic, cardio, …, or own- with the id of an OwnWorkout
  title text not null,                          -- the person's own words when they made the workout
  seconds integer not null check (seconds >= 0),  -- active time, without pauses
  moves_done integer not null check (moves_done >= 0),
  moves_total integer not null check (moves_total >= 0),
  rounds smallint not null default 1 check (rounds >= 1),
  calories integer not null default 0 check (calories >= 0),  -- an estimate from the time, not from Apple Health
  partner text not null check (partner in ('juno', 'remy')),
  saved_to_health boolean not null default false,
  updated_at timestamptz not null default now()
);
create index if not exists workout_sessions_user_started on public.workout_sessions (user_id, started_at desc);

-- OwnWorkout: a workout the person put together.
create table if not exists public.own_workouts (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  title text not null check (char_length(title) <= 200),
  moves text[] not null default '{}',           -- ids from Exercise, in order
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists own_workouts_user on public.own_workouts (user_id);

-- EarnedAward: an award and the day it was earned. Each award is earned once.
create table if not exists public.earned_awards (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  award text not null,                          -- an id from Award
  earned_at timestamptz not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, award)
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
    'profiles', 'workout_sessions', 'own_workouts', 'earned_awards'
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
