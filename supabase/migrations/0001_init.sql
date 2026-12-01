-- Thaai Isai – initial schema (PRD B6 "Database" + B7 class diagram)
-- Run in Supabase dashboard → SQL Editor, or with `supabase db push`.

-- ───────────── Users ─────────────
create table public.profiles (
  id          uuid primary key references auth.users on delete cascade,
  phone       text,
  language    text not null default 'ta' check (language in ('ta','en','hi')),
  role        text not null default 'mother' check (role in ('mother','ngo_worker','admin')),
  created_at  timestamptz not null default now()
);

-- Create a profile automatically for each new sign-up (phone OTP or guest).
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, phone) values (new.id, new.phone);
  return new;
end $$;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

create function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

create table public.preferences (
  user_id      uuid primary key references auth.users on delete cascade default auth.uid(),
  liked_moods  text[] not null default '{}',
  trimester    int check (trimester between 1 and 3),
  updated_at   timestamptz not null default now()
);

-- ───────────── Music ─────────────
create table public.songs (
  id               uuid primary key default gen_random_uuid(),
  title            text not null,
  artist           text not null default '',
  mood             text not null check (mood in ('calm','sleep','morning','devotional')),
  language         text not null default 'ta',
  region           text not null default 'tamil_nadu',
  audio_path       text not null,            -- path inside the "songs" storage bucket
  image_path       text,
  duration_seconds int,
  published        boolean not null default false,
  created_at       timestamptz not null default now()
);

create table public.playlists (
  id          uuid primary key default gen_random_uuid(),
  title       text not null,
  mood        text check (mood in ('calm','sleep','morning','devotional')),
  published   boolean not null default false,
  created_at  timestamptz not null default now()
);

create table public.playlist_songs (
  playlist_id uuid references public.playlists on delete cascade,
  song_id     uuid references public.songs on delete cascade,
  position    int not null default 0,
  primary key (playlist_id, song_id)
);

-- ───────────── Listening data ─────────────
create table public.favourites (
  user_id    uuid references auth.users on delete cascade default auth.uid(),
  song_id    text not null,
  created_at timestamptz not null default now(),
  primary key (user_id, song_id)
);

create table public.feedback (
  id         bigint generated always as identity primary key,
  client_id  text unique,                    -- set by the app; makes retries safe
  user_id    uuid references auth.users on delete cascade default auth.uid(),
  song_id    text not null,
  rating     text not null check (rating in ('happy','calm','okay','sad')),
  created_at timestamptz not null default now()
);

create table public.play_events (
  id               bigint generated always as identity primary key,
  client_id        text unique,
  user_id          uuid references auth.users on delete cascade default auth.uid(),
  song_id          text not null,
  seconds_listened int not null,
  played_at        timestamptz not null default now()
);

-- ───────────── Devices (Phase 2) ─────────────
create table public.devices (
  id              text primary key,          -- hardware unique id (HW-F12)
  name            text not null,
  assigned_to     uuid references auth.users,
  battery_percent int,
  last_synced_at  timestamptz
);

-- ───────────── Row Level Security ─────────────
alter table public.profiles       enable row level security;
alter table public.preferences    enable row level security;
alter table public.songs          enable row level security;
alter table public.playlists      enable row level security;
alter table public.playlist_songs enable row level security;
alter table public.favourites     enable row level security;
alter table public.feedback       enable row level security;
alter table public.play_events    enable row level security;
alter table public.devices        enable row level security;

-- Profiles: users may READ their own row but never change it (that would let
-- anyone set role = 'admin'). Only admins update profiles.
create policy "read own profile"    on public.profiles for select using (id = auth.uid() or public.is_admin());
create policy "admin edits profiles" on public.profiles for update using (public.is_admin()) with check (public.is_admin());
create policy "own preferences"  on public.preferences for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own favourites"   on public.favourites  for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "add own feedback" on public.feedback    for insert with check (user_id = auth.uid());
create policy "add own plays"    on public.play_events for insert with check (user_id = auth.uid());
create policy "admin reads feedback" on public.feedback    for select using (public.is_admin());
create policy "admin reads plays"    on public.play_events for select using (public.is_admin());

create policy "read published songs"     on public.songs     for select using (published or public.is_admin());
create policy "read published playlists" on public.playlists for select using (published or public.is_admin());
create policy "read playlist songs"      on public.playlist_songs for select using (true);
create policy "admin writes songs"       on public.songs          for all using (public.is_admin()) with check (public.is_admin());
create policy "admin writes playlists"   on public.playlists      for all using (public.is_admin()) with check (public.is_admin());
create policy "admin writes pl songs"    on public.playlist_songs for all using (public.is_admin()) with check (public.is_admin());
create policy "admin manages devices"    on public.devices        for all using (public.is_admin()) with check (public.is_admin());

-- ───────────── Storage bucket for audio + artwork ─────────────
insert into storage.buckets (id, name, public) values ('songs', 'songs', true)
  on conflict (id) do nothing;
create policy "admin uploads songs" on storage.objects for insert
  with check (bucket_id = 'songs' and public.is_admin());

-- ───────────── Reports for Samriddhi / NGO / funders (SW-F13) ─────────────
-- Subqueries (not joins) so play and feedback counts don't multiply each other.
create view public.song_report with (security_invoker = true) as
select s.id, s.title, s.mood,
  (select count(*) from public.play_events p where p.song_id = s.id::text) as plays,
  (select coalesce(sum(seconds_listened), 0) / 60 from public.play_events p where p.song_id = s.id::text) as minutes_listened,
  (select count(*) from public.feedback f where f.song_id = s.id::text and f.rating in ('happy','calm')) as positive_feedback,
  (select count(*) from public.feedback f where f.song_id = s.id::text) as total_feedback
from public.songs s;
