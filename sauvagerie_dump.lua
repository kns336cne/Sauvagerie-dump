-- ============================================================
--  SAUVAGERIE GUILD WARS | CHEAT MOBILE | Delta Executor
--  Menu UI custom : rose/noir, tabbed, draggable, sliders
-- ============================================================

local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService   = game:GetService("TweenService")
local Workspace      = game:GetService("Workspace")
local CoreGui        = game:GetService("CoreGui")

local lp            = Players.LocalPlayer
local cam           = Workspace.CurrentCamera
local mouse         = lp:GetMouse()

-- ============================================================
--  CONFIG (édite ici)
-- ============================================================
local CFG = {
    -- Visual
    ESP_Enabled      = false,
    Highlight        = false,
    Box              = false,
    Name             = false,
    Distance         = false,
    HealthBar        = false,
    HealthText       = false,
    Tracer           = false,
    Skeleton         = false,
    CouleurSkeleton  = Color3.fromRGB(255, 105, 180),
    RainbowSkeleton  = false,
    SkeletonRainbowSpeed = 12,
    CouleurTracer    = Color3.fromRGB(255, 105, 180),
    CouleurBox       = Color3.fromRGB(255, 105, 180),
    RainbowTracer    = false,
    RainbowBox       = false,
    ESPDistance      = 2500,

    -- Combat
    ShowFOV          = true,
    FOVSize          = 130,
    FOVColor         = Color3.fromRGB(255, 105, 180),
    Aimbot           = false,
    SilentAim        = false,
    AimUseFOV        = true,
    SilentUseFOV     = true,
    AimWallCheck     = false,
    SilentWallCheck  = true,
    AimTeamCheck     = true,
    SilentTeamCheck  = true,
    AimInstant       = false,
    SilentMaxDist    = 350,
    AimLegit         = false,
    AimSmooth        = 85,
    AimMaxDist       = 600,
    AimPart          = "Closest",   -- Head / Torso / Closest
    SilentPart       = "Head",
    SilentHitChance  = 100,

    -- Farms
    RayonZone        = 25,
    AutoFarm         = false,
    LockNPC          = false,
    ZoneSol          = false,

    -- Player
    SpeedBoost       = false,
    WalkSpeed        = 50,
    Noclip           = false,
    Fly              = false,
    FlySpeed         = 60,
    VehicleFly       = false,
    VehicleFlySpeed  = 80,

    -- Skin
    Invisible        = false,
    SkinVoid         = false,
    RainbowOutfit    = false,
    OutfitRainbowSpeed = 5,
    SauvagerieSkin   = false,
    TenuePerso       = false,
    TenueReaper      = false,
    TenueAkatsuki    = false,
    TenueHamster     = false,
    Tenue92i         = false,
    RetirerTenues3D  = false,
}

-- ============================================================
--  COULEURS UI
-- ============================================================
local PINK   = Color3.fromRGB(255, 90, 170)
local DARK   = Color3.fromRGB(18, 10, 22)
local PANEL  = Color3.fromRGB(28, 16, 34)
local BORDER = Color3.fromRGB(220, 50, 140)
local TEXT   = Color3.fromRGB(240, 240, 240)
local DIMTEXT= Color3.fromRGB(160, 140, 165)
local GREEN  = Color3.fromRGB(80, 220, 100)
local RED    = Color3.fromRGB(220, 60, 60)
local BLUE   = Color3.fromRGB(80, 130, 220)

-- ============================================================
--  HELPERS
-- ============================================================
local function lerp(a, b, t) return a + (b - a) * t end

local function worldToScreen(pos)
    local s, v = pcall(function() return cam:WorldToViewportPoint(pos) end)
    if s and v.Z > 0 then return Vector2.new(v.X, v.Y), true end
    return Vector2.new(0,0), false
end

local function getTeam(p)
    return p and p.Team or nil
end

local function isSameTeam(p)
    return getTeam(p) == getTeam(lp)
end

local function getChar(p)
    return p and p.Character
end

local function getRootPart(p)
    local c = getChar(p)
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getHead(p)
    local c = getChar(p)
    return c and c:FindFirstChild("Head")
end

local function getHum(p)
    local c = getChar(p)
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function isAlive(p)
    local h = getHum(p)
    return h and h.Health > 0
end

local function wallCheck(origin, target)
    local dir = (target - origin).Unit * (target - origin).Magnitude
    local ray  = RaycastParams.new()
    ray.FilterType = Enum.RaycastFilterType.Exclude
    local lc = getChar(lp)
    if lc then ray.FilterDescendantsInstances = {lc} end
    local res = Workspace:Raycast(origin, dir, ray)
    if not res then return true end
    local hit = res.Instance
    local inChar = false
    for _, pl in ipairs(Players:GetPlayers()) do
        local c = getChar(pl)
        if c and hit:IsDescendantOf(c) then inChar = true break end
    end
    return inChar
end

-- ============================================================
--  DRAWING POOL
-- ============================================================
local drawings = {}
local function newDraw(cls, props)
    local d = Drawing.new(cls)
    for k,v in pairs(props) do d[k] = v end
    table.insert(drawings, d)
    return d
end

local function clearDrawings()
    for _, d in ipairs(drawings) do pcall(function() d:Remove() end) end
    drawings = {}
end

-- ============================================================
--  ESP DATA
-- ============================================================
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
        box       = newDraw("Square",{Visible=false,Color=CFG.CouleurBox,Thickness=1.5,Filled=false}),
        name      = newDraw("Text",  {Visible=false,Color=TEXT,Size=13,Font=Drawing.Fonts.UI,Outline=true}),
        distance  = newDraw("Text",  {Visible=false,Color=DIMTEXT,Size=11,Font=Drawing.Fonts.UI,Outline=true}),
        healthBg  = newDraw("Square",{Visible=false,Color=Color3.fromRGB(0,0,0),Thickness=1,Filled=true}),
        healthFg  = newDraw("Square",{Visible=false,Color=GREEN,Thickness=1,Filled=true}),
        healthTxt = newDraw("Text",  {Visible=false,Color=TEXT,Size=10,Font=Drawing.Fonts.UI,Outline=true}),
        tracer    = newDraw("Line",  {Visible=false,Color=CFG.CouleurTracer,Thickness=1}),
        highlight = nil,
        bones     = {},
    }
    for _ = 1, #BONES do
        table.insert(d.bones, newDraw("Line",{Visible=false,Color=CFG.CouleurSkeleton,Thickness=1}))
    end
    espData[p] = d
end

local function removeESP(p)
    local d = espData[p]
    if not d then return end
    for _, obj in pairs(d) do
        if type(obj) == "table" then
            for _, l in ipairs(obj) do pcall(function() l:Remove() end) end
        elseif typeof(obj) == "Instance" then
            pcall(function() obj:Destroy() end)
        elseif obj and typeof(obj) ~= "boolean" then
            pcall(function() obj:Remove() end)
        end
    end
    espData[p] = nil
end

