-- SAUVAGERIE DUMP RAPIDE · Delta Mobile · SANS YIELD
local RS  = game:GetService("ReplicatedStorage")
local WS  = game:GetService("Workspace")
local PLR = game:GetService("Players").LocalPlayer
local CG  = game:GetService("CoreGui")

if CG:FindFirstChild("SDump") then CG:FindFirstChild("SDump"):Destroy() end
local sg = Instance.new("ScreenGui",CG)
sg.Name="SDump" sg.IgnoreGuiInset=true sg.ResetOnSpawn=false

local f = Instance.new("Frame",sg)
f.Size=UDim2.new(0,340,0,220) f.Position=UDim2.new(0.5,-170,0.5,-110)
f.BackgroundColor3=Color3.fromRGB(14,8,20) f.BorderSizePixel=0 f.Active=true
Instance.new("UICorner",f).CornerRadius=UDim.new(0,10)
local us=Instance.new("UIStroke",f) us.Color=Color3.fromRGB(220,50,140) us.Thickness=2

local hdr=Instance.new("Frame",f)
hdr.Size=UDim2.new(1,0,0,38) hdr.BackgroundColor3=Color3.fromRGB(180,30,100) hdr.BorderSizePixel=0
Instance.new("UICorner",hdr).CornerRadius=UDim.new(0,10)
local hfix=Instance.new("Frame",hdr)
hfix.Size=UDim2.new(1,0,0,10) hfix.Position=UDim2.new(0,0,1,-10)
hfix.BackgroundColor3=Color3.fromRGB(180,30,100) hfix.BorderSizePixel=0
local hl=Instance.new("TextLabel",hdr)
hl.Size=UDim2.new(1,0,1,0) hl.BackgroundTransparency=1
hl.Text="⚔ SAUVAGERIE DUMP" hl.TextColor3=Color3.fromRGB(255,255,255)
hl.Font=Enum.Font.GothamBold hl.TextSize=15

local sl=Instance.new("TextLabel",f)
sl.Size=UDim2.new(1,-16,0,20) sl.Position=UDim2.new(0,8,0,44)
sl.BackgroundTransparency=1 sl.Text="En attente..."
sl.TextColor3=Color3.fromRGB(255,180,220) sl.Font=Enum.Font.GothamBold
sl.TextSize=12 sl.TextXAlignment=Enum.TextXAlignment.Left

local bg=Instance.new("Frame",f)
bg.Size=UDim2.new(1,-16,0,7) bg.Position=UDim2.new(0,8,0,68)
bg.BackgroundColor3=Color3.fromRGB(40,20,55) bg.BorderSizePixel=0
Instance.new("UICorner",bg).CornerRadius=UDim.new(0,4)
local bf=Instance.new("Frame",bg)
bf.Size=UDim2.new(0,0,1,0) bf.BackgroundColor3=Color3.fromRGB(255,90,170) bf.BorderSizePixel=0
Instance.new("UICorner",bf).CornerRadius=UDim.new(0,4)

local ll=Instance.new("TextLabel",f)
ll.Size=UDim2.new(1,-16,0,90) ll.Position=UDim2.new(0,8,0,82)
ll.BackgroundColor3=Color3.fromRGB(20,10,28) ll.BorderSizePixel=0
ll.Text="" ll.TextColor3=Color3.fromRGB(200,200,200)
ll.Font=Enum.Font.Code ll.TextSize=11
ll.TextXAlignment=Enum.TextXAlignment.Left ll.TextYAlignment=Enum.TextYAlignment.Top
ll.TextWrapped=true ll.ClipsDescendants=true
Instance.new("UICorner",ll).CornerRadius=UDim.new(0,6)
local lpad=Instance.new("UIPadding",ll)
lpad.PaddingLeft=UDim.new(0,4) lpad.PaddingTop=UDim.new(0,3)

local db=Instance.new("TextButton",f)
db.Size=UDim2.new(1,-16,0,30) db.Position=UDim2.new(0,8,1,-38)
db.BackgroundColor3=Color3.fromRGB(60,30,80) db.Text="⏳ Dump en cours..."
db.TextColor3=Color3.fromRGB(255,255,255) db.Font=Enum.Font.GothamBold
db.TextSize=13 db.BorderSizePixel=0 db.AutoButtonColor=false
Instance.new("UICorner",db).CornerRadius=UDim.new(0,8)

