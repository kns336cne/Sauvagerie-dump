-- ============================================================
--  SAUVAGERIE GUILD WARS — FULL DUMPER
--  Delta Mobile · Luau
--  Envoie le fichier dump_sauvagerie.txt après execution
-- ============================================================

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local HttpService      = game:GetService("HttpService")
local CoreGui          = game:GetService("CoreGui")
local TweenService     = game:GetService("TweenService")
local Workspace        = game:GetService("Workspace")
local lp               = Players.LocalPlayer

-- ============================================================
--  UI PROGRESS
-- ============================================================
if CoreGui:FindFirstChild("DumperUI") then
    CoreGui:FindFirstChild("DumperUI"):Destroy()
end

local sg = Instance.new("ScreenGui")
sg.Name           = "DumperUI"
sg.ResetOnSpawn   = false
sg.IgnoreGuiInset = true
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.Parent         = CoreGui

local WIN_W, WIN_H = 420, 520
local main = Instance.new("Frame")
main.Size             = UDim2.new(0,WIN_W,0,WIN_H)
main.Position         = UDim2.new(0.5,-WIN_W/2,0.5,-WIN_H/2)
main.BackgroundColor3 = Color3.fromRGB(14,8,20)
main.BorderSizePixel  = 0
main.Active           = true
main.Parent           = sg
Instance.new("UICorner",main).CornerRadius = UDim.new(0,12)
local stroke = Instance.new("UIStroke",main)
stroke.Color     = Color3.fromRGB(220,50,140)
stroke.Thickness = 2

-- Header
local hdr = Instance.new("Frame")
hdr.Size             = UDim2.new(1,0,0,46)
hdr.BackgroundColor3 = Color3.fromRGB(180,30,100)
hdr.BorderSizePixel  = 0
hdr.Parent           = main
Instance.new("UICorner",hdr).CornerRadius = UDim.new(0,12)
local hdrFix = Instance.new("Frame")
hdrFix.Size             = UDim2.new(1,0,0,12)
hdrFix.Position         = UDim2.new(0,0,1,-12)
hdrFix.BackgroundColor3 = Color3.fromRGB(180,30,100)
hdrFix.BorderSizePixel  = 0
hdrFix.Parent           = hdr

local hdrLbl = Instance.new("TextLabel")
hdrLbl.Size               = UDim2.new(1,-50,1,0)
hdrLbl.Position           = UDim2.new(0,14,0,0)
hdrLbl.BackgroundTransparency = 1
hdrLbl.Text               = "⚔ SAUVAGERIE DUMPER"
hdrLbl.TextColor3         = Color3.fromRGB(255,255,255)
hdrLbl.Font               = Enum.Font.GothamBold
hdrLbl.TextSize           = 16
hdrLbl.TextXAlignment     = Enum.TextXAlignment.Left
hdrLbl.Parent             = hdr

-- Drag
local dragging,dragStart,startPos
hdr.InputBegan:Connect(function(inp)
    if inp.UserInputType==Enum.UserInputType.Touch
    or inp.UserInputType==Enum.UserInputType.MouseButton1 then
        dragging=true dragStart=inp.Position startPos=main.Position
    end
end)
game:GetService("UserInputService").InputChanged:Connect(function(inp)
    if dragging and (inp.UserInputType==Enum.UserInputType.Touch
    or inp.UserInputType==Enum.UserInputType.MouseMovement) then
        local d=inp.Position-dragStart
        main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,
                                startPos.Y.Scale,startPos.Y.Offset+d.Y)
    end
end)
game:GetService("UserInputService").InputEnded:Connect(function(inp)
    if inp.UserInputType==Enum.UserInputType.Touch
    or inp.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end
end)

-- Status label
local statusLbl = Instance.new("TextLabel")
statusLbl.Size               = UDim2.new(1,-20,0,22)
statusLbl.Position           = UDim2.new(0,10,0,52)
statusLbl.BackgroundTransparency = 1
statusLbl.Text               = "Initialisation..."
statusLbl.TextColor3         = Color3.fromRGB(255,180,220)
statusLbl.Font               = Enum.Font.GothamBold
statusLbl.TextSize           = 13
statusLbl.TextXAlignment     = Enum.TextXAlignment.Left
statusLbl.Parent             = main