-- ============================================================
--  FOV CIRCLE
-- ============================================================
local fovCircle = newDraw("Circle",{
    Visible   = CFG.ShowFOV,
    Color     = CFG.FOVColor,
    Thickness = 1.5,
    Filled    = false,
    NumSides  = 64,
    Radius    = CFG.FOVSize,
})

-- ============================================================
--  CLOSEST TARGET UTIL
-- ============================================================
local function getClosestTarget(useFov, maxDist, wallCheck_, teamCheck)
    local vp     = cam.ViewportSize
    local center = Vector2.new(vp.X/2, vp.Y/2)
    local best, bestDist = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p == lp then continue end
        if teamCheck and isSameTeam(p) then continue end
        if not isAlive(p) then continue end
        local root = getRootPart(p)
        if not root then continue end
        local dist3d = (root.Position - cam.CFrame.Position).Magnitude
        if dist3d > maxDist then continue end
        local sp, vis = worldToScreen(root.Position)
        if not vis then continue end
        local d2 = (sp - center).Magnitude
        if useFov and d2 > CFG.FOVSize then continue end
        if wallCheck_ and not wallCheck(cam.CFrame.Position, root.Position) then continue end
        if d2 < bestDist then bestDist = d2 best = p end
    end
    return best
end

local function getPartPos(p, part)
    local c = getChar(p)
    if not c then return nil end
    if part == "Closest" then
        local vp = cam.ViewportSize
        local center = Vector2.new(vp.X/2, vp.Y/2)
        local best, bd = nil, math.huge
        for _, pt in ipairs({"Head","UpperTorso","HumanoidRootPart"}) do
            local b = c:FindFirstChild(pt)
            if b then
                local sp, v = worldToScreen(b.Position)
                if v then
                    local d = (sp - center).Magnitude
                    if d < bd then bd = d best = b end
                end
            end
        end
        return best and best.Position
    else
        local b = c:FindFirstChild(part)
        return b and b.Position
    end
end

-- ============================================================
--  AIMBOT
-- ============================================================
local function runAimbot()
    if not CFG.Aimbot then return end
    local target = getClosestTarget(CFG.AimUseFOV, CFG.AimMaxDist, CFG.AimWallCheck, CFG.AimTeamCheck)
    if not target then return end
    local pos = getPartPos(target, CFG.AimPart)
    if not pos then return end
    if CFG.AimInstant then
        cam.CFrame = CFrame.new(cam.CFrame.Position, pos)
        return
    end
    local sp  = worldToScreen(pos)
    local vp  = cam.ViewportSize
    local center = Vector2.new(vp.X/2, vp.Y/2)
    local smooth = math.clamp(CFG.AimSmooth, 1, 100) / 100
    local delta  = (sp - center) * (1 - smooth) * 0.1
    -- move camera via CFrame interpolation
    local lookAt = pos + Vector3.new(delta.X * 0.01, -delta.Y * 0.01, 0)
    cam.CFrame = CFrame.new(cam.CFrame.Position, lookAt)
end

-- ============================================================
--  SILENT AIM
-- ============================================================
local silentTarget = nil

local function hookSilentAim()
    local orig = game:GetService("Players").LocalPlayer
    -- Delta executor hookshot via namecall hook
    local mt = getrawmetatable(game)
    if not mt then return end
    local old_namecall
    local ok = pcall(function()
        setreadonly(mt, false)
        old_namecall = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if CFG.SilentAim and method == "FireServer" then
                local args = {...}
                -- trouver le Remote d'attaque (nom variable selon le jeu)
                -- on redirige la position vers la tête cible
                local target = getClosestTarget(CFG.SilentUseFOV, CFG.SilentMaxDist, CFG.SilentWallCheck, CFG.SilentTeamCheck)
                if target then
                    if CFG.SilentHitChance < 100 and math.random(1,100) > CFG.SilentHitChance then
                        -- miss intentionnel
                    else
                        local c = getChar(target)
                        if c then
                            local part = c:FindFirstChild(CFG.SilentPart) or c:FindFirstChild("HumanoidRootPart")
                            if part then
                                -- remplacer Vector3/CFrame dans les args
                                for i, v in ipairs(args) do
                                    if typeof(v) == "Vector3" then
                                        args[i] = part.Position
                                    elseif typeof(v) == "CFrame" then
                                        args[i] = CFrame.new(part.Position)
                                    elseif typeof(v) == "Instance" and v:IsA("BasePart") then
                                        args[i] = part
                                    end
                                end
                            end
                        end
                    end
                end
                return old_namecall(self, table.unpack(args))
            end
            return old_namecall(self, ...)
        end)
        setreadonly(mt, true)
    end)
    if not ok then
        warn("[SAUVAGERIE] Silent Aim hook non supporté sur cet executor")
    end
end

hookSilentAim()

-- ============================================================
--  PLAYER MODS
-- ============================================================
local flyConn, noclipConn

local function applySpeed()
    local c = getChar(lp)
    if not c then return end
    local h = c:FindFirstChildOfClass("Humanoid")
    if not h then return end
    if CFG.SpeedBoost then
        h.WalkSpeed = CFG.WalkSpeed
    else
        h.WalkSpeed = 16
    end
end

local function startFly()
    if flyConn then flyConn:Disconnect() end
    local c = getChar(lp)
    if not c then return end
    local root = c:FindFirstChild("HumanoidRootPart")
    local hum  = c:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    hum.PlatformStand = true
    local bp = Instance.new("BodyVelocity", root)
    bp.MaxForce = Vector3.new(1e9,1e9,1e9)
    bp.Velocity = Vector3.zero
    local bg = Instance.new("BodyGyro", root)
    bg.MaxTorque = Vector3.new(1e9,1e9,1e9)
    bg.D = 500
    flyConn = RunService.Heartbeat:Connect(function()
        if not CFG.Fly then
            bp:Destroy() bg:Destroy()
            hum.PlatformStand = false
            return
        end
        local mv = Vector3.zero
        local cf = cam.CFrame
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then mv = mv + cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then mv = mv - cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then mv = mv - cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then mv = mv + cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then mv = mv + Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then mv = mv - Vector3.new(0,1,0) end
        if mv.Magnitude > 0 then mv = mv.Unit end
        bp.Velocity = mv * CFG.FlySpeed
        bg.CFrame   = cf
    end)
end

local function stopFly()
    if flyConn then flyConn:Disconnect() flyConn = nil end
    local c = getChar(lp)
    if not c then return end
    local root = c:FindFirstChild("HumanoidRootPart")
    if root then
        for _, obj in ipairs(root:GetChildren()) do
            if obj:IsA("BodyVelocity") or obj:IsA("BodyGyro") then obj:Destroy() end
        end
    end
    local h = c:FindFirstChildOfClass("Humanoid")
    if h then h.PlatformStand = false end
end

local function startNoclip()
    if noclipConn then noclipConn:Disconnect() end
    noclipConn = RunService.Stepped:Connect(function()
        if not CFG.Noclip then noclipConn:Disconnect() return end
        local c = getChar(lp)
        if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end)
end

local function setInvisible(state)
    local c = getChar(lp)
    if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then
            p.LocalTransparencyModifier = state and 1 or 0
        end
    end
end

