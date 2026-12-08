-- =============================================================================
-- BARREIRAS CULTURA - RLS
-- Conteudo publico somente aprovado. Envios entram como pendentes.
-- =============================================================================

alter table cultura.profiles enable row level security;
alter table cultura.categories enable row level security;
alter table cultura.entities enable row level security;
alter table cultura.entity_members enable row level security;
alter table cultura.artists enable row level security;
alter table cultura.projects enable row level security;
alter table cultura.project_collaborators enable row level security;
alter table cultura.events enable row level security;
alter table cultura.media enable row level security;
alter table cultura.cultural_spaces enable row level security;
alter table cultura.collections enable row level security;
alter table cultura.collection_items enable row level security;
alter table cultura.home_sections enable row level security;
alter table cultura.moderation_logs enable row level security;
alter table cultura.reports enable row level security;
alter table cultura.favorites enable row level security;
alter table cultura.watch_progress enable row level security;

-- -----------------------------------------------------------------------------
-- Perfis
-- -----------------------------------------------------------------------------
drop policy if exists profiles_select on cultura.profiles;
create policy profiles_select on cultura.profiles
  for select to authenticated
  using (id = auth.uid() or cultura.bc_is_moderator());

drop policy if exists profiles_insert on cultura.profiles;
create policy profiles_insert on cultura.profiles
  for insert to authenticated
  with check (id = auth.uid());

drop policy if exists profiles_update on cultura.profiles;
create policy profiles_update on cultura.profiles
  for update to authenticated
  using (id = auth.uid() or cultura.bc_is_admin())
  with check (id = auth.uid() or cultura.bc_is_admin());

-- -----------------------------------------------------------------------------
-- Categorias
-- -----------------------------------------------------------------------------
drop policy if exists categories_select on cultura.categories;
create policy categories_select on cultura.categories
  for select to anon, authenticated
  using (active or cultura.bc_is_moderator());

drop policy if exists categories_manage on cultura.categories;
create policy categories_manage on cultura.categories
  for all to authenticated
  using (cultura.bc_is_admin())
  with check (cultura.bc_is_admin());

-- -----------------------------------------------------------------------------
-- Entidades
-- -----------------------------------------------------------------------------
drop policy if exists entities_select on cultura.entities;
create policy entities_select on cultura.entities
  for select to anon, authenticated
  using (
    status = 'approved'
    or created_by = auth.uid()
    or cultura.bc_can_manage_entity(id)
    or cultura.bc_is_moderator()
  );

drop policy if exists entities_insert on cultura.entities;
create policy entities_insert on cultura.entities
  for insert to authenticated
  with check (
    cultura.bc_is_contributor()
    and created_by = auth.uid()
    and (status in ('draft', 'pending') or cultura.bc_is_moderator())
  );

drop policy if exists entities_update on cultura.entities;
create policy entities_update on cultura.entities
  for update to authenticated
  using (
    created_by = auth.uid()
    or cultura.bc_can_manage_entity(id)
    or cultura.bc_is_moderator()
  )
  with check (
    created_by = auth.uid()
    or cultura.bc_can_manage_entity(id)
    or cultura.bc_is_moderator()
  );

drop policy if exists entities_delete on cultura.entities;
create policy entities_delete on cultura.entities
  for delete to authenticated
  using (
    created_by = auth.uid()
    or cultura.bc_can_manage_entity(id)
    or cultura.bc_is_moderator()
  );

-- -----------------------------------------------------------------------------
-- Membros de entidades
-- -----------------------------------------------------------------------------
drop policy if exists entity_members_select on cultura.entity_members;
create policy entity_members_select on cultura.entity_members
  for select to authenticated
  using (
    user_id = auth.uid()
    or cultura.bc_can_manage_entity(entity_id)
    or cultura.bc_is_moderator()
  );

drop policy if exists entity_members_manage on cultura.entity_members;
create policy entity_members_manage on cultura.entity_members
  for all to authenticated
  using (
    cultura.bc_can_manage_entity(entity_id)
    or cultura.bc_is_moderator()
  )
  with check (
    cultura.bc_can_manage_entity(entity_id)
    or cultura.bc_is_moderator()
  );

