-- Catalogue complet des coffrets DVD Dragon Box Japon (5 coffrets : 2003–2006)
-- et États-Unis (7 coffrets FUNimation Dragon Box Z : 2009–2011) — total 12 coffrets (+11 nouveaux en complément de `dbz-dragon-box-dvd-jap`).
--
-- Japon (Pony Canyon & Toei Video, tirage limité sur précommande, NTSC Région 2) :
--   - Dragon Ball Z — Dragon Box Vol. 1 (PCBC-50368, 2003-03-19, 26 DVD, ép. 1-147 + TV Special Bardock) [existant, enrichi]
--   - Dragon Ball Z — Dragon Box Vol. 2 (PCBC-50369, 2003-09-18, 26 DVD, ép. 148-291 + TV Special Trunks & Gaiden)
--   - Dragon Ball — Dragon Box (PCBC-50482, 2004-07-07, 26 DVD, ép. 1-153 + bonus)
--   - Dragon Ball GT — Dragon Box (PCBC-50657, 2005-06-15, 12 DVD, ép. 1-64 + TV Special 100 ans après)
--   - Dragon Ball — Dragon Box The Movies (DSTD-02536, 2006-04-14, 8 DVD, 17 films 1986-1996)
--
-- États-Unis (FUNimation, masters Dragon Box japonais 4:3 non censurés, NTSC Région 1 & 4) :
--   - Dragon Ball Z — Dragon Box Z Vol. 1 à 7 (FN-02240 à FN-02270, 2009–2011, 6 DVD chacun, intégrale des 291 épisodes)
--
-- Idempotent (on conflict (slug) do update) et réinitialise le visuel `dbz-dragon-box-dvd-jap`
-- (anciennement importé avec le visuel générique « No Image » de Pony Canyon) pour import via `scripts/jaquettes-dragon-box.mjs`.

