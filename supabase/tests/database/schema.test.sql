-- Tests pgTAP du socle Dragon Ball DB (schéma dédié `dragonball`) : tables, droits, RLS et possessions privées.
begin;
create extension if not exists pgtap with schema extensions;
select plan(35);

select has_table('dragonball', 'objets', 'table dragonball.objets');
select has_table('dragonball', 'profils', 'table dragonball.profils');
select has_table('dragonball', 'possessions', 'table dragonball.possessions');
select has_table('dragonball', 'souhaits', 'table dragonball.souhaits');
select is((select count(*)::int from dragonball.objets), 878, '878 objets (5 de départ + 103 DVD individuels + 11 nouveaux Dragon Box + 204 livres Glénat + 252 Jump Comics Japon + 25 Jump Remix + 41 guides et artbooks Japon + 93 jeux vidéo Japon + 95 vidéos japonaises Kanzenshuu + 49 guides de jeux vidéo Japon)');
select is(
  (select count(*)::int from dragonball.objets where edition = 'DVD individuels' and editeur = 'Pony Canyon' and slug ~ '^(db|dbz|dbgt)-dvd-jp-'),
  86,
  '86 DVD individuels Pony Canyon (26 DB + 49 DBZ + 11 DBGT)'
);
select is(
  (select count(*)::int from dragonball.objets where edition = 'DVD individuels' and editeur = 'Toei Video' and slug like 'db-movies-dvd-jp-%'),
  17,
  '17 DVD individuels Dragon Ball The Movies (Toei Video)'
);
select is(
  (select count(*)::int from dragonball.objets where edition = 'Dragon Box' and marche = 'JAP'),
  5,
  '5 coffrets DVD Dragon Box japonais (DB, DBZ Vol. 1 & 2, DBGT, The Movies)'
);
select is(
  (select count(*)::int from dragonball.objets where categorie = 'video' and marche = 'JAP' and slug ~ '^(kai|dbs|bog|db-movies-bd|jump-super-anime-tour)-'),
  95,
  '95 vidéos japonaises du guide Kanzenshuu (Kai 56, Super 26, The Movies Blu-ray 8, Battle of Gods 4, Jump Super Anime Tour 1)'
);
select is(
  (select count(*)::int from dragonball.objets where categorie = 'video' and marche = 'JAP' and edition in ('Coffrets Blu-ray', 'Blu-ray individuels')),
  39,
  '39 Blu-ray japonais (Kai, Super, The Movies, Battle of Gods)'
);
select is(
  (select count(*)::int from dragonball.objets where edition = 'Dragon Box' and marche = 'US'),
  7,
  '7 coffrets DVD Dragon Box Z américains (FUNimation Vol. 1 à 7)'
);
select is(
  (select count(*)::int from dragonball.objets where categorie = 'manga-livre' and editeur = 'Glénat'),
  205,
  '205 livres Dragon Ball publiés par Glénat en France'
);
select is(
  (select count(*)::int from dragonball.objets where categorie = 'manga-livre' and editeur = 'Shueisha (Jump Comics)' and marche = 'JAP'),
  252,
  '252 livres Dragon Ball publiés sous le label Jump Comics / Jump Comics Selection au Japon'
);
select is(
  (select count(*)::int from dragonball.objets where categorie = 'manga-livre' and editeur = 'Shueisha (Jump Remix)' and marche = 'JAP'),
  25,
  '25 Dragon Ball Anime Comics publiés sous le label Shueisha Jump Remix au Japon'
);
select is(
  (select count(*)::int from dragonball.objets where categorie = 'manga-livre' and edition = 'Guides de jeux vidéo' and marche = 'JAP'),
  49,
  '49 guides officiels japonais de jeux vidéo Dragon Ball (7 Jump Comics Selection + 42 V Jump Books)'
);
select is(
  (select count(*)::int from dragonball.objets where edition = 'Guides de jeux vidéo' and (reference is null or reference !~ '^(978|1067301)[0-9]+$')),
  0,
  'chaque guide de jeu vidéo a un ISBN-13 ou un code JAN V Jump'
);
select is(
  (select count(*)::int from dragonball.objets where categorie = 'manga-livre' and editeur = 'Shueisha' and marche = 'JAP'),
  41,
  '41 guides officiels, encyclopédies, mooks et artbooks japonais Dragon Ball (Shueisha)'
);
select is(
  (select count(*)::int from dragonball.objets where categorie = 'jeu' and marche = 'JAP'),
  93,
  '93 jeux vidéo Dragon Ball japonais (1986–2025)'
);
select is(
  (select public from storage.buckets where id = 'dragonball-visuels'),
  true,
  'bucket public dragonball-visuels créé'
);

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000a1', 'proprietaire@test.local'),
  ('00000000-0000-0000-0000-0000000000b2', 'autre@test.local');