-- -----------------------------------------------------------------------------
-- Artistas
-- -----------------------------------------------------------------------------
drop policy if exists artists_select on cultura.artists;
create policy artists_select on cultura.artists
  for select to anon, authenticated
  using (
    status = 'approved'
    or created_by = auth.uid()
    or cultura.bc_is_moderator()
  );

drop policy if exists artists_insert on cultura.artists;
create policy artists_insert on cultura.artists
  for insert to authenticated
  with check (
    cultura.bc_is_contributor()
    and created_by = auth.uid()
    and (status in ('draft', 'pending') or cultura.bc_is_moderator())
  );

drop policy if exists artists_update on cultura.artists;
create policy artists_update on cultura.artists
  for update to authenticated
  using (created_by = auth.uid() or cultura.bc_is_moderator())
  with check (created_by = auth.uid() or cultura.bc_is_moderator());

drop policy if exists artists_delete on cultura.artists;
create policy artists_delete on cultura.artists
  for delete to authenticated
  using (created_by = auth.uid() or cultura.bc_is_moderator());

-- -----------------------------------------------------------------------------
-- Projetos
-- -----------------------------------------------------------------------------
drop policy if exists projects_select on cultura.projects;
create policy projects_select on cultura.projects
  for select to anon, authenticated
  using (
    status = 'approved'
    or created_by = auth.uid()
    or (entity_id is not null and cultura.bc_can_manage_entity(entity_id))
    or cultura.bc_can_manage_project(id)
    or cultura.bc_is_moderator()
  );

drop policy if exists projects_insert on cultura.projects;
create policy projects_insert on cultura.projects
  for insert to authenticated
  with check (
    cultura.bc_is_contributor()
    and created_by = auth.uid()
    and (status in ('draft', 'pending') or cultura.bc_is_moderator())
    and (
      entity_id is null
      or cultura.bc_can_contribute_to_entity(entity_id)
    )
  );

drop policy if exists projects_update on cultura.projects;
create policy projects_update on cultura.projects
  for update to authenticated
  using (
    created_by = auth.uid()
    or cultura.bc_can_manage_project(id)
    or cultura.bc_is_moderator()
  )
  with check (
    created_by = auth.uid()
    or cultura.bc_can_manage_project(id)
    or cultura.bc_is_moderator()
  );

drop policy if exists projects_delete on cultura.projects;
create policy projects_delete on cultura.projects
  for delete to authenticated
  using (
    created_by = auth.uid()
    or cultura.bc_can_manage_project(id)
    or cultura.bc_is_moderator()
  );

-- -----------------------------------------------------------------------------
-- Colaboradores de projetos
-- -----------------------------------------------------------------------------
drop policy if exists project_collaborators_select
  on cultura.project_collaborators;
create policy project_collaborators_select on cultura.project_collaborators
  for select to anon, authenticated
  using (
    exists (
      select 1 from cultura.projects p
      where p.id = project_id
        and (
          p.status = 'approved'
          or p.created_by = auth.uid()
          or cultura.bc_can_manage_project(p.id)
        )
    )
    or cultura.bc_is_moderator()
  );

drop policy if exists project_collaborators_manage
  on cultura.project_collaborators;
create policy project_collaborators_manage on cultura.project_collaborators
  for all to authenticated
  using (
    cultura.bc_can_manage_project(project_id)
    or cultura.bc_is_moderator()
  )
  with check (
    cultura.bc_can_manage_project(project_id)
    or cultura.bc_is_moderator()
  );

-- -----------------------------------------------------------------------------
-- Eventos
-- -----------------------------------------------------------------------------
drop policy if exists events_select on cultura.events;
create policy events_select on cultura.events
  for select to anon, authenticated
  using (
    status = 'approved'
    or created_by = auth.uid()
    or (entity_id is not null and cultura.bc_can_manage_entity(entity_id))
    or (project_id is not null and cultura.bc_can_manage_project(project_id))
    or cultura.bc_is_moderator()
  );

