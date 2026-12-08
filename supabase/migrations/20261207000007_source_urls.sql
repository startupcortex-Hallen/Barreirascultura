-- =============================================================================
-- Fontes publicas dos registros e creditos de imagem
-- =============================================================================

alter table cultura.categories add column if not exists source_url text;
alter table cultura.entities add column if not exists source_url text;
alter table cultura.artists add column if not exists source_url text;
alter table cultura.projects add column if not exists source_url text;
alter table cultura.media add column if not exists source_url text;
alter table cultura.cultural_spaces add column if not exists source_url text;
alter table cultura.collections add column if not exists source_url text;
