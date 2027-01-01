-- Sipwell: the Supabase tables for everything the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.

-- 1. One row per user: the answers behind the goal, and the app's settings. ------------------------------
-- Private: sex can say "pregnant", and the weight is about a person's health. Read SETUP.md before you send them.

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  sex text check (sex in ('female', 'male', 'pregnant', 'breastfeeding', 'unspecified')),
  weight_kg smallint check (weight_kg between 1 and 500),   -- always kilograms
  activity text check (activity in ('low', 'medium', 'high')),
  weather text check (weather in ('hot', 'warm', 'temperate', 'cold')),
  custom_goal_ml integer check (custom_goal_ml > 0),        -- the person's own number; empty: the app works the goal out
  -- Settings that should follow the person to a new phone.
  volume_unit text not null default 'ml' check (volume_unit in ('ml', 'oz')),
  weight_unit text not null default 'kg' check (weight_unit in ('kg', 'lbs')),
  appearance text not null default 'system' check (appearance in ('system', 'light', 'dark')),
  reminders_enabled boolean not null default false,
  smart_reminders boolean not null default true,            -- "Only when I forget"
  reminder_start_minute smallint not null default 480 check (reminder_start_minute between 0 and 1439),  -- waking up, minutes after midnight
  reminder_end_minute smallint not null default 1320 check (reminder_end_minute between 0 and 1439),     -- going to sleep; smaller than the start: after midnight
  reminder_interval smallint not null default 120 check (reminder_interval > 0),                         -- minutes
  reminder_days smallint[] not null default '{1,2,3,4,5,6,7}',                                           -- 1 is Sunday
  moving_water boolean not null default true,
  haptics boolean not null default true,
  created_at timestamptz not null default now(),            -- the end of the onboarding
  updated_at timestamptz not null default now()
);

-- 2. Drinks and the goal of each day. --------------------------------------------------------------------

-- Drink: one drink that was poured. The id is the app's Drink.remoteID.
create table if not exists public.drinks (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  day date not null,                            -- the day on the person's phone
  amount_ml integer not null check (amount_ml > 0),
  logged_at timestamptz not null,
  -- Copied from the drink in the list when it was poured, so a later change never changes the past.
  beverage_id text not null,                    -- "water", "coffee" … or "custom-…"
  name text not null,
  color integer not null,                       -- 0xRRGGBB as a number
  cup text not null,
  hydration smallint not null check (hydration between 0 and 100),  -- the percent that counts as water
  caffeine_mg integer not null default 0 check (caffeine_mg >= 0),
  sugary boolean not null default false,
  alcohol boolean not null default false,
  updated_at timestamptz not null default now()
);
create index if not exists drinks_user_day on public.drinks (user_id, day desc);

-- DayGoal: the goal that applied on a day, so an old full glass stays full after the goal changes.
create table if not exists public.day_goals (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  day date not null,
  goal_ml integer not null check (goal_ml > 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, day)
);

-- Beverage: a drink of the list that the person made or changed. The ones nobody touched are in the app.
create table if not exists public.beverages (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id text not null,                             -- "water" … or "custom-…"
  name text not null,
  size_ml integer not null check (size_ml > 0),
  hydration smallint not null check (hydration between 0 and 100),
  caffeine_mg integer not null default 0 check (caffeine_mg >= 0),
  sugary boolean not null default false,
  alcohol boolean not null default false,
  cup text not null,
  color integer not null,
  on_today boolean not null default true,       -- one of the cups on Today
  sort_order integer not null default 0,
  is_free boolean not null default false,
  is_custom boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);

-- 3. Friends, the challenge and the letters: one row per user. -------------------------------------------

create table if not exists public.rewards (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  friends text[] not null default '{pip}',      -- in the order they came
  active_friend text not null default 'pip',
  last_friend_day date,                         -- one friend a day
  challenge text,                               -- the one that runs now
  challenge_start date,
  finished_challenges text[] not null default '{}',
  read_letters text[] not null default '{}',
  updated_at timestamptz not null default now()
);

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
  foreach t in array array['profiles', 'drinks', 'day_goals', 'beverages', 'rewards'] loop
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
