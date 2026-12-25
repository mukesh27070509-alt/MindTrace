-- MINDTRACE — Supabase PostgreSQL Schema with Row Level Security (RLS)
-- Apply this migration in the Supabase SQL Editor or via Supabase CLI.

create extension if not exists "pgcrypto";

-- 1. User Profiles
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default 'Agent',
  goals text[] not null default '{}',
  interests text[] not null default '{}',
  daily_target_minutes integer not null default 15 check (daily_target_minutes between 5 and 120),
  total_xp integer not null default 0 check (total_xp >= 0),
  streak_days integer not null default 0 check (streak_days >= 0),
  onboarding_completed boolean not null default false,
  last_active_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Skill Progress
create table if not exists public.skill_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  skill_type text not null check (
    skill_type in ('observer', 'thinker', 'communicator', 'strategist', 'selfAwareness')
  ),
  xp integer not null default 0 check (xp >= 0),
  completed_exercises integer not null default 0 check (completed_exercises >= 0),
  updated_at timestamptz not null default now(),
  unique (user_id, skill_type)
);

-- 3. Mission Progress
create table if not exists public.mission_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  mission_id text not null,
  mission_title text not null,
  category text not null,
  score_percent integer not null check (score_percent between 0 and 100),
  xp_earned integer not null check (xp_earned >= 0),
  user_note text,
  completed_at timestamptz not null default now()
);

-- 4. Journal Entries
create table if not exists public.journal_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  title text not null,
  content text not null,
  entry_type text not null check (entry_type in ('reflection', 'observation', 'goal', 'confidence')),
  confidence_rating integer not null default 3 check (confidence_rating between 1 and 5),
  tags text[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 5. Achievements
create table if not exists public.user_achievements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  achievement_key text not null,
  unlocked_at timestamptz not null default now(),
  unique (user_id, achievement_key)
);

-- 6. AI Coach Conversations
create table if not exists public.coach_messages (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  mode text not null check (mode in ('personalCoach', 'missionGenerator')),
  role text not null check (role in ('user', 'assistant')),
  content text not null,
  suggested_mission_id text,
  created_at timestamptz not null default now()
);

-- Indexes for common user-scoped queries
create index if not exists idx_skill_progress_user_id on public.skill_progress (user_id);
create index if not exists idx_mission_progress_user_completed on public.mission_progress (user_id, completed_at desc);
create index if not exists idx_journal_entries_user_created on public.journal_entries (user_id, created_at desc);
create index if not exists idx_coach_messages_user_created on public.coach_messages (user_id, created_at asc);

-- Enable Row Level Security (RLS)
alter table public.profiles enable row level security;
alter table public.skill_progress enable row level security;
alter table public.mission_progress enable row level security;
alter table public.journal_entries enable row level security;
alter table public.user_achievements enable row level security;
alter table public.coach_messages enable row level security;

-- Owner-only policies
create policy "Users manage own profile"
  on public.profiles for all
  using (auth.uid() = id)
  with check (auth.uid() = id);

create policy "Users manage own skills"
  on public.skill_progress for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Users manage own mission progress"
  on public.mission_progress for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Users manage own journal entries"
  on public.journal_entries for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Users manage own achievements"
  on public.user_achievements for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Users manage own coach messages"
  on public.coach_messages for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
