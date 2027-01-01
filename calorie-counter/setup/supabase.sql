-- BiteCount: the Supabase tables for everything the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.

-- 1. One row per user: the quiz answers and the app's settings. --------------------------------------------
-- Not here on purpose: the answer to the health question, the target weight, the pace and the calories that the app
-- suggests. The last three would give the answer away. See SETUP.md.

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  -- The quiz (AppModel.answers, read through QuizAnswers). Lists hold option ids.
  name text not null default '' check (char_length(name) <= 60),
  goal text not null default '',                    -- lose, recomp, muscle, healthy
  gender text not null default '',                  -- female, male, nonbinary, private
  age smallint check (age between 0 and 130),
  height_cm double precision check (height_cm > 0),
  active text not null default '',                  -- seated, active
  workouts text not null default '',                -- none, less, 1-2, 3-5, 6-7
  eating text not null default '',                  -- all, pescatarian, vegetarian, vegan
  avoid text[] not null default '{}',               -- none, gluten, dairy, nuts, egg, fish, soy
  hard_meal text not null default '',               -- breakfast, lunch, dinner
  snacks boolean not null default false,
  snack_triggers text[] not null default '{}',      -- hunger, boredom, stress, seeingfood, strongemotions
  learning text[] not null default '{}',            -- lesson topics
  -- The goal and the settings.
  daily_calories smallint check (daily_calories > 0),  -- null while the person uses the app's suggestion
  uses_pounds boolean not null default false,
  shows_water boolean not null default true,
  water_goal smallint not null default 6 check (water_goal > 0),  -- glasses of 250 ml
  shows_activity boolean not null default true,
  fasting_on boolean not null default false,
  fasting_hours smallint not null default 16 check (fasting_hours between 1 and 24),
  breakfast_reminder time,                          -- null for no message
  lunch_reminder time,
  dinner_reminder time,
  read_lessons text[] not null default '{}',
  onboarding_done_at timestamptz not null default now(),  -- the app never sends it, so the first date stays
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. What a person eats and drinks. ------------------------------------------------------------------------

-- FoodLog: one food in the log. Calories and grams are totals for the servings. The id is FoodLog.remoteID.
create table if not exists public.food_logs (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  day date not null,
  meal text not null check (meal in ('breakfast', 'lunch', 'dinner', 'snack')),
  name text not null check (char_length(name) <= 200),
  serving text not null default '' check (char_length(serving) <= 200),
  servings double precision not null check (servings > 0),
  calories integer not null check (calories >= 0),
  protein double precision not null default 0 check (protein >= 0),
  carbs double precision not null default 0 check (carbs >= 0),
  fat double precision not null default 0 check (fat >= 0),
  fiber double precision,                           -- null when nobody knows it: a food typed by hand
  sugars double precision,
  saturated_fat double precision,
  sodium double precision,                          -- milligrams
  logged_at timestamptz not null,
  updated_at timestamptz not null default now()
);
create index if not exists food_logs_user_day on public.food_logs (user_id, day desc);

-- SavedFood: a food the person made, for "My foods". The id is SavedFood.remoteID.
create table if not exists public.saved_foods (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (char_length(name) <= 200),
  serving text not null default '' check (char_length(serving) <= 200),
  calories integer not null check (calories >= 0),
  protein double precision not null default 0 check (protein >= 0),
  carbs double precision not null default 0 check (carbs >= 0),
  fat double precision not null default 0 check (fat >= 0),
  saved_at timestamptz not null,
  updated_at timestamptz not null default now()
);
create index if not exists saved_foods_user on public.saved_foods (user_id, saved_at desc);

-- WaterLog: the glasses of one day. One row per day.
create table if not exists public.water_logs (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  day date not null,
  glasses smallint not null check (glasses >= 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, day)
);

-- 3. Movement and weight. ----------------------------------------------------------------------------------

-- ActivityLog: a walk, a run, a class. The id is ActivityLog.remoteID.
create table if not exists public.activity_logs (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  day date not null,
  name text not null check (char_length(name) <= 100),
  minutes integer not null check (minutes > 0),
  calories integer not null check (calories >= 0),  -- the app's estimate
  logged_at timestamptz not null,
  updated_at timestamptz not null default now()
);
create index if not exists activity_logs_user_day on public.activity_logs (user_id, day desc);

-- WeightEntry: one weight, always in kilograms. The id is WeightEntry.remoteID.
create table if not exists public.weight_entries (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  weighed_at timestamptz not null,
  kg double precision not null check (kg > 0),
  updated_at timestamptz not null default now()
);
create index if not exists weight_entries_user_date on public.weight_entries (user_id, weighed_at desc);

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
    'profiles', 'food_logs', 'saved_foods', 'water_logs', 'activity_logs', 'weight_entries'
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
