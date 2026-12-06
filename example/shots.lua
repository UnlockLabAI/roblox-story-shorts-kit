-- Stage and photograph each spoken beat of the floating-town story.
-- This is the second part of the production scene. It shares locals with scene.lua.
-- Find line 6 near the end to see the final full-body shot and the cut into line 7.

FM.SHOTS = {}
local SH = FM.SHOTS
local SAMP = V(QX - 0.2, 0.05, -47.2)
local SQ = V(-6, 0, 52)
local function samStreet(face, pose, target, o) return FM.put("Sam", SAMP, target or (SAMP + V(-10, 0, -2)), pose or "idle", face or "stubborn", 0.1, o) end

-- Line 1. The opening figure floats. His rope runs down to the lamp.
SH[1] = { loc = "day", stage = function(u, t) FM.townsfolk(t); samStreet() end,
  cam = function(u, t) local k = 0.45 * eout(u * 0.95 + 0.02) + 0.55 * u
    return lerp(V(-11.5, 2.2, 2.6), V(-4.4, 2.2, 0.4), k), lerp(V(7.5, 4.6, -2.2), V(7.4, 4.1, -2.4), k), 54 end }
-- Line 2. The child rises.
SH[2] = { loc = "day", stage = function(u, t) FM.townsfolk(t, { flo = true }); samStreet()
    local tp = wt(2, "lifts"); local k = seg(t, tp, tp + 0.18)
    local y = 0.05 + 0.55 * (eout(k) + 0.35 * math.sin(math.min(1, seg(t, tp, tp + 0.4)) * math.pi)) + (k >= 1 and math.sin((t - tp) * 5) * 0.05 or 0)
    FM.put("Flo", V(11.8, 0.35 + tiny(t, 3) * 0.6, 20.7), V(8.0, 0, 15.5), "idle", (k > 0) and "bored" or "neutral", t, { head = -16, act = (k > 0.3) and "none" or "talk" })
    FM.put("Kid", V(11.4, y, 17.2), V(5.5, 0, 21.5), (k > 0) and "float" or "idle", (k > 0) and "shock" or "smile", t * 2, { head = (k > 0) and -10 or 14, open = k <= 0 and math.floor(t * 8) % 2 == 0 })
    splash("kid", V(11.4, 0.1, 17.2), seg(t, tp, tp + 0.4), 7, 1.0, 0.5, C(235, 230, 220))
    anchor("kid", headTop("Kid")); anchor("gap", V(11.0, y * 0.5 + 0.02, 18.2)); anchor("gapT", V(11.0, y, 18.2)); anchor("gapB", V(11.0, 0.05, 18.2)) end,
  cam = function(u, t) local k = ease(u) return lerp(V(0.4, 0.6, 18.0), V(1.4, 0.55, 18.3), k), lerp(V(11.5, 2.4, 18.6), V(11.5, 2.2, 18.5), k), 54 end }
-- Line 3. A sudden rise pulls a rope tight.
SH[3] = { loc = "day", stage = function(u, t) FM.townsfolk(t, { q3 = true, flo = true }); samStreet()
    local tb = wt(3, "big"); local k = seg(t, tb, tb + 0.22); local after = math.max(0, t - tb - 0.22)
    local y = 0.5 + 6.6 * eout(k) - (after > 0 and 1.1 * math.exp(-after * 4) * math.sin(after * 22) or 0)
    if t < tb then y = 0.5 - 0.3 * seg(t, tb - 0.2, tb) end
    local sw = (after > 0) and math.exp(-after * 1.6) * math.sin(after * 13) or 0
    local p = V(8.4 + sw * 0.7, y, 24.0 + sw * 0.4)
    FM.put("Q3", p, p + V(-10, 0, -5), (t < tb) and "crouch" or "shock", (t < tb) and "smug" or "shock", t * 2, { roll = sw * 22, head = (t < tb) and 0 or -8 })
    FM.rope("Q3", LAMP4, FM.waist("Q3", LAMP4), (k < 1) and 1.6 * (1 - k) or 0)
    splash("q3", V(8.4, 0.1, 24), seg(t, tb, tb + 0.45), 8, 1.8, 0.8, C(225, 220, 210)) end,
  cam = function(u, t) local k = ease(u * 1.6)
    return lerp(V(-4.5, 2.4, 17.5), V(-5.0, 2.6, 16.5), k), lerp(V(7.6, 3.2, 24.6), V(7.5, 5.2, 24.8), k), 60 end }
-- Line 4. The car dealer.
SH[4] = { loc = "day", stage = function(u, t) FM.townsfolk(t, { queue = true }); samStreet()
    FM.put("B1", V(-43.4, 0.8 + tiny(t, 1), 11.5), V(-40, 0, 8), "idle", "shock", t, { head = 38, act = "look" })
    FM.put("Q1", V(-35.4, 1.1 + tiny(t, 2), 6.6), V(-40, 0, 8), "idle", "neutral", t + 1, { head = 34, act = "talk" })
    FM.put("B2", V(-34.6, 0.9 + tiny(t, 4), 8.4), V(-37, 0, 4), "idle", "bored", t + 1, { act = "phone" }) end,
  cam = function(u, t) local k = ease(u)
    return lerp(V(-47, 3.2, -12), V(-44.5, 5.6, -5), k), lerp(V(-41, 8.2, 9), V(-40.5, 10.2, 8), k), lerp(62, 56, k) end }
-- Line 5. Follow the rope from the roof to the mayor.
SH[5] = { loc = "day", stage = function(u, t) FM.townsfolk(t, { mayor = true }); samStreet(); mayor(t, { open = math.floor(t * 8) % 2 == 0 })
    for i, d in ipairs({ V(-11, -2, 14), V(13, 3, 22), V(-16, 8, 30), V(9, -9, 8), V(-4, -16, 26) }) do puffAt("m" .. i, MAYOR + d, 0.16 + i * 0.03, i) end
    for i, q in ipairs({ { 0.10, -5, 20, 0.2 }, { 0.15, 5.5, 24, 0.24 }, { 0.22, -6, 18, 0.18 }, { 0.30, 6, 20, 0.22 }, { 0.38, -5, 18, 0.2 }, { 0.46, 6, 22, 0.24 }, { 0.55, -6, 20, 0.22 }, { 0.65, 5, 18, 0.18 }, { 0.75, -6, 22, 0.24 }, { 0.84, 6, 20, 0.2 } }) do
      puffAt("v" .. i, FM.hallRoof:Lerp(MAYOR, q[1]) + V(q[2], 0, q[3]), q[4], i * 1.7) end
    anchor("mayor", headTop("Mayor")) end,
  cam = function(u, t)
    local k = ease((u - 0.1) / 0.32); local R = FM.hallRoof
    local pos = lerp(R + V(-6, 1.0, -13), MAYOR + V(-5.5, 7.5, -11.5), k)
    local onrope = R:Lerp(MAYOR, math.clamp(k * 1.02, 0, 1))
    local look = lerp(onrope, MAYOR + V(0, 2.4, 0), ease((u - 0.24) / 0.2))
    pos = pos + (MAYOR + V(-5.5, 6.5, -11.5) - pos) * 0 + V(0, 0, 0)
    if u > 0.55 then pos = pos + (MAYOR - pos).Unit * (u - 0.55) * 3 end
    return pos, look, lerp(64, 58, k) end }
-- Line 6. Early version of the queue shot. See the final replacement below.
SH[6] = { loc = "day", stage = function(u, t) FM.townsfolk(t); local te = wt(6, "except")
    samStreet((t > te) and "stubborn" or "neutral", "idle") end,
  cam = function(u, t)
    local te = wt(6, "except"); local s0 = FM.L[6].s - 0.05
    local k = ease(seg(t, s0 - 0.25, te - 0.14)); local k2 = ease(seg(t, te - 0.05, te + 0.42))
    local z = lerp(-37.4, -47.2, k); local kn = ease((k - 0.6) / 0.4)
    return lerp(V(lerp(-2.6, 1.6, kn), 0.45, z), V(-1.2, 2.9, -48.3), k2), lerp(V(6, lerp(2.5, 0.75, kn), z - 0.3 * (1 - kn)), V(5.4, 2.75, -47.2), k2), lerp(lerp(70, 46, kn), 46, k2) end }
-- Line 7. Tilt down from the narrator's face.
SH[7] = { loc = "day", stage = function(u, t) FM.townsfolk(t); samStreet("stubborn", "idle", nil, { open = talking(t, 7) }); anchor("foot", SAMP + V(-0.4, 0.1, 1.2)) end,
  cam = function(u, t) local k = ease((u - 0.22) / 0.5)
    return lerp(V(0.2, 3.5, -49.6), V(-0.9, 0.4, -49.6), k), lerp(V(5.4, 3.0, -47.1), V(5.4, 0.85, -47.0), k), 44 end }
-- Line 8. The bedroom.
local RO = FM.ROOM
local function kidLying(t)
  FM.put("SamKid", RO + V(-4, 2.4, 5.6), 0, "lie", "smile", 0)
  FM.chars.SamKid:PivotTo(CFrame.new(RO + V(-4, 3.0, 6.1)) * CFrame.Angles(math.rad(58), 0, 0))
end
SH[8] = { loc = "night", stage = function(u, t) kidLying(t)
    local pull = math.sin(t * 2.2) * 5
    local d0 = wt(8, "everything")
    FM.put("Dad", RO + V(-0.9, 0, 4.4), RO + V(-5.0, 0, 2.2), "tuck", "smile", t, { lean = 11 + pull * 0.5, head = 24, open = t >= d0 and talking(t, 8) }) end,
  cam = function(u, t) local k = ease(u)
    return lerp(RO + V(-7.2, 5.6, -5.2), RO + V(-6.4, 5.2, -3.4), k), lerp(RO + V(-2.6, 4.5, 6), RO + V(-2.6, 4.4, 6), k), lerp(62, 58, k) end }
