_G.__gwesp_gen  = (_G.__gwesp_gen  or 0) + 1
_G.__gwaim_gen  = (_G.__gwaim_gen  or 0) + 1
local ESP_GEN = _G.__gwesp_gen
local AIM_GEN = _G.__gwaim_gen

local Players = game:GetService("Players")
local RS      = game:GetService("RunService")
local UIS     = game:GetService("UserInputService")
local LP      = Players.LocalPlayer
local Camera  = workspace.CurrentCamera
local W2S     = WorldToScreen

_G.__gw_state = _G.__gw_state or {}
local S = _G.__gw_state
S.enabled = false
S.skel    = false
S.head    = false
S.box     = false
S.name    = false
S.hpBar   = false
S.armBar  = false
S.hitmark = false
S.dmgNum  = false
S.crossReact = false
S.hitDir  = false
S.chamFill = 0.3
S.halo = false
S.visCheck = false
S.visHide = false
S.colHidden = S.colHidden or { skel={0.5,0.5,0.5}, head={0.5,0.5,0.5}, box={0.5,0.5,0.5}, tracer={0.5,0.5,0.5}, name={0.7,0.7,0.7} }
S.tracer  = false
S.chamMode = "Off"
if S.maxDist == nil then S.maxDist = 800 end
S.maxArmor    = S.maxArmor    or 50
S.lodNoLimbs  = S.lodNoLimbs  or 150
S.lodHeadOnly = S.lodHeadOnly or 400
S.headDiv     = S.headDiv     or 900
S.headMin     = S.headMin     or 2
S.headMax     = S.headMax     or 14
S.boxWRatio   = S.boxWRatio   or 0.6
S.boxPad      = S.boxPad      or 6
S.colBot    = S.colBot    or { skel={1,0.70,0.24}, head={1,0.70,0.24}, box={1,0.70,0.24}, tracer={1,0.70,0.24}, name={1,1,1} }
S.colPlayer = S.colPlayer or { skel={0.55,0.85,1},  head={0.55,0.85,1},  box={0.55,0.85,1},  tracer={0.55,0.85,1},  name={1,1,1} }
S.colLocked = S.colLocked or { skel={1,1,1}, head={1,1,1}, box={1,1,1}, tracer={1,1,1}, name={1,1,1} }
S.colHpHigh = S.colHpHigh or {0,1,0}
S.colHpLow  = S.colHpLow  or {1,0,0}
S.colArmor  = S.colArmor  or {0.3,0.7,1}
S.colHit    = S.colHit    or {1,1,1}
S.colDmgHp  = S.colDmgHp  or {1,0.95,0.7}
S.colDmgArm = S.colDmgArm or {0.55,0.8,1}
S.colHitDir = S.colHitDir or {1,0.2,0.2}

_G.__gwaim_state = _G.__gwaim_state or {}
local A = _G.__gwaim_state
A.enabled    = false
if A.part       == nil then A.part       = "Head" end
if A.targets    == nil then A.targets    = "Both" end
A.sticky     = false
A.losCheck   = false
if A.smoothness == nil then A.smoothness = 0.35 end
if A.prediction == nil then A.prediction = 0.10 end
if A.fov        == nil then A.fov        = 25 end
A.fovShow    = false
if A.fovColor   == nil then A.fovColor   = {1,1,1} end
if A.fovThick   == nil then A.fovThick   = 1 end
A.fovFilled  = false
if A.fovOpacity == nil then A.fovOpacity = 0.3 end
if A.maxDist    == nil then A.maxDist    = 800 end
if A.hotkeyMode == nil then A.hotkeyMode = "hold" end
if A.hotkeyKey  == nil then A.hotkeyKey  = "MouseButton2" end
A.crossShow  = false
if A.crossColor == nil then A.crossColor = {0,1,0} end
if A.crossSize  == nil then A.crossSize  = 8 end
if A.crossThick == nil then A.crossThick = 1 end
if A.crossGap   == nil then A.crossGap   = 3 end
A.toggleOn = false
A.lockedChar = nil

A.silent = false
if A.silentPart    == nil then A.silentPart    = "Head" end
if A.silentFov     == nil then A.silentFov     = 90 end
if A.silentMode    == nil then A.silentMode    = "Click" end
if A.silentKey     == nil then A.silentKey     = "MouseButton1" end
if A.silentTargets == nil then A.silentTargets = "Players" end
if A.silentMinGap  == nil then A.silentMinGap  = 0.08 end

local function tC(c) return Color3.new(c[1],c[2],c[3]) end

local function hashSeed(m)
  local n = 0
  local nm = m.Name or ""
  for i=1,#nm do n = (n * 31 + string.byte(nm, i)) % 1e6 end
  return n * 0.001
end

local function chamColor(mode, base, seed, now)
  if mode == "Pulse" then
    local p = 0.6 + 0.4 * math.sin(now * 5 + seed)
    return Color3.new(base.R * p, base.G * p, base.B * p)
  elseif mode == "Rainbow" then
    local h = (now * 0.3 + seed) % 1
    return Color3.fromHSV(h, 1, 1)
  elseif mode == "Plasma" then
    local h = (now * 0.5 + seed * 2) % 1
    local v = 0.7 + 0.3 * math.sin(now * 4 + seed)
    return Color3.fromHSV(h, 0.9, v)
  elseif mode == "Fire" then
    local flick = math.sin(now * 12 + seed * 3) * 0.5 + 0.5
    local h = 0.03 + flick * 0.08
    return Color3.fromHSV(h, 1, 0.9 + flick * 0.1)
  elseif mode == "Crystal" then
    local h = (seed * 0.37) % 1
    local v = 0.75 + 0.25 * math.sin(now * 1.2 + seed * 3)
    return Color3.fromHSV(h, 0.35, v)
  elseif mode == "Disco" then
    local h = ((now * 2 + seed * 7) % 1)
    local v = math.random() < 0.08 and 1 or (0.5 + 0.3 * math.sin(now * 15 + seed * 5))
    return Color3.fromHSV(h, 1, v)
  elseif mode == "Ice" then
    local p = 0.75 + 0.25 * math.sin(now * 1.5 + seed)
    return Color3.new(0.65 * p, 0.85 * p, p)
  elseif mode == "Toxic" then
    local flick = math.sin(now * 9 + seed * 4) * 0.5 + 0.5
    return Color3.fromHSV(0.25 + flick * 0.08, 1, 0.75 + flick * 0.25)
  elseif mode == "Chroma" then
    local t = now * 2 + seed
    return Color3.new(
      0.5 + 0.5 * math.sin(t),
      0.5 + 0.5 * math.sin(t + 2.094),
      0.5 + 0.5 * math.sin(t + 4.188))
  elseif mode == "Neon" then
    local h = (seed * 0.19 + math.floor(now * 0.4)) % 1
    local v = 0.9 + 0.1 * math.sin(now * 8 + seed)
    return Color3.fromHSV(h, 1, v)
  end
  return base
end

_G.__gw_dmgLast = _G.__gw_dmgLast or {}
local DMG_LAST = _G.__gw_dmgLast

if _G.__gw_fx then
  for _,l in ipairs(_G.__gw_fx.hm) do pcall(function() l:Remove() end) end
  for _,s in ipairs(_G.__gw_fx.nums) do pcall(function() s.text:Remove() end) end
end
_G.__gw_fx = { hm = {}, nums = {}, hmUntil = 0, reactUntil = 0 }
local FX = _G.__gw_fx
for i=1,4 do
  local l = Drawing.new("Line"); l.Thickness=2; l.Visible=false
  FX.hm[i] = l
