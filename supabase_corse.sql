-- Solenzara 2026 — tables dédiées, totalement isolées du site ACBB.
-- À coller une fois dans Supabase → SQL Editor → Run.
-- https://supabase.com/dashboard/project/vhhmageufrcenruywawg/sql/new

create table if not exists public.corse_votes (
  block_id text not null,
  voter    text not null,
  created_at timestamptz default now(),
  primary key (block_id, voter)
);

create table if not exists public.corse_planning (
  id         text primary key,
  block_id   text not null,
  day        text not null,
  slot       text not null,
  added_by   text not null,
  created_at timestamptz default now()
);

-- Chat "Questions à Claude" (les réponses arrivent via la clé service_role, côté Charles)
create table if not exists public.corse_chat (
  id         text primary key,
  author     text not null,
  role       text not null default 'user',   -- 'user' | 'claude'
  text       text not null,
  answered   boolean not null default false, -- marqué true quand Claude a répondu
  created_at timestamptz default now()
);

-- Idées ajoutées à distance par Claude (fusionnées dans l'onglet 💡 du site)
create table if not exists public.corse_blocks_extra (
  id         text primary key,
  data       jsonb not null,                 -- même forme qu'un bloc du site
  created_at timestamptz default now()
);

alter table public.corse_chat         enable row level security;
alter table public.corse_blocks_extra enable row level security;

-- Chat : lecture pour tous, insertion de messages 'user' uniquement via la clé publique
create policy "corse_chat_read"   on public.corse_chat for select using (true);
create policy "corse_chat_insert" on public.corse_chat for insert with check (role = 'user' and length(text) <= 300);

-- ── Garde-fous anti-abus (le site est public : on plafonne les dégâts possibles) ──
-- Chat : max 30 messages/heure et 3000 lignes au total.
create or replace function public.corse_chat_guard() returns trigger
language plpgsql security definer as $$
begin
  if (select count(*) from public.corse_chat where created_at > now() - interval '1 hour') >= 30
  then raise exception 'rate limit: trop de messages, réessaie plus tard'; end if;
  if (select count(*) from public.corse_chat) >= 3000
  then raise exception 'chat plein'; end if;
  return new;
end $$;
drop trigger if exists corse_chat_guard_t on public.corse_chat;
create trigger corse_chat_guard_t before insert on public.corse_chat
  for each row execute function public.corse_chat_guard();

-- Votes & planning : plafonds globaux (site familial, ça n'ira jamais si haut légitimement).
create or replace function public.corse_rows_guard() returns trigger
language plpgsql security definer as $$
declare n int;
begin
  execute format('select count(*) from public.%I', tg_table_name) into n;
  if n >= 2000 then raise exception 'table pleine'; end if;
  return new;
end $$;
drop trigger if exists corse_votes_guard_t on public.corse_votes;
create trigger corse_votes_guard_t before insert on public.corse_votes
  for each row execute function public.corse_rows_guard();
drop trigger if exists corse_planning_guard_t on public.corse_planning;
create trigger corse_planning_guard_t before insert on public.corse_planning
  for each row execute function public.corse_rows_guard();
-- Blocs extra : lecture seule via la clé publique (Claude écrit avec la service_role)
create policy "corse_blocks_extra_read" on public.corse_blocks_extra for select using (true);

alter table public.corse_votes    enable row level security;
alter table public.corse_planning enable row level security;

-- Site familial : lecture/écriture ouvertes via la clé publique, limitées à CES tables.
create policy "corse_votes_all"    on public.corse_votes    for all using (true) with check (true);
create policy "corse_planning_all" on public.corse_planning for all using (true) with check (true);
