local Player = require("src.player")

local player

function love.load()
  love.window.setTitle("SHATTERCORE")
  love.window.setMode(800, 600, {resizable = true, vsync = 1})

  love.graphics.setBackgroundColor(0.055, 0.06, 0.085)

  player = Player.new(400, 300)
end

function love.update(dt)
  player:update(dt)
end
function love.draw()
  love.graphics.clear(0.055, 0.06, 0.085)

  player:draw()

  love.graphics.setColor(0.7, 0.75, 0.85, 0.8)
  love.graphics.print("SHATTERCORE", 15, 15)

  love.graphics.setColor(0.5, 0.55, 0.65)
  love.graphics.print("FPS: " .. love.timer.getFPS(), 15, 38)

  love.graphics.print("DASH: " .. (player.isDashing and "ACTIVE" or (player.dashCooldownTimer <= 0 and "READY" or "COOLDOWN")), 15, 61)

  love.graphics.setColor(1, 1, 1, 1)
end

function love.keypressed(key)
  player:keypressed(key)

  if key == "escape" then
    love.event.quit()
  end
end
