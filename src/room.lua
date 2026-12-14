local Room = {}
Room.__index = Room

function Room.new(x, y, size)
  local self = setmetatable({}, Room)

  self.x = x
  self.y = y
  self.size = size

  self.type = "normal"
  self.state = "unexplored"

  self.connections = {}

  self.northConnected = false
  self.southConnected = false
  self.eastConnected = false
  self.westConnected = false

  self.doorsOpen = true
  self.doorWidth = 260
  self.doorThickness = 24

  return self
end

function Room:addConnection(other)
  table.insert(self.connections, other)

  local dx = other.x - self.x
  local dy = other.y - self.y

  if dy < 0 then
    self.northConnected = true
  elseif dy > 0 then
    self.southConnected = true
  elseif dx > 0 then
    self.eastConnected = true
  elseif dx < 0 then
    self.westConnected = true
  end
end

function Room:openDoors()
  self.doorsOpen = true
end

function Room:closeDoors()
  self.doorsOpen = false
end

function Room:setState(state)
  self.state = state
end

function Room:enter()
  if self.state == "unexplored" then
    self.state = "active"
    return true
  end

  return false
end

function Room:clear()
  self.state = "cleared"
  self:openDoors()
end

function Room:getColors()
  if self.type == "start" then
    return
      {0.04, 0.25, 0.30, 1},
      {0.05, 0.85, 1, 1}
  elseif self.type == "final" then
    return
      {0.30, 0.12, 0.20, 1},
      {1, 0.30, 0.40, 1}
  elseif self.type == "chest" then
    return
      {0.22, 0.15, 0.32, 1},
      {0.75, 0.45, 1, 1}
  end

  return
    {0.11, 0.14, 0.19, 1},
    {0.30, 0.40, 0.52, 1}
end

function Room:drawDoorways(x, y, half)
  local gap = self.doorWidth / 2
  local thickness = self.doorThickness

  love.graphics.setLineWidth(5)
  love.graphics.setColor(0.30, 0.40, 0.52, 1)

  if self.northConnected then
    love.graphics.line(x - half, y - half, x - gap, y - half)
    love.graphics.line(x + gap, y - half, x + half, y - half)

    if not self.doorsOpen then
      love.graphics.rectangle("fill", x - gap, y - half - thickness / 2, self.doorWidth, thickness)
    end
  else
    love.graphics.line(x - half, y - half, x + half, y - half)
  end

  if self.southConnected then
    love.graphics.line(x - half, y + half, x - gap, y + half)
    love.graphics.line(x + gap, y + half, x + half, y + half)

    if not self.doorsOpen then
      love.graphics.rectangle("fill", x - gap, y + half - thickness / 2, self.doorWidth, thickness)
    end
  else
    love.graphics.line(x - half, y + half, x + half, y + half)
  end

  if self.eastConnected then
    love.graphics.line(x + half, y - half, x + half, y - gap)
    love.graphics.line(x + half, y + gap, x + half, y + half)

    if not self.doorsOpen then
      love.graphics.rectangle(
        "fill",
        x + half - thickness / 2,
        y - gap,
        thickness,
        self.doorWidth
      )
    end
  else
    love.graphics.line(x + half, y - half, x + half, y + half)
  end

  if self.westConnected then
    love.graphics.line(x - half, y - half, x - half, y - gap)
    love.graphics.line(x - half, y + gap, x - half, y + half)

    if not self.doorsOpen then
      love.graphics.rectangle("fill", x - half - thickness / 2, y - gap, thickness, self.doorWidth)
    end
  else
    love.graphics.line(x - half, y - half, x - half, y + half)
  end
end

function Room:draw(x, y)
  local half = self.size / 2
  local fillColor, borderColor = self:getColors()

  love.graphics.setColor(fillColor)

  love.graphics.rectangle("fill", x - half, y - half, self.size, self.size)

  love.graphics.setColor(borderColor)
  self:drawDoorways(x, y, half)

  love.graphics.setColor(1, 1, 1, 1)
end

return Room
