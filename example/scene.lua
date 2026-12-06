-- Build the street, bedroom, clouds and cast for the floating-town story.
-- This is the first part of the production scene. The shot list follows in shots.lua.
-- Read the example guide for the saved place, model library and timing inputs.

local FM = _G.FM or {}
_G.FM = FM
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local LIB = game.ServerStorage.Lib
FM.L = FM.L or {}   -- Python fills each line's start and end from words.json.

local F = workspace:FindFirstChild("Film") or Instance.new("Folder", workspace); F.Name = "Film"
if workspace:FindFirstChild("Baseplate") then workspace.Baseplate.Parent = game.ServerStorage end
if workspace:FindFirstChild("Smoke") then workspace.Smoke.Parent = game.ServerStorage end

local function C(r, g, b) return Color3.fromRGB(r, g, b) end
local function part(parent, name, size, cf, color, mat, props)
  local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = cf
  p.Color = color or C(200, 200, 200); p.Material = mat or Enum.Material.SmoothPlastic
  p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
  for k, v in pairs(props or {}) do p[k] = v end
  p.Parent = parent; return p
end
local function clone(name, parent, pos, yaw, scale)
  local m = LIB[name]:Clone()
  if scale then m:ScaleTo(scale) end
  local cf, sz = m:GetBoundingBox(); local rel = cf:ToObjectSpace(m:GetPivot())
  m:PivotTo(CFrame.new(pos.X, pos.Y + sz.Y / 2, pos.Z) * CFrame.Angles(0, math.rad(yaw or 0), 0) * rel)
  m.Parent = parent; return m
end
local function sign(p, face, text, fg, bg, font)
  local g = Instance.new("SurfaceGui"); g.Face = face; g.LightInfluence = 0; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 50; g.Parent = p
  local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = bg or C(30, 40, 90); t.BackgroundTransparency = bg and 0 or 1
  t.Text = text; t.TextScaled = true; t.Font = font or Enum.Font.GothamBlack; t.TextColor3 = fg or C(255, 220, 60); t.Parent = g
  local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0.04, 0); pad.PaddingRight = UDim.new(0.04, 0); pad.PaddingTop = UDim.new(0.08, 0); pad.PaddingBottom = UDim.new(0.08, 0); pad.Parent = t
  return g
end

