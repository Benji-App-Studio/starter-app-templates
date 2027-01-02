-- Ebbly: the Supabase tables for everything the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.

-- 1. One row per user: the answers of the first run and the app's settings. ----------------------------------

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  goals text[] not null default '{}' check (goals <@ array['sleep', 'stress', 'mood', 'energy', 'health']),
  feeling text check (feeling in ('tense', 'restless', 'okay', 'calm', 'great')),  -- sensitive: how the person felt in the first run
  day_time text not null default 'morning' check (day_time in ('morning', 'afternoon', 'evening')),
  session_minutes smallint not null default 3 check (session_minutes between 1 and 60),
  favorites text[] not null default '{}',            -- ids of breaths and sets, for example box-breath
  tone text not null default 'reeds' check (tone in ('reeds', 'chime', 'bell', 'off')),
  soundscape text not null default 'tide' check (soundscape in ('tide', 'drift', 'off')),
  room text not null default 'dusk' check (room in ('dusk', 'ember', 'night')),  -- "As the app", "Lamp" and "Night"
  look text not null default 'system' check (look in ('system', 'light', 'dark')),
  haptics boolean not null default true,
  voice boolean not null default false,
  apple_health boolean not null default false,
  onboarding_done_at timestamptz not null default now(),  -- the app never sends it, so the first date stays
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. What a person does. ------------------------------------------------------------------------------------

-- BreathSession: one session of 30 seconds or more. It never changes, so the moment it started is its name.
create table if not exists public.sessions (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  started_at timestamptz not null,
  breath_id text not null,                           -- a breath or a set, for example box-breath or wind-down
  title text not null check (char_length(title) <= 200),
  seconds integer not null check (seconds >= 0),
  breaths integer not null check (breaths >= 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, started_at)
);

-- BreathTest: one long breath out. Sensitive: it is a measurement of a body.
create table if not exists public.long_breaths (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  measured_at timestamptz not null,
  seconds double precision not null check (seconds >= 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, measured_at)
);

-- Reminder: a time of day on some days of the week.
create table if not exists public.reminders (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  hour smallint not null check (hour between 0 and 23),        -- on the person's own clock, without a time zone
  minute smallint not null check (minute between 0 and 59),
  weekdays smallint[] not null default '{1,2,3,4,5,6,7}' check (weekdays <@ array[1, 2, 3, 4, 5, 6, 7]::smallint[]),  -- 1 is Sunday
  breath_id text,                                    -- null: the breath of the day
  is_on boolean not null default true,
  made_at timestamptz not null,
  updated_at timestamptz not null default now()
);
create index if not exists reminders_user on public.reminders (user_id);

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
  foreach t in array array['profiles', 'sessions', 'long_breaths', 'reminders'] loop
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
