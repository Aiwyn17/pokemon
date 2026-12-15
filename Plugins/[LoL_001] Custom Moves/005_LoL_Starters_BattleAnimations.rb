#===============================================================================
# LoL Starters Battle Animations (Freljord Pack)
# Pour Pokémon Essentials v21.1 & Deluxe Battle Kit
#
# Intègre toutes les cinématiques de combat pour les compétences LoL des starters :
# 1. GlacialBite (A Warwick)
# 2. FreljordHowl (E Warwick / Sejuani)
# 3. ApexPredator (R Fenrimas)
# 4. FrenziedMaul (Z Volibear)
# 5. ThunderingSmash (A Volibear)
# 6. Stormbringer (R Volibear)
# 7. IceShardLoL (A Lissandra)
# 8. RingOfFrost (Z Lissandra)
# 9. FrozenTomb (R Lissandra)
#===============================================================================

class Battle::Scene
  alias lol_starters_pbAnimation pbAnimation
  def pbAnimation(moveID, user, targets, hitNum = 0)
    real_id = GameData::Move.try_get(moveID)&.id || moveID
    target = (targets.is_a?(Array)) ? targets[0] : targets

    case real_id
    when :GLACIALBITE
      pbAnimGlacialBite(user, target)
      return
    when :FRELJORDHOWL
      pbAnimFreljordHowl(user, target)
      return
    when :APEXPREDATOR
      pbAnimApexPredator(user, target)
      return
    when :FRENZIEDMAUL
      pbAnimFrenziedMaul(user, target)
      return
    when :THUNDERINGSMA
      pbAnimThunderingSmash(user, target)
      return
    when :STORMBRINGER
      pbAnimStormbringer(user, target)
      return
    when :ICESHARDLOL
      pbAnimIceShardLoL(user, target)
      return
    when :RINGOFFROST
      pbAnimRingOfFrost(user, target)
      return
    when :FROZENTOMB
      pbAnimFrozenTomb(user, target)
      return
    end

    lol_starters_pbAnimation(moveID, user, targets, hitNum)
  end

  # --- 1. GLACIAL BITE ---
  def pbAnimGlacialBite(user, target)
    uSpr = @sprites["pokemon_#{user.index}"]
    tSpr = @sprites["pokemon_#{target.index}"]
    return if !uSpr || !tSpr
    ox, oy = uSpr.x, uSpr.y

    pbSEPlay("Anim/Take Down", 90, 110) rescue nil
    dx = (tSpr.x - ox) * 0.7
    dy = (tSpr.y - oy) * 0.7
    6.times do |i|
      p = (i + 1) / 6.0
      uSpr.x = ox + dx * p
      uSpr.y = oy + dy * p
      Graphics.update; pbUpdate
    end

    pbSEPlay("Anim/Ice8", 100, 100) rescue nil
    pbSEPlay("Anim/Super Fang", 100, 95) rescue nil
    @viewport.color.set(100, 200, 255, 140)
    6.times do
      @viewport.color.alpha -= 22
      tSpr.x += rand(-6..6)
      Graphics.update; pbUpdate
    end

    uSpr.x, uSpr.y = ox, oy
    @viewport.color.set(0, 0, 0, 0)
    Graphics.update; pbUpdate
  end

  # --- 2. FRELJORD HOWL ---
  def pbAnimFreljordHowl(user, target)
    uSpr = @sprites["pokemon_#{user.index}"]
    return if !uSpr
    ox, oy = uSpr.x, uSpr.y

    pbSEPlay("Anim/Uproar", 100, 85) rescue nil
    pbSEPlay("Anim/Wind7", 90, 100) rescue nil
    @viewport.color.set(220, 240, 255, 170)
    10.times do |i|
      uSpr.y = oy - (i * 2)
      uSpr.zoom_y = 1.0 + (i * 0.03)
      @viewport.color.alpha -= 16
      Graphics.update; pbUpdate
    end

    uSpr.x, uSpr.y = ox, oy
    uSpr.zoom_y = 1.0
    @viewport.color.set(0, 0, 0, 0)
    Graphics.update; pbUpdate
  end

  # --- 3. APEX PREDATOR ---
  def pbAnimApexPredator(user, target)
    uSpr = @sprites["pokemon_#{user.index}"]
    tSpr = @sprites["pokemon_#{target.index}"]
    return if !uSpr || !tSpr
    ox, oy = uSpr.x, uSpr.y

    # Disparition dans l'ombre
    pbSEPlay("Anim/Darkness2", 90, 80) rescue nil
    5.times { uSpr.opacity -= 40; Graphics.update; pbUpdate }

    # Chute d'iceberg
    pbSEPlay("Anim/Ice2", 100, 90) rescue nil
    pbSEPlay("Anim/Crash", 100, 95) rescue nil
    uSpr.x = tSpr.x - 20
    uSpr.y = tSpr.y - 40
    uSpr.opacity = 255
    @viewport.color.set(15, 20, 40, 180)
    8.times do
      @viewport.color.alpha -= 22
      tSpr.y += 2
      Graphics.update; pbUpdate
    end

    # Déchirement de griffes
    pbSEPlay("Anim/Slash3", 100, 95) rescue nil
    pbSEPlay("Anim/metal", 100, 110) rescue nil
    6.times { tSpr.x += rand(-10..10); Graphics.update; pbUpdate }

    uSpr.x, uSpr.y = ox, oy
    @viewport.color.set(0, 0, 0, 0)
    Graphics.update; pbUpdate
  end

  # --- 4. FRENZIED MAUL (Z Volibear) ---
  def pbAnimFrenziedMaul(user, target)
    uSpr = @sprites["pokemon_#{user.index}"]
    tSpr = @sprites["pokemon_#{target.index}"]
    return if !uSpr || !tSpr
    ox, oy = uSpr.x, uSpr.y

    pbSEPlay("Anim/Thunder1", 95, 110) rescue nil
    uSpr.tone.set(120, 100, -50, 0)
    uSpr.x += 15
    Graphics.update; pbUpdate

    pbSEPlay("Anim/Comet Punch", 100, 95) rescue nil
    pbSEPlay("Anim/Thunder4", 100, 105) rescue nil
    @viewport.color.set(255, 240, 50, 150)
    6.times do
      @viewport.color.alpha -= 25
      tSpr.x += rand(-8..8)
      Graphics.update; pbUpdate
    end

    uSpr.x, uSpr.y = ox, oy
    uSpr.tone.set(0, 0, 0, 0)
    @viewport.color.set(0, 0, 0, 0)
    Graphics.update; pbUpdate
  end

  # --- 5. THUNDERING SMASH (A Volibear) ---
  def pbAnimThunderingSmash(user, target)
    uSpr = @sprites["pokemon_#{user.index}"]
    tSpr = @sprites["pokemon_#{target.index}"]
    return if !uSpr || !tSpr
    ox, oy = uSpr.x, uSpr.y

    # Charge quadrupède électrique
    pbSEPlay("Anim/Thunder3", 95, 105) rescue nil
    pbSEPlay("Anim/Take Down", 100, 90) rescue nil
    dx = (tSpr.x - ox) * 0.8
    6.times do |i|
      p = (i + 1) / 6.0
      uSpr.x = ox + dx * p
      uSpr.y = oy + 6 # Basse sur pattes
      Graphics.update; pbUpdate
    end

    # Projection vers le haut
    pbSEPlay("Anim/Mega Punch", 100, 90) rescue nil
    pbSEPlay("Anim/Earth1", 100, 105) rescue nil
    6.times do
      tSpr.y -= 4
      Graphics.update; pbUpdate
    end
    6.times do
      tSpr.y += 4
      Graphics.update; pbUpdate
    end

    uSpr.x, uSpr.y = ox, oy
    Graphics.update; pbUpdate
  end

  # --- 6. STORMBRINGER (R Volibear) ---
  def pbAnimStormbringer(user, target)
    uSpr = @sprites["pokemon_#{user.index}"]
    return if !uSpr
    ox, oy = uSpr.x, uSpr.y

    # Ascension céleste
    pbSEPlay("Anim/Uproar", 100, 80) rescue nil
    pbSEPlay("Anim/Thunder9", 100, 100) rescue nil
    8.times do |i|
      uSpr.y = oy - (i * 8)
      uSpr.zoom_x = 1.0 + (i * 0.05)
      uSpr.zoom_y = 1.0 + (i * 0.05)
      Graphics.update; pbUpdate
    end

    # Chute d'éclair & Cataclysme
    pbSEPlay("Anim/Explosion1", 100, 90) rescue nil
    pbSEPlay("Anim/Earth4", 100, 100) rescue nil
    @viewport.color.set(255, 255, 255, 255)
    12.times do
      @viewport.color.alpha -= 20
      uSpr.y = oy
      Graphics.update; pbUpdate
    end

    uSpr.x, uSpr.y = ox, oy
    uSpr.zoom_x, uSpr.zoom_y = 1.0, 1.0
    @viewport.color.set(0, 0, 0, 0)
    Graphics.update; pbUpdate
  end

  # --- 7. ICE SHARD (A Lissandra) ---
  def pbAnimIceShardLoL(user, target)
    tSpr = @sprites["pokemon_#{target.index}"]
    return if !tSpr

    pbSEPlay("Anim/Saint1", 95, 115) rescue nil
    pbSEPlay("Anim/Psycho Cut", 100, 110) rescue nil
    pbSEPlay("Anim/Ice5", 100, 100) rescue nil

    @viewport.color.set(50, 180, 255, 130)
    6.times do
      @viewport.color.alpha -= 22
      tSpr.x += rand(-6..6)
      Graphics.update; pbUpdate
    end
    @viewport.color.set(0, 0, 0, 0)
    Graphics.update; pbUpdate
  end

  # --- 8. RING OF FROST (Z Lissandra) ---
  def pbAnimRingOfFrost(user, target)
    tSpr = @sprites["pokemon_#{target.index}"]
    return if !tSpr

    pbSEPlay("Anim/Saint4", 95, 100) rescue nil
    pbSEPlay("Anim/Ice8", 100, 95) rescue nil
    pbSEPlay("Anim/Twine", 100, 110) rescue nil

    @viewport.color.set(130, 210, 255, 160)
    8.times do
      @viewport.color.alpha -= 20
      tSpr.tone.set(-20, 40, 100, 0)
      Graphics.update; pbUpdate
    end
    tSpr.tone.set(0, 0, 0, 0)
    @viewport.color.set(0, 0, 0, 0)
    Graphics.update; pbUpdate
  end

  # --- 9. FROZEN TOMB (R Lissandra) ---
  def pbAnimFrozenTomb(user, target)
    tSpr = @sprites["pokemon_#{target.index}"]
    return if !tSpr

    # Sarcophage de Glace Noire
    pbSEPlay("Anim/Darkness2", 95, 75) rescue nil
    pbSEPlay("Anim/Collapse1", 100, 90) rescue nil
    pbSEPlay("Anim/Ice2", 100, 95) rescue nil

    @viewport.color.set(10, 15, 35, 200)
    10.times do
      @viewport.color.alpha -= 20
      tSpr.tone.set(-60, -60, 60, 0)
      Graphics.update; pbUpdate
    end

    # Détonation du tombeau
    pbSEPlay("Anim/Explosion", 90, 110) rescue nil
    6.times do
      tSpr.x += rand(-12..12)
      Graphics.update; pbUpdate
    end

    tSpr.tone.set(0, 0, 0, 0)
    @viewport.color.set(0, 0, 0, 0)
    Graphics.update; pbUpdate
  end
end
