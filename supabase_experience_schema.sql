-- =============================================================================
-- ÁTOMO FEST — Capa de experiencia del evento
-- Pega en: Supabase → SQL Editor → New query → Run
-- Bucket adicional a crear en Storage (public): time-capsules
-- =============================================================================

-- =============================================================================
-- VOTACIONES
-- =============================================================================
create table if not exists public.polls (
    id          uuid primary key default gen_random_uuid(),
    question    text not null,
    category    text,
    is_active   boolean default true,
    created_by  uuid references public.profiles(id),
    created_at  timestamptz default now()
);
create index if not exists polls_active_idx on public.polls (is_active, created_at desc);

create table if not exists public.poll_options (
    id         uuid primary key default gen_random_uuid(),
    poll_id    uuid references public.polls(id) on delete cascade,
    text       text not null,
    created_at timestamptz default now()
);
create index if not exists poll_options_poll_idx on public.poll_options (poll_id);

create table if not exists public.poll_votes (
    id         uuid primary key default gen_random_uuid(),
    poll_id    uuid references public.polls(id) on delete cascade,
    option_id  uuid references public.poll_options(id) on delete cascade,
    user_id    uuid references public.profiles(id) on delete cascade,
    created_at timestamptz default now(),
    unique (poll_id, user_id)
);
create index if not exists poll_votes_poll_idx on public.poll_votes (poll_id);

alter table public.polls        enable row level security;
alter table public.poll_options enable row level security;
alter table public.poll_votes   enable row level security;

drop policy if exists "polls_select_all"      on public.polls;
create policy "polls_select_all" on public.polls for select to authenticated using (true);
drop policy if exists "polls_admin_insert"    on public.polls;
create policy "polls_admin_insert" on public.polls for insert to authenticated
    with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true));
drop policy if exists "polls_admin_update"    on public.polls;
create policy "polls_admin_update" on public.polls for update to authenticated
    using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true));

drop policy if exists "poll_options_select_all" on public.poll_options;
create policy "poll_options_select_all" on public.poll_options for select to authenticated using (true);
drop policy if exists "poll_options_admin_insert" on public.poll_options;
create policy "poll_options_admin_insert" on public.poll_options for insert to authenticated
    with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true));

drop policy if exists "poll_votes_select_all" on public.poll_votes;
create policy "poll_votes_select_all" on public.poll_votes for select to authenticated using (true);
drop policy if exists "poll_votes_insert_self" on public.poll_votes;
create policy "poll_votes_insert_self" on public.poll_votes for insert to authenticated
    with check (auth.uid() = user_id);

-- =============================================================================
-- PIDE UNA CANCIÓN
-- =============================================================================
create table if not exists public.song_requests (
    id         uuid primary key default gen_random_uuid(),
    user_id    uuid references public.profiles(id) on delete cascade,
    title      text not null,
    artist     text,
    status     text default 'pending',
    created_at timestamptz default now()
);
create index if not exists song_requests_status_idx on public.song_requests (status, created_at desc);

create table if not exists public.song_request_votes (
    id              uuid primary key default gen_random_uuid(),
    song_request_id uuid references public.song_requests(id) on delete cascade,
    user_id         uuid references public.profiles(id) on delete cascade,
    created_at      timestamptz default now(),
    unique (song_request_id, user_id)
);

alter table public.song_requests       enable row level security;
alter table public.song_request_votes  enable row level security;

drop policy if exists "song_requests_select_all" on public.song_requests;
create policy "song_requests_select_all" on public.song_requests for select to authenticated using (true);
drop policy if exists "song_requests_insert_self" on public.song_requests;
create policy "song_requests_insert_self" on public.song_requests for insert to authenticated
    with check (auth.uid() = user_id);
drop policy if exists "song_requests_admin_update" on public.song_requests;
create policy "song_requests_admin_update" on public.song_requests for update to authenticated
    using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true));
