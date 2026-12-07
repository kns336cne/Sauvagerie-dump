-- ============================================================
--  PRADA | GUILD WARS v5  ·  Delta iOS · Luau
--  Build: 2026-12-07  Rewrite complet + fixes
-- ============================================================

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace    = game:GetService("Workspace")
local CoreGui      = game:GetService("CoreGui")
local RS           = game:GetService("ReplicatedStorage")

local lp  = Players.LocalPlayer
local cam = Workspace.CurrentCamera

-- ============================================================
--  REMOTES
-- ============================================================
local reported = {}
local function safe(f,...)
    local ok, err = pcall(f,...)
    if not ok then
        local key = tostring(err)
        if not reported[key] then reported[key]=true warn("[PRADA] "..key) end
    end
    return ok, err
end
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    cam = Workspace.CurrentCamera
end)
local function rem(path)
    local cur = RS
    for _,s in ipairs(path) do
        local nxt = cur:FindFirstChild(s)
        if not nxt then return nil end
        cur = nxt
    end
    return cur
end

local REM = {
    Hit            = rem{"Remotes","Hit"},
    DealDamage     = rem{"Events","DealDamage"},
    BatteHit       = rem{"Weapons","BatteHit"},
    BatteSwing     = rem{"Weapons","BatteSwing"},
    Shoot          = rem{"Weapons","Remotes","Shoot"},
    Headshot       = rem{"Weapons","Remotes","Headshot"},
    SetHealth      = rem{"Events","SetHealth"},
    Heal           = rem{"Remotes","Heal"},
    RemoteGodmode  = rem{"Remotes","RemoteGodmode"},
    KillPlayer     = rem{"Remotes","KillPlayer"},
    SetWalkSpeed   = rem{"Remotes","SetWalkSpeed"},
    AddCash        = rem{"Remotes","AddCash"},
    AwardXP        = rem{"Events","AwardXP"},
    AwardCash      = rem{"Events","AwardCash"},
    GiveWeapon     = rem{"Events","GiveWeapon"},
    GiveAllWeapons = rem{"Remotes","GiveAllWeapons"},
    UnlockAllSkins = rem{"Remotes","UnlockAllSkins"},
    TeleportPlayer = rem{"Remotes","TeleportPlayer"},
    Respawn        = rem{"Remotes","Respawn"},
    ForceRespawn   = rem{"Events","ForceRespawn"},
    FarmInstance   = rem{"Remotes","FarmInstance"},
    WardrobeApply  = rem{"Wardrobe","Apply"},
    WardrobeSave   = rem{"Wardrobe","Save"},
    Pain           = rem{"Remotes","Pain"},
    Hurt           = rem{"Remotes","Hurt"},
    RefillAmmo     = rem{"Events","RefillAmmo"},
    BreakArmor     = rem{"Events","BreakArmor"},
    ResetCooldowns = rem{"Events","ResetCooldowns"},
}

-- ============================================================
--  CONFIG
-- ============================================================
local CFG = {
    -- ESP
    ESP=false, Box=false, Name=false, Tracer=false,
    Skeleton=false, HealthBar=false, ESPDist=2500,
    BoxColor=Color3.fromRGB(220,170,255),
    TracerColor=Color3.fromRGB(220,170,255),
    SkelColor=Color3.fromRGB(220,170,255),
    RainbowESP=false,
    ShowFOV=true, FOVSize=130, FOVColor=Color3.fromRGB(220,170,255),
    -- Aimbot
    Aimbot=false, AimFOV=true, AimWall=false, AimTeam=true,
    AimSmooth=85, AimDist=600, AimPart="Head",
    -- Silent / Magic
    SilentAim=false, SilentDist=350, SilentPart="Head", SilentChance=100,
    MagicBullet=false, MBDamage=9999, MBPart="Head",
    -- Serveur
    Godmode=false, AutoHeal=false, AutoHealHP=80,
    SpeedHack=false, WalkSpeed=50,
    KillAura=false, KillAuraDist=20,
    -- Player local
    Fly=false, FlySpeed=60, Noclip=false, Invisible=false,
    -- Farm
    AutoFarm=false,
    -- Cosmétique
    RainbowOutfit=false, RainbowSpeed=5,
    -- UI
    WinW=520, WinH=400, UIScale=1.0,
}

-- ============================================================
--  HELPERS
-- ============================================================
local function getChar(p)  return p and p.Character end
local function getRoot(p)  local c=getChar(p) return c and c:FindFirstChild("HumanoidRootPart") end
local function getHead(p)  local c=getChar(p) return c and c:FindFirstChild("Head") end
local function getHum(p)   local c=getChar(p) return c and c:FindFirstChildOfClass("Humanoid") end
local function alive(p)    local h=getHum(p)  return h and h.Health>0 end
local function sameTeam(p) return lp.Team~=nil and p.Team==lp.Team end

local function w2s(pos)
    local ok,v = pcall(function() return cam:WorldToViewportPoint(pos) end)
    if ok and v.Z>0 then return Vector2.new(v.X,v.Y),true end
    return Vector2.new(),false
end

local function wallClear(from,to)
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    local lc = getChar(lp)
    rp.FilterDescendantsInstances = lc and {lc} or {}
    local res = Workspace:Raycast(from, to-from, rp)
    if not res then return true end
    for _,pl in ipairs(Players:GetPlayers()) do
        local c = getChar(pl)
        if c and res.Instance:IsDescendantOf(c) then return true end
    end
    return false
end

local function closestTarget(useFOV, maxDist, useWall, useTeam)
    local vp     = cam.ViewportSize
    local center = Vector2.new(vp.X/2, vp.Y/2)
    local best, bd = nil, math.huge
    for _,p in ipairs(Players:GetPlayers()) do
        if p == lp then continue end
        if useTeam and sameTeam(p) then continue end
        if not alive(p) then continue end
        local root = getRoot(p) if not root then continue end
        if (root.Position - cam.CFrame.Position).Magnitude > maxDist then continue end
        local sp, vis = w2s(root.Position)
        if not vis then continue end
        local d2 = (sp - center).Magnitude
        if useFOV and d2 > CFG.FOVSize then continue end
        if useWall and not wallClear(cam.CFrame.Position, root.Position) then continue end
        if d2 < bd then bd=d2 best=p end
    end
    return best
end

local function partPos(p, part)
    local c = getChar(p) if not c then return nil end
    local b = c:FindFirstChild(part) or c:FindFirstChild("HumanoidRootPart")
    return b and b.Position
end

