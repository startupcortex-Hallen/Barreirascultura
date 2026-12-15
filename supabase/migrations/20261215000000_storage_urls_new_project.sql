-- =============================================================================
-- Migracao do projeto Supabase: atualiza URLs do bucket cultura-media do
-- projeto antigo (kybqgnghxeyahdsgzvlx) para o projeto atual
-- (rudmeztnxsxipmfytuem) em todas as colunas de texto do schema cultura.
-- =============================================================================

do $$
declare
  r record;
begin
  for r in
    select table_name, column_name
      from information_schema.columns
     where table_schema = 'cultura'
       and data_type in ('text', 'character varying')
  loop
    execute format(
      'update cultura.%I set %I = replace(%I, %L, %L) where %I like %L',
      r.table_name,
      r.column_name,
      r.column_name,
      'kybqgnghxeyahdsgzvlx',
      'rudmeztnxsxipmfytuem',
      r.column_name,
      '%kybqgnghxeyahdsgzvlx%'
    );
  end loop;
end;
$$;
