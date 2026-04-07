-- Read-only verification checks for migration sequence.
-- Run this in Supabase SQL Editor after applying:
-- 1) 20260407150000_01_expand_schema.sql
-- 2) 20260407151000_02_backfill_and_constraints.sql
-- 3) 20260407152000_03_rls_triggers_and_cleanup.sql

-- 1) Required tables exist.
select
  'table_exists:profiles' as check_name,
  case when to_regclass('public.profiles') is not null then 'PASS' else 'FAIL' end as result
union all
select 'table_exists:promotions', case when to_regclass('public.promotions') is not null then 'PASS' else 'FAIL' end
union all
select 'table_exists:events', case when to_regclass('public.events') is not null then 'PASS' else 'FAIL' end
union all
select 'table_exists:fighters', case when to_regclass('public.fighters') is not null then 'PASS' else 'FAIL' end
union all
select 'table_exists:bouts', case when to_regclass('public.bouts') is not null then 'PASS' else 'FAIL' end
union all
select 'table_exists:live_updates', case when to_regclass('public.live_updates') is not null then 'PASS' else 'FAIL' end
union all
select 'table_exists:comments', case when to_regclass('public.comments') is not null then 'PASS' else 'FAIL' end
union all
select 'table_exists:comment_reports', case when to_regclass('public.comment_reports') is not null then 'PASS' else 'FAIL' end
union all
select 'table_exists:event_follows', case when to_regclass('public.event_follows') is not null then 'PASS' else 'FAIL' end
union all
select 'table_exists:notification_tokens', case when to_regclass('public.notification_tokens') is not null then 'PASS' else 'FAIL' end
order by check_name;

-- 2) Critical columns exist.
select
  table_name || '.' || column_name as check_name,
  'PASS' as result
from information_schema.columns
where table_schema = 'public'
  and (table_name, column_name) in (
    ('profiles', 'is_banned'),
    ('events', 'name'),
    ('events', 'start_time'),
    ('events', 'promotion_id'),
    ('bouts', 'bout_order'),
    ('bouts', 'fighter_red_id'),
    ('bouts', 'fighter_blue_id'),
    ('live_updates', 'provider_timestamp'),
    ('comments', 'status'),
    ('comments', 'updated_at'),
    ('comment_reports', 'reason_code'),
    ('notification_tokens', 'expo_push_token')
  )
order by check_name;

-- 3) Legacy columns removed after cleanup (should PASS after migration 03).
select
  check_name,
  case when exists_match then 'FAIL' else 'PASS' end as result
from (
  select
    'legacy_column_exists:events.title' as check_name,
    exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = 'events' and column_name = 'title'
    ) as exists_match
  union all
  select
    'legacy_column_exists:events.starts_at',
    exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = 'events' and column_name = 'starts_at'
    )
  union all
  select
    'legacy_column_exists:bouts.card_order',
    exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = 'bouts' and column_name = 'card_order'
    )
  union all
  select
    'legacy_column_exists:comments.is_hidden',
    exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = 'comments' and column_name = 'is_hidden'
    )
  union all
  select
    'legacy_column_exists:comment_reports.reason',
    exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = 'comment_reports' and column_name = 'reason'
    )
) checks
order by check_name;

-- 4) Realtime publication membership.
select
  'realtime_publication:comments' as check_name,
  case when exists (
    select 1
    from pg_publication_rel pr
    join pg_class c on c.oid = pr.prrelid
    join pg_namespace n on n.oid = c.relnamespace
    where pr.prpubid = (select oid from pg_publication where pubname = 'supabase_realtime')
      and n.nspname = 'public'
      and c.relname = 'comments'
  ) then 'PASS' else 'FAIL' end as result
union all
select
  'realtime_publication:live_updates',
  case when exists (
    select 1
    from pg_publication_rel pr
    join pg_class c on c.oid = pr.prrelid
    join pg_namespace n on n.oid = c.relnamespace
    where pr.prpubid = (select oid from pg_publication where pubname = 'supabase_realtime')
      and n.nspname = 'public'
      and c.relname = 'live_updates'
  ) then 'PASS' else 'FAIL' end
order by check_name;

-- 5) RLS enabled.
select
  'rls_enabled:' || tablename as check_name,
  case when rowsecurity then 'PASS' else 'FAIL' end as result
from pg_tables
where schemaname = 'public'
  and tablename in (
    'profiles','promotions','events','fighters','bouts',
    'live_updates','comments','comment_reports','event_follows','notification_tokens'
  )
order by check_name;

-- 6) Required policies present.
select
  check_name,
  case when exists_match then 'PASS' else 'FAIL' end as result
from (
  select
    'policy_exists:comments_authenticated_non_banned_insert' as check_name,
    exists (
      select 1 from pg_policies
      where schemaname = 'public'
        and tablename = 'comments'
        and policyname = 'authenticated non-banned users can post comments'
    ) as exists_match
  union all
  select
    'policy_exists:comments_moderators_update_status',
    exists (
      select 1 from pg_policies
      where schemaname = 'public'
        and tablename = 'comments'
        and policyname = 'moderators can update comment status'
    )
  union all
  select
    'policy_exists:reports_moderators_read_queue',
    exists (
      select 1 from pg_policies
      where schemaname = 'public'
        and tablename = 'comment_reports'
        and policyname = 'moderators can read report queue'
    )
  union all
  select
    'policy_exists:event_follows_users_manage_own',
    exists (
      select 1 from pg_policies
      where schemaname = 'public'
        and tablename = 'event_follows'
        and policyname = 'users manage own follows'
    )
) checks
order by check_name;

-- 7) Triggers present.
select
  check_name,
  case when exists_match then 'PASS' else 'FAIL' end as result
from (
  select
    'trigger_exists:trg_events_updated_at' as check_name,
    exists (select 1 from pg_trigger where tgname = 'trg_events_updated_at') as exists_match
  union all
  select
    'trigger_exists:trg_bouts_updated_at',
    exists (select 1 from pg_trigger where tgname = 'trg_bouts_updated_at')
  union all
  select
    'trigger_exists:trg_comments_updated_at',
    exists (select 1 from pg_trigger where tgname = 'trg_comments_updated_at')
  union all
  select
    'trigger_exists:trg_notification_tokens_updated_at',
    exists (select 1 from pg_trigger where tgname = 'trg_notification_tokens_updated_at')
  union all
  select
    'trigger_exists:on_auth_user_created',
    exists (select 1 from pg_trigger where tgname = 'on_auth_user_created')
) checks
order by check_name;