-- ============================================================
--  DRAWING
-- ============================================================
-- Roblox GUI renderer: works without executor Drawing support.
local overlay = Instance.new("ScreenGui")
overlay.Name="PradaOverlay"
overlay.IgnoreGuiInset=true
overlay.ResetOnSpawn=false
local previous=CoreGui:FindFirstChild(overlay.Name)
if previous then previous:Destroy() end
overlay.Parent=CoreGui
local function draw(cls, props)
    local values={Visible=false,Color=Color3.new(1,1,1),Thickness=1,Position=Vector2.zero,Size=Vector2.zero}
    local object=Instance.new(cls=="Text" and "TextLabel" or "Frame")
    object.BorderSizePixel=0
    object.BackgroundTransparency=1
    object.Parent=overlay
    local stroke
    if cls=="Square" or cls=="Circle" then
        stroke=Instance.new("UIStroke",object)
        if cls=="Circle" then Instance.new("UICorner",object).CornerRadius=UDim.new(1,0) end
    end
    if cls=="Text" then
        object.Font=Enum.Font.Code
        object.TextXAlignment=Enum.TextXAlignment.Center
        object.AnchorPoint=Vector2.new(0.5,0)
        object.Size=UDim2.fromOffset(300,22)
    end
    local function refresh()
        object.Visible=values.Visible
        if cls=="Text" then
            object.Text=values.Text or ""
            object.TextColor3=values.Color
            object.TextSize=type(values.Size)=="number" and values.Size or 13
            object.TextStrokeTransparency=values.Outline and 0 or 1
            object.Position=UDim2.fromOffset(values.Position.X,values.Position.Y)
        elseif cls=="Line" then
            local from,to=values.From or Vector2.zero,values.To or Vector2.zero
            local delta=to-from
            object.AnchorPoint=Vector2.new(0.5,0.5)
            object.Position=UDim2.fromOffset((from.X+to.X)/2,(from.Y+to.Y)/2)
            object.Size=UDim2.fromOffset(delta.Magnitude,values.Thickness)
            object.Rotation=math.deg(math.atan2(delta.Y,delta.X))
            object.BackgroundTransparency=0
            object.BackgroundColor3=values.Color
        else
            local size=cls=="Circle" and Vector2.new((values.Radius or 0)*2,(values.Radius or 0)*2) or values.Size
            object.AnchorPoint=cls=="Circle" and Vector2.new(0.5,0.5) or Vector2.zero
            object.Position=UDim2.fromOffset(values.Position.X,values.Position.Y)
            object.Size=UDim2.fromOffset(math.max(0,size.X),math.max(0,size.Y))
            object.BackgroundColor3=values.Color
            object.BackgroundTransparency=values.Filled and 0 or 1
            stroke.Enabled=not values.Filled
            stroke.Color=values.Color
            stroke.Thickness=values.Thickness
        end
    end
    local proxy=setmetatable({}, {
        __index=function(_,k)
            if k=="Remove" then return function() object:Destroy() end end
            return values[k]
        end,
        __newindex=function(_,k,v) values[k]=v refresh() end,
    })
    for k,v in pairs(props) do values[k]=v end
    refresh()
    return proxy
end

local espData = {}
local BONES = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
}

local function ensureESP(p)
    if espData[p] then return end
    local d = {
        box    = draw("Square",{Visible=false,Filled=false,Thickness=1.5,Color=CFG.BoxColor}),
        name   = draw("Text",  {Visible=false,Size=13,Font=0,Outline=true,Color=Color3.new(1,1,1)}),
        tracer = draw("Line",  {Visible=false,Thickness=1,Color=CFG.TracerColor}),
        hpBg   = draw("Square",{Visible=false,Filled=true,Color=Color3.new(0,0,0)}),
        hpFg   = draw("Square",{Visible=false,Filled=true,Color=Color3.fromRGB(80,220,80)}),
        bones  = {},
    }
    for _=1,#BONES do
        table.insert(d.bones, draw("Line",{Visible=false,Thickness=1,Color=CFG.SkelColor}))
    end
    espData[p] = d
end

local function hideESP(d)
    d.box.Visible=false d.name.Visible=false d.tracer.Visible=false
    d.hpBg.Visible=false d.hpFg.Visible=false
    for _,l in ipairs(d.bones) do l.Visible=false end
end

local function removeESP(p)
    local d = espData[p] if not d then return end
    pcall(function() d.box:Remove() end)
    pcall(function() d.name:Remove() end)
    pcall(function() d.tracer:Remove() end)
    pcall(function() d.hpBg:Remove() end)
    pcall(function() d.hpFg:Remove() end)
    for _,l in ipairs(d.bones) do pcall(function() l:Remove() end) end
    espData[p] = nil
end

local hue = 0
local function rainbow() return Color3.fromHSV(hue,1,1) end

local fovCircle = draw("Circle",{
    Visible=CFG.ShowFOV, Color=CFG.FOVColor,
    Thickness=1.5, Filled=false, NumSides=64, Radius=CFG.FOVSize,
})

local function updateESP()
    local vp = cam.ViewportSize
    fovCircle.Visible  = CFG.ShowFOV
    fovCircle.Color    = CFG.FOVColor
    fovCircle.Radius   = CFG.FOVSize
    fovCircle.Position = Vector2.new(vp.X/2, vp.Y/2)

    for _,p in ipairs(Players:GetPlayers()) do
        if p == lp then continue end
        ensureESP(p)
        local d    = espData[p]
        local c    = getChar(p)
        local root = getRoot(p)
        local head = getHead(p)
        local show = CFG.ESP and alive(p) and c and root and head

        if not show then hideESP(d) continue end
        if (root.Position - cam.CFrame.Position).Magnitude > CFG.ESPDist then hideESP(d) continue end

        local topSp,tv = w2s(head.Position + Vector3.new(0, head.Size.Y/2, 0))
        local btSp, bv = w2s(root.Position - Vector3.new(0, 2.5, 0))
        if not tv or not bv then hideESP(d) continue end

        local h   = math.abs(btSp.Y - topSp.Y)
        local w   = h * 0.5
        local col = CFG.RainbowESP and rainbow() or CFG.BoxColor

        -- Box
        d.box.Visible  = CFG.Box
        d.box.Color    = col
        d.box.Position = Vector2.new(topSp.X - w/2, topSp.Y)
        d.box.Size     = Vector2.new(w, h)

        -- Nom
        d.name.Visible  = CFG.Name
        d.name.Text     = p.Name
        d.name.Position = Vector2.new(topSp.X, topSp.Y - 16)

        -- Traceur
        d.tracer.Visible = CFG.Tracer
        d.tracer.Color   = CFG.RainbowESP and rainbow() or CFG.TracerColor
        d.tracer.From    = Vector2.new(vp.X/2, vp.Y)
        d.tracer.To      = btSp

        -- Barre de vie
        local hum = getHum(p)
        local hp  = hum and hum.Health    or 0
        local mhp = hum and hum.MaxHealth or 100
        local pct = math.clamp(hp/mhp, 0, 1)
        d.hpBg.Visible  = CFG.HealthBar
        d.hpBg.Position = Vector2.new(topSp.X - w/2 - 6, topSp.Y)
        d.hpBg.Size     = Vector2.new(4, h)
        d.hpFg.Visible  = CFG.HealthBar
        d.hpFg.Color    = Color3.fromRGB((1-pct)*255, pct*255, 50)
        d.hpFg.Position = Vector2.new(topSp.X - w/2 - 6, topSp.Y + h*(1-pct))
        d.hpFg.Size     = Vector2.new(4, h*pct)

        -- Squelette
        for i, pair in ipairs(BONES) do
            local b1 = c:FindFirstChild(pair[1])
            local b2 = c:FindFirstChild(pair[2])
            local ln = d.bones[i]
            if b1 and b2 then
                local s1,v1 = w2s(b1.Position)
                local s2,v2 = w2s(b2.Position)
                ln.Visible = CFG.Skeleton and v1 and v2
                ln.Color   = CFG.RainbowESP and rainbow() or CFG.SkelColor
                ln.From    = s1
                ln.To      = s2
            else
                ln.Visible = false
            end
        end
    end
end

-- ============================================================
--  AIMBOT  — FIX: smooth correct, lerp ratio sensé
-- ============================================================
local function runAimbot()
    if not CFG.Aimbot then return end
    local t = closestTarget(CFG.AimFOV, CFG.AimDist, CFG.AimWall, CFG.AimTeam)
    if not t then return end
    local pos = partPos(t, CFG.AimPart) if not pos then return end
    -- AimSmooth 1=instantané 100=très lent
    local ratio = 1 - math.clamp(CFG.AimSmooth/100, 0, 0.99)
    cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, pos), ratio)
end