-- Main street and town square.
function FM.buildStreet()
  local S = F:FindFirstChild("Street"); if S then S:Destroy() end
  S = Instance.new("Folder", F); S.Name = "Street"
  local B = Instance.new("Folder", S); B.Name = "Buildings"
  part(S, "Ground", Vector3.new(2048, 1, 2048), CFrame.new(0, -0.5, 0), C(96, 140, 72), Enum.Material.Grass)
  part(S, "Road", Vector3.new(20, 0.2, 400), CFrame.new(-6, -0.08, -60), C(58, 60, 66), Enum.Material.Asphalt)
  for z = -250, 60, 14 do part(S, "Dash", Vector3.new(0.5, 0.2, 6), CFrame.new(-6, -0.06, z), C(235, 200, 70)) end
  part(S, "WalkE", Vector3.new(10, 0.2, 330), CFrame.new(9, -0.06, -95), C(196, 190, 178), Enum.Material.Concrete)
  part(S, "WalkW", Vector3.new(10, 0.2, 330), CFrame.new(-21, -0.06, -95), C(196, 190, 178), Enum.Material.Concrete)
  part(S, "Lot", Vector3.new(46, 0.2, 70), CFrame.new(-49, -0.07, -10), C(150, 150, 150), Enum.Material.Asphalt)
  part(S, "Plaza", Vector3.new(90, 0.2, 40), CFrame.new(-10, -0.04, 52), C(176, 120, 96), Enum.Material.Brick)
  part(S, "PlazaRing", Vector3.new(0.2, 18, 18), CFrame.new(-6, -0.03, 52) * CFrame.Angles(0, 0, math.rad(90)), C(205, 170, 120), Enum.Material.Slate, {Shape = Enum.PartType.Cylinder})
  -- Curbs, leaves and drains break up the road surface.
  for _, x in ipairs({ 4.1, -16.1 }) do part(S, "Curb", Vector3.new(0.5, 0.3, 330), CFrame.new(x, 0, -95), C(168, 164, 156), Enum.Material.Concrete) end
  for z = -250, 60, 8 do part(S, "Joint", Vector3.new(9.4, 0.02, 0.1), CFrame.new(9.1, 0.045, z), C(150, 145, 136)) end
  local lr = Random.new(5); local leafC = { C(214, 120, 40), C(230, 170, 50), C(180, 80, 40), C(150, 140, 60) }
  for i = 1, 260 do
    local z = lr:NextNumber(-112, 40); local x = (lr:NextNumber() < 0.6) and lr:NextNumber(0.5, 4.2) or lr:NextNumber(4.5, 13)
    part(S, "Leaf", Vector3.new(0.34, 0.03, 0.22), CFrame.new(x, (x > 3.8) and 0.07 or 0.05, z) * CFrame.Angles(lr:NextNumber(-0.2, 0.2), lr:NextNumber(0, 6), lr:NextNumber(-0.2, 0.2)), leafC[lr:NextInteger(1, 4)], nil, { CanCollide = false, CastShadow = false })
  end
  for _, z in ipairs({ -41, -13, 16 }) do part(S, "Drain", Vector3.new(1.0, 0.03, 2.2), CFrame.new(3.2, 0.035, z), C(40, 40, 44), Enum.Material.DiamondPlate) end
  for gx = -2, 2 do for gz = -2, 2 do if gx ~= 0 or gz ~= 0 then part(S, "Ground", Vector3.new(2048, 1, 2048), CFrame.new(gx * 2048, -0.6, gz * 2048), C(108, 140, 72), Enum.Material.Grass) end end end
  -- Fields and roads continue beyond the town.
  local fr = Random.new(21); local fieldC = { C(120, 150, 70), C(170, 165, 80), C(96, 130, 62), C(196, 176, 96), C(140, 120, 80), C(84, 118, 66) }
  for gx = -8, 8 do for gz = -8, 8 do
    local x, z = gx * 118 + 4, gz * 118 - 50
    if not (math.abs(x) < 215 and z > -300 and z < 250) then part(S, "Field", Vector3.new(112, 0.2, 112), CFrame.new(x, 0, z), fieldC[fr:NextInteger(1, 6)], Enum.Material.Grass) end
  end end
  part(S, "RoadS", Vector3.new(20, 0.3, 760), CFrame.new(-6, -0.02, -640), C(58, 60, 66), Enum.Material.Asphalt)
  for _, z in ipairs({ -272, 262 }) do part(S, "RoadX", Vector3.new(2040, 0.3, 16), CFrame.new(0, 0.02, z), C(70, 72, 78), Enum.Material.Asphalt) end
  -- Buildings.
  clone("Shops", B, Vector3.new(45, 0, 0), 0)
  clone("Shops", B, Vector3.new(45, 0, -127), 0)
  clone("Shops", B, Vector3.new(-105, 0, -110), 180)
  clone("Shops", B, Vector3.new(-105, 0, 60), 180)
  clone("TownHall", B, Vector3.new(0, 0, 120), 0)
  local th = part(B, "HallSign", Vector3.new(22, 3.2, 0.4), CFrame.new(14, 21, 70.6), C(240, 232, 210))
  sign(th, Enum.NormalId.Front, "TOWN HALL", C(60, 40, 30), C(240, 232, 210), Enum.Font.Merriweather)
  -- Streetlights and benches.
  FM.lamps = {}
  local P = Instance.new("Folder", S); P.Name = "Props"
  for i, z in ipairs({ -60, -30, 0, 30 }) do
    local m = clone("LampBench", P, Vector3.new(6.5, 0, z), 90)
    local top
    for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") and (not top or d.Position.Y > top.Position.Y) then top = d end end
    FM.lamps[i] = top.Position
    if i == 3 then  -- Move the bench into storage so the gap beneath the actor stays visible.
      local arch = game.ServerStorage:FindFirstChild("Archive") or Instance.new("Folder", game.ServerStorage); arch.Name = "Archive"
      for _, d in ipairs(m:GetDescendants()) do
        if d:IsA("BasePart") then local dx = Vector2.new(d.Position.X - top.Position.X, d.Position.Z - top.Position.Z).Magnitude
          if dx > 1.6 and d.Position.Y < 5 then d.Parent = arch end end
      end
    end
    clone("LampBench", P, Vector3.new(-18.5, 0, z + 15), -90)
  end
  -- Used car lot.
  local lot = Instance.new("Folder", S); lot.Name = "Dobbs"
  local carCols = { C(200, 40, 40), C(40, 90, 180), C(230, 230, 230), C(240, 190, 40), C(60, 150, 90), C(30, 30, 35) }
  for i = 1, 6 do
    local row = (i - 1) % 3; local col = math.floor((i - 1) / 3)
    local m = clone("Car", lot, Vector3.new(-36 - col * 22, 0, -34 + row * 12), 90)
    for _, d in ipairs(m:GetDescendants()) do if d.Name == "Color" then d.UsePartColor = true; d.Color = carCols[i] end end
    local tag = part(lot, "Price" .. i, Vector3.new(3, 1.4, 0.1), m:GetPivot() * CFrame.new(0, 3.4, 0) , C(255, 255, 255))
    tag.CFrame = CFrame.new(m:GetBoundingBox().Position + Vector3.new(4.6, 1.2, 0)) * CFrame.Angles(0, math.rad(90), 0)
    sign(tag, Enum.NormalId.Front, "$" .. (999 + i * 1000), C(200, 30, 30), C(255, 255, 255))
  end
  for _, x in ipairs({ -32, -66 }) do part(lot, "Pole", Vector3.new(0.8, 18, 0.8), CFrame.new(x, 9, 22), C(230, 230, 235), Enum.Material.Metal) end
  local sg = part(lot, "DobbsSign", Vector3.new(36, 7, 0.6), CFrame.new(-49, 17, 22) * CFrame.Angles(0, math.pi, 0), C(30, 50, 140))
  sign(sg, Enum.NormalId.Front, "DOBBS USED CARS", C(255, 215, 40), C(25, 45, 140))
  sign(sg, Enum.NormalId.Back, "DOBBS USED CARS", C(255, 215, 40), C(25, 45, 140))
  -- Pennants around the lot.
  for i = 0, 11 do
    local f = part(lot, "Flag", Vector3.new(0.1, 1.2, 1.2), CFrame.new(-26.5, 10 - math.abs(i - 5.5) * 0.25, -38 + i * 5) * CFrame.Angles(0, 0, 0) * CFrame.Angles(math.rad(45), 0, 0), (i % 2 == 0) and C(220, 40, 40) or C(250, 210, 40))
  end
  part(lot, "FlagLine", Vector3.new(0.1, 0.1, 60), CFrame.new(-26.5, 10.6, -10.5), C(40, 40, 40))
  -- Six stakes hold the car dealer down.
  FM.stakes = {}
  for i = 1, 6 do
    local a = math.rad(i * 60); local pos = Vector3.new(-40 + math.cos(a) * 5, 0.5, 8 + math.sin(a) * 5)
    part(lot, "Stake" .. i, Vector3.new(0.6, 1, 0.6), CFrame.new(pos), C(120, 90, 60), Enum.Material.Wood)
    FM.stakes[i] = pos + Vector3.new(0, 0.5, 0)
  end
  -- Bus stop.
  local bs = Instance.new("Folder", S); bs.Name = "BusStop"
  part(bs, "Roof", Vector3.new(4, 0.3, 9), CFrame.new(5.5, 8, -40), C(40, 110, 70))
  part(bs, "Back", Vector3.new(0.3, 7, 9), CFrame.new(7.4, 4, -40), C(180, 220, 230), Enum.Material.Glass, { Transparency = 0.4 })
  local bsign = part(bs, "Sign", Vector3.new(0.3, 2, 2), CFrame.new(4, 9.4, -44.5), C(40, 110, 70))
  sign(bsign, Enum.NormalId.Left, "BUS", C(255, 255, 255), C(40, 110, 70)); sign(bsign, Enum.NormalId.Right, "BUS", C(255, 255, 255), C(40, 110, 70))
  -- Parked cars.
  local c1 = clone("Car", P, Vector3.new(-1, 0, -75), 0); for _, d in ipairs(c1:GetDescendants()) do if d.Name == "Color" then d.UsePartColor = true; d.Color = C(90, 140, 200) end end
  local c2 = clone("Car", P, Vector3.new(-12, 0, 24), 180); for _, d in ipairs(c2:GetDescendants()) do if d.Name == "Color" then d.UsePartColor = true; d.Color = C(190, 70, 60) end end
  -- Square decorations and the birthday balloons for line 10.
  local bd = Instance.new("Folder", S); bd.Name = "Birthday"
  for i = 0, 15 do
    part(bd, "Bunting", Vector3.new(1.2, 1.2, 0.1), CFrame.new(-40 + i * 4, 16 - math.abs(i - 7.5) * 0.3, 70) * CFrame.Angles(0, 0, math.rad(45)), ({ C(230, 70, 70), C(250, 200, 50), C(70, 150, 230), C(90, 190, 110) })[i % 4 + 1])
  end
  FM.balloonBase = Vector3.new(-18, 0, 58)
  for i, col in ipairs({ C(230, 60, 80), C(250, 200, 40), C(70, 160, 240) }) do
    local b = part(bd, "Balloon" .. i, Vector3.new(2.6, 3, 2.6), CFrame.new(-18 + (i - 2) * 2.4, 11 + (i % 2) * 1.2, 58), col, Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball })
    part(bd, "String" .. i, Vector3.new(0.08, 10, 0.08), CFrame.new(-18 + (i - 2) * 1.2, 5, 58), C(240, 240, 240))
  end
  local tw = part(bd, "Twelve", Vector3.new(5, 4, 0.4), CFrame.new(-18, 15.5, 58), C(255, 255, 255), Enum.Material.SmoothPlastic, { Transparency = 1 })
  local g = sign(tw, Enum.NormalId.Back, "12", C(255, 90, 140)); g.Parent.Transparency = 1
  local g2 = sign(tw, Enum.NormalId.Front, "12", C(255, 90, 140))
  -- Rooftop anchor for the mayor's rope.
  local ry, px, pz = 0, 0, 100
  local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = { B }
  for x = -6, 6 do for z = 74, 130, 2 do local r0 = workspace:Raycast(Vector3.new(x, 200, z), Vector3.new(0, -190, 0), rp); if r0 and r0.Position.Y > ry + 0.3 and r0.Position.Y < 120 then ry = r0.Position.Y; px = x; pz = z end end end
  part(B, "FlagPole", Vector3.new(0.6, 12, 0.6), CFrame.new(px, ry + 5.5, pz), C(235, 235, 240), Enum.Material.Metal)
  part(B, "PoleBall", Vector3.new(1.4, 1.4, 1.4), CFrame.new(px, ry + 12, pz), C(240, 200, 60), Enum.Material.Metal, { Shape = Enum.PartType.Ball })
  part(B, "FlagCloth", Vector3.new(5, 3, 0.15), CFrame.new(px + 2.8, ry + 9.6, pz) * CFrame.Angles(0, math.rad(12), 0), C(200, 50, 50), Enum.Material.Fabric)
  part(B, "PoleKnot", Vector3.new(0.5, 1.1, 1.1), CFrame.new(px, ry + 6.5, pz) * CFrame.Angles(0, 0, math.rad(90)), C(225, 205, 160), Enum.Material.Fabric, { Shape = Enum.PartType.Cylinder })
  FM.hallRoof = Vector3.new(px, ry + 6.5, pz)
  -- Tie the rope at the base of the lamp.
  for _, z in ipairs({ -4.48, 25.52 }) do part(S, "Knot", Vector3.new(0.45, 1.9, 1.9), CFrame.new(6.33, 0.55, z) * CFrame.Angles(0, 0, math.rad(90)), C(225, 205, 160), Enum.Material.Fabric, { Shape = Enum.PartType.Cylinder, CanCollide = false }) end
  -- The doorway for lines 21 and 22 belongs to the second row of shops.
  FM.home = Vector3.new(9, 0, -100)
  local h = FM.home; local Hm = Instance.new("Folder", S); Hm.Name = "Home"
  local function hp(n, sz, x, y, z, col, mat, pr) return part(Hm, n, sz, CFrame.new(h + Vector3.new(x, y, z)), col, mat, pr) end
  hp("Facade", Vector3.new(0.6, 13, 24), 8.7, 6.5, 0.5, C(232, 214, 178), Enum.Material.WoodPlanks)
  hp("DoorFrame", Vector3.new(0.3, 8.6, 5), 8.35, 4.3, 0.6, C(250, 245, 235)); hp("Door", Vector3.new(0.3, 8, 4), 8.2, 4, 0.6, C(60, 120, 110), Enum.Material.Wood)
  hp("Knob", Vector3.new(0.4, 0.4, 0.4), 8.0, 3.8, 2.0, C(240, 200, 70), Enum.Material.Metal, { Shape = Enum.PartType.Ball })
  hp("DoorLite", Vector3.new(0.1, 1.6, 2.2), 8.02, 6.4, 0.6, C(170, 108, 48), Enum.Material.Neon)
  for _, z in ipairs({ -6.2, 7.4 }) do
    hp("WinF", Vector3.new(0.3, 5.4, 5), 8.35, 5.4, z, C(250, 245, 235)); hp("Win", Vector3.new(0.2, 4.6, 4.2), 8.25, 5.4, z, C(170, 104, 42), Enum.Material.Neon)
    hp("MulV", Vector3.new(0.12, 4.6, 0.25), 8.1, 5.4, z, C(250, 245, 235)); hp("MulH", Vector3.new(0.12, 0.25, 4.2), 8.1, 5.4, z, C(250, 245, 235))
    hp("FlowerBox", Vector3.new(0.9, 0.8, 5), 7.9, 2.4, z, C(130, 80, 50), Enum.Material.Wood)
    for k = -2, 2 do hp("Flower", Vector3.new(0.7, 0.7, 0.7), 7.8, 3.0, z + k * 0.95, (k % 2 == 0) and C(230, 80, 110) or C(250, 200, 70), nil, { Shape = Enum.PartType.Ball }) end
    local wl = hp("WinGlow", Vector3.new(0.2, 0.2, 0.2), 5.5, 4, z, C(0, 0, 0), nil, { Transparency = 1, CanCollide = false }); local pl = Instance.new("PointLight", wl); pl.Color = C(255, 190, 110); pl.Range = 16; pl.Brightness = 0.6
  end
  hp("Roof", Vector3.new(4.5, 0.5, 25), 7.6, 13, 0.5, C(140, 60, 50), Enum.Material.WoodPlanks).CFrame = CFrame.new(h + Vector3.new(7.4, 12.6, 0.5)) * CFrame.Angles(0, 0, math.rad(18))
  hp("Step", Vector3.new(2.4, 0.4, 6), 7.0, 0.2, 0.6, C(170, 165, 155), Enum.Material.Concrete); hp("Mat", Vector3.new(1.4, 0.1, 3.2), 5.2, 0.1, 0.6, C(150, 90, 60), Enum.Material.Fabric)
  hp("MbPost", Vector3.new(0.5, 3.0, 0.5), 2.2, 1.5, -3.3, C(120, 85, 55), Enum.Material.Wood)
  local mb = hp("Mailbox", Vector3.new(1.5, 1.7, 2.9), 2.2, 3.7, -3.3, C(50, 90, 160)); sign(mb, Enum.NormalId.Left, "SAM & DAD", C(255, 235, 150), C(50, 90, 160))
  hp("MbTop", Vector3.new(2.9, 1.5, 1.5), 2.2, 4.5, -3.3, C(50, 90, 160), nil, { Shape = Enum.PartType.Cylinder }).CFrame = CFrame.new(h + Vector3.new(2.2, 4.5, -3.3)) * CFrame.Angles(0, math.rad(90), 0)
  hp("MbFlag", Vector3.new(0.12, 1.4, 0.3), 1.4, 5.0, -2.1, C(220, 50, 50))
  return "street ok"