-- Barre de progression globale
local barBg = Instance.new("Frame")
barBg.Size             = UDim2.new(1,-20,0,8)
barBg.Position         = UDim2.new(0,10,0,78)
barBg.BackgroundColor3 = Color3.fromRGB(40,20,55)
barBg.BorderSizePixel  = 0
barBg.Parent           = main
Instance.new("UICorner",barBg).CornerRadius = UDim.new(0,4)

local barFill = Instance.new("Frame")
barFill.Size             = UDim2.new(0,0,1,0)
barFill.BackgroundColor3 = Color3.fromRGB(255,90,170)
barFill.BorderSizePixel  = 0
barFill.Parent           = barBg
Instance.new("UICorner",barFill).CornerRadius = UDim.new(0,4)

local pctLbl = Instance.new("TextLabel")
pctLbl.Size               = UDim2.new(1,-20,0,16)
pctLbl.Position           = UDim2.new(0,10,0,88)
pctLbl.BackgroundTransparency = 1
pctLbl.Text               = "0 %"
pctLbl.TextColor3         = Color3.fromRGB(200,160,210)
pctLbl.Font               = Enum.Font.Gotham
pctLbl.TextSize           = 11
pctLbl.TextXAlignment     = Enum.TextXAlignment.Right
pctLbl.Parent             = main

-- Log scrolling
local logScroll = Instance.new("ScrollingFrame")
logScroll.Size                = UDim2.new(1,-20,1,-200)
logScroll.Position            = UDim2.new(0,10,0,110)
logScroll.BackgroundColor3    = Color3.fromRGB(20,10,28)
logScroll.BorderSizePixel     = 0
logScroll.ScrollBarThickness  = 3
logScroll.ScrollBarImageColor3 = Color3.fromRGB(220,50,140)
logScroll.CanvasSize          = UDim2.new(0,0,0,0)
logScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
logScroll.Parent              = main
Instance.new("UICorner",logScroll).CornerRadius = UDim.new(0,8)
local logList = Instance.new("UIListLayout",logScroll)
logList.FillDirection = Enum.FillDirection.Vertical
logList.Padding       = UDim.new(0,2)
local logPad = Instance.new("UIPadding",logScroll)
logPad.PaddingLeft   = UDim.new(0,6)
logPad.PaddingTop    = UDim.new(0,4)
logPad.PaddingRight  = UDim.new(0,4)

-- Stats grid (4 compteurs)
local statsFrame = Instance.new("Frame")
statsFrame.Size             = UDim2.new(1,-20,0,56)
statsFrame.Position         = UDim2.new(0,10,1,-118)
statsFrame.BackgroundColor3 = Color3.fromRGB(20,10,28)
statsFrame.BorderSizePixel  = 0
statsFrame.Parent           = main
Instance.new("UICorner",statsFrame).CornerRadius = UDim.new(0,8)
local statsGrid = Instance.new("UIGridLayout",statsFrame)
statsGrid.CellSize    = UDim2.new(0.25,-4,1,-8)
statsGrid.CellPadding = UDim2.new(0,4,0,4)
local statsPad = Instance.new("UIPadding",statsFrame)
statsPad.PaddingLeft = UDim.new(0,6) statsPad.PaddingTop=UDim.new(0,6)

local statLabels = {}
local statKeys   = {"Remotes","Tenues","Timers","Misc"}
for _, k in ipairs(statKeys) do
    local f = Instance.new("Frame")
    f.BackgroundColor3 = Color3.fromRGB(30,15,40)
    f.BorderSizePixel  = 0
    f.Parent           = statsFrame
    Instance.new("UICorner",f).CornerRadius = UDim.new(0,6)
    local n = Instance.new("TextLabel")
    n.Size               = UDim2.new(1,0,0.5,0)
    n.BackgroundTransparency = 1
    n.Text               = "0"
    n.TextColor3         = Color3.fromRGB(255,90,170)
    n.Font               = Enum.Font.GothamBold
    n.TextSize           = 18
    n.Parent             = f
    local t = Instance.new("TextLabel")
    t.Size               = UDim2.new(1,0,0.5,0)
    t.Position           = UDim2.new(0,0,0.5,0)
    t.BackgroundTransparency = 1
    t.Text               = k
    t.TextColor3         = Color3.fromRGB(180,140,190)
    t.Font               = Enum.Font.Gotham
    t.TextSize           = 10
    t.Parent             = f
    statLabels[k]        = n