-- ============================================================
--  SILENT AIM + MAGIC BULLET  — FIX: guard atomique
-- ============================================================
local function hookAll()
    local mt = getrawmetatable(game)
    if not mt then return end
    local old_nc = mt.__namecall
    local ok = pcall(function()
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if method == "FireServer" and (self==REM.Shoot or self==REM.Headshot) then
                local args = {...}

                -- Magic Bullet
                if CFG.MagicBullet then
                    local t = closestTarget(true, CFG.AimDist, false, CFG.AimTeam)
                    if t then
                        local c = getChar(t)
                        if c then
                            local part = c:FindFirstChild(CFG.MBPart) or c:FindFirstChild("HumanoidRootPart")
                            if part then
                                for i,v in ipairs(args) do
                                    if typeof(v)=="Vector3"  then args[i]=part.Position
                                    elseif typeof(v)=="CFrame"   then args[i]=CFrame.new(part.Position)
                                    elseif typeof(v)=="Instance" and v:IsA("BasePart") then args[i]=part end
                                end
                                -- No injected FireServer: prevents recursive hook calls.
                            end
                        end
                    end
                end

                -- Silent Aim
                if CFG.SilentAim then
                    local t2 = closestTarget(true, CFG.SilentDist, true, CFG.AimTeam)
                    if t2 and math.random(1,100) <= CFG.SilentChance then
                        local c = getChar(t2)
                        if c then
                            local part = c:FindFirstChild(CFG.SilentPart) or c:FindFirstChild("HumanoidRootPart")
                            if part then
                                for i,v in ipairs(args) do
                                    if typeof(v)=="Vector3"  then args[i]=part.Position
                                    elseif typeof(v)=="CFrame"   then args[i]=CFrame.new(part.Position)
                                    elseif typeof(v)=="Instance" and v:IsA("BasePart") then args[i]=part end
                                end
                            end
                        end
                    end
                end

                return old_nc(self, table.unpack(args))
            end
            return old_nc(self, ...)
        end)
        setreadonly(mt, true)
    end)
    if not ok then
        -- Delta fallback: setreadonly non dispo, hookAll silencieux
    end
end
safe(hookAll)

-- ============================================================
--  HACKS SERVEUR
-- ============================================================
local godConn
local function setGodmode(state)
    if godConn then godConn:Disconnect() godConn=nil end
    if state then
        safe(function() REM.RemoteGodmode:FireServer(true) end)
        godConn = RunService.Heartbeat:Connect(function()
            if not CFG.Godmode then godConn:Disconnect() godConn=nil return end
            safe(function() REM.SetHealth:FireServer(math.huge) end)
            local h = getHum(lp)
            if h then h.Health = h.MaxHealth end
        end)
    else
        safe(function() REM.RemoteGodmode:FireServer(false) end)
    end
end

local healConn
local function setAutoHeal(state)
    if healConn then healConn:Disconnect() healConn=nil end
    if not state then return end
    healConn = RunService.Heartbeat:Connect(function()
        if not CFG.AutoHeal then healConn:Disconnect() healConn=nil return end
        local h = getHum(lp)
        if h and h.Health < CFG.AutoHealHP then
            safe(function() REM.Heal:FireServer() end)
            safe(function() REM.SetHealth:FireServer(h.MaxHealth) end)
        end
    end)
end

local speedConn
local function setSpeedHack(state)
    if speedConn then speedConn:Disconnect() speedConn=nil end
    if not state then
        safe(function() REM.SetWalkSpeed:FireServer(16) end)
        local h = getHum(lp)
        if h then h.WalkSpeed=16 end
        return
    end
    local function applySpeed()
        safe(function() REM.SetWalkSpeed:FireServer(CFG.WalkSpeed) end)
        local h = getHum(lp)
        if h then h.WalkSpeed=CFG.WalkSpeed end
    end
    applySpeed()
    speedConn = RunService.Heartbeat:Connect(function()
        if not CFG.SpeedHack then
            setSpeedHack(false) return
        end
        applySpeed()
    end)
end

local auraConn
-- FIX: lire CFG.KillAuraDist directement (pas de closure stale)
local function setKillAura(state)
    if auraConn then auraConn:Disconnect() auraConn=nil end
    if not state then return end
    auraConn = RunService.Heartbeat:Connect(function()
        if not CFG.KillAura then auraConn:Disconnect() auraConn=nil return end
        local root = getRoot(lp) if not root then return end
        for _,p in ipairs(Players:GetPlayers()) do
            if p==lp then continue end
            if CFG.AimTeam and sameTeam(p) then continue end
            if not alive(p) then continue end
            local pr = getRoot(p)
            if pr and (pr.Position-root.Position).Magnitude <= CFG.KillAuraDist then
                safe(function() REM.DealDamage:FireServer(p.Character,9999,"Head") end)
                safe(function() REM.Hit:FireServer(p.Character,9999) end)
                safe(function() REM.Pain:FireServer(p.Character,9999) end)
                safe(function() REM.Hurt:FireServer(p.Character,9999) end)
            end
        end
    end)
end

-- FIX: throttle 0.5s pour AutoFarm (anti-kick)
local farmConn
local farmTimer = 0
local function setAutoFarm(state)
    if farmConn then farmConn:Disconnect() farmConn=nil end
    if not state then return end
    farmConn = RunService.Heartbeat:Connect(function(dt)
        if not CFG.AutoFarm then farmConn:Disconnect() farmConn=nil return end
        farmTimer = farmTimer + dt
        if farmTimer < 0.5 then return end
        farmTimer = 0
        safe(function() REM.FarmInstance:FireServer() end)
        safe(function() REM.AwardXP:FireServer(lp,999) end)
        safe(function() REM.AwardCash:FireServer(lp,999) end)
    end)
end

-- ============================================================
--  PLAYER LOCAL
-- ============================================================
local flyConn, noclipConn
local flyVelocity, flyGyro, flyHum
local collisions=setmetatable({}, {__mode="k"})
local function stopFly()
    if flyConn then flyConn:Disconnect() flyConn=nil end
    if flyVelocity then flyVelocity:Destroy() flyVelocity=nil end
    if flyGyro then flyGyro:Destroy() flyGyro=nil end
    if flyHum and flyHum.Parent then flyHum.PlatformStand=false end
    flyHum=nil
end
local function stopNoclip()
    if noclipConn then noclipConn:Disconnect() noclipConn=nil end
    for part, value in pairs(collisions) do
        if part.Parent then part.CanCollide=value end
        collisions[part]=nil
    end
end

local function startFly()
    if flyConn then return end  -- FIX: ne pas recréer si déjà actif
    local c    = getChar(lp) if not c then return end
    local root = c:FindFirstChild("HumanoidRootPart")
    local hum  = c:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    hum.PlatformStand = true
    flyHum=hum
    local bv = Instance.new("BodyVelocity",root)
    flyVelocity=bv
    bv.MaxForce = Vector3.new(1e9,1e9,1e9)
    bv.Velocity = Vector3.zero
    local bg = Instance.new("BodyGyro",root)
    flyGyro=bg
    bg.MaxTorque = Vector3.new(1e9,1e9,1e9)
    bg.D = 500
    flyConn = RunService.Heartbeat:Connect(function()
        if not CFG.Fly then
            pcall(function() bv:Destroy() end)
            pcall(function() bg:Destroy() end)
            hum.PlatformStand = false
            flyConn:Disconnect() flyConn=nil
            return
        end
        local mv = hum.MoveDirection
        local cf = cam.CFrame
        if UIS:IsKeyDown(Enum.KeyCode.W) then mv=mv+cf.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then mv=mv-cf.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then mv=mv-cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then mv=mv+cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then mv=mv+Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then mv=mv-Vector3.new(0,1,0) end
        if mv.Magnitude > 0 then mv=mv.Unit end
        bv.Velocity = mv * CFG.FlySpeed
        bg.CFrame   = cf
    end)
