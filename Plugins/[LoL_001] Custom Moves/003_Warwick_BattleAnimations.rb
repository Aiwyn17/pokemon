#===============================================================================
# LoL Warwick Battle Animations (Authentic League of Legends recreation)
# Pour Pokémon Essentials v21.1 & Deluxe Battle Kit
#
# Reproduit exactement les animations de Warwick dans League of Legends :
#
# 1. BLOOD HUNT (Traque Sanguine - Z de Warwick) :
#    - Le lanceur s'accroupit et commence à humer l'air.
#    - Battements de cœur sonores et pulsations de l'écran en rouge sang.
#    - Warwick lève la tête et pousse son Hurlement de loup iconique (Uproar / Scary Face).
#    - Apparition de l'icône de la traque rouge et aura de frénésie avec yeux brillants.
#
# 2. INFINITE DURESS (Curée Infinie - R de Warwick) :
#    - Position de bond prédateur (accroupi en arrière).
#    - Le rugissement guttural de Warwick au saut.
#    - Bond parabolique ultra rapide à travers l'arène vers la cible.
#    - Impact lourd de neutralisation : la cible est écrasée au sol.
#    - Frénésie de 3 assauts sauvages :
#        * Coup 1 : Crocs géants de Mâchouille (Super Fang / Crunch) qui broient la cible.
#        * Coup 2 : Double entaille d'ombres et griffes de sang (Dragon Claw / Slash).
#        * Coup 3 : Écrasement brutal et déchirure avec projection d'éclats sombres.
#    - À chaque coup : flash sanglant, tremblement de la cible et absorption de vie vers le lanceur.
#    - Warwick recule avec agilité pour reprendre sa garde.
#===============================================================================

