-- =============================================================================
-- BARREIRAS CULTURA - SCHEMA ISOLADO NO SUPABASE
-- Schema: cultura (nao utiliza o schema public compartilhado com outro app)
-- =============================================================================

create extension if not exists pg_trgm with schema extensions;
create schema if not exists cultura;

do $$ begin
  create type cultura.user_role as enum
    ('admin', 'moderator', 'entity_manager', 'contributor', 'user');
exception when duplicate_object then null; end $$;

do $$ begin
  create type cultura.content_status as enum
    ('draft', 'pending', 'approved', 'rejected', 'archived');
exception when duplicate_object then null; end $$;

do $$ begin
  create type cultura.media_kind as enum
    ('video', 'photo', 'interview', 'documentary', 'audio', 'document', 'historic');
exception when duplicate_object then null; end $$;

do $$ begin
  create type cultura.media_visibility as enum
    ('public', 'unlisted', 'private');
exception when duplicate_object then null; end $$;

do $$ begin
  create type cultura.collection_type as enum
    ('hero', 'rail', 'category', 'historic');
exception when duplicate_object then null; end $$;

do $$ begin
  create type cultura.home_section_type as enum
    ('hero', 'media_rail', 'entity_rail', 'artist_rail', 'project_rail',
     'space_rail', 'category_rail', 'editorial');
exception when duplicate_object then null; end $$;

do $$ begin
  create type cultura.content_type as enum
    ('media', 'entity', 'project', 'artist', 'space', 'event');
exception when duplicate_object then null; end $$;

do $$ begin
  create type cultura.report_status as enum
    ('open', 'under_review', 'resolved', 'dismissed');
exception when duplicate_object then null; end $$;

-- -----------------------------------------------------------------------------
-- Perfis
-- -----------------------------------------------------------------------------
create table if not exists cultura.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null default '',
  email text,
  phone text,
  avatar_url text,
  role cultura.user_role not null default 'user',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint profiles_full_name_len check (char_length(full_name) <= 160),
  constraint profiles_phone_len check (phone is null or char_length(phone) <= 40)
);

-- -----------------------------------------------------------------------------
-- Categorias dinamicas
-- -----------------------------------------------------------------------------
create table if not exists cultura.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  slug text not null unique,
  description text not null default '',
  icon text not null default 'culture',
  color text,
  cover_url text,
  display_order integer not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint categories_name_len check (char_length(name) between 2 and 100),
  constraint categories_color_format check (
    color is null or color ~ '^#[0-9A-Fa-f]{6}$'
  )
);

-- -----------------------------------------------------------------------------
-- Entidades e coletivos
-- -----------------------------------------------------------------------------
create table if not exists cultura.entities (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null default '',
  description text not null default '',
  history text not null default '',
  category_id uuid references cultura.categories (id) on delete set null,
  logo_url text,
  cover_url text,
  contact text,
  email text,
  instagram_url text,
  youtube_url text,
  whatsapp text,
  address text,
  neighborhood text,
  district text,
  latitude double precision,
  longitude double precision,
  status cultura.content_status not null default 'pending',
  created_by uuid references cultura.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint entities_name_len check (char_length(name) between 2 and 180),
  constraint entities_latitude_range check (
    latitude is null or latitude between -90 and 90
  ),
  constraint entities_longitude_range check (
    longitude is null or longitude between -180 and 180
  ),
  constraint entities_coords_pair check (
    (latitude is null and longitude is null)
    or (latitude is not null and longitude is not null)
  )
);

create table if not exists cultura.entity_members (
  id uuid primary key default gen_random_uuid(),
  entity_id uuid not null references cultura.entities (id) on delete cascade,
  user_id uuid not null references cultura.profiles (id) on delete cascade,
  member_role text not null default 'member',
  created_at timestamptz not null default now(),
  constraint entity_members_role_check check (
    member_role in ('owner', 'manager', 'member', 'contributor')
  ),
  constraint entity_members_unique unique (entity_id, user_id)
);

-- -----------------------------------------------------------------------------
-- Artistas e agentes culturais
-- -----------------------------------------------------------------------------
create table if not exists cultura.artists (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  artistic_name text,
  biography text not null default '',
  category_id uuid references cultura.categories (id) on delete set null,
  photo_url text,
  contact text,
  instagram_url text,
  status cultura.content_status not null default 'pending',
  created_by uuid references cultura.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint artists_name_len check (char_length(name) between 2 and 180)
);