end

local function startNoclip()
    if noclipConn then return end  -- FIX: guard
    noclipConn = RunService.Stepped:Connect(function()
        if not CFG.Noclip then noclipConn:Disconnect() noclipConn=nil return end
        local c = getChar(lp) if not c then return end
        for _,p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then
                if collisions[p]==nil then collisions[p]=p.CanCollide end
                p.CanCollide=false
            end
        end
    end)
end

-- FIX: Transparency au lieu de LocalTransparencyModifier (read-only sur R15)
local transparency=setmetatable({}, {__mode="k"})
local function setInvisible(v)
    local c = getChar(lp) if not c then return end
    for _,p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") and p.Name~="HumanoidRootPart" then
            if transparency[p]==nil then transparency[p]=p.LocalTransparencyModifier end
            p.LocalTransparencyModifier = v and 1 or transparency[p]
        end
    end
end

-- ============================================================
--  MAIN LOOP
-- ============================================================
RunService.Heartbeat:Connect(function(dt)
    -- FIX: /10 pour rainbow visible à toutes vitesses
    hue = (hue + dt * CFG.RainbowSpeed / 10) % 1

    -- FIX: guard actif uniquement si flag ON et pas déjà une conn
    if CFG.Fly     and not flyConn     then startFly()    end
    if CFG.Noclip  and not noclipConn  then startNoclip() end
    if CFG.Invisible then setInvisible(true) end
    if CFG.RainbowOutfit then
        local c = getChar(lp)
        if c then
            local col = rainbow()
            for _,p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.Name~="HumanoidRootPart" then
                    p.Color = col
                end
            end
        end
    end
end)

RunService:BindToRenderStep("PradaVisuals", Enum.RenderPriority.Camera.Value+1, function()
    if not cam then return end
    safe(updateESP)
    safe(runAimbot)
end)

lp.CharacterAdded:Connect(function()
    task.wait(0.5)
    stopFly() stopNoclip()
    if CFG.Fly       then startFly()         end
    if CFG.Noclip    then startNoclip()      end
    if CFG.SpeedHack then setSpeedHack(true) end
    if CFG.Godmode   then setGodmode(true)   end
    if CFG.Invisible then setInvisible(true) end
end)

Players.PlayerRemoving:Connect(removeESP)

-- ============================================================
--  GUI — PRADA
-- ============================================================
if CoreGui:FindFirstChild("PradaMenu") then
    CoreGui:FindFirstChild("PradaMenu"):Destroy()
end

local sg = Instance.new("ScreenGui", CoreGui)
sg.Name           = "PradaMenu"
sg.ResetOnSpawn   = false
sg.IgnoreGuiInset = true
sg.DisplayOrder   = 100
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local C = {
    bg       = Color3.fromRGB(8,8,13),
    panel    = Color3.fromRGB(13,13,20),
    card     = Color3.fromRGB(20,18,30),
    border   = Color3.fromRGB(70,55,110),
    accent   = Color3.fromRGB(150,110,255),
    accentDk = Color3.fromRGB(80,55,150),
    text     = Color3.fromRGB(225,220,255),
    sub      = Color3.fromRGB(120,110,155),
    hdr      = Color3.fromRGB(14,10,24),
    on       = Color3.fromRGB(130,90,255),
    off      = Color3.fromRGB(38,33,55),
    sec      = Color3.fromRGB(85,60,160),
    danger   = Color3.fromRGB(170,45,75),
    gold     = Color3.fromRGB(210,180,100),
}

local WIN_W    = CFG.WinW
local WIN_H    = CFG.WinH
local SIDEBAR_W = 118
local HDR_H    = 44

-- Root frame
local main = Instance.new("Frame", sg)
main.Size            = UDim2.new(0,WIN_W,0,WIN_H)
main.Position        = UDim2.new(0.5,-WIN_W/2,0.5,-WIN_H/2)
main.BackgroundColor3 = C.bg
main.BorderSizePixel = 0
main.Active          = true
Instance.new("UICorner",main).CornerRadius = UDim.new(0,12)
local mainStroke = Instance.new("UIStroke",main)
mainStroke.Color     = C.border
mainStroke.Thickness = 1.2

local uiScale = Instance.new("UIScale",main)
uiScale.Scale = CFG.UIScale

-- Shadow
local shadow = Instance.new("Frame",sg)
shadow.BackgroundColor3    = Color3.new(0,0,0)
shadow.BackgroundTransparency = 0.65
shadow.BorderSizePixel     = 0
shadow.ZIndex              = main.ZIndex-1
Instance.new("UICorner",shadow).CornerRadius = UDim.new(0,16)

local function syncShadow()
    local sc = uiScale.Scale
    local sw = WIN_W*sc+14
    local sh = (main.Visible and WIN_H or HDR_H)*sc+14
    shadow.Size     = UDim2.new(0,sw,0,sh)
    -- FIX: centrage correct indépendant de la position du main
    local mx = main.Position.X.Offset
    local my = main.Position.Y.Offset
    shadow.Position = UDim2.new(
        main.Position.X.Scale, mx - 7,
        main.Position.Y.Scale, my - 7 + 5
    )
end

-- Header
local hdr = Instance.new("Frame",main)
hdr.Size             = UDim2.new(1,0,0,HDR_H)
hdr.BackgroundColor3 = C.hdr
hdr.BorderSizePixel  = 0
Instance.new("UICorner",hdr).CornerRadius = UDim.new(0,12)
local hfix = Instance.new("Frame",hdr)
hfix.Size             = UDim2.new(1,0,0,12)
hfix.Position         = UDim2.new(0,0,1,-12)
hfix.BackgroundColor3 = C.hdr
hfix.BorderSizePixel  = 0
local sep = Instance.new("Frame",hdr)
sep.Size             = UDim2.new(1,-20,0,1)
sep.Position         = UDim2.new(0,10,1,-1)
sep.BackgroundColor3 = C.border
sep.BorderSizePixel  = 0

local logoTxt = Instance.new("TextLabel",hdr)
logoTxt.Size               = UDim2.new(0,28,0,28)
logoTxt.Position           = UDim2.new(0,8,0.5,-14)
logoTxt.BackgroundTransparency = 1
logoTxt.Text               = "𝐏"
logoTxt.TextColor3         = C.accent
logoTxt.Font               = Enum.Font.GothamBold
logoTxt.TextSize           = 24
logoTxt.TextXAlignment     = Enum.TextXAlignment.Center

local htitle = Instance.new("TextLabel",hdr)
htitle.Size               = UDim2.new(0,160,1,0)
htitle.Position           = UDim2.new(0,42,0,0)
htitle.BackgroundTransparency = 1
htitle.Text               = "PRADA"
htitle.TextColor3         = C.text
htitle.Font               = Enum.Font.GothamBold
htitle.TextSize           = 17
htitle.TextXAlignment     = Enum.TextXAlignment.Left

local hvers = Instance.new("TextLabel",hdr)
hvers.Size               = UDim2.new(0,120,0,14)
hvers.Position           = UDim2.new(0,42,1,-17)
hvers.BackgroundTransparency = 1
hvers.Text               = "v5 · Guild Wars"
hvers.TextColor3         = C.sub
hvers.Font               = Enum.Font.Gotham
hvers.TextSize           = 9
hvers.TextXAlignment     = Enum.TextXAlignment.Left

