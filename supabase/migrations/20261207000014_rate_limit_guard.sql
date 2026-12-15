-- =============================================================================
-- Rate limit server-side para denuncias de conteudo
-- Protecao adicional contra abuso mesmo com clientes modificados.
-- =============================================================================

create index if not exists reports_reporter_created_idx
  on cultura.reports (reporter_id, created_at desc);

create or replace function cultura.bc_rate_limit_reports()
returns trigger
language plpgsql
security definer
set search_path = cultura, pg_temp
as $$
declare
  total integer;
begin
  if new.reporter_id is null then
    return new;
  end if;

  select count(*)
    into total
    from cultura.reports
   where reporter_id = new.reporter_id
     and created_at > now() - interval '10 minutes';

  if total >= 5 then
    raise exception 'Limite de denuncias atingido. Aguarde alguns minutos.'
      using errcode = 'P0001';
  end if;

  return new;
end;
$$;

drop trigger if exists bc_rate_limit_reports on cultura.reports;
create trigger bc_rate_limit_reports
before insert on cultura.reports
for each row execute function cultura.bc_rate_limit_reports();

-- -----------------------------------------------------------------------------
-- Defesa adicional: impede criacao de perfil com papel elevado
-- -----------------------------------------------------------------------------
create or replace function cultura.bc_guard_profile_insert()
returns trigger
language plpgsql
security definer
set search_path = cultura, pg_temp
as $$
begin
  if auth.uid() is not null and not cultura.bc_is_moderator() then
    new.role := 'user';
  end if;
  return new;
end;
$$;

drop trigger if exists bc_guard_profile_insert on cultura.profiles;
create trigger bc_guard_profile_insert
before insert on cultura.profiles
for each row execute function cultura.bc_guard_profile_insert();