end
local DMG_POOL = 16
for i=1,DMG_POOL do
  local t = Drawing.new("Text"); t.Size=16; t.Center=true; t.Outline=true; t.Font=2; t.Visible=false
  FX.nums[i] = { text=t, start=0, duration=0, basePos=Vector2.new(), damage=0, color=Color3.new(1,1,1), driftX=0 }
end
local nextDmgSlot = 1

if _G.__gw_hd then
  for _,s in ipairs(_G.__gw_hd.slots) do pcall(function() s.a:Remove(); s.b:Remove() end) end
end
_G.__gw_hd = { slots = {} }
local HD = _G.__gw_hd
local HD_POOL = 6
for i=1,HD_POOL do
  local a = Drawing.new("Line"); a.Thickness=4; a.Visible=false
  local b = Drawing.new("Line"); b.Thickness=4; b.Visible=false
  HD.slots[i] = { a=a, b=b, start=0, duration=0, angle=0 }
end
local nextHDSlot = 1

_G.__gw_lpHp  = _G.__gw_lpHp  or -1
_G.__gw_lpArm = _G.__gw_lpArm or -1

local function findAttacker(lpPos)
  local best, bestScore
  for _,p in ipairs(Players:GetPlayers()) do
    if p ~= LP and p.Character then
      local hrp = p.Character:FindFirstChild("HumanoidRootPart")
      local hum = p.Character:FindFirstChildOfClass("Humanoid")
      if hrp and hum and hum.Health > 0 then
        local to = lpPos - hrp.Position
        local dist = to.Magnitude
        if dist < 300 then
          local look = p.Character:GetPivot().LookVector
          local align = look:Dot(to.Unit)
          local score = align * 2 - dist / 300
          if not bestScore or score > bestScore then best, bestScore = hrp.Position, score end
        end
      end
    end
  end
  local dums = workspace:FindFirstChild("Dummies")
  if dums then
    for _,m in ipairs(dums:GetChildren()) do
      local hrp = m:FindFirstChild("HumanoidRootPart")
      local hum = m:FindFirstChildOfClass("Humanoid")
      if hrp and hum and hum.Health > 0 then
        local to = lpPos - hrp.Position
        local dist = to.Magnitude
        if dist < 300 then
          local score = -dist / 300
          if not bestScore or score > bestScore then best, bestScore = hrp.Position, score end
        end
      end
    end
  end
  return best
end

local function spawnHitDir(attackerPos)
  if not attackerPos or not LP.Character then return end
  local hrp = LP.Character:FindFirstChild("HumanoidRootPart")
  if not hrp then return end
  local cam = Camera.CFrame
  local rel = attackerPos - hrp.Position
  local right = cam.RightVector:Dot(rel)
  local forward = cam.LookVector:Dot(rel)
  local slot = HD.slots[nextHDSlot]
  nextHDSlot = (nextHDSlot % HD_POOL) + 1
  slot.angle = math.atan2(right, forward)
  slot.start = os.clock()
  slot.duration = 1.4
end

local function spawnDamage(amount, screenPos, isArmor, targetChar)
  if A.lockedChar ~= targetChar then return end
  if S.dmgNum then
    local slot = FX.nums[nextDmgSlot]
    nextDmgSlot = (nextDmgSlot % DMG_POOL) + 1
    slot.start = os.clock()
    slot.duration = 1.0
    slot.basePos = Vector2.new(screenPos.X + math.random(-24,24), screenPos.Y - 30)
    slot.driftX = math.random(-15,15)
    slot.damage = amount
    slot.color = tC(isArmor and S.colDmgArm or S.colDmgHp)
  end
  if S.crossReact then FX.reactUntil = os.clock() + 0.12 end
  if S.hitmark then FX.hmUntil = os.clock() + 0.15 end
end

local BONES = {
  "Head","UpperTorso","LowerTorso",
  "LeftUpperArm","LeftLowerArm","LeftHand",
  "RightUpperArm","RightLowerArm","RightHand",
  "LeftUpperLeg","LeftLowerLeg","LeftFoot",
  "RightUpperLeg","RightLowerLeg","RightFoot",
}
local LINKS_FULL = {
  {1,2},{2,3},
  {2,4},{4,5},{5,6},
  {2,7},{7,8},{8,9},
  {3,10},{10,11},{11,12},
  {3,13},{13,14},{14,15},
}
local LINKS_CORE = {{1,2},{2,3},{3,12},{3,15}}
local BONES_CORE = {Head=1, UpperTorso=2, LowerTorso=3, LeftFoot=12, RightFoot=15}
local BONES_FULL = {
  Head=1, UpperTorso=2, LowerTorso=3,
  LeftUpperArm=4, LeftLowerArm=5, LeftHand=6,
  RightUpperArm=7, RightLowerArm=8, RightHand=9,
  LeftUpperLeg=10, LeftLowerLeg=11, LeftFoot=12,
  RightUpperLeg=13, RightLowerLeg=14, RightFoot=15,
}
local LINE_THICK = 1.5

_G.__gw_freePools = _G.__gw_freePools or {}
local freePools = _G.__gw_freePools
if _G.__gw_pools then
  for _,pl in pairs(_G.__gw_pools) do
    pl.char=nil; pl.boneRefs=nil; pl.boneSizes=nil
    table.insert(freePools, pl)
  end
end
_G.__gw_pools = {}
local pools = _G.__gw_pools

local function mkPool()
  local pl = { lines={}, box={}, boneRefs=nil, char=nil }
  pl.head   = Drawing.new("Circle"); pl.head.Thickness=LINE_THICK; pl.head.NumSides=12; pl.head.Filled=false; pl.head.Visible=false
  pl.tracer = Drawing.new("Line");   pl.tracer.Thickness=LINE_THICK; pl.tracer.Visible=false
  pl.name   = Drawing.new("Text");   pl.name.Size=15; pl.name.Center=true; pl.name.Outline=true; pl.name.Font=2; pl.name.Visible=false
  pl.sub    = Drawing.new("Text");   pl.sub.Size=12;  pl.sub.Center=true;  pl.sub.Outline=true;  pl.sub.Font=2; pl.sub.Transparency=0.75; pl.sub.Visible=false
  pl.scan   = Drawing.new("Line");   pl.scan.Thickness=2; pl.scan.Visible=false
  pl.glow   = Drawing.new("Circle"); pl.glow.NumSides=16; pl.glow.Filled=true; pl.glow.Visible=false
  pl.fill   = Drawing.new("Quad");   pl.fill.Filled=true; pl.fill.Thickness=0; pl.fill.Visible=false
  pl.limbs  = {}; for i=1,#LINKS_FULL do local q=Drawing.new("Quad"); q.Filled=true; q.Thickness=0; q.Visible=false; pl.limbs[i]=q end
  pl.hpBg   = Drawing.new("Line");   pl.hpBg.Thickness=4;  pl.hpBg.Color=Color3.new(0,0,0);     pl.hpBg.Transparency=0.5; pl.hpBg.Visible=false
  pl.hpFg   = Drawing.new("Line");   pl.hpFg.Thickness=4;  pl.hpFg.Visible=false
  pl.armBg  = Drawing.new("Line");   pl.armBg.Thickness=4; pl.armBg.Color=Color3.new(0,0,0);    pl.armBg.Transparency=0.5; pl.armBg.Visible=false
  pl.armFg  = Drawing.new("Line");   pl.armFg.Thickness=4; pl.armFg.Visible=false
  for i=1,4 do local b=Drawing.new("Line"); b.Thickness=LINE_THICK; b.Visible=false; pl.box[i]=b end
  for i=1,#LINKS_FULL do local l=Drawing.new("Line"); l.Thickness=LINE_THICK; l.Visible=false; pl.lines[i]=l end
  return pl
