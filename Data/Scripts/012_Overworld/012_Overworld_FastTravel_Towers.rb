#===============================================================================
# Système de Fast Travel des Tours de Freljord (Téléportation Overworld)
#===============================================================================
# Fichier : Data/Scripts/012_Overworld/012_Overworld_FastTravel_Towers.rb
# Auteur  : Antigravity
#
# Description :
# Gère les Tours de Guet / Balises Runiques dispersées dans la région de Freljord.
# Permet au joueur :
# 1. D'activer une Tour en interagissant avec elle la première fois (Débloque le point).
# 2. D'ouvrir la liste des Tours connues pour se téléporter instantanément vers l'une d'elles.
# 3. Animation propre : Son magique ("Teleport"), fondu en noir progressif, transfert
#    du joueur et rafraîchissement automatique de la carte.
#===============================================================================

module FastTravelTowers
  # Configuration des Tours du jeu :
  # ID unique => Nom, Map ID, X, Y, Direction d'arrivée (2=bas, 4=gauche, 6=droite, 8=haut), Switch de déblocage
  TOWERS = {
    :VILLAGE_DEPART => {
      :name       => "Tour du Village Givré (Départ)",
      :map_id     => 22,
      :x          => 18,
      :y          => 24,
      :direction  => 2,
      :switch_id  => 76 # Switch activé quand la tour est découverte (70 réservé à Epreuve_Kael_Defeated)
    },
    :ROUTE_1 => {
      :name       => "Balise de la Route 1 (Sentier Boréal)",
      :map_id     => 48,
      :x          => 20,
      :y          => 32,
      :direction  => 2,
      :switch_id  => 71
    },
    :HAVRE_GIVRE => {
      :name       => "Tour de Guet de Havre-Givre",
      :map_id     => 76,
      :x          => 15,
      :y          => 20,
      :direction  => 2,
      :switch_id  => 72
    },
    :SANCTUAIRE_EPREUVE => {
      :name       => "Monolithe du Sanctuaire de l'Épreuve",
      :map_id     => 78,
      :x          => 24,
      :y          => 36,
      :direction  => 8,
      :switch_id  => 73
    },
    :FRIMEDOR => {
      :name       => "Tour de Téléportation de Frimedor",
      :map_id     => 82,
      :x          => 31,
      :y          => 40,
      :direction  => 2,
      :switch_id  => 74
    }
  }

  # Vérifie si une tour est débloquée
  def self.is_unlocked?(tower_id)
    tower = TOWERS[tower_id]
    return false if !tower
    return $game_switches[tower[:switch_id]] == true
  end

  # Débloque une tour (allume visuellement la tour instantanément + flash de Vrai-Givre)
  def self.unlock(tower_id)
    tower = TOWERS[tower_id]
    return if !tower
    if !$game_switches[tower[:switch_id]]
      $game_switches[tower[:switch_id]] = true
      $game_map.need_refresh = true if $game_map
      $game_map.refresh if $game_map
      $game_screen.start_flash(Color.new(110, 235, 255, 190), 18) if $game_screen
      pbSEPlay("Item get", 90, 110) rescue nil
      pbMessage(_INTL("\\G<c2=0055ff>✦ NOUVEAU POINT DE VOYAGE DÉBLOQUÉ ✦</c2>\\nLa {1} a été synchronisée avec vos runes !", tower[:name]))
    end
  end

  # Exécute la téléportation vers la tour
  def self.teleport_to(tower_id)
    tower = TOWERS[tower_id]
    return false if !tower

    pbMessage(_INTL("Les courants d'air froid de Freljord s'enroulent autour de vous..."))
    pbFadeOutIn do
      pbSEPlay("Teleport", 85, 100) rescue nil
      $game_temp.player_transferring = true
      $game_temp.player_new_map_id    = tower[:map_id]
      $game_temp.player_new_x         = tower[:x]
      $game_temp.player_new_y         = tower[:y]
      $game_temp.player_new_direction = tower[:direction]
      $scene.transfer_player(false)
      $game_map.autoplay
      $game_map.refresh
    end
    pbMessage(_INTL("Vous apparaissez au pied de la {1}.", tower[:name]))
    return true
  end
end

#===============================================================================
# Interaction avec une Tour (À appeler dans l'Événement RPG Maker XP)
# Exemple dans la commande "Insérer un script" de l'événement de la Tour :
#    pbInteractWithTower(:VILLAGE_DEPART)
#===============================================================================
def pbInteractWithTower(current_tower_id)
  tower = FastTravelTowers::TOWERS[current_tower_id]
  if !tower
    pbMessage(_INTL("Cette tour semble inactive."))
    return
  end

  # 1. Découverte de la Tour si première fois
  FastTravelTowers.unlock(current_tower_id)

  # 2. Choix d'action (Téléportation uniquement)
  choices = [_INTL("Se téléporter"), _INTL("Quitter")]
  cmd = pbMessage(_INTL("Que souhaitez-vous faire auprès de la {1} ?", tower[:name]), choices, 2)

  case cmd
  when 0 # TÉLÉPORTATION
    destinations = []
    dest_keys = []

    FastTravelTowers::TOWERS.each do |key, data|
      next if key == current_tower_id # Ne pas proposer la tour où l'on est déjà
      if FastTravelTowers.is_unlocked?(key)
        destinations.push(data[:name])
        dest_keys.push(key)
      end
    end

    if destinations.empty?
      pbMessage(_INTL("Aucune autre tour n'a encore été découverte et synchronisée."))
      return
    end

    destinations.push(_INTL("Annuler"))
    dest_cmd = pbMessage(_INTL("Choisissez votre destination :"), destinations, destinations.length)
    if dest_cmd >= 0 && dest_cmd < dest_keys.length
      chosen_key = dest_keys[dest_cmd]
      FastTravelTowers.teleport_to(chosen_key)
    end
  end
end
