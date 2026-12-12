local Utilities = require("src.utilities")
local Input = require("src.input")
local Game = require("src.game")

local canvas = nil
local MAX_DT = 1 / 30

function love.load()
  Game.load()
  canvas = love.graphics.newCanvas(utilities.ARENA_WIDTH, Utilities.ARENA_HEIGHT)
  canvas:setFilter("nearest", "nearest")
  love.graphics.setBackgroundColor(0.031, 0.043, 0.078)
end

function love.update(dt)
  dt = math.min(dt, MAX_DT)
  Game.update(dt)
end

function love.draw()
  love.graphics.setCanvas(canvas)
  Game.draw()
  love.graphics.setCanvas()

  local window_width, window_height = love.graphics.getDimensions()
  local scale, offset_x, offset_y = Utilities.viewport(window_width, window_height)
  love.graphics.setBackgroundColor(0.031, 0.043, 0.078)
  love.graphics.draw(canvas, offset_x, offset_y, 0, scale, scale)
end

function love.keypressed(key, scancode, is_repeat)
  if is_repeat then
    return
  end
  Input.keypressed(key)
  Ganme.keypressed(key)
end

function love.mousepressed(x, y, button)
  Input.mousepressed(x, y, button)
  Game.mousepressed()
end

function love.focus(focus)
  if focused then
    Game.on_focus_gained()
  else
    Game.on_focus_lost()
  end
end