-- -----------------------------------------------------------------------------
-- Projetos, eventos e colaboradores
-- -----------------------------------------------------------------------------
create table if not exists cultura.projects (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  slug text not null default '',
  description text not null default '',
  objectives text not null default '',
  category_id uuid references cultura.categories (id) on delete set null,
  entity_id uuid references cultura.entities (id) on delete set null,
  cover_url text,
  location text,
  neighborhood text,
  latitude double precision,
  longitude double precision,
  start_date date,
  end_date date,
  collaborators text[] not null default '{}',
  status cultura.content_status not null default 'pending',
  created_by uuid references cultura.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint projects_title_len check (char_length(title) between 2 and 200),
  constraint projects_dates_check check (
    end_date is null or start_date is null or end_date >= start_date
  ),
  constraint projects_latitude_range check (
    latitude is null or latitude between -90 and 90
  ),
  constraint projects_longitude_range check (
    longitude is null or longitude between -180 and 180
  ),
  constraint projects_coords_pair check (
    (latitude is null and longitude is null)
    or (latitude is not null and longitude is not null)
  )
);

create table if not exists cultura.project_collaborators (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references cultura.projects (id) on delete cascade,
  artist_id uuid not null references cultura.artists (id) on delete cascade,
  contribution text,
  created_at timestamptz not null default now(),
  constraint project_collaborators_unique unique (project_id, artist_id)
);

create table if not exists cultura.events (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null default '',
  category_id uuid references cultura.categories (id) on delete set null,
  entity_id uuid references cultura.entities (id) on delete set null,
  project_id uuid references cultura.projects (id) on delete set null,
  cover_url text,
  location text,
  neighborhood text,
  latitude double precision,
  longitude double precision,
  start_at timestamptz,
  end_at timestamptz,
  status cultura.content_status not null default 'pending',
  created_by uuid references cultura.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint events_title_len check (char_length(title) between 2 and 200),
  constraint events_dates_check check (
    end_at is null or start_at is null or end_at >= start_at
  ),
  constraint events_coords_pair check (
    (latitude is null and longitude is null)
    or (latitude is not null and longitude is not null)
  )
);

-- -----------------------------------------------------------------------------
-- Acervo de midias
-- -----------------------------------------------------------------------------
create table if not exists cultura.media (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null default '',
  kind cultura.media_kind not null default 'video',
  youtube_video_id text,
  thumbnail_url text,
  storage_path text,
  external_url text,
  category_id uuid references cultura.categories (id) on delete set null,
  entity_id uuid references cultura.entities (id) on delete set null,
  project_id uuid references cultura.projects (id) on delete set null,
  artist_id uuid references cultura.artists (id) on delete set null,
  author text,
  recorded_at date,
  duration_seconds integer,
  tags text[] not null default '{}',
  visibility cultura.media_visibility not null default 'public',
  status cultura.content_status not null default 'pending',
  featured boolean not null default false,
  display_order integer not null default 0,
  created_by uuid references cultura.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint media_title_len check (char_length(title) between 2 and 200),
  constraint media_youtube_id_format check (
    youtube_video_id is null
    or youtube_video_id ~ '^[A-Za-z0-9_-]{11}$'
  ),
  constraint media_duration_check check (
    duration_seconds is null or duration_seconds >= 0
  )
);

-- -----------------------------------------------------------------------------
-- Espacos culturais
-- -----------------------------------------------------------------------------
create table if not exists cultura.cultural_spaces (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text not null default '',
  category_id uuid references cultura.categories (id) on delete set null,
  address text,
  neighborhood text,
  latitude double precision,
  longitude double precision,
  image_url text,
  contact text,
  status cultura.content_status not null default 'pending',
  created_by uuid references cultura.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint cultural_spaces_name_len check (char_length(name) between 2 and 180),
  constraint cultural_spaces_coords_pair check (
    (latitude is null and longitude is null)
    or (latitude is not null and longitude is not null)
  )
);

-- -----------------------------------------------------------------------------
-- Colecoes, fileiras e destaques da home
-- -----------------------------------------------------------------------------
create table if not exists cultura.collections (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null default '',
  cover_url text,
  collection_type cultura.collection_type not null default 'rail',
  category_id uuid references cultura.categories (id) on delete set null,
  display_order integer not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint collections_title_len check (char_length(title) between 2 and 160)
);

