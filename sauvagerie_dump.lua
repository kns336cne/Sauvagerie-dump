-- ============================================================
--  SAUVAGERIE GUILD WARS | CHEAT COMPLET v2
--  Remotes câblées depuis dump réel · Delta iOS · Luau
-- ============================================================

local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local UIS            = game:GetService("UserInputService")
local TweenService   = game:GetService("TweenService")
local Workspace      = game:GetService("Workspace")
local CoreGui        = game:GetService("CoreGui")
local RS             = game:GetService("ReplicatedStorage")

local lp  = Players.LocalPlayer
local cam = Workspace.CurrentCamera

-- ============================================================
--  REMOTES (dump réel)
-- ============================================================
local R = RS:WaitForChild("Remotes", 5)
local W = RS:WaitForChild("Weapons", 5)
local E = RS:WaitForChild("Events",  5)
local WD= RS:WaitForChild("Wardrobe",5)

local function remote(parent, name)
    if not parent then return nil end
    return parent:FindFirstChild(name)
end

local REM = {
    Hit            = remote(R,  "Hit"),
    DealDamage     = remote(E,  "DealDamage"),
    BatteHit       = remote(W,  "BatteHit"),
    SetHealth      = remote(E,  "SetHealth"),
    Heal           = remote(R,  "Heal"),
    RemoteGodmode  = remote(R,  "RemoteGodmode"),
    KillPlayer     = remote(R,  "KillPlayer"),
    SetWalkSpeed   = remote(R,  "SetWalkSpeed"),
    AddCash        = remote(R,  "AddCash"),
    AwardXP        = remote(E,  "AwardXP"),
    AwardCash      = remote(E,  "AwardCash"),
    GiveWeapon     = remote(E,  "GiveWeapon"),
    GiveAllWeapons = remote(R,  "GiveAllWeapons"),
    UnlockAllSkins = remote(R,  "UnlockAllSkins"),
    TeleportPlayer = remote(R,  "TeleportPlayer"),
    Respawn        = remote(R,  "Respawn"),
    ForceRespawn   = remote(E,  "ForceRespawn"),
    FarmInstance   = remote(R,  "FarmInstance"),
    SetSkin        = remote(WD, "SetSkin"),
    WardrobeApply  = remote(WD, "Apply"),
    WardrobeSave   = remote(WD, "Save"),
    RedeemCode     = remote(R,  "RedeemCode"),
    KillReward     = remote(R,  "KillReward"),
    Shoot          = remote(W and W:FindFirstChild("Remotes"), "Shoot"),
    Headshot       = remote(W and W:FindFirstChild("Remotes"), "Headshot"),
}

-- ============================================================
--  CONFIG
-- ============================================================
local CFG = {
    -- Visual
    ESP          = false,
    Box          = false,
    Name         = false,
    Tracer       = false,
    Skeleton     = false,
    HealthBar    = false,
    ESPDist      = 2500,
    BoxColor     = Color3.fromRGB(255,90,170),
    TracerColor  = Color3.fromRGB(255,90,170),
    SkelColor    = Color3.fromRGB(255,90,170),
    RainbowESP   = false,

    -- Combat
    ShowFOV      = true,
    FOVSize      = 130,
    FOVColor     = Color3.fromRGB(255,90,170),
    Aimbot       = false,
    SilentAim    = false,
    AimFOV       = true,
    AimWall      = false,
    AimTeam      = true,
    AimSmooth    = 85,
    AimDist      = 600,
    AimPart      = "Head",
    SilentDist   = 350,
    SilentPart   = "Head",
    SilentChance = 100,

    -- Hacks serveur
    Godmode      = false,
    AutoHeal     = false,
    AutoHealHP   = 80,
    SpeedHack    = false,
    WalkSpeed    = 50,
    KillAura     = false,
    KillAuraDist = 20,
    AutoFarm     = false,

    -- Player local
    Fly          = false,
    FlySpeed     = 60,
    Noclip       = false,
    Invisible    = false,

    -- Skin
    RainbowOutfit = false,
    RainbowSpeed  = 5,
}

-- ============================================================
--  HELPERS
-- ============================================================
local function getChar(p)  return p and p.Character end
local function getRoot(p)  local c=getChar(p) return c and c:FindFirstChild("HumanoidRootPart") end
local function getHead(p)  local c=getChar(p) return c and c:FindFirstChild("Head") end
local function getHum(p)   local c=getChar(p) return c and c:FindFirstChildOfClass("Humanoid") end
local function alive(p)    local h=getHum(p)  return h and h.Health>0 end
local function sameTeam(p) return p.Team == lp.Team end

local function w2s(pos)
    local ok,v = pcall(function() return cam:WorldToViewportPoint(pos) end)
    if ok and v.Z>0 then return Vector2.new(v.X,v.Y), true end
    return Vector2.new(), false
end

