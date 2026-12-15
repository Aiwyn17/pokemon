#===============================================================================
# Caverne de l'Épreuve - Salle 1 : Le Réseau des Téléporteurs Runiques
#===============================================================================

# Réinitialisation automatique en entrant sur la Map 078 si l'énigme n'est pas résolue
EventHandlers.add(:on_enter_map, :reset_trial_chamber_1,
  proc { |_old_map_id|
    if $game_map && $game_map.map_id == 78
      if !$game_switches[65]
        $game_variables[61] = 0
        $game_switches[61] = false
        $game_switches[62] = false
        $game_switches[63] = false
        $game_switches[64] = false
        $game_map.need_refresh = true
      end
    end
  }
)

# Fonction universelle de Téléportation avec transition propre Pokémon Essentials
# target_x, target_y : Coordonnées de destination sur Map 078
# target_dir : Direction du joueur à l'arrivée (2=bas, 4=gauche, 6=droite, 8=haut)
def pbWarpTo(target_x, target_y, target_dir = 8)
  pbSEPlay("Teleport", 80, 105)
  pbFadeOutIn do
    $game_temp.player_transferring = true
    $game_temp.player_new_map_id    = $game_map.map_id
    $game_temp.player_new_x         = target_x
    $game_temp.player_new_y         = target_y
    $game_temp.player_new_direction = target_dir
    $scene.transfer_player(false)
    $game_map.need_refresh = true
  end
end

# Interaction avec les 4 Statues des Démi-Dieux
# statue_id : 1 (Volibear), 2 (Loup), 3 (Ornn), 4 (Anivia)
def pbActivateStatue(statue_id)
  $game_variables[61] = 0 if !$game_variables[61] || $game_variables[61] < 0

  expected = $game_variables[61] + 1
  names = ["", "Volibear (Tonnerre)", "Loup des Neiges (Chasse)", "Ornn (Forge)", "Anivia (Glace Pure)"]

  if statue_id == expected
    # BONNE STATUE DANS L'ORDRE !
    $game_variables[61] = expected
    pbSEPlay("Mining item get", 85, 110)

    case statue_id
    when 1
      $game_switches[61] = true
      pbMessage(_INTL("Vous touchez la statue de Volibear...\\n\\c[1]La Rune du Tonnerre s'éveille !\\c[0] Un arc électrique parcourt le piédestal ! (1/4)"))
    when 2
      $game_switches[62] = true
      pbMessage(_INTL("Vous touchez la statue du Loup des Neiges...\\n\\c[1]La Rune de la Chasse s'éveille !\\c[0] Un souffle givré enveloppe la caverne ! (2/4)"))
    when 3
      $game_switches[63] = true
      pbMessage(_INTL("Vous touchez la statue d'Ornn...\\n\\c[1]La Rune de la Forge s'éveille !\\c[0] La pierre irradie d'une chaleur tellurique ! (3/4)"))
    when 4
      $game_switches[64] = true
      $game_switches[65] = true # Fait disparaître les rochers et matérialise le Pont de Glace
      pbSEPlay("Vs flash", 90, 110)
      pbMessage(_INTL("Vous touchez la statue d'Anivia...\\n\\c[1]La Rune de Glace Pure s'éveille ! (4/4)\\c[0]"))
      pbSEPlay("Mining collapse", 90, 95)
      pbMessage(_INTL("Les 4 Statues résonnent à l'unisson !\\n\\c[2]Le rocher bloquant le Carrefour Central se brise et un Pont de Glace scintillant traverse l'abîme vers le Nord !\\c[0]"))
    end
  elsif statue_id <= $game_variables[61]
    # Déjà activée
    pbMessage(_INTL("La statue de {1} est déjà harmonisée. Sa rune brille vivement.", names[statue_id]))
  else
    # ERREUR D'ORDRE : Le Souffle des Démi-Dieux renvoie au Hall d'Entrée !
    pbSEPlay("Player jump", 80, 70)
    pbMessage(_INTL("Une disharmonie brutale repousse vos mains !\\nLa statue de {1} ne peut pas être éveillée avant les précédentes !\\nLe Souffle Ancestral disperse toutes les runes !", names[statue_id]))
    
    # Réinitialisation de la progression
    $game_variables[61] = 0
    $game_switches[61] = false
    $game_switches[62] = false
    $game_switches[63] = false
    $game_switches[64] = false
    $game_switches[65] = false

    # Téléportation immédiate au Hall d'Entrée (35, 62)
    pbMessage(_INTL("Un puissant vortex de givre vous aspire et vous rejette à l'entrée du sanctuaire !"))
    pbWarpTo(35, 62, 8)
  end