end

-- Bouton fermer / télécharger
local closeBtn = Instance.new("TextButton")
closeBtn.Size             = UDim2.new(0.46,0,0,38)
closeBtn.Position         = UDim2.new(0,10,1,-52)
closeBtn.BackgroundColor3 = Color3.fromRGB(180,30,80)
closeBtn.Text             = "✕ Fermer"
closeBtn.TextColor3       = Color3.fromRGB(255,255,255)
closeBtn.Font             = Enum.Font.GothamBold
closeBtn.TextSize         = 13
closeBtn.BorderSizePixel  = 0
closeBtn.AutoButtonColor  = false
closeBtn.Parent           = main
Instance.new("UICorner",closeBtn).CornerRadius = UDim.new(0,8)
closeBtn.MouseButton1Click:Connect(function() sg:Destroy() end)

local dlBtn = Instance.new("TextButton")
dlBtn.Size             = UDim2.new(0.46,0,0,38)
dlBtn.Position         = UDim2.new(0.54,-10,1,-52)
dlBtn.BackgroundColor3 = Color3.fromRGB(80,180,100)
dlBtn.Text             = "✔ Fichier OK"
dlBtn.TextColor3       = Color3.fromRGB(255,255,255)
dlBtn.Font             = Enum.Font.GothamBold
dlBtn.TextSize         = 13
dlBtn.BorderSizePixel  = 0
dlBtn.AutoButtonColor  = false
dlBtn.Visible          = false
dlBtn.Parent           = main
Instance.new("UICorner",dlBtn).CornerRadius = UDim.new(0,8)

-- ============================================================
--  HELPERS UI
-- ============================================================
local function setStatus(txt)
    statusLbl.Text = txt
end

local function setProgress(pct)  -- 0..1
    TweenService:Create(barFill, TweenInfo.new(0.2),
        {Size = UDim2.new(pct,0,1,0)}):Play()
    pctLbl.Text = string.format("%.0f %%", pct*100)
end

local logCount = 0
local function log(txt, col)
    logCount += 1
    local lbl = Instance.new("TextLabel")
    lbl.Size               = UDim2.new(1,-4,0,16)
    lbl.BackgroundTransparency = 1
    lbl.Text               = txt
    lbl.TextColor3         = col or Color3.fromRGB(210,210,210)
    lbl.Font               = Enum.Font.Code
    lbl.TextSize           = 11
    lbl.TextXAlignment     = Enum.TextXAlignment.Left
    lbl.TextTruncate       = Enum.TextTruncate.AtEnd
    lbl.Parent             = logScroll
    -- auto-scroll
    task.defer(function()
        logScroll.CanvasPosition = Vector2.new(0,
            logList.AbsoluteContentSize.Y)
    end)
end

local function logOk(t)  log("✔ "..t, Color3.fromRGB(100,230,120)) end
local function logWarn(t) log("⚠ "..t, Color3.fromRGB(255,210,80))  end
local function logInfo(t) log("  "..t, Color3.fromRGB(180,180,200)) end
local function logSep()   log("────────────────────────────────────",
                               Color3.fromRGB(80,40,90)) end

local counts = {Remotes=0, Tenues=0, Timers=0, Misc=0}
local function addCount(k, n)
    counts[k] = (counts[k] or 0) + (n or 1)
    statLabels[k].Text = tostring(counts[k])
end

-- ============================================================
--  DUMP DATA
-- ============================================================
local dump = {
    meta       = {},
    remotes    = {},
    tenues     = {},
    timers     = {},
    animations  = {},
    tools      = {},
    misc       = {},
    humanoidDesc = {},
}