drop policy if exists "song_requests_delete_self_or_admin" on public.song_requests;
create policy "song_requests_delete_self_or_admin" on public.song_requests for delete to authenticated
    using (auth.uid() = user_id or exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true));

drop policy if exists "song_request_votes_select_all" on public.song_request_votes;
create policy "song_request_votes_select_all" on public.song_request_votes for select to authenticated using (true);
drop policy if exists "song_request_votes_insert_self" on public.song_request_votes;
create policy "song_request_votes_insert_self" on public.song_request_votes for insert to authenticated
    with check (auth.uid() = user_id);
drop policy if exists "song_request_votes_delete_self" on public.song_request_votes;
create policy "song_request_votes_delete_self" on public.song_request_votes for delete to authenticated
    using (auth.uid() = user_id);

-- =============================================================================
-- MAPA / ZONAS
-- =============================================================================
create table if not exists public.event_zones (
    id          uuid primary key default gen_random_uuid(),
    name        text not null,
    description text,
    position_x  double precision,
    position_y  double precision,
    icon        text,
    created_at  timestamptz default now()
);
alter table public.event_zones enable row level security;
drop policy if exists "event_zones_select_all" on public.event_zones;
create policy "event_zones_select_all" on public.event_zones for select to authenticated using (true);
drop policy if exists "event_zones_admin_write" on public.event_zones;
create policy "event_zones_admin_write" on public.event_zones for all to authenticated
    using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true))
    with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true));

-- =============================================================================
-- AGENDA / FOTO GRUPAL
-- =============================================================================
create table if not exists public.event_schedule (
    id                 uuid primary key default gen_random_uuid(),
    key                text unique not null,
    title              text not null,
    scheduled_at       timestamptz,
    featured_post_id   uuid references public.photo_posts(id),
    created_at         timestamptz default now()
);
alter table public.event_schedule enable row level security;
drop policy if exists "event_schedule_select_all" on public.event_schedule;
create policy "event_schedule_select_all" on public.event_schedule for select to authenticated using (true);
drop policy if exists "event_schedule_admin_write" on public.event_schedule;
create policy "event_schedule_admin_write" on public.event_schedule for all to authenticated
    using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true))
    with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true));

-- =============================================================================
-- RETOS
-- =============================================================================
create table if not exists public.challenges (
    id              uuid primary key default gen_random_uuid(),
    title           text not null,
    description     text,
    points          integer default 10,
    challenge_type  text default 'manual',
    is_active       boolean default true,
    created_at      timestamptz default now()
);

create table if not exists public.user_challenges (
    id            uuid primary key default gen_random_uuid(),
    user_id       uuid references public.profiles(id) on delete cascade,
    challenge_id  uuid references public.challenges(id) on delete cascade,
    is_completed  boolean default false,
    completed_at  timestamptz,
    created_at    timestamptz default now(),
    unique (user_id, challenge_id)
);

alter table public.challenges       enable row level security;
alter table public.user_challenges  enable row level security;

drop policy if exists "challenges_select_all" on public.challenges;
create policy "challenges_select_all" on public.challenges for select to authenticated using (true);
drop policy if exists "challenges_admin_write" on public.challenges;
create policy "challenges_admin_write" on public.challenges for all to authenticated
    using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true))
    with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true));

drop policy if exists "user_challenges_select_self" on public.user_challenges;
create policy "user_challenges_select_self" on public.user_challenges for select to authenticated
    using (auth.uid() = user_id);
drop policy if exists "user_challenges_upsert_self" on public.user_challenges;
create policy "user_challenges_upsert_self" on public.user_challenges for insert to authenticated
    with check (auth.uid() = user_id);
drop policy if exists "user_challenges_update_self" on public.user_challenges;
create policy "user_challenges_update_self" on public.user_challenges for update to authenticated
    using (auth.uid() = user_id);

-- Función RPC para completar un reto y sumar puntos.
create or replace function public.complete_challenge(p_challenge_id uuid)
returns void
language plpgsql
security definer
as $$
declare
    v_points integer;
    v_user   uuid := auth.uid();
    v_already boolean;
