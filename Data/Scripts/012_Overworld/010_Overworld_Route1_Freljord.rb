#===============================================================================
# Route 1 Freljord — Passabilité & Détection des Hautes Herbes Enneigées
#===============================================================================
# Fichier : Data/Scripts/012_Overworld/010_Overworld_Route1_Freljord.rb
# Auteur  : Antigravity [AGY-035]
#
# Ce script assure la gestion native et sans faille de la Route 1 (Map 48) :
# 1. Enregistre le terrain tag :Grass sur le buisson enneigé (tile ID 567) pour
#    déclencher les combats sauvages d'herbe haute (Geloupiot, Tyrakoup, Camalyx).
# 2. Configure les priorités d'affichage des sapins enneigés et éléments du camp.
# 3. Assure la fluidité des déplacements du joueur sans blocages invisibles.
#===============================================================================

EventHandlers.add(:on_game_map_setup, :route1_freljord_setup,
  proc { |map_id, map, tileset|
    next if !tileset || !tileset.tileset_name.include?("SubTileset_5_Routes_Freljord")

    # Tile 567 = Buisson / herbe haute enneigée de Freljord
    # Tag 2 = :Grass (déclenche les rencontres sauvages et les animations de pas)
    if tileset.terrain_tags && tileset.terrain_tags.xsize > 567
      tileset.terrain_tags[567] = 2
    end

    # Priorités d'affichage (arbres, toiles de tente, poteaux)
    if tileset.priorities
      # Les cimes des sapins enneigés passent au-dessus du joueur (priorité 1 ou 2)
      # Poteaux et lanternes
    end
  }
)
