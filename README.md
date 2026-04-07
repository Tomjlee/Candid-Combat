# Candid Combat - Expo + Supabase MVP Starter

A beginner-friendly but production-minded starter for a combat sports fan app.

## Includes

- Expo React Native app (TypeScript)
- React Navigation (stack + tabs)
- Supabase auth + database service layer
- Home, Event Detail, Following, and Auth starter screens
- Realtime comments with pagination + live inserts
- Follow events flow
- Moderation-ready schema (report/hide/ban support)
- Push notification hooks

## Folder Structure

- `App.tsx` - app entry + providers + navigation container
- `src/navigation` - stack/tabs setup + route types
- `src/screens` - screen-level UI and orchestration
- `src/components` - reusable UI blocks
- `src/hooks` - reusable data hooks (`useComments`)
- `src/services` - Supabase-backed typed services
- `src/types` - domain and DB types
- `supabase/schema.sql` - full SQL schema + RLS policies + triggers

## Setup

1. Install dependencies:

```bash
npm install
```

2. Create env file:

```bash
cp .env.example .env
```

3. Fill `.env`:

- `EXPO_PUBLIC_SUPABASE_URL`
- `EXPO_PUBLIC_SUPABASE_ANON_KEY`

4. Run SQL in Supabase SQL Editor:

- `supabase/schema.sql`

5. Start app:

```bash
npm run start
```

## Sports Data API Integration Points

Search for these markers in the codebase:

- `TODO(sports-api): Replace seeded event lists...`
- `TODO(sports-api): Sync this live timeline...`
- `TODO(sports-api): Save this push token...`
- `TODO(sports-api): Trigger notifications...`
- `TODO(sports-api): add ingestion functions/jobs...`
- `TODO(sports-api): add server-side function to send push notifications...`

## Notes for Scaling

- Comments use paginated fetching and realtime inserts (Supabase Realtime).
- Add server-side moderation actions (Edge Functions or backend API) for moderator-only hide/ban operations.
- Add rate limiting + anti-spam checks for comments.
- Add event data ingestion jobs/webhooks for reliable live updates.
