-- Daily Dots: the Supabase tables for everything the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.

-- 1. One row per user: the answers of the first run, and the app's settings. ----------------------------

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  profile_name text not null default '',        -- typed on the You tab, can stay empty
  goals text[] not null default '{}',           -- energy, calm, focus, movement, home
  -- The other answers stay as they were given. The habit itself is a row in "habits" and can change later.
  first_habit text,                             -- the name of a habit from the app's list, or "own"
  first_days text,                              -- weekdays as digits, 0 is Sunday: "0123456"
  first_time text,                              -- morning, afternoon, evening, anytime
  obstacle text,                                -- tooBig, forget, missed, bored
  first_ink text,                               -- 0 to 7, as habits.color_index
  -- Settings that should follow the person to a new phone.
  appearance text not null default 'system' check (appearance in ('system', 'light', 'dark')),
  reminders_enabled boolean not null default false,
  tip_done boolean not null default false,      -- true after the first day was printed
  created_at timestamptz not null default now(),  -- the end of the onboarding
  updated_at timestamptz not null default now()
);

-- 2. Habits and their days. ------------------------------------------------------------------------------

-- Habit: one habit. The id is the app's Habit.id, which also decides the second ink of its prints.
create table if not exists public.habits (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null,
  icon text not null,                           -- the picture's name in the app, for example "habit-water"
  color_index smallint not null check (color_index between 0 and 7),
  note text not null default '',
  kind text not null default 'build' check (kind in ('build', 'quit')),
  goal integer not null default 1 check (goal >= 0),  -- the goal of a day, or the most a day for "quit"
  unit text not null default '',                -- "glasses", "min"; empty is a plain count
  days smallint[] not null default '{0,1,2,3,4,5,6}',  -- weekdays it is due, 0 is Sunday
  past_days text not null default '',           -- the weekdays before each change: "2027-01-04:135;2027-02-01:0123456"
  time_of_day text not null default 'anytime' check (time_of_day in ('anytime', 'morning', 'afternoon', 'evening')),
  reminder text not null default '' check (reminder ~ '^(([01][0-9]|2[0-3]):[0-5][0-9])?$'),  -- "08:30", or empty for none
  shows_memo boolean not null default false,
  is_hidden boolean not null default false,
  is_archived boolean not null default false,
  in_group boolean not null default false,      -- compared with its own weeks on Progress
  sort_order integer not null default 0,
  created_at timestamptz not null,              -- days before it never count as missed
  updated_at timestamptz not null default now()
);
create index if not exists habits_user_order on public.habits (user_id, sort_order);

-- Completion: one day of one habit. The prints are not saved: the app counts them from these days.
create table if not exists public.completions (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  habit_id uuid not null,                       -- habits.id
  day date not null,                            -- the day on the person's phone
  value integer not null default 0 check (value >= 0),
  skipped boolean not null default false,
  goal integer check (goal >= 0),               -- the goal on that day; empty when nothing was counted
  memo text not null default '',
  created_at timestamptz not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, habit_id, day)
);

-- 3. Moods. Private: read SETUP.md before you send them. ---------------------------------------------------

-- MoodEntry: one mood with its reasons.
create table if not exists public.mood_entries (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  date timestamptz not null,
  mood smallint not null check (mood between 0 and 5),  -- 0 great, 1 good, 2 calm, 3 tired, 4 sad, 5 angry
  feelings text[] not null default '{}',
  impacts text[] not null default '{}',
  note text not null default '',
  updated_at timestamptz not null default now()
);
create index if not exists mood_entries_user_date on public.mood_entries (user_id, date desc);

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
  foreach t in array array['profiles', 'habits', 'completions', 'mood_entries'] loop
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