-- ============================================================
--  ÉTAPE 1 — META JEU
-- ============================================================
local function stepMeta()
    setStatus("📋 Métadonnées du jeu...")
    setProgress(0.02)
    task.wait(0.05)

    dump.meta.PlaceId     = game.PlaceId
    dump.meta.GameId      = game.GameId
    dump.meta.PlaceName   = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
    dump.meta.Player      = lp.Name
    dump.meta.UserId      = lp.UserId
    dump.meta.JobId       = game.JobId
    dump.meta.Timestamp   = os.date("%Y-%m-%d %H:%M:%S")

    logOk("Place: "..tostring(dump.meta.PlaceName))
    logInfo("PlaceId: "..tostring(dump.meta.PlaceId))
    logInfo("JobId: "..dump.meta.JobId:sub(1,16).."...")
end

-- ============================================================
--  ÉTAPE 2 — SCAN REMOTES
-- ============================================================
local function scanRemotes(root, path, depth)
    if depth > 8 then return end
    local ok, children = pcall(function() return root:GetChildren() end)
    if not ok then return end
    for _, obj in ipairs(children) do
        local fullPath = path.."."..obj.Name
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") or obj:IsA("BindableEvent") then
            local entry = {
                name  = obj.Name,
                class = obj.ClassName,
                path  = fullPath,
            }
            table.insert(dump.remotes, entry)
            addCount("Remotes")
            -- classement heuristique
            local nl = obj.Name:lower()
            if nl:find("attack") or nl:find("hit") or nl:find("damage") or nl:find("deal") then
                entry.tag = "COMBAT"
                logOk("[REMOTE/COMBAT] "..obj.Name.." @ "..fullPath)
            elseif nl:find("skill") or nl:find("ability") or nl:find("spell") then
                entry.tag = "SKILL"
                logOk("[REMOTE/SKILL] "..obj.Name.." @ "..fullPath)
            elseif nl:find("guild") or nl:find("war") or nl:find("raid") then
                entry.tag = "GUILD"
                logOk("[REMOTE/GUILD] "..obj.Name.." @ "..fullPath)
            elseif nl:find("shop") or nl:find("buy") or nl:find("sell") or nl:find("chest") then
                entry.tag = "ECONOMY"
                logWarn("[REMOTE/ECO] "..obj.Name.." @ "..fullPath)
            elseif nl:find("tele") or nl:find("spawn") or nl:find("zone") then
                entry.tag = "MOVEMENT"
                logInfo("[REMOTE/MOVE] "..obj.Name.." @ "..fullPath)
            elseif nl:find("skin") or nl:find("outfit") or nl:find("tenue") or nl:find("costume") then
                entry.tag = "SKIN"
                logWarn("[REMOTE/SKIN] "..obj.Name.." @ "..fullPath)
            else
                entry.tag = "OTHER"
                logInfo("[REMOTE] "..obj.Name.." @ "..fullPath)
            end
        end
        -- récursion
        scanRemotes(obj, fullPath, depth+1)
        task.wait()
    end
end

local function stepRemotes()
    setStatus("🔌 Scan remotes...")
    logSep()
    log("── REMOTES", Color3.fromRGB(255,90,170))
    logSep()
    scanRemotes(ReplicatedStorage, "ReplicatedStorage", 0)
    scanRemotes(Workspace,         "Workspace",         0)
    pcall(function()
        scanRemotes(game:GetService("ServerStorage"), "ServerStorage", 0)
    end)
    logInfo(string.format("Total remotes: %d", counts.Remotes))
    setProgress(0.30)
end

-- ============================================================
--  ÉTAPE 3 — TIMERS
-- ============================================================
local function stepTimers()
    setStatus("⏱ Scan timers...")
    logSep()
    log("── TIMERS / VALEURS", Color3.fromRGB(255,90,170))
    logSep()

    local function scanTimers(root, path, depth)
        if depth > 6 then return end
        local ok, children = pcall(function() return root:GetChildren() end)
        if not ok then return end
        for _, obj in ipairs(children) do
            local fullPath = path.."."..obj.Name
            local nl = obj.Name:lower()
            if obj:IsA("IntValue") or obj:IsA("NumberValue") or obj:IsA("StringValue") then
                local entry = {
                    name  = obj.Name,
                    class = obj.ClassName,
                    path  = fullPath,
                    value = tostring(obj.Value),
                }
                if nl:find("time") or nl:find("timer") or nl:find("countdown")
                or nl:find("clock") or nl:find("left") then
                    entry.tag = "TIMER"
                    table.insert(dump.timers, entry)
                    addCount("Timers")
                    logOk("[TIMER] "..obj.Name.." = "..tostring(obj.Value).." @ "..fullPath)
                elseif nl:find("guild") or nl:find("war") or nl:find("score")
                or nl:find("point") or nl:find("kill") then
                    entry.tag = "SCORE"
                    table.insert(dump.timers, entry)
                    addCount("Timers")
                    logWarn("[SCORE] "..obj.Name.." = "..tostring(obj.Value))
                end
            end
            scanTimers(obj, fullPath, depth+1)
            task.wait()
        end
    end
    scanTimers(Workspace, "Workspace", 0)
    scanTimers(ReplicatedStorage, "ReplicatedStorage", 0)
    setProgress(0.50)
