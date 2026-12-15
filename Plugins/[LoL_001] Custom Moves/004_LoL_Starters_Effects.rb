#===============================================================================
# Move Effects: Starters de Freljord (Inspirations League of Legends)
# Pour Pokémon Essentials v21.1 & Deluxe Battle Kit
#
# Lignée 1 (Fenrimas - Warwick / Sejuani) :
#   - GlacialBite (A de Warwick / Givre)
#   - FreljordHowl (E de Warwick / W de Sejuani)
#   - ApexPredator (R de Warwick / R de Sejuani)
#
# Lignée 2 (Volibjorn - Volibear) :
#   - FrenziedMaul (Z de Volibear / Marque d'orage)
#   - ThunderingSmash (A de Volibear / Charge étourdissante)
#   - Stormbringer (R de Volibear / Tempête imminente)
#
# Lignée 3 (Ragnarune - Lissandra) :
#   - IceShardLoL (A de Lissandra / Éclat de glace)
#   - RingOfFrost (Z de Lissandra / Cercle de givre enracinant)
#   - FrozenTomb (R de Lissandra / Tombeau polaire polyvalent)
#===============================================================================

#===============================================================================
# 1. GLACIAL BITE (A de Warwick - Glace)
#===============================================================================
class Battle::Move::GlacialBite < Battle::Move
  def pbEffectAgainstTarget(user, target)
    return if target.damageState.unaffected || target.damageState.fainted
    # 50% de vol de vie (Drain LoL)
    dmg = target.damageState.hpLost
    if dmg && dmg > 0 && user.hp < user.totalhp
      heal_amt = [ (dmg * 0.50).round, 1 ].max
      user.pbRecoverHP(heal_amt)
      @battle.pbDisplay(_INTL("❄️ {1} se nourrit de la chair givrée de sa cible et régénère ses PV !", user.pbThis))
    end
    # 20% de gel
    if target.pbCanFreeze?(user, false, self) && @battle.pbRandom(100) < 20
      target.pbFreeze
    end
  end
end

#===============================================================================
# 2. FRELJORD HOWL (E de Warwick - Terreur & Blizzard)
#===============================================================================
class Battle::Move::FreljordHowl < Battle::Move
  def pbEffectAgainstTarget(user, target)
    return if target.damageState.unaffected || target.damageState.fainted
    # Réduit Attaque et Vitesse de 1 cran
    showAnim = true
    if target.pbCanLowerStatStage?(:ATTACK, user, self)
      target.pbLowerStatStage(:ATTACK, 1, user, showAnim)
      showAnim = false
    end
    if target.pbCanLowerStatStage?(:SPEED, user, self)
      target.pbLowerStatStage(:SPEED, 1, user, showAnim)
    end
    # Apeurement si sous la Grêle / Blizzard
    if [:Hail, :Snow].include?(@battle.pbWeather)
      target.pbFlinch(user)
      @battle.pbDisplay(_INTL("🌪️ La terreur du blizzard cloue {1} sur place !", target.pbThis))
    end
  end
end

#===============================================================================
# 3. APEX PREDATOR (R Ultime de Fenrimas - Warwick & Sejuani)
#===============================================================================
class Battle::Move::ApexPredator < Battle::Move
  # Brise Abri / Détection
  def ignoresProtect?(user); return true; end

  def pbEffectAgainstTarget(user, target)
    return if target.damageState.unaffected || target.damageState.fainted
    # Neutralisation (Flinch garanti)
    target.pbFlinch(user)
    @battle.pbDisplay(_INTL("⛓️ [PRÉDATEUR SUPRÊME] {1} est écrasé et neutralisé !", target.pbThis))
  end
end

#===============================================================================
# 4. FRENZIED MAUL (Z de Volibear - Folie Furieuse)
#===============================================================================
class Battle::Move::FrenziedMaul < Battle::Move
  def pbBaseDamage(baseDmg, user, target)
    # Si la cible est déjà marquée au tour précédent, dégâts doublés (130)
    if target.effects[PBEffects::LockOn] > 0
      return baseDmg * 2
    end
    return baseDmg
  end

  def pbEffectAgainstTarget(user, target)
    return if target.damageState.unaffected || target.damageState.fainted
    if target.effects[PBEffects::LockOn] > 0
      # Déjà marquée : Soin de l'ourson de 30% des dégâts
      dmg = target.damageState.hpLost
      if dmg && dmg > 0 && user.hp < user.totalhp
        heal_amt = [ (dmg * 0.30).round, 1 ].max
        user.pbRecoverHP(heal_amt)
        @battle.pbDisplay(_INTL("⚡ La marque d'orage éclate et régénère {1} !", user.pbThis))
      end
    else
      # Première frappe : Applique la marque d'orage
      target.effects[PBEffects::LockOn] = 2
      @battle.pbDisplay(_INTL("⚡ Une rune d'orage s'imprime au fer rouge sur {1} !", target.pbThis))
    end
  end
