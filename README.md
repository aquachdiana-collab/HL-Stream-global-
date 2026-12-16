# HL STREAM — foundation

This repository is the first working web foundation for HL STREAM. It includes a Next.js App Router web app, Supabase email/password authentication wiring, a starter relational schema with row-level security, and the branded responsive interface.

**This is Stage 1 plus an initial authentication foundation, not the complete social platform.** Video upload/playback, live streaming, calls, messaging, push notifications, moderation workflows and mobile apps still require implementation and external service configuration.

## Architecture

- `apps/web`: Next.js + React + TypeScript web application.
- `supabase/schema.sql`: initial PostgreSQL schema, RLS policies and profile creation trigger.
- Supabase Auth: email/password registration and login.
- pnpm workspace: keeps the web app in `apps/web` while providing a root package manifest.

## Requirements

- Node.js 20.9+
- pnpm 10+
- A Supabase project

## Run locally

1. Install pnpm if needed: `npm install --global pnpm`
2. From the repository root run: `pnpm install`
3. Copy `.env.example` to `apps/web/.env.local`.
4. Fill in `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` from Supabase Project Settings → API.
5. In Supabase SQL Editor, run the contents of `supabase/schema.sql`.
6. In Supabase Authentication → URL Configuration, add your local URL `http://localhost:3000`.
7. Run `pnpm dev` and open `http://localhost:3000`.

Email confirmation behaviour is controlled in Supabase Authentication settings. Configure your email provider and production redirect URLs before public launch.

## Vercel deployment

Import the GitHub repository into Vercel. Because this is a pnpm workspace, set:

- Framework Preset: Next.js
- Root Directory: `apps/web`
- Install Command: `pnpm install`
- Build Command: `pnpm build` (or `next build`)
- Output Directory: leave the default

Add `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` in Vercel → Project Settings → Environment Variables for Production, Preview and Development as appropriate. Redeploy after saving.

Do not put `SUPABASE_SERVICE_ROLE_KEY` in a browser-exposed variable. It is not required by this starter.

## Current routes

- `/` — branded home page
- `/signup` — Supabase email/password registration
- `/login` — Supabase email/password login
- `/profile` — protected signed-in account page
- `/discover` — clearly marked placeholder for the next feature stage

## Next implementation stages

1. Complete profile editing and account recovery.
2. Video upload, processing, private media access and vertical feed.
3. Channels and subscriptions.
4. LiveKit live streaming with server-issued short-lived tokens.
5. Friends, real-time chat and attachment security.
6. Voice/video calls.
7. Explicit-consent location and selected-contact sharing.
8. Push notifications and discovery search.
9. Admin moderation, audit logs and role-based access.
10. Native Expo apps, automated tests, security review and store releases.

## Security notes

- The Supabase anon/publishable key is designed for client use only when RLS is correctly configured.
- Never expose the Supabase service-role key in client code or `NEXT_PUBLIC_*`.
- Review and test every RLS policy before production.
- Configure storage buckets as private by default; issue short-lived signed URLs after authorization.
- Add rate limits, abuse reporting, moderation, account deletion workflows, backups and monitoring before public launch.
- Do not claim compliance with any privacy law until the actual data flows and policies have been reviewed.