local function setSkinVoid(state)
    local c = getChar(lp)
    if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("SpecialMesh") or p:IsA("CharacterMesh") then
            p.MeshId = state and "" or p.MeshId
        end
        if p:IsA("Shirt") or p:IsA("Pants") or p:IsA("ShirtGraphic") then
            pcall(function() p:Destroy() end)
        end
    end
end

-- ============================================================
--  AUTO-FARM
-- ============================================================
local farmConn

local function startAutoFarm()
    if farmConn then farmConn:Disconnect() end
    farmConn = RunService.Heartbeat:Connect(function()
        if not CFG.AutoFarm then farmConn:Disconnect() return end
        -- cherche les mobs/NPC à proximité
        local root = getRootPart(lp)
        if not root then return end
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Humanoid") and obj.Health > 0 then
                local parent = obj.Parent
                -- skip joueurs
                local isPlayer = false
                for _, p in ipairs(Players:GetPlayers()) do
                    if getChar(p) == parent then isPlayer = true break end
                end
                if not isPlayer then
                    local rp = parent:FindFirstChild("HumanoidRootPart")
                    if rp and (rp.Position - root.Position).Magnitude < CFG.RayonZone * 10 then
                        -- tp sur le mob et attaque
                        root.CFrame = CFrame.new(rp.Position + Vector3.new(0,2,2))
                        -- fire remote d'attaque si détectée
                        local remote = Workspace:FindFirstChild("AttackRemote", true)
                            or game:GetService("ReplicatedStorage"):FindFirstChild("AttackRemote", true)
                        if remote and remote:IsA("RemoteEvent") then
                            remote:FireServer(parent, rp.Position)
                        end
                        break
                    end
                end
            end
        end
    end)
end

local function startLockNPC()
    -- lock caméra sur le NPC le plus proche
    local root = getRootPart(lp)
    if not root then return end
    local best, bd = nil, math.huge
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Humanoid") and obj.Health > 0 then
            local parent = obj.Parent
            local isPlayer = false
            for _, p in ipairs(Players:GetPlayers()) do
                if getChar(p) == parent then isPlayer = true break end
            end
            if not isPlayer then
                local rp = parent:FindFirstChild("HumanoidRootPart")
                if rp then
                    local d = (rp.Position - root.Position).Magnitude
                    if d < bd then bd = d best = rp end
                end
            end
        end
    end
    if best then
        cam.CFrame = CFrame.new(cam.CFrame.Position, best.Position)
    end
end

-- ============================================================
--  RAINBOW UTIL
-- ============================================================
local rainbowHue = 0
local function rainbowColor()
    return Color3.fromHSV(rainbowHue, 1, 1)
end

-- ============================================================
--  ESP UPDATE LOOP
-- ============================================================
local function updateESP()
    local vp = cam.ViewportSize

    -- FOV circle
    fovCircle.Visible = CFG.ShowFOV
    fovCircle.Color   = CFG.FOVColor
    fovCircle.Radius  = CFG.FOVSize
    fovCircle.Position = Vector2.new(vp.X/2, vp.Y/2)

    for _, p in ipairs(Players:GetPlayers()) do
        if p == lp then continue end
        ensureESP(p)
        local d = espData[p]
        if not d then continue end

        local visible = CFG.ESP_Enabled and isAlive(p)
        local c = getChar(p)
        local root = getRootPart(p)
        local head = getHead(p)

        if not visible or not c or not root or not head then
            for k, obj in pairs(d) do
                if type(obj) == "table" then
                    for _, l in ipairs(obj) do pcall(function() l.Visible = false end) end
                elseif obj and typeof(obj) ~= "Instance" and typeof(obj) ~= "boolean" then
                    pcall(function() obj.Visible = false end)
                end
            end
            if d.highlight then d.highlight.Enabled = false end
            continue
        end

        local dist3d = (root.Position - cam.CFrame.Position).Magnitude
        if dist3d > CFG.ESPDistance then
            for k, obj in pairs(d) do
                if type(obj) == "table" then
                    for _, l in ipairs(obj) do pcall(function() l.Visible = false end) end
                elseif obj and typeof(obj) ~= "Instance" and typeof(obj) ~= "boolean" then
                    pcall(function() obj.Visible = false end)
                end
            end
            continue
        end

        -- Highlight
        if CFG.Highlight then
            if not d.highlight then
                local hl = Instance.new("SelectionBox")
                hl.Adornee  = c
                hl.Color3   = PINK
                hl.LineThickness = 0.08
                hl.Parent   = CoreGui
                d.highlight = hl
            end
            d.highlight.Enabled = true
            d.highlight.Color3  = CFG.CouleurBox
        elseif d.highlight then
            d.highlight.Enabled = false
        end

        -- bounding box calcul
        local topSp,  topVis  = worldToScreen(head.Position + Vector3.new(0, head.Size.Y/2 + 0.1, 0))
        local rootSp, rootVis = worldToScreen(root.Position - Vector3.new(0, 2.5, 0))
        if not topVis or not rootVis then
            d.box.Visible = false
            continue
        end
        local height = math.abs(rootSp.Y - topSp.Y)
        local width  = height * 0.5
        local bx     = topSp.X - width/2
        local by     = topSp.Y

        local boxColor = CFG.RainbowBox and rainbowColor() or CFG.CouleurBox

        -- Box
        d.box.Visible  = CFG.Box
        d.box.Color    = boxColor
        d.box.Position = Vector2.new(bx, by)
        d.box.Size     = Vector2.new(width, height)

        -- Name
        d.name.Visible   = CFG.Name
        d.name.Text      = p.Name
        d.name.Position  = Vector2.new(topSp.X, by - 15)

        -- Distance
        d.distance.Visible  = CFG.Distance
        d.distance.Text     = string.format("%.0fm", dist3d)
        d.distance.Position = Vector2.new(topSp.X, by + height + 2)

        -- Health
        local hum   = getHum(p)
        local hp    = hum and hum.Health or 0
        local maxHp = hum and hum.MaxHealth or 100
        local hpPct = math.clamp(hp/maxHp, 0, 1)
        local hpH   = height
        local hpX   = bx - 6

        d.healthBg.Visible  = CFG.HealthBar
        d.healthBg.Position = Vector2.new(hpX - 2, by)
        d.healthBg.Size     = Vector2.new(4, hpH)

        d.healthFg.Visible  = CFG.HealthBar
        d.healthFg.Color    = Color3.fromRGB(math.floor((1-hpPct)*255), math.floor(hpPct*255), 50)
        d.healthFg.Position = Vector2.new(hpX - 2, by + hpH * (1 - hpPct))
        d.healthFg.Size     = Vector2.new(4, hpH * hpPct)

        d.healthTxt.Visible   = CFG.HealthText
        d.healthTxt.Text      = string.format("%.0f/%.0f", hp, maxHp)
        d.healthTxt.Position  = Vector2.new(bx + width + 3, by + height/2)

        -- Tracer
        local tracerColor = CFG.RainbowTracer and rainbowColor() or CFG.CouleurTracer
        d.tracer.Visible = CFG.Tracer
        d.tracer.Color   = tracerColor
        d.tracer.From    = Vector2.new(vp.X/2, vp.Y)
        d.tracer.To      = rootSp

        -- Skeleton
        local skelColor = CFG.RainbowSkeleton and rainbowColor() or CFG.CouleurSkeleton
        for i, pair in ipairs(BONES) do
            local b1 = c:FindFirstChild(pair[1])
            local b2 = c:FindFirstChild(pair[2])
            local line = d.bones[i]
            if b1 and b2 then
                local sp1, v1 = worldToScreen(b1.Position)
                local sp2, v2 = worldToScreen(b2.Position)
                line.Visible = CFG.Skeleton and v1 and v2
                line.Color   = skelColor
                line.From    = sp1
                line.To      = sp2
            else
                line.Visible = false
            end
        end
    end
