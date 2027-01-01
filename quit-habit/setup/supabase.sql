-- Clearstreak: the Supabase tables for everything the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.
-- Almost every table here tells about an addiction or a mood: read the privacy part of SETUP.md before you send them.

-- 1. One row per user: the onboarding answers and the app's settings. -------------------------------------

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  -- The onboarding answers (UserProfile).
  name text not null default '' check (char_length(name) <= 80),
  identity text check (identity in ('woman', 'man', 'nonBinary', 'other')),
  birth_year smallint check (birth_year between 1900 and 2100),
  reason text check (reason in ('health', 'family', 'wellBeing', 'money', 'child', 'freedom')),
  fears text[] not null default '{}',              -- weightGain, cravings, stress, lowMood, focus, withdrawal, social, failure
  timing text check (timing in ('now', 'soon', 'alreadyQuit', 'unsure')),
  quit_date timestamptz,                            -- empty while the person has not picked a day
  started_age text check (started_age in ('under18', 'from18', 'from25', 'from35', 'from50', 'over65')),
  tries text check (tries in ('never', 'fewTimes', 'manyTimes')),
  last_challenge text check (last_challenge in ('confidence', 'negativeEvents', 'positiveEvents', 'support', 'socialPressure')),
  per_day smallint not null default 10 check (per_day between 1 and 200),
  per_pack smallint not null default 20 check (per_pack between 1 and 100),
  pack_cost numeric(10, 2) not null default 10 check (pack_cost >= 0),
  currency_code text not null default 'USD' check (char_length(currency_code) = 3),
  affirmation text not null default '' check (char_length(affirmation) <= 200),  -- the person's own sentence
  joined_at timestamptz,                            -- when the onboarding ended
  -- Settings that should follow the person to a new phone (AppModel, AvatarStyle, ReminderSettings).
  appearance text not null default 'light' check (appearance in ('light', 'dark', 'system')),
  avatar_character text not null default 'drop',    -- drop, leaf, moon, peach, pebble, flower
  avatar_background text not null default 'sky',    -- sky, mint, butter, blush, lilac, peach, cloud
  avatar_accessory text not null default 'none',    -- none, crown, partyHat, bowTie, headphones
  reminder_on boolean not null default false,
  reminder_hour smallint not null default 9 check (reminder_hour between 0 and 23),
  reminder_minute smallint not null default 0 check (reminder_minute between 0 and 59),
  reminder_prompt_shown boolean not null default false,
  avatar_tip boolean not null default false,        -- the "customize your avatar" bubble still shows
  seen_goals text[] not null default '{}',         -- goals that were celebrated: the points and the level count them
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. The diary. The id of each row is the remoteID that you add to the model. ------------------------------

-- CheckIn: one daily check-in.
create table if not exists public.check_ins (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  date timestamptz not null,
  emotion text check (emotion in ('anger', 'disgust', 'enjoyment', 'calm', 'fear', 'sadness')),  -- empty: "indifferent today"
  details text[] not null default '{}',            -- up to three finer words
  because text not null default '',
  confidence smallint check (confidence between 1 and 5),  -- empty: "I prefer not to answer today"
  updated_at timestamptz not null default now()
);
create index if not exists check_ins_user_date on public.check_ins (user_id, date desc);

-- CravingLog: one craving, with what the person did instead.
create table if not exists public.craving_logs (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  date timestamptz not null,
  strength smallint not null check (strength between 1 and 5),
  mood text check (mood in ('stressed', 'lonely', 'happy', 'bored', 'excited', 'down', 'angry', 'anxious')),
  context text check (context in ('wakingUp', 'coffee', 'afterMeal', 'alcohol', 'party', 'friends', 'work', 'breakTime', 'driving', 'phone', 'home', 'boredom', 'conflict')),
  strategy text check (strategy in ('letGo', 'motivated', 'breathe', 'water', 'aware', 'smoke')),
  strength_after smallint check (strength_after between 1 and 5),
  overcome boolean not null,
  updated_at timestamptz not null default now()
);
create index if not exists craving_logs_user_date on public.craving_logs (user_id, date desc);

-- Slip: "I smoked", how many, and if the counter started again.
create table if not exists public.slips (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  date timestamptz not null,
  count smallint not null check (count between 1 and 40),
  note text not null default '',
  restarted boolean not null default false,
  previous_quit_date timestamptz,
  updated_at timestamptz not null default now()
);
create index if not exists slips_user_date on public.slips (user_id, date desc);

-- BreathSession: a breathing exercise that was finished.
create table if not exists public.breath_sessions (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  date timestamptz not null,
  exercise text not null check (exercise in ('calm', 'energy', 'heal', 'focus')),
  seconds integer not null check (seconds >= 0),
  updated_at timestamptz not null default now()
);
create index if not exists breath_sessions_user_date on public.breath_sessions (user_id, date desc);

-- Substitute: gum, lozenges, patches or an e-cigarette. Its cost comes off the money saved. One row for each kind.
create table if not exists public.substitutes (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  kind text not null check (kind in ('gum', 'lozenge', 'patch', 'eCigarette')),
  created_at timestamptz not null,                  -- the cost is counted from here
  strength text not null default '',
  per_pack smallint not null check (per_pack > 0),
  pack_cost numeric(10, 2) not null check (pack_cost >= 0),
  per_day smallint not null check (per_day between 1 and 60),
  name text not null default '',
  updated_at timestamptz not null default now(),
  primary key (user_id, kind)
);

-- Memory: a note for the diary.
create table if not exists public.memories (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  date timestamptz not null,
  text text not null,
  mood text check (mood in ('stressed', 'lonely', 'happy', 'bored', 'excited', 'down', 'angry', 'anxious')),
  updated_at timestamptz not null default now()
);
create index if not exists memories_user_date on public.memories (user_id, date desc);

-- CirclePost: a post in the Circle. Nobody but the writer sees it, in the app and here.
create table if not exists public.circle_posts (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  date timestamptz not null,
  title text not null,
  body text not null,
  category text not null check (category in ('journey', 'cravings', 'tips', 'wins', 'questions')),
  liked boolean not null default false,             -- the writer's own heart
  updated_at timestamptz not null default now()
);
create index if not exists circle_posts_user_date on public.circle_posts (user_id, date desc);

-- 3. Goals, trophies and reading. ------------------------------------------------------------------------

-- Challenge: save a budget, or reach a date. Exactly one of budget and target_date is filled in.
create table if not exists public.challenges (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  created_at timestamptz not null,
  name text not null,
  kind text not null check (kind in ('budget', 'date')),
  budget numeric(12, 2) check (budget >= 0),
  target_date timestamptz,
  symbol text not null default 'star',              -- an SF Symbol
  effort smallint not null check (effort >= 0),     -- the number of the answer, from 0
  confidence smallint not null check (confidence >= 0),
  why text not null default '',
  first_step text not null default '',
  updated_at timestamptz not null default now()
);
create index if not exists challenges_user_created_at on public.challenges (user_id, created_at desc);

-- TrophyUnlock: a trophy that was won. Each one is won once.
create table if not exists public.trophy_unlocks (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  trophy_id text not null,                          -- a case of Trophy, for example freshStart
  date timestamptz not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, trophy_id)
);

-- ArticleRead: an Explore article that was marked as read.
create table if not exists public.article_reads (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  article_id text not null,                         -- an id from ExploreLibrary
  date timestamptz not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, article_id)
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
  foreach t in array array[
    'profiles', 'check_ins', 'craving_logs', 'slips', 'breath_sessions', 'substitutes',
    'memories', 'circle_posts', 'challenges', 'trophy_unlocks', 'article_reads'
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