end

-- The bedroom at night.
local function skyPanel(p, kps)  -- Draw a smooth sky gradient from bottom to top.
  p.CastShadow = false
  local g = Instance.new("SurfaceGui", p); g.Face = Enum.NormalId.Front; g.LightInfluence = 0; g.Brightness = 1; g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize; g.CanvasSize = Vector2.new(64, 1024); g.MaxDistance = 5000
  local f = Instance.new("Frame", g); f.Size = UDim2.fromScale(1, 1); f.BorderSizePixel = 0; f.BackgroundColor3 = C(255, 255, 255)
  local gr = Instance.new("UIGradient", f); gr.Rotation = -90
  local ks = {}; for _, k in ipairs(kps) do table.insert(ks, ColorSequenceKeypoint.new(k[1], k[2])) end
  gr.Color = ColorSequence.new(ks); return p
end
FM.ROOM = Vector3.new(400, 0, 0)
function FM.buildRoom()
  local R = F:FindFirstChild("Room"); if R then R:Destroy() end
  R = Instance.new("Folder", F); R.Name = "Room"
  local o = FM.ROOM
  local function at(x, y, z) return CFrame.new(o + Vector3.new(x, y, z)) end
  part(R, "Floor", Vector3.new(26, 1, 22), at(0, -0.5, 0), C(150, 100, 65), Enum.Material.WoodPlanks)
  part(R, "Apron", Vector3.new(60, 1, 30), at(0, -0.6, -24), C(60, 45, 35), Enum.Material.WoodPlanks)
  local wallC = C(74, 116, 186)
  -- Leave an opening in the back wall for the window.
  part(R, "BackL", Vector3.new(16, 16, 1), at(-5, 8, 11), wallC, Enum.Material.Plaster)
  part(R, "BackR", Vector3.new(4, 16, 1), at(11, 8, 11), wallC, Enum.Material.Plaster)
  part(R, "BackBot", Vector3.new(6, 5, 1), at(6, 2.5, 11), wallC, Enum.Material.Plaster)
  part(R, "BackTop", Vector3.new(6, 4, 1), at(6, 14, 11), wallC, Enum.Material.Plaster)
  part(R, "Sill", Vector3.new(7, 0.4, 1.8), at(6, 5.1, 10.6), C(235, 230, 220))
  part(R, "WinFrameL", Vector3.new(0.4, 7, 1.2), at(3, 8.5, 11), C(235, 230, 220)); part(R, "WinFrameR", Vector3.new(0.4, 7, 1.2), at(9, 8.5, 11), C(235, 230, 220))
  part(R, "WinFrameT", Vector3.new(6.4, 0.4, 1.2), at(6, 12, 11), C(235, 230, 220))
  -- Open window frame.
  part(R, "Sash", Vector3.new(3, 6.8, 0.2), at(9.2, 8.5, 9.7) * CFrame.Angles(0, math.rad(-60), 0), C(200, 220, 240), Enum.Material.Glass, { Transparency = 0.5 })
  part(R, "Curtain", Vector3.new(2, 8, 0.3), at(1.6, 8.5, 10.3), C(220, 180, 90), Enum.Material.Fabric)
  -- Night sky, stars and moon outside the window.
  skyPanel(part(R, "Night", Vector3.new(120, 60, 1), at(0, 20, 40), C(20, 36, 92)), { { 0, C(62, 88, 160) }, { 0.4, C(34, 54, 126) }, { 1, C(14, 22, 72) } })
  local rnd = Random.new(7)
  for i = 1, 60 do part(R, "Star", Vector3.new(0.25, 0.25, 0.25), at(rnd:NextNumber(-30, 30), rnd:NextNumber(4, 45), 39), C(255, 250, 220), Enum.Material.Neon) end
  part(R, "Moon", Vector3.new(3, 3, 3), at(14, 30, 39), C(255, 245, 200), Enum.Material.Neon, { Shape = Enum.PartType.Ball })
  part(R, "WallL", Vector3.new(1, 16, 22), at(-13, 8, 0), wallC, Enum.Material.Plaster)
  part(R, "WallR", Vector3.new(1, 16, 22), at(13, 8, 0), wallC, Enum.Material.Plaster)
  part(R, "Ceiling", Vector3.new(26, 1, 22), at(0, 16.5, 0), C(80, 100, 140))
  -- Bed.
  part(R, "BedFrame", Vector3.new(5, 1.6, 9), at(-4, 0.8, 4.5), C(130, 85, 50), Enum.Material.Wood)
  part(R, "Headboard", Vector3.new(5, 4.5, 0.6), at(-4, 2.25, 9.3), C(120, 75, 45), Enum.Material.Wood)
  part(R, "Mattress", Vector3.new(4.6, 0.8, 8.4), at(-4, 2.0, 4.6), C(240, 240, 235), Enum.Material.Fabric)
  part(R, "Pillow", Vector3.new(3.4, 0.9, 2.4), at(-4, 2.95, 7.6) * CFrame.Angles(math.rad(-34), 0, 0), C(250, 250, 250), Enum.Material.Fabric)
  part(R, "Blanket", Vector3.new(4.9, 0.9, 5.4), at(-4, 2.85, 2.9), C(70, 120, 200), Enum.Material.Fabric)
  FM.bedTop = o + Vector3.new(-4, 3.2, 3)
  -- The lamp on the nightstand provides the main light.
  part(R, "Nightstand", Vector3.new(3, 3, 3), at(-8.3, 1.5, 7.9), C(120, 80, 50), Enum.Material.Wood)
  part(R, "LampBase", Vector3.new(0.6, 1.6, 0.6), at(-8.3, 3.8, 7.9), C(60, 50, 40))
  local shade = part(R, "Shade", Vector3.new(1.8, 1.4, 1.8), at(-8.3, 5, 7.9), C(255, 200, 120), Enum.Material.Neon)
  local pl = Instance.new("PointLight", shade); pl.Color = C(255, 170, 90); pl.Range = 15; pl.Brightness = 1.3; pl.Shadows = false
  -- Wall art and rug.
  part(R, "Rug", Vector3.new(10, 0.1, 6), at(3, 0.02, -2), C(170, 60, 60), Enum.Material.Fabric)
  local poster = part(R, "Poster", Vector3.new(4, 5, 0.1), at(-6, 10, 10.45), C(240, 220, 120))
  sign(poster, Enum.NormalId.Front, "ROCKET", C(200, 60, 40), C(250, 230, 160))
  -- Invisible panel at the window.
  part(R, "WinBlock", Vector3.new(6, 7, 0.2), at(6, 8.5, 11), C(0, 0, 0), nil, { Transparency = 1, CanCollide = false })
  part(R, "WallF", Vector3.new(26, 17, 1), at(0, 8, -12.5), C(74, 116, 186), Enum.Material.Plaster); part(R, "BedRug", Vector3.new(6.5, 0.08, 8), at(2.0, 0.03, 4.0), C(196, 84, 70), Enum.Material.Fabric); part(R, "BedRugIn", Vector3.new(5.3, 0.1, 6.8), at(2.0, 0.03, 4.0), C(232, 196, 140), Enum.Material.Fabric)
  -- Exterior for the second half of line 9.
  FM.HOUSE = Vector3.new(400, 0, 300); local ho = FM.HOUSE
  local function hp(n, sz, x, y, z, col, mat, pr) return part(R, n, sz, CFrame.new(ho + Vector3.new(x, y, z)), col, mat, pr) end
  hp("HGround", Vector3.new(160, 1, 90), 0, -0.5, 0, C(40, 62, 48), Enum.Material.Grass)
  hp("HBody", Vector3.new(22, 13, 14), 0, 6.5, 0, C(150, 128, 118), Enum.Material.WoodPlanks)
  for _, sx in ipairs({ -1, 1 }) do local r = hp("HRoof", Vector3.new(15.5, 0.8, 16.5), sx * 5.9, 16.2, 0, C(96, 62, 62), Enum.Material.Slate); r.CFrame = CFrame.new(ho + Vector3.new(sx * 5.9, 16.2, 0)) * CFrame.Angles(0, 0, math.rad(-sx * 30)) end
  for k = 0, 6 do hp("HGable", Vector3.new(22 - k * 3.3, 1, 13.8), 0, 13.4 + k * 0.95, 0, C(150, 128, 118), Enum.Material.WoodPlanks) end
  hp("HChim", Vector3.new(2.2, 7, 2.2), -6, 19, 2, C(140, 80, 70), Enum.Material.Brick)
  hp("HWinF", Vector3.new(6, 6.4, 0.4), 3, 7.6, -7.1, C(240, 235, 225)); hp("HWin", Vector3.new(5, 5.4, 0.3), 3, 7.6, -7.25, C(180, 105, 40), Enum.Material.Neon)
  hp("HWinV", Vector3.new(0.3, 5.4, 0.3), 3, 7.6, -7.4, C(240, 235, 225)); hp("HDoor", Vector3.new(3.6, 7, 0.4), -6, 3.5, -7.1, C(60, 120, 110), Enum.Material.Wood)
  local wl = hp("HGlow", Vector3.new(0.2, 0.2, 0.2), 3, 7, -10, C(0, 0, 0), nil, { Transparency = 1 }); local wpl = Instance.new("PointLight", wl); wpl.Color = C(255, 180, 90); wpl.Range = 22; wpl.Brightness = 2
  skyPanel(hp("HSky", Vector3.new(400, 260, 1), 0, 118, 70, C(14, 22, 62)), { { 0, C(58, 84, 158) }, { 0.12, C(44, 68, 142) }, { 0.35, C(24, 40, 104) }, { 0.65, C(14, 24, 74) }, { 1, C(8, 13, 46) } })
  local hr = Random.new(3); for i = 1, 130 do local z = hr:NextNumber(0.35, 0.9); hp("HStar", Vector3.new(z, z, z), hr:NextNumber(-90, 90), hr:NextNumber(14, 150), 68, C(255, 250, 225), Enum.Material.Neon) end
  hp("HMoon", Vector3.new(26, 26, 26), 18, 66, 62, C(255, 244, 205), Enum.Material.Neon, { Shape = Enum.PartType.Ball })
  for k = -4, 4 do if math.abs(k) > 1 then hp("HBush", Vector3.new(5, 4, 4), k * 5, 1, -9.5, C(46, 82, 56), Enum.Material.Grass, { Shape = Enum.PartType.Ball }) end end
  return "room ok"
