local Room = require("src.room")

local Dungeon = {}
Dungeon.__index = Dungeon

function Dungeon.new()
  local self = setmetatable({}, Dungeon)

  self.roomCount = 6
  self.roomsAddedPerFloor = 1
  self.generationAttemptsPerRoom = 100
  self.chestRoomChance = 0.12

  self.roomSize = 1700
  self.hallwayLength = 800
  self.hallwayWidth = 800

  self.currentFloor = 1
  self.rooms = {}
  self.corridors = {}
  self.occupiedPositions = {}
  self.corridorPositions = {}

  self.startPosition = {x = 0, y = 0}
  self.finalPosition = {x = 0, y = 0}

  self.originX = 400
  self.originY = 300

  self.directions = {{x = 0, y = -1}, {x = 0, y = 1}, {x = -1, y = 0}, {x = 1, y = 0}}

  self:generate()

  return self
end

function Dungeon:getKey(x, y)
  return x .. "," .. y
end

function Dungeon:getWorldPosition(x, y)
  local spacing = (self.roomSize + self.hallwayLength) / 2

  return
    self.originX + x * spacing,
    self.originY + y * spacing
end

function Dungeon:addRoom(x, y)
  local room = Room.new(x, y, self.roomSize)

  table.insert(self.rooms, room)
  self.occupiedPositions[self:getKey(x, y)] = true

  return room
end

function Dungeon:tryCreateRoom()
  for attempt = 1, self.generationAttemptsPerRoom do
    local parent = self.rooms[love.math.random(1, #self.rooms)]
    local direction = self.directions[love.math.random(1, 4)]

    local newX = parent.x + direction.x * 2
    local newY = parent.y + direction.y * 2

    local corridorX = parent.x + direction.x
    local corridorY = parent.y + direction.y

    local roomKey = self:getKey(newX, newY)
    local corridorKey = self:getKey(corridorX, corridorY)

    if not self.occupiedPositions[roomKey]
    and not self.corridorPositions[corridorKey] then

      local newRoom = self:addRoom(newX, newY)

      self.corridorPositions[corridorKey] = true

      table.insert(self.corridors, {x = corridorX, y = corridorY, horizontal = direction.x ~= 0})

      parent:addConnection(newRoom)
      newRoom:addConnection(parent)

      return true
    end
  end

  return false
end

function Dungeon:findFinalRoom()
  local greatestDistance = -1

  for _, room in ipairs(self.rooms) do
    local distance = math.abs(room.x) + math.abs(room.y)

    if distance > greatestDistance then
      greatestDistance = distance

      self.finalPosition = {x = room.x, y = room.y}
    end
  end
end

function Dungeon:generate()
  self.rooms = {}
  self.corridors = {}
  self.occupiedPositions = {}
  self.corridorPositions = {}

  self.startPosition = {x = 0, y = 0}
  self.finalPosition = {x = 0, y = 0}

  self:addRoom(0, 0)

  local targetRoomCount = math.max(1, self.roomCount + (self.currentFloor - 1) * self.roomsAddedPerFloor)

  for i = 2, targetRoomCount do
    if not self:tryCreateRoom() then
      print("DUNGEON: Could not generate another room.")
      break
    end
  end

  self:findFinalRoom()

  for _, room in ipairs(self.rooms) do
    if room.x == 0 and room.y == 0 then
      room.type = "start"

    elseif room.x == self.finalPosition.x
    and room.y == self.finalPosition.y then
      room.type = "final"

    elseif love.math.random() < self.chestRoomChance then
      room.type = "chest"
    end
  end

  print("DUNGEON: Floor " .. self.currentFloor .. " generated.")
  print("DUNGEON: Rooms: " .. #self.rooms)
  print("DUNGEON: Corridors: " .. #self.corridors)
end

function Dungeon:nextFloor()
  self.currentFloor = self.currentFloor + 1
  self:generate()
end

function Dungeon:getSpawnPosition()
  return self:getWorldPosition(self.startPosition.x, self.startPosition.y)
end

function Dungeon:draw()
  for _, corridor in ipairs(self.corridors) do
    local x, y = self:getWorldPosition(corridor.x, corridor.y)

    love.graphics.setColor(0.10, 0.13, 0.18, 1)

    if corridor.horizontal then
      love.graphics.rectangle("fill", x - self.hallwayLength / 2, y - self.hallwayWidth / 2, self.hallwayLength, self.hallwayWidth)
    else
      love.graphics.rectangle("fill", x - self.hallwayWidth / 2, y - self.hallwayLength / 2, self.hallwayWidth, self.hallwayLength)
    end
  end

  for _, room in ipairs(self.rooms) do
    local x, y = self:getWorldPosition(room.x, room.y)

    room:draw(x, y)
  end

  love.graphics.setColor(1, 1, 1, 1)
end

return Dungeon