end
local function destroyPool(pl)
  if not pl then return end
  for _,ln in ipairs(pl.lines) do pcall(function() ln.Visible=false; ln:Remove() end) end
  for _,ln in ipairs(pl.box)   do pcall(function() ln.Visible=false; ln:Remove() end) end
  for _,q in ipairs(pl.limbs or {}) do pcall(function() q.Visible=false; q:Remove() end) end
  for _,k in ipairs({"head","tracer","name","sub","hpBg","hpFg","armBg","armFg","scan","glow","fill"}) do
    if pl[k] then pcall(function() pl[k].Visible=false; pl[k]:Remove() end) end
  end
end
local function hidePool(pl)
  if not pl then return end
  for _,ln in ipairs(pl.lines) do if ln.Visible then ln.Visible=false end end
  for _,ln in ipairs(pl.box)   do if ln.Visible then ln.Visible=false end end
  for _,q in ipairs(pl.limbs or {}) do if q.Visible then q.Visible=false end end
  for _,k in ipairs({"head","tracer","name","sub","hpBg","hpFg","armBg","armFg","scan","glow","fill"}) do
    if pl[k] and pl[k].Visible then pl[k].Visible=false end
  end
end
local function setV2(o,p,v) local c=o[p]; if c.X~=v.X or c.Y~=v.Y then o[p]=v end end
local function setB(o,p,v)  if o[p]~=v then o[p]=v end end
local function setN(o,p,v)  if o[p]~=v then o[p]=v end end
local function setC(o,c)    if o.Color~=c then o.Color=c end end
local function setT(o,t)    if o.Text~=t then o.Text=t end end

local targets = {}
local function resolveT(m, name, isPlayer)
  local hrp = m:FindFirstChild("HumanoidRootPart")
  local hum = m:FindFirstChildOfClass("Humanoid")
  if not hrp or not hum then return nil end
  local refs = {}
  for j=1,#BONES do refs[j] = m:FindFirstChild(BONES[j]) end
  return { key=m, name=name, isPlayer=isPlayer, hrp=hrp, hum=hum, refs=refs }
end

local function rebuildTargets()
  local new, valid = {}, {}
  for _,p in ipairs(Players:GetPlayers()) do
    if p ~= LP and p.Character then
      local e = resolveT(p.Character, p.Name, true)
      if e then table.insert(new, e); valid[p.Character]=true end
    end
  end
  local dums = workspace:FindFirstChild("Dummies")
  if dums then
    for _,m in ipairs(dums:GetChildren()) do
      if m.ClassName == "Model" then
        local e = resolveT(m, m.Name, false)
        if e then table.insert(new, e); valid[m]=true end
      end
    end
  end
  targets = new
  for k,pl in pairs(pools) do
    if not valid[k] then hidePool(pl); pl.char=nil; pl.boneRefs=nil; pl.boneSizes=nil; table.insert(freePools, pl); pools[k] = nil end
  end
  for k in pairs(DMG_LAST) do if not valid[k] then DMG_LAST[k] = nil end end
end
rebuildTargets()

task.spawn(function()
  while _G.__gwesp_gen == ESP_GEN do
    task.wait(1.0); if _G.__gwesp_gen ~= ESP_GEN then break end
    rebuildTargets()
  end
  for k,pl in pairs(pools) do destroyPool(pl); pools[k] = nil end
  _G.__gw_pools = {}
end)