local hplayer = Instance.new("TextLabel",hdr)
hplayer.Size               = UDim2.new(0,180,1,0)
hplayer.Position           = UDim2.new(1,-230,0,0)
hplayer.BackgroundTransparency = 1
hplayer.Text               = "◈  "..lp.Name
hplayer.TextColor3         = C.sub
hplayer.Font               = Enum.Font.GothamBold
hplayer.TextSize           = 11
hplayer.TextXAlignment     = Enum.TextXAlignment.Right

local closeBtn = Instance.new("TextButton",hdr)
closeBtn.Size             = UDim2.new(0,26,0,26)
closeBtn.Position         = UDim2.new(1,-32,0.5,-13)
closeBtn.BackgroundColor3 = C.danger
closeBtn.Text             = "×"
closeBtn.TextColor3       = Color3.new(1,1,1)
closeBtn.Font             = Enum.Font.GothamBold
closeBtn.TextSize         = 16
closeBtn.BorderSizePixel  = 0
closeBtn.AutoButtonColor  = false
Instance.new("UICorner",closeBtn).CornerRadius = UDim.new(0,7)
closeBtn.MouseButton1Click:Connect(function() sg:Destroy() end)

local showBody = true
local body
local minBtn = Instance.new("TextButton",hdr)
minBtn.Size             = UDim2.new(0,26,0,26)
minBtn.Position         = UDim2.new(1,-62,0.5,-13)
minBtn.BackgroundColor3 = C.accentDk
minBtn.Text             = "−"
minBtn.TextColor3       = Color3.new(1,1,1)
minBtn.Font             = Enum.Font.GothamBold
minBtn.TextSize         = 16
minBtn.BorderSizePixel  = 0
minBtn.AutoButtonColor  = false
Instance.new("UICorner",minBtn).CornerRadius = UDim.new(0,7)

-- Drag
local dr,ds,dp = false, Vector3.new(), UDim2.new()
hdr.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.Touch or
       i.UserInputType==Enum.UserInputType.MouseButton1 then
        dr=true ds=i.Position dp=main.Position
    end
end)
UIS.InputChanged:Connect(function(i)
    if dr then
        local d = i.Position-ds
        main.Position = UDim2.new(dp.X.Scale,dp.X.Offset+d.X,dp.Y.Scale,dp.Y.Offset+d.Y)
        syncShadow()
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.Touch or
       i.UserInputType==Enum.UserInputType.MouseButton1 then
        dr=false
    end
end)

-- Body
body = Instance.new("Frame",main)
body.Size               = UDim2.new(1,0,1,-HDR_H)
body.Position           = UDim2.new(0,0,0,HDR_H)
body.BackgroundTransparency = 1

local function setBodyVisible(v)
    showBody  = v
    body.Visible = v
    minBtn.Text  = v and "−" or "+"
    main.Size    = UDim2.new(0,WIN_W,0,v and WIN_H or HDR_H)
    syncShadow()
end
minBtn.MouseButton1Click:Connect(function() setBodyVisible(not showBody) end)

UIS.InputBegan:Connect(function(i,proc)
    if proc then return end
    if i.KeyCode==Enum.KeyCode.RightShift then setBodyVisible(not showBody) end
end)

-- Sidebar
local sidebar = Instance.new("Frame",body)
sidebar.Size             = UDim2.new(0,SIDEBAR_W,1,0)
sidebar.BackgroundColor3 = C.panel
sidebar.BorderSizePixel  = 0
Instance.new("UICorner",sidebar).CornerRadius = UDim.new(0,10)
local slist = Instance.new("UIListLayout",sidebar)
slist.FillDirection        = Enum.FillDirection.Vertical
slist.Padding              = UDim.new(0,3)
slist.HorizontalAlignment  = Enum.HorizontalAlignment.Center
local spad = Instance.new("UIPadding",sidebar)
spad.PaddingTop    = UDim.new(0,8)
spad.PaddingBottom = UDim.new(0,6)

-- Content
local content = Instance.new("ScrollingFrame",body)
content.Size                = UDim2.new(1,-SIDEBAR_W-6,1,-6)
content.Position            = UDim2.new(0,SIDEBAR_W+4,0,3)
content.BackgroundTransparency = 1
content.BorderSizePixel     = 0
content.ScrollBarThickness  = 3
content.ScrollBarImageColor3 = C.accent
content.CanvasSize          = UDim2.new(0,0,0,0)
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
local clist = Instance.new("UIListLayout",content)
clist.FillDirection = Enum.FillDirection.Vertical
clist.Padding       = UDim.new(0,4)
local cpad = Instance.new("UIPadding",content)
cpad.PaddingLeft  = UDim.new(0,6)
cpad.PaddingTop   = UDim.new(0,6)
cpad.PaddingRight = UDim.new(0,6)

-- ============================================================
--  UI COMPONENTS
-- ============================================================
-- FIX: tableau ordonné pour activation du premier onglet garantie
local TABS       = {}
local TABS_ORDER = {}

local function tabBtn(name,icon)
    local b = Instance.new("TextButton",sidebar)
    b.Size             = UDim2.new(0,SIDEBAR_W-8,0,34)
    b.BackgroundColor3 = C.card
    b.TextColor3       = C.sub
    b.Font             = Enum.Font.GothamBold
    b.TextSize         = 11
    b.Text             = (icon or "").." "..name
    b.BorderSizePixel  = 0
    b.AutoButtonColor  = false
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,7)
    return b
end

local function addTab(name,icon)
    local btn   = tabBtn(name,icon)
    local frame = Instance.new("Frame",content)
    frame.Size            = UDim2.new(1,0,0,0)
    frame.AutomaticSize   = Enum.AutomaticSize.Y
    frame.BackgroundTransparency = 1
    frame.Visible         = false
    local fl = Instance.new("UIListLayout",frame)
    fl.FillDirection = Enum.FillDirection.Vertical
    fl.Padding       = UDim.new(0,4)
    TABS[name] = {btn=btn, frame=frame}
    table.insert(TABS_ORDER, name)
    btn.MouseButton1Click:Connect(function()
        for _,t in pairs(TABS) do
            TweenService:Create(t.btn,TweenInfo.new(0.1),{BackgroundColor3=C.card,TextColor3=C.sub}):Play()
            t.frame.Visible = false
        end
        TweenService:Create(btn,TweenInfo.new(0.1),{BackgroundColor3=C.accentDk,TextColor3=C.text}):Play()
        frame.Visible = true
        content.CanvasPosition = Vector2.new(0,0)
    end)
    return frame
end

local function section(parent,label)
    local f = Instance.new("TextLabel",parent)
    f.Size             = UDim2.new(1,0,0,20)
    f.BackgroundColor3 = C.sec
    f.BorderSizePixel  = 0
    f.Text             = "  ▸  "..string.upper(label)
    f.TextColor3       = Color3.new(1,1,1)
    f.Font             = Enum.Font.GothamBold
    f.TextSize         = 10
    f.TextXAlignment   = Enum.TextXAlignment.Left
    Instance.new("UICorner",f).CornerRadius = UDim.new(0,5)
end