end

-- ============================================================
--  MAIN LOOP
-- ============================================================
RunService.Heartbeat:Connect(function(dt)
    rainbowHue = (rainbowHue + dt * CFG.SkeletonRainbowSpeed / 100) % 1

    updateESP()
    runAimbot()

    if CFG.SpeedBoost then applySpeed() end
    if CFG.Fly and not flyConn then startFly() end
    if not CFG.Fly and flyConn then stopFly() end
    if CFG.Noclip and not noclipConn then startNoclip() end
    if CFG.AutoFarm then startAutoFarm() end

    -- Rainbow outfit
    if CFG.RainbowOutfit then
        local c = getChar(lp)
        if c then
            local col = rainbowColor()
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
                    p.Color = col
                end
            end
        end
    end

    -- Invisible tick
    if CFG.Invisible then setInvisible(true) end
end)

-- ============================================================
--  CHARACTER RECONNECT
-- ============================================================
lp.CharacterAdded:Connect(function(char)
    char:WaitForChild("HumanoidRootPart")
    wait(0.5)
    if CFG.SpeedBoost then applySpeed() end
    if CFG.Fly then startFly() end
    if CFG.Noclip then startNoclip() end
    if CFG.Invisible then setInvisible(true) end
end)

Players.PlayerRemoving:Connect(function(p)
    removeESP(p)
end)

-- ============================================================
--  GUI — MENU
-- ============================================================
-- Nettoyage précédent
if CoreGui:FindFirstChild("SauvagerieMenu") then
    CoreGui:FindFirstChild("SauvagerieMenu"):Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name           = "SauvagerieMenu"
ScreenGui.ResetOnSpawn   = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent         = CoreGui

-- ── Fenêtre principale ───────────────────────────────────────
local WIN_W, WIN_H = 760, 500
local mainFrame = Instance.new("Frame")
mainFrame.Name              = "Main"
mainFrame.Size              = UDim2.new(0, WIN_W, 0, WIN_H)
mainFrame.Position          = UDim2.new(0.5, -WIN_W/2, 0.5, -WIN_H/2)
mainFrame.BackgroundColor3  = DARK
mainFrame.BorderSizePixel   = 0
mainFrame.ClipsDescendants  = true
mainFrame.Active            = true
mainFrame.Parent            = ScreenGui

-- Gradient de fond
local uig = Instance.new("UIGradient", mainFrame)
uig.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(14,8,20)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(30,12,38)),
}
uig.Rotation = 135

-- Bordure rose
local stroke = Instance.new("UIStroke", mainFrame)
stroke.Color     = BORDER
stroke.Thickness = 2
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

-- Coins arrondis
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0,12)

-- ── HEADER ───────────────────────────────────────────────────
local header = Instance.new("Frame")
header.Name             = "Header"
header.Size             = UDim2.new(1,0,0,52)
header.BackgroundColor3 = Color3.fromRGB(0,0,0)
header.BackgroundTransparency = 0.5
header.BorderSizePixel  = 0
header.ZIndex           = 5
header.Parent           = mainFrame

local headerGrad = Instance.new("UIGradient", header)
headerGrad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(180,30,100)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(100,10,60)),
}
headerGrad.Rotation = 90

-- Logo + titre
local logoLbl = Instance.new("TextLabel")
logoLbl.Size               = UDim2.new(0,220,1,0)
logoLbl.Position           = UDim2.new(0,12,0,0)
logoLbl.BackgroundTransparency = 1
logoLbl.Text               = "⚔ SAUVAGERIE"
logoLbl.TextColor3         = Color3.fromRGB(255,255,255)
logoLbl.Font               = Enum.Font.GothamBold
logoLbl.TextSize           = 18
logoLbl.TextXAlignment     = Enum.TextXAlignment.Left
logoLbl.ZIndex             = 6
logoLbl.Parent             = header

local subLbl = Instance.new("TextLabel")
subLbl.Size               = UDim2.new(0,160,0,18)
subLbl.Position           = UDim2.new(0,14,0,32)
subLbl.BackgroundTransparency = 1
subLbl.Text               = "GUILD WARS · ROBLOX"
subLbl.TextColor3         = Color3.fromRGB(255,180,220)
subLbl.Font               = Enum.Font.Gotham
subLbl.TextSize           = 11
subLbl.ZIndex             = 6
subLbl.Parent             = header

local playerLbl = Instance.new("TextLabel")
playerLbl.Size               = UDim2.new(0,280,1,0)
playerLbl.Position           = UDim2.new(1,-290,0,0)
playerLbl.BackgroundTransparency = 1
playerLbl.Text               = "PLAYER: "..lp.Name
playerLbl.TextColor3         = Color3.fromRGB(255,255,255)
playerLbl.Font               = Enum.Font.GothamBold
playerLbl.TextSize           = 13
playerLbl.TextXAlignment     = Enum.TextXAlignment.Right
playerLbl.ZIndex             = 6
playerLbl.Parent             = header

local timeLbl = Instance.new("TextLabel")
timeLbl.Size               = UDim2.new(0,280,0,18)
timeLbl.Position           = UDim2.new(1,-290,0,32)
timeLbl.BackgroundTransparency = 1
timeLbl.Text               = "TIME LEFT: --"
timeLbl.TextColor3         = Color3.fromRGB(255,220,240)
timeLbl.Font               = Enum.Font.Gotham
timeLbl.TextSize           = 12
timeLbl.TextXAlignment     = Enum.TextXAlignment.Right
timeLbl.ZIndex             = 6
timeLbl.Parent             = header

-- Bouton toggle (hide/show)
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size               = UDim2.new(0,30,0,30)
toggleBtn.Position           = UDim2.new(0, WIN_W - 40, 0, 10)
toggleBtn.BackgroundColor3   = Color3.fromRGB(50,20,55)
toggleBtn.Text               = "−"
toggleBtn.TextColor3         = Color3.fromRGB(255,255,255)
toggleBtn.Font               = Enum.Font.GothamBold
toggleBtn.TextSize           = 18
toggleBtn.BorderSizePixel    = 0
toggleBtn.ZIndex             = 10
toggleBtn.Parent             = header
Instance.new("UICorner",toggleBtn).CornerRadius = UDim.new(0,6)

local bodyVisible = true
local bodyFrame   -- défini plus bas