local espConn
espConn = RS.RenderStepped:Connect(function()
  if _G.__gwesp_gen ~= ESP_GEN then if espConn then espConn:Disconnect() end return end
  if not S.enabled then for _,pl in pairs(pools) do hidePool(pl) end; return end

  local snapshot = targets
  local camPos = Camera.CFrame.Position
  local vs = Camera.ViewportSize
  local tracerFoot = Vector2.new(vs.X*0.5, vs.Y)
  local seen = {}

  local espRayParams, visExcl
  if S.visCheck or S.visHide then
    espRayParams = RaycastParams.new()
    espRayParams.FilterType = Enum.RaycastFilterType.Exclude
    visExcl = {}
    if LP.Character then table.insert(visExcl, LP.Character) end
    local dums = workspace:FindFirstChild("Dummies")
    if dums then table.insert(visExcl, dums) end
    for _,p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(visExcl, p.Character) end end
    espRayParams.FilterDescendantsInstances = visExcl
  end

  for i=1, #snapshot do
    local t = snapshot[i]
    if t then
      local k = t.key; local m = k
      local hrp = t.hrp
      local hum = t.hum
      if m and m.Parent and hrp and hrp.Parent and hum and hum.Health > 0 then
        local dp = hrp.Position - camPos
        local dist = dp.Magnitude
        if dist <= S.maxDist then
          local pl = pools[k]
          seen[k] = true
          if not pl then
            pl = table.remove(freePools)
            if not pl then pl = mkPool() end
            pools[k] = pl
          end
          if pl.char ~= m or not pl.boneSizes then
            pl.char = m
            pl.boneRefs = t.refs
            pl.boneSizes = {}
            for j=1,#t.refs do local r = t.refs[j]; pl.boneSizes[j] = (r and r.Size and r.Size.X) or 1 end
          end
            local refs = pl.boneRefs
            local isPlayer = t.isPlayer
            local hidden = false
            if (S.visCheck or S.visHide) and espRayParams then
              local hit = workspace:Raycast(camPos, hrp.Position - camPos, espRayParams)
              hidden = hit ~= nil
            end
            if hidden and S.visHide then hidePool(pl); seen[k] = nil
            else
            local cols
            if hidden then cols = S.colHidden
            elseif A.lockedChar == m then cols = S.colLocked
            elseif isPlayer then cols = S.colPlayer
            else cols = S.colBot end
            local cSkel=tC(cols.skel); local cHead=tC(cols.head)
            local cBox=tC(cols.box);   local cTrac=tC(cols.tracer); local cName=tC(cols.name)
            if S.chamMode and S.chamMode ~= "Off" then
              local now = os.clock(); local seed = hashSeed(m)
              cSkel = chamColor(S.chamMode, cSkel, seed, now)
              cHead = chamColor(S.chamMode, cHead, seed + 0.5, now)
              cBox  = chamColor(S.chamMode, cBox,  seed + 1.0, now)
              cTrac = chamColor(S.chamMode, cTrac, seed + 1.5, now)
            end
            local headOnly = dist > S.lodHeadOnly
            local noLimbs  = dist > S.lodNoLimbs

            local pts = {}
            local needed = headOnly and {Head=1} or (noLimbs and BONES_CORE or BONES_FULL)
            for _, idx in pairs(needed) do
              local part = refs[idx]
              if part and part.Parent then
                local sp, onS = W2S(part.Position)
                if onS then pts[idx] = sp end
              end
            end

            if S.skel and not headOnly then
              local links = noLimbs and LINKS_CORE or LINKS_FULL
              local skThick = LINE_THICK
              if S.chamMode == "Pulse" or S.chamMode == "Plasma" then
                skThick = LINE_THICK + 1 + math.sin(os.clock()*5 + hashSeed(m)) * 1
              elseif S.chamMode == "Fire" then
                skThick = LINE_THICK + 1 + (math.sin(os.clock()*12 + hashSeed(m)*3)*0.5+0.5) * 1.5
              end
              for j=1,#LINKS_FULL do
                local lk = LINKS_FULL[j]; local ln = pl.lines[j]
                if j <= #links then
                  local a,b = pts[lk[1]], pts[lk[2]]
                  if a and b then setV2(ln,"From",a); setV2(ln,"To",b); setC(ln,cSkel); setN(ln,"Thickness",skThick); setB(ln,"Visible",true)
                  else setB(ln,"Visible",false) end
                else setB(ln,"Visible",false) end
              end
            else for j=1,#LINKS_FULL do setB(pl.lines[j],"Visible",false) end end

            if S.head then
              local hpx = pts[1]
              if not hpx then local hp=refs[1]; if hp and hp.Parent then local sp,onS=W2S(hp.Position); if onS then hpx=sp end end end
              if hpx then
                local r = math.clamp(S.headDiv/dist, S.headMin, S.headMax)
                setV2(pl.head,"Position",hpx)
                setN(pl.head,"Radius", r)
                setC(pl.head,cHead); setB(pl.head,"Visible",true)
                if S.halo and S.chamMode and S.chamMode ~= "Off" then
                  local p = 0.5 + 0.3 * math.sin(os.clock()*4 + hashSeed(m))
                  local radMult = S.chamMode == "Glow" and 2.0 or 1.5
                  setV2(pl.glow,"Position",hpx)
                  setN(pl.glow,"Radius", r * (radMult + p))
                  setC(pl.glow,cHead); pl.glow.Transparency = 0.3 + p * 0.3; setB(pl.glow,"Visible",true)
                else setB(pl.glow,"Visible",false) end
              else setB(pl.head,"Visible",false); setB(pl.glow,"Visible",false) end
            else setB(pl.head,"Visible",false); setB(pl.glow,"Visible",false) end

            local silhouette = nil
            if not headOnly then
              local hpxS=pts[1]; local lfS=pts[12]; local rfS=pts[15]
              local fpxS
              if lfS and rfS then fpxS = Vector2.new((lfS.X+rfS.X)*0.5, math.max(lfS.Y,rfS.Y))
              elseif lfS then fpxS = lfS elseif rfS then fpxS = rfS end
              if hpxS and fpxS then
                local h = fpxS.Y - hpxS.Y
                if h > 4 then
                  local w = h * S.boxWRatio
                  local cx = (hpxS.X + fpxS.X) * 0.5
                  silhouette = { top = hpxS.Y - S.boxPad, bot = fpxS.Y + S.boxPad, l = cx - w*0.5, r = cx + w*0.5 }
                end
              end
            end

            setB(pl.fill,"Visible",false)
            local fillAlpha = S.chamFill
            if S.chamMode == "Solid" then fillAlpha = 1 end
            if fillAlpha > 0 and not headOnly then
              local camFwd = Camera.CFrame.LookVector
              for j=1,#LINKS_FULL do
                local lk = LINKS_FULL[j]; local q = pl.limbs[j]
                local pa, pb = refs[lk[1]], refs[lk[2]]
                if pa and pa.Parent and pb and pb.Parent then
                  local A, B = pa.Position, pb.Position
                  local dir = B - A
                  if dir.Magnitude > 0.05 then
                    local perp = dir:Cross(camFwd)
                    if perp.Magnitude > 0.001 then
                      perp = perp.Unit
                      local sizes = pl.boneSizes or {}
                      local w = math.min(sizes[lk[1]] or 1, sizes[lk[2]] or 1) * 0.45
                      local c1, v1 = W2S(A + perp * w)
                      local c2, v2 = W2S(A - perp * w)
                      local c3, v3 = W2S(B - perp * w)
                      local c4, v4 = W2S(B + perp * w)
                      if v1 and v2 and v3 and v4 then
                        setV2(q,"PointA",c1); setV2(q,"PointB",c2); setV2(q,"PointC",c3); setV2(q,"PointD",c4)
                        setC(q, cBox)
                        q.Transparency = 1 - fillAlpha
                        setB(q,"Visible",true)
                      else setB(q,"Visible",false) end
                    else setB(q,"Visible",false) end
                  else setB(q,"Visible",false) end
                else setB(q,"Visible",false) end
              end
            else for j=1,#LINKS_FULL do setB(pl.limbs[j],"Visible",false) end end

            if S.box and silhouette then
              local top, bot, l, r = silhouette.top, silhouette.bot, silhouette.l, silhouette.r
              do
                  setV2(pl.box[1],"From",Vector2.new(l,top)); setV2(pl.box[1],"To",Vector2.new(r,top)); setC(pl.box[1],cBox); setB(pl.box[1],"Visible",true)
                  setV2(pl.box[2],"From",Vector2.new(r,top)); setV2(pl.box[2],"To",Vector2.new(r,bot)); setC(pl.box[2],cBox); setB(pl.box[2],"Visible",true)
                  setV2(pl.box[3],"From",Vector2.new(r,bot)); setV2(pl.box[3],"To",Vector2.new(l,bot)); setC(pl.box[3],cBox); setB(pl.box[3],"Visible",true)
                  setV2(pl.box[4],"From",Vector2.new(l,bot)); setV2(pl.box[4],"To",Vector2.new(l,top)); setC(pl.box[4],cBox); setB(pl.box[4],"Visible",true)
                  setB(pl.scan,"Visible",false)
              end
            else for i=1,4 do setB(pl.box[i],"Visible",false) end; setB(pl.scan,"Visible",false) end

            if S.tracer then
              local tp = refs[2] or hrp
              if tp and tp.Parent then
                local sp, onS = W2S(tp.Position)
                if onS then setV2(pl.tracer,"From",tracerFoot); setV2(pl.tracer,"To",sp); setC(pl.tracer,cTrac); setB(pl.tracer,"Visible",true)
                else setB(pl.tracer,"Visible",false) end
              end
            else setB(pl.tracer,"Visible",false) end

            local curHp = hum.Health
            local okA, curArm = pcall(function() return m:GetAttribute("Armor") end)
            curArm = (okA and curArm) or 0
            local prev = DMG_LAST[k]
            if prev then
              local hpLoss = math.max(0, prev.hp - curHp)
              local armLoss = math.max(0, prev.arm - curArm)
              local headScreen = pts[1]
              if not headScreen then
                local hp2 = refs[1]
                if hp2 and hp2.Parent then local sp,onS=W2S(hp2.Position); if onS then headScreen = sp end end
              end
              if headScreen then
                if hpLoss >= 1 then spawnDamage(hpLoss, headScreen, false, k) end
                if armLoss >= 1 then spawnDamage(armLoss, headScreen + Vector2.new(0, 18), true, k) end
              end
            end
            DMG_LAST[k] = { hp = curHp, arm = curArm }

            if (S.hpBar or S.armBar) and not headOnly then
              local hpx=pts[1]; local lf=pts[12]; local rf=pts[15]
              local fpx
              if lf and rf then fpx = Vector2.new((lf.X+rf.X)*0.5, math.max(lf.Y,rf.Y))
              elseif lf then fpx = lf elseif rf then fpx = rf end
              if hpx and fpx then
                local h = fpx.Y - hpx.Y
                if h > 8 then
                  local w = h * S.boxWRatio
                  local cx = (hpx.X + fpx.X) * 0.5
                  local top = hpx.Y - S.boxPad; local bot = fpx.Y + S.boxPad
                  local l = cx - w*0.5
                  local barX = l - 7
                  if S.hpBar then
                    local hpPct = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
                    setV2(pl.hpBg,"From",Vector2.new(barX, top)); setV2(pl.hpBg,"To",Vector2.new(barX, bot)); setB(pl.hpBg,"Visible",true)
                    local hpTop = bot - (bot - top) * hpPct
                    setV2(pl.hpFg,"From",Vector2.new(barX, hpTop)); setV2(pl.hpFg,"To",Vector2.new(barX, bot))
                    local ch,cl = S.colHpHigh, S.colHpLow
                    setC(pl.hpFg, Color3.new(cl[1]+(ch[1]-cl[1])*hpPct, cl[2]+(ch[2]-cl[2])*hpPct, cl[3]+(ch[3]-cl[3])*hpPct)); setB(pl.hpFg,"Visible",true)
                  else setB(pl.hpBg,"Visible",false); setB(pl.hpFg,"Visible",false) end
                  if S.armBar then
                    local okA, armor = pcall(function() return m:GetAttribute("Armor") end)
                    if okA and armor and armor > 0 then
                      local armX = barX - 6
                      local armPct = math.clamp(armor / S.maxArmor, 0, 1)
                      setV2(pl.armBg,"From",Vector2.new(armX, top)); setV2(pl.armBg,"To",Vector2.new(armX, bot)); setB(pl.armBg,"Visible",true)
                      local armTop = bot - (bot - top) * armPct
                      setV2(pl.armFg,"From",Vector2.new(armX, armTop)); setV2(pl.armFg,"To",Vector2.new(armX, bot)); setC(pl.armFg, tC(S.colArmor)); setB(pl.armFg,"Visible",true)
                    else setB(pl.armBg,"Visible",false); setB(pl.armFg,"Visible",false) end
                  else setB(pl.armBg,"Visible",false); setB(pl.armFg,"Visible",false) end
                else
                  setB(pl.hpBg,"Visible",false); setB(pl.hpFg,"Visible",false); setB(pl.armBg,"Visible",false); setB(pl.armFg,"Visible",false)
                end
              end
            else
              setB(pl.hpBg,"Visible",false); setB(pl.hpFg,"Visible",false); setB(pl.armBg,"Visible",false); setB(pl.armFg,"Visible",false)
            end

            if S.name and not headOnly then
              local hpx = pts[1]
              if not hpx then local hp=refs[1]; if hp and hp.Parent then local sp,onS=W2S(hp.Position); if onS then hpx=sp end end end
              if hpx then
                local r = math.clamp(S.headDiv/dist, S.headMin, S.headMax)
                setV2(pl.name, "Position", Vector2.new(hpx.X, hpx.Y - r - 20))
                setT(pl.name, t.name)
                setC(pl.name, cName)
                setB(pl.name, "Visible", true)
                setV2(pl.sub, "Position", Vector2.new(hpx.X, hpx.Y - r - 7))
                setT(pl.sub, string.format("%dm", math.floor(dist)))
                setC(pl.sub, cName)
                setB(pl.sub, "Visible", true)
              else setB(pl.name,"Visible",false); setB(pl.sub,"Visible",false) end
            else setB(pl.name,"Visible",false); setB(pl.sub,"Visible",false) end
            end
        else local pl2 = pools[k]; if pl2 then hidePool(pl2) end end
      else local pl2 = pools[k]; if pl2 then hidePool(pl2) end end
    end
  end
  for k,pl in pairs(pools) do if not seen[k] then hidePool(pl) end end
end)