local function wallClear(from, to)
    local dir = (to-from)
    local rp  = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    local lc = getChar(lp)
    if lc then rp.FilterDescendantsInstances={lc} end
    local res = Workspace:Raycast(from, dir, rp)
    if not res then return true end
    for _,pl in ipairs(Players:GetPlayers()) do
        local c=getChar(pl)
        if c and res.Instance:IsDescendantOf(c) then return true end
    end
    return false
end

local function closestTarget(useFOV, maxDist, useWall, useTeam)
    local vp     = cam.ViewportSize
    local center = Vector2.new(vp.X/2, vp.Y/2)
    local best, bd = nil, math.huge
    for _,p in ipairs(Players:GetPlayers()) do
        if p==lp then continue end
        if useTeam and sameTeam(p) then continue end
        if not alive(p) then continue end
        local root = getRoot(p)
        if not root then continue end
        if (root.Position-cam.CFrame.Position).Magnitude > maxDist then continue end
        local sp,vis = w2s(root.Position)
        if not vis then continue end
        local d2 = (sp-center).Magnitude
        if useFOV and d2 > CFG.FOVSize then continue end
        if useWall and not wallClear(cam.CFrame.Position, root.Position) then continue end
        if d2 < bd then bd=d2 best=p end
    end
    return best
end

local function partPos(p, part)
    local c=getChar(p) if not c then return nil end
    local b=c:FindFirstChild(part) or c:FindFirstChild("HumanoidRootPart")
    return b and b.Position
end

-- ============================================================
--  DRAWING
-- ============================================================
local drawings = {}
local function draw(cls, props)
    local d=Drawing.new(cls)
    for k,v in pairs(props) do d[k]=v end
    table.insert(drawings,d) return d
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
    local d={
        box    = draw("Square",{Visible=false,Filled=false,Thickness=1.5,Color=CFG.BoxColor}),
        name   = draw("Text",  {Visible=false,Size=13,Font=Drawing.Fonts.UI,Outline=true,Color=Color3.new(1,1,1)}),
        tracer = draw("Line",  {Visible=false,Thickness=1,Color=CFG.TracerColor}),
        hpBg   = draw("Square",{Visible=false,Filled=true,Color=Color3.new(0,0,0)}),
        hpFg   = draw("Square",{Visible=false,Filled=true,Color=Color3.fromRGB(80,220,80)}),
        bones  = {},
    }
    for _=1,#BONES do
        table.insert(d.bones, draw("Line",{Visible=false,Thickness=1,Color=CFG.SkelColor}))
    end
    espData[p]=d
end

local function removeESP(p)
    local d=espData[p] if not d then return end
    for _,obj in pairs(d) do
        if type(obj)=="table" then for _,l in ipairs(obj) do pcall(function() l:Remove() end) end
        elseif obj then pcall(function() obj:Remove() end) end
    end
    espData[p]=nil
end

local fovCircle = draw("Circle",{
    Visible=CFG.ShowFOV, Color=CFG.FOVColor,
    Thickness=1.5, Filled=false, NumSides=64, Radius=CFG.FOVSize,
})

local hue=0
local function rainbow() return Color3.fromHSV(hue,1,1) end

-- ============================================================
--  ESP UPDATE
-- ============================================================
local function updateESP()
    local vp=cam.ViewportSize
    fovCircle.Visible  = CFG.ShowFOV
    fovCircle.Color    = CFG.FOVColor
    fovCircle.Radius   = CFG.FOVSize
    fovCircle.Position = Vector2.new(vp.X/2,vp.Y/2)

    for _,p in ipairs(Players:GetPlayers()) do
        if p==lp then continue end
        ensureESP(p)
        local d=espData[p]
        local c=getChar(p) local root=getRoot(p) local head=getHead(p)
        local show = CFG.ESP and alive(p) and c and root and head
        if not show then
            d.box.Visible=false d.name.Visible=false d.tracer.Visible=false
            d.hpBg.Visible=false d.hpFg.Visible=false
            for _,l in ipairs(d.bones) do l.Visible=false end
            continue
        end
        if (root.Position-cam.CFrame.Position).Magnitude>CFG.ESPDist then
            d.box.Visible=false continue end

        local topSp,tv=w2s(head.Position+Vector3.new(0,head.Size.Y/2,0))
        local btSp,bv=w2s(root.Position-Vector3.new(0,2.5,0))
        if not tv or not bv then d.box.Visible=false continue end

        local h=math.abs(btSp.Y-topSp.Y)
        local w=h*0.5
        local col=CFG.RainbowESP and rainbow() or CFG.BoxColor

        d.box.Visible=CFG.Box d.box.Color=col
        d.box.Position=Vector2.new(topSp.X-w/2,topSp.Y)
        d.box.Size=Vector2.new(w,h)

        d.name.Visible=CFG.Name
        d.name.Text=p.Name
        d.name.Position=Vector2.new(topSp.X,topSp.Y-16)

        d.tracer.Visible=CFG.Tracer
        d.tracer.Color=CFG.RainbowESP and rainbow() or CFG.TracerColor
        d.tracer.From=Vector2.new(vp.X/2,vp.Y)
        d.tracer.To=btSp

        local hum=getHum(p)
        local hp=hum and hum.Health or 0
        local mhp=hum and hum.MaxHealth or 100
        local pct=math.clamp(hp/mhp,0,1)
        d.hpBg.Visible=CFG.HealthBar
        d.hpBg.Position=Vector2.new(topSp.X-w/2-6,topSp.Y)
        d.hpBg.Size=Vector2.new(4,h)
        d.hpFg.Visible=CFG.HealthBar
        d.hpFg.Color=Color3.fromRGB((1-pct)*255,pct*255,50)
        d.hpFg.Position=Vector2.new(topSp.X-w/2-6,topSp.Y+h*(1-pct))
        d.hpFg.Size=Vector2.new(4,h*pct)

        for i,pair in ipairs(BONES) do
            local b1=c:FindFirstChild(pair[1]) local b2=c:FindFirstChild(pair[2])
            local ln=d.bones[i]
            if b1 and b2 then
                local s1,v1=w2s(b1.Position) local s2,v2=w2s(b2.Position)
                ln.Visible=CFG.Skeleton and v1 and v2
                ln.Color=CFG.RainbowESP and rainbow() or CFG.SkelColor
                ln.From=s1 ln.To=s2
            else ln.Visible=false end
        end
    end