toggleBtn.MouseButton1Click:Connect(function()
    bodyVisible = not bodyVisible
    bodyFrame.Visible = bodyVisible
    toggleBtn.Text    = bodyVisible and "−" or "+"
    mainFrame.Size    = bodyVisible and UDim2.new(0,WIN_W,0,WIN_H)
                        or UDim2.new(0,WIN_W,0,52)
end)

-- ── DRAG (mobile-friendly) ────────────────────────────────────
local dragging, dragStart, startPos
header.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.Touch
    or inp.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging  = true
        dragStart = inp.Position
        startPos  = mainFrame.Position
    end
end)
UserInputService.InputChanged:Connect(function(inp)
    if dragging and (inp.UserInputType == Enum.UserInputType.Touch
                  or inp.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = inp.Position - dragStart
        mainFrame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)
UserInputService.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.Touch
    or inp.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- ── BODY ─────────────────────────────────────────────────────
bodyFrame = Instance.new("Frame")
bodyFrame.Name             = "Body"
bodyFrame.Size             = UDim2.new(1,0,1,-52)
bodyFrame.Position         = UDim2.new(0,0,0,52)
bodyFrame.BackgroundTransparency = 1
bodyFrame.BorderSizePixel  = 0
bodyFrame.Parent           = mainFrame

-- ── SIDEBAR TABS ─────────────────────────────────────────────
local sidebar = Instance.new("Frame")
sidebar.Name             = "Sidebar"
sidebar.Size             = UDim2.new(0,160,1,0)
sidebar.BackgroundColor3 = Color3.fromRGB(12,6,18)
sidebar.BorderSizePixel  = 0
sidebar.Parent           = bodyFrame

local sideList = Instance.new("UIListLayout", sidebar)
sideList.FillDirection  = Enum.FillDirection.Vertical
sideList.Padding        = UDim.new(0,4)
sideList.HorizontalAlignment = Enum.HorizontalAlignment.Center
Instance.new("UIPadding",sidebar).PaddingTop = UDim.new(0,8)

-- ── CONTENT AREA ─────────────────────────────────────────────
local content = Instance.new("Frame")
content.Name             = "Content"
content.Size             = UDim2.new(1,-164,1,-4)
content.Position         = UDim2.new(0,163,0,2)
content.BackgroundTransparency = 1
content.Parent           = bodyFrame

-- ── SCROLL FRAME pour contenu ────────────────────────────────
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size                = UDim2.new(1,0,1,0)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel     = 0
scrollFrame.ScrollBarThickness  = 4
scrollFrame.ScrollBarImageColor3 = PINK
scrollFrame.CanvasSize          = UDim2.new(0,0,0,0)
scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollFrame.Parent              = content

local contentList = Instance.new("UIListLayout", scrollFrame)
contentList.FillDirection = Enum.FillDirection.Vertical
contentList.Padding       = UDim.new(0,6)
Instance.new("UIPadding",scrollFrame).PaddingLeft  = UDim.new(0,8)
local pp = Instance.new("UIPadding",scrollFrame)
pp.PaddingTop   = UDim.new(0,8)
pp.PaddingLeft  = UDim.new(0,8)
pp.PaddingRight = UDim.new(0,8)

-- ── HELPERS UI ───────────────────────────────────────────────
local TABS = {}
local activeTab = nil

local function newTabBtn(name)
    local btn = Instance.new("TextButton")
    btn.Name             = name
    btn.Size             = UDim2.new(0,145,0,38)
    btn.BackgroundColor3 = Color3.fromRGB(28,16,34)
    btn.TextColor3       = DIMTEXT
    btn.Font             = Enum.Font.GothamBold
    btn.TextSize         = 14
    btn.Text             = name
    btn.BorderSizePixel  = 0
    btn.AutoButtonColor  = false
    btn.Parent           = sidebar
    Instance.new("UICorner",btn).CornerRadius = UDim.new(0,8)
    return btn
end

local function activateTab(name)
    for n, t in pairs(TABS) do
        t.btn.BackgroundColor3 = Color3.fromRGB(28,16,34)
        t.btn.TextColor3       = DIMTEXT
        t.frame.Visible        = false
    end
    local t = TABS[name]
    if t then
        t.btn.BackgroundColor3 = PINK
        t.btn.TextColor3       = Color3.fromRGB(255,255,255)
        t.frame.Visible        = true
        activeTab = name
    end
end

local function addTab(name)
    local btn = newTabBtn(name)
    local frame = Instance.new("Frame")
    frame.Name             = name.."Frame"
    frame.Size             = UDim2.new(1,0,1,0)
    frame.BackgroundTransparency = 1
    frame.Visible          = false
    frame.Parent           = scrollFrame
    local list = Instance.new("UIListLayout",frame)
    list.FillDirection = Enum.FillDirection.Vertical
    list.Padding = UDim.new(0,6)
    TABS[name] = {btn=btn, frame=frame, list=list}
    btn.MouseButton1Click:Connect(function() activateTab(name) end)
    return frame
end

-- ── COMPOSANTS UI ────────────────────────────────────────────

-- Toggle row
local function addToggle(parent, label, cfgKey, onChange)
    local row = Instance.new("Frame")
    row.Size             = UDim2.new(1,-2,0,38)
    row.BackgroundColor3 = PANEL
    row.BorderSizePixel  = 0
    row.Parent           = parent
    Instance.new("UICorner",row).CornerRadius = UDim.new(0,8)
    Instance.new("UIStroke",row).Color = Color3.fromRGB(50,25,60)

    local lbl = Instance.new("TextLabel")
    lbl.Size               = UDim2.new(1,-80,1,0)
    lbl.Position           = UDim2.new(0,12,0,0)
    lbl.BackgroundTransparency = 1
    lbl.Text               = label
    lbl.TextColor3         = TEXT
    lbl.Font               = Enum.Font.Gotham
    lbl.TextSize           = 13
    lbl.TextXAlignment     = Enum.TextXAlignment.Left
    lbl.Parent             = row

    local pill = Instance.new("TextButton")
    pill.Size             = UDim2.new(0,56,0,24)
    pill.Position         = UDim2.new(1,-68,0.5,-12)
    pill.Text             = CFG[cfgKey] and "ON" or "OFF"
    pill.TextColor3       = Color3.fromRGB(255,255,255)
    pill.Font             = Enum.Font.GothamBold
    pill.TextSize         = 11
    pill.BorderSizePixel  = 0
    pill.AutoButtonColor  = false
    pill.BackgroundColor3 = CFG[cfgKey] and PINK or Color3.fromRGB(50,40,55)
    pill.Parent           = row
    Instance.new("UICorner",pill).CornerRadius = UDim.new(0,20)

    pill.MouseButton1Click:Connect(function()
        CFG[cfgKey] = not CFG[cfgKey]
        pill.Text             = CFG[cfgKey] and "ON" or "OFF"
        pill.BackgroundColor3 = CFG[cfgKey] and PINK or Color3.fromRGB(50,40,55)
        if onChange then onChange(CFG[cfgKey]) end
    end)
    return row
end

-- Slider row
local function addSlider(parent, label, cfgKey, minV, maxV, onChange)
    local row = Instance.new("Frame")
    row.Size             = UDim2.new(1,-2,0,52)
    row.BackgroundColor3 = PANEL
    row.BorderSizePixel  = 0
    row.Parent           = parent
    Instance.new("UICorner",row).CornerRadius = UDim.new(0,8)
    Instance.new("UIStroke",row).Color = Color3.fromRGB(50,25,60)

    local lbl = Instance.new("TextLabel")
    lbl.Size               = UDim2.new(1,-20,0,20)
    lbl.Position           = UDim2.new(0,12,0,4)
    lbl.BackgroundTransparency = 1
    lbl.Text               = label.."  "..tostring(CFG[cfgKey])
    lbl.TextColor3         = TEXT
    lbl.Font               = Enum.Font.Gotham
    lbl.TextSize           = 13
    lbl.TextXAlignment     = Enum.TextXAlignment.Left
    lbl.Parent             = row

    local track = Instance.new("Frame")
    track.Size             = UDim2.new(1,-24,0,6)
    track.Position         = UDim2.new(0,12,0,30)
    track.BackgroundColor3 = Color3.fromRGB(50,30,60)
    track.BorderSizePixel  = 0
    track.Parent           = row
    Instance.new("UICorner",track).CornerRadius = UDim.new(0,4)

    local fill = Instance.new("Frame")
    local pct  = (CFG[cfgKey] - minV) / (maxV - minV)
    fill.Size             = UDim2.new(pct,0,1,0)
    fill.BackgroundColor3 = PINK
    fill.BorderSizePixel  = 0
    fill.Parent           = track
    Instance.new("UICorner",fill).CornerRadius = UDim.new(0,4)

    local knob = Instance.new("TextButton")
    knob.Size             = UDim2.new(0,16,0,16)
    knob.Position         = UDim2.new(pct,-8,0.5,-8)
    knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
    knob.Text             = ""
    knob.BorderSizePixel  = 0
    knob.AutoButtonColor  = false
    knob.Parent           = track
    Instance.new("UICorner",knob).CornerRadius = UDim.new(0,8)

    local sliding = false
    local function updateSlider(inp)
        local abs   = track.AbsolutePosition
        local sz    = track.AbsoluteSize
        local relX  = math.clamp(inp.Position.X - abs.X, 0, sz.X)
        local t     = relX / sz.X
        local val   = math.round(lerp(minV, maxV, t))
        CFG[cfgKey] = val
        fill.Size   = UDim2.new(t, 0, 1, 0)
        knob.Position = UDim2.new(t,-8,0.5,-8)
        lbl.Text    = label.."  "..tostring(val)
        if onChange then onChange(val) end
    end
    knob.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch
        or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            sliding = true
        end
    end)
    track.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch
        or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            sliding = true updateSlider(inp)
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if sliding and (inp.UserInputType == Enum.UserInputType.Touch
                     or inp.UserInputType == Enum.UserInputType.MouseMovement) then
            updateSlider(inp)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch
        or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            sliding = false
        end
    end)
    return row
