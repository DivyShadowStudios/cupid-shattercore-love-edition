local Camera = {}
Camera.__index = Camera

function Camera.new(width, height)
  local self = setmetatable({}, Camera)

  self.x = 0
  self.y = 0

  self.width = width
  self.height = height

  self.smoothning = 8

  return self
end

function Camera:update(dt, targetX, targetY)
  local targetCameraX = targetX
  local targetCameraY = targetY

  local amount = 1 - math.exp(-self.smoothning * dt)

  self.x = self.x + (targetCameraX - self.x)
  self.y = self.y + (targetCameraY - self.y)
end

function Camera:attach()
  love.graphics.push()

  love.graphics.translate(self.width / 2 - self.x, self.height / 2 - self.y)
end

function Camera:detach()
  love.graphics.pop()
end

function Camera:toWorld(screenX, screenY)
  local worldX = screenX - self.width / 2 + self.x
  local worldY = screenY - self.height / 2 + self.y

  return worldX, worldY
end

function Camera:toScreen(worldX, worldY)
  local screenX = worldX - self.x + self.width / 2
  local screenY = worldY - self.y + self.height / 2

  return screenX, screenY
end

return Camera
