-- 6e catégorie native `guide` (bouton « Guides » du catalogue), placée juste après `jeu`.
-- Seule dans sa migration : une valeur d'enum ajoutée ne peut pas servir dans la même transaction
-- (les guides y sont déplacés par 0019_guides_jeux_video_vers_guide.sql).
alter type dragonball.categorie_objet add value if not exists 'guide' after 'jeu';