if _G.__gwaim_conns then
  for _,c in pairs(_G.__gwaim_conns) do pcall(function() c:Disconnect() end) end
end
_G.__gwaim_conns = {}
if _G.__gwaim_drawFov then pcall(function() _G.__gwaim_drawFov:Remove() end) end
if _G.__gwaim_drawCross then for _,d in ipairs(_G.__gwaim_drawCross) do pcall(function() d:Remove() end) end end

local fov = Drawing.new("Circle")
fov.Thickness = A.fovThick; fov.NumSides = 48; fov.Filled = A.fovFilled
fov.Color = Color3.new(A.fovColor[1], A.fovColor[2], A.fovColor[3])
fov.Transparency = A.fovOpacity; fov.Visible = false
_G.__gwaim_drawFov = fov

local cross = {}
for i=1,4 do
  local l = Drawing.new("Line"); l.Thickness = A.crossThick
  l.Color = Color3.new(A.crossColor[1],A.crossColor[2],A.crossColor[3]); l.Visible = false
  cross[i] = l
end
_G.__gwaim_drawCross = cross

local function inputName(input)
  local n
  pcall(function()
    local kc = input.KeyCode
    if kc and typeof(kc) == "EnumItem" and kc ~= Enum.KeyCode.Unknown then n = kc.Name end
  end)
  if n then return n end
  pcall(function()
    local ui = input.UserInputType
    if ui and typeof(ui) == "EnumItem" then n = ui.Name end
  end)
  return n
end

_G.__gwaim_conns.hk1 = UIS.InputBegan:Connect(function(input, gp)
  if _G.__gwaim_gen ~= AIM_GEN then return end
  local name = inputName(input)
  if name == "MouseButton1" then _G.__gw_lastShot = os.clock() end
  if A.hotkeyMode == "toggle" and name == A.hotkeyKey then A.toggleOn = not A.toggleOn end
end)

local function hotkeyActive()
  if A.hotkeyMode == "always" then return true end
  if A.hotkeyMode == "toggle" then return A.toggleOn end
  local k = A.hotkeyKey
  if k == "MouseButton2" then return ismouse2pressed and ismouse2pressed() end
  if k == "MouseButton1" then return ismouse1pressed and ismouse1pressed() end
  return UIS:IsKeyDown(Enum.KeyCode[k] or Enum.KeyCode.Unknown)
end

local function aimTargets()
  local list = {}
  if A.targets == "Players" or A.targets == "Both" then
    for _,p in ipairs(Players:GetPlayers()) do
      if p ~= LP and p.Character then table.insert(list, p.Character) end
    end
  end
  if A.targets == "Bots" or A.targets == "Both" then
    local dums = workspace:FindFirstChild("Dummies")
    if dums then
      for _,m in ipairs(dums:GetChildren()) do
        if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then table.insert(list, m) end
      end
    end
  end
  return list
end

local function getPart(char)
  if A.part == "Closest" then
    local vs = Camera.ViewportSize
    local cur = Vector2.new(vs.X*0.5, vs.Y*0.5)
    local best, bestD
    for _,bn in ipairs({"Head","UpperTorso","HumanoidRootPart"}) do
      local p = char:FindFirstChild(bn)
      if p then
        local sp, onS = W2S(p.Position)
        if onS then local d = (sp-cur).Magnitude; if not bestD or d < bestD then best, bestD = p, d end end
      end
    end
    return best
  end
  return char:FindFirstChild(A.part)
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function losVisible(part)
  if not A.losCheck then return true end
  local excl = { LP.Character }
  local dums = workspace:FindFirstChild("Dummies")
  if dums then table.insert(excl, dums) end
  for _,p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(excl, p.Character) end end
  rayParams.FilterDescendantsInstances = excl
  local hit = workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, rayParams)
  return hit == nil
end

