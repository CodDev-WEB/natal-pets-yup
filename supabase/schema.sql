-- Banco do natal-pets-yup (Supabase). A chave real da equipe NÃO fica no repositório:
-- troque 'TROQUE-ESTA-CHAVE' ao recriar o banco, ou mude depois com:
--   update privado.config set v = 'nova-chave' where k = 'chave_admin';
create schema if not exists privado;
revoke all on schema privado from anon, authenticated;
create table privado.config (k text primary key, v text not null);
insert into privado.config values ('chave_admin','TROQUE-ESTA-CHAVE');

create table public.fotos (
  id uuid primary key default gen_random_uuid(),
  envio uuid not null,
  created_at timestamptz not null default now(),
  tutor text not null check (char_length(btrim(tutor)) between 1 and 40),
  pets text not null check (char_length(btrim(pets)) between 1 and 60),
  path text not null check (path ~ '^[0-9a-f-]{36}/[0-9a-f-]{36}\.jpg$'),
  status text not null default 'nova' check (status in ('nova','usada'))
);
create index on public.fotos (created_at desc);
alter table public.fotos enable row level security;
revoke all on public.fotos from anon, authenticated;
grant insert (envio, tutor, pets, path) on public.fotos to anon, authenticated;
create policy "cliente envia" on public.fotos for insert to anon, authenticated with check (status = 'nova');

-- no máximo 4 fotos por envio
create or replace function privado.limite_envio() returns trigger language plpgsql security definer set search_path='' as $$
begin
  if (select count(*) from public.fotos where envio = new.envio) >= 4 then
    raise exception 'máximo de 4 fotos por envio';
  end if;
  return new;
end $$;
create trigger limite_envio before insert on public.fotos for each row execute function privado.limite_envio();

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fotos-pets','fotos-pets', true, 6291456, array['image/jpeg']);
create policy "cliente sobe foto" on storage.objects for insert to anon, authenticated
  with check (bucket_id = 'fotos-pets' and name ~ '^[0-9a-f-]{36}/[0-9a-f-]{36}\.jpg$');

-- usadas pela ferramenta do A4; pedem a chave da equipe
create or replace function public.admin_fotos(chave text, todas boolean default false)
returns table (id uuid, envio uuid, created_at timestamptz, tutor text, pets text, path text, status text)
language plpgsql security definer set search_path='' as $$
begin
  if chave is distinct from (select v from privado.config where k='chave_admin') then
    raise exception 'chave inválida' using errcode='28000';
  end if;
  return query select f.id,f.envio,f.created_at,f.tutor,f.pets,f.path,f.status from public.fotos f
    where todas or f.status='nova' order by f.created_at desc limit 500;
end $$;

create or replace function public.admin_marcar(chave text, ids uuid[], novo text)
returns integer language plpgsql security definer set search_path='' as $$
declare n integer;
begin
  if chave is distinct from (select v from privado.config where k='chave_admin') then
    raise exception 'chave inválida' using errcode='28000';
  end if;
  if novo not in ('nova','usada') then raise exception 'status inválido'; end if;
  update public.fotos set status=novo where id = any(ids);
  get diagnostics n = row_count; return n;
end $$;
revoke all on function public.admin_fotos(text,boolean), public.admin_marcar(text,uuid[],text) from public;
grant execute on function public.admin_fotos(text,boolean), public.admin_marcar(text,uuid[],text) to anon, authenticated;
revoke all on function privado.limite_envio() from public, anon, authenticated;

-- excluir fotos repetidas (ferramenta do A4); apaga a linha e o arquivo do bucket
create or replace function public.admin_excluir(chave text, ids uuid[])
returns integer language plpgsql security definer set search_path='' as $$
declare n integer; caminhos text[];
begin
  if chave is distinct from (select v from privado.config where k='chave_admin') then
    raise exception 'chave inválida' using errcode='28000';
  end if;
  if coalesce(array_length(ids,1),0) = 0 or array_length(ids,1) > 50 then raise exception 'lista inválida'; end if;
  with d as (delete from public.fotos where id = any(ids) returning path) select array_agg(path) into caminhos from d;
  n := coalesce(array_length(caminhos,1),0);
  if n > 0 then
    perform set_config('storage.allow_delete_query','true',true);
    delete from storage.objects o where o.bucket_id='fotos-pets' and o.name = any(caminhos)
      and not exists (select 1 from public.fotos f where f.path = o.name);
  end if;
  return n;
end $$;
revoke all on function public.admin_excluir(text,uuid[]) from public;
grant execute on function public.admin_excluir(text,uuid[]) to anon, authenticated;
