local Player = require("src.player")
local Dungeon = require("src.dungeon")
local Camera = require("src.camera")

local player
local dungeon
local camera

function love.load()
  love.window.setTitle("SHATTERCORE")
  love.window.setMode(800, 600, {resizable = true, vsync = 1})

  love.graphics.setBackgroundColor(0.055, 0.06, 0.085)

  dungeon = Dungeon.new()

  local spawnX, spawnY = dungeon:getSpawnPosition()
  player = Player.new(spawnX, spawnY)

  camera = Camera.new(800, 600)
  camera.x = spawnX
  camera.y = spawnY

  player.camera = camera
end

function love.update(dt)
  player:update(dt)
  camera:update(dt, player.x, player.y)
end

function love.draw()
  love.graphics.clear(0.055, 0.06, 0.085)

  camera:attach()

  dungeon:draw()
  player:draw()

  camera:detach()

  love.graphics.setColor(0.7, 0.75, 0.85, 0.8)
  love.graphics.print("SHATTERCORE", 15, 15)

  love.graphics.setColor(0.5, 0.55, 0.65)
  love.graphics.print("FPS: " .. love.timer.getFPS(), 15, 38)

  love.graphics.print("DASH: " .. (player.isDashing and "ACTIVE" or (player.dashCooldownTimer <= 0 and "READY" or "COOLDOWN")), 15, 61)

  love.graphics.print("FLOOR: " .. dungeon.currentFloor, 15, 84)
  love.graphics.print("ROOMS: " .. #dungeon.rooms, 15, 107)

  love.graphics.setColor(1, 1, 1, 1)
end

function love.keypressed(key)
  player:keypressed(key)

  if key == "escape" then
    love.event.quit()
  end
end
