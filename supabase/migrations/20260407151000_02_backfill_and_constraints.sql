-- Phase 2: Backfill data from old schema shape and add constraints/indexes.

-- Backfill promotions from old events.promotion values if they existed.
do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'events'
      and column_name = 'promotion'
  ) then
    insert into public.promotions (name, sport_type)
    select distinct e.promotion, coalesce(e.sport_type, 'mma')
    from public.events e
    where e.promotion is not null
      and e.promotion <> ''
    on conflict do nothing;

    update public.events e
    set promotion_id = p.id
    from public.promotions p
    where e.promotion_id is null
      and p.name = e.promotion;
  end if;
end $$;

-- Backfill events core renamed fields.
do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'events'
      and column_name = 'title'
  ) then
    execute 'update public.events set name = coalesce(name, title)';
  end if;
end $$;

do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'events'
      and column_name = 'starts_at'
  ) then
    execute 'update public.events set start_time = coalesce(start_time, starts_at)';
  end if;
end $$;

do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'events'
      and column_name = 'location'
  ) then
    execute 'update public.events set venue_name = coalesce(venue_name, location)';
  end if;
end $$;

update public.events
set status = case
  when status = 'upcoming' then 'scheduled'
  when status = 'cancelled' then 'canceled'
  else status
end
where status in ('upcoming', 'cancelled');

update public.events
set name = coalesce(name, 'Unnamed Event'),
    start_time = coalesce(start_time, now()),
    sport_type = coalesce(sport_type, 'mma');

alter table public.events
  alter column name set not null,
  alter column start_time set not null,
  alter column sport_type set not null;

alter table public.events
  drop constraint if exists events_status_check;

alter table public.events
  add constraint events_status_check
  check (status in ('scheduled', 'live', 'completed', 'canceled'));

-- Build fighter rows from old bout name columns if they exist.
do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'bouts'
      and column_name = 'fighter_a_name'
  ) then
    insert into public.fighters (full_name)
    select distinct fighter_a_name from public.bouts
    where fighter_a_name is not null and fighter_a_name <> ''
    on conflict do nothing;
  end if;
end $$;

do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'bouts'
      and column_name = 'fighter_b_name'
  ) then
    insert into public.fighters (full_name)
    select distinct fighter_b_name from public.bouts
    where fighter_b_name is not null and fighter_b_name <> ''
    on conflict do nothing;
  end if;
end $$;

-- Map old bout fields into new shape.
do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'bouts'
      and column_name = 'card_order'
  ) then
    execute 'update public.bouts set bout_order = coalesce(bout_order, card_order)';
  end if;
end $$;

do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'bouts'
      and column_name = 'result_method'
  ) then
    execute 'update public.bouts set result_text = coalesce(result_text, result_method)';
  end if;
end $$;

do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'bouts'
      and column_name = 'fighter_a_name'
  ) then
    execute '
      update public.bouts b
      set fighter_red_id = f.id
      from public.fighters f
      where b.fighter_red_id is null
        and f.full_name = b.fighter_a_name
    ';
  end if;
end $$;

do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'bouts'
      and column_name = 'fighter_b_name'
  ) then
    execute '
      update public.bouts b
      set fighter_blue_id = f.id
      from public.fighters f
      where b.fighter_blue_id is null
        and f.full_name = b.fighter_b_name
    ';
  end if;
end $$;

update public.bouts set bout_order = coalesce(bout_order, 1);
alter table public.bouts alter column bout_order set not null;

-- Live updates: carry old happened_at into provider_timestamp.
do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'live_updates'
      and column_name = 'happened_at'
  ) then
    execute 'update public.live_updates set provider_timestamp = coalesce(provider_timestamp, happened_at)';
  end if;
end $$;

-- Comments: migrate boolean visibility to status field.
do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'comments'
      and column_name = 'is_hidden'
  ) then
    execute 'update public.comments set status = case when is_hidden then ''hidden'' else ''active'' end where status is null';
  else
    execute 'update public.comments set status = coalesce(status, ''active'')';
  end if;
end $$;

alter table public.comments
  alter column status set not null;

alter table public.comments
  drop constraint if exists comments_status_check;

alter table public.comments
  add constraint comments_status_check
  check (status in ('active', 'hidden', 'deleted'));

-- Reports: move old free-text reason into reason_code.
update public.comment_reports
set reason_code = coalesce(reason_code, 'other');

alter table public.comment_reports
  alter column reason_code set not null;

alter table public.comment_reports
  drop constraint if exists comment_reports_reason_code_check;

alter table public.comment_reports
  add constraint comment_reports_reason_code_check
  check (reason_code in ('spam', 'abuse', 'hate', 'spoilers', 'other'));

update public.comment_reports
set status = case
  when status = 'resolved' then 'reviewed'
  else status
end
where status in ('resolved');

alter table public.comment_reports
  drop constraint if exists comment_reports_status_check;

alter table public.comment_reports
  add constraint comment_reports_status_check
  check (status in ('open', 'reviewed', 'dismissed', 'actioned'));

-- Ensure event_follows has single unique pair.
do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'event_follows_user_event_unique'
  ) then
    alter table public.event_follows
      add constraint event_follows_user_event_unique unique (user_id, event_id);
  end if;
end $$;

-- Backfill notification_tokens from legacy table when available.
do $$
begin
  if to_regclass('public.user_push_tokens') is not null then
    insert into public.notification_tokens (user_id, expo_push_token, platform, created_at, updated_at)
    select u.user_id, u.expo_push_token, u.platform, u.created_at, coalesce(u.created_at, now())
    from public.user_push_tokens u
    on conflict (expo_push_token) do nothing;
  end if;
end $$;

-- Realtime publications (idempotent guard).
do $$
begin
  if not exists (
    select 1
    from pg_publication_rel pr
    join pg_class c on c.oid = pr.prrelid
    join pg_namespace n on n.oid = c.relnamespace
    where pr.prpubid = (select oid from pg_publication where pubname = 'supabase_realtime')
      and n.nspname = 'public'
      and c.relname = 'comments'
  ) then
    alter publication supabase_realtime add table public.comments;
  end if;
end $$;

do $$
begin
  if not exists (
    select 1
    from pg_publication_rel pr
    join pg_class c on c.oid = pr.prrelid
    join pg_namespace n on n.oid = c.relnamespace
    where pr.prpubid = (select oid from pg_publication where pubname = 'supabase_realtime')
      and n.nspname = 'public'
      and c.relname = 'live_updates'
  ) then
    alter publication supabase_realtime add table public.live_updates;
  end if;
end $$;

-- Performance indexes.
create index if not exists idx_events_status_start_time on public.events (status, start_time);
create index if not exists idx_bouts_event_bout_order on public.bouts (event_id, bout_order);
create index if not exists idx_live_updates_event_created_at on public.live_updates (event_id, created_at desc);
create index if not exists idx_comments_event_created_at on public.comments (event_id, created_at desc);
create index if not exists idx_comment_reports_status_created_at on public.comment_reports (status, created_at desc);
create index if not exists idx_event_follows_user_created_at on public.event_follows (user_id, created_at desc);
