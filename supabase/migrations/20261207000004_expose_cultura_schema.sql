-- =============================================================================
-- Expoe o schema `cultura` no PostgREST sem remover os schemas existentes.
-- =============================================================================

alter role authenticator
  set pgrst.db_schemas = 'public, storage, graphql_public, cultura';

notify pgrst, 'reload config';
notify pgrst, 'reload schema';
