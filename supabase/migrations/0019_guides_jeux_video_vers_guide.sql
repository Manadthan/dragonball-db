-- Les 49 guides officiels japonais de jeux vidéo (0017) quittent « Mangas & livres » pour la catégorie `guide`.
-- Les guides de l'anime et du manga, encyclopédies et artbooks restent dans `manga-livre`.
update dragonball.objets
set categorie = 'guide', updated_at = now()
where edition = 'Guides de jeux vidéo'
  and categorie = 'manga-livre';