create table if not exists cultura.collection_items (
  id uuid primary key default gen_random_uuid(),
  collection_id uuid not null references cultura.collections (id) on delete cascade,
  content_type cultura.content_type not null,
  content_id uuid not null,
  display_order integer not null default 0,
  constraint collection_items_unique unique (
    collection_id, content_type, content_id
  )
);

create table if not exists cultura.home_sections (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  subtitle text,
  section_type cultura.home_section_type not null default 'media_rail',
  category_id uuid references cultura.categories (id) on delete set null,
  collection_id uuid references cultura.collections (id) on delete set null,
  content_type cultura.content_type,
  content_ids uuid[] not null default '{}',
  cover_url text,
  display_order integer not null default 0,
  active boolean not null default true,
  max_items integer not null default 12,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint home_sections_title_len check (char_length(title) between 2 and 160),
  constraint home_sections_max_items_check check (max_items between 1 and 60)
);

-- -----------------------------------------------------------------------------
-- Moderacao, denuncias, favoritos e progresso
-- -----------------------------------------------------------------------------
create table if not exists cultura.moderation_logs (
  id uuid primary key default gen_random_uuid(),
  moderator_id uuid not null references cultura.profiles (id) on delete cascade,
  content_type cultura.content_type not null,
  content_id uuid not null,
  action text not null,
  reason text,
  created_at timestamptz not null default now()
);

create table if not exists cultura.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid references cultura.profiles (id) on delete set null,
  content_type cultura.content_type not null,
  content_id uuid not null,
  reason text not null,
  status cultura.report_status not null default 'open',
  created_at timestamptz not null default now(),
  resolved_at timestamptz,
  constraint reports_reason_len check (char_length(reason) between 5 and 2000)
);

create table if not exists cultura.favorites (
  user_id uuid not null references cultura.profiles (id) on delete cascade,
  media_id uuid not null references cultura.media (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, media_id)
);

create table if not exists cultura.watch_progress (
  user_id uuid not null references cultura.profiles (id) on delete cascade,
  media_id uuid not null references cultura.media (id) on delete cascade,
  position_seconds integer not null default 0,
  duration_seconds integer not null default 0,
  updated_at timestamptz not null default now(),
  primary key (user_id, media_id)
);

-- -----------------------------------------------------------------------------
-- Indices
-- -----------------------------------------------------------------------------
create index if not exists idx_entities_status on cultura.entities (status);
create index if not exists idx_entities_category on cultura.entities (category_id);
create index if not exists idx_entities_created_by on cultura.entities (created_by);
create index if not exists idx_entities_location on cultura.entities (latitude, longitude);

create index if not exists idx_entity_members_user on cultura.entity_members (user_id);
create index if not exists idx_artists_status on cultura.artists (status);
create index if not exists idx_artists_category on cultura.artists (category_id);
create index if not exists idx_artists_created_by on cultura.artists (created_by);

create index if not exists idx_projects_status on cultura.projects (status);
create index if not exists idx_projects_category on cultura.projects (category_id);
create index if not exists idx_projects_entity on cultura.projects (entity_id);
create index if not exists idx_projects_created_by on cultura.projects (created_by);

create index if not exists idx_events_status on cultura.events (status);
create index if not exists idx_events_category on cultura.events (category_id);
create index if not exists idx_events_start_at on cultura.events (start_at);

create index if not exists idx_media_status on cultura.media (status);
create index if not exists idx_media_kind on cultura.media (kind);
create index if not exists idx_media_category on cultura.media (category_id);
create index if not exists idx_media_entity on cultura.media (entity_id);
create index if not exists idx_media_project on cultura.media (project_id);
create index if not exists idx_media_artist on cultura.media (artist_id);
create index if not exists idx_media_created_by on cultura.media (created_by);
create index if not exists idx_media_featured on cultura.media (featured, display_order);

create index if not exists idx_spaces_status on cultura.cultural_spaces (status);
create index if not exists idx_spaces_category on cultura.cultural_spaces (category_id);
create index if not exists idx_spaces_location on cultura.cultural_spaces (latitude, longitude);