_G.__gwaim_conns.render = RS.RenderStepped:Connect(function()
  if _G.__gwaim_gen ~= AIM_GEN then
    pcall(function() _G.__gwaim_conns.render:Disconnect() end)
    fov.Visible = false
    for _,l in ipairs(cross) do l.Visible = false end
    return
  end
  local vs = Camera.ViewportSize
  local center = Vector2.new(vs.X*0.5, vs.Y*0.5)

  if A.fovShow then
    local camFovRad = math.rad(Camera.FieldOfView)
    local pxRadius = math.tan(math.rad(A.fov)) / math.tan(camFovRad*0.5) * (vs.Y*0.5)
    fov.Position = center; fov.Radius = math.max(2, pxRadius)
    fov.Color = Color3.new(A.fovColor[1], A.fovColor[2], A.fovColor[3])
    fov.Thickness = A.fovThick; fov.Filled = A.fovFilled; fov.Transparency = A.fovOpacity
    fov.Visible = true
  else fov.Visible = false end

  local now = os.clock()
  local reactBoost = (S.crossReact and FX.reactUntil > now) and 6 or 0
  if A.crossShow then
    local col = Color3.new(A.crossColor[1],A.crossColor[2],A.crossColor[3])
    local sz, gap = A.crossSize, A.crossGap + reactBoost
    cross[1].From = Vector2.new(center.X - sz - gap, center.Y); cross[1].To = Vector2.new(center.X - gap, center.Y)
    cross[2].From = Vector2.new(center.X + gap, center.Y);      cross[2].To = Vector2.new(center.X + sz + gap, center.Y)
    cross[3].From = Vector2.new(center.X, center.Y - sz - gap); cross[3].To = Vector2.new(center.X, center.Y - gap)
    cross[4].From = Vector2.new(center.X, center.Y + gap);      cross[4].To = Vector2.new(center.X, center.Y + sz + gap)
    for _,l in ipairs(cross) do l.Color = col; l.Thickness = A.crossThick; l.Visible = true end
  else for _,l in ipairs(cross) do l.Visible = false end end

  if S.hitmark and FX.hmUntil > now then
    local s, g = 12, 5
    FX.hm[1].From = Vector2.new(center.X - s - g, center.Y - s - g); FX.hm[1].To = Vector2.new(center.X - g, center.Y - g)
    FX.hm[2].From = Vector2.new(center.X + g, center.Y - g);         FX.hm[2].To = Vector2.new(center.X + s + g, center.Y - s - g)
    FX.hm[3].From = Vector2.new(center.X - s - g, center.Y + s + g); FX.hm[3].To = Vector2.new(center.X - g, center.Y + g)
    FX.hm[4].From = Vector2.new(center.X + g, center.Y + g);         FX.hm[4].To = Vector2.new(center.X + s + g, center.Y + s + g)
    for _,l in ipairs(FX.hm) do l.Color = tC(S.colHit); l.Visible = true end
  else for _,l in ipairs(FX.hm) do l.Visible = false end end

  for _,slot in ipairs(FX.nums) do
    local age = now - slot.start
    if age >= 0 and age < slot.duration then
      local t = age / slot.duration
      local ease = 1 - (1-t)*(1-t)
      slot.text.Position = Vector2.new(slot.basePos.X + slot.driftX * ease, slot.basePos.Y - ease*32)
      slot.text.Text = tostring(math.floor(slot.damage))
      slot.text.Color = slot.color
      slot.text.Transparency = math.max(0, 1 - math.max(0, (t - 0.55)) / 0.45)
      slot.text.Visible = true
    else
      slot.text.Visible = false
    end
  end

  if LP.Character then
    local hum = LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then
      local curHp = hum.Health
      local okA, curArm = pcall(function() return LP.Character:GetAttribute("Armor") end)
      curArm = (okA and curArm) or 0
      if _G.__gw_lpHp >= 0 then
        local loss = math.max(0, _G.__gw_lpHp - curHp) + math.max(0, _G.__gw_lpArm - curArm)
        if loss >= 1 and curHp > 0 and S.hitDir then
          local hrp = LP.Character:FindFirstChild("HumanoidRootPart")
          if hrp then spawnHitDir(findAttacker(hrp.Position)) end
        end
      end
      _G.__gw_lpHp = curHp; _G.__gw_lpArm = curArm
    end
  end

  local hdCol = tC(S.colHitDir)
  for _,slot in ipairs(HD.slots) do
    local age = now - slot.start
    if age >= 0 and age < slot.duration then
      local t = age / slot.duration
      local alpha = math.max(0, 1 - math.max(0, (t - 0.5)) / 0.5)
      local R = 140
      local dx = math.sin(slot.angle); local dy = -math.cos(slot.angle)
      local cx, cy = center.X + dx*R, center.Y + dy*R
      local len = 22
      local legA = slot.angle + math.rad(135)
      local legB = slot.angle - math.rad(135)
      slot.a.From = Vector2.new(cx, cy); slot.a.To = Vector2.new(cx + math.sin(legA)*len, cy - math.cos(legA)*len)
      slot.b.From = Vector2.new(cx, cy); slot.b.To = Vector2.new(cx + math.sin(legB)*len, cy - math.cos(legB)*len)
      slot.a.Color = hdCol; slot.b.Color = hdCol
      slot.a.Transparency = alpha; slot.b.Transparency = alpha
      slot.a.Visible = true; slot.b.Visible = true
    else
      slot.a.Visible = false; slot.b.Visible = false
    end
  end

  if not A.enabled or not hotkeyActive() then A.lockedChar = nil; return end

  local cf = Camera.CFrame
  local camPos = cf.Position
  local lookV = cf.LookVector
  local cosFov = math.cos(math.rad(A.fov))

  local best, bestDot, bestPart
  local function tryC(c)
    if not c or not c.Parent then return end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    local partName = (A.part == "Closest") and "Head" or A.part
    local p = c:FindFirstChild(partName) or c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart")
    if not p then return end
    local to = p.Position - camPos
    local dist = to.Magnitude
    if dist == 0 or dist > A.maxDist then return end
    local dot = lookV:Dot(to / dist)
    if dot < cosFov then return end
    if A.losCheck and not losVisible(p) then return end
    if not bestDot or dot > bestDot then best, bestDot, bestPart = c, dot, p end
  end
  if A.targets == "Players" or A.targets == "Both" then
    for _,p in ipairs(Players:GetPlayers()) do if p ~= LP and p.Character then tryC(p.Character) end end
  end
  if A.targets == "Bots" or A.targets == "Both" then
    local dums = workspace:FindFirstChild("Dummies")
    if dums then for _,m in ipairs(dums:GetChildren()) do tryC(m) end end
  end
  if not best then A.lockedChar = nil; return end
  A.lockedChar = best

  local pos = bestPart.Position
  if A.prediction > 0 then
    local okv, vel = pcall(function() return bestPart.AssemblyLinearVelocity end)
    if okv and vel then pos = pos + vel * A.prediction end
  end
  local sp, onS = WorldToScreen(pos)
  if not onS then return end
  local dx = (sp.X - center.X) * A.smoothness
  local dy = (sp.Y - center.Y) * A.smoothness
  if math.abs(dx) < 0.5 and math.abs(dy) < 0.5 then return end
  pcall(mousemoverel, dx, dy)
end)

_G.__gwsilent_gen = (_G.__gwsilent_gen or 0) + 1
local SILENT_GEN = _G.__gwsilent_gen
local TirArme
pcall(function()
  local RSs = game:GetService("ReplicatedStorage")
  local R = RSs:FindFirstChild("Remotes")
  TirArme = R and R:FindFirstChild("TirArme")
end)
local silentState = { lastFire = 0, numeroTir = math.random(1, 1e6), mouseWas = false }

local function silentPick()
  local cf = Camera.CFrame
  local camPos = cf.Position
  local lookV = cf.LookVector
  local cosFov = math.cos(math.rad(math.max(1, A.silentFov)))
  local best, bestDot
  local function tryC(c)
    if not c or not c.Parent then return end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    local hd = c:FindFirstChild("Head")
    if not hd then return end
    local to = hd.Position - camPos
    local d = to.Magnitude
    if d == 0 or d > (A.maxDist or 800) then return end
    local dot = lookV:Dot(to / d)
    if dot < cosFov then return end
    if not bestDot or dot > bestDot then best, bestDot = c, dot end
  end
  if A.silentTargets == "Players" or A.silentTargets == "Both" then
    for _,p in ipairs(Players:GetPlayers()) do if p ~= LP and p.Character then tryC(p.Character) end end
  end
  if A.silentTargets == "Bots" or A.silentTargets == "Both" then
    local dums = workspace:FindFirstChild("Dummies")
    if dums then for _,m in ipairs(dums:GetChildren()) do tryC(m) end end
  end
  return best
end