end

#===============================================================================
# 5. THUNDERING SMASH (A de Volibear - Charge & Projection)
#===============================================================================
class Battle::Move::ThunderingSmash < Battle::Move
  def pbEffectAgainstTarget(user, target)
    return if target.damageState.unaffected || target.damageState.fainted
    # 30% de paralysie
    if target.pbCanParalyze?(user, false, self) && @battle.pbRandom(100) < 30
      target.pbParalyze(user)
    end
    # Tressaillement si le lanceur a attaqué en premier
    target.pbFlinch(user) if user.battle.pbPriority[0] == user
  end
end

#===============================================================================
# 6. STORMBRINGER (R Ultime de Volibjorn - Tempête Imminente)
#===============================================================================
class Battle::Move::Stormbringer < Battle::Move
  def pbEffectGeneral(user)
    # Augmente la Défense de 1 cran
    if user.pbCanRaiseStatStage?(:DEFENSE, user, self)
      user.pbRaiseStatStage(:DEFENSE, 1, user, true)
    end
    # Détruit les pièges de terrain ennemis (Picots, Piège de Roc)
    user.pbOwnSide.effects[PBEffects::Spikes] = 0
    user.pbOwnSide.effects[PBEffects::StealthRock] = false
    user.pbOwnSide.effects[PBEffects::ToxicSpikes] = 0
    user.pbOwnSide.effects[PBEffects::StickyWeb] = false
    @battle.pbDisplay(_INTL("🌩️ Le cataclysme de {1} dissipe tous les pièges du terrain !", user.pbThis))
  end
end

#===============================================================================
# 7. ICE SHARD LOL (A de Lissandra - Javelot Runique)
#===============================================================================
class Battle::Move::IceShardLoL < Battle::Move
  def pbEffectAgainstTarget(user, target)
    return if target.damageState.unaffected || target.damageState.fainted
    # Réduit la Vitesse de 1 cran à 100%
    if target.pbCanLowerStatStage?(:SPEED, user, self)
      target.pbLowerStatStage(:SPEED, 1, user, true)
    end
  end
end

#===============================================================================
# 8. RING OF FROST (Z de Lissandra - Cercle Enracinant)
#===============================================================================
class Battle::Move::RingOfFrost < Battle::Move
  def pbEffectAgainstTarget(user, target)
    return if target.damageState.unaffected || target.damageState.fainted
    # Empêche de fuir ou de switcher (Enracinement LoL / Mean Look)
    if !target.trappedInBattle?
      target.effects[PBEffects::MeanLook] = user.index
      @battle.pbDisplay(_INTL("❄️ {1} est enraciné dans le cercle de givre et ne peut plus fuir !", target.pbThis))
    end
  end
end

#===============================================================================
# 9. FROZEN TOMB (R Ultime de Ragnarune - Tombeau Polaire)
#===============================================================================
class Battle::Move::FrozenTomb < Battle::Move
  def pbEffectAgainstTarget(user, target)
    return if target.damageState.unaffected || target.damageState.fainted
    # Sur l'adversaire : Immobilise au tour suivant (comme Flinch prolongé)
    target.pbFlinch(user)
    @battle.pbDisplay(_INTL("🧊 {1} est emprisonné dans le Tombeau de Glace Noire !", target.pbThis))
    
    # Si le lanceur a moins de 30% de ses PV : s'auto-enferme et se régénère
    if user.hp <= (user.totalhp * 0.30)
      heal_amt = (user.totalhp * 0.50).round
      user.pbRecoverHP(heal_amt)
      @battle.pbDisplay(_INTL("✦ Ragnarune puise dans la Glace Pure de son tombeau et restaure 50% de ses PV !", user.pbThis))
    end
  end
end