end

-- Colour picker (cycling: Rose → Rouge → Vert → Cyan → Jaune → Blanc)
local COLOR_CYCLE = {
    {name="Rose",  col=Color3.fromRGB(255,105,180)},
    {name="Rouge", col=Color3.fromRGB(220,60,60)},
    {name="Vert",  col=Color3.fromRGB(80,220,100)},
    {name="Cyan",  col=Color3.fromRGB(0,220,220)},
    {name="Jaune", col=Color3.fromRGB(240,210,0)},
    {name="Blanc", col=Color3.fromRGB(240,240,240)},
    {name="Bleu",  col=Color3.fromRGB(80,130,255)},
}

local function addColorPicker(parent, label, cfgKey, onChange)
    local row = Instance.new("Frame")
    row.Size             = UDim2.new(1,-2,0,38)
    row.BackgroundColor3 = PANEL
    row.BorderSizePixel  = 0
    row.Parent           = parent
    Instance.new("UICorner",row).CornerRadius = UDim.new(0,8)
    Instance.new("UIStroke",row).Color = Color3.fromRGB(50,25,60)

    local lbl = Instance.new("TextLabel")
    lbl.Size               = UDim2.new(1,-110,1,0)
    lbl.Position           = UDim2.new(0,12,0,0)
    lbl.BackgroundTransparency = 1
    lbl.Text               = label
    lbl.TextColor3         = TEXT
    lbl.Font               = Enum.Font.Gotham
    lbl.TextSize           = 13
    lbl.TextXAlignment     = Enum.TextXAlignment.Left
    lbl.Parent             = row

    -- trouver index courant
    local curIdx = 1
    for i, cc in ipairs(COLOR_CYCLE) do
        if cc.col == CFG[cfgKey] then curIdx = i end
    end

    local pill = Instance.new("TextButton")
    pill.Size             = UDim2.new(0,80,0,26)
    pill.Position         = UDim2.new(1,-90,0.5,-13)
    pill.Text             = COLOR_CYCLE[curIdx].name
    pill.TextColor3       = Color3.fromRGB(255,255,255)
    pill.Font             = Enum.Font.GothamBold
    pill.TextSize         = 12
    pill.BorderSizePixel  = 0
    pill.AutoButtonColor  = false
    pill.BackgroundColor3 = COLOR_CYCLE[curIdx].col
    pill.Parent           = row
    Instance.new("UICorner",pill).CornerRadius = UDim.new(0,8)

    pill.MouseButton1Click:Connect(function()
        curIdx = (curIdx % #COLOR_CYCLE) + 1
        CFG[cfgKey]           = COLOR_CYCLE[curIdx].col
        pill.Text             = COLOR_CYCLE[curIdx].name
        pill.BackgroundColor3 = COLOR_CYCLE[curIdx].col
        if onChange then onChange(CFG[cfgKey]) end
    end)
    return row
end

-- Section header
local function addSection(parent, label)
    local sec = Instance.new("TextLabel")
    sec.Size               = UDim2.new(1,-2,0,24)
    sec.BackgroundColor3   = Color3.fromRGB(180,30,100)
    sec.BorderSizePixel    = 0
    sec.Text               = "  "..label
    sec.TextColor3         = Color3.fromRGB(255,255,255)
    sec.Font               = Enum.Font.GothamBold
    sec.TextSize           = 12
    sec.TextXAlignment     = Enum.TextXAlignment.Left
    sec.Parent             = parent
    Instance.new("UICorner",sec).CornerRadius = UDim.new(0,6)
    return sec
end

-- Button (Farms)
local function addButton(parent, label, onClick)
    local btn = Instance.new("TextButton")
    btn.Size             = UDim2.new(1,-2,0,38)
    btn.BackgroundColor3 = Color3.fromRGB(40,20,55)
    btn.TextColor3       = TEXT
    btn.Font             = Enum.Font.GothamBold
    btn.TextSize         = 14
    btn.Text             = label
    btn.BorderSizePixel  = 0
    btn.AutoButtonColor  = false
    btn.Parent           = parent
    Instance.new("UICorner",btn).CornerRadius = UDim.new(0,8)
    Instance.new("UIStroke",btn).Color = PINK
    btn.MouseButton1Click:Connect(onClick)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3=PINK}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3=Color3.fromRGB(40,20,55)}):Play()
    end)
    return btn