-- Drag
local dr,ds,dp=false,nil,nil
local UIS=game:GetService("UserInputService")
hdr.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
        dr=true ds=i.Position dp=f.Position end end)
UIS.InputChanged:Connect(function(i)
    if dr and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then
        local d=i.Position-ds
        f.Position=UDim2.new(dp.X.Scale,dp.X.Offset+d.X,dp.Y.Scale,dp.Y.Offset+d.Y) end end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
        dr=false end end)

-- Helpers UI
local logs={}
local function status(t) sl.Text=t end
local function progress(p) bf.Size=UDim2.new(math.clamp(p,0,1),0,1,0) end
local function addLog(t)
    table.insert(logs,t) if #logs>7 then table.remove(logs,1) end
    ll.Text=table.concat(logs,"\n") end

-- Données
local out={} local rc,tc,dc=0,0,0
local function w(s) table.insert(out,s) end

-- Scan SYNCHRONE — aucun yield
local function scanNode(root,path,depth)
    if depth>6 then return end
    local ok,ch=pcall(function() return root:GetChildren() end)
    if not ok then return end
    for _,o in ipairs(ch) do
        local fp=path.."."..o.Name
        local nl=o.Name:lower()
        if o:IsA("RemoteEvent") or o:IsA("RemoteFunction") then
            rc+=1
            local tag="OTHER"
            if nl:find("attack") or nl:find("hit") or nl:find("damage") then tag="COMBAT"
            elseif nl:find("skill") or nl:find("ability") or nl:find("spell") then tag="SKILL"
            elseif nl:find("skin") or nl:find("outfit") or nl:find("tenue") then tag="SKIN"
            elseif nl:find("shop") or nl:find("buy") or nl:find("chest") then tag="SHOP"
            elseif nl:find("guild") or nl:find("war") or nl:find("raid") then tag="GUILD"
            elseif nl:find("tele") or nl:find("spawn") or nl:find("zone") then tag="MOVE" end
            w(string.format("[REMOTE][%-6s] %s",tag,fp))
            if tag~="OTHER" then addLog("🔌 "..tag.." "..o.Name) end
        elseif (o:IsA("IntValue") or o:IsA("NumberValue")) and
               (nl:find("time") or nl:find("timer") or nl:find("score")
               or nl:find("kill") or nl:find("point") or nl:find("left")) then
            tc+=1
            w(string.format("[TIMER ] %-28s = %-10s @ %s",o.Name,tostring(o.Value),fp))
            addLog("⏱ "..o.Name.."="..tostring(o.Value))
        elseif o:IsA("Shirt") or o:IsA("Pants") or o:IsA("ShirtGraphic") or o:IsA("Accessory") then
            dc+=1
            local tpl=o:IsA("Shirt") and o.ShirtTemplate
                   or o:IsA("Pants") and o.PantsTemplate
                   or o:IsA("ShirtGraphic") and o.Graphic or ""
            w(string.format("[TENUE][%-12s] %-22s %s",o.ClassName,o.Name,tpl))
            addLog("👕 "..o.ClassName.." "..o.Name)
        end
        scanNode(o,fp,depth+1)
    end
end

