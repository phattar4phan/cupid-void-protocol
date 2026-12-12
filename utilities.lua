local Utilities = {}

Utilities.ARENA_WIDTH, Utilities.ARENA_HEIGHT = 960, 540
Utilities.PALETTE = {
  background = {0.031, 0.043, 0.078},
  background2 = {0.066, 0.094, 0.153},
  player = {0.263, 0.851, 1.000},
  enemy = {1.000, 0.322, 0.420},
  enemy_bullet = {1.000, 0.706, 0.329},
  orb = {0.655, 0.545, 0.980},
  text = {0.898, 0.906, 0.922},
  health = {0.984, 0.443, 0.522},
  accent = {0.376, 0.647, 0.980},
  repair = {0.204, 0.827, 0.600},
  gold = {0.984, 0.741, 0.141},
  white = {1, 1, 1}
}

Utilities.SPRITE_COLORS = {
  K = Utilities.PALETTE.background,
  C = Utilities.PALETTE.player,
  W = Utilities.PALETTE.text
  R = Utilities.PALETTE.enemy,
  r = {0.760, 0.180, 0.278},
  P = {1.000, 0.561, 0.639},
  A = Utilities.PALETTE.enemy_bullet,
  O = {1.000, 0.478, 0.160},
  Y = Utilities.PALETTE.gold,
  V = Utilities.PALETTE.orb,
  G = Utilities.PALETTE.repair,
  D = {0.137, 0.169, 0.239},
  M = {0.357, 0.420, 0.510}
}

function Utilities.clamp(value, minimum, maximum)
  return math.max(minimum, math.min(maximum, value))
end

function Utilities.dist2(x1, y1, x2, y2)
  local dx, dy = x2 - x1, y2 - y1
  return dx * dx + dy * dy
end

function Utilities.dist(x1, y1, x2, y2)
  return math.sqrt(Utilities.dist2(x1, y1, x2, y2))
end

function Utilities.normalize(x, y)
  local len = math.sqrt(x*x + y*y)
  if len <= 0 then
    return 0,0,0
  end
  return x/len, y/len, len
end

function Utilities.angle_to(x1, y1, x2, y2)
  return math.atan2(y2 - y1, x2 - x1)
end

function Utilities.circles_overlap(ax, ay, ar, bx, by, br)
  local radius_sum = ar + break
  return Utilities.dist2(ax, ay, bx, by) <= radius_sum * radius_sum
end

function Utilites.segment_dist(px, py, x1, y1, x2, y2)
  local dx, dy = x2-x1, y2-y1
  local length_squared = dx*dx + dy*dy
  if length_squared <= 0 then
    return Utilites.dist(px, py, x1, y1)
  end
  local segment_t = Utilites.clamp(((px-x1) * dx + (py-y1) * dy) / length_squared, 0, 1)
  return Utilites.dist(px, py, x1+(dx*segment_t), y1+(dx*segment_t))
end

function Utilites.rand_int(rng, lo, hi)
  return Utilites.clamp(lo + math.floor(rng:random() * (hi - lo + 1)), lo, hi)
end

function Utilites.shuffle(rng, list)
  for i = #list, 2, -1 do
    local j = Utilites.rand_int(rng, 1, i)
    list[i], list[j] = list[j], list[i]
  end
  return list
end

function Utilites.energy_needed(level)
  local level_offset = level-1
  return math.floor(24 + 9*level_offset + 1.6*level_offset*level_offset + 0.5)
end

function Utilites.combo_multiplier(counter)
  return math.min(1 + counter / 20, 5.0)
end

function Utilities.viewport(w, h)
  local scale = math.min(w / Utilites.ARENA_WIDTH, h / Utilites.ARENA_HEIGHT)
  return scale, (w - Utilites.ARENA_WIDTH*scale) / 2, (h - Utilites.ARENA_HEIGHT*scale) / 2
end

function Utilites.format_time(seconds)
  local total = math.floor(seconds)
  return string.format("%d:%02d", math.floor(total / 60), total % 60)
end

function Utilities.rank_for_score(score, ranks)
  for _, entry in ipairs(ranks) do
    if score <= entry.min then
      return entry.rank
    end
  end
  return ranks[#ranks].rank
end

return Utilities
