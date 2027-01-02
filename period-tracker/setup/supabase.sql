-- Petalday: the Supabase tables for the copy that a person can turn on.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.

-- Not here on purpose: the sex life, the question about the pill and other hormones, and the year of birth. They stay on
-- the phone. People under 16 have no copy at all. See SETUP.md.

-- 1. One row per user: the answers of the first start and the settings. --------------------------------------

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  goal text not null default 'trackPeriod' check (goal in ('trackPeriod', 'conceive', 'pregnancy')),
  is_regular text check (is_regular in ('yes', 'no', 'unknown')),  -- "about the same each time?", null when it was not asked
  usual_symptoms text[] not null default '{}',      -- what often comes before a period, ids of CycleConfig.pmsOptions
  period_length smallint not null default 5 check (period_length between 1 and 31),
  cycle_length smallint not null default 28 check (cycle_length between 1 and 120),
  running_since date,                               -- first day of a period that has not ended, null without one
  shows_fertile boolean not null default true,
  is_metric boolean not null default true,          -- how numbers are shown; the tables are always metric
  shows_posy boolean not null default true,
  sky text not null default 'blossom',              -- the ids of HomeTheme
  appearance text not null default 'system',        -- system, light, dark
  period_reminder boolean not null default false,
  reminder_lead_days smallint not null default 2 check (reminder_lead_days between 0 and 31),
  fertile_reminder boolean not null default false,
  daily_reminder boolean not null default false,
  reminder_hour smallint not null default 20 check (reminder_hour between 0 and 23),
  quiet_reminders boolean not null default true,
  created_at timestamptz not null default now(),    -- when the copy was turned on; the app never sends it
  updated_at timestamptz not null default now()
);

-- 2. One row per day that has something on it. ---------------------------------------------------------------

-- DayLog. An emptied day is deleted here too.
create table if not exists public.days (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  day date not null,                                -- the day on the person's phone
  is_period boolean not null default false,
  flow smallint not null default 0 check (flow between 0 and 4),  -- 0 not said, 1 light, 4 very heavy
  symptoms jsonb not null default '{}'::jsonb check (jsonb_typeof(symptoms) = 'object'),  -- {"cramps": 3}, 1 a little, 4 very strong
  moods text[] not null default '{}',               -- the ids of CycleConfig.moods
  routines text[] not null default '{}',            -- the ids of RoutineLibrary that were finished
  note text not null default '',
  water_glasses smallint not null default 0 check (water_glasses >= 0),
  weight_kg double precision check (weight_kg > 0), -- always kilograms
  temperature_c double precision check (temperature_c > 0),  -- always Celsius
  updated_at timestamptz not null default now(),
  primary key (user_id, day)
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
  foreach t in array array['profiles', 'days'] loop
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

-- 4. Delete the copy. The app calls it when somebody turns the copy off or deletes everything. ---------------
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