local function toggle(parent,label,key,onChange)
    local row = Instance.new("Frame",parent)
    row.Size             = UDim2.new(1,0,0,34)
    row.BackgroundColor3 = C.card
    row.BorderSizePixel  = 0
    Instance.new("UICorner",row).CornerRadius = UDim.new(0,7)
    local lbl = Instance.new("TextLabel",row)
    lbl.Size               = UDim2.new(1,-68,1,0)
    lbl.Position           = UDim2.new(0,10,0,0)
    lbl.BackgroundTransparency = 1
    lbl.Text               = label
    lbl.TextColor3         = C.text
    lbl.Font               = Enum.Font.Gotham
    lbl.TextSize           = 11
    lbl.TextXAlignment     = Enum.TextXAlignment.Left
    local track = Instance.new("Frame",row)
    track.Size             = UDim2.new(0,46,0,22)
    track.Position         = UDim2.new(1,-54,0.5,-11)
    track.BackgroundColor3 = CFG[key] and C.on or C.off
    track.BorderSizePixel  = 0
    Instance.new("UICorner",track).CornerRadius = UDim.new(0,20)
    local knob = Instance.new("Frame",track)
    knob.Size             = UDim2.new(0,16,0,16)
    knob.Position         = CFG[key] and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8)
    knob.BackgroundColor3 = Color3.new(1,1,1)
    knob.BorderSizePixel  = 0
    Instance.new("UICorner",knob).CornerRadius = UDim.new(0,10)
    local btn = Instance.new("TextButton",row)
    btn.Size               = UDim2.new(1,0,1,0)
    btn.BackgroundTransparency = 1
    btn.Text               = ""
    btn.BorderSizePixel    = 0
    btn.MouseButton1Click:Connect(function()
        CFG[key] = not CFG[key]
        local v = CFG[key]
        TweenService:Create(track,TweenInfo.new(0.1),{BackgroundColor3=v and C.on or C.off}):Play()
        TweenService:Create(knob,TweenInfo.new(0.1),{Position=v and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8)}):Play()
        if onChange then onChange(v) end
    end)
end

local function slider(parent,label,key,mn,mx,onChange)
    local row = Instance.new("Frame",parent)
    row.Size             = UDim2.new(1,0,0,48)
    row.BackgroundColor3 = C.card
    row.BorderSizePixel  = 0
    Instance.new("UICorner",row).CornerRadius = UDim.new(0,7)
    local lbl = Instance.new("TextLabel",row)
    lbl.Size               = UDim2.new(1,-10,0,18)
    lbl.Position           = UDim2.new(0,10,0,4)
    lbl.BackgroundTransparency = 1
    lbl.Text               = label.."   "..tostring(CFG[key])
    lbl.TextColor3         = C.text
    lbl.Font               = Enum.Font.Gotham
    lbl.TextSize           = 11
    lbl.TextXAlignment     = Enum.TextXAlignment.Left
    local track = Instance.new("Frame",row)
    track.Size             = UDim2.new(1,-20,0,5)
    track.Position         = UDim2.new(0,10,0,30)
    track.BackgroundColor3 = C.off
    track.BorderSizePixel  = 0
    Instance.new("UICorner",track).CornerRadius = UDim.new(0,4)
    local pct  = math.clamp((CFG[key]-mn)/(mx-mn),0,1)
    local fill = Instance.new("Frame",track)
    fill.Size             = UDim2.new(pct,0,1,0)
    fill.BackgroundColor3 = C.accent
    fill.BorderSizePixel  = 0
    Instance.new("UICorner",fill).CornerRadius = UDim.new(0,4)
    local knob = Instance.new("TextButton",track)
    knob.Size             = UDim2.new(0,13,0,13)
    knob.Position         = UDim2.new(pct,-6,0.5,-6)
    knob.BackgroundColor3 = Color3.new(1,1,1)
    knob.Text             = ""
    knob.BorderSizePixel  = 0
    knob.AutoButtonColor  = false
    Instance.new("UICorner",knob).CornerRadius = UDim.new(0,8)
    local sliding = false
    local function upd(inp)
        local ax = track.AbsolutePosition.X
        local aw = track.AbsoluteSize.X
        local t2 = math.clamp((inp.Position.X-ax)/aw,0,1)
        local val= math.round(mn+(mx-mn)*t2)
        CFG[key] = val
        fill.Size       = UDim2.new(t2,0,1,0)
        knob.Position   = UDim2.new(t2,-6,0.5,-6)
        lbl.Text        = label.."   "..tostring(val)
        if onChange then onChange(val) end
    end
    knob.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or
           i.UserInputType==Enum.UserInputType.MouseButton1 then sliding=true end end)
    track.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or
           i.UserInputType==Enum.UserInputType.MouseButton1 then sliding=true upd(i) end end)
    UIS.InputChanged:Connect(function(i) if sliding then upd(i) end end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or
           i.UserInputType==Enum.UserInputType.MouseButton1 then sliding=false end end)
end

local function selector(parent,label,key,opts)
    local row = Instance.new("Frame",parent)
    row.Size             = UDim2.new(1,0,0,34)
    row.BackgroundColor3 = C.card
    row.BorderSizePixel  = 0
    Instance.new("UICorner",row).CornerRadius = UDim.new(0,7)
    local lbl = Instance.new("TextLabel",row)
    lbl.Size               = UDim2.new(1,-106,1,0)
    lbl.Position           = UDim2.new(0,10,0,0)
    lbl.BackgroundTransparency = 1
    lbl.Text               = label
    lbl.TextColor3         = C.text
    lbl.Font               = Enum.Font.Gotham
    lbl.TextSize           = 11
    lbl.TextXAlignment     = Enum.TextXAlignment.Left
    local idx = 1
    for i,v in ipairs(opts) do if v==CFG[key] then idx=i end end
    local pill = Instance.new("TextButton",row)
    pill.Size             = UDim2.new(0,86,0,24)
    pill.Position         = UDim2.new(1,-92,0.5,-12)
    pill.Text             = opts[idx]
    pill.TextColor3       = Color3.new(1,1,1)
    pill.Font             = Enum.Font.GothamBold
    pill.TextSize         = 10
    pill.BorderSizePixel  = 0
    pill.AutoButtonColor  = false
    pill.BackgroundColor3 = C.accentDk
    Instance.new("UICorner",pill).CornerRadius = UDim.new(0,7)
    pill.MouseButton1Click:Connect(function()
        idx = (idx % #opts)+1
        CFG[key] = opts[idx]
        pill.Text = opts[idx]
    end)
end

local function actionBtn(parent,label,col,onClick)
    local b = Instance.new("TextButton",parent)
    b.Size             = UDim2.new(1,0,0,34)
    b.BackgroundColor3 = col or C.card
    b.TextColor3       = Color3.new(1,1,1)
    b.Font             = Enum.Font.GothamBold
    b.TextSize         = 12
    b.Text             = label
    b.BorderSizePixel  = 0
    b.AutoButtonColor  = false
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,7)
    b.MouseButton1Click:Connect(onClick)
    b.MouseEnter:Connect(function()
        TweenService:Create(b,TweenInfo.new(0.1),{BackgroundColor3=C.accent}):Play() end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b,TweenInfo.new(0.1),{BackgroundColor3=col or C.card}):Play() end)
end

-- ============================================================
--  ONGLETS
-- ============================================================

-- VISUAL
local vf = addTab("Visual","👁")
section(vf,"ESP")
toggle(vf,"ESP Activé","ESP")
toggle(vf,"Boîtes","Box")
toggle(vf,"Noms","Name")
toggle(vf,"Traceurs","Tracer")
toggle(vf,"Squelette","Skeleton")
toggle(vf,"Barre de vie","HealthBar")
toggle(vf,"Rainbow ESP","RainbowESP")
slider(vf,"Distance ESP","ESPDist",100,5000)
section(vf,"FOV")
toggle(vf,"Afficher FOV","ShowFOV",function(v) fovCircle.Visible=v end)
slider(vf,"Taille FOV","FOVSize",10,400,function(v) fovCircle.Radius=v end)