end

-- The clouds.
FM.SKY = 900
function FM.buildClouds()
  local K = F:FindFirstChild("Clouds"); if K then K:Destroy() end
  K = Instance.new("Folder", F); K.Name = "Clouds"
  local rnd = Random.new(11)
  local function puff(pos, s)
    local m = LIB.Cloud:Clone(); m:ScaleTo(s)
    for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Color = C(255, 252, 245); d.Material = Enum.Material.SmoothPlastic; d.CastShadow = false end end
    m:PivotTo(CFrame.new(pos) * CFrame.Angles(0, rnd:NextNumber(0, 6.28), 0)); m.Parent = K
  end
  -- The actors stand near height 900. The cloud tops sit near 895.
  for i = 1, 90 do
    local a = rnd:NextNumber(0, 6.28); local r = 30 + math.sqrt(rnd:NextNumber()) * 420
    local sc = rnd:NextNumber(1.2, 2.6)
    puff(Vector3.new(math.cos(a) * r, FM.SKY - 6 - 8 * sc + rnd:NextNumber(-6, 0), 50 + math.sin(a) * r), sc)
  end
  for i = 1, 14 do  -- Small clouds close to the actors.
    local a = rnd:NextNumber(0, 6.28); local r = rnd:NextNumber(4, 30)
    puff(Vector3.new(math.cos(a) * r, FM.SKY - 7 - 4, 50 + math.sin(a) * r), 0.5 + rnd:NextNumber() * 0.4)
  end
  part(K, "CloudFloor", Vector3.new(1400, 2, 1400), CFrame.new(0, FM.SKY - 14, 50), C(250, 244, 232), Enum.Material.SmoothPlastic, { CastShadow = false })
  return "clouds ok"
end

-- A miniature town for line 14 and a separate sky above the clouds.
function FM.buildMini()
  FM.MINI = Vector3.new(6000, 0, 0); FM.SPACE = Vector3.new(-4000, 0, 0)
  local old = F:FindFirstChild("Mini"); if old then old:Destroy() end
  local m = Instance.new("Model"); m.Name = "Mini"
  for _, c in ipairs(F.Street:GetChildren()) do
    if c.Name ~= "Ground" and c.Name ~= "Field" and c.Name ~= "Leaf" and c.Name ~= "Joint" and c.Name ~= "RoadX" and c.Name ~= "RoadS" then c:Clone().Parent = m end
  end
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("Light") or d:IsA("SurfaceGui") then d:Destroy() end end
  m.WorldPivot = CFrame.new(); m:ScaleTo(0.1); m:PivotTo(CFrame.new(FM.MINI)); m.Parent = F
  task.wait()
  local of = F:FindFirstChild("MiniFields"); if of then of:Destroy() end
  local MF = Instance.new("Folder"); MF.Name = "MiniFields"
  local r = Random.new(31); local fc = { C(120, 150, 70), C(170, 165, 80), C(96, 130, 62), C(196, 176, 96), C(140, 120, 80), C(84, 118, 66), C(110, 140, 66) }
  for gx = -22, 22 do for gz = -22, 22 do
    local near = math.abs(gx) <= 0 and math.abs(gz) <= 0
    part(MF, "F", Vector3.new(128, 1, 128), CFrame.new(FM.MINI + Vector3.new(gx * 130, near and -0.56 or -0.6, gz * 130)), near and C(96, 140, 72) or fc[r:NextInteger(1, 7)], Enum.Material.SmoothPlastic, { CastShadow = false })
  end end
  part(MF, "Base", Vector3.new(2048, 1, 2048), CFrame.new(FM.MINI + Vector3.new(0, -0.9, 0)), C(90, 96, 84), nil, { CastShadow = false })
  for i, ang in ipairs({ 8, 62, 118, 171, 214, 262, 309, 342 }) do
    local a = math.rad(ang); local p = FM.MINI + Vector3.new(0, 0, 0.6); local d = Vector3.new(math.cos(a), 0, math.sin(a)); local nrm = Vector3.new(-d.Z, 0, d.X)
    local function pt(j) return p + d * (j * 170 + 3) + nrm * math.sin(i * 2.1 + j * 1.3) * 9 * j end
    for j = 0, 5 do  -- Make six segments with a slight bend.
      local w = 2.2 + j * 2.4; local y = FM.MINI.Y + 0.02 + i * 0.004; local q0, q1 = pt(j), pt(j + 1)
      q0 = Vector3.new(q0.X, y, q0.Z); q1 = Vector3.new(q1.X, y, q1.Z)
      part(MF, "R", Vector3.new(w, 0.1, (q1 - q0).Magnitude + w * 0.5), CFrame.lookAt((q0 + q1) / 2, q1), C(226, 214, 184), Enum.Material.SmoothPlastic, { CastShadow = false })
    end
  end
  MF.Parent = F; task.wait()
  local os = F:FindFirstChild("Space"); if os then os:Destroy() end
  local SP = Instance.new("Folder"); SP.Name = "Space"; local so = FM.SPACE
  -- The backdrop spans 500 studs. The cloud horizon is near height 8.
  skyPanel(part(SP, "Sky", Vector3.new(700, 500, 1), CFrame.new(so + Vector3.new(0, 190, 230)), C(20, 28, 80), nil, { CastShadow = false }), { { 0, C(255, 190, 120) }, { 0.13, C(255, 186, 112) }, { 0.17, C(252, 158, 104) }, { 0.23, C(196, 112, 122) }, { 0.30, C(104, 76, 142) }, { 0.40, C(40, 46, 116) }, { 0.60, C(16, 24, 78) }, { 1, C(6, 10, 44) } })
  local sr = Random.new(8)
  for i = 1, 170 do local z = sr:NextNumber(0.4, 1.0); part(SP, "Star", Vector3.new(z, z, z), CFrame.new(so + Vector3.new(sr:NextNumber(-150, 150), sr:NextNumber(85, 300), 226)), C(255, 252, 235), Enum.Material.Neon, { CastShadow = false }) end
  for i = 1, 60 do local a = sr:NextNumber(0, 6.28); local rr = 10 + math.sqrt(sr:NextNumber()) * 150; local sc = sr:NextNumber(0.6, 1.5)
    local pm = LIB.Cloud:Clone(); pm:ScaleTo(sc); for _, d in ipairs(pm:GetDescendants()) do if d:IsA("BasePart") then d.Color = C(255, 236, 214); d.Material = Enum.Material.SmoothPlastic; d.CastShadow = false end end
    pm:PivotTo(CFrame.new(so + Vector3.new(math.cos(a) * rr, -8 - 6 * sc, math.sin(a) * rr + 30)) * CFrame.Angles(0, a, 0)); pm.Parent = SP end
  part(SP, "Floor", Vector3.new(700, 1, 500), CFrame.new(so + Vector3.new(0, -16, 60)), C(255, 226, 190), nil, { CastShadow = false })
  SP.Parent = F
  return "mini+space ok"
end

