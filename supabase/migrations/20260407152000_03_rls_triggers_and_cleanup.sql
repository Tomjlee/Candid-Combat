-- Phase 3: RLS, moderation helpers, updated_at triggers, and safe cleanup.

-- Ensure RLS is enabled everywhere.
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

-- Drop legacy policies first so this migration is repeatable.
drop policy if exists "profiles are public readable" on public.profiles;
drop policy if exists "users can update own profile" on public.profiles;
drop policy if exists "events readable by everyone" on public.events;
drop policy if exists "bouts readable by everyone" on public.bouts;
drop policy if exists "updates readable by everyone" on public.live_updates;
drop policy if exists "comments readable when visible" on public.comments;
drop policy if exists "users can create own comment" on public.comments;
drop policy if exists "users can delete own comment" on public.comments;
drop policy if exists "users can create reports" on public.comment_reports;
drop policy if exists "users can view own reports" on public.comment_reports;
drop policy if exists "users can follow events" on public.event_follows;
do $$
begin
  if to_regclass('public.user_push_tokens') is not null then
    execute 'drop policy if exists "users can save own push token" on public.user_push_tokens';
  end if;
end $$;

drop policy if exists "profiles are public readable" on public.profiles;
drop policy if exists "promotions are public readable" on public.promotions;
drop policy if exists "events are public readable" on public.events;
drop policy if exists "fighters are public readable" on public.fighters;
drop policy if exists "bouts are public readable" on public.bouts;
drop policy if exists "live updates are public readable" on public.live_updates;
drop policy if exists "active comments are public readable" on public.comments;
drop policy if exists "authenticated non-banned users can post comments" on public.comments;
drop policy if exists "users can edit own active comments" on public.comments;
drop policy if exists "users can report comments" on public.comment_reports;
drop policy if exists "users can read own reports" on public.comment_reports;
drop policy if exists "users manage own follows" on public.event_follows;
drop policy if exists "users manage own notification tokens" on public.notification_tokens;
drop policy if exists "moderators can update comment status" on public.comments;
drop policy if exists "moderators can read report queue" on public.comment_reports;
drop policy if exists "moderators can review reports" on public.comment_reports;

-- Canonical policies.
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

-- updated_at helper triggers.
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

-- Keep auth user profile trigger up to date.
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

-- Cleanup legacy columns only if they still exist.
alter table public.events drop column if exists title;
alter table public.events drop column if exists promotion;
alter table public.events drop column if exists location;
alter table public.events drop column if exists starts_at;
alter table public.events drop column if exists external_source_id;

alter table public.bouts drop column if exists card_order;
alter table public.bouts drop column if exists fighter_a_name;
alter table public.bouts drop column if exists fighter_b_name;
alter table public.bouts drop column if exists result_method;
alter table public.bouts drop column if exists winner_name;

alter table public.live_updates drop column if exists happened_at;
alter table public.live_updates drop column if exists created_by;

alter table public.comments drop column if exists is_hidden;
alter table public.comments drop column if exists hidden_by;
alter table public.comments drop column if exists hidden_reason;

alter table public.comment_reports drop column if exists reason;
alter table public.comment_reports drop column if exists handled_by;
alter table public.comment_reports drop column if exists handled_at;

-- If legacy push token table exists, keep as backup or drop after verification.
-- drop table if exists public.user_push_tokens;