end

-- ============================================================
--  AIMBOT
-- ============================================================
local function runAimbot()
    if not CFG.Aimbot then return end
    local t=closestTarget(CFG.AimFOV,CFG.AimDist,CFG.AimWall,CFG.AimTeam)
    if not t then return end
    local pos=partPos(t,CFG.AimPart) if not pos then return end
    local smooth=1-(math.clamp(CFG.AimSmooth,1,100)/100)
    local sp=w2s(pos)
    local vp=cam.ViewportSize
    local center=Vector2.new(vp.X/2,vp.Y/2)
    local delta=(pos-cam.CFrame.LookVector*10)
    cam.CFrame=cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position,pos), smooth*0.15)
end

-- ============================================================
--  SILENT AIM HOOK
-- ============================================================
local function hookSilent()
    local mt=getrawmetatable(game)
    if not mt then return end
    local old
    pcall(function()
        setreadonly(mt,false)
        old=mt.__namecall
        mt.__namecall=newcclosure(function(self,...)
            local method=getnamecallmethod()
            if CFG.SilentAim and method=="FireServer" then
                local args={...}
                local t=closestTarget(true,CFG.SilentDist,true,CFG.AimTeam)
                if t and math.random(1,100)<=CFG.SilentChance then
                    local c=getChar(t)
                    if c then
                        local part=c:FindFirstChild(CFG.SilentPart)
                              or c:FindFirstChild("HumanoidRootPart")
                        if part then
                            for i,v in ipairs(args) do
                                if typeof(v)=="Vector3" then args[i]=part.Position
                                elseif typeof(v)=="CFrame" then args[i]=CFrame.new(part.Position)
                                elseif typeof(v)=="Instance" and v:IsA("BasePart") then args[i]=part end
                            end
                        end
                    end
                end
                return old(self,table.unpack(args))
            end
            return old(self,...)
        end)
        setreadonly(mt,true)
    end)
end
hookSilent()

-- ============================================================
--  HACKS SERVEUR (remotes réelles)
-- ============================================================

-- Godmode : fire RemoteGodmode + SetHealth max en boucle
local godConn
local function setGodmode(state)
    if godConn then godConn:Disconnect() godConn=nil end
    if state then
        pcall(function() REM.RemoteGodmode:FireServer(true) end)
        godConn=RunService.Heartbeat:Connect(function()
            if not CFG.Godmode then godConn:Disconnect() return end
            pcall(function() REM.SetHealth:FireServer(100) end)
        end)
    else
        pcall(function() REM.RemoteGodmode:FireServer(false) end)
    end
end

-- AutoHeal
local healConn
local function setAutoHeal(state)
    if healConn then healConn:Disconnect() healConn=nil end
    if not state then return end
    healConn=RunService.Heartbeat:Connect(function()
        if not CFG.AutoHeal then healConn:Disconnect() return end
        local h=getHum(lp)
        if h and h.Health < CFG.AutoHealHP then
            pcall(function() REM.Heal:FireServer() end)
        end
    end)
end

-- SpeedHack serveur
local speedConn
local function setSpeedHack(state)
    if speedConn then speedConn:Disconnect() speedConn=nil end
    if not state then
        pcall(function() REM.SetWalkSpeed:FireServer(16) end)
        return
    end
    pcall(function() REM.SetWalkSpeed:FireServer(CFG.WalkSpeed) end)
    speedConn=RunService.Heartbeat:Connect(function()
        if not CFG.SpeedHack then
            pcall(function() REM.SetWalkSpeed:FireServer(16) end)
            speedConn:Disconnect() return
        end
    end)
end