class Battle::Scene
  alias lol_warwick_pbAnimation pbAnimation
  def pbAnimation(moveID, user, targets, hitNum = 0)
    real_id = GameData::Move.try_get(moveID)&.id || moveID
    target = (targets.is_a?(Array)) ? targets[0] : targets

    case real_id
    when :BLOODHUNT
      pbWarwickBloodHuntAnimation(user, target)
      return
    when :INFINITEDURESS
      pbWarwickInfiniteDuressAnimation(user, target, hitNum)
      return
    end

    lol_warwick_pbAnimation(moveID, user, targets, hitNum)
  end

  #=============================================================================
  # ANIMATION DU Z DE WARWICK : TRAQUE SANGUINAIRE
  #=============================================================================
  def pbWarwickBloodHuntAnimation(user, target)
    userSprite = @sprites["pokemon_#{user.index}"]
    return if !userSprite
    origUserX = userSprite.x
    origUserY = userSprite.y

    # --- Étape 1 : Flairage & Battements de cœur (Blood Scent) ---
    pbSEPlay("Anim/Darkness2", 85, 75) rescue nil
    2.times do
      # Pulsation de battement cardiaque à l'écran
      pbSEPlay("Anim/Stare", 95, 80) rescue nil
      @viewport.color.set(190, 10, 20, 150)
      4.times do
        @viewport.color.alpha -= 35
        userSprite.y = origUserY + 4 # Posture basse de traque
        userSprite.tone.set(90, -40, -40, 0)
        Graphics.update
        pbUpdate
      end
      # Court intervalle entre les pulsations
      4.times do
        Graphics.update
        pbUpdate
      end
    end

    # --- Étape 2 : Le Hurlement de Warwick (Howl) ---
    pbSEPlay("Anim/Uproar", 100, 90) rescue nil
    pbSEPlay("Anim/Scary Face", 90, 110) rescue nil
    
    # Secousse de fureur et extension du corps
    8.times do |i|
      userSprite.x = origUserX + rand(-5..5)
      userSprite.y = origUserY - (i * 2) # Se redresse pour hurler vers le ciel
      userSprite.zoom_x = 1.0 + (i * 0.025)
      userSprite.zoom_y = 1.0 + (i * 0.035)
      userSprite.tone.set(160, -60, -60, 0) # Flash rouge vif prédateur
      Graphics.update
      pbUpdate
    end

    # --- Étape 3 : Traînée de vitesse & Brume rougeoyante ---
    pbSEPlay("Anim/Wind5", 100, 115) rescue nil
    pbSEPlay("Anim/Work Up", 100, 125) rescue nil
    
    # Onde de sang résiduelle qui s'estompe
    @viewport.color.set(220, 30, 40, 120)
    10.times do
      @viewport.color.alpha -= 12
      userSprite.zoom_x = [userSprite.zoom_x - 0.02, 1.0].max
      userSprite.zoom_y = [userSprite.zoom_y - 0.03, 1.0].max
      userSprite.x = origUserX
      userSprite.y = [userSprite.y + 1, origUserY].min
      Graphics.update
      pbUpdate
    end

    # Rétablissement
    userSprite.x = origUserX
    userSprite.y = origUserY
    userSprite.zoom_x = 1.0
    userSprite.zoom_y = 1.0
    userSprite.tone.set(0, 0, 0, 0)
    @viewport.color.set(0, 0, 0, 0)
    Graphics.update
    pbUpdate
  end

  #=============================================================================
  # ANIMATION DU R DE WARWICK : CURÉE INFINIE (Suppression & Shred)
  #=============================================================================
  def pbWarwickInfiniteDuressAnimation(user, target, hitNum = 0)
    userSprite   = (user) ? @sprites["pokemon_#{user.index}"] : nil
    targetSprite = (target) ? @sprites["pokemon_#{target.index}"] : nil
    return if !userSprite || !targetSprite

    origUserX   = userSprite.x
    origUserY   = userSprite.y
    origTargetX = targetSprite.x
    origTargetY = targetSprite.y

    # Si c'est le 1er coup : Mise en posture, Saut imparable et Plaquage au sol
    if hitNum == 0
      # 1. Posture de bond : recul et compression (Accroupissement de Warwick)
      userSprite.tone.set(120, -50, -50, 0)
      recoilDir = (origTargetX > origUserX) ? -1 : 1
      4.times do |t|
        userSprite.x = origUserX + (recoilDir * t * 4)
        userSprite.y = origUserY + (t * 3)
        Graphics.update
        pbUpdate
      end

      # 2. Le Rugissement du saut prédateur
      pbSEPlay("Anim/Scary Face", 100, 85) rescue nil
      pbSEPlay("Anim/Wind8", 100, 110) rescue nil

      # 3. Saut éclair parabolique vers la proie
      targetLandingX = origTargetX - (recoilDir * 24)
      targetLandingY = origTargetY
      startX = userSprite.x
      startY = userSprite.y

      totalFrames = 7
      totalFrames.times do |f|
        p = (f + 1).to_f / totalFrames
        arcHeight = -Math.sin(p * Math::PI) * 65 # Trajectoire en arc haut
        userSprite.x = startX + ((targetLandingX - startX) * p)
        userSprite.y = startY + ((targetLandingY - startY) * p) + arcHeight
        userSprite.zoom_x = 1.0 + (p * 0.15)
        userSprite.zoom_y = 1.0 + (p * 0.15)
        Graphics.update
        pbUpdate
      end

      # 4. Impact brutal du plaquage au sol (Neutralisation de Warwick)
      pbSEPlay("Anim/Slam", 100, 95) rescue nil
      pbSEPlay("Anim/Crash", 100, 105) rescue nil
      
      # Flash rouge de sang & aplatissement de la cible
      @viewport.color.set(240, 15, 25, 170)
      targetSprite.tone.set(120, -80, -80, 0)
      targetSprite.y = origTargetY + 16 # Plaquée au sol
      
      6.times do
        @viewport.color.alpha -= 28
        Graphics.update
        pbUpdate
      end
    end

    # --- La Curée : 3 Assauts furieux distincts ---
    case hitNum
    when 0
      # COUP 1 : LES CROCS BROYEURS (Morsure sauvage de Warwick)
      pbSEPlay("Anim/Super Fang", 100, 90) rescue nil
      pbSEPlay("Anim/Damage1", 100, 100) rescue nil
      
      # Mouvement de morsure vers le bas
      6.times do
        userSprite.y += 2
        targetSprite.x = origTargetX + rand(-8..8)
        targetSprite.y = origTargetY + 14 + rand(-4..4)
        Graphics.update
        pbUpdate
      end

    when 1
      # COUP 2 : LES GRIFFES D'ACIER ENSANGLANTÉES
      pbSEPlay("Anim/metal", 100, 110) rescue nil
      pbSEPlay("Anim/Slash", 100, 100) rescue nil
      pbSEPlay("Anim/Fury Swipes", 100, 115) rescue nil
      
      @viewport.color.set(255, 20, 30, 130)
      6.times do
        @viewport.color.alpha -= 22
        userSprite.x += rand(-6..6)
        targetSprite.x = origTargetX + rand(-12..12)
        Graphics.update
        pbUpdate
      end

    when 2
      # COUP 3 : LACÉRATION FINALE & DÉCHIQUETEUR
      pbSEPlay("Anim/Slash3", 100, 95) rescue nil
      pbSEPlay("Anim/Collapse1", 100, 95) rescue nil
      pbSEPlay("Anim/Darkness6", 100, 120) rescue nil
      
      # Grosse onde de choc finale
      @viewport.color.set(200, 0, 10, 180)
      8.times do
        @viewport.color.alpha -= 22
        targetSprite.x = origTargetX + rand(-15..15)
        targetSprite.y = origTargetY + rand(-10..10)
        Graphics.update
        pbUpdate
      end

      # Leçon de Warwick : Vol de vie & Saut agile en arrière pour reprendre sa garde
      pbSEPlay("Anim/Wind1", 100, 120) rescue nil
      currentX = userSprite.x
      currentY = userSprite.y
      8.times do |b|
        prog = (b + 1) / 8.0
        arcBack = -Math.sin(prog * Math::PI) * 30
        userSprite.x = currentX + ((origUserX - currentX) * prog)
        userSprite.y = currentY + ((origUserY - currentY) * prog) + arcBack
        userSprite.zoom_x = [userSprite.zoom_x - 0.02, 1.0].max
        userSprite.zoom_y = [userSprite.zoom_y - 0.02, 1.0].max
        Graphics.update
        pbUpdate
      end
    end

    # Réinitialisation propre des sprites à la fin
    userSprite.x = origUserX
    userSprite.y = origUserY
    targetSprite.x = origTargetX
    targetSprite.y = origTargetY
    userSprite.zoom_x = 1.0
    userSprite.zoom_y = 1.0
    targetSprite.zoom_x = 1.0
    targetSprite.zoom_y = 1.0
    userSprite.tone.set(0, 0, 0, 0)
    targetSprite.tone.set(0, 0, 0, 0)
    @viewport.color.set(0, 0, 0, 0)
    Graphics.update
    pbUpdate
  end
end
