local Player = {}
Player.__index = Player
function Player.new(x, y)
  local self = setmetatable({}, Player)

  self.x = x or 400
  self.y = y or 300

  self.vx = 0
  self.vy = 0

  self.moveSpeed = 6
  self.acceleration = 24
  self.deceleration = 18
  self.turnAcceleration = 30
  self.moveSpeedMultiplier = 1

  self.rotation = 0
  self.targetRotation = 0
  self.rotationSpeed = 900

  self.dashSpeed = 17
  self.dashDuration = 0.32
  self.dashCooldown = 0.8
  self.dashExitMomentum = 0.65

  self.dashLengthMultiplier = 1

  self.dashTimer = 0
  self.dashCooldownTimer = 0

  self.dashDirectionX = 0
  self.dashDirectionY = 0

  self.aimDirectionX = 0
  self.aimDirectionY = -1

  self.isDashing = false
  self.invincibleDuringDash = true

  self.radius = 12

  self.afterimages = {}
  self.afterimageInterval = 0.035
  self.afterimageTimer = 0
  self.afterimageLifetime = 0.25

  return self
end

function Player:moveTowards(current, target, maxDelta)
  if math.abs(target - current) <= maxDelta then
    return target
  end

  if current < target then
    return current + maxDelta
  end

  return current - maxDelta
end

function Player:handleMovement(dt)
  local mx = 0
  local my = 0

  if love.keyboard.isDown("w") then
    my = my - 1
  end

  if love.keyboard.isDown("s") then
    my = my + 1
  end

  if love.keyboard.isDown("a") then
    mx = mx - 1
  end

  if love.keyboard.isDown("d") then
    mx = mx + 1
  end

  local magnitude = math.sqrt(mx * mx + my * my)

  if magnitude > 0 then
    mx = mx / magnitude
    my = my / magnitude
  end

  local targetVX = mx * self.moveSpeed * 30 * self.moveSpeedMultiplier
  local targetVY = my * self.moveSpeed * 30 * self.moveSpeedMultiplier

  local rate = magnitude > 0 and self.acceleration * 30 or self.deceleration * 30

  self.vx = self:moveTowards(self.vx, targetVX, rate * dt)
  self.vy = self:moveTowards(self.vy, targetVY, rate * dt)

  self.x = self.x + self.vx * dt
  self.y = self.y + self.vy * dt
end

function Player:handleRotation(dt)
  local mx, my = love.mouse.getPosition()
  if self.camera then
    mx, my = self.camera:toWorld(mx, my)
  end

  local dx = mx - self.x
  local dy = my - self.y

  if dx * dx + dy * dy < 0.001 then
    return
  end

  self.aimDirectionX = dx
  self.aimDirectionY = dy

  local target = math.atan2(dy, dx) + math.pi / 2

  local difference = (target - self.rotation + math.pi) % (math.pi * 2) - math.pi

  local maxRotation = math.rad(self.rotationSpeed) * dt

  difference = math.max(-maxRotation, math.min(maxRotation, difference))

  self.rotation = self.rotation + difference
end

function Player:update(dt)
  self:handleRotation(dt)
  self:updateAfterimages(dt)

  self.dashCooldownTimer = math.max(0, self.dashCooldownTimer - dt)

  if self.isDashing then
    self:handleDash(dt)
  else
    self:handleMovement(dt)
  end
end

function Player:draw()
  self:drawAfterimages()
  love.graphics.push()

  love.graphics.translate(self.x, self.y)
  love.graphics.rotate(self.rotation)

  if self.isDashing then
    love.graphics.setColor(0.5, 0.95, 1, 1)
  else
    love.graphics.setColor(0.05, 0.85, 1, 1)
  end

  love.graphics.polygon("fill", 0, -16, 12, 12, -12, 12)

  love.graphics.setColor(0.7, 0.95, 1, 1)

  love.graphics.setLineWidth(1.5)

  love.graphics.polygon("line", 0, -16, 12, 12, -12, 12)

  love.graphics.pop()
  love.graphics.setColor(1, 1, 1, 1)
end

function Player:keypressed(key)
  if key == "space" then
    self:startDash()
  end
end

function Player:startDash()
  if self.isDashing or self.dashCooldownTimer > 0 then
    return
  end

  self.afterimageTimer = 0

  local dx, dy = self.aimDirectionX, self.aimDirectionY
  local magnitude = math.sqrt(dx * dx + dy * dy)

  if magnitude < 0.001 then
    dx, dy = 0, -1
  else
    dx = dx / magnitude
    dy = dy / magnitude
  end

  self.dashDirectionX = dx
  self.dashDirectionY = dy

  self.isDashing = true
  self.dashTimer = self.dashDuration * self.dashLengthMultiplier
  self.dashCooldownTimer = self.dashCooldown

  self.vx = dx * self.dashSpeed * 30
  self.vy = dy * self.dashSpeed * 30
end

function Player:isInvincible()
  return self.isDashing and self.invincibleDuringDash
end

function Player:handleDash(dt)
  self.vx = self.dashDirectionX * self.dashSpeed * 30
  self.vy = self.dashDirectionY * self.dashSpeed * 30

  self.x = self.x + self.vx * dt
  self.y = self.y + self.vy * dt

  self.dashTimer = self.dashTimer - dt
  self.afterimageTimer = self.afterimageTimer - dt

  if self.afterimageTimer <= 0 then
    self:spawnAfterimage()
    self.afterimageTimer = self.afterimageInterval
  end

  if self.dashTimer <= 0 then
    self:stopDash()
  end
end

function Player:stopDash()
  self.isDashing = false

  self.vx = self.vx * self.dashExitMomentum
  self.vy = self.vy * self.dashExitMomentum

  self.dashDirectionX = 0
  self.dashDirectionY = 0
end

function Player:spawnAfterimage()
  table.insert(self.afterimages, {x = self.x, y = self.y, rotation = self.rotation, alpha = 0.5, lifetime = self.afterimageLifetime, maxLifetime = self.afterimageLifetime})
end

function Player:updateAfterimages(dt)
  for i = #self.afterimages, 1, -1 do
    local image = self.afterimages[i]

    image.lifetime = image.lifetime - dt
    image.alpha = 0.5 * math.max(0, image.lifetime / image.maxLifetime)

    if image.lifetime <= 0 then
      table.remove(self.afterimages, i)
    end
  end
end

function Player:drawAfterimages()
  for _, image in ipairs(self.afterimages) do
    love.graphics.push()

    love.graphics.translate(image.x, image.y)
    love.graphics.rotate(image.rotation)

    love.graphics.setColor(0.05, 0.85, 1, image.alpha)

    love.graphics.polygon("fill", 0, -16, 12, 12, -12, 12)

    love.graphics.pop()
  end

  love.graphics.setColor(1, 1, 1, 1)
end
return Player