begin
    if v_user is null then
        raise exception 'no auth';
    end if;
    select c.points into v_points from public.challenges c where c.id = p_challenge_id;
    if v_points is null then return; end if;

    select exists (
        select 1 from public.user_challenges
        where user_id = v_user and challenge_id = p_challenge_id and is_completed = true
    ) into v_already;
    if v_already then return; end if;

    insert into public.user_challenges (user_id, challenge_id, is_completed, completed_at)
    values (v_user, p_challenge_id, true, now())
    on conflict (user_id, challenge_id)
    do update set is_completed = true, completed_at = now();

    update public.profiles set atom_points = coalesce(atom_points,0) + v_points where id = v_user;
end;
$$;
grant execute on function public.complete_challenge(uuid) to authenticated;

-- =============================================================================
-- RULETA ÁTOMO
-- =============================================================================
create table if not exists public.roulette_spins (
    id              uuid primary key default gen_random_uuid(),
    user_id         uuid references public.profiles(id) on delete cascade unique,
    result          text not null,
    points_awarded  integer default 0,
    created_at      timestamptz default now()
);
alter table public.roulette_spins enable row level security;
drop policy if exists "roulette_select_self" on public.roulette_spins;
create policy "roulette_select_self" on public.roulette_spins for select to authenticated
    using (auth.uid() = user_id);
drop policy if exists "roulette_insert_self" on public.roulette_spins;
create policy "roulette_insert_self" on public.roulette_spins for insert to authenticated
    with check (auth.uid() = user_id);

create or replace function public.spin_roulette()
returns table (result text, points_awarded integer)
language plpgsql
security definer
as $$
declare
    v_user   uuid := auth.uid();
    v_roll   integer;
    v_result text;
    v_points integer;
begin
    if v_user is null then raise exception 'no auth'; end if;
    if exists (select 1 from public.roulette_spins where user_id = v_user) then
        raise exception 'already spun';
    end if;

    v_roll := floor(random() * 100)::int;
    if v_roll < 25 then
        v_result := '+10 puntos'; v_points := 10;
    elsif v_roll < 45 then
        v_result := '+20 puntos'; v_points := 20;
    elsif v_roll < 65 then
        v_result := 'Reto sorpresa'; v_points := 0;
    elsif v_roll < 80 then
        v_result := 'Medalla secreta'; v_points := 50;
    else
        v_result := 'Nada esta vez'; v_points := 0;
    end if;

    insert into public.roulette_spins (user_id, result, points_awarded)
    values (v_user, v_result, v_points);
    if v_points > 0 then
        update public.profiles set atom_points = coalesce(atom_points,0) + v_points where id = v_user;
    end if;
    return query select v_result, v_points;
end;
$$;
grant execute on function public.spin_roulette() to authenticated;

-- =============================================================================
-- LEADERBOARDS (vistas)
-- =============================================================================
create or replace view public.leaderboard_photos as
select p.id as user_id, p.display_name, p.avatar_url,
       count(pp.id)::int as total_photos
from public.profiles p
left join public.photo_posts pp on pp.user_id = p.id and pp.is_hidden = false
group by p.id, p.display_name, p.avatar_url
order by total_photos desc;

create or replace view public.leaderboard_challenges as
select p.id as user_id, p.display_name, p.avatar_url,
       count(uc.id)::int as completed_challenges
from public.profiles p
left join public.user_challenges uc on uc.user_id = p.id and uc.is_completed = true
group by p.id, p.display_name, p.avatar_url
order by completed_challenges desc;

create or replace view public.leaderboard_reactions as
select p.id as user_id, p.display_name, p.avatar_url,
       coalesce(sum(pp.reaction_fire + pp.reaction_heart + pp.reaction_laugh + pp.reaction_atom)::int, 0)
           as total_reactions_received
from public.profiles p
left join public.photo_posts pp on pp.user_id = p.id and pp.is_hidden = false
group by p.id, p.display_name, p.avatar_url
order by total_reactions_received desc;