-- Lighting presets.
local function lightPreset(kind)
  if FM.curLight == kind then return end
  FM.curLight = kind
  for _, e in ipairs(Lighting:GetChildren()) do
    if e:IsA("BlurEffect") or e:IsA("DepthOfFieldEffect") or e:IsA("SunRaysEffect") then e.Enabled = false end
  end
  local atm = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", Lighting)
  local cc = Lighting:FindFirstChild("FilmCC") or Instance.new("ColorCorrectionEffect", Lighting); cc.Name = "FilmCC"
  local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect", Lighting)
  bloom.Intensity = 0.4; bloom.Size = 20; bloom.Threshold = 1.6
  if kind == "day" then
    Lighting.ClockTime = 12.9; Lighting.Brightness = 3; Lighting.Ambient = C(118, 105, 100); Lighting.OutdoorAmbient = C(150, 145, 140)
    Lighting.ColorShift_Top = C(255, 240, 215); Lighting.EnvironmentDiffuseScale = 0.6; Lighting.EnvironmentSpecularScale = 0.4; Lighting.GeographicLatitude = 30
    atm.Density = 0.28; atm.Offset = 0.1; atm.Haze = 0.6; atm.Glare = 0; atm.Color = C(200, 215, 235); atm.Decay = C(110, 125, 150)
    cc.Saturation = 0.12; cc.Contrast = 0.06; cc.Brightness = 0.0; cc.TintColor = C(255, 250, 240)
  elseif kind == "high" then
    Lighting.ClockTime = 14.2; Lighting.Brightness = 3; Lighting.Ambient = C(120, 118, 115); Lighting.OutdoorAmbient = C(160, 158, 155)
    Lighting.ColorShift_Top = C(255, 244, 225); Lighting.EnvironmentDiffuseScale = 0.6; Lighting.EnvironmentSpecularScale = 0.2
    atm.Density = 0.24; atm.Offset = 0; atm.Haze = 1.4; atm.Glare = 0; atm.Color = C(205, 222, 245); atm.Decay = C(150, 180, 220)
    cc.Saturation = 0.14; cc.Contrast = 0.06; cc.Brightness = 0; cc.TintColor = C(255, 252, 246)
  elseif kind == "space" then
    Lighting.ClockTime = 16.6; Lighting.Brightness = 2.0; Lighting.Ambient = C(176, 146, 132); Lighting.OutdoorAmbient = C(176, 146, 132)
    Lighting.ColorShift_Top = C(255, 190, 120); Lighting.EnvironmentDiffuseScale = 0.3; Lighting.EnvironmentSpecularScale = 0.2
    atm.Density = 0; atm.Offset = 0; atm.Haze = 0; atm.Glare = 0
    cc.Saturation = 0.15; cc.Contrast = 0.05; cc.Brightness = 0; cc.TintColor = C(255, 255, 255)
  elseif kind == "nightout" then
    Lighting.ClockTime = 0.3; Lighting.Brightness = 0.8; Lighting.Ambient = C(95, 100, 140); Lighting.OutdoorAmbient = C(80, 90, 140)
    Lighting.ColorShift_Top = C(0, 0, 0); Lighting.EnvironmentDiffuseScale = 0.3; Lighting.EnvironmentSpecularScale = 0.2
    atm.Density = 0; atm.Haze = 0; cc.Saturation = 0.15; cc.Contrast = 0.06; cc.Brightness = 0.02; cc.TintColor = C(245, 245, 255)
  elseif kind == "night" then
    Lighting.ClockTime = 0.3; Lighting.Brightness = 0.3; Lighting.Ambient = C(86, 84, 98); Lighting.OutdoorAmbient = C(56, 54, 60)
    Lighting.ColorShift_Top = C(0, 0, 0); Lighting.EnvironmentDiffuseScale = 0.2; Lighting.EnvironmentSpecularScale = 0.2
    atm.Density = 0.1; atm.Haze = 0; atm.Color = C(40, 50, 90); atm.Decay = C(20, 25, 50)
    cc.Saturation = 0.15; cc.Contrast = 0.1; cc.Brightness = 0.02; cc.TintColor = C(255, 245, 235)
  elseif kind == "golden" then
    Lighting.ClockTime = 17.5; Lighting.Brightness = 3; Lighting.Ambient = C(140, 110, 80); Lighting.OutdoorAmbient = C(190, 150, 110)
    Lighting.ColorShift_Top = C(255, 190, 110); Lighting.EnvironmentDiffuseScale = 0.5; Lighting.EnvironmentSpecularScale = 0.3
    atm.Density = 0.35; atm.Offset = 0.2; atm.Haze = 2.2; atm.Glare = 0.6; atm.Color = C(255, 205, 150); atm.Decay = C(230, 150, 90)
    cc.Saturation = 0.18; cc.Contrast = 0.05; cc.Brightness = 0.02; cc.TintColor = C(255, 238, 215)
  elseif kind == "dusk" then
    Lighting.ClockTime = 17.2; Lighting.Brightness = 1.9; Lighting.Ambient = C(112, 92, 80); Lighting.OutdoorAmbient = C(132, 110, 96)
    Lighting.ColorShift_Top = C(255, 185, 120); Lighting.EnvironmentDiffuseScale = 0.7
    atm.Density = 0.32; atm.Offset = 0.15; atm.Haze = 1.6; atm.Glare = 0.4; atm.Color = C(255, 190, 150); atm.Decay = C(200, 120, 100)
    cc.Saturation = 0.15; cc.Contrast = 0.06; cc.Brightness = 0; cc.TintColor = C(255, 235, 215)
  end
end
FM.lightPreset = lightPreset

-- Faces.
local function blob(g, name, x, y, w, h, color, rot)
  local f = g:FindFirstChild(name) or Instance.new("Frame"); f.Name = name; f.BorderSizePixel = 0; f.BackgroundColor3 = color or C(25, 22, 28)
  f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.fromOffset(x, y); f.Size = UDim2.fromOffset(w, h); f.Rotation = rot or 0
  if not f:FindFirstChild("UICorner") then local c = Instance.new("UICorner", f); c.CornerRadius = UDim.new(0.5, 0) end
  f.Parent = g; f.Visible = true; return f
end
local function makeFace(head)
  local card = Instance.new("Part"); card.Name = "FaceCard"; card.Size = Vector3.new(1.25, 1.25, 0.05); card.Transparency = 1
  card.CanCollide = false; card.Massless = true; card.Anchored = false; card.CFrame = head.CFrame * CFrame.new(0, 0, -0.62)
  local w = Instance.new("Weld"); w.Part0 = head; w.Part1 = card; w.C0 = CFrame.new(0, 0, -0.62); w.Parent = card; card.Parent = head
  local g = Instance.new("SurfaceGui"); g.Face = Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
  g.CanvasSize = Vector2.new(500, 500); g.LightInfluence = 0.4; g.Parent = card
  local d = head:FindFirstChildOfClass("Decal"); if d then d.Transparency = 1 end
  return g
end
-- Draw the named expression on the head.
function FM.setFace(ch, kind, open)
  local g = ch.Head.FaceCard.SurfaceGui
  local key = kind .. (open and "+o" or "")
  if g:GetAttribute("k") == key then return end
  g:SetAttribute("k", key)
  for _, c in ipairs(g:GetChildren()) do if c:IsA("Frame") then c.Visible = false end end
  local eh, ey, by, brot, mw, mh, my = 92, 210, 135, 0, 130, 20, 330
  if kind == "stubborn" then eh = 80; by = 150; brot = 14; mw = 110; mh = 18; my = 335
  elseif kind == "bored" then eh = 40; ey = 222; by = 168; brot = -4; mw = 90; mh = 16
  elseif kind == "smug" then eh = 60; ey = 215; by = 140; brot = -8; mw = 150; mh = 26
  elseif kind == "smile" then by = 128; mw = 150; mh = 34; my = 335
  elseif kind == "happy" then eh = 30; ey = 210; by = 118; mw = 170; mh = 60; my = 335
  elseif kind == "sad" then eh = 80; by = 140; brot = -18; mw = 100; mh = 16; my = 345
  elseif kind == "shock" then eh = 110; by = 105; mw = 70; mh = 90; my = 345
  elseif kind == "cryhappy" then eh = 30; by = 128; brot = -16; mw = 150; mh = 50; my = 340
  elseif kind == "saddown" then eh = 44; ey = 232; by = 156; brot = -16; mw = 96; mh = 16; my = 345
  elseif kind == "shade" then eh = 44; ey = 232; by = 156; brot = -16; mw = 96; mh = 16; my = 345
  elseif kind == "grin" then eh = 78; ey = 212; by = 120; brot = -6; mw = 90; mh = 22; my = 350
  elseif kind == "sleepy" then eh = 12; ey = 222; by = 160; mw = 60; mh = 14
  end
  blob(g, "EyeL", 185, ey, 62, eh); blob(g, "EyeR", 315, ey, 62, eh)
  if eh > 40 then blob(g, "HiL", 196, ey - eh * 0.22, 18, 18, C(255, 255, 255)); blob(g, "HiR", 326, ey - eh * 0.22, 18, 18, C(255, 255, 255)) end
  blob(g, "BrowL", 182, by, 84, 18, nil, brot); blob(g, "BrowR", 318, by, 84, 18, nil, -brot)
  if open then mw = 92; mh = 72; my = my + 6 end
  local curved = not open and (kind == "grin" or kind == "smile" or kind == "smug")
  if curved then
    local w2 = (kind == "grin") and 70 or 54
    blob(g, "MouthL", 250 - mw / 2 - w2 * 0.28, my - 14, w2, 20, nil, 32); blob(g, "MouthR", 250 + mw / 2 + w2 * 0.28, my - 14 - ((kind ~= "smile") and 8 or 0), w2, 20, nil, (kind ~= "smile") and -42 or -32)
    mh = 20
  end
  blob(g, "Mouth", 250, my, mw, mh, (open or kind == "happy" or kind == "shock" or kind == "cryhappy") and C(120, 40, 50) or nil, 0)
  if kind == "cryhappy" or kind == "sad" and ch.Name == "SamKid" then
    blob(g, "TearL", 160, 300, 26, 60, C(110, 190, 255)); blob(g, "TearR", 340, 300, 26, 60, C(110, 190, 255))
  end
  if ch:GetAttribute("stubble") then blob(g, "Stubble", 250, 360, 220, 70, C(120, 95, 80)).BackgroundTransparency = 0.7 end
end

-- Characters.
local function weldTo(base, p, off)
  p.Anchored = false; p.CanCollide = false; p.Massless = true; p.CFrame = base.CFrame * off
  local w = Instance.new("Weld"); w.Part0 = base; w.Part1 = p; w.C0 = off; w.Parent = p; p.Parent = base.Parent
  return p
end
local SKIN = { C(234, 184, 146), C(160, 110, 80), C(245, 205, 170), C(110, 75, 55), C(225, 170, 130), C(200, 150, 110) }
FM.CAST = {
  { id = "Sam", shirt = C(30, 170, 160), pants = C(40, 50, 80), skin = SKIN[1], face = "stubborn", scale = 0.8 },
  { id = "SamKid", shirt = C(120, 160, 230), pants = C(120, 160, 230), skin = SKIN[1], face = "sleepy", scale = 0.62 },
  { id = "Dad", shirt = C(90, 110, 140), pants = C(70, 60, 55), skin = SKIN[1], face = "smile", stubble = true, scale = 1.15 },
  { id = "Dobbs", shirt = C(55, 58, 66), pants = C(55, 58, 66), skin = SKIN[3], face = "smug" },
  { id = "Mayor", shirt = C(30, 30, 35), pants = C(30, 30, 35), skin = SKIN[5], face = "smug" },
  { id = "Gus", shirt = C(200, 120, 60), pants = C(70, 70, 80), skin = SKIN[2], face = "bored" },
  { id = "Flo", shirt = C(220, 150, 180), pants = C(90, 80, 100), skin = SKIN[4], face = "neutral" },
  { id = "W1", shirt = C(120, 150, 100), pants = C(80, 70, 60), skin = SKIN[3], face = "neutral" },
  { id = "W2", shirt = C(150, 120, 170), pants = C(60, 60, 70), skin = SKIN[6], face = "neutral" },
  { id = "Q1", shirt = C(200, 170, 90), pants = C(50, 50, 55), skin = SKIN[4], face = "bored" },
  { id = "Q2", shirt = C(90, 120, 170), pants = C(60, 60, 70), skin = SKIN[1], face = "neutral" },
  { id = "Q3", shirt = C(170, 80, 80), pants = C(50, 55, 70), skin = SKIN[5], face = "neutral" },
  { id = "B1", shirt = C(100, 100, 110), pants = C(60, 50, 45), skin = SKIN[2], face = "bored" },
  { id = "Kid", shirt = C(240, 200, 60), pants = C(70, 90, 150), skin = SKIN[6], face = "smile", scale = 0.64 },
  { id = "Suit1", shirt = C(46, 62, 132), pants = C(46, 62, 132), skin = C(240, 178, 120), face = "neutral" },
  { id = "Suit2", shirt = C(110, 112, 122), pants = C(110, 112, 122), skin = SKIN[4], face = "shock" },
  { id = "Suit3", shirt = C(90, 70, 55), pants = C(90, 70, 55), skin = SKIN[3], face = "bored" },
  { id = "Suit4", shirt = C(70, 70, 80), pants = C(70, 70, 80), skin = SKIN[6], face = "smug" },
  { id = "B2", shirt = C(210, 200, 170), pants = C(80, 90, 110), skin = SKIN[6], face = "neutral" },
}
FM.ANIM = { idle = "rbxassetid://180435571", walk = "rbxassetid://180426354" }

