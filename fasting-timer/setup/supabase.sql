-- Lean Hours: the Supabase tables for everything the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.

-- 1. One row per user: the answers of the first start and the settings. --------------------------------------
-- Not here on purpose: the question about health (pregnancy, diabetes, an eating disorder, medicine, under 18), the
-- birthday, the sex and the weight goal. They stay on the phone. See SETUP.md.

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  name text not null default '' check (char_length(name) <= 60),
  experience text not null default '',              -- curious, notForMe, likes
  activity text not null default '',                -- low, sometimes, most, athlete
  uses_metric boolean not null default true,        -- how numbers are shown; the tables are always metric
  height_cm double precision check (height_cm > 0),
  keeps_meals boolean not null default false,       -- what the person wants to write down
  keeps_weight boolean not null default false,
  last_bite time not null default '20:00',          -- the usual start of a fast
  first_bite time not null default '08:00',
  water_goal_ml integer not null default 2000 check (water_goal_ml > 0),
  fasting_hours smallint not null default 16 check (fasting_hours between 1 and 24),  -- the length of the next candle
  goal_alert boolean not null default false,        -- "When the candle burned down"
  start_reminder boolean not null default false,    -- "When it is time to light it"
  code text check (char_length(code) <= 40),        -- the code for the lower price, null without one
  appearance text not null default 'system',        -- system, light, dark
  onboarding_done_at timestamptz not null default now(),  -- the app never sends it, so the first date stays
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Fasts. ------------------------------------------------------------------------------------------------

-- Fast: one candle. The id is Fast.remoteID. Without ended_at it still burns.
create table if not exists public.fasts (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  plan text not null check (char_length(plan) <= 20),  -- 16:8 and so on, the ids of FastingProtocol
  goal_hours smallint not null check (goal_hours between 1 and 24),
  started_at timestamptz not null,
  ended_at timestamptz check (ended_at >= started_at),
  mood smallint check (mood between 1 and 5),       -- 1 very hard, 5 easy, null when nothing was said
  updated_at timestamptz not null default now()
);
create index if not exists fasts_user_start on public.fasts (user_id, started_at desc);

-- 3. Meals, water and weight. --------------------------------------------------------------------------------

-- MealEntry: one meal. The id is MealEntry.remoteID.
create table if not exists public.meals (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  eaten_at timestamptz not null,
  meal text not null check (meal in ('breakfast', 'lunch', 'dinner', 'snacks')),
  name text not null check (char_length(name) <= 200),
  portion text not null default '' check (char_length(portion) <= 200),
  calories integer not null check (calories >= 0),
  carbs double precision not null default 0 check (carbs >= 0),      -- grams
  protein double precision not null default 0 check (protein >= 0),
  fat double precision not null default 0 check (fat >= 0),
  is_favorite boolean not null default false,
  updated_at timestamptz not null default now()
);
create index if not exists meals_user_time on public.meals (user_id, eaten_at desc);

-- DayLog: the water of one day. One row per day.
create table if not exists public.water_days (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  day date not null,                                -- the day on the person's phone
  milliliters integer not null check (milliliters >= 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, day)
);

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
    'profiles', 'fasts', 'meals', 'water_days', 'weight_entries'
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
