-- Eliminar respostes des de la pantalla de resultats, només amb l'enllaç privat.
-- Supabase → SQL Editor → enganxar → Run. A sota surt l'enllaç: no el comparteixis.
-- Si el tornes a executar, l'enllaç anterior deixa de funcionar i en surt un de nou.

create schema if not exists intern;
revoke all on schema intern from public, anon, authenticated;

create table if not exists intern.sensacions_clau (
  unica boolean primary key default true check (unica),
  hash text not null
);

create or replace function public.sensacions_elimina(clau text, resposta bigint)
returns boolean
language plpgsql security definer set search_path = ''
as $$
begin
  if not exists (
    select 1 from intern.sensacions_clau k
    where k.hash = encode(sha256(convert_to(clau, 'UTF8')), 'hex')
  ) then
    raise exception 'No autoritzat' using errcode = '42501';
  end if;
  delete from public.test_gaudir where id = resposta;
  return found;
end $$;

revoke all on function public.sensacions_elimina(text, bigint) from public, anon, authenticated;
grant execute on function public.sensacions_elimina(text, bigint) to anon;

-- L'hora de cada resposta deixa de ser visible des de la web (el test és anònim).
revoke select on public.test_gaudir from anon;
grant select (id, puntuacions, millor, pesat, canviaria) on public.test_gaudir to anon;

notify pgrst, 'reload schema';

with c as (
  select replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', '') as clau
), d as (
  insert into intern.sensacions_clau (unica, hash)
  select true, encode(sha256(convert_to(clau, 'UTF8')), 'hex') from c
  on conflict (unica) do update set hash = excluded.hash
)
select 'https://sensacions.clubcreatiu.com/#gestio=' || clau as "El teu enllaç privat" from c;