create index if not exists idx_collections_active_order on cultura.collections (active, display_order);
create index if not exists idx_collection_items_collection on cultura.collection_items (collection_id, display_order);
create index if not exists idx_home_sections_active_order on cultura.home_sections (active, display_order);
create index if not exists idx_reports_status on cultura.reports (status);
create index if not exists idx_watch_progress_updated on cultura.watch_progress (updated_at);

-- Indices de busca tolerantes a acentos: usam o schema onde pg_trgm estiver
-- instalado (extensions em projetos antigos, public em projetos novos).
do $$
declare
  trgm_schema text;
begin
  select n.nspname
    into trgm_schema
    from pg_extension e
    join pg_namespace n on n.oid = e.extnamespace
   where e.extname = 'pg_trgm';

  if trgm_schema is not null then
    execute format(
      'create index if not exists idx_entities_name_trgm '
      'on cultura.entities using gin (name %I.gin_trgm_ops)',
      trgm_schema
    );
    execute format(
      'create index if not exists idx_projects_title_trgm '
      'on cultura.projects using gin (title %I.gin_trgm_ops)',
      trgm_schema
    );
    execute format(
      'create index if not exists idx_media_title_trgm '
      'on cultura.media using gin (title %I.gin_trgm_ops)',
      trgm_schema
    );
  end if;
end;
$$;

-- -----------------------------------------------------------------------------
-- Funcoes auxiliares
-- -----------------------------------------------------------------------------
create or replace function cultura.set_updated_at()
returns trigger
language plpgsql
set search_path = cultura, pg_temp
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace function cultura.bc_current_role()
returns cultura.user_role
language sql
stable
security definer
set search_path = cultura, pg_temp
as $$
  select role from cultura.profiles where id = auth.uid();
$$;

