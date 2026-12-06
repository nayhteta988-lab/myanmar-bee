-- Myanmar Bee v1 database schema for Supabase (PostgreSQL)
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  phone text unique,
  full_name text not null default '',
  region text not null default '',
  role text not null default 'user' check (role in ('user','moderator','admin','super_admin')),
  status text not null default 'active' check (status in ('active','suspended','banned')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, phone, full_name)
  values (new.id, new.phone, coalesce(new.raw_user_meta_data ->> 'full_name',''))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

create table if not exists public.honey_prices (
  id uuid primary key default gen_random_uuid(),
  honey_type text not null,
  region text not null,
  price numeric(14,2) not null check (price >= 0),
  currency text not null default 'MMK',
  unit text not null default 'လီတာ',
  source_note text not null default '',
  observed_on date not null default current_date,
  created_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

create table if not exists public.videos (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null default '',
  video_url text not null,
  thumbnail_url text not null default '',
  category text not null default 'ပျားမွေးမြူရေး',
  uploaded_by uuid not null references public.profiles(id),
  status text not null default 'pending' check (status in ('pending','published','rejected')),
  created_at timestamptz not null default now()
);

create table if not exists public.articles (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text not null,
  category text not null default 'အထွေထွေ',
  status text not null default 'published' check (status in ('draft','published','archived')),
  created_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

create table if not exists public.harvest_records (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  apiary_name text not null default '',
  honey_type text not null,
  quantity numeric(12,2) not null check (quantity >= 0),
  unit text not null default 'လီတာ',
  harvested_on date not null default current_date,
  notes text not null default '',
  created_at timestamptz not null default now()
);

create table if not exists public.market_listings (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  description text not null default '',
  price numeric(14,2) not null check (price >= 0),
  unit text not null default 'လီတာ',
  region text not null default '',
  contact_phone text not null default '',
  status text not null default 'pending' check (status in ('pending','published','removed')),
  created_at timestamptz not null default now()
);

create table if not exists public.flowers (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  region text not null default '',
  flowering_months int[] not null default '{}',
  nectar_note text not null default '',
  created_at timestamptz not null default now()
);

create table if not exists public.app_settings (
  key text primary key,
  value jsonb not null default '{}'::jsonb,
  updated_by uuid references public.profiles(id),
  updated_at timestamptz not null default now()
);

create table if not exists public.audit_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references public.profiles(id),
  action text not null,
  target_table text not null,
  target_id text not null default '',
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create or replace function public.current_role()
returns text language sql stable security definer set search_path = '' as $$
  select role from public.profiles where id = auth.uid() and status = 'active'
$$;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = '' as $$
  select coalesce(public.current_role() in ('admin','super_admin'), false)
$$;

-- Prevent ordinary users from changing their own role or account status.
create or replace function public.protect_profile_privileges()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() = old.id and not public.is_admin() then
    new.role := old.role;
    new.status := old.status;
  end if;
  new.updated_at := now();
  return new;
end;
$$;
drop trigger if exists protect_profile_privileges_trigger on public.profiles;
create trigger protect_profile_privileges_trigger before update on public.profiles
for each row execute function public.protect_profile_privileges();

alter table public.profiles enable row level security;
alter table public.honey_prices enable row level security;
alter table public.videos enable row level security;
alter table public.articles enable row level security;
alter table public.harvest_records enable row level security;
alter table public.market_listings enable row level security;
alter table public.flowers enable row level security;
alter table public.app_settings enable row level security;
alter table public.audit_logs enable row level security;

create policy "profiles read self or admin" on public.profiles for select to authenticated using (id = auth.uid() or public.is_admin());
create policy "profiles update self or admin" on public.profiles for update to authenticated using (id = auth.uid() or public.is_admin()) with check (id = auth.uid() or public.is_admin());
-- Do not allow users to grant themselves roles: role changes must be performed by a trusted server-side admin process.
create policy "prices visible to signed-in users" on public.honey_prices for select to authenticated using (true);
create policy "admins manage prices" on public.honey_prices for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "published videos or own pending visible" on public.videos for select to authenticated using (status = 'published' or uploaded_by = auth.uid() or public.is_admin());
create policy "users submit videos" on public.videos for insert to authenticated with check (uploaded_by = auth.uid());
create policy "admins manage videos" on public.videos for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "published articles visible" on public.articles for select to authenticated using (status = 'published' or public.is_admin());
create policy "admins manage articles" on public.articles for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "users manage own harvest records" on public.harvest_records for all to authenticated using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid() or public.is_admin());
create policy "published listings or own visible" on public.market_listings for select to authenticated using (status = 'published' or seller_id = auth.uid() or public.is_admin());
create policy "users create own listings" on public.market_listings for insert to authenticated with check (seller_id = auth.uid());
create policy "owners or admins update listings" on public.market_listings for update to authenticated using (seller_id = auth.uid() or public.is_admin()) with check (seller_id = auth.uid() or public.is_admin());
create policy "flower calendar visible" on public.flowers for select to authenticated using (true);
create policy "admins manage flowers" on public.flowers for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "settings readable by signed in" on public.app_settings for select to authenticated using (true);
create policy "admins manage settings" on public.app_settings for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "audit logs admin only" on public.audit_logs for select to authenticated using (public.is_admin());
create policy "audit logs admin insert" on public.audit_logs for insert to authenticated with check (public.is_admin());

grant usage on schema public to authenticated;
grant select, update on public.profiles to authenticated;
grant select, insert, update, delete on public.honey_prices, public.videos, public.articles, public.harvest_records, public.market_listings, public.flowers, public.app_settings, public.audit_logs to authenticated;

-- IMPORTANT: after creating your own account, promote ONLY that account using the SQL editor:
-- update public.profiles set role = 'super_admin' where phone = '+959XXXXXXXXX';
-- Replace the number with your verified phone. Never put the Supabase service_role key in the mobile app.