create or replace view public.leaderboard_viral_posts as
select pp.id as post_id, pp.user_id, pp.image_url,
       p.display_name,
       (pp.reaction_fire + pp.reaction_heart + pp.reaction_laugh + pp.reaction_atom)::int as total_reactions
from public.photo_posts pp
join public.profiles p on p.id = pp.user_id
where pp.is_hidden = false
order by total_reactions desc;

grant select on public.leaderboard_photos       to authenticated;
grant select on public.leaderboard_challenges   to authenticated;
grant select on public.leaderboard_reactions    to authenticated;
grant select on public.leaderboard_viral_posts  to authenticated;

-- =============================================================================
-- CÁPSULA DEL TIEMPO
-- =============================================================================
create table if not exists public.time_capsules (
    id         uuid primary key default gen_random_uuid(),
    user_id    uuid references public.profiles(id) on delete cascade,
    message    text,
    image_url  text,
    unlock_at  timestamptz not null,
    created_at timestamptz default now()
);
create index if not exists time_capsules_unlock_idx on public.time_capsules (unlock_at);

alter table public.time_capsules enable row level security;
drop policy if exists "time_capsules_select_self_or_unlocked" on public.time_capsules;
create policy "time_capsules_select_self_or_unlocked" on public.time_capsules for select to authenticated
    using (auth.uid() = user_id or unlock_at <= now());
drop policy if exists "time_capsules_insert_self" on public.time_capsules;
create policy "time_capsules_insert_self" on public.time_capsules for insert to authenticated
    with check (auth.uid() = user_id);
drop policy if exists "time_capsules_delete_self" on public.time_capsules;
create policy "time_capsules_delete_self" on public.time_capsules for delete to authenticated
    using (auth.uid() = user_id);

-- Storage policies para bucket time-capsules
drop policy if exists "storage_read_capsules" on storage.objects;
create policy "storage_read_capsules" on storage.objects for select to authenticated
    using (bucket_id = 'time-capsules');
drop policy if exists "storage_insert_own_capsules" on storage.objects;
create policy "storage_insert_own_capsules" on storage.objects for insert to authenticated
    with check (bucket_id = 'time-capsules' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists "storage_delete_own_capsules" on storage.objects;
create policy "storage_delete_own_capsules" on storage.objects for delete to authenticated
    using (bucket_id = 'time-capsules' and (storage.foldername(name))[1] = auth.uid()::text);

-- =============================================================================
-- BINGO
-- =============================================================================
create table if not exists public.bingo_tiles (
    id         uuid primary key default gen_random_uuid(),
    text       text not null,
    position   integer not null,
    created_at timestamptz default now()
);

create table if not exists public.user_bingo_tiles (
    id          uuid primary key default gen_random_uuid(),
    user_id     uuid references public.profiles(id) on delete cascade,
    tile_id     uuid references public.bingo_tiles(id) on delete cascade,
    is_checked  boolean default false,
    checked_at  timestamptz,
    unique (user_id, tile_id)
);

alter table public.bingo_tiles       enable row level security;
alter table public.user_bingo_tiles  enable row level security;

drop policy if exists "bingo_tiles_select_all" on public.bingo_tiles;
create policy "bingo_tiles_select_all" on public.bingo_tiles for select to authenticated using (true);
drop policy if exists "bingo_tiles_admin_write" on public.bingo_tiles;
create policy "bingo_tiles_admin_write" on public.bingo_tiles for all to authenticated
    using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true))
    with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true));

drop policy if exists "user_bingo_select_self" on public.user_bingo_tiles;
create policy "user_bingo_select_self" on public.user_bingo_tiles for select to authenticated
    using (auth.uid() = user_id);
drop policy if exists "user_bingo_upsert_self" on public.user_bingo_tiles;
create policy "user_bingo_upsert_self" on public.user_bingo_tiles for insert to authenticated
    with check (auth.uid() = user_id);
