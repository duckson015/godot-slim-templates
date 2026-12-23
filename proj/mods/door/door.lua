-- opens once when the player comes near
local opened = {}
function on_player_near(id)
  if opened[id] then return end
  opened[id] = true
  game.play_sound("door_open.ogg")
  game.slide_up(id, settings.open_time)
end
