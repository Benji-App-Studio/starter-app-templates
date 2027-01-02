-- Dayline: the Supabase tables for everything the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.

-- 1. One row per user: the answers of the first run and the app's settings. ----------------------------------

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  wake_minute smallint not null default 420 check (wake_minute between 0 and 1439),   -- 420 is 7:00 AM
  bed_minute smallint not null default 1380 check (bed_minute between 0 and 2879),    -- past 1440 is after midnight
  day_limit_minutes smallint not null default 360 check (day_limit_minutes between 0 and 1440),
  first_weekday smallint not null default 1 check (first_weekday between 1 and 7),    -- 1 is Sunday
  reminders boolean not null default true,
  default_alerts text[] not null default '{}',       -- start, end, before-30 (minutes)
  color text not null default 'indigo' check (color in ('coral', 'apricot', 'butter', 'sage', 'indigo', 'teal', 'plum')),
  look text not null default 'system' check (look in ('system', 'light', 'dark')),
  onboarding_done_at timestamptz not null default now(),  -- the app never sends it, so the first date stays
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Everything on the line and in the basket. --------------------------------------------------------------

-- PlannerTask: one thing. A repeating thing is one row for all its days.
-- Days are the days on the person's own calendar, without a time zone. Times are minutes from the start of that
-- day and may pass 1440: 1470 is half past midnight, and still belongs to the evening before.
create table if not exists public.things (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  title text not null check (char_length(title) <= 1000),
  symbol text not null default 'checkmark',          -- the SF Symbol of its sign
  color text not null default 'indigo' check (color in ('coral', 'apricot', 'butter', 'sage', 'indigo', 'teal', 'plum')),
  post text check (post in ('rise', 'windDown')),    -- the two ends of the day; null for everything else
  day date,                                          -- null: it is in the basket and has no time yet
  start_minute smallint not null default 540 check (start_minute >= 0),
  minutes integer not null default 30 check (minutes >= 0),
  repeats text not null default 'once' check (repeats in ('once', 'daily', 'weekly', 'monthly')),
  day_of_month smallint check (day_of_month between 1 and 31),  -- monthly only: 31 comes on the last day of a shorter month
  last_day date,                                     -- the last day of a repeat; null repeats for good
  skipped_days date[] not null default '{}',         -- days on which a repeating thing was taken off the line
  done_days date[] not null default '{}',            -- days on which it was folded
  done_in_basket boolean not null default false,     -- done without ever getting a time
  steps jsonb not null default '[]' check (jsonb_typeof(steps) = 'array'),             -- [{"id", "title", "done"}]
  step_ticks jsonb not null default '{}' check (jsonb_typeof(step_ticks) = 'object'),  -- repeats only: {"2027-01-31": [step ids]}
  alerts text[] not null default '{}',               -- start, end, before-30 (minutes)
  note text not null default '' check (char_length(note) <= 20000),
  made_at timestamptz not null,
  updated_at timestamptz not null default now()
);
create index if not exists things_user_day on public.things (user_id, day);

-- 3. Who may read and change what. ------------------------------------------------------------------------

create or replace function public.set_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  return new;
end $$;

-- The same rules on every table. When you add a table, add its name to this list and run the file again.
do $$
declare t text;
begin
  foreach t in array array['profiles', 'things'] loop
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