end

#===============================================================================
# Caverne de l'Épreuve - Salle Finale (Map 081) : Cratère du Crash & Noxus
#===============================================================================
# Interrupteurs utilisés :
#   67 : Epreuve_Noxus_Defeated    (Kael & Draven vaincus)
#   68 : Epreuve_Crash_Intro_Seen  (Cinématique d'arrivée jouée)
#   69 : Epreuve_Epave_Inspectee   (Épave Hextech fouillée + CT13 récupérée)
#   70 : Epreuve_Kael_Defeated     (Soldat Kael battu en 1er duel)

class Game_Temp
  attr_accessor :map081_busy
end

def pbMap081WaitMove(*events)
  loop do
    break if events.none? { |ev| ev && ev.move_route_forcing }
    Graphics.update
    Input.update
    pbUpdateSceneMap
  end
end

def pbMap081WaitScroll
  while $game_map && $game_map.scrolling?
    Graphics.update
    Input.update
    pbUpdateSceneMap
  end
end

EventHandlers.add(:on_enter_map, :map081_crash_crater_setup,
  proc { |_old_map_id|
    next if !$game_map || $game_map.map_id != 81
    $game_temp.map081_busy = false if $game_temp
    kael = $game_map.events[3]
    draven = $game_map.events[4]
    if $game_switches[67]
      if kael
        kael.moveto(10, 14)
        kael.turn_right
      end
      if draven
        draven.moveto(15, 14)
        draven.turn_left
      end
    elsif $game_switches[68]
      if kael
        kael.moveto(12, 16)
        kael.turn_down
      end
      if draven
        draven.moveto(13, 16)
        draven.turn_down
      end
    end
  }
)

def pbMap081IntroCutscene
  return if !$game_map || $game_map.map_id != 81
  return if $game_switches[68]
  return if $game_temp.map081_busy

  $game_temp.map081_busy = true
  begin
    $game_switches[68] = true
    $game_map.need_refresh = true

    kael = $game_map.events[3]
    draven = $game_map.events[4]

    # Grondement du réacteur instable et secousse dans la voûte éventrée
    pbSEPlay("Voltorb Flip explosion", 70, 75)
    $game_screen.start_shake(5, 6, 26)
    pbWait(0.35)
    pbSEPlay("Mining collapse", 65, 95)
    $game_screen.start_flash(Color.new(135, 225, 255, 110), 8)
    pbWait(0.35)

    # Panoramique de caméra vers le cratère & les deux soldats noxiens
    $game_map.start_scroll(8, 6, 4)
    pbMap081WaitScroll

    actors = [kael, draven].compact
    if !actors.empty?
      pbSEPlay("Exclaim", 85, 100)
      pbExclaim(actors)
    end
    pbWait(0.2)

    pbMessage(_INTL("\\b??? :\\b Attends... Qui va là ?! Des pas résonnent depuis l'Abîme Hurlant !"))
    if kael && draven
      pbMoveRoute(kael, [
        PBMoveRoute::CHANGE_SPEED, 3,
        PBMoveRoute::DOWN,
        PBMoveRoute::RIGHT,
        PBMoveRoute::TURN_DOWN
      ])
      pbMoveRoute(draven, [
        PBMoveRoute::CHANGE_SPEED, 3,
        PBMoveRoute::DOWN,
        PBMoveRoute::LEFT,
        PBMoveRoute::TURN_DOWN
      ])
      pbMap081WaitMove(kael, draven)
    end

    pbMessage(_INTL("\\bSoldat Kael :\\b Impossible ! Personne de Freljord n'est censé survivre à ces épreuves !"))
    pbMessage(_INTL("\\bSoldat Draven :\\b Le Commandant Valerius nous a peut-être abandonnés dans ce trou gelé après le crash... Mais si un témoin s'échappe, Noxus nous exécutera !"))
    pbMessage(_INTL("\\bSoldat Kael :\\b Verrouillons le passage central, Draven ! Qu'on en finisse avec cet intrus !"))

    # Retour fluide de la caméra sur le joueur
    $game_map.start_scroll(2, 6, 4)
    pbMap081WaitScroll
  ensure
    $game_temp.map081_busy = false
  end