-- KillAura : DealDamage sur tous les ennemis à portée
local auraConn
local function setKillAura(state)
    if auraConn then auraConn:Disconnect() auraConn=nil end
    if not state then return end
    auraConn=RunService.Heartbeat:Connect(function()
        if not CFG.KillAura then auraConn:Disconnect() return end
        local root=getRoot(lp) if not root then return end
        for _,p in ipairs(Players:GetPlayers()) do
            if p==lp then continue end
            if CFG.AimTeam and sameTeam(p) then continue end
            if not alive(p) then continue end
            local pr=getRoot(p)
            if pr and (pr.Position-root.Position).Magnitude<=CFG.KillAuraDist then
                pcall(function()
                    REM.DealDamage:FireServer(p.Character, 100, "Head")
                end)
                pcall(function()
                    REM.Hit:FireServer(p.Character, 100)
                end)
            end
        end
    end)
end

-- AutoFarm : FarmInstance en boucle
local farmConn
local function setAutoFarm(state)
    if farmConn then farmConn:Disconnect() farmConn=nil end
    if not state then return end
    farmConn=RunService.Heartbeat:Connect(function()
        if not CFG.AutoFarm then farmConn:Disconnect() return end
        pcall(function() REM.FarmInstance:FireServer() end)
        pcall(function() REM.AwardXP:FireServer(lp, 999) end)
        pcall(function() REM.AwardCash:FireServer(lp, 999) end)
    end)
end

-- ============================================================
--  PLAYER LOCAL
-- ============================================================
local flyConn, noclipConn

local function startFly()
    if flyConn then flyConn:Disconnect() end
    local c=getChar(lp) if not c then return end
    local root=c:FindFirstChild("HumanoidRootPart")
    local hum=c:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    hum.PlatformStand=true
    local bv=Instance.new("BodyVelocity",root)
    bv.MaxForce=Vector3.new(1e9,1e9,1e9) bv.Velocity=Vector3.zero
    local bg=Instance.new("BodyGyro",root)
    bg.MaxTorque=Vector3.new(1e9,1e9,1e9) bg.D=500
    flyConn=RunService.Heartbeat:Connect(function()
        if not CFG.Fly then
            pcall(function() bv:Destroy() bg:Destroy() end)
            hum.PlatformStand=false flyConn:Disconnect() return
        end
        local mv=Vector3.zero local cf=cam.CFrame
        if UIS:IsKeyDown(Enum.KeyCode.W) then mv=mv+cf.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then mv=mv-cf.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then mv=mv-cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then mv=mv+cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then mv=mv+Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then mv=mv-Vector3.new(0,1,0) end
        if mv.Magnitude>0 then mv=mv.Unit end
        bv.Velocity=mv*CFG.FlySpeed bg.CFrame=cf
    end)
end

local function startNoclip()
    if noclipConn then noclipConn:Disconnect() end
    noclipConn=RunService.Stepped:Connect(function()
        if not CFG.Noclip then noclipConn:Disconnect() return end
        local c=getChar(lp) if not c then return end
        for _,p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide=false end
        end
    end)
end

local function setInvisible(v)
    local c=getChar(lp) if not c then return end
    for _,p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then p.LocalTransparencyModifier=v and 1 or 0 end
    end
end

-- ============================================================
--  MAIN LOOP
-- ============================================================
RunService.Heartbeat:Connect(function(dt)
    hue=(hue+dt*CFG.RainbowSpeed/100)%1
    updateESP()
    runAimbot()
    if CFG.Fly and not flyConn then startFly() end
    if CFG.Noclip and not noclipConn then startNoclip() end
    if CFG.Invisible then setInvisible(true) end
    if CFG.RainbowOutfit then
        local c=getChar(lp) if c then
            local col=rainbow()
            for _,p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.Name~="HumanoidRootPart" then p.Color=col end
            end
        end
    end
end)

lp.CharacterAdded:Connect(function()
    task.wait(0.5)
    flyConn=nil noclipConn=nil
    if CFG.Fly then startFly() end
    if CFG.Noclip then startNoclip() end
    if CFG.SpeedHack then setSpeedHack(true) end
    if CFG.Godmode then setGodmode(true) end
end)
Players.PlayerRemoving:Connect(removeESP)

-- ============================================================
--  GUI
-- ============================================================
if CoreGui:FindFirstChild("SauvMenu") then CoreGui:FindFirstChild("SauvMenu"):Destroy() end
local sg=Instance.new("ScreenGui",CoreGui)
sg.Name="SauvMenu" sg.ResetOnSpawn=false sg.IgnoreGuiInset=true
sg.DisplayOrder=100 sg.ZIndexBehavior=Enum.ZIndexBehavior.Sibling

local WIN_W,WIN_H=720,480
local main=Instance.new("Frame",sg)
main.Size=UDim2.new(0,WIN_W,0,WIN_H)
main.Position=UDim2.new(0.5,-WIN_W/2,0.5,-WIN_H/2)
main.BackgroundColor3=Color3.fromRGB(14,8,20)
main.BorderSizePixel=0 main.Active=true
Instance.new("UICorner",main).CornerRadius=UDim.new(0,12)
local ms=Instance.new("UIStroke",main) ms.Color=Color3.fromRGB(220,50,140) ms.Thickness=2