function FM.build()
  local cf = F:FindFirstChild("Cast"); if cf then cf:Destroy() end
  cf = Instance.new("Folder", F); cf.Name = "Cast"
  FM.chars, FM.tracks, FM.ropes, FM.J = {}, {}, {}, {}
  for _, c in ipairs(FM.CAST) do
    local d = Instance.new("HumanoidDescription")
    d.HeadColor = c.skin; d.LeftArmColor = c.shirt; d.RightArmColor = c.shirt
    d.TorsoColor = c.shirt; d.LeftLegColor = c.pants; d.RightLegColor = c.pants
    local m = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R6); m.Name = c.id
    local a = m:FindFirstChild("Animate"); if a then a:Destroy() end
    for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = false end end
    m.HumanoidRootPart.Anchored = true; m.PrimaryPart = m.HumanoidRootPart; m.PrimaryPart.PivotOffset = CFrame.new()
    m.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    if c.stubble then m:SetAttribute("stubble", true) end
    makeFace(m.Head)
    local H, T = m.Head, m.Torso
    -- Skin-colored hands extend past the sleeves.
    for _, arm in ipairs({ m["Left Arm"], m["Right Arm"] }) do weldTo(arm, part(m, "Hand", Vector3.new(1.02, 0.6, 1.02), CFrame.new(), c.skin), CFrame.new(0, -0.72, 0)) end
    local shoeC = ({ Sam = C(238, 238, 240), Dad = C(38, 28, 24), SamKid = C(234, 184, 146), Kid = C(230, 90, 120), Gus = C(50, 34, 26), Flo = C(150, 40, 60), B1 = C(120, 70, 40), B2 = C(240, 190, 60), Q1 = C(60, 110, 70), Q2 = C(190, 70, 60), Q3 = C(44, 60, 110), W1 = C(90, 50, 110) })[c.id] or C(26, 24, 26)
    for _, leg in ipairs({ m["Left Leg"], m["Right Leg"] }) do weldTo(leg, part(m, "Shoe", Vector3.new(1.06, 0.44, 1.3), CFrame.new(), shoeC), CFrame.new(0, -0.8, -0.12)) end
    if c.id == "Sam" or c.id == "SamKid" then
      -- Short brown hair for both ages of the narrator.
      weldTo(H, part(m, "Hair", Vector3.new(2.1, 0.5, 1.25), CFrame.new(), C(70, 45, 30)), CFrame.new(0, 0.55, 0.05))
      weldTo(H, part(m, "HairBack", Vector3.new(2.1, 0.9, 0.3), CFrame.new(), C(70, 45, 30)), CFrame.new(0, 0.2, 0.55))
    end
    if c.id == "Sam" then
      weldTo(T, part(m, "Hood", Vector3.new(1.7, 0.7, 0.6), CFrame.new(), c.shirt, Enum.Material.Fabric), CFrame.new(0, 0.9, 0.55))
      local em = Instance.new("SurfaceGui", T); em.Face = Enum.NormalId.Front; em.LightInfluence = 0.6; em.PixelsPerStud = 100; em.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
      local t = Instance.new("TextLabel", em); t.BackgroundTransparency = 1; t.Size = UDim2.fromScale(0.6, 0.6); t.Position = UDim2.fromScale(0.2, 0.15)
      t.Text = "★"; t.TextScaled = true; t.TextColor3 = C(255, 210, 40); t.Font = Enum.Font.GothamBlack
      for _, p in ipairs({ T, m["Left Arm"], m["Right Arm"] }) do p.Material = Enum.Material.Fabric end
    elseif c.id == "Dad" then
      local hat = part(m, "RedHat", Vector3.new(2.2, 1.0, 1.4), CFrame.new(), C(170, 45, 40), Enum.Material.Fabric)
      local mesh = Instance.new("SpecialMesh", hat); mesh.MeshType = Enum.MeshType.Sphere; mesh.Scale = Vector3.new(1, 1, 1)
      weldTo(H, hat, CFrame.new(0, 0.62, 0))
      weldTo(H, part(m, "HatBand", Vector3.new(2.12, 0.22, 1.32), CFrame.new(), C(140, 35, 32), Enum.Material.Fabric), CFrame.new(0, 0.5, 0))
      weldTo(H, part(m, "Brim", Vector3.new(1.6, 0.14, 1.0), CFrame.new(), C(150, 40, 36), Enum.Material.Fabric), CFrame.new(0, 0.48, -0.95))
    elseif c.id == "Mayor" then
      local top = part(m, "TopHat", Vector3.new(1.6, 1.4, 1.6), CFrame.new(), C(25, 25, 28), Enum.Material.Fabric, { Shape = Enum.PartType.Cylinder })
      weldTo(H, top, CFrame.new(0, 1.25, 0) * CFrame.Angles(0, 0, math.rad(90)))
      weldTo(H, part(m, "HatBrim", Vector3.new(0.12, 2.3, 2.3), CFrame.new(), C(25, 25, 28), Enum.Material.Fabric, { Shape = Enum.PartType.Cylinder }), CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.rad(90)))
      weldTo(H, part(m, "HatBand", Vector3.new(0.3, 1.65, 1.65), CFrame.new(), C(190, 30, 40), nil, { Shape = Enum.PartType.Cylinder }), CFrame.new(0, 0.75, 0) * CFrame.Angles(0, 0, math.rad(90)))
      weldTo(T, part(m, "Sash", Vector3.new(0.5, 2.6, 1.08), CFrame.new(), C(200, 30, 45)), CFrame.new(0, 0, -0.03) * CFrame.Angles(0, 0, math.rad(40)))
      weldTo(H, part(m, "Mustache", Vector3.new(1.0, 0.18, 0.1), CFrame.new(), C(60, 40, 30)), CFrame.new(0, -0.25, -0.62))
    elseif c.id == "Dobbs" then
      local g = Instance.new("SurfaceGui", T); g.Face = Enum.NormalId.Front; g.LightInfluence = 0.6; g.PixelsPerStud = 100; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
      local function fr(x, y, w, h, col, rot) local f = Instance.new("Frame", g); f.BorderSizePixel = 0; f.BackgroundColor3 = col; f.AnchorPoint = Vector2.new(0.5, 0); f.Position = UDim2.fromScale(x, y); f.Size = UDim2.fromScale(w, h); f.Rotation = rot or 0 end
      fr(0.5, 0, 0.36, 0.45, C(245, 245, 245)); fr(0.5, 0.05, 0.1, 0.6, C(200, 30, 40))
      weldTo(H, part(m, "Hair", Vector3.new(2.05, 0.35, 1.2), CFrame.new(), C(30, 25, 25)), CFrame.new(0, 0.62, 0.05))
    elseif string.sub(c.id, 1, 4) == "Suit" then
      local n = string.sub(c.id, 5)
      local tie = ({ ["1"] = C(220, 25, 30), ["2"] = C(40, 120, 70), ["3"] = C(50, 90, 190), ["4"] = C(130, 60, 150) })[n]
      weldTo(T, part(m, "ShirtV", Vector3.new(0.8, 0.9, 0.1), CFrame.new(), C(250, 250, 250)), CFrame.new(0, 0.55, -0.49))
      weldTo(T, part(m, "Tie", (n == "1") and Vector3.new(0.5, 3.0, 0.16) or Vector3.new(0.36, 1.4, 0.14), CFrame.new(), tie), CFrame.new(0, (n == "1") and -0.55 or 0.25, -0.58))
      if n == "1" then
        local hc = C(250, 205, 70)
        weldTo(H, part(m, "Hair", Vector3.new(2.2, 0.6, 1.5), CFrame.new(), hc), CFrame.new(0, 0.62, -0.05))
        weldTo(H, part(m, "HairFront", Vector3.new(2.0, 0.5, 0.8), CFrame.new(), hc), CFrame.new(0.1, 0.72, -0.8) * CFrame.Angles(math.rad(18), 0, math.rad(6)))
        weldTo(H, part(m, "HairBack", Vector3.new(2.2, 1.0, 0.4), CFrame.new(), hc), CFrame.new(0, 0.15, 0.62))
      elseif n ~= "4" then
        weldTo(H, part(m, "Hair", Vector3.new(2.1, 0.45, 1.3), CFrame.new(), (n == "2") and C(30, 25, 25) or C(235, 235, 235)), CFrame.new(0, 0.6, 0.02))
      end
    elseif c.id == "Kid" then
      weldTo(H, part(m, "Hair", Vector3.new(2.1, 0.5, 1.3), CFrame.new(), C(50, 35, 28)), CFrame.new(0, 0.55, 0.03))
      weldTo(H, part(m, "PonyL", Vector3.new(0.6, 0.6, 0.6), CFrame.new(), C(50, 35, 28), nil, { Shape = Enum.PartType.Ball }), CFrame.new(-1.15, 0.45, 0.1))
      weldTo(H, part(m, "PonyR", Vector3.new(0.6, 0.6, 0.6), CFrame.new(), C(50, 35, 28), nil, { Shape = Enum.PartType.Ball }), CFrame.new(1.15, 0.45, 0.1))
    elseif c.id == "Flo" then
      weldTo(H, part(m, "Hair", Vector3.new(2.15, 0.5, 1.3), CFrame.new(), C(40, 25, 20)), CFrame.new(0, 0.55, 0.05))
      weldTo(H, part(m, "HairBack", Vector3.new(2.15, 1.8, 0.4), CFrame.new(), C(40, 25, 20)), CFrame.new(0, -0.1, 0.6))
    elseif c.id == "W1" or c.id == "Q2" or c.id == "B2" then
      weldTo(H, part(m, "Cap", Vector3.new(2.1, 0.5, 1.25), CFrame.new(), ({ W1 = C(40, 60, 120), Q2 = C(60, 120, 60), B2 = C(160, 120, 60) })[c.id]), CFrame.new(0, 0.55, 0))
    elseif c.id == "Gus" then
      weldTo(H, part(m, "Beanie", Vector3.new(2.1, 0.6, 1.25), CFrame.new(), C(60, 90, 140), Enum.Material.Fabric), CFrame.new(0, 0.55, 0))
    end
    if c.id == "Gus" or c.id == "Q3" or c.id == "Dobbs" or c.id == "Mayor" then
      weldTo(T, part(m, "RopeBelt", Vector3.new(2.14, 0.3, 1.14), CFrame.new(), C(225, 205, 160), Enum.Material.Fabric), CFrame.new(0, -0.75, 0))
    end
    FM.setFace(m, c.face)
    m.Parent = cf
    if c.scale then m:ScaleTo(c.scale) end
    local animator = m.Humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", m.Humanoid)
    local tr = {}
    for k, id in pairs(FM.ANIM) do local an = Instance.new("Animation"); an.AnimationId = id; tr[k] = animator:LoadAnimation(an) end
    FM.chars[c.id] = m; FM.tracks[c.id] = tr
    local sh = m.Torso["Right Shoulder"]; local ls = m.Torso["Left Shoulder"]
    FM.J = FM.J or {}
    FM.J[c.id] = { rs = sh.C0, ls = ls.C0, rh = m.Torso["Right Hip"].C0, lh = m.Torso["Left Hip"].C0, nk = m.Torso["Neck"].C0 }
  end
  local rf = F:FindFirstChild("Ropes"); if rf then rf:Destroy() end
  rf = Instance.new("Folder", F); rf.Name = "Ropes"
  return "built " .. #FM.CAST