end

-- Selector cycle (AimPart etc.)
local function addSelector(parent, label, cfgKey, options, onChange)
    local row = Instance.new("Frame")
    row.Size             = UDim2.new(1,-2,0,38)
    row.BackgroundColor3 = PANEL
    row.BorderSizePixel  = 0
    row.Parent           = parent
    Instance.new("UICorner",row).CornerRadius = UDim.new(0,8)
    Instance.new("UIStroke",row).Color = Color3.fromRGB(50,25,60)

    local lbl = Instance.new("TextLabel")
    lbl.Size               = UDim2.new(1,-110,1,0)
    lbl.Position           = UDim2.new(0,12,0,0)
    lbl.BackgroundTransparency = 1
    lbl.Text               = label
    lbl.TextColor3         = TEXT
    lbl.Font               = Enum.Font.Gotham
    lbl.TextSize           = 13
    lbl.TextXAlignment     = Enum.TextXAlignment.Left
    lbl.Parent             = row

    local curIdx = 1
    for i,v in ipairs(options) do if v == CFG[cfgKey] then curIdx=i end end

    local pill = Instance.new("TextButton")
    pill.Size             = UDim2.new(0,90,0,26)
    pill.Position         = UDim2.new(1,-100,0.5,-13)
    pill.Text             = options[curIdx]
    pill.TextColor3       = Color3.fromRGB(255,255,255)
    pill.Font             = Enum.Font.GothamBold
    pill.TextSize         = 12
    pill.BorderSizePixel  = 0
    pill.AutoButtonColor  = false
    pill.BackgroundColor3 = PINK
    pill.Parent           = row
    Instance.new("UICorner",pill).CornerRadius = UDim.new(0,8)

    pill.MouseButton1Click:Connect(function()
        curIdx = (curIdx % #options) + 1
        CFG[cfgKey] = options[curIdx]
        pill.Text   = options[curIdx]
        if onChange then onChange(CFG[cfgKey]) end
    end)
    return row
end

-- ============================================================
--  CONSTRUIRE LES ONGLETS
-- ============================================================

-- ── VISUAL ───────────────────────────────────────────────────
local vf = addTab("Visual")
addSection(vf, "ESP")
addToggle(vf,"ESP Enabled","ESP_Enabled")
addToggle(vf,"Highlight","Highlight")
addToggle(vf,"Box","Box")
addToggle(vf,"Name","Name")
addToggle(vf,"Distance","Distance")
addToggle(vf,"Health Bar","HealthBar")
addToggle(vf,"Health Text","HealthText")
addToggle(vf,"Tracer","Tracer")
addSection(vf,"Skeleton")
addToggle(vf,"Skeleton","Skeleton")
addColorPicker(vf,"Couleur Skeleton","CouleurSkeleton")
addToggle(vf,"Rainbow Skeleton","RainbowSkeleton")
addSlider(vf,"Skeleton Rainbow Speed","SkeletonRainbowSpeed",1,30)
addSection(vf,"Couleurs")
addColorPicker(vf,"Couleur Tracer","CouleurTracer",function(c) end)
addColorPicker(vf,"Couleur Box","CouleurBox",function(c) end)
addToggle(vf,"Rainbow Tracer","RainbowTracer")
addToggle(vf,"Rainbow Box","RainbowBox")
addSlider(vf,"ESP Distance","ESPDistance",100,5000)

-- ── COMBAT ───────────────────────────────────────────────────
local cf2 = addTab("Combat")
addSection(cf2,"FOV")
addToggle(cf2,"Show FOV","ShowFOV",function(v) fovCircle.Visible=v end)
addSlider(cf2,"FOV Size","FOVSize",10,400,function(v) fovCircle.Radius=v end)
addColorPicker(cf2,"FOV Color","FOVColor",function(c) fovCircle.Color=c end)
addSection(cf2,"Aimbot")
addToggle(cf2,"Aimbot","Aimbot")
addToggle(cf2,"Use FOV (Aimbot)","AimUseFOV")
addToggle(cf2,"Wall Check (Aimbot)","AimWallCheck")
addToggle(cf2,"Team Check (Aimbot)","AimTeamCheck")
addToggle(cf2,"Instant","AimInstant")
addToggle(cf2,"Legit","AimLegit")
addSlider(cf2,"Smooth","AimSmooth",1,100)
addSlider(cf2,"Max Distance (Aimbot)","AimMaxDist",50,2000)
addSelector(cf2,"Aim Part","AimPart",{"Head","UpperTorso","HumanoidRootPart","Closest"})
addSection(cf2,"Silent Aim")
addToggle(cf2,"Silent Aim","SilentAim")
addToggle(cf2,"Use FOV (Silent)","SilentUseFOV")
addToggle(cf2,"Wall Check (Silent)","SilentWallCheck")
addToggle(cf2,"Team Check (Silent)","SilentTeamCheck")
addSlider(cf2,"Max Distance (Silent)","SilentMaxDist",50,2000)
addSlider(cf2,"Hit Chance %","SilentHitChance",1,100)
addSelector(cf2,"Silent Part","SilentPart",{"Head","UpperTorso","HumanoidRootPart"})

-- ── FARMS ────────────────────────────────────────────────────
local ff = addTab("Farms")
addSlider(ff,"Rayon zone","RayonZone",5,100)
addButton(ff,"AUTO-FARM",function()
    CFG.AutoFarm = not CFG.AutoFarm
    if CFG.AutoFarm then startAutoFarm() end
end)
addButton(ff,"LOCK NPC",function() startLockNPC() end)
addButton(ff,"ZONE SOL",function()
    -- téléporte au sol de la zone centrale
    local root = getRootPart(lp)
    if root then
        local res = Workspace:FindFirstChild("Zones")
        if res then
            local first = res:GetChildren()[1]
            if first and first:IsA("BasePart") then
                root.CFrame = CFrame.new(first.Position + Vector3.new(0,5,0))
            end
        else
            root.CFrame = CFrame.new(0, 100, 0)
        end
    end
end)

-- ── PLAYER ───────────────────────────────────────────────────
local pf = addTab("Player")
addSection(pf,"Mouvement")
addToggle(pf,"Speed Boost","SpeedBoost",function(v) if not v then
    local c=getChar(lp) if c then local h=c:FindFirstChildOfClass("Humanoid") if h then h.WalkSpeed=16 end end
end end)
addSlider(pf,"WalkSpeed","WalkSpeed",16,500)
addToggle(pf,"Noclip","Noclip",function(v) if v then startNoclip() end end)
addToggle(pf,"Fly (camera + joystick)","Fly",function(v)
    if v then startFly() else stopFly() end
end)
addSlider(pf,"FlySpeed","FlySpeed",10,300)
addSection(pf,"Véhicule")
addToggle(pf,"Vehicle Fly","VehicleFly",function(v)
    -- vehicle fly via BodyVelocity sur le siège
    if v then
        local seat = lp.Character and lp.Character:FindFirstChildOfClass("VehicleSeat")
        if seat then
            local bv = Instance.new("BodyVelocity",seat)
            bv.MaxForce = Vector3.new(1e9,1e9,1e9)
            bv.Velocity = Vector3.zero
            RunService.Heartbeat:Connect(function()
                if not CFG.VehicleFly then bv:Destroy() return end
                bv.Velocity = cam.CFrame.LookVector * CFG.VehicleFlySpeed
            end)
        end
    end
end)
addSlider(pf,"Vehicle Fly Speed","VehicleFlySpeed",10,500)
addSection(pf,"Misc Joueur")
addToggle(pf,"Invisible","Invisible",function(v) setInvisible(v) end)

-- ── SKIN ─────────────────────────────────────────────────────
local skf = addTab("Skin")
addSection(skf,"Apparence")
addToggle(skf,"Invisible","Invisible",function(v) setInvisible(v) end)
addToggle(skf,"Skin Void","SkinVoid",function(v) setSkinVoid(v) end)
addToggle(skf,"Rainbow Outfit","RainbowOutfit")
addSlider(skf,"Outfit Rainbow Speed","OutfitRainbowSpeed",1,20)
addSection(skf,"Tenues")
addToggle(skf,"Sauvagerie Skin","SauvagerieSkin",function(v)
    -- charger description Sauvagerie depuis HumanoidDescription
    local hd = Instance.new("HumanoidDescription")
    hd.BodyTypeScale = 0.1
    -- ID exemple tenue Sauvagerie (à remplacer par l'ID réel)
    hd.Head = v and 7074786 or 0
    local h = getHum(lp)
    if h then pcall(function() h:ApplyDescription(hd) end) end
end)
addToggle(skf,"Tenue perso","TenuePerso")
addToggle(skf,"Tenue Reaper","TenueReaper",function(v)
    if not v then return end
    local hd = Instance.new("HumanoidDescription")
    hd.Shirt = 779733388 hd.Pants = 779733391
    local h = getHum(lp)
    if h then pcall(function() h:ApplyDescription(hd) end) end
end)
addToggle(skf,"Tenue Akatsuki","TenueAkatsuki",function(v)
    if not v then return end
    local hd = Instance.new("HumanoidDescription")
    hd.Shirt = 653148512 hd.Pants = 653148517
    local h = getHum(lp)
    if h then pcall(function() h:ApplyDescription(hd) end) end
end)
addToggle(skf,"Tenue Hamster","TenueHamster",function(v)
    if not v then return end
    local hd = Instance.new("HumanoidDescription")
    hd.Head = 2608539495
    local h = getHum(lp)
    if h then pcall(function() h:ApplyDescription(hd) end) end
end)
addToggle(skf,"Tenue 92i","Tenue92i",function(v)
    if not v then return end
    local hd = Instance.new("HumanoidDescription")
    hd.Shirt = 7483265234 hd.Pants = 7483267891
    local h = getHum(lp)
    if h then pcall(function() h:ApplyDescription(hd) end) end
end)
addToggle(skf,"Retirer tenues 3D","RetirerTenues3D",function(v)
    local c = getChar(lp)
    if not c then return end
    for _, a in ipairs(c:GetChildren()) do
        if a:IsA("Accessory") then a:Destroy() end
    end
end)

-- ── MISC ─────────────────────────────────────────────────────
local mf = addTab("Misc")
addSection(mf,"Configuration")
addButton(mf,"SAUVEGARDER CONFIG",function()
    local ok, data = pcall(function()
        local t = {}
        for k,v in pairs(CFG) do
            if type(v) ~= "userdata" then t[k]=v end
        end
        return game:GetService("HttpService"):JSONEncode(t)
    end)
    if ok then
        writefile("sauvagerie_guildwars_config.json", data)
        warn("[SAUVAGERIE] Config sauvegardée.")
    end
end)
addButton(mf,"CHARGER CONFIG",function()
    local ok, data = pcall(function()
        return game:GetService("HttpService"):JSONDecode(readfile("sauvagerie_guildwars_config.json"))
    end)
    if ok then
        for k,v in pairs(data) do if CFG[k] ~= nil then CFG[k]=v end end
        warn("[SAUVAGERIE] Config chargée.")
    end
end)
addButton(mf,"RESET CONFIG FICHIER",function()
    pcall(function() delfile("sauvagerie_guildwars_config.json") end)
    warn("[SAUVAGERIE] Config reset.")
end)

-- ── BOTTOM BUTTONS ───────────────────────────────────────────
local bottomRow = Instance.new("Frame")
bottomRow.Name             = "Bottom"
bottomRow.Size             = UDim2.new(1,-164,0,38)
bottomRow.Position         = UDim2.new(0,163,1,-42)
bottomRow.BackgroundTransparency = 1
bottomRow.Parent           = bodyFrame

local list2 = Instance.new("UIListLayout",bottomRow)
list2.FillDirection = Enum.FillDirection.Horizontal
list2.Padding       = UDim.new(0,6)
list2.VerticalAlignment   = Enum.VerticalAlignment.Center

local function mkBottomBtn(lbl, col, cb)
    local b = Instance.new("TextButton")
    b.Size             = UDim2.new(0,120,0,32)
    b.BackgroundColor3 = col
    b.Text             = lbl
    b.TextColor3       = Color3.fromRGB(255,255,255)
    b.Font             = Enum.Font.GothamBold
    b.TextSize         = 12
    b.BorderSizePixel  = 0
    b.AutoButtonColor  = false
    b.Parent           = bottomRow
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,8)
    b.MouseButton1Click:Connect(cb)
    return b
end

mkBottomBtn("TikTok", Color3.fromRGB(0,0,0), function()
    -- ouvre tiktok @sauvagerie via setclipboard
    pcall(function() setclipboard("https://tiktok.com/@sauvagerie_script") end)
    warn("[SAUVAGERIE] TikTok copié dans le presse-papier.")
end)

mkBottomBtn("Discord", Color3.fromRGB(80,100,220), function()
    pcall(function() setclipboard("https://discord.gg/sauvagerie") end)
    warn("[SAUVAGERIE] Discord copié dans le presse-papier.")
end)

-- ── ACTIVER PREMIER ONGLET ────────────────────────────────────
activateTab("Visual")

-- ── TIMER DISPLAY ─────────────────────────────────────────────
-- cherche un objet IntValue/StringValue "Timer" dans workspace
RunService.Heartbeat:Connect(function()
    local t = Workspace:FindFirstChild("Timer",true)
    if t then
        local s = t.Value
        if type(s) == "number" then
            local h = math.floor(s/3600)
            local m = math.floor((s%3600)/60)
            local sec = s%60
            timeLbl.Text = string.format("TIME LEFT: %dh %02dm %02ds", h, m, sec)
        end
    end
end)

warn([[
╔══════════════════════════════════╗
║  SAUVAGERIE GUILD WARS LOADED    ║
║  Delta Mobile · Luau             ║
╚══════════════════════════════════╝
]])
