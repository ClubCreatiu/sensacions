-- Test "Hem gaudit treballant?" 2026 · Club Creatiu
-- Supabase → SQL Editor → New query → enganxar → Run

create table if not exists public.test_gaudir (
  id bigint generated always as identity primary key,
  puntuacions jsonb not null check (jsonb_typeof(puntuacions) = 'object'),
  millor text check (millor is null or char_length(millor) <= 600),
  pesat text check (pesat is null or char_length(pesat) <= 600),
  canviaria text check (canviaria is null or char_length(canviaria) <= 600),
  created_at timestamptz not null default now()
);

alter table public.test_gaudir enable row level security;

create policy "test: enviar anonim" on public.test_gaudir
  for insert to anon with check (true);

create policy "test: llegir resultats" on public.test_gaudir
  for select to anon using (true);

-- Per buidar-lo després d'una prova:  delete from public.test_gaudir;