-- Line 9. Show the open window from inside, then follow Dad above the roof.
local HO = FM.HOUSE or V(400, 0, 300)
local function t9b() return wt(9, "and") + 0.2 end
SH[9] = { loc = function(t) return (t >= t9b()) and "nightout" or "night" end, stage = function(u, t)
    local tb = t9b()
    if t < tb then
      local s0 = FM.L[9].s - 0.05; local k = seg(t, s0, tb)
      local a, b, c = RO + V(0.5, 1.2, 5.2), RO + V(4.4, 4.6, 8.0), RO + V(6.8, 5.35, 15.5)
      local p = (k < 0.5) and a:Lerp(b, ease(k * 2) * 0.5 + k) or b:Lerp(c, (k - 0.5) * 2)
      FM.put("Dad", p, RO + V(-4, 0, 5), (k > 0.05) and "float" or "idle", "sad", t * 2, { roll = math.sin(t * 4) * 4, head = -6 })
      FM.put("SamKid", RO + V(-3.0, 1.7, 5.8), RO + V(4.5, 0, 10), (k > 0.15) and "reach" or "idle", "sad", t, { lean = 10 * k, open = true })
    else
      local k = ease(seg(t, tb - 0.1, FM.L[10].s + 0.1))
      local p = lerp(HO + V(3, 6.5, -10), HO + V(7, 40, -8), k)
      FM.put("Dad", p, HO + V(0, 0, -60), "float", "sad", t * 1.5, { roll = math.sin(t * 2) * 6 })
      FM.fillPos = p + V(-2, 3, -6); FM.fillB = 1.0
    end end,
  cam = function(u, t) local tb = t9b()
    if t < tb then local k = seg(t, FM.L[9].s, tb)
      return lerp(RO + V(-7.4, 6.6, -4.2), RO + V(-6.6, 6.4, -3.2), k), lerp(RO + V(0.2, 5.0, 8.4), RO + V(1.6, 6.2, 10), k), 64 end
    local k = ease(seg(t, tb, FM.L[10].s))
    return lerp(HO + V(-7, 3.5, -38), HO + V(-6, 9, -40), k), lerp(HO + V(2.4, 11, 0), HO + V(5.5, 33, 0), k), 60 end }