insert into dragonball.profils (user_id, pseudo, role) values
  ('00000000-0000-0000-0000-0000000000a1', 'Patron', 'proprietaire'),
  ('00000000-0000-0000-0000-0000000000b2', 'Vegeta', 'collectionneur');

-- Le propriétaire coche un objet et peut ajouter un objet.
set local role authenticated;
set local request.jwt.claims = '{"sub": "00000000-0000-0000-0000-0000000000a1", "role": "authenticated"}';
select lives_ok(
  $$insert into dragonball.possessions (objet_id) select id from dragonball.objets where slug = 'dragon-ball-tome-1-glenat'$$,
  'le propriétaire coche un objet'
);
select throws_ok(
  $$insert into dragonball.possessions (objet_id) select id from dragonball.objets where slug = 'dragon-ball-tome-1-glenat'$$,
  '23505', null, 'un objet ne se coche qu''une fois'
);
select lives_ok(
  $$insert into dragonball.objets (slug, categorie, ere, marche, titre, editeur, annee, image_path, lien_officiel)
    values ('dragon-ball-daima-blu-ray-fr', 'video', 'daima', 'FR', 'Dragon Ball Daima — Intégrale Blu-ray', 'Crunchyroll', 2026, 'dragon-ball-daima-v1', 'https://example.com/daima')$$,
  'le propriétaire peut ajouter un objet avec visuel et lien officiel'
);
select throws_ok(
  $$insert into dragonball.objets (slug, categorie, ere, marche, titre, image_path)
    values ('visuel-invalide', 'video', 'dbz', 'JAP', 'Invalide', '../hack')$$,
  '23514', null, 'image_path rejette les chemins hors format'
);
select throws_ok(
  $$insert into dragonball.objets (slug, categorie, ere, marche, titre, lien_officiel)
    values ('lien-invalide', 'video', 'dbz', 'JAP', 'Invalide', 'javascript:alert(1)')$$,
  '23514', null, 'lien_officiel exige http(s)://'
);

-- Le propriétaire ajoute l'objet en liste de souhaits : cela retire automatiquement sa possession.
select lives_ok(
  $$insert into dragonball.souhaits (objet_id) select id from dragonball.objets where slug = 'dragon-ball-tome-1-glenat'$$,
  'le propriétaire ajoute un objet en liste de souhaits'
);
select is_empty('select * from dragonball.possessions', 'ajouter en liste de souhaits retire la possession');
select throws_ok(
  $$insert into dragonball.souhaits (objet_id) select id from dragonball.objets where slug = 'dragon-ball-tome-1-glenat'$$,
  '23505', null, 'un objet ne s''ajoute qu''une fois en liste de souhaits'
);
-- Re-cocher « Je l'ai » retire automatiquement de la liste de souhaits.
select lives_ok(
  $$insert into dragonball.possessions (objet_id) select id from dragonball.objets where slug = 'dragon-ball-tome-1-glenat'$$,
  're-cocher un objet fonctionne'
);
select is_empty('select * from dragonball.souhaits', 'cocher un objet le retire de la liste de souhaits');
-- Un second objet reste en liste de souhaits pour tester l'isolation RLS.
insert into dragonball.souhaits (objet_id)
  select id from dragonball.objets where slug = 'dragon-ball-daima-blu-ray-fr';

-- Un autre compte ne peut ni voir les possessions/souhaits du propriétaire ni modifier le catalogue.
set local request.jwt.claims = '{"sub": "00000000-0000-0000-0000-0000000000b2", "role": "authenticated"}';
select is_empty('select * from dragonball.possessions', 'un autre compte ne voit pas les possessions');
select is_empty('select * from dragonball.souhaits', 'un autre compte ne voit pas les souhaits');
select throws_ok(
  $$insert into dragonball.objets (slug, categorie, ere, marche, titre)
    values ('objet-interdit', 'carte', 'dbs', 'JAP', 'Interdit')$$,
  '42501', null, 'un collectionneur ne peut pas écrire dans objets'
);

-- Un visiteur voit le catalogue public mais ne peut pas lire les possessions ni les souhaits.
set local role anon;
set local request.jwt.claims = '{"role": "anon"}';
select is((select count(*)::int from dragonball.objets), 879, 'un visiteur lit le catalogue public (878 + l''objet ajouté par le propriétaire)');
select throws_ok(
  $$select * from dragonball.possessions$$,
  '42501', null, 'un visiteur n''a aucun accès à dragonball.possessions'
);
select throws_ok(
  $$select * from dragonball.souhaits$$,
  '42501', null, 'un visiteur n''a aucun accès à dragonball.souhaits'
);

select * from finish();
rollback;
