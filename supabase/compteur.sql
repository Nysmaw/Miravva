-- Compteur anonyme de Miravva : des totaux par jour, aucune donnée personnelle.
create table if not exists public.compteur (
  jour date primary key,
  joueurs int not null default 0,
  nouveaux int not null default 0,
  parties int not null default 0
);
alter table public.compteur enable row level security;
revoke all on public.compteur from public, anon, authenticated;

create or replace function public.compter(joueur boolean, nouveau boolean, partie boolean)
returns void language sql security definer set search_path = '' as $$
  insert into public.compteur as c (jour, joueurs, nouveaux, parties)
  select (now() at time zone 'Europe/Paris')::date,
    (joueur is true)::int, (joueur is true and nouveau is true)::int, (partie is true)::int
  where joueur is true or partie is true
  on conflict (jour) do update set
    joueurs = c.joueurs + excluded.joueurs,
    nouveaux = c.nouveaux + excluded.nouveaux,
    parties = c.parties + excluded.parties;
$$;
revoke all on function public.compter(boolean, boolean, boolean) from public;
grant execute on function public.compter(boolean, boolean, boolean) to anon, authenticated;

-- Lecture réservée au compte de Pierre (même empreinte que dans le jeu).
create or replace function public.lire_compteur()
returns setof public.compteur language sql stable security definer set search_path = '' as $$
  select * from public.compteur
  where encode(sha256(convert_to('miravva/unlock/' || lower(trim(auth.jwt() ->> 'email')), 'UTF8')), 'hex')
    = 'ba82924a3edcc26c82e991aa1bf1df270a2ac7488b464ebe8b7b8a93606c5976'
  order by jour desc;
$$;
revoke all on function public.lire_compteur() from public, anon;
grant execute on function public.lire_compteur() to authenticated;
