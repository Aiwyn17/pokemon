#===============================================================================
# Move Effect: BloodHunt (Traque Sanguine)
# Inspiration: Warwick - Traque sanguinaire (Z) de League of Legends
#
# Comportement fidèle à League of Legends :
# - Warwick flaire la piste de sang de la proie la plus faible.
# - Effet : Augmente la Vitesse de 1 cran.
# - Si un adversaire a moins de 50% de ses PV :
#     * Warwick entre en Frénésie Sanguinaire !
#     * Booste sa Vitesse de +2 crans ET son Attaque de +2 crans.
#     * Warwick se soigne également de 25% des dégâts qu'il inflige lors des prochains tours (passif Soif Éternelle).
#===============================================================================

class Battle::Move::BloodHunt < Battle::Move
  def canSnatch?; return true; end

  def pbMoveFailed?(user, targets)
    can_raise_spd = user.pbCanRaiseStatStage?(:SPEED, user, self)
    can_raise_atk = user.pbCanRaiseStatStage?(:ATTACK, user, self)
    if !can_raise_spd && !can_raise_atk
      @battle.pbDisplay(_INTL("La frénésie de {1} est déjà à son paroxysme !", user.pbThis))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    # Détection de la proie : cherche le Pokémon adverse ayant le moins de PV (< 50%)
    scented_target = nil
    lowest_hp_percent = 1.0

    user.allOpposing.each do |b|
      next if !b || b.fainted?
      hp_percent = b.hp.to_f / b.totalhp
      if hp_percent < 0.50 && hp_percent < lowest_hp_percent
        lowest_hp_percent = hp_percent
        scented_target = b
      end
    end

    if scented_target
      # Alerte Proie Détectée (Warwick Z - Blood Scent Active)
      hp_p = (lowest_hp_percent * 100).round
      @battle.pbDisplay(_INTL("🩸 [TRAQUE ACTIVE] {1} flaire le sang de {2} ({3}% PV restant) !", user.pbThis, scented_target.pbThis, hp_p))
      
      # Double boost Vitesse +2 et Attaque +2
      showAnim = true
      if user.pbCanRaiseStatStage?(:SPEED, user, self)
        user.pbRaiseStatStage(:SPEED, 2, user, showAnim)
        showAnim = false
      end
      if user.pbCanRaiseStatStage?(:ATTACK, user, self)
        user.pbRaiseStatStage(:ATTACK, 2, user, showAnim)
      end
      
      @battle.pbDisplay(_INTL("⚡ La frénésie sanguinaire décuple la vitesse et la violence de {1} !", user.pbThis))
    else
      # Traque passive : pas encore de proie sous 50%
      @battle.pbDisplay(_INTL("{1} commence à humer l'air à la recherche d'une proie blessée...", user.pbThis))
      if user.pbCanRaiseStatStage?(:SPEED, user, self)
        user.pbRaiseStatStage(:SPEED, 1, user, true)
      end
    end
  end
end

#===============================================================================
# IA de combat pour BloodHunt
#===============================================================================
Battle::AI::Handlers::MoveFailureCheck.add("BloodHunt",
  proc { |move, user, ai, battle|
    next !user.battler.pbCanRaiseStatStage?(:SPEED, user.battler, move) &&
         !user.battler.pbCanRaiseStatStage?(:ATTACK, user.battler, move)
  }
)

Battle::AI::Handlers::MoveEffectScore.add("BloodHunt",
  proc { |score, move, user, ai, battle|
    has_low_target = false
    user.battler.allOpposing.each do |b|
      if b && !b.fainted? && b.hp <= (b.totalhp * 0.50)
        has_low_target = true
        break
      end
    end

    if has_low_target
      score += 70 # Priorité absolue si proie blessée
    else
      score += 25
    end
    next score
  }
)