drop policy if exists "user_bingo_update_self" on public.user_bingo_tiles;
create policy "user_bingo_update_self" on public.user_bingo_tiles for update to authenticated
    using (auth.uid() = user_id);

-- =============================================================================
-- CHECK-IN
-- =============================================================================
create table if not exists public.check_ins (
    id              uuid primary key default gen_random_uuid(),
    user_id         uuid references public.profiles(id) on delete cascade unique,
    checked_in_at   timestamptz default now()
);
alter table public.check_ins enable row level security;
drop policy if exists "check_ins_select_self" on public.check_ins;
create policy "check_ins_select_self" on public.check_ins for select to authenticated
    using (auth.uid() = user_id or exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true));
drop policy if exists "check_ins_insert_self" on public.check_ins;
create policy "check_ins_insert_self" on public.check_ins for insert to authenticated
    with check (auth.uid() = user_id);

-- =============================================================================
-- FRASE DE LA NOCHE
-- =============================================================================
create table if not exists public.night_phrases (
    id         uuid primary key default gen_random_uuid(),
    user_id    uuid references public.profiles(id) on delete cascade,
    text       text not null check (char_length(text) <= 120),
    created_at timestamptz default now(),
    unique (user_id)
);

create table if not exists public.night_phrase_votes (
    id         uuid primary key default gen_random_uuid(),
    phrase_id  uuid references public.night_phrases(id) on delete cascade,
    user_id    uuid references public.profiles(id) on delete cascade,
    created_at timestamptz default now(),
    unique (phrase_id, user_id)
);

alter table public.night_phrases       enable row level security;
alter table public.night_phrase_votes  enable row level security;

drop policy if exists "night_phrases_select_all" on public.night_phrases;
create policy "night_phrases_select_all" on public.night_phrases for select to authenticated using (true);
drop policy if exists "night_phrases_upsert_self" on public.night_phrases;
create policy "night_phrases_upsert_self" on public.night_phrases for insert to authenticated
    with check (auth.uid() = user_id);
drop policy if exists "night_phrases_update_self" on public.night_phrases;
create policy "night_phrases_update_self" on public.night_phrases for update to authenticated
    using (auth.uid() = user_id);
drop policy if exists "night_phrases_delete_self" on public.night_phrases;
create policy "night_phrases_delete_self" on public.night_phrases for delete to authenticated
    using (auth.uid() = user_id);

drop policy if exists "night_phrase_votes_select_all" on public.night_phrase_votes;
create policy "night_phrase_votes_select_all" on public.night_phrase_votes for select to authenticated using (true);
drop policy if exists "night_phrase_votes_insert_self" on public.night_phrase_votes;
create policy "night_phrase_votes_insert_self" on public.night_phrase_votes for insert to authenticated
    with check (auth.uid() = user_id);

-- =============================================================================
-- SEEDS
-- =============================================================================

-- Retos iniciales
insert into public.challenges (title, description, points, challenge_type)
select * from (values
    ('Sube una foto con 3 personas', 'Captura un momento grupal', 20, 'manual'),
    ('Pide una canción', 'Comparte tu hit', 10, 'auto_song'),
    ('Usa tus 3 cupones', 'Aprovecha lo que te toca', 30, 'auto_coupons'),
    ('Reacciona a 5 fotos', 'Apoya al resto', 15, 'manual'),
    ('Encuentra a alguien con outfit morado', 'Reto visual', 25, 'manual')
) as v(title, description, points, challenge_type)
where not exists (select 1 from public.challenges);

-- Bingo tiles
insert into public.bingo_tiles (text, position)
select * from (values
    ('Alguien pide reggaetón antiguo', 1),
    ('Foto grupal', 2),
    ('Se acaba el hielo', 3),
    ('Alguien canta a todo pulmón', 4),
    ('Aparece un ex', 5),
    ('Se cae un vaso', 6),
    ('Alguien pierde algo', 7),
    ('Todos gritan una canción', 8),
    ('Alguien llega tarde', 9),
    ('Se pide una canción repetida', 10),
    ('Selfie grupal', 11),
    ('Se acaba un cupón', 12),
    ('Hay momento épico', 13),
    ('Alguien dice "una más y nos vamos"', 14),
    ('Foto borrosa legendaria', 15),
    ('Baile improvisado', 16)
) as v(text, position)
where not exists (select 1 from public.bingo_tiles);