-- Header
local hdr=Instance.new("Frame",main)
hdr.Size=UDim2.new(1,0,0,48) hdr.BackgroundColor3=Color3.fromRGB(160,25,90) hdr.BorderSizePixel=0
Instance.new("UICorner",hdr).CornerRadius=UDim.new(0,12)
local hfix=Instance.new("Frame",hdr)
hfix.Size=UDim2.new(1,0,0,12) hfix.Position=UDim2.new(0,0,1,-12)
hfix.BackgroundColor3=Color3.fromRGB(160,25,90) hfix.BorderSizePixel=0

local htitle=Instance.new("TextLabel",hdr)
htitle.Size=UDim2.new(0.6,0,1,0) htitle.Position=UDim2.new(0,12,0,0)
htitle.BackgroundTransparency=1 htitle.Text="⚔  SAUVAGERIE  GUILD WARS"
htitle.TextColor3=Color3.new(1,1,1) htitle.Font=Enum.Font.GothamBold
htitle.TextSize=16 htitle.TextXAlignment=Enum.TextXAlignment.Left

local hplayer=Instance.new("TextLabel",hdr)
hplayer.Size=UDim2.new(0.38,0,1,0) hplayer.Position=UDim2.new(0.62,0,0,0)
hplayer.BackgroundTransparency=1 hplayer.Text="PLAYER: "..lp.Name
hplayer.TextColor3=Color3.fromRGB(255,200,230) hplayer.Font=Enum.Font.GothamBold
hplayer.TextSize=12 hplayer.TextXAlignment=Enum.TextXAlignment.Right

-- Toggle hide/show
local showBody=true
local body -- défini plus bas
local toggleBtn=Instance.new("TextButton",hdr)
toggleBtn.Size=UDim2.new(0,28,0,28) toggleBtn.Position=UDim2.new(1,-36,0.5,-14)
toggleBtn.BackgroundColor3=Color3.fromRGB(50,20,55) toggleBtn.Text="−"
toggleBtn.TextColor3=Color3.new(1,1,1) toggleBtn.Font=Enum.Font.GothamBold
toggleBtn.TextSize=18 toggleBtn.BorderSizePixel=0 toggleBtn.AutoButtonColor=false
Instance.new("UICorner",toggleBtn).CornerRadius=UDim.new(0,6)

-- Drag
local dr,ds,dp=false
hdr.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
        dr=true ds=i.Position dp=main.Position end end)
UIS.InputChanged:Connect(function(i)
    if dr then local d=i.Position-ds
        main.Position=UDim2.new(dp.X.Scale,dp.X.Offset+d.X,dp.Y.Scale,dp.Y.Offset+d.Y) end end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
        dr=false end end)

-- Body
body=Instance.new("Frame",main)
body.Size=UDim2.new(1,0,1,-48) body.Position=UDim2.new(0,0,0,48)
body.BackgroundTransparency=1

toggleBtn.MouseButton1Click:Connect(function()
    showBody=not showBody body.Visible=showBody
    toggleBtn.Text=showBody and "−" or "+"
    main.Size=showBody and UDim2.new(0,WIN_W,0,WIN_H) or UDim2.new(0,WIN_W,0,48)
end)

-- Sidebar
local sidebar=Instance.new("Frame",body)
sidebar.Size=UDim2.new(0,148,1,0) sidebar.BackgroundColor3=Color3.fromRGB(10,5,16)
sidebar.BorderSizePixel=0
local slist=Instance.new("UIListLayout",sidebar)
slist.FillDirection=Enum.FillDirection.Vertical slist.Padding=UDim.new(0,4)
slist.HorizontalAlignment=Enum.HorizontalAlignment.Center
Instance.new("UIPadding",sidebar).PaddingTop=UDim.new(0,8)

-- Content scroll
local content=Instance.new("ScrollingFrame",body)
content.Size=UDim2.new(1,-152,1,-4) content.Position=UDim2.new(0,151,0,2)
content.BackgroundTransparency=1 content.BorderSizePixel=0
content.ScrollBarThickness=4 content.ScrollBarImageColor3=Color3.fromRGB(220,50,140)
content.CanvasSize=UDim2.new(0,0,0,0) content.AutomaticCanvasSize=Enum.AutomaticSize.Y
local clist=Instance.new("UIListLayout",content)
clist.FillDirection=Enum.FillDirection.Vertical clist.Padding=UDim.new(0,5)
local cpad=Instance.new("UIPadding",content)
cpad.PaddingLeft=UDim.new(0,8) cpad.PaddingTop=UDim.new(0,8) cpad.PaddingRight=UDim.new(0,8)

-- ── UI COMPONENTS ────────────────────────────────────────────
local TABS={} local activeTab=nil

local function tabBtn(name)
    local b=Instance.new("TextButton",sidebar)
    b.Size=UDim2.new(0,138,0,36) b.BackgroundColor3=Color3.fromRGB(28,16,34)
    b.TextColor3=Color3.fromRGB(160,140,165) b.Font=Enum.Font.GothamBold
    b.TextSize=13 b.Text=name b.BorderSizePixel=0 b.AutoButtonColor=false
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
    return b
