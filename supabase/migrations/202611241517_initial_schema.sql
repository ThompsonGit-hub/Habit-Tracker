create table public.habit_categories (
  id text primary key,
  name text not null unique,
  constraint habit_categories_id_not_blank
    check (id = btrim(id) and id <> ''),
  constraint habit_categories_name_not_blank
    check (name = btrim(name) and name <> '')
);

create table public.habits (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users (id) on delete cascade,
  category_id text not null references public.habit_categories (id)
    on update cascade on delete restrict,
  title text not null,
  description text not null default '',
  frequency text not null,
  target_days integer not null,
  streak integer not null default 0,
  created_at timestamptz not null default now(),
  constraint habits_title_length
    check (char_length(btrim(title)) between 3 and 100),
  constraint habits_frequency_allowed
    check (frequency in ('daily', 'weekly', 'monthly')),
  constraint habits_target_days_positive
    check (target_days > 0),
  constraint habits_streak_non_negative
    check (streak >= 0)
);

create table public.checkins (
  id uuid primary key default gen_random_uuid(),
  habit_id uuid not null references public.habits (id) on delete cascade,
  owner_id uuid not null references auth.users (id) on delete cascade,
  checkin_date date not null default current_date,
  created_at timestamptz not null default now(),
  constraint checkins_habit_date_unique
    unique (habit_id, checkin_date)
);

alter table public.habit_categories enable row level security;
alter table public.habits enable row level security;
alter table public.checkins enable row level security;

revoke all on table public.habit_categories from anon, authenticated;
revoke all on table public.habits from anon, authenticated;
revoke all on table public.checkins from anon, authenticated;

grant select on table public.habit_categories to anon, authenticated;

create policy "habit_categories are publicly readable"
on public.habit_categories
for select
to anon, authenticated
using (true);