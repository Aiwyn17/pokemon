#===============================================================================
# Custom Trainer Battle Sprites Hook
# Allows individual trainers (like Soldat Kael & Soldat Draven) to have
# unique front battle sprites based on their name!
#===============================================================================

class Battle::Scene
  alias custom_pbCreateTrainerFrontSprite pbCreateTrainerFrontSprite
  def pbCreateTrainerFrontSprite(idxTrainer, trainerType, numTrainers = 1)
    tr_name = @battle.opponent[idxTrainer]&.name
    customFile = nil
    if tr_name && !tr_name.empty?
      clean_name = tr_name.gsub(/[^a-zA-Z0-9_]/, "_")
      customFile = pbResolveBitmap("Graphics/Trainers/#{clean_name}") ||
                   pbResolveBitmap("Graphics/Trainers/#{trainerType}_#{clean_name}") ||
                   pbResolveBitmap("Graphics/Trainers/#{tr_name}")
    end
    if customFile
      spriteX, spriteY = Battle::Scene.pbTrainerPosition(1, idxTrainer, numTrainers)
      trainer = pbAddSprite("trainer_#{idxTrainer + 1}", spriteX, spriteY, customFile, @viewport)
      return if !trainer.bitmap
      trainer.z  = 7 + idxTrainer
      trainer.ox = trainer.src_rect.width / 2
      trainer.oy = trainer.bitmap.height
      return
    end
    custom_pbCreateTrainerFrontSprite(idxTrainer, trainerType, numTrainers)
  end
end