end

-- ============================================================
--  ÉTAPE 4 — TENUES / HUMANOID DESCRIPTION
-- ============================================================
local function stepTenues()
    setStatus("👕 Scan tenues & HumanoidDescriptions...")
    logSep()
    log("── TENUES & HUMANOID DESC", Color3.fromRGB(255,90,170))
    logSep()

    -- Description actuelle du joueur
    local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
    if h then
        local ok, desc = pcall(function() return h:GetAppliedDescription() end)
        if ok and desc then
            local d = {
                source    = "LocalPlayer (actuel)",
                Head      = desc.Head,
                Torso     = desc.Torso,
                LeftArm   = desc.LeftArm,
                RightArm  = desc.RightArm,
                LeftLeg   = desc.LeftLeg,
                RightLeg  = desc.RightLeg,
                Face      = desc.Face,
                Shirt     = desc.Shirt,
                Pants     = desc.Pants,
                GraphicTShirt = desc.GraphicTShirt,
                HairAccessory  = desc.HairAccessory,
                FaceAccessory  = desc.FaceAccessory,
                BackAccessory  = desc.BackAccessory,
                FrontAccessory = desc.FrontAccessory,
                NeckAccessory  = desc.NeckAccessory,
                ShouldersAccessory = desc.ShouldersAccessory,
                WaistAccessory = desc.WaistAccessory,
                ClimbAnimation = desc.ClimbAnimation,
                FallAnimation  = desc.FallAnimation,
                IdleAnimation  = desc.IdleAnimation,
                JumpAnimation  = desc.JumpAnimation,
                RunAnimation   = desc.RunAnimation,
                SwimAnimation  = desc.SwimAnimation,
                WalkAnimation  = desc.WalkAnimation,
                BodyTypeScale  = desc.BodyTypeScale,
                HeadScale      = desc.HeadScale,
                HeightScale    = desc.HeightScale,
                WidthScale     = desc.WidthScale,
                ProportionScale = desc.ProportionScale,
            }
            table.insert(dump.humanoidDesc, d)
            addCount("Tenues")
            logOk("[SELF DESC] Head="..tostring(d.Head).." Shirt="..tostring(d.Shirt).." Pants="..tostring(d.Pants))
            logInfo("  Face="..tostring(d.Face).." GraphicTShirt="..tostring(d.GraphicTShirt))
            logInfo("  IdleAnim="..tostring(d.IdleAnimation).." RunAnim="..tostring(d.RunAnimation))
        end
    end

    -- Descriptions des autres joueurs
    for _, p in ipairs(Players:GetPlayers()) do
        if p == lp then continue end
        local ch = p.Character
        if not ch then continue end
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if not hum then continue end
        local ok, desc = pcall(function() return hum:GetAppliedDescription() end)
        if ok and desc then
            local d = {
                source    = p.Name,
                Head      = desc.Head,
                Shirt     = desc.Shirt,
                Pants     = desc.Pants,
                Face      = desc.Face,
                GraphicTShirt = desc.GraphicTShirt,
                HairAccessory  = desc.HairAccessory,
                FaceAccessory  = desc.FaceAccessory,
                BackAccessory  = desc.BackAccessory,
                ClimbAnimation = desc.ClimbAnimation,
                IdleAnimation  = desc.IdleAnimation,
                RunAnimation   = desc.RunAnimation,
            }
            table.insert(dump.humanoidDesc, d)
            addCount("Tenues")
            logOk("[PLAYER:"..p.Name.."] Head="..tostring(d.Head).." Shirt="..tostring(d.Shirt))
        end
        task.wait()
    end

    -- Scan objets tenue dans RS
    local function scanTenues(root, path, depth)
        if depth > 5 then return end
        local ok, children = pcall(function() return root:GetChildren() end)
        if not ok then return end
        for _, obj in ipairs(children) do
            local fullPath = path.."."..obj.Name
            local nl = obj.Name:lower()
            if obj:IsA("Shirt") or obj:IsA("Pants")
            or obj:IsA("ShirtGraphic") or obj:IsA("SpecialMesh")
            or obj:IsA("Accessory") or obj:IsA("CharacterMesh") then
                local entry = {name=obj.Name, class=obj.ClassName, path=fullPath}
                if obj:IsA("Shirt") then
                    entry.ShirtTemplate = obj.ShirtTemplate
                elseif obj:IsA("Pants") then
                    entry.PantsTemplate = obj.PantsTemplate
                elseif obj:IsA("ShirtGraphic") then
                    entry.Graphic = obj.Graphic
                end
                table.insert(dump.tenues, entry)
                addCount("Tenues")
                logWarn("[TENUE:"..obj.ClassName.."] "..obj.Name.." @ "..fullPath)
            elseif nl:find("skin") or nl:find("outfit") or nl:find("tenue")
            or nl:find("costume") or nl:find("cloth") then
                table.insert(dump.tenues, {name=obj.Name,class=obj.ClassName,path=fullPath,tag="FOLDER"})
                addCount("Tenues")
                logWarn("[TENUE FOLDER] "..obj.Name.." @ "..fullPath)
            end
            scanTenues(obj, fullPath, depth+1)
            task.wait()
        end
    end
    scanTenues(ReplicatedStorage, "ReplicatedStorage", 0)
    scanTenues(Workspace,         "Workspace",         0)
    setProgress(0.68)
