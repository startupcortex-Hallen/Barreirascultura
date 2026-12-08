-- =============================================================================
-- BARREIRAS CULTURA - BANNERS DA HOME E CREDITOS DE IMAGEM
-- =============================================================================

alter table cultura.categories
  add column if not exists image_credit text,
  add column if not exists image_source_url text;

alter table cultura.entities
  add column if not exists image_credit text,
  add column if not exists image_source_url text;

alter table cultura.artists
  add column if not exists image_credit text,
  add column if not exists image_source_url text;

alter table cultura.projects
  add column if not exists image_credit text,
  add column if not exists image_source_url text;

alter table cultura.media
  add column if not exists image_credit text,
  add column if not exists image_source_url text;

alter table cultura.cultural_spaces
  add column if not exists image_credit text,
  add column if not exists image_source_url text;

alter table cultura.collections
  add column if not exists image_credit text,
  add column if not exists image_source_url text;

alter table cultura.home_sections
  add column if not exists image_credit text,
  add column if not exists image_source_url text;

create table if not exists cultura.home_banners (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  subtitle text,
  image_url text not null,
  image_credit text,
  image_source_url text,
  target_type text not null default 'route',
  target_id uuid,
  route text,
  display_order integer not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint home_banners_title_len check (char_length(title) between 2 and 160),
  constraint home_banners_target_type_check check (
    target_type in (
      'category', 'media', 'entity', 'project', 'artist', 'space',
      'collection', 'route'
    )
  ),
  constraint home_banners_target_check check (
    target_type = 'route'
    or target_id is not null
    or route is not null
  )
);

drop trigger if exists bc_set_updated_at on cultura.home_banners;
create trigger bc_set_updated_at
before update on cultura.home_banners
for each row execute function cultura.set_updated_at();

create index if not exists idx_home_banners_active_order
  on cultura.home_banners (active, display_order);

alter table cultura.home_banners enable row level security;

drop policy if exists home_banners_select on cultura.home_banners;
create policy home_banners_select on cultura.home_banners
  for select to anon, authenticated
  using (active or cultura.bc_is_moderator());

drop policy if exists home_banners_manage on cultura.home_banners;
create policy home_banners_manage on cultura.home_banners
  for all to authenticated
  using (cultura.bc_is_admin())
  with check (cultura.bc_is_admin());

grant select on cultura.home_banners to anon, authenticated;
grant insert, update, delete on cultura.home_banners to authenticated;
grant all on cultura.home_banners to service_role;