end


-- Timing, poses, props and movement.
local V = Vector3.new
local function ease(u) u = math.clamp(u, 0, 1); return u * u * (3 - 2 * u) end
local function eout(u) u = math.clamp(u, 0, 1); return 1 - (1 - u) ^ 3 end
local function lerp(a, b, u) return a + (b - a) * u end
local function seg(t, a, b) return math.clamp((t - a) / (b - a), 0, 1) end
FM.ease = ease
FM.WT = FM.WT or {}
-- Look up a spoken word by line. Return its start and end in seconds.
local function wt(line, word)
  for _, w in ipairs(FM.WT[line] or {}) do if w.k == word then return w.s, w.e end end
  return FM.L[line].s, FM.L[line].e
end
FM.wt = wt
local function talking(t, line, from, to)  -- Check if the mouth should open for this word.
  for i, w in ipairs(FM.WT[line] or {}) do
    if (not from or i >= from) and (not to or i <= to) and t >= w.s and t <= w.e + 0.04 then return math.floor(t * 8) % 2 == 0 end
  end
  return false
end

-- Use one straight segment when taut and six segments when slack.
function FM.rope(key, a, b, sag)
  local rf = F.Ropes; local n = (sag and sag > 0.02) and 6 or 1
  local prev = a
  for i = 1, n do
    local u = i / n
    local q = a:Lerp(b, u) + V(0, -4 * (sag or 0) * u * (1 - u), 0)
    if q.Y < 0.12 and a.Y < 30 then q = V(q.X, 0.12, q.Z) end
    local nm = key .. "_" .. i
    local p = rf:FindFirstChild(nm) or part(rf, nm, V(1, 0.2, 0.2), CFrame.new(), C(225, 205, 160), Enum.Material.Fabric, { Shape = Enum.PartType.Cylinder, CastShadow = true, CanCollide = false })
    p.Size = V((q - prev).Magnitude + 0.05, 0.2, 0.2); p.CFrame = CFrame.lookAt((prev + q) / 2, q) * CFrame.Angles(0, math.rad(90), 0)
    FM.ropeUsed[nm] = true; prev = q
  end
end
-- Hide a temporary prop on frames where nobody uses it.
local function prop(key, make)
  local pf = F:FindFirstChild("PropsDyn") or Instance.new("Folder", F); pf.Name = "PropsDyn"
  local p = pf:FindFirstChild(key); if not p then p = make(pf); p.Name = key end
  FM.propUsed[key] = true; return p
end
local HIDE = CFrame.new(0, -500, 0)

-- Pose angles for both arms, both legs and the head.
local POSES = {
  idle = { 4, 3, 2, 3, 0, 1, 0, 1, 0 }, walk = { 0, 0, 0, 0, 0, 0, 0, 0, 0 },
  float = { 10, 24, -6, 20, 14, 7, -12, 9, 0 }, reach = { 85, 2, 75, 2, 0, 1, 0, 1, 0 }, hug = { 78, 14, 70, 14, 4, 2, -4, 2, 0 },
  fists = { 14, 12, 14, 12, 0, 3, 0, 3, 0 }, armsup = { 165, 12, 160, 12, 0, 6, 0, 6, 10 }, sit = { 25, 4, 25, 4, 88, 4, 84, 4, -12 },
  crouch = { -35, 14, -35, 14, 38, 4, 38, 4, -22 }, rocket = { -8, 8, -8, 8, -6, 2, 5, 2, 6 }, speech = { 70, 30, 40, 45, 8, 6, -8, 6, 4 },
  paper = { 58, -20, 58, -20, 10, 5, -8, 6, -8 }, tuck = { 62, -8, 52, -8, 0, 2, 0, 2, -18 }, jolt = { 28, 10, 28, 10, 8, 5, -8, 5, 5 }, shock = { 34, 30, 34, 30, 6, 6, -6, 6, 5 }, lie = { 4, 2, 4, 2, 0, 0, 0, 0, 0 },
  sales = { 60, 20, 12, 22, 12, 8, -10, 8, -6 }, kneel = { 20, 6, 20, 6, 0, 4, 0, 4, 0 }, bend = { 10, 10, 10, 10, 0, 4, 0, 4, 0 }, say = { 38, 12, 30, 12, 0, 1, 0, 1, 0 }, fall = { 60, 20, 60, 20, -24, 8, -38, 10, 0 }, wave = { 160, 14, 8, 10, 8, 5, -8, 5, 4 }, space = { 60, 60, 110, 40, 30, 16, -25, 14, 0 },
}
-- Options adjust head tilt, head turn, lean, roll, speech and body rotation.
function FM.put(id, feet, yaw, pose, face, ph, o)
  o = o or {}; pose = pose or "idle"; ph = ph or 0
  local m = FM.chars[id]; FM.used[id] = true
  local sc = m:GetScale(); local J = FM.J[id]
  if typeof(yaw) == "Vector3" then local d = yaw - feet; yaw = math.deg(math.atan2(-d.X, -d.Z)) end
  local drop = (pose == "crouch") and -0.45 * sc or ((pose == "sit") and -1.5 * sc or 0)
  if o.kneel then drop = drop - 1.5 * sc * 0.9 * o.kneel end
  if o.bend then drop = drop - 0.5 * sc * o.bend end
  local cf = CFrame.new(feet) * CFrame.Angles(0, math.rad(yaw or 0), 0) * CFrame.Angles(math.rad(-(o.lean or 0)), 0, math.rad(o.roll or 0)) * CFrame.new(0, 3 * sc + drop, 0)
  if o.mid then cf = cf * o.mid end
  m:PivotTo(cf)
  local use = (pose == "walk") and "walk" or "idle"
  for k, track in pairs(FM.tracks[id]) do
    if k == use then
      if not track.IsPlaying then track:Play(0) end
      track:AdjustSpeed(0); track.TimePosition = (ph % track.Length); track:AdjustWeight(1, 0)
    elseif track.IsPlaying then track:Stop(0) end
  end
  m.Humanoid.Animator:StepAnimations(0)
  local p = table.clone(POSES[pose] or POSES.idle)
  local s1, s2 = math.sin(ph * 2.1), math.sin(ph * 1.5 + 1)
  if pose == "float" or pose == "space" then p[1] += s1 * 7; p[2] += s2 * 6; p[3] -= s1 * 6; p[4] += s2 * 7; p[5] += s1 * 6; p[7] -= s1 * 6
  elseif pose == "wave" then p[2] += math.sin(ph * 8) * 18
  elseif pose == "speech" then p[1] += math.sin(ph * 5) * 25; p[3] += math.sin(ph * 4 + 1) * 25; p[4] += math.sin(ph * 3) * 12
  elseif pose == "sales" then p[1] += math.sin(ph * 4) * 16; p[4] += s1 * 8 end
  if pose == "say" then p[1] += math.sin(ph * 4.2) * 22; p[3] += math.sin(ph * 3.1 + 1) * 20; p[2] += math.sin(ph * 2.7) * 6 end
  if pose == "fall" then p[5] += s1 * 12; p[7] -= s1 * 12 end
  if o.kneel then p[5] = lerp(p[5], -84, o.kneel); p[7] = lerp(p[7], -80, o.kneel) end
  if o.bend then p[5] += 38 * o.bend; p[7] += 38 * o.bend; p[1] -= 40 * o.bend; p[3] -= 40 * o.bend end
  local head, hy = (o.head or 0) + p[9], o.hyaw or 0
  if o.act == "watch" then local k = ease(math.sin(ph * 1.3) * 1.5 + 0.8); p[1] = 72 * k; p[2] = -10 * k; head = head - 22 * k; hy = hy - 14 * k
  elseif o.act == "phone" then p[1] = 68; p[2] = -8; head = head - 24 + s1 * 3
    local pn = prop("Phone_" .. id, function(f) return part(f, "Phone", V(0.5, 0.85, 0.12), HIDE, C(25, 25, 30), nil, { CanCollide = false }) end)
    pn.CFrame = m["Right Arm"].CFrame * CFrame.new(0, -1.05 * sc, -0.2) * CFrame.Angles(math.rad(-70), 0, 0)
  elseif o.act == "talk" then p[1] = 40 + math.sin(ph * 4) * 22; p[2] = 10; hy = hy + math.sin(ph * 1.7) * 14; if o.open == nil then o.open = math.floor(ph * 6) % 3 == 0 end
  elseif o.act == "look" then hy = hy + math.sin(ph * 1.6) * 38; head = head + math.sin(ph * 1.1) * 6; p[3] = 20 * ease(math.sin(ph) + 0.4) end
  local function A(x, z) return CFrame.Angles(0, 0, math.rad(z)) * CFrame.Angles(math.rad(-x), 0, 0) end
  local T = m.Torso
  T["Right Shoulder"].C0 = J.rs * A(p[2], p[1]); T["Left Shoulder"].C0 = J.ls * A(p[4], -p[3])
  T["Right Hip"].C0 = J.rh * A(p[6], p[5]); T["Left Hip"].C0 = J.lh * A(p[8], -p[7])
  T["Neck"].C0 = J.nk * CFrame.Angles(0, 0, math.rad(hy)) * CFrame.Angles(math.rad(-head), 0, 0)
  if o.act == "phone" then local pn = F.PropsDyn:FindFirstChild("Phone_" .. id); if pn then pn.CFrame = m["Right Arm"].CFrame * CFrame.new(0, -1.05 * sc, -0.2) * CFrame.Angles(math.rad(-70), 0, 0) end end
  if face then FM.setFace(m, face, o.open) end
  return m