end

local function addTab(name)
    local btn=tabBtn(name)
    local frame=Instance.new("Frame",content)
    frame.Size=UDim2.new(1,0,0,0) frame.AutomaticSize=Enum.AutomaticSize.Y
    frame.BackgroundTransparency=1 frame.Visible=false
    local fl=Instance.new("UIListLayout",frame)
    fl.FillDirection=Enum.FillDirection.Vertical fl.Padding=UDim.new(0,5)
    TABS[name]={btn=btn,frame=frame}
    btn.MouseButton1Click:Connect(function()
        for n,t in pairs(TABS) do
            t.btn.BackgroundColor3=Color3.fromRGB(28,16,34)
            t.btn.TextColor3=Color3.fromRGB(160,140,165)
            t.frame.Visible=false
        end
        btn.BackgroundColor3=Color3.fromRGB(220,50,140)
        btn.TextColor3=Color3.new(1,1,1)
        frame.Visible=true activeTab=name
    end)
    return frame
end

local function section(parent,label)
    local f=Instance.new("TextLabel",parent)
    f.Size=UDim2.new(1,0,0,22) f.BackgroundColor3=Color3.fromRGB(160,25,90)
    f.BorderSizePixel=0 f.Text="  "..label f.TextColor3=Color3.new(1,1,1)
    f.Font=Enum.Font.GothamBold f.TextSize=11 f.TextXAlignment=Enum.TextXAlignment.Left
    Instance.new("UICorner",f).CornerRadius=UDim.new(0,6)
end

local function toggle(parent,label,key,onChange)
    local row=Instance.new("Frame",parent)
    row.Size=UDim2.new(1,0,0,36) row.BackgroundColor3=Color3.fromRGB(24,14,30)
    row.BorderSizePixel=0
    Instance.new("UICorner",row).CornerRadius=UDim.new(0,8)
    Instance.new("UIStroke",row).Color=Color3.fromRGB(50,25,60)
    local lbl=Instance.new("TextLabel",row)
    lbl.Size=UDim2.new(1,-74,1,0) lbl.Position=UDim2.new(0,10,0,0)
    lbl.BackgroundTransparency=1 lbl.Text=label lbl.TextColor3=Color3.fromRGB(230,230,230)
    lbl.Font=Enum.Font.Gotham lbl.TextSize=12 lbl.TextXAlignment=Enum.TextXAlignment.Left
    local pill=Instance.new("TextButton",row)
    pill.Size=UDim2.new(0,52,0,22) pill.Position=UDim2.new(1,-62,0.5,-11)
    pill.Text=CFG[key] and "ON" or "OFF"
    pill.TextColor3=Color3.new(1,1,1) pill.Font=Enum.Font.GothamBold pill.TextSize=11
    pill.BorderSizePixel=0 pill.AutoButtonColor=false
    pill.BackgroundColor3=CFG[key] and Color3.fromRGB(220,50,140) or Color3.fromRGB(50,30,60)
    Instance.new("UICorner",pill).CornerRadius=UDim.new(0,20)
    pill.MouseButton1Click:Connect(function()
        CFG[key]=not CFG[key]
        pill.Text=CFG[key] and "ON" or "OFF"
        pill.BackgroundColor3=CFG[key] and Color3.fromRGB(220,50,140) or Color3.fromRGB(50,30,60)
        if onChange then onChange(CFG[key]) end
    end)
end

local function slider(parent,label,key,mn,mx,onChange)
    local row=Instance.new("Frame",parent)
    row.Size=UDim2.new(1,0,0,50) row.BackgroundColor3=Color3.fromRGB(24,14,30)
    row.BorderSizePixel=0
    Instance.new("UICorner",row).CornerRadius=UDim.new(0,8)
    Instance.new("UIStroke",row).Color=Color3.fromRGB(50,25,60)
    local lbl=Instance.new("TextLabel",row)
    lbl.Size=UDim2.new(1,-10,0,20) lbl.Position=UDim2.new(0,10,0,4)
    lbl.BackgroundTransparency=1
    lbl.Text=label.."  "..tostring(CFG[key])
    lbl.TextColor3=Color3.fromRGB(230,230,230) lbl.Font=Enum.Font.Gotham lbl.TextSize=12
    lbl.TextXAlignment=Enum.TextXAlignment.Left
    local track=Instance.new("Frame",row)
    track.Size=UDim2.new(1,-20,0,6) track.Position=UDim2.new(0,10,0,30)
    track.BackgroundColor3=Color3.fromRGB(50,30,60) track.BorderSizePixel=0
    Instance.new("UICorner",track).CornerRadius=UDim.new(0,4)
    local pct=(CFG[key]-mn)/(mx-mn)
    local fill=Instance.new("Frame",track)
    fill.Size=UDim2.new(pct,0,1,0) fill.BackgroundColor3=Color3.fromRGB(220,50,140)
    fill.BorderSizePixel=0
    Instance.new("UICorner",fill).CornerRadius=UDim.new(0,4)
    local knob=Instance.new("TextButton",track)
    knob.Size=UDim2.new(0,14,0,14) knob.Position=UDim2.new(pct,-7,0.5,-7)
    knob.BackgroundColor3=Color3.new(1,1,1) knob.Text="" knob.BorderSizePixel=0 knob.AutoButtonColor=false
    Instance.new("UICorner",knob).CornerRadius=UDim.new(0,8)
    local sliding=false
    local function upd(inp)
        local ax=track.AbsolutePosition.X local aw=track.AbsoluteSize.X
        local t2=math.clamp((inp.Position.X-ax)/aw,0,1)
        local val=math.round(mn+(mx-mn)*t2)
        CFG[key]=val fill.Size=UDim2.new(t2,0,1,0)
        knob.Position=UDim2.new(t2,-7,0.5,-7)
        lbl.Text=label.."  "..tostring(val)
        if onChange then onChange(val) end
    end
    knob.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            sliding=true end end)
    track.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            sliding=true upd(i) end end)
    UIS.InputChanged:Connect(function(i)
        if sliding then upd(i) end end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            sliding=false end end)