end

-- ============================================================
--  ÉTAPE 5 — ANIMATIONS
-- ============================================================
local function stepAnimations()
    setStatus("🎬 Scan animations...")
    logSep()
    log("── ANIMATIONS", Color3.fromRGB(255,90,170))
    logSep()

    local function scanAnims(root, path, depth)
        if depth > 6 then return end
        local ok, children = pcall(function() return root:GetChildren() end)
        if not ok then return end
        for _, obj in ipairs(children) do
            local fullPath = path.."."..obj.Name
            if obj:IsA("Animation") then
                local entry = {name=obj.Name, path=fullPath, AnimationId=obj.AnimationId}
                table.insert(dump.animations, entry)
                logInfo("[ANIM] "..obj.Name.." id="..obj.AnimationId)
            end
            scanAnims(obj, fullPath, depth+1)
            task.wait()
        end
    end
    scanAnims(ReplicatedStorage, "ReplicatedStorage", 0)
    local ch = lp.Character
    if ch then
        local animator = ch:FindFirstChildOfClass("Animator")
            or (ch:FindFirstChildOfClass("Humanoid") and
                ch:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator"))
        if animator then
            local ok2, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
            if ok2 then
                for _, t in ipairs(tracks) do
                    logOk("[ANIM PLAYING] "..t.Name.." id="..t.Animation.AnimationId)
                    table.insert(dump.animations, {
                        name="PLAYING:"..t.Name,
                        AnimationId=t.Animation.AnimationId,
                        path="Animator"
                    })
                end
            end
        end
    end
    setProgress(0.80)
end

-- ============================================================
--  ÉTAPE 6 — TOOLS & MISC
-- ============================================================
local function stepMisc()
    setStatus("🔧 Scan tools & misc...")
    logSep()
    log("── TOOLS / WEAPONS", Color3.fromRGB(255,90,170))
    logSep()

    -- Tools du joueur
    local bp = lp.Backpack
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then
                local entry = {name=t.Name, path="Backpack."..t.Name}
                -- cherche un Handle
                local handle = t:FindFirstChild("Handle")
                if handle then entry.HandleSize = tostring(handle.Size) end
                -- cherche remotes dans le tool
                for _, c in ipairs(t:GetDescendants()) do
                    if c:IsA("RemoteEvent") or c:IsA("RemoteFunction") then
                        entry.remote = c.Name
                        logOk("[TOOL REMOTE] "..t.Name.."."..c.Name)
                    end
                end
                table.insert(dump.tools, entry)
                addCount("Misc")
                logOk("[TOOL] "..t.Name)
            end
        end
    end

    -- StarterGear
    local sg2 = lp:FindFirstChild("StarterGear")
    if sg2 then
        for _, t in ipairs(sg2:GetChildren()) do
            if t:IsA("Tool") then
                table.insert(dump.tools, {name=t.Name, path="StarterGear."..t.Name})
                addCount("Misc")
                logInfo("[STARTERGEAR] "..t.Name)
            end
        end
    end

    logSep()
    log("── MISC VALUES", Color3.fromRGB(255,90,170))
    logSep()

    -- Leaderstats
    local ls = lp:FindFirstChild("leaderstats")
    if ls then
        for _, v in ipairs(ls:GetChildren()) do
            local entry = {name=v.Name, value=tostring(v.Value), path="leaderstats."..v.Name}
            table.insert(dump.misc, entry)
            addCount("Misc")
            logOk("[LEADERSTAT] "..v.Name.." = "..tostring(v.Value))
        end
    end

    -- PlayerGui frames utiles
    local pg = lp:FindFirstChild("PlayerGui")
    if pg then
        for _, gui in ipairs(pg:GetChildren()) do
            logInfo("[GUI] "..gui.Name.." ("..gui.ClassName..")")
            table.insert(dump.misc, {name=gui.Name, class=gui.ClassName, path="PlayerGui."..gui.Name})
        end
    end

    -- Workspace notable
    for _, obj in ipairs(Workspace:GetChildren()) do
        local nl = obj.Name:lower()
        if nl:find("guild") or nl:find("zone") or nl:find("spawn")
        or nl:find("base") or nl:find("capture") or nl:find("flag") then
            logOk("[WS NOTABLE] "..obj.Name.." ("..obj.ClassName..")")
            local pos = ""
            if obj:IsA("BasePart") then
                pos = " pos="..tostring(obj.Position)
            elseif obj:IsA("Model") then
                local pf = obj:FindFirstChildOfClass("BasePart")
                if pf then pos = " pos≈"..tostring(pf.Position) end
            end
            table.insert(dump.misc, {name=obj.Name, class=obj.ClassName, path="Workspace."..obj.Name, pos=pos})
            addCount("Misc")
        end
    end

    setProgress(0.92)
end

-- ============================================================
--  ÉTAPE 7 — ÉCRITURE FICHIER
-- ============================================================
local function stepWrite()
    setStatus("💾 Écriture dump_sauvagerie.txt...")
    logSep()

    local lines = {}
    local function w(s) table.insert(lines, s) end

    w("╔══════════════════════════════════════════════════════╗")
    w("║        SAUVAGERIE GUILD WARS — FULL DUMP             ║")
    w("╚══════════════════════════════════════════════════════╝")
    w("")
    w("── META ──────────────────────────────────────────────")
    for k,v in pairs(dump.meta) do w(string.format("  %-20s = %s",k,tostring(v))) end

    w("")
    w("── REMOTES ("..#dump.remotes..") ──────────────────────────────────")
    for _, r in ipairs(dump.remotes) do
        w(string.format("  [%-10s] [%-8s] %s", r.tag or "?", r.class, r.path))
    end

    w("")
    w("── TIMERS / SCORES ("..#dump.timers..") ─────────────────────────")
    for _, t in ipairs(dump.timers) do
        w(string.format("  [%-6s] %-24s = %-12s  @ %s", t.tag or "?", t.name, t.value, t.path))
    end

    w("")
    w("── HUMANOID DESCRIPTIONS ("..#dump.humanoidDesc..") ──────────────────")
    for _, d in ipairs(dump.humanoidDesc) do
        w("  SOURCE: "..tostring(d.source))
        w(string.format("    Head=%-12s  Shirt=%-12s  Pants=%-12s",
            tostring(d.Head), tostring(d.Shirt), tostring(d.Pants)))
        w(string.format("    Face=%-12s  GraphicTShirt=%s",
            tostring(d.Face), tostring(d.GraphicTShirt)))
        w(string.format("    HairAcc=%-10s  FaceAcc=%s",
            tostring(d.HairAccessory), tostring(d.FaceAccessory)))
        w(string.format("    IdleAnim=%-10s  RunAnim=%s",
            tostring(d.IdleAnimation), tostring(d.RunAnimation)))
        w(string.format("    WalkAnim=%-10s  JumpAnim=%s",
            tostring(d.WalkAnimation), tostring(d.JumpAnimation)))
        w(string.format("    BodyScale=%.2f  HeadScale=%.2f  Height=%.2f  Width=%.2f",
            d.BodyTypeScale or 0, d.HeadScale or 0, d.HeightScale or 0, d.WidthScale or 0))
        w("")
    end

    w("── TENUES OBJETS ("..#dump.tenues..") ──────────────────────────────")
    for _, t in ipairs(dump.tenues) do
        local extra = ""
        if t.ShirtTemplate then extra = " tpl="..t.ShirtTemplate end
        if t.PantsTemplate  then extra = " tpl="..t.PantsTemplate  end
        if t.Graphic        then extra = " gfx="..t.Graphic        end
        w(string.format("  [%-16s] %-30s%s", t.class, t.name, extra))
        w(string.format("    @ %s", t.path))
    end

    w("")
    w("── ANIMATIONS ("..#dump.animations..") ───────────────────────────────")
    for _, a in ipairs(dump.animations) do
        w(string.format("  %-30s  %s", a.name, a.AnimationId))
    end

    w("")
    w("── TOOLS ("..#dump.tools..") ──────────────────────────────────────")
    for _, t in ipairs(dump.tools) do
        local extra = t.remote and "  remote="..t.remote or ""
        w("  "..t.name.."  @ "..t.path..extra)
    end

    w("")
    w("── MISC ("..#dump.misc..") ──────────────────────────────────────")
    for _, m in ipairs(dump.misc) do
        local val = m.value and (" = "..m.value) or ""
        local pos = m.pos or ""
        w(string.format("  %-30s%s%s", m.name, val, pos))
    end

    w("")
    w("── JSON RAW ───────────────────────────────────────────")
    local ok, json = pcall(function()
        return HttpService:JSONEncode({
            meta=dump.meta, remotes=dump.remotes, timers=dump.timers,
            tenues=dump.tenues, animations=dump.animations,
            tools=dump.tools, misc=dump.misc, humanoidDesc=dump.humanoidDesc
        })
    end)
    if ok then w(json) else w("JSON encode error: "..tostring(json)) end

    local content = table.concat(lines, "\n")
    local writeOk, err = pcall(function()
        writefile("dump_sauvagerie.txt", content)
    end)
    if writeOk then
        logOk("Fichier écrit: dump_sauvagerie.txt")
        logOk("Taille: "..string.format("%.1f KB", #content/1024))
    else
        logWarn("writefile error: "..tostring(err))
        -- fallback clipboard
        pcall(function() setclipboard(content) end)
        logWarn("Contenu copié dans le presse-papier à la place.")
    end

    setProgress(1.0)
    setStatus("✅ Dump terminé — "..#dump.remotes.." remotes · "..#dump.humanoidDesc.." descs")
    dlBtn.Visible = true
    dlBtn.MouseButton1Click:Connect(function()
        -- re-copy path to clipboard
        pcall(function() setclipboard("dump_sauvagerie.txt") end)
        logOk("Chemin copié: dump_sauvagerie.txt")
    end)
end

-- ============================================================
--  PIPELINE
-- ============================================================
task.spawn(function()
    task.wait(0.3)
    local steps = {
        {fn=stepMeta,       label="Métadonnées"},
        {fn=stepRemotes,    label="Remotes"},
        {fn=stepTimers,     label="Timers"},
        {fn=stepTenues,     label="Tenues"},
        {fn=stepAnimations, label="Animations"},
        {fn=stepMisc,       label="Misc"},
        {fn=stepWrite,      label="Écriture"},
    }
    for i, s in ipairs(steps) do
        log(string.format("[%d/%d] %s", i, #steps, s.label),
            Color3.fromRGB(255,180,100))
        local ok, err = pcall(s.fn)
        if not ok then
            logWarn("Erreur étape "..s.label..": "..tostring(err))
        end
        task.wait(0.1)
    end
end)
