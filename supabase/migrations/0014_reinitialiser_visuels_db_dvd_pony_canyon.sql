-- Réinitialise image_path des 23 DVD Dragon Ball Pony Canyon comportant une marge crème/blanc-jaune
-- (PCBC-51141 à PCBC-51146 et PCBC-51150 à PCBC-51166 ; #7, #8 et #9 sont déjà plein cadre)
-- afin de déclencher automatiquement leur réimport rogné via `import-visuels.yml`.

update dragonball.objets
set image_path = null,
    updated_at = now()
where categorie = 'video'
  and ere = 'dragon-ball'
  and marche = 'JAP'
  and editeur = 'Pony Canyon'
  and edition = 'DVD individuels'
  and reference between 'PCBC-51141' and 'PCBC-51166'
  and reference not in ('PCBC-51147', 'PCBC-51148', 'PCBC-51149');