end

local function selector(parent,label,key,opts)
    local row=Instance.new("Frame",parent)
    row.Size=UDim2.new(1,0,0,36) row.BackgroundColor3=Color3.fromRGB(24,14,30)
    row.BorderSizePixel=0
    Instance.new("UICorner",row).CornerRadius=UDim.new(0,8)
    Instance.new("UIStroke",row).Color=Color3.fromRGB(50,25,60)
    local lbl=Instance.new("TextLabel",row)
    lbl.Size=UDim2.new(1,-110,1,0) lbl.Position=UDim2.new(0,10,0,0)
    lbl.BackgroundTransparency=1 lbl.Text=label lbl.TextColor3=Color3.fromRGB(230,230,230)
    lbl.Font=Enum.Font.Gotham lbl.TextSize=12 lbl.TextXAlignment=Enum.TextXAlignment.Left
    local idx=1
    for i,v in ipairs(opts) do if v==CFG[key] then idx=i end end
    local pill=Instance.new("TextButton",row)
    pill.Size=UDim2.new(0,86,0,24) pill.Position=UDim2.new(1,-96,0.5,-12)
    pill.Text=opts[idx] pill.TextColor3=Color3.new(1,1,1) pill.Font=Enum.Font.GothamBold
    pill.TextSize=11 pill.BorderSizePixel=0 pill.AutoButtonColor=false
    pill.BackgroundColor3=Color3.fromRGB(220,50,140)
    Instance.new("UICorner",pill).CornerRadius=UDim.new(0,8)
    pill.MouseButton1Click:Connect(function()
        idx=(idx%#opts)+1 CFG[key]=opts[idx] pill.Text=opts[idx] end)
end

local function actionBtn(parent,label,col,onClick)
    local b=Instance.new("TextButton",parent)
    b.Size=UDim2.new(1,0,0,36) b.BackgroundColor3=col or Color3.fromRGB(40,20,55)
    b.TextColor3=Color3.new(1,1,1) b.Font=Enum.Font.GothamBold b.TextSize=13
    b.Text=label b.BorderSizePixel=0 b.AutoButtonColor=false
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
    Instance.new("UIStroke",b).Color=Color3.fromRGB(220,50,140)
    b.MouseButton1Click:Connect(onClick)
    b.MouseEnter:Connect(function()
        TweenService:Create(b,TweenInfo.new(0.15),{BackgroundColor3=Color3.fromRGB(220,50,140)}):Play() end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b,TweenInfo.new(0.15),{BackgroundColor3=col or Color3.fromRGB(40,20,55)}):Play() end)
end

-- ============================================================
--  ONGLETS
-- ============================================================

-- VISUAL
local vf=addTab("Visual")
section(vf,"ESP")
toggle(vf,"ESP Enabled","ESP")
toggle(vf,"Box","Box")
toggle(vf,"Name","Name")
toggle(vf,"Tracer","Tracer")
toggle(vf,"Skeleton","Skeleton")
toggle(vf,"Health Bar","HealthBar")
toggle(vf,"Rainbow ESP","RainbowESP")
slider(vf,"ESP Distance","ESPDist",100,5000)

-- COMBAT
local cf=addTab("Combat")
section(cf,"FOV")
toggle(cf,"Show FOV","ShowFOV",function(v) fovCircle.Visible=v end)
slider(cf,"FOV Size","FOVSize",10,400,function(v) fovCircle.Radius=v end)
section(cf,"Aimbot")
toggle(cf,"Aimbot","Aimbot")
toggle(cf,"Use FOV","AimFOV")
toggle(cf,"Wall Check","AimWall")
toggle(cf,"Team Check","AimTeam")
slider(cf,"Smooth","AimSmooth",1,100)
slider(cf,"Max Distance","AimDist",50,2000)
selector(cf,"Aim Part","AimPart",{"Head","UpperTorso","HumanoidRootPart"})
section(cf,"Silent Aim")
toggle(cf,"Silent Aim","SilentAim")
slider(cf,"Silent Distance","SilentDist",50,2000)
slider(cf,"Hit Chance %","SilentChance",1,100)
selector(cf,"Silent Part","SilentPart",{"Head","UpperTorso","HumanoidRootPart"})

-- SERVEUR
local sf=addTab("Serveur")
section(sf,"Godmode / Heal")
toggle(sf,"Godmode","Godmode",function(v) setGodmode(v) end)
toggle(sf,"Auto Heal","AutoHeal",function(v) setAutoHeal(v) end)
slider(sf,"Seuil Heal HP","AutoHealHP",1,100)
section(sf,"Vitesse")
toggle(sf,"Speed Hack","SpeedHack",function(v) setSpeedHack(v) end)
slider(sf,"Walk Speed","WalkSpeed",16,500,function(v)
    if CFG.SpeedHack then pcall(function() REM.SetWalkSpeed:FireServer(v) end) end end)
section(sf,"Combat")
toggle(sf,"Kill Aura","KillAura",function(v) setKillAura(v) end)
slider(sf,"Aura Distance","KillAuraDist",5,100)
section(sf,"Actions")
actionBtn(sf,"💰 Add Cash",Color3.fromRGB(40,20,55),function()
    pcall(function() REM.AddCash:FireServer(99999) end)
    pcall(function() REM.AwardCash:FireServer(lp,99999) end)
end)
actionBtn(sf,"⭐ Award XP",Color3.fromRGB(40,20,55),function()
    pcall(function() REM.AwardXP:FireServer(lp,99999) end)
end)
actionBtn(sf,"🔫 Give All Weapons",Color3.fromRGB(40,20,55),function()
    pcall(function() REM.GiveAllWeapons:FireServer() end)
end)
actionBtn(sf,"💀 Kill Aura ONCE",Color3.fromRGB(100,20,20),function()
    local root=getRoot(lp) if not root then return end
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=lp and alive(p) then
            pcall(function() REM.DealDamage:FireServer(p.Character,9999,"Head") end)
            pcall(function() REM.Hit:FireServer(p.Character,9999) end)
        end
    end
end)
actionBtn(sf,"🔄 Respawn",Color3.fromRGB(40,20,55),function()
    pcall(function() REM.Respawn:FireServer() end)
end)

-- FARM
local ff=addTab("Farm")
section(ff,"Auto Farm")
toggle(ff,"Auto Farm","AutoFarm",function(v) setAutoFarm(v) end)
section(ff,"Téléport Zones")
local ZONES={
    "SafeZoneSpawn","ZonesLocales","FarmZones","RedZones","ZoneZombies","GUILD_Essayage"
}
for _,zname in ipairs(ZONES) do
    actionBtn(ff,"📍 TP → "..zname,Color3.fromRGB(30,15,40),function()
        local z=Workspace:FindFirstChild(zname,true)
        if z then
            local root=getRoot(lp)
            if root then
                local pos=z:IsA("BasePart") and z.Position
                    or (z:FindFirstChildOfClass("BasePart") and z:FindFirstChildOfClass("BasePart").Position)
                if pos then
                    root.CFrame=CFrame.new(pos+Vector3.new(0,5,0))
                    pcall(function() REM.TeleportPlayer:FireServer(pos+Vector3.new(0,5,0)) end)
                end
            end
        end
    end)
end

-- PLAYER
local pf=addTab("Player")
section(pf,"Mouvement")
toggle(pf,"Fly","Fly",function(v) if not v then
    if flyConn then flyConn:Disconnect() flyConn=nil end end end)
slider(pf,"Fly Speed","FlySpeed",10,300)
toggle(pf,"Noclip","Noclip",function(v) if v then startNoclip() end end)
toggle(pf,"Invisible","Invisible",function(v) setInvisible(v) end)

-- SKIN
local skf=addTab("Skin")
section(skf,"Apparence")
toggle(skf,"Rainbow Outfit","RainbowOutfit")
slider(skf,"Rainbow Speed","RainbowSpeed",1,20)
section(skf,"Wardrobe (serveur)")
actionBtn(skf,"🔓 Unlock All Skins",Color3.fromRGB(40,20,55),function()
    pcall(function() REM.UnlockAllSkins:FireServer() end)
end)
actionBtn(skf,"👕 Apply Wardrobe",Color3.fromRGB(40,20,55),function()
    pcall(function() REM.WardrobeApply:FireServer() end)
end)
actionBtn(skf,"💾 Save Wardrobe",Color3.fromRGB(40,20,55),function()
    pcall(function() REM.WardrobeSave:FireServer() end)
end)

-- Active premier onglet
do
    local first=true
    for name,t in pairs(TABS) do
        if first then
            t.btn.BackgroundColor3=Color3.fromRGB(220,50,140)
            t.btn.TextColor3=Color3.new(1,1,1)
            t.frame.Visible=true first=false
        end
    end
end

warn("✅ SAUVAGERIE GUILD WARS CHEAT LOADED")
