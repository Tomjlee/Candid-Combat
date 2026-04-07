-- Phase 1: Expand schema safely without dropping existing data.
-- This migration is designed to run against the earlier MVP schema.

create extension if not exists "pgcrypto";

-- New core tables for normalized combat sports model.
create table if not exists public.promotions (
  id uuid primary key default gen_random_uuid(),
  external_id text unique,
  name text not null,
  sport_type text not null default 'mma',
  created_at timestamptz not null default now()
);

create table if not exists public.fighters (
  id uuid primary key default gen_random_uuid(),
  external_id text unique,
  full_name text not null,
  nickname text,
  country text,
  created_at timestamptz not null default now()
);

-- Profiles updates.
alter table public.profiles add column if not exists is_banned boolean not null default false;

-- Keep banned_until for backward compatibility if present.
do $$
begin
  if exists (
    select 1
    from information_schema.columns
    where table_schema = 'public'
      and table_name = 'profiles'
      and column_name = 'banned_until'
  ) then
    execute 'update public.profiles set is_banned = true where banned_until is not null and banned_until > now()';
  end if;
end $$;

-- Events table evolution.
alter table public.events add column if not exists external_id text;
alter table public.events add column if not exists promotion_id uuid references public.promotions(id) on delete set null;
alter table public.events add column if not exists name text;
alter table public.events add column if not exists venue_name text;
alter table public.events add column if not exists city text;
alter table public.events add column if not exists country text;
alter table public.events add column if not exists start_time timestamptz;
alter table public.events add column if not exists main_image_url text;
alter table public.events add column if not exists updated_at timestamptz not null default now();

-- Bouts table evolution.
alter table public.bouts add column if not exists external_id text;
alter table public.bouts add column if not exists fighter_red_id uuid references public.fighters(id) on delete set null;
alter table public.bouts add column if not exists fighter_blue_id uuid references public.fighters(id) on delete set null;
alter table public.bouts add column if not exists bout_order integer;
alter table public.bouts add column if not exists is_main_event boolean not null default false;
alter table public.bouts add column if not exists result_text text;
alter table public.bouts add column if not exists winner_fighter_id uuid references public.fighters(id) on delete set null;
alter table public.bouts add column if not exists scheduled_rounds integer;
alter table public.bouts add column if not exists current_round integer;
alter table public.bouts add column if not exists round_time_display text;
alter table public.bouts add column if not exists updated_at timestamptz not null default now();

-- Live updates evolution.
alter table public.live_updates add column if not exists source_type text not null default 'system';
alter table public.live_updates add column if not exists provider_timestamp timestamptz;

-- Comments evolution.
alter table public.comments add column if not exists parent_comment_id uuid references public.comments(id) on delete set null;
alter table public.comments add column if not exists status text;
alter table public.comments add column if not exists like_count integer not null default 0;
alter table public.comments add column if not exists updated_at timestamptz not null default now();

-- Comment reports evolution.
alter table public.comment_reports add column if not exists reason_code text;

-- Event follows evolution.
alter table public.event_follows add column if not exists id uuid default gen_random_uuid();

-- Notification tokens: create new canonical table, keep old one intact for backfill.
create table if not exists public.notification_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  expo_push_token text not null unique,
  platform text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