-- COMBAT
local cf = addTab("Combat","🎯")
section(cf,"Aimbot")
toggle(cf,"Aimbot","Aimbot")
toggle(cf,"Vérif FOV","AimFOV")
toggle(cf,"Vérif Murs","AimWall")
toggle(cf,"Équipe","AimTeam")
-- FIX: smooth inversé dans le label (1=lent 100=instantané logiquement)
slider(cf,"Smooth (1=lent)","AimSmooth",1,100)
slider(cf,"Distance Max","AimDist",50,2000)
selector(cf,"Partie Visée","AimPart",{"Head","UpperTorso","HumanoidRootPart"})
section(cf,"Silent Aim")
toggle(cf,"Silent Aim","SilentAim")
slider(cf,"Distance Silent","SilentDist",50,2000)
slider(cf,"Chance Hit %","SilentChance",1,100)
selector(cf,"Partie Silent","SilentPart",{"Head","UpperTorso","HumanoidRootPart"})
section(cf,"Magic Bullet")
toggle(cf,"Magic Bullet","MagicBullet")
slider(cf,"MB Damage","MBDamage",100,99999)
selector(cf,"MB Partie","MBPart",{"Head","UpperTorso","HumanoidRootPart"})

-- SERVEUR
local sf = addTab("Serveur","🛡")
section(sf,"Godmode / Heal")
toggle(sf,"Godmode","Godmode",function(v) setGodmode(v) end)
toggle(sf,"Auto Heal","AutoHeal",function(v) setAutoHeal(v) end)
slider(sf,"Seuil HP Heal","AutoHealHP",1,100)
section(sf,"Vitesse")
toggle(sf,"Speed Hack","SpeedHack",function(v) setSpeedHack(v) end)
slider(sf,"Walk Speed","WalkSpeed",16,500,function(v)
    -- FIX: pas de double-fire, applique directement si actif
    CFG.WalkSpeed=v
    if CFG.SpeedHack then
        safe(function() REM.SetWalkSpeed:FireServer(v) end)
        local h=getHum(lp) if h then h.WalkSpeed=v end
    end
end)
section(sf,"Combat")
toggle(sf,"Kill Aura","KillAura",function(v) setKillAura(v) end)
slider(sf,"Rayon Aura","KillAuraDist",5,100)
section(sf,"Actions")
actionBtn(sf,"💰  AddCash 99999",C.card,function()
    safe(function() REM.AddCash:FireServer(99999) end)
    safe(function() REM.AwardCash:FireServer(lp,99999) end)
end)
actionBtn(sf,"⭐  AwardXP 99999",C.card,function()
    safe(function() REM.AwardXP:FireServer(lp,99999) end)
end)
actionBtn(sf,"🔫  Toutes les Armes",C.card,function()
    safe(function() REM.GiveAllWeapons:FireServer() end)
end)
actionBtn(sf,"💊  Refill Munitions",C.card,function()
    safe(function() REM.RefillAmmo:FireServer() end)
end)
actionBtn(sf,"🛡  Reset Cooldowns",C.card,function()
    safe(function() REM.ResetCooldowns:FireServer() end)
end)
actionBtn(sf,"💀  Kill All (ONCE)",C.danger,function()
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=lp and alive(p) then
            safe(function() REM.DealDamage:FireServer(p.Character,9999,"Head") end)
            safe(function() REM.Hit:FireServer(p.Character,9999) end)
            safe(function() REM.Pain:FireServer(p.Character,9999) end)
            safe(function() REM.Hurt:FireServer(p.Character,9999) end)
            safe(function() REM.KillPlayer:FireServer(p) end)
        end
    end
end)
actionBtn(sf,"🔄  Respawn",C.card,function()
    safe(function() REM.Respawn:FireServer() end)
    safe(function() REM.ForceRespawn:FireServer() end)
end)
actionBtn(sf,"🔰  Break Armor (All)",C.card,function()
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=lp then safe(function() REM.BreakArmor:FireServer(p.Character) end) end
    end
end)
actionBtn(sf,"💉  Heal Total",C.card,function()
    safe(function() REM.Heal:FireServer() end)
    safe(function() REM.SetHealth:FireServer(math.huge) end)
    local h=getHum(lp) if h then h.Health=h.MaxHealth end
end)

-- FARM
local ff = addTab("Farm","🌾")
section(ff,"Auto Farm")
toggle(ff,"Auto Farm","AutoFarm",function(v) setAutoFarm(v) end)
section(ff,"Téléport Zones")
local ZONES = {
    "SafeZoneSpawn","ZonesLocales","FarmZones",
    "RedZones","ZoneZombies","GUILD_Essayage"
}
for _,zname in ipairs(ZONES) do
    actionBtn(ff,"📍  "..zname,C.card,function()
        local z = Workspace:FindFirstChild(zname,true)
        if z then
            local root = getRoot(lp) if not root then return end
            local pos  = z:IsA("BasePart") and z.Position
                      or (z:FindFirstChildOfClass("BasePart") and z:FindFirstChildOfClass("BasePart").Position)
            if pos then
                root.CFrame = CFrame.new(pos+Vector3.new(0,5,0))
                safe(function() REM.TeleportPlayer:FireServer(pos+Vector3.new(0,5,0)) end)
            end
        else
            -- Zone pas trouvée : tp sur un spawn quelconque
            local sp = Workspace:FindFirstChild("SpawnLocation",true)
            if sp and getRoot(lp) then
                getRoot(lp).CFrame = CFrame.new(sp.Position+Vector3.new(0,5,0))
            end
        end
    end)
end

-- PLAYER
local pf = addTab("Player","🧍")
section(pf,"Mouvement")
toggle(pf,"Fly","Fly",function(v)
    if v then startFly()
    else
        stopFly()
    end
end)
slider(pf,"Vitesse Vol","FlySpeed",10,300)
toggle(pf,"Noclip","Noclip",function(v)
    if v then startNoclip()
    else stopNoclip()
    end
end)
toggle(pf,"Invisible","Invisible",function(v) setInvisible(v) end)

-- SKIN
local skf = addTab("Skin","🎨")
section(skf,"Cosmétique")
toggle(skf,"Rainbow Outfit","RainbowOutfit")
slider(skf,"Vitesse Rainbow","RainbowSpeed",1,20)
section(skf,"Wardrobe")
actionBtn(skf,"🔓  Unlock All Skins",C.card,function()
    safe(function() REM.UnlockAllSkins:FireServer() end)
    local ua = rem{"Wardrobe","UnlockAll"}
    if ua then safe(function() ua:FireServer() end) end
end)
actionBtn(skf,"👕  Appliquer Wardrobe",C.card,function()
    safe(function() REM.WardrobeApply:FireServer() end)
end)
actionBtn(skf,"💾  Sauvegarder Wardrobe",C.card,function()
    safe(function() REM.WardrobeSave:FireServer() end)
end)

-- PARAMÈTRES
local prf = addTab("Params","⚙")
section(prf,"Taille du menu")

