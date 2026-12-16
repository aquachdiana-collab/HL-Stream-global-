# HL STREAM — GitHub repository setup

## Recommended repository details
- Repository name: `hl-stream`
- Description: `HL STREAM — mobile-first social video platform foundation built with Next.js, TypeScript and Supabase.`
- Visibility: **Private** while the project is under development.
- Suggested topics: `hl-stream`, `nextjs`, `react`, `typescript`, `supabase`, `social-media`, `video-sharing`, `vercel`
- License: **Do not add an open-source license yet** unless the project owner intends to permit public reuse. Without a license, default copyright applies.

## Upload using GitHub website
1. Sign in at https://github.com.
2. Select **New repository**.
3. Enter `hl-stream` as the repository name and paste the description above.
4. Choose **Private**. Do not initialize with a README, .gitignore, or license because this project already includes them.
5. Create the repository.
6. On the empty repository page, choose **uploading an existing file**.
7. Extract this ZIP on your device, open the `hl-stream-foundation` folder, select all files and folders inside it, and upload them to the repository root. Upload the contents, not the outer folder itself.
8. Commit the upload to the `main` branch.

## Vercel configuration for this workspace
The repository root contains the pnpm workspace and root `package.json`; the Next.js app is in `apps/web`.
- Framework preset: `Next.js`
- Root Directory: `apps/web`
- Build command: use the Vercel default (`next build`) unless the Vercel project is configured to build from the workspace root.
- Output directory: leave default.

If Vercel cannot resolve workspace dependencies with `apps/web` as the root, set Root Directory to the repository root and use `pnpm build` as the build command. Keep the root package manifest and `pnpm-workspace.yaml` in the repository.

## Required environment configuration
Create a Supabase project, then add these values in Vercel → Project Settings → Environment Variables:
- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`

Use the values from Supabase Project Settings → API. Do not commit real credentials to GitHub. Never expose `SUPABASE_SERVICE_ROLE_KEY` in a `NEXT_PUBLIC_` variable or client-side code. The `.env.example` file contains placeholders only.

## Supabase setup
1. Open the Supabase project SQL Editor.
2. Run `supabase/schema.sql` from this repository.
3. Configure Authentication → URL Configuration with your deployed Vercel URL as the site URL and allowed redirect URL(s).
4. Configure email confirmation and an email provider before public registration.

## Scope note
This repository is a starter foundation, not a completed social platform. The README lists the current routes and features still to be implemented. Video hosting/upload, live streaming, chat, calls, moderation, push notifications, and native Android/iOS apps are not complete in this archive.
