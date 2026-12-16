-- HL STREAM initial database foundation.
-- Run in Supabase SQL Editor. Row Level Security is enabled on every public table.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null check (char_length(username) between 3 and 24),
  display_name text,
  bio text check (char_length(coalesce(bio, '')) <= 300),
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.channels (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 80),
  description text check (char_length(coalesce(description, '')) <= 1000),
  avatar_url text,
  banner_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.videos (
  id uuid primary key default gen_random_uuid(),
  creator_id uuid not null references public.profiles(id) on delete cascade,
  channel_id uuid references public.channels(id) on delete set null,
  title text,
  description text,
  storage_path text not null,
  thumbnail_path text,
  visibility text not null default 'public' check (visibility in ('public','followers','private')),
  processing_status text not null default 'pending' check (processing_status in ('pending','processing','ready','failed')),
  created_at timestamptz not null default now()
);

create table if not exists public.follows (
  follower_id uuid not null references public.profiles(id) on delete cascade,
  following_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (follower_id, following_id),
  check (follower_id <> following_id)
);

create table if not exists public.video_likes (
  user_id uuid not null references public.profiles(id) on delete cascade,
  video_id uuid not null references public.videos(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, video_id)
);

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  video_id uuid not null references public.videos(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 2000),
  created_at timestamptz not null default now()
);

create table if not exists public.friend_requests (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references public.profiles(id) on delete cascade,
  receiver_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending','accepted','rejected','cancelled')),
  created_at timestamptz not null default now(),
  unique (sender_id, receiver_id),
  check (sender_id <> receiver_id)
);

create index if not exists videos_creator_created_idx on public.videos (creator_id, created_at desc);
create index if not exists videos_public_created_idx on public.videos (created_at desc) where visibility = 'public' and processing_status = 'ready';
create index if not exists comments_video_created_idx on public.comments (video_id, created_at desc);
create index if not exists follows_following_idx on public.follows (following_id);

alter table public.profiles enable row level security;
alter table public.channels enable row level security;
alter table public.videos enable row level security;
alter table public.follows enable row level security;
alter table public.video_likes enable row level security;
alter table public.comments enable row level security;
alter table public.friend_requests enable row level security;

create policy "Profiles are viewable by authenticated users" on public.profiles for select to authenticated using (true);
create policy "Users insert their own profile" on public.profiles for insert to authenticated with check (auth.uid() = id);
create policy "Users update their own profile" on public.profiles for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);

create policy "Channels are publicly readable" on public.channels for select using (true);
create policy "Owners create channels" on public.channels for insert to authenticated with check (auth.uid() = owner_id);
create policy "Owners update channels" on public.channels for update to authenticated using (auth.uid() = owner_id) with check (auth.uid() = owner_id);
create policy "Owners delete channels" on public.channels for delete to authenticated using (auth.uid() = owner_id);

create policy "Public ready videos readable; owners can read own" on public.videos for select using ((visibility = 'public' and processing_status = 'ready') or auth.uid() = creator_id);
create policy "Users create own videos" on public.videos for insert to authenticated with check (auth.uid() = creator_id);
create policy "Owners update videos" on public.videos for update to authenticated using (auth.uid() = creator_id) with check (auth.uid() = creator_id);
create policy "Owners delete videos" on public.videos for delete to authenticated using (auth.uid() = creator_id);

create policy "Follows are readable" on public.follows for select to authenticated using (true);
create policy "Users follow as themselves" on public.follows for insert to authenticated with check (auth.uid() = follower_id);
create policy "Users unfollow as themselves" on public.follows for delete to authenticated using (auth.uid() = follower_id);

create policy "Likes are readable" on public.video_likes for select to authenticated using (true);
create policy "Users like as themselves" on public.video_likes for insert to authenticated with check (auth.uid() = user_id);
create policy "Users remove own likes" on public.video_likes for delete to authenticated using (auth.uid() = user_id);

create policy "Comments are readable" on public.comments for select using (true);
create policy "Users comment as themselves" on public.comments for insert to authenticated with check (auth.uid() = author_id);
create policy "Authors delete own comments" on public.comments for delete to authenticated using (auth.uid() = author_id);

create policy "Participants read friend requests" on public.friend_requests for select to authenticated using (auth.uid() = sender_id or auth.uid() = receiver_id);
create policy "Users send friend requests" on public.friend_requests for insert to authenticated with check (auth.uid() = sender_id);
create policy "Recipients update requests" on public.friend_requests for update to authenticated using (auth.uid() = receiver_id) with check (auth.uid() = receiver_id);
create policy "Senders cancel requests" on public.friend_requests for delete to authenticated using (auth.uid() = sender_id);

-- Create a profile row automatically after each auth signup.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
declare
  requested_username text;
begin
  requested_username := coalesce(new.raw_user_meta_data->>'username', split_part(new.email, '@', 1), 'member');
  requested_username := regexp_replace(lower(requested_username), '[^a-z0-9_]', '', 'g');
  if char_length(requested_username) < 3 then requested_username := 'member_' || substr(new.id::text, 1, 8); end if;

  insert into public.profiles (id, username, display_name)
  values (new.id, requested_username, coalesce(new.raw_user_meta_data->>'username', requested_username))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();
