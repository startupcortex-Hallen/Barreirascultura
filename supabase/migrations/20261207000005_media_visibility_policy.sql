-- =============================================================================
-- Ajuste de privacidade: midias marcadas como privadas nao sao publicas.
-- Midias nao listadas continuam acessiveis pelo link, como previsto no app.
-- =============================================================================

drop policy if exists media_select on cultura.media;
create policy media_select on cultura.media
  for select to anon, authenticated
  using (
    (status = 'approved' and visibility <> 'private')
    or created_by = auth.uid()
    or (entity_id is not null and cultura.bc_can_manage_entity(entity_id))
    or (project_id is not null and cultura.bc_can_manage_project(project_id))
    or cultura.bc_is_moderator()
  );