create or replace function cultura.bc_is_admin()
returns boolean
language sql
stable
security definer
set search_path = cultura, pg_temp
as $$
  select exists (
    select 1 from cultura.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

create or replace function cultura.bc_is_moderator()
returns boolean
language sql
stable
security definer
set search_path = cultura, pg_temp
as $$
  select exists (
    select 1 from cultura.profiles
    where id = auth.uid() and role in ('admin', 'moderator')
  );
$$;

create or replace function cultura.bc_is_contributor()
returns boolean
language sql
stable
security definer
set search_path = cultura, pg_temp
as $$
  select exists (
    select 1 from cultura.profiles
    where id = auth.uid()
      and role in ('admin', 'moderator', 'entity_manager', 'contributor')
  );
$$;

create or replace function cultura.bc_can_manage_entity(target_id uuid)
returns boolean
language plpgsql
stable
security definer
set search_path = cultura, pg_temp
as $$
begin
  if target_id is null then
    return false;
  end if;
  if cultura.bc_is_moderator() then
    return true;
  end if;
  if exists (
    select 1 from cultura.entities e
    where e.id = target_id and e.created_by = auth.uid()
  ) then
    return true;
  end if;
  return exists (
    select 1 from cultura.entity_members em
    where em.entity_id = target_id
      and em.user_id = auth.uid()
      and em.member_role in ('owner', 'manager')
  );
end;
$$;

create or replace function cultura.bc_can_contribute_to_entity(target_id uuid)
returns boolean
language plpgsql
stable
security definer
set search_path = cultura, pg_temp
as $$
begin
  if target_id is null then
    return true;
  end if;
  if cultura.bc_can_manage_entity(target_id) then
    return true;
  end if;
  if not cultura.bc_is_contributor() then
    return false;
  end if;
  return exists (
    select 1 from cultura.entity_members em
    where em.entity_id = target_id
      and em.user_id = auth.uid()
      and em.member_role in ('owner', 'manager', 'contributor')
  );
end;
$$;

create or replace function cultura.bc_can_manage_project(target_id uuid)
returns boolean
language plpgsql
stable
security definer
set search_path = cultura, pg_temp
as $$
begin
  if target_id is null then
    return false;
  end if;
  if cultura.bc_is_moderator() then
    return true;
  end if;
  return exists (
    select 1 from cultura.projects p
    where p.id = target_id
      and (
        p.created_by = auth.uid()
        or (p.entity_id is not null and cultura.bc_can_manage_entity(p.entity_id))
      )
  );
end;
$$;

-- Cria o perfil automaticamente no cadastro.
create or replace function cultura.bc_handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = cultura, public, pg_temp
as $$
begin
  insert into cultura.profiles (id, full_name, email, role)
  values (
    new.id,
    coalesce(
      nullif(new.raw_user_meta_data ->> 'full_name', ''),
      nullif(new.raw_user_meta_data ->> 'nome', ''),
      split_part(coalesce(new.email, ''), '@', 1)
    ),
    new.email,
    'user'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists bc_on_auth_user_created on auth.users;
create trigger bc_on_auth_user_created
after insert on auth.users
for each row execute function cultura.bc_handle_new_user();

-- Impede que um usuario comum altere o proprio papel.
create or replace function cultura.bc_guard_profile_role()
returns trigger
language plpgsql
security definer
set search_path = cultura, pg_temp
as $$
begin
  if auth.uid() is not null and not cultura.bc_is_moderator() then
    new.role := old.role;
    new.id := old.id;
  end if;
  return new;
end;
$$;

drop trigger if exists bc_guard_profile_role on cultura.profiles;
create trigger bc_guard_profile_role
before update on cultura.profiles
for each row execute function cultura.bc_guard_profile_role();

-- Conteudo enviado por usuario comum entra como rascunho/pendente.
create or replace function cultura.bc_guard_content_status()
returns trigger
language plpgsql
security definer
set search_path = cultura, pg_temp
as $$
begin
  if auth.uid() is not null and not cultura.bc_is_moderator() then
    if tg_op = 'INSERT' then
      if new.status not in ('draft', 'pending') then
        new.status := 'pending';
      end if;
    elsif tg_op = 'UPDATE' then
      new.status := old.status;
    end if;
  end if;
  return new;
end;
$$;

-- O autor e sempre o usuario autenticado.
create or replace function cultura.bc_set_created_by()
returns trigger
language plpgsql
security definer
set search_path = cultura, pg_temp
as $$
begin
  if tg_op = 'INSERT' and auth.uid() is not null then
    new.created_by := auth.uid();
  end if;
  return new;
end;
$$;

do $$
declare
  tabela text;
begin
  foreach tabela in array array[
    'entities', 'artists', 'projects', 'events', 'media', 'cultural_spaces'
  ]
  loop
    execute format(
      'drop trigger if exists bc_set_updated_at on cultura.%I',
      tabela
    );
    execute format(
      'create trigger bc_set_updated_at before update on cultura.%I '
      'for each row execute function cultura.set_updated_at()',
      tabela
    );
    execute format(
      'drop trigger if exists bc_guard_content_status on cultura.%I',
      tabela
    );
    execute format(
      'create trigger bc_guard_content_status before insert or update on cultura.%I '
      'for each row execute function cultura.bc_guard_content_status()',
      tabela
    );
    execute format(
      'drop trigger if exists bc_set_created_by on cultura.%I',
      tabela
    );
    execute format(
      'create trigger bc_set_created_by before insert on cultura.%I '
      'for each row execute function cultura.bc_set_created_by()',
      tabela
    );
  end loop;

  foreach tabela in array array[
    'profiles', 'categories', 'collections', 'home_sections'
  ]
  loop
    execute format(
      'drop trigger if exists bc_set_updated_at on cultura.%I',
      tabela
    );
    execute format(
      'create trigger bc_set_updated_at before update on cultura.%I '
      'for each row execute function cultura.set_updated_at()',
      tabela
    );
  end loop;
end;
$$;

-- -----------------------------------------------------------------------------
-- Privilegios (RLS continua obrigatoria)
-- -----------------------------------------------------------------------------
grant usage on schema cultura to anon, authenticated, service_role;
grant select on all tables in schema cultura to anon, authenticated;
grant insert, update, delete on all tables in schema cultura to authenticated;
grant all on all tables in schema cultura to service_role;
grant usage, select on all sequences in schema cultura to anon, authenticated, service_role;
grant execute on all functions in schema cultura to anon, authenticated, service_role;

alter default privileges in schema cultura
  grant select on tables to anon, authenticated;
alter default privileges in schema cultura
  grant insert, update, delete on tables to authenticated;
alter default privileges in schema cultura
  grant all on tables to service_role;
alter default privileges in schema cultura
  grant usage, select on sequences to anon, authenticated, service_role;
alter default privileges in schema cultura
  grant execute on functions to anon, authenticated, service_role;