end

def pbMap081ConfrontNoxus
  return if !$game_map || $game_map.map_id != 81
  return if $game_switches[67]
  return if $game_temp.map081_busy

  $game_temp.map081_busy = true
  begin
    $game_switches[68] = true
    kael = $game_map.events[3]
    draven = $game_map.events[4]

    pbTurnTowardEvent(kael, $game_player) if kael
    pbTurnTowardEvent(draven, $game_player) if draven
    if $game_player.y >= 16
      $game_player.turn_up
    elsif kael
      pbTurnTowardEvent($game_player, kael)
    end

    actors = [kael, draven].compact
    if !actors.empty?
      pbSEPlay("Exclaim", 85, 100)
      pbExclaim(actors)
    end

    # Combat 1 : Soldat Kael (ignoré s'il a déjà été vaincu lors d'une tentative précédente)
    if !$game_switches[70]
      pbMessage(_INTL("\\bSoldat Kael :\\b Halte ! Par l'acier de Noxus, aucun habitant de Freljord n'approchera de l'épave !"))
      won_kael = TrainerBattle.start(:NOXIAN_SOLDIER, "Soldat Kael")
      if !won_kael
        return
      end
      $game_switches[70] = true

      pbTurnTowardEvent(kael, $game_player) if kael
      pbTurnTowardEvent(draven, $game_player) if draven
      pbMessage(_INTL("\\bSoldat Kael :\\b Argh... Tu as écrasé mes Pokémon malgré le blizzard... Draven, à toi de tenir la ligne !"))

      if draven
        pbSEPlay("Vs sword", 85, 100)
        pbExclaim(draven)
      end
      pbMessage(_INTL("\\bSoldat Draven :\\b Tu me déçois, Kael ! Même glacé jusqu'aux os, je ne plierai pas ! Prépare-toi à enchaîner !"))

      # Second souffle entre les deux combats enchaînés
      $player.heal_party
      pbSEPlay("Use item in party", 85, 105)
      $game_screen.start_flash(Color.new(125, 225, 255, 130), 10)
      pbMessage(_INTL("\\c[1]Tes Pokémon reprennent leur souffle face au second soldat de Noxus !\\c[0]"))
    else
      pbMessage(_INTL("\\bSoldat Kael :\\b Ugh... Mes Pokémon ne tiennent plus debout... Draven, arrête-le !"))
      if draven
        pbSEPlay("Vs sword", 85, 100)
        pbExclaim(draven)
      end
      pbMessage(_INTL("\\bSoldat Draven :\\b Tu reviens te frotter à moi ?! Cette fois, tu ne passeras pas !"))
    end

    # Combat 2 : Soldat Draven
    won_draven = TrainerBattle.start(:NOXIAN_SOLDIER, "Soldat Draven")
    if !won_draven
      return
    end

    # Victoire complète sur les deux soldats : aveux de la trahison de Valerius !
    pbTurnTowardEvent(kael, $game_player) if kael
    pbTurnTowardEvent(draven, $game_player) if draven
    pbMessage(_INTL("\\bSoldat Draven :\\b C'est fini... Kael et moi n'étions vraiment que de la chair à canon..."))
    pbMessage(_INTL("\\bSoldat Kael :\\b Lorsque l'orage déclenché par l'Œuf d'Anivia a foudroyé notre dirigeable, le Commandant Valerius a décroché ce réacteur en flammes pour fuir plus vite..."))
    pbMessage(_INTL("\\bSoldat Draven :\\b Il a mis le cap au sud vers Port-Brumeux en nous laissant crever de froid ici... Fouille l'épave du réacteur derrière nous, ses ordres y sont sûrement encore."))

    $game_switches[67] = true

    if kael && draven
      pbMoveRoute(kael, [
        PBMoveRoute::CHANGE_SPEED, 3,
        PBMoveRoute::UP, PBMoveRoute::UP,
        PBMoveRoute::LEFT, PBMoveRoute::LEFT,
        PBMoveRoute::TURN_RIGHT
      ])
      pbMoveRoute(draven, [
        PBMoveRoute::CHANGE_SPEED, 3,
        PBMoveRoute::UP, PBMoveRoute::UP,
        PBMoveRoute::RIGHT, PBMoveRoute::RIGHT,
        PBMoveRoute::TURN_LEFT
      ])
      pbMap081WaitMove(kael, draven)
    end
    $game_map.need_refresh = true
  ensure
    $game_temp.map081_busy = false
  end
