-- =============================================================================
-- ÁTOMO FEST — Esquema Supabase
-- Pega este archivo completo en: Supabase → SQL Editor → New query → Run
-- Luego crea estos buckets en Storage (todos public):
--   feed-photos, snapshots, avatars
-- =============================================================================

-- Extensiones requeridas ------------------------------------------------------
create extension if not exists "pgcrypto";

-- =============================================================================
-- TABLAS
-- =============================================================================

create table if not exists public.profiles (
    id              uuid primary key references auth.users(id) on delete cascade,
    username        text,
    display_name    text,
    avatar_url      text,
    atom_points     integer default 0,
    is_admin        boolean default false,
    created_at      timestamp with time zone default now()
);

create table if not exists public.photo_posts (
    id              uuid primary key default gen_random_uuid(),
    user_id         uuid references public.profiles(id) on delete cascade,
    image_url       text not null,
    caption         text,
    reaction_fire   integer default 0,
    reaction_heart  integer default 0,
    reaction_laugh  integer default 0,
    reaction_atom   integer default 0,
    is_hidden       boolean default false,
    created_at      timestamp with time zone default now()
);
create index if not exists photo_posts_created_at_idx on public.photo_posts (created_at desc);
create index if not exists photo_posts_user_id_idx on public.photo_posts (user_id);

create table if not exists public.snapshots (
    id          uuid primary key default gen_random_uuid(),
    user_id     uuid references public.profiles(id) on delete cascade,
    image_url   text not null,
    caption     text,
    expires_at  timestamp with time zone,
    created_at  timestamp with time zone default now()
);
create index if not exists snapshots_user_id_idx on public.snapshots (user_id);

create table if not exists public.coupons (
    id           uuid primary key default gen_random_uuid(),
    user_id      uuid references public.profiles(id) on delete cascade,
    title        text not null,
    code         text not null,
    is_redeemed  boolean default false,
    redeemed_at  timestamp with time zone,
    created_at   timestamp with time zone default now()
);
create index if not exists coupons_user_id_idx on public.coupons (user_id);

create table if not exists public.reports (
    id            uuid primary key default gen_random_uuid(),
    reporter_id   uuid references public.profiles(id) on delete cascade,
    post_id       uuid references public.photo_posts(id) on delete cascade,
    reason        text,
    created_at    timestamp with time zone default now()
);

create table if not exists public.blocked_users (
    id          uuid primary key default gen_random_uuid(),
    blocker_id  uuid references public.profiles(id) on delete cascade,
    blocked_id  uuid references public.profiles(id) on delete cascade,
    created_at  timestamp with time zone default now(),
    unique (blocker_id, blocked_id)
);

create table if not exists public.event_announcements (
    id          uuid primary key default gen_random_uuid(),
    title       text not null,
    message     text not null,
    created_at  timestamp with time zone default now()
);

create table if not exists public.event_info (
    id           uuid primary key default gen_random_uuid(),
    name         text,
    date         text,
    time         text,
    location     text,
    dress_code   text,
    description  text
);

-- =============================================================================
-- FUNCIONES AUXILIARES
-- =============================================================================

-- Incrementa una reacción de forma atómica.
create or replace function public.increment_reaction(post_id uuid, reaction text)
returns void
language plpgsql
security definer
as $$
begin
    case reaction
        when 'fire'  then update public.photo_posts set reaction_fire  = reaction_fire  + 1 where id = post_id;
        when 'heart' then update public.photo_posts set reaction_heart = reaction_heart + 1 where id = post_id;
        when 'laugh' then update public.photo_posts set reaction_laugh = reaction_laugh + 1 where id = post_id;
        when 'atom'  then update public.photo_posts set reaction_atom  = reaction_atom  + 1 where id = post_id;
        else raise exception 'Reacción inválida: %', reaction;
    end case;
end;
$$;

grant execute on function public.increment_reaction(uuid, text) to authenticated;

-- Crea un perfil automáticamente al registrarse un usuario nuevo en auth.users.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
as $$
begin
    insert into public.profiles (id, username, display_name)
    values (
        new.id,
        coalesce(new.raw_user_meta_data->>'username', 'atomo_' || substr(new.id::text, 1, 8)),
        coalesce(new.raw_user_meta_data->>'display_name', 'Átomo Anónimo')
    )
    on conflict (id) do nothing;
    return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
    after insert on auth.users
    for each row execute function public.handle_new_user();

-- =============================================================================
-- ROW LEVEL SECURITY
-- =============================================================================

alter table public.profiles            enable row level security;
alter table public.photo_posts         enable row level security;
alter table public.snapshots           enable row level security;
alter table public.coupons             enable row level security;
alter table public.reports             enable row level security;
alter table public.blocked_users       enable row level security;
alter table public.event_announcements enable row level security;
alter table public.event_info          enable row level security;

-- ---- profiles ---------------------------------------------------------------
drop policy if exists "profiles_select_authenticated" on public.profiles;
create policy "profiles_select_authenticated" on public.profiles
    for select to authenticated using (true);

drop policy if exists "profiles_insert_self" on public.profiles;
create policy "profiles_insert_self" on public.profiles
    for insert to authenticated with check (auth.uid() = id);

