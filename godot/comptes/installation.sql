-- Déployer après revue dans le projet Supabase de Miravva.
begin;
create schema if not exists prive_miravva;
revoke all on schema prive_miravva from public, anon;
grant usage on schema prive_miravva to authenticated;
create table if not exists public.parties_godot (
  joueur uuid primary key references auth.users(id) on delete cascade,
  revision bigint not null check (revision > 0),
  partie jsonb not null check (jsonb_typeof(partie)='object' and octet_length(partie::text)<=150000),
  modifie timestamptz not null default now()
);
alter table public.parties_godot enable row level security;
revoke all on public.parties_godot from public, anon, authenticated;

-- Un seul point d'accès. Aucun identifiant de joueur fourni par le client.
create or replace function prive_miravva.partie_miravva(attendu bigint default null, copie jsonb default null)
returns jsonb language plpgsql security definer set search_path='' as $$
declare
  moi uuid := auth.uid();
  resultat jsonb;
begin
  if moi is null or not exists (select 1 from auth.sessions where user_id=moi and id=(auth.jwt()->>'session_id')::uuid) then raise insufficient_privilege; end if;
  if copie is null then
    select jsonb_build_object('revision',revision,'partie',partie,'date',modifie)
      into resultat from public.parties_godot where joueur=moi;
    return coalesce(resultat,'{"revision":0}'::jsonb);
  end if;
  if attendu=0 then
    insert into public.parties_godot (joueur,revision,partie) values (moi,1,copie)
      on conflict (joueur) do nothing returning jsonb_build_object('revision',revision) into resultat;
  else
    update public.parties_godot set revision=revision+1,partie=copie,modifie=now()
      where joueur=moi and revision=attendu returning jsonb_build_object('revision',revision) into resultat;
  end if;
  return coalesce(resultat,'{"conflit":true}'::jsonb);
end $$;
revoke all on function prive_miravva.partie_miravva(bigint,jsonb) from public, anon;
grant execute on function prive_miravva.partie_miravva(bigint,jsonb) to authenticated;
create or replace function public.partie_miravva(attendu bigint default null, copie jsonb default null)
returns jsonb language sql security invoker set search_path='' as $$
 select prive_miravva.partie_miravva(attendu,copie)
$$;
revoke all on function public.partie_miravva(bigint,jsonb) from public, anon;
grant execute on function public.partie_miravva(bigint,jsonb) to authenticated;

-- Une nouvelle authentification OTP est exigée, même avec un jeton renouvelé.
create or replace function prive_miravva.effacer_miravva(confirmation text)
returns jsonb language plpgsql security definer set search_path='' as $$
begin
  if auth.uid() is null or not exists (select 1 from auth.sessions where user_id=auth.uid() and id=(auth.jwt()->>'session_id')::uuid) or confirmation is distinct from 'SUPPRIMER'
    or not exists (select 1 from jsonb_array_elements(auth.jwt()->'amr') a
      where a->>'method'='otp' and (a->>'timestamp')::bigint >= extract(epoch from now())-300)
  then raise insufficient_privilege; end if;
  delete from auth.users where id=auth.uid();
  return jsonb_build_object('supprime',found);
end $$;
revoke all on function prive_miravva.effacer_miravva(text) from public, anon;
grant execute on function prive_miravva.effacer_miravva(text) to authenticated;
create or replace function public.effacer_miravva(confirmation text)
returns jsonb language sql security invoker set search_path='' as $$
 select prive_miravva.effacer_miravva(confirmation)
$$;
revoke all on function public.effacer_miravva(text) from public, anon;
grant execute on function public.effacer_miravva(text) to authenticated;
commit;
