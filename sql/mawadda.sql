-- مَوَدَّة MAWADDA · إعداد قاعدة البيانات
-- الصق كامل هذا الملف في Supabase > SQL Editor ثم Run (مرة واحدة فقط).
-- يُضاف إلى المشروع الحالي بجداول مسبقة الاسم mawadda_ حتى لا يمس ScamShield أو دكاني.

create table if not exists public.mawadda_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text default '',
  phase text default '',
  couple_code text unique,
  created_at timestamptz default now()
);
create table if not exists public.mawadda_couples (
  id uuid primary key default gen_random_uuid(),
  user_a uuid not null references auth.users(id) on delete cascade,
  user_b uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz default now()
);
create table if not exists public.mawadda_daily (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  day date not null default current_date,
  challenge_id int not null,
  created_at timestamptz default now(),
  unique(user_id, day)
);
create table if not exists public.mawadda_room (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  day date not null default current_date,
  answer text not null,
  created_at timestamptz default now(),
  unique(user_id, day)
);

alter table public.mawadda_profiles enable row level security;
alter table public.mawadda_couples  enable row level security;
alter table public.mawadda_daily    enable row level security;
alter table public.mawadda_room     enable row level security;

drop policy if exists "mawadda_profiles_read" on public.mawadda_profiles;
create policy "mawadda_profiles_read" on public.mawadda_profiles for select using (true);
drop policy if exists "mawadda_profiles_write" on public.mawadda_profiles;
create policy "mawadda_profiles_write" on public.mawadda_profiles for insert with check (id = auth.uid());
drop policy if exists "mawadda_profiles_update" on public.mawadda_profiles;
create policy "mawadda_profiles_update" on public.mawadda_profiles for update using (id = auth.uid()) with check (id = auth.uid());

drop policy if exists "mawadda_couples_read" on public.mawadda_couples;
create policy "mawadda_couples_read" on public.mawadda_couples for select using (user_a = auth.uid() or user_b = auth.uid());
drop policy if exists "mawadda_couples_write" on public.mawadda_couples;
create policy "mawadda_couples_write" on public.mawadda_couples for insert with check (user_a = auth.uid() or user_b = auth.uid());

drop policy if exists "mawadda_daily_all" on public.mawadda_daily;
create policy "mawadda_daily_all" on public.mawadda_daily for all using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "mawadda_room_all" on public.mawadda_room;
create policy "mawadda_room_all" on public.mawadda_room for all using (user_id = auth.uid()) with check (user_id = auth.uid());