task.spawn(function()
    task.wait(0.2)

    -- Meta
    status("📋 Meta...") progress(0.05)
    w("=== SAUVAGERIE GUILD WARS DUMP ===")
    w("Date: "..os.date("%Y-%m-%d %H:%M:%S"))
    w("Player: "..PLR.Name.." | UserId: "..PLR.UserId)
    w("PlaceId: "..game.PlaceId)
    w("")

    -- Remotes + valeurs (synchrone)
    status("🔌 Scan RS + WS...") progress(0.15)
    w("=== REMOTES + TIMERS ===")
    scanNode(RS,"RS",0)
    scanNode(WS,"WS",0)
    w("")
    progress(0.55)

    -- HumanoidDescription
    status("👕 HumanoidDesc...") progress(0.60)
    w("=== HUMANOID DESCRIPTIONS ===")
    local function dumpDesc(name,hum)
        local ok,d=pcall(function() return hum:GetAppliedDescription() end)
        if not ok or not d then return end
        dc+=1
        w("["..name.."]")
        w(string.format("  Head=%-10s Shirt=%-10s Pants=%s",d.Head,d.Shirt,d.Pants))
        w(string.format("  Face=%-10s GraphicTShirt=%s",d.Face,d.GraphicTShirt))
        w(string.format("  Hair=%-10s Back=%-10s Front=%s",d.HairAccessory,d.BackAccessory,d.FrontAccessory))
        w(string.format("  Idle=%-10s Run=%-10s Walk=%s",d.IdleAnimation,d.RunAnimation,d.WalkAnimation))
        w(string.format("  Jump=%-10s Climb=%s",d.JumpAnimation,d.ClimbAnimation))
        w(string.format("  BodyScale=%.2f HeadScale=%.2f Height=%.2f Width=%.2f",
            d.BodyTypeScale,d.HeadScale,d.HeightScale,d.WidthScale))
        addLog("👕 Desc "..name)
    end
    local lc=PLR.Character
    if lc then local h=lc:FindFirstChildOfClass("Humanoid") if h then dumpDesc("LocalPlayer",h) end end
    for _,p in ipairs(game:GetService("Players"):GetPlayers()) do
        if p~=PLR then
            local c=p.Character
            if c then local h=c:FindFirstChildOfClass("Humanoid") if h then dumpDesc(p.Name,h) end end
        end
    end
    w("")
    progress(0.75)

    -- Leaderstats
    status("📊 Leaderstats...") progress(0.78)
    w("=== LEADERSTATS ===")
    local ls=PLR:FindFirstChild("leaderstats")
    if ls then
        for _,v in ipairs(ls:GetChildren()) do
            w(string.format("  %-20s = %s",v.Name,tostring(v.Value)))
            addLog("📊 "..v.Name.."="..tostring(v.Value))
        end
    else w("  (aucun)") end
    w("")

    -- Backpack
    status("🔧 Backpack...") progress(0.83)
    w("=== TOOLS / BACKPACK ===")
    local bp=PLR.Backpack
    if bp then
        for _,t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then
                w("  TOOL: "..t.Name)
                for _,c in ipairs(t:GetDescendants()) do
                    if c:IsA("RemoteEvent") or c:IsA("RemoteFunction") then
                        w("    remote: "..c.Name) addLog("🔧 "..t.Name.."."..c.Name) end
                end
            end
        end
    end
    w("")

    -- WS notable
    status("🗺 Workspace...") progress(0.88)
    w("=== WORKSPACE NOTABLE ===")
    for _,o in ipairs(WS:GetChildren()) do
        local nl=o.Name:lower()
        if nl:find("guild") or nl:find("zone") or nl:find("spawn") or nl:find("base")
        or nl:find("flag") or nl:find("capture") or nl:find("timer") or nl:find("war") then
            local pos=""
            if o:IsA("BasePart") then pos=" pos="..tostring(o.Position)
            elseif o:IsA("Model") then
                local p=o:FindFirstChildOfClass("BasePart")
                if p then pos=" pos≈"..tostring(p.Position) end end
            w("  "..o.ClassName.." | "..o.Name..pos)
            addLog("🗺 "..o.Name)
        end
    end
    w("")
    w(string.format("=== TOTAL: %d remotes | %d timers | %d descs ===",rc,tc,dc))

    -- Écriture
    status("💾 Écriture fichier...") progress(0.95)
    local content=table.concat(out,"\n")
    local ok,err=pcall(function() writefile("dump_sauvagerie.txt",content) end)
    progress(1.0)
    if ok then
        addLog("✅ dump_sauvagerie.txt écrit")
        status("✅ OK · "..rc.." remotes · "..dc.." descs")
        db.Text="📁 Envoie dump_sauvagerie.txt"
        db.BackgroundColor3=Color3.fromRGB(80,180,100)
    else
        pcall(function() setclipboard(content) end)
        addLog("⚠ writefile fail → clipboard")
        status("⚠ Copié presse-papier")
        db.Text="📋 Contenu dans presse-papier"
        db.BackgroundColor3=Color3.fromRGB(200,120,30)
    end

    db.MouseButton1Click:Connect(function()
        pcall(function() setclipboard("dump_sauvagerie.txt") end)
    end)
end)