local function silentFire(targetChar)
  if not TirArme then return end
  local hbName = A.silentPart or "Head"
  local hitPart = targetChar:FindFirstChild(hbName) or targetChar:FindFirstChild("Head") or targetChar:FindFirstChild("HumanoidRootPart")
  if not hitPart then return end
  local hitPos = hitPart.Position
  if A.prediction and A.prediction > 0 then
    local ok, vel = pcall(function() return hitPart.AssemblyLinearVelocity end)
    if ok and vel then hitPos = hitPos + vel * A.prediction end
  end
  local me = LP.Character
  local myHead = me and me:FindFirstChild("Head")
  local origin = myHead and myHead.Position or Camera.CFrame.Position
  local diff = hitPos - origin
  if diff.Magnitude == 0 then return end
  local dir = diff.Unit
  local camOrigin = Camera.CFrame.Position
  local regard = Camera.CFrame.LookVector
  silentState.numeroTir = silentState.numeroTir + 1
  pcall(function()
    TirArme:FireServer(origin, dir, targetChar, hbName, hitPos, nil, {}, nil, nil, silentState.numeroTir, camOrigin, dir, hitPos, regard)
  end)
end

_G.__gwaim_conns.silent = RS.RenderStepped:Connect(function()
  if _G.__gwsilent_gen ~= SILENT_GEN then
    pcall(function() _G.__gwaim_conns.silent:Disconnect() end)
    return
  end
  if not A.silent then silentState.mouseWas = false; return end
  local now = tick()
  local down
  if A.silentKey == "MouseButton1" then down = ismouse1pressed()
  elseif A.silentKey == "MouseButton2" then down = ismouse2pressed()
  else
    local kc = Enum.KeyCode[A.silentKey]
    down = kc and UIS:IsKeyDown(kc) or false
  end
  local fireNow = false
  if A.silentMode == "Click" then
    if down and not silentState.mouseWas and (now - silentState.lastFire) >= (A.silentMinGap or 0.08) then fireNow = true end
  else
    if down and (now - silentState.lastFire) >= (A.silentMinGap or 0.08) then fireNow = true end
  end
  silentState.mouseWas = down
  if fireNow then
    local t = silentPick()
    if t then silentFire(t); silentState.lastFire = now end
  end
end)

local function c3(t) return Color3.new(t[1],t[2],t[3]) end
local function fromC3(c) return {c.R, c.G, c.B} end
local AIM_MODES  = {"hold","toggle","always"}
local AIM_PARTS  = {"Head","UpperTorso","HumanoidRootPart","Closest"}
local AIM_WHO    = {"Players","Bots","Both"}
local AIM_HKEYS  = {"MouseButton2","MouseButton1","LeftShift","LeftAlt","E","F","Q","C","X"}

pcall(function() UI.RemoveTab("pHook GW") end)
UI.AddTab("pHook GW", function(t)
  local brand = t:Section("pHook GW v0.8.0 - by puredevboss", "")
  brand:Text("github.com/puredevboss/pHook-GW")

  local aim = t:Section("Aim", "Left")
  aim:Toggle("aim_en","Enabled",A.enabled,function(v) A.enabled=v end)
  aim:Combo("aim_mode","Hotkey Mode",AIM_MODES,function(v)
    if type(v)=="number" then A.hotkeyMode=AIM_MODES[v+1] or "hold"
    elseif type(v)=="string" then A.hotkeyMode=v end
  end)
  aim:Combo("aim_part","Target Part",AIM_PARTS,function(v)
    if type(v)=="number" then A.part=AIM_PARTS[v+1] or "Head"
    elseif type(v)=="string" then A.part=v end
  end)
  aim:Combo("aim_who","Targets",AIM_WHO,function(v)
    if type(v)=="number" then A.targets=AIM_WHO[v+1] or "Both"
    elseif type(v)=="string" then A.targets=v end
  end)
  aim:Combo("aim_hk","Hotkey",AIM_HKEYS,function(v)
    if type(v)=="number" then A.hotkeyKey=AIM_HKEYS[v+1] or "MouseButton2"
    elseif type(v)=="string" then A.hotkeyKey=v end
  end)
  aim:Toggle("aim_sticky","Sticky Target",A.sticky,function(v) A.sticky=v end)
  aim:Toggle("aim_los","LOS Check (coming soon)",A.losCheck,function(v) A.losCheck=v end)
  aim:SliderFloat("aim_smooth","Smoothness",0.05,1.0,A.smoothness,function(v) A.smoothness=v end)
  aim:SliderFloat("aim_pred","Prediction (sec)",0,0.5,A.prediction,function(v) A.prediction=v end)
  aim:SliderInt("aim_dist","Max Distance",100,2000,A.maxDist,function(v) A.maxDist=v end)

  local sa = t:Section("Silent Aim (prob doesnt work yet)", "Left")
  sa:Toggle("sa_en","Enabled",A.silent,function(v) A.silent=v end)
  local SA_PARTS = {"Head","UpperTorso","HumanoidRootPart"}
  sa:Combo("sa_part","Hitbox",SA_PARTS,function(v)
    if type(v)=="number" then A.silentPart=SA_PARTS[v+1] or "Head"
    elseif type(v)=="string" then A.silentPart=v end
  end)
  local SA_MODES = {"Click","Auto"}
  sa:Combo("sa_mode","Mode",SA_MODES,function(v)
    if type(v)=="number" then A.silentMode=SA_MODES[v+1] or "Click"
    elseif type(v)=="string" then A.silentMode=v end
  end)
  local SA_KEYS = {"MouseButton1","MouseButton2","LeftShift","LeftAlt","E","F","Q","C","X"}
  sa:Combo("sa_key","Trigger",SA_KEYS,function(v)
    if type(v)=="number" then A.silentKey=SA_KEYS[v+1] or "MouseButton1"
    elseif type(v)=="string" then A.silentKey=v end
  end)
  sa:Combo("sa_who","Targets",AIM_WHO,function(v)
    if type(v)=="number" then A.silentTargets=AIM_WHO[v+1] or "Players"
    elseif type(v)=="string" then A.silentTargets=v end
  end)
  sa:SliderInt("sa_fov","FOV (degrees)",1,180,A.silentFov,function(v) A.silentFov=v end)
  sa:SliderFloat("sa_gap","Min Gap (sec)",0.02,0.5,A.silentMinGap,function(v) A.silentMinGap=v end)

  local fv = t:Section("FOV", "Left")
  fv:Toggle("aim_fovShow","Show FOV Circle",A.fovShow,function(v) A.fovShow=v end)
  fv:SliderInt("aim_fov","FOV (degrees)",1,90,A.fov,function(v) A.fov=v end)
  fv:SliderInt("aim_fovThick","Thickness",1,5,A.fovThick,function(v) A.fovThick=v end)
  fv:Toggle("aim_fovFill","Filled",A.fovFilled,function(v) A.fovFilled=v end)
  fv:SliderFloat("aim_fovOp","Opacity",0,1,A.fovOpacity,function(v) A.fovOpacity=v end)

  local cr = t:Section("Crosshair", "Left")
  cr:Toggle("aim_crossShow","Show Crosshair",A.crossShow,function(v) A.crossShow=v end)
  cr:SliderInt("aim_crossSize","Size",2,30,A.crossSize,function(v) A.crossSize=v end)
  cr:SliderInt("aim_crossGap","Gap",0,20,A.crossGap,function(v) A.crossGap=v end)
  cr:SliderInt("aim_crossThick","Thickness",1,5,A.crossThick,function(v) A.crossThick=v end)
  cr:Toggle("fx_react","Reactive on hit",S.crossReact,function(v) S.crossReact=v end)
  cr:Toggle("fx_hm","Hit Markers",S.hitmark,function(v) S.hitmark=v end)
  cr:Toggle("fx_dmg","Damage Numbers",S.dmgNum,function(v) S.dmgNum=v end)
  cr:Toggle("fx_hd","Hit Direction",S.hitDir,function(v) S.hitDir=v end)

  local esp = t:Section("ESP", "Right")
  esp:Toggle("gw_enabled","Enabled",S.enabled,function(v) S.enabled=v end)
  esp:Toggle("gw_skel","Skeleton",S.skel,function(v) S.skel=v end)
  esp:Toggle("gw_head","Head Circle",S.head,function(v) S.head=v end)
  esp:Toggle("gw_halo","Head Halo",S.halo,function(v) S.halo=v end)
  esp:Toggle("gw_box","Box",S.box,function(v) S.box=v end)
  esp:Toggle("gw_name","Name Tag",S.name,function(v) S.name=v end)
  esp:Toggle("gw_hpbar","Health Bar",S.hpBar,function(v) S.hpBar=v end)
  esp:Toggle("gw_armbar","Armor Bar",S.armBar,function(v) S.armBar=v end)
  esp:Toggle("gw_tracer","Tracer",S.tracer,function(v) S.tracer=v end)
  local CHAM_MODES = {"Off","Solid","Pulse","Rainbow","Glow","Plasma","Fire","Crystal","Disco","Ice","Toxic","Chroma","Neon"}
  esp:Toggle("gw_chamon","Chams",S.chamMode ~= "Off",function(v)
    if v and S.chamMode == "Off" then S.chamMode = "Solid"
    elseif not v then S.chamMode = "Off" end
  end)
  esp:Combo("gw_cham","Cham Style",CHAM_MODES,function(v)
    if type(v) == "number" then S.chamMode = CHAM_MODES[v+1] or "Off"
    else S.chamMode = v end
  end)
  esp:SliderInt("gw_maxd","Max Distance",100,2000,S.maxDist,function(v) S.maxDist=v end)
  esp:Toggle("gw_vis","Visibility Check (coming soon)",S.visCheck,function(v) S.visCheck=v end)
  esp:Toggle("gw_vishide","Hide Occluded (coming soon)",S.visHide,function(v) S.visHide=v end)

  local cc = t:Section("Colors", "Right")
  cc:ColorPicker("gw_cb","Bot",c3(S.colBot.skel),function(c)
    local col = fromC3(c); S.colBot.skel=col; S.colBot.head=col; S.colBot.box=col; S.colBot.tracer=col
  end)
  cc:ColorPicker("gw_cp","Player",c3(S.colPlayer.skel),function(c)
    local col = fromC3(c); S.colPlayer.skel=col; S.colPlayer.head=col; S.colPlayer.box=col; S.colPlayer.tracer=col
  end)
  cc:ColorPicker("gw_cl","Locked",c3(S.colLocked.skel),function(c)
    local col = fromC3(c); S.colLocked.skel=col; S.colLocked.head=col; S.colLocked.box=col; S.colLocked.tracer=col
  end)
  cc:ColorPicker("gw_ch","Hidden",c3(S.colHidden.skel),function(c)
    local col = fromC3(c); S.colHidden.skel=col; S.colHidden.head=col; S.colHidden.box=col; S.colHidden.tracer=col
  end)
  cc:ColorPicker("gw_cn","Name Tag",c3(S.colBot.name),function(c)
    local col = fromC3(c); S.colBot.name=col; S.colPlayer.name=col; S.colLocked.name=col
  end)
  cc:ColorPicker("gw_chh","HP Bar High",c3(S.colHpHigh),function(c) S.colHpHigh=fromC3(c) end)
  cc:ColorPicker("gw_chl","HP Bar Low",c3(S.colHpLow),function(c) S.colHpLow=fromC3(c) end)
  cc:ColorPicker("gw_car","Armor Bar",c3(S.colArmor),function(c) S.colArmor=fromC3(c) end)
  cc:ColorPicker("gw_cht","Hit Marker",c3(S.colHit),function(c) S.colHit=fromC3(c) end)
  cc:ColorPicker("gw_cdh","Damage (HP)",c3(S.colDmgHp),function(c) S.colDmgHp=fromC3(c) end)
  cc:ColorPicker("gw_cda","Damage (Armor)",c3(S.colDmgArm),function(c) S.colDmgArm=fromC3(c) end)
  cc:ColorPicker("gw_chd","Hit Direction",c3(S.colHitDir),function(c) S.colHitDir=fromC3(c) end)
end)

