-- fastoche, première partie : lue avant les réglages d'Omarchy.

-- Aucun raccourci ni geste caché : une touche Windows (Super) ou trois doigts
-- posés par mégarde ne doivent rien déclencher. apres.lua remet les seuls utiles.
omarchy_default_bindings = false
omarchy_default_gestures = false

-- Omarchy ajoute ses quatre boutons gris à chaque fenêtre. On les met de côté
-- pour qu'apres.lua pose les siens. La bibliothèque des barres de titre n'est
-- présente qu'au second passage, qu'elle provoque elle-même.
fastoche = {}
if hl.plugin and hl.plugin.hyprbars then
  fastoche.ajouter_bouton = hl.plugin.hyprbars.add_button
  hl.plugin.hyprbars.add_button = function() end
end