end

def pbMap081InspectWreckage
  return if !$game_map || $game_map.map_id != 81
  if !$game_switches[67]
    pbMessage(_INTL("Les soldats de Noxus vous empêchent d'approcher l'épave fumante du réacteur Hextech !"))
    return
  end

  if $game_switches[69]
    pbMessage(_INTL("Le réacteur Hextech crépite doucement dans la neige. Les ordres de Valerius désignent clairement Port-Brumeux puis Piltover & Zaun."))
    return
  end

  pbSEPlay("Mining reveal", 80, 100)
  $game_screen.start_flash(Color.new(140, 230, 255, 115), 8)
  pbMessage(_INTL("Des plaques de métal pourpres marquées du sceau de Noxus entourent un cristal d'énergie Hextech encore actif..."))
  pbMessage(_INTL("Sous la turbine éventrée du dirigeable, vous dégagez une sacoche militaire à demi calcinée !"))

  if pbItemBall(:TM13)
    pbMessage(_INTL("\\c[1]Ordre de mission — Commandant Valerius :\\c[0]\\n« Avarie critique en plein blizzard. Poursuite prioritaire vers \\c[2]Port-Brumeux\\c[0] afin d'embarquer l'Œuf sacré vers \\c[2]Piltover & Zaun\\c[0]. »"))
    $game_switches[69] = true
    pbSetSelfSwitch(5, "A", true)
    $game_map.need_refresh = true
    if defined?(completeQuest) && defined?(getActiveQuests) && getActiveQuests.include?(:Quest_Epreuve)
      completeQuest(:Quest_Epreuve) rescue nil
    end
    pbMessage(_INTL("\\c[2]La sortie Nord de la caverne est désormais libre !\\c[0]"))
  end
end

def pbMap081NorthExit
  return if !$game_map || $game_map.map_id != 81

  if !$game_switches[67]
    pbMessage(_INTL("Les soldats de Noxus verrouillent l'accès vers la sortie Nord ! Vous devez d'abord les vaincre."))
    pbMoveRoute($game_player, [PBMoveRoute::DOWN])
    pbMap081WaitMove($game_player)
    return
  end

  if !$game_switches[69]
    pbMessage(_INTL("Avant de quitter la caverne, pensez à examiner l'épave fumante du réacteur Hextech au centre du cratère !"))
    pbMoveRoute($game_player, [PBMoveRoute::DOWN])
    pbMap081WaitMove($game_player)
    return
  end

  pbMessage(_INTL("Vous franchissez le col Nord de la Caverne de l'Épreuve... Au loin, les sentiers glacés de la Route 3 descendent vers Port-Brumeux, où le Commandant Valerius cherche à embarquer !"))
  choice = pbMessage(_INTL("\\c[1]Fin actuelle du chapitre Caverne de l'Épreuve\\c[0] (la Route 3 et Port-Brumeux restent à cartographier).\\nQue souhaitez-vous faire ?"),
                     [_INTL("Retourner à Havre-Givre"), _INTL("Rester dans le Cratère")], 2)
  if choice == 0
    pbSEPlay("Door exit", 80, 100)
    pbFadeOutIn do
      $game_temp.player_transferring = true
      $game_temp.player_new_map_id    = 76
      $game_temp.player_new_x         = 20
      $game_temp.player_new_y         = 2
      $game_temp.player_new_direction = 2
      $scene.transfer_player(false)
      $game_map.need_refresh = true
    end
  else
    pbMoveRoute($game_player, [PBMoveRoute::DOWN])
    pbMap081WaitMove($game_player)
  end
end
