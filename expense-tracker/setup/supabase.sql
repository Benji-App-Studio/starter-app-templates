-- Tallyo: the Supabase tables for everything the app saves.
-- Run the whole file once in your own project: Supabase › SQL Editor › New query › paste › Run.
-- It is safe to run again: it only adds what is missing and never deletes data.
-- Every row belongs to one signed-in user, and the rules at the end let that user alone see or change it.

-- 1. One row per user: the answers of the first run and the app's settings. ----------------------------------

create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  currency text not null default 'USD' check (char_length(currency) = 3),  -- ISO code. The app shows one currency
  period text not null default 'month' check (period in ('day', 'week', 'fortnight', 'month', 'year')),
  month_start_day smallint not null default 1 check (month_start_day between 1 and 31),
  first_weekday smallint not null default 1 check (first_weekday between 1 and 7),  -- 1 is Sunday
  second_week_first boolean not null default false,  -- two-week periods start one week later
  fixed_sum numeric(16, 2) check (fixed_sum >= 0),   -- null when the budget is what the envelopes hold together
  carry_over boolean not null default false,
  saves_for text,                                    -- the goal of the first run: Vacation, Wedding, ...
  usual_account_id uuid,
  paid_by_default boolean not null default true,
  shows_decimals boolean not null default true,
  onboarding_done_at timestamptz not null default now(),  -- the app never sends it, so the first date stays
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. The envelopes and the accounts. ------------------------------------------------------------------------

-- Category: a category of spending or income. With a budget it is an envelope.
create table if not exists public.categories (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  kind text not null check (kind in ('expense', 'income')),
  name text not null check (char_length(name) <= 100),
  symbol text not null default 'tag',                -- the SF Symbol of its icon
  color smallint not null default 0 check (color between 0 and 7),
  position integer not null default 0,
  budget numeric(16, 2) check (budget >= 0),         -- for one period; null when it is not an envelope
  updated_at timestamptz not null default now()
);
create index if not exists categories_user on public.categories (user_id, position);

-- Account: where money is. A debt starts below zero.
create table if not exists public.accounts (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (char_length(name) <= 100),
  kind text not null,                                -- checking, savings, homeLoan, ... (AccountType.swift)
  opening_balance numeric(16, 2) not null default 0,
  goal numeric(16, 2),                               -- what to save, or how big the loan was
  position integer not null default 0,
  opened_at timestamptz not null,
  updated_at timestamptz not null default now()
);
create index if not exists accounts_user on public.accounts (user_id, position);

-- 3. What happens with the money. ---------------------------------------------------------------------------

-- Entry: money out, money in, or money from one account to another. The amount is never below zero; kind says
-- which way it goes. The category and account ids are plain ids on purpose: an entry may arrive before its
-- account when the connection was gone for a while.
create table if not exists public.entries (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  kind text not null check (kind in ('expense', 'income', 'transfer')),
  amount numeric(16, 2) not null check (amount >= 0),
  day date not null,                                 -- the day on the person's own calendar
  at timestamptz not null,
  category_id uuid,                                  -- null for a transfer, or when the category was deleted
  account_id uuid,
  to_account_id uuid,                                -- only for a transfer
  repeats text not null default 'never' check (repeats in ('never', 'daily', 'weekly', 'fortnightly', 'monthly')),
  series_id uuid,                                    -- the same for all entries of one repeating series
  written_until timestamptz,                         -- the series goes on after this moment
  paid boolean not null default true,
  note text not null default '' check (char_length(note) <= 2000),
  written_at timestamptz not null,
  updated_at timestamptz not null default now()
);
create index if not exists entries_user_day on public.entries (user_id, day desc);
create index if not exists entries_user_account on public.entries (user_id, account_id);

-- EnvelopeMove: money put from one envelope into another, for the period of its day.
create table if not exists public.envelope_moves (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  from_category_id uuid not null,
  to_category_id uuid not null,
  amount numeric(16, 2) not null check (amount > 0),
  day date not null,
  updated_at timestamptz not null default now()
);
create index if not exists envelope_moves_user_day on public.envelope_moves (user_id, day desc);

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
    'profiles', 'categories', 'accounts', 'entries', 'envelope_moves'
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