-- Line 10. The birthday in the square.
local RING = { "Q1", "Q2", "Q3", "B1", "B2", "Flo", "W1", "W2" }
local ACTS = { "talk", "look", "watch", "look", "phone", "talk", "look", "watch" }
local function crowd(t, face, look)
  for i, id in ipairs(RING) do local a = math.rad(-78 + (i - 1) * (156 / (#RING - 1))); local p = SQ + V(math.sin(a) * 9, 0.5 + (i % 3) * 0.4 + tiny(t, i), math.cos(a) * 9)
    FM.put(id, p, SQ, (look and i % 3 == 0) and "shock" or "idle", face or "neutral", t + i * 1.3, { act = (not look) and ((i % 2 == 0) and ACTS[i] or nil) or nil, head = look or 0 }) end
end
local SKIPALL = { walk = true, queue = true, flo = true, q3 = true }
SH[10] = { loc = "day", stage = function(u, t) FM.townsfolk(t, SKIPALL); crowd(t)
    local tl = wt(10, "lied")
    FM.put("Sam", SQ, SQ + V(-1, 0, -10), (t > tl - 0.3) and "fists" or "idle", "stubborn", 0.2, { open = t > tl and math.floor(t * 8) % 2 == 0 }) end,
  cam = function(u, t) local k = ease(u)
    return lerp(SQ + V(7, 15, -23), SQ + V(1.2, 2.4, -9.6), eout(u * 1.1)), lerp(SQ + V(0, 1.6, 2), SQ + V(0, 3.3, 0), k), lerp(60, 54, k) end }
-- Lines 11 to 13. Speak, crouch, shoot up, overshoot and hover.
local function J11() return wt(11, "ten") end
local function J12() return wt(12, "a") end
local function J13() return wt(13, "him") + 0.02 end
local function leap(t, t0, d, h0, h1)
  if t < t0 then return h0 end
  local x = t - t0; local k = math.min(1, x / d)
  local rise = 1 - (1 - k) ^ 2.2
  local over = (x > d) and math.exp(-(x - d) * 5) * math.cos((x - d) * 9) * 0.13 or (0.13 * k * k)
  return h0 + (h1 - h0) * (rise + over)
end
function FM.samH(t)
  if t < J12() then return leap(t, J11(), 0.32, 0, 10) end
  if t < J13() then local h = leap(t, J12(), 0.4, 10, 100); return h end
  local x = t - (J13() + 0.16); local h = 100
  if x > 0 then
    if x < 0.16 then h = 100 + 190 * (x / 0.16) elseif x < 0.54 then h = 290 + 24 * ((x - 0.16) / 0.38) else h = 314 + 206 * eout((x - 0.54) / 0.26) end
  end
  local s14 = FM.shotStart(14)
  if t >= s14 then h = 1100 * (9500 / 1100) ^ eout(seg(t, s14, s14 + 0.85)) end
  return h
end
local function samPose(t)
  for _, j in ipairs({ J11(), J12(), J13() + 0.16 }) do
    if t >= j - 0.24 and t < j then return "crouch" end
    if t >= j and t < j + ((j > J12() + 0.5) and 0.9 or 0.42) then return "rocket" end
  end
  return (t > J11()) and "float" or "fists"
end
local function ascSam(t, face, target)
  local h = FM.samH(t); local line = (t >= FM.L[13].s - 0.05) and 13 or ((t >= FM.L[12].s - 0.05) and 12 or 11)
  local lieEnd = (line == 13) and 7 or ((line == 12) and 4 or 3)
  local pose = samPose(t)
  local p = SQ + V(0, h, 0)
  FM.put("Sam", p, p + (target or V(-10, 0, -4)), pose, (pose == "rocket") and "shock" or face, t, { open = talking(t, line, 1, lieEnd) or nil, roll = (pose == "float") and math.sin(t * 4) * 5 or 0 })
  anchor("sam", headTop("Sam")); return h
end
SH[11] = { loc = "day", stage = function(u, t) FM.townsfolk(t, SKIPALL); local h = ascSam(t, "stubborn")
    crowd(t, (h > 1) and "shock" or "neutral", (h > 1) and math.min(42, 6 + h * 3.6) or nil)
    splash("a11", SQ, seg(t, J11(), J11() + 0.5), 10, 3, 1.0, C(225, 205, 165)) end,
  cam = function(u, t) local h = FM.samH(t); local k = ease(u)
    return SQ + V(-8.6 + k, 1.9 + h * 0.12, -10), SQ + V(0.3, 2.2 + h * 0.72, 0.6), 58 end }
SH[12] = { loc = "day", stage = function(u, t) FM.townsfolk(t, SKIPALL); local h = ascSam(t, "stubborn", V(-8, 0, -8)); crowd(t, "shock", 45) end,
  cam = function(u, t) local h = FM.samH(t); local k = seg(h, 10, 100)
    local off = lerp(V(-8, 2.8, -9.5), V(-6.6, 8.2, -6.6), ease(k))
    return SQ + V(0, h, 0) + off, SQ + V(0, h, 0) + lerp(V(0, 2.1, 0), V(0, 1.1, 0), k), lerp(56, 66, k) end }
SH[13] = { loc = "day", stage = function(u, t) FM.townsfolk(t, { walk = true, queue = true, flo = true, q3 = true, mayor = true }); crowd(t, "shock", 45)
    local tc = J13(); local h = ascSam(t, "sad", V(-7, 0, -8))
    local tp = tc + 0.16 + 0.30  -- Near 300 feet.
    if t < tp then mayor(t, { open = math.floor(t * 8) % 2 == 0, face = MAYOR + V(-14, 0, -18) })
    else local k = ease(seg(t, tp + 0.1, tp + 0.3)); mayor(t, { pose = (t < tp + 0.1) and "speech" or "shock", f = "shock", hyaw = 45 * k, head = 35 * k, face = MAYOR + V(-14, 0, -18) }) end
    for i, d in ipairs({ V(-11, -2, 14), V(13, 3, 22), V(9, -9, 8), V(-4, -16, 26) }) do puffAt("m" .. i, MAYOR + d, 0.16 + i * 0.03, i) end
    anchor("mayor", headTop("Mayor")) end,
  cam = function(u, t) local tc = J13()
    if t < tc + 0.14 then local S = SQ + V(0, FM.samH(t), 0); return S + V(-6.2, 7.2 , -7.2), S + V(0, 1.5, 0), 62 end
    local k = ease(seg(t, tc, tc + 1))
    return lerp(MAYOR + V(-9.0, 4.0, -23), MAYOR + V(-8.0, 3.2, -20), k), MAYOR + V(-4.2, 2.6 + 2.0 * ease(seg(t, tc + 0.5, tc + 0.85)), -2), 58 end }
-- Line 14. Look down at the shrinking town, then break through the clouds.
local MO = FM.MINI or V(6000, 0, 0)
local SO = FM.SPACE or V(-4000, 0, 0)
local function t14b() return wt(14, "dot") - 0.1 end
local F14 = V(-0.16, -1, -0.5).Unit; local R14 = F14:Cross(V(0, 1, 0)).Unit; local U14 = R14:Cross(F14)
local D2 = F14 - 0.15 * R14 - 0.14 * U14; D2 = D2 / -D2.Y   -- Keep the town left of center and slightly low in the picture.
local function pos14(t) local H = FM.samH(t) / 10; return MO + V(-D2.X * H, H, -D2.Z * H) + V(0, 0, 1) end
SH[14] = { start = function() return J13() + 0.76 end, loc = function(t) return (t >= t14b()) and "space" or "high" end, stage = function(u, t)
    local tb = t14b()
    if t < tb then
      local c = pos14(t); local S = c + 12 * (F14 + 0.0 * R14 + 0.17 * U14) + V(0, -2, 0)
      FM.put("Sam", S, S + V(0, 0, -10), "rocket", "shock", t * 2, { lean = 14, head = -45, roll = math.sin(t * 9) * 5 })
      FM.chars.Sam:PivotTo(FM.chars.Sam:GetPivot())
      local s0 = FM.shotStart(14)
      for i = 1, 7 do  -- Clouds sweep across the lens.
        local ph = (t - s0) * 2.4 - 0.1 - i * 0.12; if ph > 0 and ph < 1.25 then
          local a = i * 2.4; local r = 24 + (i % 3) * 5
          puffAt("r" .. i, c + V(math.cos(a) * r, -70 + ph * 100, math.sin(a) * r - 20), 0.35 + (i % 3) * 0.15, i) end
      end
      for i = 1, 8 do  -- A distant opening in the clouds.
        local a = i / 8 * 6.283; local k = ease(seg(t, s0 + 0.45, s0 + 0.95))
        if k > 0 then local d = 160; puffAt("g" .. i, c + D2.Unit * d + V(math.cos(a) * (150 - 78 * k), 0, math.sin(a) * (150 - 78 * k)), 1.2 + (i % 3) * 0.35, i) end
      end
    else
      local k = eout(seg(t, tb - 0.05, tb + 0.7)); local p = SO + V(0, -7 + 18 * k, 0)
      FM.put("Sam", p, p + V(-4, 0, -10), "rocket", "shock", t, { head = 20 })
      for i = 1, 6 do local a = i / 6 * 6.283; puffAt("s" .. i, SO + V(math.cos(a) * (3 + 7 * k), -2.5 + 3 * k * (1 - k) * 3, math.sin(a) * (3 + 7 * k)), 0.3 * (1 - k * 0.5) + 0.05, i) end
      for i, q in ipairs({ { 2, 66, 0.55 }, { 36, 72, -0.45 }, { 20, 90, 0.35 }, { -17, 86, -0.6 } }) do
        FM.put("Suit" .. i, SO + V(q[1] + (t - tb) * 1.5 * (i % 2 == 0 and -1 or 1), q[2], 125), 180 + i * 40, "space", "neutral", t + i, { mid = CFrame.Angles(t * q[3] + i, t * 0.4, t * q[3] * 1.5 + i * 1.2) })
      end
    end end,
  cam = function(u, t) local tb = t14b()
    if t < tb then local c = pos14(t); return c, c + F14, 64 end
    local k = ease(seg(t, tb, tb + 0.55))
    return SO + V(-4, 5 + 4 * k, -20), SO + V(0, lerp(5, 17.5, k), lerp(0, 2, k)), 62 end }
-- The meeting above the clouds.
local SK = V(0, FM.SKY, 50)
local function pair(dy, d, s)  -- A three-quarter view of the two faces.
  FM.put("Dad", SK + V(1.75, dy, 0), SK + V(-1.6, dy, -2.6), d.pose or "idle", d.face or "sad", d.ph or 0, d.o)
  FM.put("Sam", SK + V(-1.65, dy, 0), SK + V(1.6, dy, -2.6), s.pose or "idle", s.face or "stubborn", s.ph or 0, s.o)
end
SH[15] = { loc = "golden", stage = function(u, t)
    local tr = wt(15, "there"); local k = ease(seg(t, tr - 0.35, tr + 0.45)); local ts = wt(15, "same")
    FM.put("Dad", SK + V(1.6, 0, 4), (t < ts - 0.25) and SK + V(10, 0, 20) or SK + V(-3, 0, -4), "idle", (t < ts) and "sad" or "shock", t, { act = nil })
    FM.put("Sam", SK + V(-2.2, -6 + eout(seg(t, FM.L[15].s, tr)) * 6, -2.6), SK + V(1.6, 0, 4), "float", (t > tr) and "shock" or "stubborn", t)
    puffAt("c1", SK + V(1.0 + 15 * k, 1.5 + 3 * k, 1.0 + 4 * k), 0.42 + 0.1 * k, 1); puffAt("c2", SK + V(4.0 + 13 * k, 2.2, 1.5), 0.42 + 0.1 * k, 2.2)
    puffAt("c3", SK + V(2.2, 0.6 - 7 * k, 1.5), 0.4, 4) end,
  cam = function(u, t) local k = ease(u); local a = math.rad(lerp(-24, -8, k)); local r = lerp(16, 14, k)
    return SK + V(math.sin(a) * r, 5.6, -math.cos(a) * r + 3), SK + V(-0.5, 2.7, 1.0), 54 end }
SH[16] = { loc = "golden", stage = function(u, t)
    local isDad = talking(t, 16, 1, 4) or talking(t, 16, 7, 99)
    pair(0, { face = "saddown", ph = t, o = { head = -14, open = isDad or nil } }, { face = "stubborn", ph = t, o = { head = 14 } }) end,
  cam = function(u, t) local k = ease(u) return lerp(SK + V(0.6, 4.6, -13.5), SK + V(0.3, 4.2, -11), k), lerp(SK + V(-0.1, 2.4, 0), SK + V(-0.1, 2.7, 0), k), 52 end }
local function dropAt(t, td, amt) -- Drop and bounce once.
  if t < td then return 0 end
  local x = t - td; return -amt * (eout(x / 0.16) + 0.35 * math.exp(-x * 6) * math.sin(x * 16))
end
local function pairDrop(t, td, base, amt, d, s, key)
  local dy = base + dropAt(t, td, amt)
  pair(dy, d, s)
  for j, x in ipairs({ 1.75, -1.65 }) do
    local k = seg(t, td + 0.04, td + 0.85)
    if k > 0 and k < 1 then for i = 1, 8 do local a = i / 8 * 6.283; local rr = 0.8 + 2.6 * eout(k)
      puffAt(key .. j .. "_" .. i, SK + V(x + math.cos(a) * rr, base - amt - 0.4 + 2.6 * k * (1 - k), math.sin(a) * rr), (0.055 + (i % 3) * 0.02) * (1 - k * 0.8), i) end end
  end
end
SH[17] = { loc = "golden", stage = function(u, t) local td = wt(17, "dropped"); local a = t > td
    pairDrop(t, td, 0, 1.5, { face = a and "shock" or "sad", pose = a and "jolt" or "idle", ph = t * 2 }, { face = a and "shock" or "stubborn", pose = a and "jolt" or "idle", ph = t * 2 }, "d17")
    anchor("drop", SK + V(0, -0.2, 0)) end,
  cam = function(u, t) local td = wt(17, "dropped"); local sh = (t > td) and math.exp(-(t - td) * 7) * math.sin((t - td) * 45) * 0.25 or 0
    return SK + V(0.4, 3.2 + sh, -14), SK + V(0, 1.6 + sh, 0), 52 end }
SH[18] = { loc = "golden", stage = function(u, t) local dy = -1.5 - 2.2 * u
    FM.put("Dad", SK + V(1.3, dy, 0), SK + V(-1.6, dy, 0), "float", "sad", t); FM.put("Sam", SK + V(-1.3, dy, 0), SK + V(1.6, dy, 0), "float", "neutral", t + 1) end,
  cam = function(u, t) local k = ease(u) return lerp(SK + V(-26, 9, -56), SK + V(-12, 7, -50), k), lerp(SK + V(-2, 4, 0), SK + V(0, 3, 0), k), 54 end }
SH[19] = { loc = "golden", stage = function(u, t)
    local tb, td, th = wt(19, "but") - 0.05, wt(19, "down"), wt(19, "to") - 0.05
    if t < tb then pairDrop(t, td, -1.5, 1.5, { face = "sad", ph = t, pose = (t > td) and "jolt" or "idle" }, { face = (t > td) and "shock" or "neutral", ph = t, pose = (t > td) and "jolt" or "idle" }, "d19")
    elseif t < th then
      local S = SK + V(60, 0, 60)
      puffAt("seat", S + V(0, -1.6, 0), 0.22, 0.4)
      FM.put("Dad", S + V(0, 0.4, 0), S + V(-3, 0, -10), "sit", "saddown", t, { head = -8 }); anchor("seat", headTop("Dad"))
    else pair(-3, { face = "sad", ph = t }, { face = "sad", ph = t, o = { head = 12 } }) end end,
  cam = function(u, t) local tb, th = wt(19, "but") - 0.05, wt(19, "to") - 0.05
    if t < tb then local k = seg(t, FM.L[19].s, tb); return lerp(SK + V(0.5, 2.2, -13.5), SK + V(0.2, 1.6, -12.5), k), SK + V(-0.1, 0.0, 0), 54
    elseif t < th then local S = SK + V(60, 0, 60); local k = seg(t, tb, th); return lerp(S + V(-3, 1.6, -14), S + V(-5, 2.2, -20), k), S + V(0, 2.2, 0), 52 end
    local k = seg(t, th, FM.L[20].s); return lerp(SK + V(-0.2, 1.7, -7.2), SK + V(-0.5, 1.4, -6.2), k), SK + V(-1.5, 0.0, 0), 44 end }
local function t20b() return (select(2, wt(20, "day"))) - 0.02 end
SH[20] = { loc = "golden", stage = function(u, t)
    if t < t20b() then
      local q = wt(20, "miss") - 0.2; pair(-3, { face = "saddown", ph = t, o = { head = -10 } }, { face = (t > q) and "cryhappy" or "sad", ph = t, o = { head = 12, open = talking(t, 20) or nil } })
    else
      local c = V(300, 600, 50); local w = math.sin(t * 9) * 4
      FM.put("Dad", c + V(0.95, 0, 0), c + V(-3, 0, -0.6), "hug", "happy", t * 3, { roll = w, lean = 6 })
      FM.put("Sam", c + V(-0.75, 0.9, 0), c + V(3, 0, -0.9), "hug", "happy", t * 3, { roll = -w, lean = 4 })
      for i = 1, 12 do local y = ((t * 95 + i * 31) % 150) - 75; local side = (i % 2 == 0) and 1 or -1
        puffAt("f" .. i, c + V(side * (7 + (i % 5) * 6), y, 14 + (i % 4) * 12), 0.35 + (i % 3) * 0.25, i) end
      for i = 1, 3 do local y = ((t * 130 + i * 43) % 120) - 60; puffAt("n" .. i, c + V((i - 2) * 7 + 3, y, -5), 0.16, i) end
    end end,
  cam = function(u, t) if t < t20b() then local k = seg(t, FM.L[20].s, t20b())
      return lerp(SK + V(-0.2, 1.5, -6.6), SK + V(-0.9, 1.2, -4.7), ease(k)), SK + V(-1.6, -0.25, 0), 42 end
    local c = V(300, 600, 50); local k = seg(t, t20b(), t20b() + 0.8)
    return c + V(-4.5, 5.5 + 2 * k, -12), c + V(0.1, 2.0 - 1.0 * k, 0), 58 end }
-- The homecoming.
local HM = FM.home or V(9, 0, -100)
SH[21] = { loc = "dusk", start = function() return wt(21, "home") - 0.1 end, stage = function(u, t) FM.townsfolk(t, SKIPALL)
    local tl = wt(21, "home") + 0.22; local k = seg(t, tl - 0.4, tl); local d = 8 * (1 - k * k)
    local sq = (t > tl and t < tl + 0.2)
    FM.put("Dad", HM + V(2.8, d, 3.1), HM + V(-10, 0, -3), (k < 1) and "float" or (sq and "crouch" or "idle"), (k < 1) and "shock" or "smile", t)
    FM.put("Sam", HM + V(2.2, d, -0.8), HM + V(-10, 0, -3), (k < 1) and "float" or (sq and "crouch" or "idle"), (k < 1) and "shock" or "smile", t, { hyaw = 0 })
    splash("l1", HM + V(2.8, 0, 3.1), seg(t, tl, tl + 0.6), 10, 2.4, 1.0, C(215, 190, 165)); splash("l2", HM + V(2.2, 0, -0.9), seg(t, tl, tl + 0.6), 9, 2.0, 0.9, C(215, 190, 165)) end,
  cam = function(u, t) local k = ease(u)
    return lerp(HM + V(-12.6, 1.8, -1.4), HM + V(-11.6, 1.7, -1.2), k), HM + V(3, 4.6, -0.1), 67 end }
SH[22] = { loc = "dusk", stage = function(u, t) FM.townsfolk(t, SKIPALL)
    local te = FM.L[22].e; local lift = 0.75 * eout(seg(t, te + 0.2, te + 0.5))
    FM.put("Dad", HM + V(5.0, lift, 3.2), HM + V(-10, 0, -1), (lift > 0) and "float" or "idle", (lift > 0) and "shock" or "smile", t, { open = (t > te + 0.02 and t < te + 0.3) or nil })
    FM.put("Sam", HM + V(0.6, 0, -0.9), HM + V(-10, 0, -2.6), "idle", "grin", t, { open = talking(t, 22) or nil, head = 5, act = nil, hyaw = math.sin(t * 2) * 5 })
    anchor("dad", headTop("Dad")) end,
  cam = function(u, t) local k = ease(u)
    return lerp(HM + V(-9.2, 2.0, -2.6), HM + V(-7.6, 1.9, -2.2), k), lerp(HM + V(1.2, 2.6, 0.1), HM + V(1.4, 2.7, 0.3), k), 54 end }


-- Revised shots. These definitions replace the earlier camera and stage functions.
-- Rotate a shoulder to make its hand reach a point in the world.
function FM.armTo(id, side, target, k)
  local m = FM.chars[id]; local T = m.Torso; local s = m:GetScale()
  local jn = T[side .. " Shoulder"]; local arm = m[side .. " Arm"]
  local S = (T.CFrame * jn.C0).Position
  local up = (S - target).Unit; local ref = T.CFrame.LookVector
  if math.abs(up:Dot(ref)) > 0.95 then ref = T.CFrame.UpVector end
  local z = (-ref - up * (-ref):Dot(up)).Unit; local x = up:Cross(z)
  local R = CFrame.fromMatrix(Vector3.zero, x, up, z)
  local A = R + (S - R * jn.C1.Position)
  local c0 = T.CFrame:Inverse() * A * jn.C1
  jn.C0 = (k and k < 1) and jn.C0:Lerp(c0, k) or c0
end
local function cutAt(list, t) -- Find the time interval and progress through it.
  local i = 1
  for k = 2, #list do if t >= list[k] then i = k end end
  local a, b = list[i], list[i + 1] or (list[i] + 1.5)
  return i, math.clamp((t - a) / (b - a), 0, 1)
end
local function headOf(id) return FM.chars[id].Head.Position end
local function nextStart(i) return (i < 22) and FM.shotStart(i + 1) or (FM.L[22].e + 0.75) end

function fakeShadow(key, pos, r, tr)
  local sh = prop("FS_" .. key, function(f) return part(f, "FS", V(0.04, 2, 2), HIDE, C(52, 50, 56), Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Cylinder, CanCollide = false, CastShadow = false, Transparency = 0.35 }) end)
  sh.Transparency = tr or 0.35; sh.Size = V(0.04, r * 2, r * 2); sh.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
end
do -- Lower the hat for this frame. Reset it on the next one.
  local hide0 = FM.hideUnused; local W0, model = {}, nil
  function FM.hideUnused()
    hide0()
    local m = FM.chars.Dad; local k = FM.hatDown or 0; FM.hatDown = nil
    if model ~= m then model = m; W0 = {} end
    for _, n in ipairs({ "RedHat", "HatBand", "Brim" }) do local w = m[n]:FindFirstChildOfClass("Weld")
      if not W0[n] then W0[n] = w.C0 end
      local piv = CFrame.new(0, 0.55, 0.3)
      w.C0 = CFrame.new(0, -0.05 * k, 0) * piv * CFrame.Angles(math.rad(-2.5 * k), 0, 0) * piv:Inverse() * W0[n]
    end
  end
end
-- Line 1. The final opening push.
SH[1].stage = function(u, t) FM.townsfolk(t, { walk = true }); samStreet()
  local z = 8.2 - t * 2.9; local look = ease(seg(t, -0.1, 0.25)) * (1 - ease(seg(t, 2.2, 2.6)))
  FM.put("W1", V(14.6, 0.6 + tiny(t, 1), z), 0, "walk", (look > 0.5) and "shock" or "neutral", t * 1.2, { hyaw = lerp(40, 85, seg(t, 0.2, 1.6)) * look, head = 26 * look })
  FM.put("W2", V(15.2, 0.9 + tiny(t, 2), -18 + (t * 3.6) % 44), 180, "walk", "neutral", t * 1.1 + 0.4)
end
SH[1].cam = function(u, t) local k = 0.35 * eout(seg(t, 0, 0.9)) + 0.65 * seg(t, 0, 2.0); k = k + 0.06 * seg(t, 2.0, 2.4)
  return lerp(V(-5.6, 1.5, -0.6), V(-1.75, 1.6, -1.9), k), lerp(V(8.0, 2.35, -1.75), V(8.0, 2.6, -2.1), k), 60 end

-- Line 2. Keep the small lift visible.
SH[2].cam = function(u, t) local k = ease(u)
  return lerp(V(2.2, 0.5, 17.9), V(2.9, 0.5, 18.9), k), lerp(V(11.5, 2.35, 18.2), V(11.5, 2.3, 18.7), k), 60 end

-- Line 4. Two angles at the dealership.
local cam4 = SH[4].cam
SH[4].cam = function(u, t) local tc = wt(4, "he") - 0.05
  if t < tc then return cam4(u * 0.9, t) end
  local k = seg(t, tc, nextStart(4))
  return lerp(V(-45.6, 0.9, -1.2), V(-44.6, 1.3, 0.2), ease(k)), lerp(V(-40, 6.6, 8), V(-40, 7.6, 8), k), 74 end

-- Line 5. Two angles for the mayor.
local cam5 = SH[5].cam
SH[5].cam = function(u, t) local tc = wt(5, "since") - 0.04
  if t < tc then return cam5(u, t) end
  local k = seg(t, tc, nextStart(5)); local a = math.rad(lerp(-38, -8, k))
  return MAYOR + V(math.sin(a) * 9, lerp(3.2, 1.6, k), -math.cos(a) * 9), MAYOR + V(0, 3.6, 0), 58 end

-- Line 6. A side view was tried here. The final full-body view appears below.
local Q6 = { "Q3", "W1", "B1", "Q1", "B2", "Q2" }
SH[6].stage = function(u, t) FM.townsfolk(t, { queue = true, walk = true, q3 = true }); local te = wt(6, "except")
  for i, id in ipairs(Q6) do
    local z = -34.0 - (i - 1) * 2.15
    FM.put(id, V(QX, 1.3 + ((i * 2) % 3) * 0.24 + math.sin(t * 2.6 + i * 1.7) * 0.2, z), V(QX - 1.6, 0, z + 6), "idle", (i % 2 == 0) and "bored" or "neutral", t + i, { act = ({ "look", "none", "look", "none", "look", "none" })[i] })
    fakeShadow("q" .. i, V(QX, 0.5, z), 1.35, 0.3)
  end
  samStreet((t > te) and "stubborn" or "neutral", "idle") end
SH[6].cam = function(u, t)
  local s0 = FM.shotStart(6); local te = wt(6, "except"); local tl = s0 + (nextStart(6) - s0) * 0.62
  local k = seg(t, s0 - 0.35, tl); k = k * (1 - 0.25 * k) / 0.75; k = math.min(1, k)
  local kn = ease(seg(t, tl - 0.55, tl + 0.02)); local k2 = ease(seg(t, te + 0.06, te + 0.5))
  local z = lerp(-35.6, -46.0, k)
  return lerp(V(lerp(-6.4, -1.2, kn), lerp(1.1, 0.85, kn), z), V(-1.2, 2.9, -48.3), k2),
    lerp(V(5.6, lerp(1.75, 1.15, kn), z), V(5.4, 2.75, -47.2), k2), lerp(lerp(49, 60, kn), 46, k2) end

-- Line 7. Tilt down.
SH[7].cam = function(u, t) local k = ease((u - 0.22) / 0.5); local j = seg(u, 0, 0.5); local q = seg(u, 0.6, 1)
  return lerp(V(0.2 + 0.9 * j, 3.4, -49.2 + 0.5 * j), V(1.7 + 0.5 * q, 1.0 - 0.15 * q, -48.8 + 1.0 * q), k), lerp(V(5.4, 2.85, -47.1), V(5.4, 0.8, -47.15), k), lerp(44, 68, k) end

-- Line 8. Five angles follow the words of the flashback.
local function t8() return { FM.shotStart(8), wt(8, "my") - 0.05, wt(8, "tucked") - 0.05, wt(8, "and") - 0.02, wt(8, "sam") - 0.06 } end
local BLK0 = V(-4, 2.85, 2.9)
local function blanket(dz)
  local R = F:FindFirstChild("Room"); local b = R and R:FindFirstChild("Blanket")
  if b then b.CFrame = CFrame.new(RO + BLK0 + V(0, 0, dz)) end
end
SH[8].start = function() return FM.L[8].s - 0.3 end
SH[8].stage = function(u, t) local c = t8(); local i, k = cutAt(c, t)
  local face = "smile"; FM.fillPos = RO + ((i == 5) and V(-1.6, 3.0, 0.6) or V(-3.2, 5.6, 1.6)); FM.fillR = 9; FM.fillB = 0.9
  if i ~= 4 then kidLying(t) end
  if i == 1 then blanket(-1.2)
    FM.put("Dad", RO + V(0.6 - 1.2 * k, 0, 3.0 + 1.0 * k), RO + V(-5, 0, 2.2), "walk", face, t * 0.9, { lean = 3 + 5 * k, head = 4 })
  elseif i == 2 then blanket(-1.2)
    FM.put("Dad", RO + V(-0.9, 0, 4.4), RO + V(-5.0, 0, 2.2), "tuck", face, t, { lean = 2 + 24 * ease(k), head = 20 + 6 * ease(k) })
  elseif i == 3 then local p = ease(seg(k, 0.12, 0.72)); blanket(-1.2 + 1.5 * p)
    FM.put("Dad", RO + V(-0.75, 0, 4.3 + 0.5 * p), RO + V(-4.5, 0, 5.5 + 0.5 * p), "tuck", face, t, { lean = 12 + 4 * p, head = 14 })
    local ez = 2.9 + 2.7 - 1.2 + 1.5 * p
    FM.armTo("Dad", "Left", RO + V(-2.9, 3.45, ez)); FM.armTo("Dad", "Right", RO + V(-2.6, 3.4, ez - 1.0))
  elseif i == 4 then blanket(0.3)
    FM.put("Dad", RO + V(-0.7, 0, 4.5), RO + V(-4.4, 0, 7.4), "tuck", face, t, { lean = 13 + 5 * k, head = 10 + 3 * math.sin(t * 3), hyaw = math.sin(t * 2) * 5, open = t >= wt(8, "everything") - 0.02 and talking(t, 8) })
  else blanket(0.3)
    local tl = c[5] + 0.12; local y = 1.15 * ease(seg(t, tl, tl + 0.62))
    FM.put("Dad", RO + V(0.1, y + 0.02, 4.4), RO + V(-5.0, 0, 3.2), (y > 0.05) and "float" or "idle", face, t * 1.6, { lean = -2 })
    FM.armTo("Dad", "Right", RO + V(1.2, y + 9, 4.6)); FM.armTo("Dad", "Left", RO + V(1.2, y + 9, 5.2))
    local sh = prop("FakeShadow", function(f) return part(f, "FakeShadow", V(0.06, 2.6, 2.6), HIDE, C(40, 14, 8), Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Cylinder, CanCollide = false, CastShadow = false, Transparency = 0.35 }) end)
    local ss = 3.1 - 0.9 * y; sh.Size = V(0.06, ss * 0.8, ss); sh.Transparency = 0.3 + 0.2 * y; sh.CFrame = CFrame.new(RO + V(0.1, 0.1, 4.4)) * CFrame.Angles(0, 0, math.rad(90))
    anchor("heel", RO + V(0.1, y, 4.4))
  end end
SH[8].cam = function(u, t) local c = t8(); local i, k = cutAt(c, t); local e = ease(k)
  if i == 1 then return lerp(RO + V(-11.2, 8.6, -9.2), RO + V(-8.4, 6.6, -5.6), k), lerp(RO + V(-1.6, 5.2, 6), RO + V(-2.2, 4.6, 6), k), 64
  elseif i == 2 then local h = headOf("Dad"); return h + lerp(V(-4.0, 0.2, -4.4), V(-3.4, -0.5, -3.4), k), h + V(-0.1, 0.1, 0), 56
  elseif i == 3 then return lerp(RO + V(-7.8, 6.0, 1.9), RO + V(-7.0, 5.8, 2.4), k), lerp(RO + V(-2.7, 4.2, 5.9), RO + V(-3.1, 3.95, 6.5), k), 64
  elseif i == 4 then local h = headOf("Dad"); return lerp(RO + V(-4.9, 3.6, 7.9), RO + V(-4.5, 3.7, 7.6), k), h + V(0, 0.2, 0), 62 end
  return lerp(RO + V(-0.4, 1.1, -4.6), RO + V(-1.0, 0.95, -3.4), k), RO + V(0.1, lerp(1.15, 1.3, e), 4.4), 48 end

-- Line 9. Match Dad's starting height to the previous shot.
do local st9 = SH[9].stage
  SH[9].stage = function(u, t) blanket(-0.6); st9(u, t) end
end

-- Line 10. Three angles in the square.
local function t10() return { FM.shotStart(10), wt(10, "i") - 0.05, wt(10, "and") - 0.05 } end
SH[10].cam = function(u, t) local i, k = cutAt({ t10()[1], t10()[2], t10()[3], nextStart(10) }, t)
  if i == 1 then return lerp(SQ + V(10, 17, -25), SQ + V(5, 10.5, -19), ease(k)), lerp(SQ + V(-1, 3.5, 4), SQ + V(0, 2.6, 2), k), 60
  elseif i == 2 then local a = math.rad(lerp(26, -8, k)); return SQ + V(math.sin(a) * 9.4, 1.6, -math.cos(a) * 9.4), SQ + V(0, 3.1, 0), 54 end
  return lerp(SQ + V(-1.6, 2.5, -7.0), SQ + V(-1.0, 2.7, -4.9), ease(k)), SQ + V(0, 3.1, 0), 50 end

-- Line 13. Hover and pass the mayor.
local function tc13() return J13() + 0.10 end              -- Cut to the mayor.
local function tPass() return J13() + 0.16 + 0.30 end      -- Draw level with the mayor.
function FM.samH(t)
  if t < J12() then return leap(t, J11(), 0.32, 0, 10) end
  local h = leap(t, J12(), 0.4, 10, 100)
  if t < J13() then return h end
  local x = t - (J13() + 0.16)
  if x > 0 then
    if x < 0.09 then h = 100 + 192.5 * (x / 0.09)
    elseif x < 0.72 then h = 292.5 + 18 * ((x - 0.09) / 0.63)
    else local q = (x - 0.72) / 0.22; h = 310.5 + 210 * q * q end
  end
  local s14 = FM.shotStart(14)
  if t >= s14 then h = 1100 * (9500 / 1100) ^ eout(seg(t, s14, s14 + 0.82)) end
  return h
end
SH[14].start = function() return J13() + 0.16 + 0.80 end
do local st13 = SH[13].stage
  SH[13].stage = function(u, t) FM.townsfolk(t, { walk = true, queue = true, flo = true, q3 = true, mayor = true }); crowd(t, "shock", 45)
    local tc = tc13()
    if t < tc then -- Hover and look away while telling the lie.
      local x = t - FM.shotStart(13); local a = ease(seg(x, 0.02, 0.3)); local out = ease(seg(t, J13() - 0.1, J13() + 0.1))
      local p = SQ + V(math.sin(x * 2.6) * 0.5, FM.samH(t) + math.sin(x * 4.6) * 0.75 * (1 - out), 0)
      local crouchNow = t >= J13() - 0.06
      FM.put("Sam", p, p + V(-7, 0, -8), crouchNow and "crouch" or "float", "sad", t * 2.4, { hyaw = 58 * a + math.sin(x * 5) * 10, head = -6 + math.sin(x * 3.4) * 8, roll = math.sin(x * 3.8) * 9, open = talking(t, 13, 1, 7) or nil })
      anchor("sam", headTop("Sam")); mayor(t)
    else
      local h = FM.samH(t); local p = SQ + V(2.1, h, 0); local tp = tPass()
      FM.put("Sam", p, p + V(-2.5, 0, -8), "rocket", (t < tp - 0.2) and "shock" or "sad", t * 2, { hyaw = -40 * ease(seg(t, tp - 0.25, tp)), roll = math.sin(t * 14) * 3, open = talking(t, 13, 5, 7) or nil })
      anchor("sam", headTop("Sam"))
      local k = ease(seg(t, tp - 0.04, tp + 0.10)); local sp = eout(seg(t, tp + 0.10, tp + 0.52))
      local f0 = MAYOR + V(-14, 0, -18); local yaw = math.deg(math.atan2(14, 18)) + 180 * sp
      mayor(t, { pose = (t < tp) and "speech" or "shock", f = (t < tp - 0.04) and "smug" or "shock", yaw = yaw, hyaw = 42 * k * (1 - sp), head = 18 * k, open = (t < tp) and math.floor(t * 8) % 2 == 0 or nil, nohat = t >= tp + 0.06, roll = 14 * math.sin(sp * math.pi) })
      if t >= tp + 0.06 then local q = t - tp - 0.06
        local hm = prop("HatFly", function(f) local m = Instance.new("Model", f)
          for _, n in ipairs({ "TopHat", "HatBrim", "HatBand" }) do local c = FM.chars.Mayor[n]:Clone(); for _, w in ipairs(c:GetChildren()) do if w:IsA("JointInstance") or w:IsA("WeldConstraint") then w:Destroy() end end; c.Anchored = true; c.Transparency = 0
            c.CFrame = CFrame.new(0, 0, 0) * (FM.chars.Mayor.Head.CFrame:Inverse() * FM.chars.Mayor[n].CFrame); c.Parent = m end
          m.WorldPivot = CFrame.new(0, 1, 0); return m end)
        hm:PivotTo(CFrame.new(MAYOR + V(0.4 + 3.4 * q, 6 + 13 * q - 5 * q * q, -1.0 - 2.0 * q)) * CFrame.Angles(-q * 5, 0, q * 11))
      end
    end
    for i, d in ipairs({ V(-11, -2, 14), V(13, 3, 22), V(9, -9, 8), V(-4, -16, 26) }) do puffAt("m" .. i, MAYOR + d, 0.16 + i * 0.03, i) end
    anchor("mayor", headTop("Mayor")) end
end
SH[13].cam = function(u, t) local tc = tc13()
  if t < tc then local k = seg(t, FM.shotStart(13), tc); local a = math.rad(lerp(26, 66, k)); local S = SQ + V(0, FM.samH(math.min(t, J13())), 0)
    return S + V(-math.sin(a) * 9.6, 5.4 - 1.6 * k, -math.cos(a) * 9.6), S + V(0, 1.7, 0), 60 end
  local k = ease(seg(t, tc, tc + 0.9))
  return lerp(MAYOR + V(-7.2, 1.0, -25.5), MAYOR + V(-6.4, 0.4, -23.5), k), MAYOR + V(-3.6, 1.9 + 1.2 * ease(seg(t, tPass() + 0.1, tPass() + 0.45)), -3), 52 end
-- Line 14. Reveal the tiny town.
do local st14 = SH[14].stage
  SH[14].stage = function(u, t) st14(u, t); anchor("dot", MO + V(0, 0.5, 0.6)) end
end

-- Line 15. Reveal the old red hat.
local D15 = SK + V(-20, 0, 0)        -- Face the sun. Dad sits with his back to the camera.
SH[15].stage = function(u, t)
  local tr, ts = wt(15, "there"), wt(15, "same") - 0.05
  puffAt("seat15", D15 + V(0, -1.9, 0), 0.3, 0.4)
  local red = 0
  if t < ts then
    FM.put("Dad", D15 + V(0, 0.25 + bob(t, 0) * 0.3, 0), 90, "sit", "sad", t, { head = -6 + math.sin(t * 1.4) * 4, hyaw = math.sin(t * 0.9) * 6 })
    local rise = eout(seg(t, FM.shotStart(15) - 0.2, FM.shotStart(15) + 0.75))
    local p = SK + V(4.0, -5.0 + 3.6 * rise + bob(t, 1) * 0.5, 3.0)
    FM.put("Sam", p, p + V(-10, 0, -1), "float", "shock", t * 1.4, { head = 2 })
    local k = ease(seg(t, tr - 0.75, tr + 0.35))
    puffAt("c1", SK + V(-10, 0.4 + 1.5 * k, 0.6 + 11 * k), 0.5 + 0.06 * k, 1); puffAt("c2", SK + V(-11, 0.8 + 0.5 * k, -1.6 - 11 * k), 0.5 + 0.06 * k, 2.2)
    puffAt("c3", SK + V(-9, -1.6 - 5 * k, 0), 0.42, 4)
    FM.fillPos = D15 + V(3.0, 6.4, 1.2); FM.fillB = 1.1; FM.fillR = 7
  else
    local tk = wt(15, "old") + 0.05; local k = ease(seg(t, tk, tk + 0.5))
    FM.put("Dad", D15 + V(0, 0.25 + bob(t, 0) * 0.3, 0), 90 - 112 * k, "sit", (k > 0.45) and "shock" or "sad", t, { head = lerp(-4, 8, k), hyaw = -46 * math.sin(k * math.pi) })
    FM.fillPos = D15 + V(3.6, 6.2, -3.4); FM.fillB = 1.2; FM.fillR = 9
  end end
SH[15].cam = function(u, t) local ts = wt(15, "same") - 0.05
  if t < ts then local k = seg(t, FM.shotStart(15), ts)
    return lerp(SK + V(14.5, 3.4, 0.9), SK + V(12.2, 4.2, 0.5), ease(k)), lerp(D15 + V(0, 3.2, 0.5), D15 + V(0, 3.2, 0.3), k), 46 end
  local k = seg(t, ts, nextStart(15)); local h = D15 + V(0, 4.0, 0)
  return lerp(h + V(6.8, 0.6, -3.6), h + V(5.2, 0.3, -3.8), ease(k)), h + V(0, 0.15, -0.1), 54 end

-- Dad stands or kneels and rests a hand on the child's shoulder.
local function duo(dy, kn, hand, d, s)   -- Blend Dad's kneel and the hand on the child's shoulder.
  local dx = lerp(1.75, 1.74, kn); local sx = lerp(-1.45, -1.64, kn)
  FM.put("Sam", SK + V(sx, dy, 0), SK + V(1.6, dy, -2.2), s.pose or "idle", s.face or "stubborn", s.ph or 0, s.o)
  local o = d.o or {}; o.kneel = kn; o.hyaw = (o.hyaw or 0) - 34 * kn
  FM.put("Dad", SK + V(dx, dy, 0), SK + V(dx, 0, 0) + V(-3.4, 0, lerp(-2.6, -1.6, kn)), d.pose or "idle", d.face or "sad", d.ph or 0, o)
  if hand and hand > 0 then
    local m = FM.chars.Sam; local sh = (m.Torso.CFrame * CFrame.new(1.2, -0.56, 0)).Position
    FM.armTo("Dad", "Left", sh, hand)
  end
end
-- Line 16. Four angles for the confession.
local function t16() return { FM.shotStart(16), wt(16, "he") - 0.05, wt(16, "nothing") - 0.05, wt(16, "i", 2) - 0.05, FM.shotStart(17) } end
local function t16d() for n, w in ipairs(FM.WT[16]) do if w.k == "fine" then return FM.WT[16][n + 1].s - 0.05 end end return 42.4 end
local function c16() local q = t16(); q[4] = t16d(); return q end
SH[16].stage = function(u, t) local c = c16(); local i, k = cutAt(c, t)
  local isDad = talking(t, 16, 1, 4) or talking(t, 16, 7, 99)
  local tk = wt(16, "know") - 0.28; local kn = (i == 4) and ease(seg(t, tk, tk + 0.45)) or 0
  local breathe = math.sin(t * 2.0)
  local face = "saddown"; FM.hatDown = (i == 3) and 1 or 0
  local dhead = (i == 1) and (-12 - 6 * math.sin(t * 2.6)) or ((i == 3) and (-19 + 3 * math.sin(t * 2.8)) or (-10 + 12 * kn + 4 * breathe))
  duo(bob(t, 0) * 0.35, kn, kn, { pose = (i == 4 and kn < 0.05) and "say" or "idle", face = (kn > 0.6) and "sad" or face, ph = t * 1.4, o = { head = dhead, hyaw = math.sin(t * 1.9) * 7, roll = math.sin(t * 1.3) * 2, open = isDad or nil } },
    { face = "stubborn", ph = t * 1.4, o = { head = (i == 2) and (4 + 5 * k) or lerp(14, 2, kn), hyaw = math.sin(t * 1.7) * 6 } })
  if i == 2 then FM.chars.Dad:PivotTo(HIDE) end end
SH[16].cam = function(u, t) local c = c16(); local i, k = cutAt(c, t)
    if i == 1 then local h = SK + V(1.75, 5.15, 0); return lerp(h + V(-3.2, -0.2, -5.4), h + V(-2.2, -0.7, -5.0), k), h + V(-0.1, -0.1, 0), 52
  elseif i == 2 then local h = SK + V(-1.45, 3.6, 0); return lerp(h + V(2.3, 0.5, -4.2), h + V(1.9, 0.3, -3.5), k), h + V(0, -0.15, 0), 48
  elseif i == 3 then local h = SK + V(1.75, 5.1, 0); return lerp(h + V(-2.4, -0.9, -3.4), h + V(-2.9, -0.7, -2.5), k), h + V(-0.05, 0.05, 0), 54 end
  local e = ease(k)
  return lerp(SK + V(1.8, 4.4, -13.2), SK + V(0.1, 3.2, -10.6), k), lerp(SK + V(0.2, 2.7, 0), SK + V(0.1, 2.3, 0), e), 53 end
-- Line 17. They fall together.
local function duoDrop(t, td, base, amt, d, s, key)
  duo(base + dropAt(t, td, amt), 1, 1, d, s)
  for j, x in ipairs({ 1.35, -1.45 }) do
    local k = seg(t, td + 0.04, td + 0.85)
    if k > 0 and k < 1 then for i = 1, 8 do local a = i / 8 * 6.283; local rr = 0.8 + 2.6 * eout(k)
      puffAt(key .. j .. "_" .. i, SK + V(x + math.cos(a) * rr, base - amt - 0.4 + 2.6 * k * (1 - k), math.sin(a) * rr), (0.055 + (i % 3) * 0.02) * (1 - k * 0.8), i) end end
  end
end
SH[17].stage = function(u, t) local td = wt(17, "dropped"); local a = t > td
  duoDrop(t, td, 0, 1.5, { face = a and "shock" or "sad", ph = t * 2 }, { face = a and "shock" or "stubborn", pose = a and "jolt" or "idle", ph = t * 2, o = { head = a and -6 or 2 } }, "d17")
  anchor("drop", SK + V(-0.3, -0.4, 0)) end
SH[17].cam = function(u, t) local td = wt(17, "dropped"); local sh = (t > td) and math.exp(-(t - td) * 7) * math.sin((t - td) * 45) * 0.25 or 0
  return lerp(SK + V(1.4, 3.0 + sh, -12.0), SK + V(-0.6, 2.4 + sh, -11), u), SK + V(0.0, lerp(1.7, 1.1, u) + sh, 0), 52 end
-- Line 18. Track sideways and rise while clouds drift.
SH[18].stage = function(u, t) local dy = -0.9 - 1.0 * u
  FM.put("Dad", SK + V(1.0, dy, 0), SK + V(-1.6, dy, -0.8), "float", "sad", t); FM.put("Sam", SK + V(-1.6, dy, 0), SK + V(1.6, dy, -0.8), "float", "neutral", t + 1)
  for i = 1, 10 do local lane = (i % 5); local x = ((i * 23 + t * (9 + lane * 3)) % 130) - 65
    puffAt("w" .. i, SK + V(x, -8.5 + lane * 0.5 - ((i < 5) and 2 or 0), -34 + i * 8.5), 0.35 + (i % 3) * 0.2, i) end end
SH[18].cam = function(u, t) return lerp(SK + V(-30, 5, -50), SK + V(12, 17, -46), 0.25 * u + 0.75 * ease(u)), lerp(SK + V(-3, 4, 0), SK + V(0, 1.5, 0), u), 54 end
-- Line 19. Show who hears the truth.
SH[19].stage = function(u, t)
  local tb, td, th = wt(19, "but") - 0.05, wt(19, "down"), wt(19, "to") - 0.05
  if t < tb then local a = t > td; duoDrop(t, td, -1.5, 1.5, { face = "sad", ph = t * 2 }, { face = a and "shock" or "neutral", ph = t * 2, pose = a and "jolt" or "idle", o = { head = 8, hyaw = math.sin(t * 3) * 8 } }, "d19")
  elseif t < th then
    local S = SK + V(60, 0, 60)
    puffAt("seat", S + V(0, -1.6, 0), 0.22, 0.4)
    FM.put("Dad", S + V(0, 0.4 + bob(t, 0) * 0.5, 0), S + V(-3, 0, -10), "sit", "saddown", t, { head = -8 + math.sin(t * 2) * 5 }); anchor("seat", headTop("Dad"))
  else duo(-3 + bob(t, 1) * 0.4, 1, 1, { face = "sad", ph = t }, { face = "sad", ph = t, o = { head = 10, hyaw = 20 + math.sin(t * 2) * 5 } }) end end
SH[19].cam = function(u, t) local tb, th = wt(19, "but") - 0.05, wt(19, "to") - 0.05
  if t < tb then local k = seg(t, FM.shotStart(19), tb); return lerp(SK + V(-2.4, 2.2, -12.5), SK + V(0.4, 1.0, -10.6), k), SK + V(0.0, lerp(0.3, -0.5, k), 0), 52
  elseif t < th then local S = SK + V(60, 0, 60); local k = seg(t, tb, th); return lerp(S + V(-2, 1.6, -12), S + V(-9, 4.2, -22), k), S + V(0, 2.2, 0), 52 end
  local k = seg(t, th, FM.shotStart(20)); return lerp(SK + V(-0.6, 1.4, -7.2), SK + V(-1.0, 1.0, -5.8), k), SK + V(-1.4, -0.2, 0), 46 end
-- Line 20. Show the child, Dad's reaction and the falling hug.
local function t20r() return wt(20, "every") - 0.04 end
t20b = function() return wt(20, "day") - 0.02 end
local C20 = V(300, 600, 50)
SH[20].stage = function(u, t)
  if t < t20b() then
    local q = wt(20, "miss") - 0.2; local hear = t >= t20r()
    local kk = ease(seg(t, t20r() + 0.04, t20r() + 0.3))
    duo(-3 + bob(t, 1) * 0.4, 1, 1, { face = hear and "shock" or "saddown", ph = t, o = { head = hear and lerp(-12, 2, kk) or -10, hyaw = hear and 4 or 0 } },
      { face = (t > q) and "cryhappy" or "sad", ph = t * 1.6, o = { head = 10 + math.sin(t * 3) * 4, hyaw = 20 + math.sin(t * 1.8) * 7, open = talking(t, 20) or nil } })
  else
    local c = C20; local w = math.sin(t * 9) * 4
    FM.put("Dad", c + V(1.75, 0, 0.1), c + V(1.2, 0, -3.0), "fall", "happy", t * 3, { roll = w + 12, lean = 8, hyaw = 6, head = 6 })
    FM.put("Sam", c + V(-1.5, 1.6, -0.1), c + V(-0.9, 0, -3.0), "fall", "happy", t * 3, { roll = w - 12, lean = 8, hyaw = -6, head = 4 })
    local D, S = FM.chars.Dad, FM.chars.Sam
    FM.armTo("Dad", "Right", (S.Torso.CFrame * CFrame.new(0.2, -0.3, -0.9)).Position); FM.armTo("Dad", "Left", (S.Torso.CFrame * CFrame.new(0.4, 0.2, 0.7)).Position)
    FM.armTo("Sam", "Left", (D.Torso.CFrame * CFrame.new(-0.2, 0.5, -1.0)).Position); FM.armTo("Sam", "Right", (D.Torso.CFrame * CFrame.new(0.4, 0.8, 0.6)).Position)
    for i = 1, 12 do local y = ((t * 95 + i * 31) % 150) - 75; local side = (i % 2 == 0) and 1 or -1
      puffAt("f" .. i, c + V(side * (7 + (i % 5) * 6), y, 14 + (i % 4) * 12), 0.35 + (i % 3) * 0.25, i) end
  end end
SH[20].cam = function(u, t)
  if t < t20r() then local k = seg(t, FM.shotStart(20), t20r()); return lerp(SK + V(-0.7, 1.3, -6.6), SK + V(-1.3, 0.7, -4.8), k), SK + V(-1.45, -0.25, 0), 44
  elseif t < t20b() then local k = seg(t, t20r(), t20b()); local h = headOf("Dad"); return lerp(h + V(-2.4, -0.3, -4.6), h + V(-2.0, -0.1, -3.7), k), h + V(-0.1, lerp(-0.5, -0.42, k), 0), 52 end
  local c = C20; local k = seg(t, t20b(), nextStart(20)); local a = math.rad(lerp(-16, 14, k))
  return c + V(math.sin(a) * 11.5, 3.2 + 1.6 * k, -math.cos(a) * 11.5), c + V(0.1, 2.6 - 0.5 * k, 0), 52 end
-- Line 21. Two beats at the door.
local function tl21() return wt(21, "home") - 0.02 end
local function tb21() return FM.shotStart(21) + 0.9 end
local function dust(key, pos, k)   -- Low, translucent dust spreads out along the ground.
  if k <= 0 or k >= 1 then return end
  -- Small, pale dust patches travel along the pavement on both sides.
  for i = 1, 8 do
    local p = prop("Dust_" .. key .. i, function(f) local q = part(f, "Dust", V(1, 1, 1), HIDE, C(206, 196, 180), Enum.Material.SmoothPlastic, { CanCollide = false, CastShadow = false }); local ms = Instance.new("SpecialMesh", q); ms.MeshType = Enum.MeshType.Sphere; return q end)
    p.Color = C(206, 196, 180)
    local side = (i % 2 == 0) and 1 or -1; local j = math.floor((i - 1) / 2)   -- Four small patches on each side.
    local rr = 0.45 + (0.35 + 0.25 * j) * eout(k); local w = (0.34 + 0.06 * math.sin(i * 3.1)) * (0.6 + 0.6 * eout(k))
    p.Size = V(w * 1.7, 0.05, w * 0.8); p.Transparency = 0.55 + 0.45 * k
    p.CFrame = CFrame.new(pos + V(side * rr, 0.03 + 0.04 * eout(k), (j - 1.5) * 0.22))
  end
  for i = 9, 11 do local p = F:FindFirstChild("Dust_" .. key .. i, true); if p then p.CFrame = HIDE end end
end
local function landPut(id, feet, target, pose, face, ph, o)  -- Keep the feet planted when the body bends.
  FM.put(id, feet, target, pose, face, ph, o)
  if (o.bend or 0) > 0.01 then local m = FM.chars[id]; local s = m:GetScale(); local q = (m["Left Leg"].CFrame * CFrame.new(0, -s, 0)).Position:Lerp((m["Right Leg"].CFrame * CFrame.new(0, -s, 0)).Position, 0.5)
    FM.put(id, feet + (feet - q), target, pose, face, ph, o) end
end
SH[21].start = function() return wt(21, "we") - 0.1 end
SH[21].stage = function(u, t) FM.townsfolk(t, SKIPALL)
  local tl = tl21(); local k = seg(t, tl - 0.5, tl); local d = 3.6 * (1 - k * k)
  local sq = (t > tl) and math.sin(math.clamp((t - tl) / 0.4, 0, 1) * math.pi) or 0
  local stand = t >= tb21()
  if not stand then
    local b = (t > tl) and math.sin(math.clamp((t - tl) / 0.42, 0, 1) * math.pi) or 0
    local pose = (k < 1) and "float" or "bend"; local fc = (k < 1) and "shock" or "smile"
    landPut("Dad", HM + V(0.95, d, 0.9), HM + V(-10, 0, 0.9), pose, fc, t * 2, { bend = 0.75 * b, lean = 11 * b, head = 4 })
    landPut("Sam", HM + V(-1.05, d, 1.5), HM + V(-10, 0, 1.5), pose, fc, t * 2, { bend = 0.75 * b, lean = 11 * b, head = 8 })
    for _, id in ipairs({ "Dad", "Sam" }) do local q = FM.chars[id].Torso.Position; FM.armTo(id, "Left", q + V(0.3, 9, -0.9)); FM.armTo(id, "Right", q + V(0.3, 9, 0.9)) end -- Raise the hands out of the picture.
    local dk = seg(t, tl, tl + 0.25); dust("d", HM + V(0.95, 0.02, 1.0), dk); dust("s", HM + V(-1.05, 0.02, 1.6), dk)
    return
  end
  FM.put("Dad", HM + V(0.3, d, 1.45), HM + V(-10, 0, -3.5), (k < 1) and "float" or "bend", (k < 1) and "shock" or "smile", t * 2, { bend = sq, head = 4, hyaw = stand and (14 * math.sin(t * 5)) or 0 })
  FM.put("Sam", HM + V(0.0, d, -0.7), HM + V(-10, 0, -1), (k < 1) and "float" or "bend", (k < 1) and "shock" or "smile", t * 2, { bend = sq, hyaw = stand and -18 or 0, head = 8 })
end
SH[21].cam = function(u, t) local tb = tb21()
  if t < tb then local k = seg(t, FM.shotStart(21), tb); local sh = (t > tl21()) and math.exp(-(t - tl21()) * 9) * math.sin((t - tl21()) * 50) * 0.12 or 0
    return lerp(HM + V(-0.9, 0.75 + sh, 8.6), HM + V(-0.5, 0.65 + sh, 8.1), k), HM + V(-0.05, 0.82 + sh, 1.2), 45 end
  local k = 0.3 + 0.7 * eout(seg(t, tb, nextStart(21)))
  return lerp(HM + V(-6.6, 1.0, -0.4), HM + V(-10.2, 1.9, -0.7), k), lerp(HM + V(1.0, 2.4, 0.2), HM + V(1.0, 3.2, -0.55), k), lerp(58, 66, k) end
-- Line 22. Two angles.
local function tc22() return wt(22, "and") - 0.05 end
SH[22].stage = function(u, t) FM.townsfolk(t, SKIPALL)
  local te = FM.L[22].e; local lift = 0.75 * eout(seg(t, te + 0.2, te + 0.5)); local B = t >= tc22()
  FM.put("Dad", HM + V(5.0, lift, 2.6), HM + V(-10, 0, -1), (lift > 0) and "float" or "idle", (lift > 0) and "shock" or "smile", t, { hyaw = math.sin(t * 1.6) * 12, head = math.sin(t * 1.2) * 4, open = (t > te + 0.02 and t < te + 0.3) or nil })
  local tp = wt(22, "comments") - 0.12; local pt = ease(seg(t, tp, tp + 0.22)) * (1 - ease(seg(t, tc22() + 0.1, tc22() + 0.4)))
  local tu = wt(22, "how") - 0.05; local up = ease(seg(t, tu, tu + 0.22)) * (1 - ease(seg(t, te + 0.02, te + 0.25)))
  local s = HM + V(0.6, 0, -0.9)
  FM.put("Sam", s, HM + V(-10, 0, -2.6), "idle", "grin", t * 1.6, { open = talking(t, 22) or nil, head = 5 + 30 * up - 10 * pt, hyaw = math.sin(t * 2.6) * 8 * (1 - up), roll = math.sin(t * 2.2) * 2.5 })
  if pt > 0 then FM.armTo("Sam", "Left", s + V(-2.0, 0.0, 0.5), pt) ; FM.chars.Sam:SetAttribute("pt", pt) end
  anchor("dad", headTop("Dad")) end
SH[22].cam = function(u, t) local tc = tc22()
  if t < tc then local k = seg(t, FM.shotStart(22), tc); return lerp(HM + V(-7.6, 1.9, -3.0), HM + V(-4.6, 2.3, -2.2), ease(k)), lerp(HM + V(1.0, 2.1, -0.3), HM + V(0.8, 2.75, -0.5), k), 54 end
  local k = seg(t, tc, nextStart(22)); return lerp(HM + V(-6.2, 2.7, 0.1), HM + V(-5.2, 2.5, 0.0), k), lerp(HM + V(2.0, 2.8, 0.45), HM + V(2.0, 2.9, 0.5), k), 60 end


-- Final line 6. Show whole people and shadows. Push towards the grounded child.
-- D6 is the viewing direction. P6 runs across the row of people.
local D6, P6 = V(0.927, 0, 0.374), V(-0.374, 0, 0.927)
local function W6(o, e, y) return V(SAMP.X, 0, SAMP.Z) + P6 * o + D6 * e + V(0, y, 0) end
-- Each adult has a position, hover height, amplitude, speed, phase and label.
FM.Q6 = {
  { id = "B1", o = -3.4, e = -0.3, h = 0.50, a = 0.06, w = 1.9, ph = 0.3, tag = "3 IN", act = "watch" },
  { id = "Q1", o = -1.9, e = 1.3, h = 1.45, a = 0.10, w = 2.6, ph = 1.9, tag = "1 FT" },
  { id = "B2", o = 1.75, e = 1.1, h = 0.90, a = 0.09, w = 2.2, ph = 4.0, tag = "7 IN" },
}
FM.C6 = { d = 16.5, fov0 = 42, cy = 5.2, ly = 1.5, cx = -0.75,     -- Opening view.
  d1 = 9.5, fov1 = 42, cy1 = 3.2, ly1 = 1.7, cx1 = -0.35,          -- Halfway through the push, a floating shoe is still visible.
  p2 = V(0.2, 3.4, -49.2), l2 = V(5.4, 2.85, -47.1), fov2 = 44,    -- Match the opening view of line 7.
  lat = 30, clk = 12.9 }                                           -- Match the next shot's sun. Use ground shadows to show height.
local function cam6(d, cx, cy, ly) local look = W6(cx, 0, ly); local p = look - D6 * d; return V(p.X, cy, p.Z), look end
SH[6].stage = function(u, t) FM.townsfolk(t, { queue = true, walk = true, q3 = true }); local te = wt(6, "except")
  local C6 = FM.C6; local k2 = ease(seg(t, te + 0.02, te + 0.6))
  local Lg = game:GetService("Lighting"); Lg.GeographicLatitude = lerp(C6.lat, 30, k2); Lg.ClockTime = lerp(C6.clk, 12.9, k2)   -- Return to the next shot's lighting during the push.
  local c0 = cam6(C6.d, C6.cx, C6.cy, C6.ly)
  for i, q in ipairs(FM.Q6) do
    local y = q.h + math.sin(t * q.w + q.ph) * q.a; local f = W6(q.o, q.e, y)
    FM.put(q.id, f, V(c0.X, 0, c0.Z) + P6 * (q.o * 0.6), "idle", (i == 2) and "bored" or "neutral", t * 0.6 + i, { act = q.act })
    anchor("g" .. i .. "T", W6(q.o + 1.15, q.e, y)); anchor("g" .. i .. "B", W6(q.o + 1.15, q.e, 0.05)); anchor("g" .. i .. "S", W6(q.o, q.e - 1.0, 0.05))
    fakeShadow("s6_" .. i, W6(q.o, q.e, 0.07), 1.25 * (1 - 0.18 * y), 0.2 + 0.1 * y)   -- Higher people have smaller, fainter shadows.
  end
  fakeShadow("s6_sam", W6(0, 0, 0.07), 0.95, 0.22)   -- The child's shadow touches his shoes.
  samStreet((t > te) and "stubborn" or "neutral", "idle") end
SH[6].cam = function(u, t) local C6 = FM.C6
  local s0 = FM.shotStart(6); local te = wt(6, "except"); local ta = wt(6, "a")
  local k = 0.06 * seg(t, s0, ta) + 0.94 * ease(seg(t, ta - 0.02, te + 0.02)); local k2 = ease(seg(t, te + 0.02, te + 0.62))
  local p0, l0 = cam6(C6.d, C6.cx, C6.cy, C6.ly); local p1, l1 = cam6(C6.d1, C6.cx1, C6.cy1, C6.ly1)
  return lerp(lerp(p0, p1, k), C6.p2, k2), lerp(lerp(l0, l1, k), C6.l2, k2), lerp(lerp(C6.fov0, C6.fov1, k), C6.fov2, k2) end

-- Final line 7. Keep the adults in place. Use the same motion across the cut.
do local st7 = SH[7].stage
  SH[7].stage = function(u, t) st7(u, t)
    local C6 = FM.C6; local c0 = cam6(C6.d, C6.cx, C6.cy, C6.ly)
    for i, q in ipairs(FM.Q6) do
      local o = q.o   -- Change the shared layout if either side of the cut needs a new position.
      local y = q.h + math.sin(t * q.w + q.ph) * q.a; local f = W6(o, q.e, y)
      FM.put(q.id, f, V(c0.X, 0, c0.Z) + P6 * (q.o * 0.6), "idle", (i == 2) and "bored" or "neutral", t * 0.6 + i, { act = q.act })
      fakeShadow("s6_" .. i, W6(o, q.e, 0.07), 1.25 * (1 - 0.18 * y), 0.2 + 0.1 * y)
    end
  end
end

-- Move the bus stop and its lamp and bench out of this shot.
function FM.hide6(on)
  local S = F:FindFirstChild("Street"); if not S then return end
  if not FM.H6 or not FM.H6[1] or not FM.H6[1].Parent then FM.H6 = {}
    local bs = S:FindFirstChild("BusStop"); if bs then for _, p in ipairs(bs:GetChildren()) do if p:IsA("BasePart") then table.insert(FM.H6, p) end end end
    local P = S:FindFirstChild("Props"); if P then for _, m in ipairs(P:GetChildren()) do
      if m:IsA("Model") then local cf, sz = m:GetBoundingBox(); if math.abs(cf.Position.X - 6.4) < 3 and cf.Position.Z > -40 and cf.Position.Z < -26 then table.insert(FM.H6, m) end end end end
  end
  for _, o in ipairs(FM.H6) do
    if o:GetAttribute("p0") == nil then o:SetAttribute("p0", o:IsA("Model") and o:GetPivot() or o.CFrame) end
    local c = o:GetAttribute("p0") + (on and Vector3.new(0, -80, 0) or Vector3.zero)
    if o:IsA("Model") then o:PivotTo(c) else o.CFrame = c end
  end
  return #FM.H6
end
-- Set the daytime sun on every frame after all shot overrides are in place.
for i, sh in pairs(SH) do
  if sh.loc == "day" then local st = sh.stage
    sh.stage = function(u, t) local Lg = game:GetService("Lighting")
      if i == 6 then Lg.GeographicLatitude = FM.sun6lat or 13; Lg.ClockTime = FM.sun6t or 12.0 else Lg.GeographicLatitude = 30; Lg.ClockTime = 12.9 end
      -- Clear the shelter so its roof and glass stay out of the shot.
      FM.hide6(i == 6)
      st(u, t) end
  end
end

-- Move other sets into storage so they cannot appear behind the actors.
local SETS = { day = { Street = true, Clouds = true }, dusk = { Street = true }, golden = { Clouds = true }, night = { Room = true }, nightout = { Room = true }, high = { Mini = true, MiniFields = true }, space = { Space = true } }
function FM.showSets(loc)
  local hid = game.ServerStorage:FindFirstChild("FilmHidden") or Instance.new("Folder", game.ServerStorage); hid.Name = "FilmHidden"
  for _, n in ipairs({ "Street", "Clouds", "Room", "Mini", "MiniFields", "Space" }) do
    local want = (loc == "all") or SETS[loc][n]; local a, b = F:FindFirstChild(n), hid:FindFirstChild(n)
    if want and b and not a then b.Parent = F elseif not want and a then a.Parent = hid end
  end
end
-- Start most lines 0.05 seconds before the first word.
function FM.shotStart(i) if i == 1 then return 0 end if SH[i].start then return SH[i].start() end return FM.L[i].s - 0.05 end
-- Stage time t. Return camera coordinates, shot data, anchors and a location flag.
function FM.frame(t)
  local L = FM.L; local i = 1
  for k = 1, #L do if t >= FM.shotStart(k) then i = k end end
  local s0 = FM.shotStart(i); local s1 = (i < #L) and FM.shotStart(i + 1) or (L[i].e + 0.75)
  local u = math.clamp((t - s0) / (s1 - s0), 0, 1)
  local shot = SH[i]
  FM.used, FM.ropeUsed, FM.propUsed, FM.anchors, FM.fillPos, FM.fillB, FM.fillR = {}, {}, {}, {}, nil, nil, nil
  local loc = (type(shot.loc) == "function") and shot.loc(t) or shot.loc
  local changed = (FM.lastLoc ~= loc); FM.lastLoc = loc
  FM.showSets(loc); lightPreset(loc)
  local fl = F:FindFirstChild("Clouds") and F.Clouds:FindFirstChild("CloudFloor")
  if fl then fl.CFrame = (loc == "golden" and not (i == 20 and t >= t20b())) and CFrame.new(0, FM.SKY - 14, 50) or CFrame.new(0, -2000, 0) end
  shot.stage(u, t)
  FM.hideUnused()
  local pos, look, fov = shot.cam(u, t)
  local fill = F:FindFirstChild("Fill") or part(F, "Fill", V(0.2, 0.2, 0.2), CFrame.new(), C(0, 0, 0), nil, { Transparency = 1, CanCollide = false, CastShadow = false })
  local fl2 = fill:FindFirstChildOfClass("PointLight") or Instance.new("PointLight", fill)
  fl2.Shadows = false; fl2.Range = FM.fillR or 22; fl2.Color = (loc == "night") and C(255, 205, 150) or C(255, 225, 190)
  fl2.Brightness = FM.fillB or ((loc == "night") and 1.0 or 0)
  fill.CFrame = CFrame.new(FM.fillPos or (pos + (look - pos).Unit * 3))
  local an = {}
  for n, p in pairs(FM.anchors) do table.insert(an, string.format("%s:%.3f:%.3f:%.3f", n, p.X, p.Y, p.Z)) end
  return string.format("%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.2f,%d,%.3f|%s|%s", pos.X, pos.Y, pos.Z, look.X, look.Y, look.Z, fov, i, u, table.concat(an, ";"), changed and "1" or "0")
end

return "film scene loaded (p2)"