insert into dragonball.objets (
  slug,
  categorie,
  ere,
  marche,
  titre,
  titre_original,
  editeur,
  edition,
  numero,
  annee,
  date_sortie,
  reference,
  details,
  lien_officiel
)
values
  -- ── 5 coffrets — Dragon Box Japon (Pony Canyon / Toei Video, 2003–2006) ──
  (
    'dbz-dragon-box-dvd-jap',
    'video',
    'dbz',
    'JAP',
    'Dragon Ball Z — Dragon Box Vol. 1',
    'DRAGON BALL Z DVD-BOX DRAGON BOX Z編 VOL.1',
    'Pony Canyon',
    'Dragon Box',
    1,
    2003,
    '2003-03-19',
    'PCBC-50368',
    'Coffret DVD Dragon Box Z Vol. 1 · Épisodes 1 à 147 + TV Special Bardock · 26 DVD (25 + 1 bonus) · 4:3 · NTSC Région 2 · Dragon Book 128 p. + figurine Kaiyodo Son Goku · Illustrations : Katsuyoshi Nakatsuru',
    null
  ),
  (
    'dbz-dragon-box-vol-2-dvd-jap',
    'video',
    'dbz',
    'JAP',
    'Dragon Ball Z — Dragon Box Vol. 2',
    'DRAGON BALL Z DVD-BOX DRAGON BOX Z編 VOL.2',
    'Pony Canyon',
    'Dragon Box',
    2,
    2003,
    '2003-09-18',
    'PCBC-50369',
    'Coffret DVD Dragon Box Z Vol. 2 · Épisodes 148 à 291 + TV Special Trunks & Gaiden · 26 DVD (24 + 2 bonus) · 4:3 · NTSC Région 2 · Dragon Book 128 p. + figurine Kaiyodo Piccolo · Illustrations : Katsuyoshi Nakatsuru',
    null
  ),
  (
    'db-dragon-box-dvd-jap',
    'video',
    'dragon-ball',
    'JAP',
    'Dragon Ball — Dragon Box',
    'DRAGON BALL DVD-BOX DRAGON BOX',
    'Pony Canyon',
    'Dragon Box',
    null,
    2004,
    '2004-07-07',
    'PCBC-50482',
    'Coffret DVD Dragon Box intégrale Dragon Ball · Épisodes 1 à 153 + bonus · 26 DVD · 4:3 · NTSC Région 2 · Dragon Book 128 p. + diorama Tenkaichi Budōkai (8 mini-figurines, design Akira Toriyama) · Illustrations : Katsuyoshi Nakatsuru',
    null
  ),
  (
    'dbgt-dragon-box-dvd-jap',
    'video',
    'dbgt',
    'JAP',
    'Dragon Ball GT — Dragon Box',
    'DRAGON BALL GT DVD-BOX DRAGON BOX GT編',
    'Pony Canyon',
    'Dragon Box',
    null,
    2005,
    '2005-06-15',
    'PCBC-50657',
    'Coffret DVD Dragon Box intégrale Dragon Ball GT · Épisodes 1 à 64 + TV Special 100 ans après · 12 DVD (11 + 1 bonus) · 4:3 · NTSC Région 2 · Dragon Book 64 p. + télécommande Dragon Radar Capsule Corp. · Illustrations : Katsuyoshi Nakatsuru',
    null
  ),
  (
    'db-movies-dragon-box-dvd-jap',
    'video',
    'films',
    'JAP',
    'Dragon Ball — Dragon Box The Movies',
    'DRAGON BALL 劇場版 DVD-BOX DRAGON BOX THE MOVIES',
    'Toei Video',
    'Dragon Box',
    null,
    2006,
    '2006-04-14',
    'DSTD-02536',
    'Coffret DVD Dragon Box intégrale des 17 films (1986-1996 : 4 DB + 13 DBZ) · 8 DVD · 16:9 LB · NTSC Région 2 · Dragon Book 64 p. + 2 talkies-walkies Scouter · Illustrations : Tadayoshi Yamamuro',
    null
  ),

  -- ── 7 coffrets — Dragon Box Z États-Unis (FUNimation, 2009–2011) ──
  (
    'dbz-dragon-box-vol-1-dvd-us',
    'video',
    'dbz',
    'US',
    'Dragon Ball Z — Dragon Box Z Vol. 1',
    'Dragon Ball Z: Dragon Box Z Vol. 1',
    'FUNimation',
    'Dragon Box',
    1,
    2009,
    '2009-11-17',
    'FN-02240',
    'Coffret DVD Dragon Box Z Vol. 1 (édition US) · Épisodes 1 à 42 · 6 DVD · 4:3 intégral non censuré · Audio JAP/EN (musiques originales) · NTSC Région 1 & 4 · Livret relié Dragon Book · Couverture : Son Goku',
    null
  ),
  (
    'dbz-dragon-box-vol-2-dvd-us',
    'video',
    'dbz',
    'US',
    'Dragon Ball Z — Dragon Box Z Vol. 2',
    'Dragon Ball Z: Dragon Box Z Vol. 2',
    'FUNimation',
    'Dragon Box',
    2,
    2010,
    '2010-02-16',
    'FN-02241',
    'Coffret DVD Dragon Box Z Vol. 2 (édition US) · Épisodes 43 à 84 · 6 DVD · 4:3 intégral non censuré · Audio JAP/EN (musiques originales) · NTSC Région 1 & 4 · Livret relié Dragon Book · Couverture : Vegeta',
    null
  ),
  (
    'dbz-dragon-box-vol-3-dvd-us',
    'video',
    'dbz',
    'US',
    'Dragon Ball Z — Dragon Box Z Vol. 3',
    'Dragon Ball Z: Dragon Box Z Vol. 3',
    'FUNimation',
    'Dragon Box',
    3,
    2010,
    '2010-05-04',
    'FN-02266',
    'Coffret DVD Dragon Box Z Vol. 3 (édition US) · Épisodes 85 à 126 · 6 DVD · 4:3 intégral non censuré · Audio JAP/EN (musiques originales) · NTSC Région 1 & 4 · Livret relié Dragon Book · Couverture : Freezer',
    null
  ),
  (
    'dbz-dragon-box-vol-4-dvd-us',
    'video',
    'dbz',
    'US',
    'Dragon Ball Z — Dragon Box Z Vol. 4',
    'Dragon Ball Z: Dragon Box Z Vol. 4',
    'FUNimation',
    'Dragon Box',
    4,
    2010,
    '2010-09-21',
    'FN-02267',
    'Coffret DVD Dragon Box Z Vol. 4 (édition US) · Épisodes 127 à 168 · 6 DVD · 4:3 intégral non censuré · Audio JAP/EN (musiques originales) · NTSC Région 1 & 4 · Livret relié Dragon Book · Couverture : Cell',
    null
  ),
  (
    'dbz-dragon-box-vol-5-dvd-us',
    'video',
    'dbz',
    'US',
    'Dragon Ball Z — Dragon Box Z Vol. 5',
    'Dragon Ball Z: Dragon Box Z Vol. 5',
    'FUNimation',
    'Dragon Box',
    5,
    2011,
    '2011-04-26',
    'FN-02268',
    'Coffret DVD Dragon Box Z Vol. 5 (édition US) · Épisodes 169 à 209 · 6 DVD · 4:3 intégral non censuré · Audio JAP/EN (musiques originales) · NTSC Région 1 & 4 · Livret relié Dragon Book · Couverture : Son Gohan',
    null
  ),
  (
    'dbz-dragon-box-vol-6-dvd-us',
    'video',
    'dbz',
    'US',
    'Dragon Ball Z — Dragon Box Z Vol. 6',
    'Dragon Ball Z: Dragon Box Z Vol. 6',
    'FUNimation',
    'Dragon Box',
    6,
    2011,
    '2011-07-19',
    'FN-02269',
    'Coffret DVD Dragon Box Z Vol. 6 (édition US) · Épisodes 210 à 250 · 6 DVD · 4:3 intégral non censuré · Audio JAP/EN (musiques originales) · NTSC Région 1 & 4 · Livret relié Dragon Book · Couverture : Piccolo',
    null
  ),
  (
    'dbz-dragon-box-vol-7-dvd-us',
    'video',
    'dbz',
    'US',
    'Dragon Ball Z — Dragon Box Z Vol. 7',
    'Dragon Ball Z: Dragon Box Z Vol. 7',
    'FUNimation',
    'Dragon Box',
    7,
    2011,
    '2011-09-13',
    'FN-02270',
    'Coffret DVD Dragon Box Z Vol. 7 (édition US) · Épisodes 251 à 291 · 6 DVD · 4:3 intégral non censuré · Audio JAP/EN (musiques originales) · NTSC Région 1 & 4 · Livret relié Dragon Book · Couverture : Son Goku Super Saiyan',
    null
  )
on conflict (slug) do update set
  categorie = excluded.categorie,
  ere = excluded.ere,
  marche = excluded.marche,
  titre = excluded.titre,
  titre_original = excluded.titre_original,
  editeur = excluded.editeur,
  edition = excluded.edition,
  numero = excluded.numero,
  annee = excluded.annee,
  date_sortie = excluded.date_sortie,
  reference = excluded.reference,
  details = excluded.details,
  lien_officiel = excluded.lien_officiel,
  updated_at = now();

-- Réinitialise le visuel de `dbz-dragon-box-dvd-jap` (précédemment récupéré depuis le visuel
-- « No Image » de Pony Canyon par `jaquettes-dbz-dvd.mjs`) afin que `jaquettes-dragon-box.mjs`
-- importe automatiquement la véritable jaquette du coffret via `import-visuels.yml`.
update dragonball.objets
set image_path = null,
    updated_at = now()
where slug = 'dbz-dragon-box-dvd-jap';