if _G.__gw_logo_p   then pcall(function() _G.__gw_logo_p:Remove() end) end
if _G.__gw_logo_h   then pcall(function() _G.__gw_logo_h:Remove() end) end
if _G.__gw_logo_sub then pcall(function() _G.__gw_logo_sub:Remove() end) end

local vs = Camera.ViewportSize
local cx = vs.X * 0.5

_G.__gw_logo_p = Drawing.new("Text")
_G.__gw_logo_p.Text = "p"
_G.__gw_logo_p.Size = 22
_G.__gw_logo_p.Center = false
_G.__gw_logo_p.Outline = true
_G.__gw_logo_p.Font = 2
_G.__gw_logo_p.Color = Color3.fromRGB(255, 90, 170)
_G.__gw_logo_p.Position = Vector2.new(cx - 32, 6)
_G.__gw_logo_p.Visible = true

_G.__gw_logo_h = Drawing.new("Text")
_G.__gw_logo_h.Text = "Hook"
_G.__gw_logo_h.Size = 22
_G.__gw_logo_h.Center = false
_G.__gw_logo_h.Outline = true
_G.__gw_logo_h.Font = 2
_G.__gw_logo_h.Color = Color3.new(1, 1, 1)
_G.__gw_logo_h.Position = Vector2.new(cx - 18, 6)
_G.__gw_logo_h.Visible = true

_G.__gw_logo_sub = Drawing.new("Text")
_G.__gw_logo_sub.Text = "guild wars"
_G.__gw_logo_sub.Size = 11
_G.__gw_logo_sub.Center = true
_G.__gw_logo_sub.Outline = true
_G.__gw_logo_sub.Font = 2
_G.__gw_logo_sub.Color = Color3.fromRGB(170, 170, 180)
_G.__gw_logo_sub.Transparency = 0.8
_G.__gw_logo_sub.Position = Vector2.new(cx, 30)
_G.__gw_logo_sub.Visible = true

_G.__gw_logo = _G.__gw_logo_p

_G.__gw_sig = { esp = ESP_GEN, aim = AIM_GEN, silent = SILENT_GEN, src = "https://raw.githubusercontent.com/puredevboss/pHook-GW/main/main.lua" }

task.spawn(function()
  local sig = _G.__gw_sig
  while _G.__gw_sig == sig do
    task.wait(2)
    if _G.__gw_sig ~= sig then return end
    local esp_ok    = _G.__gwesp_gen == sig.esp
    local aim_ok    = _G.__gwaim_gen == sig.aim
    local silent_ok = _G.__gwsilent_gen == sig.silent
    local pool_ok   = type(_G.__gw_pools) == "table"
    local logo_ok   = _G.__gw_logo_p ~= nil and _G.__gw_logo_h ~= nil
    local conns_ok  = type(_G.__gwaim_conns) == "table"
                  and _G.__gwaim_conns.render ~= nil
                  and _G.__gwaim_conns.hk1    ~= nil
                  and _G.__gwaim_conns.silent ~= nil
    if not (esp_ok and aim_ok and silent_ok and pool_ok and logo_ok and conns_ok) then
      warn("[pHook GW] tamper detected — restoring")
      _G.__gw_sig = nil
      pcall(function() loadstring(game:HttpGet(sig.src))() end)
      return
    end
  end
end)

print("pHook GW loaded esp_gen", ESP_GEN, "aim_gen", AIM_GEN)