end
function FM.hideUnused()
  for id, m in pairs(FM.chars) do if not FM.used[id] then m:PivotTo(HIDE) end end
  for _, p in ipairs(F.Ropes:GetChildren()) do if not FM.ropeUsed[p.Name] then p.CFrame = HIDE end end
  if F:FindFirstChild("PropsDyn") then for _, p in ipairs(F.PropsDyn:GetChildren()) do if not FM.propUsed[p.Name] then if p:IsA("Model") then p:PivotTo(HIDE) else p.CFrame = HIDE end end end end
end
function FM.waist(id, toward)  -- Point on the belt nearest the target.
  local m = FM.chars[id]; local s = m:GetScale(); local c = (m.Torso.CFrame * CFrame.new(0, -0.75 * s, 0)).Position
  if toward then local d = toward - c; d = V(d.X, 0, d.Z); if d.Magnitude > 0.1 then c = c + d.Unit * 0.9 * s end end
  return c
end
local function anchor(name, p) FM.anchors[name] = p end
local function headTop(id) local m = FM.chars[id]; return (m.Head.CFrame * CFrame.new(0, 0.9 * m:GetScale(), 0)).Position end
-- Moving clouds.
local function puffAt(key, pos, s, yaw)
  local p = prop("Puff_" .. key, function(f) local m = LIB.Cloud:Clone()
    for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Color = C(255, 252, 245); d.Material = Enum.Material.SmoothPlastic; d.CastShadow = false; d.CanCollide = false end end
    m.Parent = f; return m end)
  p:ScaleTo(math.max(0.01, s)); p:PivotTo(CFrame.new(pos) * CFrame.Angles(0, yaw or 0, 0))
end
-- Spread dust or cloud drops from a point as k moves from zero to one.
local function splash(key, pos, k, n, r, size, col)
  if k <= 0 or k >= 1 then return end
  for i = 1, n do
    local a = i / n * 6.283 + i * 0.7; local rr = r * eout(k) * (0.7 + 0.3 * math.sin(i * 5)); local s = size * (1 - k) * (0.7 + 0.3 * math.cos(i * 3)) + 0.02
    local p = prop("Spl_" .. key .. i, function(f) return part(f, "Spl", V(1, 1, 1), HIDE, col, Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball, CanCollide = false, CastShadow = false }) end)
    p.Size = V(s, s, s); p.CFrame = CFrame.new(pos + V(math.cos(a) * rr, 0.12 + 0.5 * r * 0.4 * k * (1 - k) * 4 * 0.5, math.sin(a) * rr))
  end
end

-- People on the street.
local LAMP1 = V(6.33, 0.55, -4.48)   -- Base of the opening lamp.
local LAMP4 = V(6.33, 0.55, 25.52)   -- Base of the lamp in line 3.
local MAYOR = V(1, 300, 60)
local function bob(t, ph) return math.sin(t * 2.3 + ph) * 0.3 end
local function tiny(t, ph) return math.sin(t * 2.3 + ph) * 0.1 end
local function gus(t)
  local g = V(8.0, 3.0 + bob(t, 0), -1.2)
  local m = FM.put("Gus", g, g + V(-10, 0, 1.2), "paper", "bored", t + 0.3, { roll = math.sin(t * 1.7) * 4 })
  local pp = prop("News", function(f) local p = part(f, "News", V(1.7, 1.25, 0.08), HIDE, C(240, 236, 222), nil, { CanCollide = false })
    sign(p, Enum.NormalId.Front, "TOWN NEWS", C(30, 30, 30), C(240, 236, 222), Enum.Font.Merriweather); return p end)
  pp.CFrame = m.Torso.CFrame * CFrame.new(0, -0.05, -1.6) * CFrame.Angles(math.rad(34), 0, 0)
  local pg = prop("NewsPage", function(f) return part(f, "NewsPage", V(0.85, 1.2, 0.03), HIDE, C(250, 247, 236), nil, { CanCollide = false, CastShadow = false }) end)
  local fk = ease(seg(t % 2.4, 0.85, 1.35))  -- Turn a newspaper page.
  pg.CFrame = (fk > 0 and fk < 1) and pp.CFrame * CFrame.Angles(0, math.rad(-178 * fk - 1), 0) * CFrame.new(0.43, 0, 0.0) or HIDE
  FM.rope("Gus", LAMP1, FM.waist("Gus", LAMP1))
end
local function walkers(t)
  FM.put("W1", V(13.6, 0.7 + tiny(t, 1), 16 - (t * 4) % 44), 0, "walk", "neutral", t * 1.1)
  FM.put("W2", V(15.2, 0.9 + tiny(t, 2), -18 + (t * 3.6) % 44), 180, "walk", "neutral", t * 1.1 + 0.4)
end
local QX = 5.6
local function queue(t)  -- The adults in the queue hover.
  FM.put("B1", V(QX, 1.0 + tiny(t, 7), -35.4), V(2.6, 0, -29.4), "idle", "bored", t, { act = "watch" })
  FM.put("Q1", V(QX, 0.75 + tiny(t, 4), -38.0), V(3.4, 0, -32.0), "idle", "neutral", t + 2, { act = "talk" })
  FM.put("B2", V(QX, 1.2 + tiny(t, 8), -40.6), V(2.6, 0, -34.6), "idle", "bored", t + 1, { act = "phone" })
  FM.put("Q2", V(QX, 0.85 + tiny(t, 5), -43.2), V(2.6, 0, -37.2), "idle", "neutral", t + 3, { act = "look" })
end
local function dobbs(t)
  local d = V(-40 + math.sin(t * 1.9) * 0.9, 9 + math.sin(t * 2.4) * 0.7, 8 + math.cos(t * 1.5) * 0.5)
  FM.put("Dobbs", d, V(-46, 9, -8), "sales", "smug", t, { roll = math.sin(t * 1.9) * 9 })
  for i = 1, 6 do FM.rope("Dobbs" .. i, FM.stakes[i], FM.waist("Dobbs", FM.stakes[i]), 0.25 + 0.3 * math.max(0, math.sin(t * 2.6 + i * 1.4))) end
end
local function mayor(t, o)
  o = o or {}
  local p = MAYOR + V(math.sin(t * 0.9) * 0.6, bob(t, 2), 0)
  FM.put("Mayor", p, o.yaw or o.face or (MAYOR + V(-6, 0, -20)), o.pose or "speech", o.f or "smug", t, { head = o.head, hyaw = o.hyaw, open = o.open, roll = math.sin(t * 1.3) * 4 + (o.roll or 0) })
  for _, n in ipairs({ "TopHat", "HatBrim", "HatBand" }) do local h = FM.chars.Mayor:FindFirstChild(n); if h then h.Transparency = o.nohat and 1 or 0 end end
  FM.rope("Mayor", FM.hallRoof, FM.waist("Mayor", FM.hallRoof), 6)
end
function FM.townsfolk(t, skip)
  skip = skip or {}
  if not skip.gus then gus(t) end
  if not skip.walk then walkers(t) end
  if not skip.queue then queue(t) end
  if not skip.dobbs then dobbs(t) end
  if not skip.mayor then mayor(t) end
  if not skip.flo then
    FM.put("Flo", V(11.5, 0.6 + tiny(t, 3), 19.8), V(11.5, 0, 14), "idle", "neutral", t, { act = "look" })
    FM.put("Kid", V(11.5, 0.05, 17.0), V(11.5, 0, 22), "idle", "neutral", t)
  end
  if not skip.q3 then FM.put("Q3", V(9.2, 0.6 + tiny(t, 6), 24), V(2, 0, 20), "idle", "neutral", t, { act = "phone" }) end
end
