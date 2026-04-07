create extension if not exists "pgcrypto";

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique,
  avatar_url text,
  created_at timestamptz not null default now(),
  is_banned boolean not null default false,
  role text not null default 'user' check (role in ('user', 'moderator', 'admin'))
);

create table if not exists public.promotions (
  id uuid primary key default gen_random_uuid(),
  external_id text unique,
  name text not null,
  sport_type text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  external_id text unique,
  promotion_id uuid references public.promotions(id) on delete set null,
  name text not null,
  sport_type text not null,
  venue_name text,
  city text,
  country text,
  start_time timestamptz not null,
  status text not null default 'scheduled' check (status in ('scheduled', 'live', 'completed', 'canceled')),
  main_image_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.fighters (
  id uuid primary key default gen_random_uuid(),
  external_id text unique,
  full_name text not null,
  nickname text,
  country text,
  created_at timestamptz not null default now()
);

create table if not exists public.bouts (
  id uuid primary key default gen_random_uuid(),
  external_id text unique,
  event_id uuid not null references public.events(id) on delete cascade,
  fighter_red_id uuid references public.fighters(id) on delete set null,
  fighter_blue_id uuid references public.fighters(id) on delete set null,
  weight_class text,
  bout_order integer not null,
  is_main_event boolean not null default false,
  status text not null default 'scheduled' check (status in ('scheduled', 'live', 'completed')),
  result_text text,
  winner_fighter_id uuid references public.fighters(id) on delete set null,
  scheduled_rounds integer,
  current_round integer,
  round_time_display text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (event_id, bout_order)
);

create table if not exists public.live_updates (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events(id) on delete cascade,
  bout_id uuid references public.bouts(id) on delete set null,
  source_type text not null default 'system' check (source_type in ('system', 'provider', 'manual')),
  update_type text not null,
  body text not null,
  provider_timestamp timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  parent_comment_id uuid references public.comments(id) on delete set null,
  body text not null check (char_length(body) between 1 and 1200),
  status text not null default 'active' check (status in ('active', 'hidden', 'deleted')),
  like_count integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.comment_reports (
  id uuid primary key default gen_random_uuid(),
  comment_id uuid not null references public.comments(id) on delete cascade,
  reporter_user_id uuid not null references public.profiles(id) on delete cascade,
  reason_code text not null check (reason_code in ('spam', 'abuse', 'hate', 'spoilers', 'other')),
  details text,
  status text not null default 'open' check (status in ('open', 'reviewed', 'dismissed', 'actioned')),
  created_at timestamptz not null default now()
);

create table if not exists public.event_follows (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (user_id, event_id)
);

create table if not exists public.notification_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  expo_push_token text not null unique,
  platform text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_events_status_start_time on public.events (status, start_time);
create index if not exists idx_bouts_event_bout_order on public.bouts (event_id, bout_order);
create index if not exists idx_live_updates_event_created_at on public.live_updates (event_id, created_at desc);
create index if not exists idx_comments_event_created_at on public.comments (event_id, created_at desc);
create index if not exists idx_comment_reports_status_created_at on public.comment_reports (status, created_at desc);
create index if not exists idx_event_follows_user_created_at on public.event_follows (user_id, created_at desc);

alter publication supabase_realtime add table public.comments;
alter publication supabase_realtime add table public.live_updates;

alter table public.profiles enable row level security;
alter table public.promotions enable row level security;
alter table public.events enable row level security;
alter table public.fighters enable row level security;
alter table public.bouts enable row level security;
alter table public.live_updates enable row level security;
alter table public.comments enable row level security;
alter table public.comment_reports enable row level security;
alter table public.event_follows enable row level security;
alter table public.notification_tokens enable row level security;

create policy "profiles are public readable" on public.profiles
for select using (true);

create policy "users can update own profile" on public.profiles
for update using (auth.uid() = id);

create policy "promotions are public readable" on public.promotions for select using (true);
create policy "events are public readable" on public.events for select using (true);
create policy "fighters are public readable" on public.fighters for select using (true);
create policy "bouts are public readable" on public.bouts for select using (true);
create policy "live updates are public readable" on public.live_updates for select using (true);

create policy "active comments are public readable" on public.comments
for select using (status = 'active');

create policy "authenticated non-banned users can post comments" on public.comments
for insert with check (
  auth.uid() = user_id
  and exists (
    select 1
    from public.profiles p
    where p.id = auth.uid()
      and p.is_banned = false
  )
);

create policy "users can edit own active comments" on public.comments
for update using (auth.uid() = user_id)
with check (auth.uid() = user_id);

create policy "users can report comments" on public.comment_reports
for insert with check (auth.uid() = reporter_user_id);

create policy "users can read own reports" on public.comment_reports
for select using (auth.uid() = reporter_user_id);

create policy "users manage own follows" on public.event_follows
for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "users manage own notification tokens" on public.notification_tokens
for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create or replace function public.is_moderator_or_admin()
returns boolean
language sql
stable
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = auth.uid()
      and p.role in ('moderator', 'admin')
  );
$$;

create policy "moderators can update comment status" on public.comments
for update using (public.is_moderator_or_admin());

create policy "moderators can read report queue" on public.comment_reports
for select using (public.is_moderator_or_admin());

create policy "moderators can review reports" on public.comment_reports
for update using (public.is_moderator_or_admin());

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_events_updated_at on public.events;
create trigger trg_events_updated_at
before update on public.events
for each row execute function public.set_updated_at();

drop trigger if exists trg_bouts_updated_at on public.bouts;
create trigger trg_bouts_updated_at
before update on public.bouts
for each row execute function public.set_updated_at();

drop trigger if exists trg_comments_updated_at on public.comments;
create trigger trg_comments_updated_at
before update on public.comments
for each row execute function public.set_updated_at();

drop trigger if exists trg_notification_tokens_updated_at on public.notification_tokens;
create trigger trg_notification_tokens_updated_at
before update on public.notification_tokens
for each row execute function public.set_updated_at();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
as $$
begin
  insert into public.profiles (id, username)
  values (new.id, new.raw_user_meta_data ->> 'username')
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- TODO(sports-api): add ingestion functions/jobs to upsert promotions, events, fighters, bouts, and live updates.
-- TODO(sports-api): add server-side function to send push notifications for followed events when status changes.
