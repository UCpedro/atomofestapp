-- =============================================================================
-- ÁTOMO FEST — Feature flag para App Store review
-- =============================================================================
-- Crea una tabla simple key/value. La app lee `party_features` al iniciar:
--   false → modo lite (Inicio, Feed, Capturar, Perfil). Para Apple review.
--   true  → experiencia completa (Fiesta, votaciones, ranking, etc.).
--
-- Para alternar:
--   update public.feature_flags set enabled = true  where key = 'party_features';  -- prod
--   update public.feature_flags set enabled = false where key = 'party_features';  -- review
-- =============================================================================

create table if not exists public.feature_flags (
    key         text primary key,
    enabled     boolean default false,
    updated_at  timestamptz default now()
);

alter table public.feature_flags enable row level security;

drop policy if exists "feature_flags_select_all" on public.feature_flags;
create policy "feature_flags_select_all" on public.feature_flags
    for select to authenticated using (true);

drop policy if exists "feature_flags_admin_write" on public.feature_flags;
create policy "feature_flags_admin_write" on public.feature_flags
    for all to authenticated
    using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true))
    with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true));

-- Default: OFF (modo review). Cámbialo a true cuando tu app esté aprobada.
insert into public.feature_flags (key, enabled) values ('party_features', false)
on conflict (key) do nothing;
