local Utilities = require("src.utilities")
local Input = require("src.input")
local Save = require("src.save")
local Effects = require("src.effects")
local Audio = require("src.audio")
local Sprites = require("src.sprites")
local Collision = require("src.collision")
local UI = require("src.ui")
local Player = require("src.player")
local Projectiles = require("src.projectiles")
local Pickups = require("src.pickups")
local Enemies = require("src.enemies")
local Director = require("src.director")
local Bosses = require("src.bosses")
local Upgrades = require("src.upgrades")
local Protocols = require("src.protocols")
local UpgradeData = require("data.upgrades")
local WaveData = require("data.waves")
local RankData = require("data.ranks")

local Game = {}
Game.state_name = "menu"

local Palette = Utilities.PALETTE
local settings, records = nil, nil
local rng = love.math.newRandomGenerator(1)
local seed = 0

local score, combo_count, combo_timer = 0,0,0
local level, energy, rerolls, run_t = 1,0,2,0
local stats = {kills=0, bosses=0, graze=0, time=0}
local boss_number = 0
local taken, offers, offer_mode = {},{}, "upgrade"
local pending_levelup_t, pending_protocol_t = 0,0
local dying, death_t, god_mode, debug_on = false, 0, false, false
local no_damage_wave, survival_acc = true, 0
local graze_window_t, graze_bank, show_core = 0,0, false
local final_rank, is_new_best = "C", false
local focus_overlay, focus_auto_pauseed = false, false

local hash = Collision.new_hash(64)
local dmg_texts = {}
local dmg_font, focus_font = nil, nil
local banner = {text="", t=0, max=1}
local damage_indicator = {angle=0, t=0}
local hint_flags = {moved=false, fired=false, dashed=false}

local player_ctx, enemy_ctx, boss_ctx = {}, {}, {}
local director_ctx, pickup_ctx = {}, {}
local hud_ctx = {}

local function set_banner(text, duration, color)
  banner.text, banner.t, banner.max, banner.color = text, duration, duration, color
end

function Game.get_state()
  return Game.state_name
end

function Game.recompute_stats()
  local player = Protocols.state()
  local computed = Upgrades.compute_stats(taken, player.glass)
  if player.salvage then
    computed.max_hp = math.floor(computed.max_hp * 0.85)
    computed.magnet_radius = computed.magnet_radius * 1.3
  end
  Player.apply_stats(computed)
end

local function heal_player(amount)
  local player = Player.state
  if player.alive then
    player.hp = math.min(player.max_hp, player.hp + amount)
    Effects.ring(player.x, player.y, 30, 0.35, Palette.repair, 2)
  end
end

function Game.damage_player(amount, source_x, source_y)
  local player = Player.state
  if Game.state_name ~= "playing" or dying or not player.alive or god_mode or player.invuln_t > 0 or player.is_dashing() then
    return false
  end
  player.hp, player.invuln_t, player.flash_t = player.hp - amount, 0.8, 0.12
  combo_count = math.floor(combo_count / 2)
  no_damage_wave = false
  damage_indicator.angle = Utilities.angle_to(player.x, player.y, source_x, source_y)
  damage_indicator.t = 0.6
  Effects.add_trauma(0.45)
  Effects.hit_stop(0.08)
  Effects.burst(player.x, player.y, Palette.health, 10, 220, 0.3, 2)
  Audio.play("damage")
  if player.hp <= 0 then
    player.hp, player.alive, dying, death_t = 0, false, true, 0.4
    Effects.slow_motion(0.4, 0.15)
    Effects.explosion(player.x, player.y, true)
    Effects.add_trauma(0.6)
    Audio.explosion_sound(true)
    Audio.set_music("off", false)
  end
  return true
end

local function gain_energy(amount)
  if not dying then
    energy = energy + amount
  end
end
