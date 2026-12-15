#===============================================================================
# Cinématique d'Ouverture Unique de la Grande Porte de Frimedor
# (2 Gardes sur les piliers supérieurs + Reconnaissance du joueur + Herse en Fer)
#===============================================================================
# Fichier : Data/Scripts/012_Overworld/013_Overworld_Frimedor_MainGate.rb
# Auteur  : Antigravity
#
# Description :
# La Grande Porte (Herse en fer forgé) de Frimedor commence FERMÉE (Switch 75 OFF).
# À la toute première arrivée du joueur devant l'arche :
#   1. La caméra monte doucement sur les 2 gardes postés au-dessus des piliers.
#   2. Les gardes l'interpellent, le reconnaissent (héros du Sanctuaire / Noxus)
#      et ordonnent de hisser la herse.
#   3. La herse en fer forgé se lève en 8 étapes fluides avec sons lourds et
#      légère secousse de caméra, puis reste ouverte pour toujours (Switch 75 ON).
#===============================================================================

module FrimedorMainGate
  SWITCH_OPEN = 75

  # Séquence des 8 frames sur Graphics/Characters/!Porte_Frimedor_Herse.png
  # Chaque entrée = [direction (ligne), pattern (colonne)]
  LIFT_FRAMES = [
    [2, 0], # 0 : Fermée (100%)
    [2, 1], # 1 : Déverrouillage / secousse initiale (+4px)
    [2, 2], # 2 : Ouverture 20%
    [2, 3], # 3 : Ouverture 38%
    [4, 0], # 4 : Ouverture 56%
    [4, 1], # 5 : Ouverture 74%
    [4, 2], # 6 : Ouverture 90%
    [4, 3]  # 7 : Ouverte (100%, raccord transparent avec l'arche)
  ]

  def self.find_event(pattern)
    return nil if !$game_map
    return $game_map.events.values.find { |ev| ev.name && ev.name[pattern] }
  end

  def self.scroll_and_wait(direction, distance, speed = 4)
    return if !$game_map || distance <= 0
    $game_map.start_scroll(direction, distance, speed)
    while $game_map.scrolling?
      Graphics.update
      Input.update
      pbUpdateSceneMap
    end
  end

  def self.open_once
    return if $game_switches[SWITCH_OPEN]
    gate_ev = find_event(/Herse_Grande_Porte/i)
    if !gate_ev
      $game_switches[SWITCH_OPEN] = true
      $game_map.need_refresh = true if $game_map
      $game_map.refresh if $game_map
      return
    end

    guard_l = find_event(/Garde_Porte_Haut_G/i)
    guard_r = find_event(/Garde_Porte_Haut_D/i)

    # 1. Orienter le joueur face à la Grande Porte
    approached_from_south = (!$game_player || $game_player.y >= gate_ev.y)
    if $game_player
      approached_from_south ? $game_player.turn_up : $game_player.turn_down
    end
    guard_l&.turn_down
    guard_r&.turn_down

    # 2. Travelling caméra fluide vers les 2 gardes en haut des piliers de la Grande Porte
    # (4 cases vers le haut depuis y=56 -> cadre toute la porte, les braseros, les 2 gardes + bulles '!', la herse et le joueur!)
    scroll_dist = approached_from_south ? 4 : 2
    scroll_and_wait(8, scroll_dist, 4)
    pbWait(0.18)

    # 3. Dialogue des 2 gardes : alerte -> reconnaissance du joueur -> ordre d'ouverture
    if guard_l
      pbExclaim(guard_l)
      pbWait(0.10)
    end
    pbMessage(_INTL("\\bGarde de Frimedor :\\b Halte là ! Les portes de Frimedor sont bouclées sur ordre du Conseil ! Personne n'entre sans autorisation !"))

    if guard_r
      pbExclaim(guard_r)
      pbWait(0.08)
      guard_r.turn_left
      guard_l&.turn_right
      pbWait(0.16)
    end
    pbMessage(_INTL("\\bSentinelle de la Porte :\\b Attends une seconde... Regarde bien qui se tient devant l'arche !"))

    guard_r&.turn_down
    guard_l&.turn_down
    pbWait(0.12)
    pbMessage(_INTL("\\bSentinelle de la Porte :\\b Mais oui ! C'est \\PN, le dresseur qui a triomphé de l'Épreuve du Sanctuaire et tenu tête aux soldats de Noxus !"))

    guard_l&.turn_right
    pbWait(0.12)
    pbMessage(_INTL("\\bGarde de Frimedor :\\b Par les cornes d'Ornn, tu as raison ! On nous avait prévenus de ton arrivée, \\PN !"))
    guard_l&.turn_down
    pbWait(0.10)
    pbMessage(_INTL("\\bGarde de Frimedor :\\b Excuse notre méfiance... Depuis l'incursion de Noxus, toute la capitale est sur ses gardes."))
    pbMessage(_INTL("\\bSentinelle de la Porte :\\b Allez, hissez la herse ! Ouvrez la Grande Porte au héros du Sanctuaire !"))

    # 4. Cinématique de levée de la herse en fer forgé (8 frames fluides)
    old_lock = gate_ev.lock_pattern
    gate_ev.lock_pattern = true
    pbWait(0.15)

    # Déverrouillage métallique + léger frémissement
    pbSEPlay("Mining iron", 90, 68) rescue nil
    $game_screen.start_shake(2, 6, 5) if $game_screen # 0.25s
    gate_ev.direction = LIFT_FRAMES[1][0]
    gate_ev.pattern   = LIFT_FRAMES[1][1]
    pbWait(0.26)

    # Levée lourde et régulière dans l'arche
    pbSEPlay("Strength push", 90, 60) rescue nil
    $game_screen.start_shake(2, 5, 18) if $game_screen # 0.90s
    (2...LIFT_FRAMES.length).each do |idx|
      gate_ev.direction = LIFT_FRAMES[idx][0]
      gate_ev.pattern   = LIFT_FRAMES[idx][1]
      pbWait(idx == LIFT_FRAMES.length - 1 ? 0.12 : 0.14)
    end

    # Claquement final de verrouillage en position haute
    pbSEPlay("Mining iron", 95, 82) rescue nil
    pbWait(0.22)

    gate_ev.lock_pattern = old_lock
    $game_switches[SWITCH_OPEN] = true
    if $game_map
      $game_map.need_refresh = true
      $game_map.refresh
    end

    pbMessage(_INTL("\\bGarde de Frimedor :\\b Bienvenue à Frimedor, capitale ancestrale de Freljord ! Que la glace protège tes pas."))

    # 5. Retour fluide de la caméra sur le joueur
    scroll_and_wait(2, scroll_dist, 4)
  end

  # Utilitaire optionnel (utile en Debug pour refermer et re-tester la cinématique)
  def self.reset_closed
    $game_switches[SWITCH_OPEN] = false
    if $game_map
      $game_map.need_refresh = true
      $game_map.refresh
    end
  end
end

# Fonctions globales appelées par les événements RPG Maker XP :
def pbOpenFrimedorMainGate
  FrimedorMainGate.open_once
end

def pbResetFrimedorMainGate
  FrimedorMainGate.reset_closed
end

# Alignement au pixel près des 2 gardes supérieurs pile sous les braseros des tours (Map 82)
class Game_Event
  alias frimedor_gate_guard_refresh refresh
  def refresh
    frimedor_gate_guard_refresh
    return if @map_id != 82 || !@event || !@event.name
    if @event.name[/Garde_Porte_Haut_G/i]
      @x_offset = 6
      @y_offset = 6
    elsif @event.name[/Garde_Porte_Haut_D/i]
      @x_offset = -6
      @y_offset = 6
    end
  end
end