drop policy if exists "profiles_update_self" on public.profiles;
create policy "profiles_update_self" on public.profiles
    for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);

-- ---- photo_posts ------------------------------------------------------------
drop policy if exists "photo_posts_select_visible" on public.photo_posts;
create policy "photo_posts_select_visible" on public.photo_posts
    for select to authenticated using (
        is_hidden = false
        or user_id = auth.uid()
        or exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true)
    );

drop policy if exists "photo_posts_insert_self" on public.photo_posts;
create policy "photo_posts_insert_self" on public.photo_posts
    for insert to authenticated with check (auth.uid() = user_id);

drop policy if exists "photo_posts_update_self_or_admin" on public.photo_posts;
create policy "photo_posts_update_self_or_admin" on public.photo_posts
    for update to authenticated using (
        auth.uid() = user_id
        or exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true)
    );

drop policy if exists "photo_posts_delete_self_or_admin" on public.photo_posts;
create policy "photo_posts_delete_self_or_admin" on public.photo_posts
    for delete to authenticated using (
        auth.uid() = user_id
        or exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true)
    );

-- ---- snapshots --------------------------------------------------------------
drop policy if exists "snapshots_select_self_or_active" on public.snapshots;
create policy "snapshots_select_self_or_active" on public.snapshots
    for select to authenticated using (
        user_id = auth.uid()
        or expires_at is null
        or expires_at > now()
    );

drop policy if exists "snapshots_insert_self" on public.snapshots;
create policy "snapshots_insert_self" on public.snapshots
    for insert to authenticated with check (auth.uid() = user_id);

drop policy if exists "snapshots_delete_self" on public.snapshots;
create policy "snapshots_delete_self" on public.snapshots
    for delete to authenticated using (auth.uid() = user_id);

-- ---- coupons ----------------------------------------------------------------
drop policy if exists "coupons_select_self" on public.coupons;
create policy "coupons_select_self" on public.coupons
    for select to authenticated using (auth.uid() = user_id);

drop policy if exists "coupons_insert_self" on public.coupons;
create policy "coupons_insert_self" on public.coupons
    for insert to authenticated with check (auth.uid() = user_id);

drop policy if exists "coupons_update_self" on public.coupons;
create policy "coupons_update_self" on public.coupons
    for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---- reports ----------------------------------------------------------------
drop policy if exists "reports_insert_self" on public.reports;
create policy "reports_insert_self" on public.reports
    for insert to authenticated with check (auth.uid() = reporter_id);

drop policy if exists "reports_select_self_or_admin" on public.reports;
create policy "reports_select_self_or_admin" on public.reports
    for select to authenticated using (
        auth.uid() = reporter_id
        or exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true)
    );

-- ---- blocked_users ----------------------------------------------------------
drop policy if exists "blocked_users_select_self" on public.blocked_users;
create policy "blocked_users_select_self" on public.blocked_users
    for select to authenticated using (auth.uid() = blocker_id);

drop policy if exists "blocked_users_insert_self" on public.blocked_users;
create policy "blocked_users_insert_self" on public.blocked_users
    for insert to authenticated with check (auth.uid() = blocker_id);

drop policy if exists "blocked_users_delete_self" on public.blocked_users;
create policy "blocked_users_delete_self" on public.blocked_users
    for delete to authenticated using (auth.uid() = blocker_id);

-- ---- event_announcements & event_info (lectura libre para autenticados) ----
drop policy if exists "announcements_select_all" on public.event_announcements;
create policy "announcements_select_all" on public.event_announcements
    for select to authenticated using (true);

drop policy if exists "event_info_select_all" on public.event_info;
create policy "event_info_select_all" on public.event_info
    for select to authenticated using (true);

-- =============================================================================
-- STORAGE — políticas para los buckets feed-photos, snapshots, avatars
-- (crea los buckets como "public" antes de correr este bloque)
-- =============================================================================

-- Lectura pública (los buckets son public, pero por si están privados):
drop policy if exists "storage_read_all_atomofest" on storage.objects;
create policy "storage_read_all_atomofest" on storage.objects
    for select to authenticated using (
        bucket_id in ('feed-photos', 'snapshots', 'avatars')
    );

-- Inserción: solo en sus propias carpetas {user_id}/...
drop policy if exists "storage_insert_own_atomofest" on storage.objects;
create policy "storage_insert_own_atomofest" on storage.objects
    for insert to authenticated with check (
        bucket_id in ('feed-photos', 'snapshots', 'avatars')
        and (storage.foldername(name))[1] = auth.uid()::text
    );

drop policy if exists "storage_delete_own_atomofest" on storage.objects;
create policy "storage_delete_own_atomofest" on storage.objects
    for delete to authenticated using (
        bucket_id in ('feed-photos', 'snapshots', 'avatars')
        and (storage.foldername(name))[1] = auth.uid()::text
    );

-- =============================================================================
-- SEED MÍNIMO (opcional)
-- =============================================================================

insert into public.event_info (name, date, time, location, dress_code, description)
select 'Átomo Fest', '2026-06-15', '21:00', 'Centro de Eventos', 'Casual chic', 'La noche más explosiva del año.'
where not exists (select 1 from public.event_info);