-- Zonas del mapa
insert into public.event_zones (name, description, position_x, position_y, icon)
select * from (values
    ('Barra',         'Tragos y bebidas',           0.20, 0.30, 'wineglass.fill'),
    ('Baños',         'Por aquí, sin filas',        0.85, 0.25, 'toilet.fill'),
    ('Pista',         'El corazón de la fiesta',    0.50, 0.55, 'music.note.list'),
    ('Terraza',       'Aire fresco y vista',        0.80, 0.75, 'leaf.fill'),
    ('Punto de agua', 'Hidrátate',                  0.30, 0.70, 'drop.fill'),
    ('Zona de fotos', 'Ven a brillar',              0.65, 0.30, 'camera.fill'),
    ('Entrada/Salida','Aquí todo empieza y termina',0.10, 0.85, 'door.right.hand.open')
) as v(name, description, position_x, position_y, icon)
where not exists (select 1 from public.event_zones);

-- Votaciones iniciales (con sus opciones)
do $$
declare
    v_poll_id uuid;
begin
    if not exists (select 1 from public.polls where category = 'main') then
        insert into public.polls (question, category, is_active)
        values ('Mejor outfit de la noche', 'main', true) returning id into v_poll_id;
        insert into public.poll_options (poll_id, text) values
            (v_poll_id, 'Total Black'),
            (v_poll_id, 'Neón Power'),
            (v_poll_id, 'Casual Chic'),
            (v_poll_id, 'Extravagante');

        insert into public.polls (question, category, is_active)
        values ('Mejor momento de la noche', 'main', true) returning id into v_poll_id;
        insert into public.poll_options (poll_id, text) values
            (v_poll_id, 'Entrada épica'),
            (v_poll_id, 'Foto grupal'),
            (v_poll_id, 'Pista llena'),
            (v_poll_id, 'After');

        insert into public.polls (question, category, is_active)
        values ('Canción que debería sonar después', 'main', true) returning id into v_poll_id;
        insert into public.poll_options (poll_id, text) values
            (v_poll_id, 'Reggaetón'),
            (v_poll_id, 'House'),
            (v_poll_id, 'Hits 2000s'),
            (v_poll_id, 'Algo lento');
    end if;

    if not exists (select 1 from public.polls where category = 'quick_survey') then
        insert into public.polls (question, category, is_active)
        values ('¿Cómo va la noche?', 'quick_survey', true) returning id into v_poll_id;
        insert into public.poll_options (poll_id, text) values
            (v_poll_id, '🔥 Encendida'),
            (v_poll_id, '😎 Tranqui'),
            (v_poll_id, '😴 Lenta'),
            (v_poll_id, '🚀 Cohete');

        insert into public.polls (question, category, is_active)
        values ('¿Qué falta?', 'quick_survey', true) returning id into v_poll_id;
        insert into public.poll_options (poll_id, text) values
            (v_poll_id, 'Más música'),
            (v_poll_id, 'Más gente'),
            (v_poll_id, 'Más tragos'),
            (v_poll_id, 'Nada, está perfecta');

        insert into public.polls (question, category, is_active)
        values ('¿Barra o pista?', 'quick_survey', true) returning id into v_poll_id;
        insert into public.poll_options (poll_id, text) values
            (v_poll_id, 'Barra 🍸'),
            (v_poll_id, 'Pista 💃');
    end if;
end$$;

-- Schedule: foto grupal
insert into public.event_schedule (key, title, scheduled_at)
select 'group_photo', 'Foto grupal', now() + interval '2 hours'
where not exists (select 1 from public.event_schedule where key = 'group_photo');