drop policy if exists events_insert on cultura.events;
create policy events_insert on cultura.events
  for insert to authenticated
  with check (
    cultura.bc_is_contributor()
    and created_by = auth.uid()
    and (status in ('draft', 'pending') or cultura.bc_is_moderator())
  );

drop policy if exists events_update on cultura.events;
create policy events_update on cultura.events
  for update to authenticated
  using (
    created_by = auth.uid()
    or (entity_id is not null and cultura.bc_can_manage_entity(entity_id))
    or (project_id is not null and cultura.bc_can_manage_project(project_id))
    or cultura.bc_is_moderator()
  )
  with check (
    created_by = auth.uid()
    or (entity_id is not null and cultura.bc_can_manage_entity(entity_id))
    or (project_id is not null and cultura.bc_can_manage_project(project_id))
    or cultura.bc_is_moderator()
  );

drop policy if exists events_delete on cultura.events;
create policy events_delete on cultura.events
  for delete to authenticated
  using (
    created_by = auth.uid()
    or cultura.bc_is_moderator()
  );

-- -----------------------------------------------------------------------------
-- Midias do acervo
-- -----------------------------------------------------------------------------
drop policy if exists media_select on cultura.media;
create policy media_select on cultura.media
  for select to anon, authenticated
  using (
    status = 'approved'
    or created_by = auth.uid()
    or (entity_id is not null and cultura.bc_can_manage_entity(entity_id))
    or (project_id is not null and cultura.bc_can_manage_project(project_id))
    or cultura.bc_is_moderator()
  );

drop policy if exists media_insert on cultura.media;
create policy media_insert on cultura.media
  for insert to authenticated
  with check (
    cultura.bc_is_contributor()
    and created_by = auth.uid()
    and (status in ('draft', 'pending') or cultura.bc_is_moderator())
    and (
      entity_id is null
      or cultura.bc_can_contribute_to_entity(entity_id)
    )
    and (
      project_id is null
      or cultura.bc_can_manage_project(project_id)
    )
  );

drop policy if exists media_update on cultura.media;
create policy media_update on cultura.media
  for update to authenticated
  using (
    created_by = auth.uid()
    or (entity_id is not null and cultura.bc_can_manage_entity(entity_id))
    or (project_id is not null and cultura.bc_can_manage_project(project_id))
    or cultura.bc_is_moderator()
  )
  with check (
    created_by = auth.uid()
    or (entity_id is not null and cultura.bc_can_manage_entity(entity_id))
    or (project_id is not null and cultura.bc_can_manage_project(project_id))
    or cultura.bc_is_moderator()
  );

drop policy if exists media_delete on cultura.media;
create policy media_delete on cultura.media
  for delete to authenticated
  using (
    created_by = auth.uid()
    or (entity_id is not null and cultura.bc_can_manage_entity(entity_id))
    or (project_id is not null and cultura.bc_can_manage_project(project_id))
    or cultura.bc_is_moderator()
  );

-- -----------------------------------------------------------------------------
-- Espacos culturais
-- -----------------------------------------------------------------------------
drop policy if exists spaces_select on cultura.cultural_spaces;
create policy spaces_select on cultura.cultural_spaces
  for select to anon, authenticated
  using (
    status = 'approved'
    or created_by = auth.uid()
    or cultura.bc_is_moderator()
  );

drop policy if exists spaces_insert on cultura.cultural_spaces;
create policy spaces_insert on cultura.cultural_spaces
  for insert to authenticated
  with check (
    cultura.bc_is_contributor()
    and created_by = auth.uid()
    and (status in ('draft', 'pending') or cultura.bc_is_moderator())
  );

drop policy if exists spaces_update on cultura.cultural_spaces;
create policy spaces_update on cultura.cultural_spaces
  for update to authenticated
  using (created_by = auth.uid() or cultura.bc_is_moderator())
  with check (created_by = auth.uid() or cultura.bc_is_moderator());

