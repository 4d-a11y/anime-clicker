# Backend connection setup

The game currently saves progress in the browser's localStorage. The leaderboard is local-only until a backend is configured. This file does not enable cloud saves or user accounts.

## Supabase public client configuration

1. Create a Supabase project.
2. Copy the project URL and the anon/publishable client key.
3. Edit `backend-config.js` and fill `supabaseUrl` and `supabaseAnonKey`.
4. Never paste a `service_role`, secret, database password, or private API key into this repository. Browser JavaScript is public.
5. Create a `public.leaderboard` table with:
   - `player_id text primary key`
   - `name text not null`
   - `score bigint not null default 0`
   - `updated_at timestamptz not null default now()`
6. Enable Row Level Security. Add only the policies your deployment needs.

The current client reads the public leaderboard and submits scores using an upsert on `player_id`. Configure matching SELECT, INSERT and UPDATE policies before enabling it. Do not use unrestricted anonymous write policies for a competitive production leaderboard: the local player ID and score can be modified by a client. For a production ranking, require Supabase Auth and submit scores through a server-side Edge Function that validates identity, score progression, rate limits and update rules.

## Cloud saves

Cloud saves are not implemented by this adapter. Do not treat the leaderboard table as a save store. A proper cloud-save service needs authenticated user identity, per-user row policies, schema/version validation, conflict handling, backup/restore and server-side validation. Until that is built and tested, the local save and export/import backup remain authoritative.

## Verification

After configuring the project and policies, open the game's ranking view:
- A successful connection displays remote rows.
- A failed connection displays the local score and a clear warning.
- The game must continue working when Supabase is not configured or is unavailable.