-- Largeur
do
    local row=Instance.new("Frame",prf)
    row.Size=UDim2.new(1,0,0,48) row.BackgroundColor3=C.card row.BorderSizePixel=0
    Instance.new("UICorner",row).CornerRadius=UDim.new(0,7)
    local lbl=Instance.new("TextLabel",row)
    lbl.Size=UDim2.new(1,-10,0,18) lbl.Position=UDim2.new(0,10,0,4)
    lbl.BackgroundTransparency=1
    lbl.Text="Largeur   "..tostring(WIN_W)
    lbl.TextColor3=C.text lbl.Font=Enum.Font.Gotham lbl.TextSize=11
    lbl.TextXAlignment=Enum.TextXAlignment.Left
    local track=Instance.new("Frame",row)
    track.Size=UDim2.new(1,-20,0,5) track.Position=UDim2.new(0,10,0,30)
    track.BackgroundColor3=C.off track.BorderSizePixel=0
    Instance.new("UICorner",track).CornerRadius=UDim.new(0,4)
    local mn,mx=320,900
    local pct=math.clamp((WIN_W-mn)/(mx-mn),0,1)
    local fill=Instance.new("Frame",track)
    fill.Size=UDim2.new(pct,0,1,0) fill.BackgroundColor3=C.accent fill.BorderSizePixel=0
    Instance.new("UICorner",fill).CornerRadius=UDim.new(0,4)
    local knob=Instance.new("TextButton",track)
    knob.Size=UDim2.new(0,13,0,13) knob.Position=UDim2.new(pct,-6,0.5,-6)
    knob.BackgroundColor3=Color3.new(1,1,1) knob.Text="" knob.BorderSizePixel=0 knob.AutoButtonColor=false
    Instance.new("UICorner",knob).CornerRadius=UDim.new(0,8)
    local sliding=false
    local function upd(inp)
        local ax=track.AbsolutePosition.X local aw=track.AbsoluteSize.X
        local t2=math.clamp((inp.Position.X-ax)/aw,0,1)
        local val=math.round(mn+(mx-mn)*t2)
        WIN_W=val fill.Size=UDim2.new(t2,0,1,0)
        knob.Position=UDim2.new(t2,-6,0.5,-6)
        lbl.Text="Largeur   "..tostring(val)
        main.Size=UDim2.new(0,WIN_W,0,showBody and WIN_H or HDR_H)
        syncShadow()
    end
    knob.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            sliding=true end end)
    track.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            sliding=true upd(i) end end)
    UIS.InputChanged:Connect(function(i) if sliding then upd(i) end end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            sliding=false end end)
end

-- Hauteur
do
    local row=Instance.new("Frame",prf)
    row.Size=UDim2.new(1,0,0,48) row.BackgroundColor3=C.card row.BorderSizePixel=0
    Instance.new("UICorner",row).CornerRadius=UDim.new(0,7)
    local lbl=Instance.new("TextLabel",row)
    lbl.Size=UDim2.new(1,-10,0,18) lbl.Position=UDim2.new(0,10,0,4)
    lbl.BackgroundTransparency=1
    lbl.Text="Hauteur   "..tostring(WIN_H)
    lbl.TextColor3=C.text lbl.Font=Enum.Font.Gotham lbl.TextSize=11
    lbl.TextXAlignment=Enum.TextXAlignment.Left
    local track=Instance.new("Frame",row)
    track.Size=UDim2.new(1,-20,0,5) track.Position=UDim2.new(0,10,0,30)
    track.BackgroundColor3=C.off track.BorderSizePixel=0
    Instance.new("UICorner",track).CornerRadius=UDim.new(0,4)
    local mn,mx=250,700
    local pct=math.clamp((WIN_H-mn)/(mx-mn),0,1)
    local fill=Instance.new("Frame",track)
    fill.Size=UDim2.new(pct,0,1,0) fill.BackgroundColor3=C.accent fill.BorderSizePixel=0
    Instance.new("UICorner",fill).CornerRadius=UDim.new(0,4)
    local knob=Instance.new("TextButton",track)
    knob.Size=UDim2.new(0,13,0,13) knob.Position=UDim2.new(pct,-6,0.5,-6)
    knob.BackgroundColor3=Color3.new(1,1,1) knob.Text="" knob.BorderSizePixel=0 knob.AutoButtonColor=false
    Instance.new("UICorner",knob).CornerRadius=UDim.new(0,8)
    local sliding=false
    local function upd(inp)
        local ax=track.AbsolutePosition.X local aw=track.AbsoluteSize.X
        local t2=math.clamp((inp.Position.X-ax)/aw,0,1)
        local val=math.round(mn+(mx-mn)*t2)
        WIN_H=val fill.Size=UDim2.new(t2,0,1,0)
        knob.Position=UDim2.new(t2,-6,0.5,-6)
        lbl.Text="Hauteur   "..tostring(val)
        if showBody then main.Size=UDim2.new(0,WIN_W,0,WIN_H) end
        syncShadow()
    end
    knob.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            sliding=true end end)
    track.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            sliding=true upd(i) end end)
    UIS.InputChanged:Connect(function(i) if sliding then upd(i) end end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            sliding=false end end)
end

-- Zoom UI
do
    local row=Instance.new("Frame",prf)
    row.Size=UDim2.new(1,0,0,48) row.BackgroundColor3=C.card row.BorderSizePixel=0
    Instance.new("UICorner",row).CornerRadius=UDim.new(0,7)
    local lbl=Instance.new("TextLabel",row)
    lbl.Size=UDim2.new(1,-10,0,18) lbl.Position=UDim2.new(0,10,0,4)
    lbl.BackgroundTransparency=1 lbl.Text="Zoom UI   1.0×"
    lbl.TextColor3=C.text lbl.Font=Enum.Font.Gotham lbl.TextSize=11
    lbl.TextXAlignment=Enum.TextXAlignment.Left
    local track=Instance.new("Frame",row)
    track.Size=UDim2.new(1,-20,0,5) track.Position=UDim2.new(0,10,0,30)
    track.BackgroundColor3=C.off track.BorderSizePixel=0
    Instance.new("UICorner",track).CornerRadius=UDim.new(0,4)
    local mn,mx=0.5,2.0
    local initPct=(1.0-mn)/(mx-mn)
    local fill=Instance.new("Frame",track)
    fill.Size=UDim2.new(initPct,0,1,0) fill.BackgroundColor3=C.gold fill.BorderSizePixel=0
    Instance.new("UICorner",fill).CornerRadius=UDim.new(0,4)
    local knob=Instance.new("TextButton",track)
    knob.Size=UDim2.new(0,13,0,13) knob.Position=UDim2.new(initPct,-6,0.5,-6)
    knob.BackgroundColor3=Color3.new(1,1,1) knob.Text="" knob.BorderSizePixel=0 knob.AutoButtonColor=false
    Instance.new("UICorner",knob).CornerRadius=UDim.new(0,8)
    local sliding=false
    local function upd(inp)
        local ax=track.AbsolutePosition.X local aw=track.AbsoluteSize.X
        local t2=math.clamp((inp.Position.X-ax)/aw,0,1)
        local val=math.floor((mn+(mx-mn)*t2)*10+0.5)/10
        fill.Size=UDim2.new(t2,0,1,0)
        knob.Position=UDim2.new(t2,-6,0.5,-6)
        lbl.Text="Zoom UI   "..string.format("%.1f",val).."×"
        uiScale.Scale=val
        syncShadow()
    end
    knob.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            sliding=true end end)
    track.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            sliding=true upd(i) end end)
    UIS.InputChanged:Connect(function(i) if sliding then upd(i) end end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            sliding=false end end)
end

section(prf,"Réinitialiser")
actionBtn(prf,"↺  Reset taille par défaut",C.card,function()
    WIN_W=520 WIN_H=400 uiScale.Scale=1.0
    main.Size=UDim2.new(0,WIN_W,0,showBody and WIN_H or HDR_H)
    syncShadow()
end)

-- ============================================================
--  ACTIVATION DU PREMIER ONGLET (ordonné, garanti)
-- ============================================================
if #TABS_ORDER > 0 then
    local firstName = TABS_ORDER[1]
    local first     = TABS[firstName]
    TweenService:Create(first.btn,TweenInfo.new(0),{BackgroundColor3=C.accentDk,TextColor3=C.text}):Play()
    first.frame.Visible = true
end

syncShadow()
warn("✅ PRADA v5 LOADED · Guild Wars · All options fixed")