drop policy if exists spaces_delete on cultura.cultural_spaces;
create policy spaces_delete on cultura.cultural_spaces
  for delete to authenticated
  using (created_by = auth.uid() or cultura.bc_is_moderator());

-- -----------------------------------------------------------------------------
-- Colecoes e home
-- -----------------------------------------------------------------------------
drop policy if exists collections_select on cultura.collections;
create policy collections_select on cultura.collections
  for select to anon, authenticated
  using (active or cultura.bc_is_moderator());

drop policy if exists collections_manage on cultura.collections;
create policy collections_manage on cultura.collections
  for all to authenticated
  using (cultura.bc_is_admin())
  with check (cultura.bc_is_admin());

drop policy if exists collection_items_select on cultura.collection_items;
create policy collection_items_select on cultura.collection_items
  for select to anon, authenticated
  using (
    exists (
      select 1 from cultura.collections c
      where c.id = collection_id and (c.active or cultura.bc_is_moderator())
    )
  );

drop policy if exists collection_items_manage on cultura.collection_items;
create policy collection_items_manage on cultura.collection_items
  for all to authenticated
  using (cultura.bc_is_admin())
  with check (cultura.bc_is_admin());

drop policy if exists home_sections_select on cultura.home_sections;
create policy home_sections_select on cultura.home_sections
  for select to anon, authenticated
  using (active or cultura.bc_is_moderator());

drop policy if exists home_sections_manage on cultura.home_sections;
create policy home_sections_manage on cultura.home_sections
  for all to authenticated
  using (cultura.bc_is_admin())
  with check (cultura.bc_is_admin());

-- -----------------------------------------------------------------------------
-- Moderacao e denuncias
-- -----------------------------------------------------------------------------
drop policy if exists moderation_logs_select on cultura.moderation_logs;
create policy moderation_logs_select on cultura.moderation_logs
  for select to authenticated
  using (cultura.bc_is_moderator());

drop policy if exists moderation_logs_insert on cultura.moderation_logs;
create policy moderation_logs_insert on cultura.moderation_logs
  for insert to authenticated
  with check (
    cultura.bc_is_moderator()
    and moderator_id = auth.uid()
  );

drop policy if exists reports_insert on cultura.reports;
create policy reports_insert on cultura.reports
  for insert to authenticated
  with check (
    reporter_id = auth.uid()
    and status = 'open'
  );

drop policy if exists reports_select on cultura.reports;
create policy reports_select on cultura.reports
  for select to authenticated
  using (reporter_id = auth.uid() or cultura.bc_is_moderator());

drop policy if exists reports_update on cultura.reports;
create policy reports_update on cultura.reports
  for update to authenticated
  using (cultura.bc_is_moderator())
  with check (cultura.bc_is_moderator());

-- -----------------------------------------------------------------------------
-- Favoritos e progresso (somente o proprio usuario)
-- -----------------------------------------------------------------------------
drop policy if exists favorites_select on cultura.favorites;
create policy favorites_select on cultura.favorites
  for select to authenticated
  using (user_id = auth.uid());

drop policy if exists favorites_insert on cultura.favorites;
create policy favorites_insert on cultura.favorites
  for insert to authenticated
  with check (user_id = auth.uid());

drop policy if exists favorites_delete on cultura.favorites;
create policy favorites_delete on cultura.favorites
  for delete to authenticated
  using (user_id = auth.uid());

drop policy if exists watch_progress_select on cultura.watch_progress;
create policy watch_progress_select on cultura.watch_progress
  for select to authenticated
  using (user_id = auth.uid());

drop policy if exists watch_progress_insert on cultura.watch_progress;
create policy watch_progress_insert on cultura.watch_progress
  for insert to authenticated
  with check (user_id = auth.uid());

drop policy if exists watch_progress_update on cultura.watch_progress;
create policy watch_progress_update on cultura.watch_progress
  for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

drop policy if exists watch_progress_delete on cultura.watch_progress;
create policy watch_progress_delete on cultura.watch_progress
  for delete to authenticated
  using (user_id = auth.uid());
