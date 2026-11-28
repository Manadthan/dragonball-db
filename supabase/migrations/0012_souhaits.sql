-- Liste de souhaits privée par compte, mutuellement exclusive avec `dragonball.possessions`.
create table dragonball.souhaits (
  user_id  uuid not null default auth.uid() references auth.users (id) on delete cascade,
  objet_id uuid not null references dragonball.objets (id) on delete cascade,
  cree_le  timestamptz not null default now(),
  primary key (user_id, objet_id)
);

grant all on dragonball.souhaits to service_role;
grant select, insert, delete on dragonball.souhaits to authenticated;

alter table dragonball.souhaits enable row level security;

create policy "souhaits : lecture de ses lignes" on dragonball.souhaits
  for select to authenticated using (user_id = (select auth.uid()));
create policy "souhaits : ajout de ses lignes" on dragonball.souhaits
  for insert to authenticated with check (user_id = (select auth.uid()));
create policy "souhaits : retrait de ses lignes" on dragonball.souhaits
  for delete to authenticated using (user_id = (select auth.uid()));

-- Exclusivité mutuelle : cocher « Je l'ai » retire de la liste de souhaits et réciproquement.
create or replace function dragonball.retirer_souhait_si_possede()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  delete from dragonball.souhaits
  where user_id = new.user_id and objet_id = new.objet_id;
  return new;
end;
$$;

create or replace function dragonball.retirer_possession_si_souhaite()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  delete from dragonball.possessions
  where user_id = new.user_id and objet_id = new.objet_id;
  return new;
end;
$$;

create trigger possessions_retirer_souhait
  after insert on dragonball.possessions
  for each row execute function dragonball.retirer_souhait_si_possede();

create trigger souhaits_retirer_possession
  after insert on dragonball.souhaits
  for each row execute function dragonball.retirer_possession_si_souhaite();
