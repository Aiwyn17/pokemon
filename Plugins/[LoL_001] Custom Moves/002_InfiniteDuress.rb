#===============================================================================
# Move Effect: InfiniteDuress (Curée Infinie)
# Inspiration: Warwick - Curée infinie (R) de League of Legends
#
# Comportement fidèle à League of Legends :
# - Saut imparable : Warwick bondit férocement sur sa cible.
# - Neutralisation (Suppression) : La cible est clouée au sol et ne peut pas agir (Flinch garanti).
# - Curée sauvage : Frappe 3 fois consécutives (Morsure physique de Ténèbres, boostée par Prognathe / Strong Jaw).
# - Vol de vie (Life Steal LoL) : Warwick se soigne de 35% de tous les dégâts infligés par la Curée Infinie !
# - Prise de risque : En cas d'échec ou d'interruption (raté), Warwick s'écrase et subit 20% de contrecoup (crash damage).
#===============================================================================

class Battle::Move::InfiniteDuress < Battle::Move
  def multiHitMove?; return true; end
  def pbNumHits(user, targets); return 3; end
  def recoilMove?; return true; end

  # Les 3 coups s'enchaînent dès que le premier touche
  def successCheckPerHit?; return false; end

  # Effet par coup : neutralisation + vol de vie Warwick
  def pbEffectAgainstTarget(user, target)
    return if target.damageState.unaffected || target.damageState.fainted

    # 1. Neutralisation (Suppression de Warwick) au premier coup
    if !target.effects[PBEffects::Flinch]
      target.pbFlinch(user)
      @battle.pbDisplay(_INTL("⛓️ [NEUTRALISATION] {1} est cloué au sol par la Curée Infinie !", target.pbThis))
    end

    # 2. Vol de vie (Passif de Warwick sur son R : rend des PV équivalents aux dégâts)
    dmg = target.damageState.hpLost
    if dmg && dmg > 0 && user.hp < user.totalhp
      heal_amt = [ (dmg * 0.35).round, 1 ].max
      user.pbRecoverHP(heal_amt)
      @battle.pbDisplay(_INTL("🩸 {1} dévore la chair de sa proie et régénère des PV !", user.pbThis))
    end
  end

  # Contrecoup d'échec : Si Warwick manque son saut de proie
  def pbCrashDamage(user)
    return if !user.takesIndirectDamage?
    @battle.pbDisplay(_INTL("❌ {1} a manqué son saut de prédateur et s'écrase violemment !", user.pbThis))
    @battle.scene.pbDamageAnimation(user)
    crash_dmg = [ (user.totalhp * 0.20).round, 1 ].max
    user.pbReduceHP(crash_dmg, false)
    user.pbItemHPHealCheck
    user.pbFaint if user.fainted?
  end
end

#===============================================================================
# IA de combat pour InfiniteDuress
#===============================================================================
Battle::AI::Handlers::MoveEffectAgainstTargetScore.add("InfiniteDuress",
  proc { |score, move, user, target, ai, battle|
    # Priorité très haute pour neutraliser un adversaire dangereux qui n'a pas joué
    if !target.battler.effects[PBEffects::Flinch]
      score += 45
    end
    # Synergie avec Prognathe (Strong Jaw)
    if user.has_active_ability?(:STRONGJAW)
      score += 25
    end
    # Si le lanceur a besoin de soin (vol de vie)
    if user.battler.hp < (user.battler.totalhp * 0.60)
      score += 20
    end
    next score
  }
)
