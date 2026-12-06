-- SAUVAGERIE DUMP · Delta iOS · UI réactive + clipboard auto
local RS  = game:GetService("ReplicatedStorage")
local WS  = game:GetService("Workspace")
local PLR = game:GetService("Players").LocalPlayer
local CG  = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")

if CG:FindFirstChild("SDump") then CG:FindFirstChild("SDump"):Destroy() end
local sg = Instance.new("ScreenGui", CG)
sg.Name="SDump" sg.IgnoreGuiInset=true sg.ResetOnSpawn=false sg.DisplayOrder=999

-- Fenêtre
local f = Instance.new("Frame", sg)
f.Size=UDim2.new(0,340,0,480)
f.Position=UDim2.new(0.5,-170,0.5,-240)
f.BackgroundColor3=Color3.fromRGB(14,8,20)
f.BorderSizePixel=0 f.Active=true f.ZIndex=100
Instance.new("UICorner",f).CornerRadius=UDim.new(0,12)
Instance.new("UIStroke",f).Color=Color3.fromRGB(220,50,140)
f:FindFirstChildOfClass("UIStroke").Thickness=2

-- Header draggable
local hdr=Instance.new("Frame",f)
hdr.Size=UDim2.new(1,0,0,44) hdr.BackgroundColor3=Color3.fromRGB(180,30,100)
hdr.BorderSizePixel=0 hdr.ZIndex=101
Instance.new("UICorner",hdr).CornerRadius=UDim.new(0,12)
-- fix coins bas header
local hfix=Instance.new("Frame",hdr)
hfix.Size=UDim2.new(1,0,0,12) hfix.Position=UDim2.new(0,0,1,-12)
hfix.BackgroundColor3=Color3.fromRGB(180,30,100) hfix.BorderSizePixel=0 hfix.ZIndex=101

local hl=Instance.new("TextLabel",hdr)
hl.Size=UDim2.new(1,-10,1,0) hl.Position=UDim2.new(0,10,0,0)
hl.BackgroundTransparency=1 hl.Text="⚔ SAUVAGERIE DUMP"
hl.TextColor3=Color3.fromRGB(255,255,255) hl.Font=Enum.Font.GothamBold
hl.TextSize=16 hl.TextXAlignment=Enum.TextXAlignment.Left hl.ZIndex=102

-- Drag
local dr,ds,dp=false
hdr.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
        dr=true ds=i.Position dp=f.Position end end)
UIS.InputChanged:Connect(function(i)
    if dr then
        local d=i.Position-ds
        f.Position=UDim2.new(dp.X.Scale,dp.X.Offset+d.X,dp.Y.Scale,dp.Y.Offset+d.Y) end end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
        dr=false end end)

-- Status
local sl=Instance.new("TextLabel",f)
sl.Size=UDim2.new(1,-16,0,18) sl.Position=UDim2.new(0,8,0,50)
sl.BackgroundTransparency=1 sl.Text="⏳ Démarrage..."
sl.TextColor3=Color3.fromRGB(255,180,220) sl.Font=Enum.Font.GothamBold
sl.TextSize=12 sl.TextXAlignment=Enum.TextXAlignment.Left sl.ZIndex=101

-- Barre
local bg=Instance.new("Frame",f)
bg.Size=UDim2.new(1,-16,0,7) bg.Position=UDim2.new(0,8,0,70)
bg.BackgroundColor3=Color3.fromRGB(40,20,55) bg.BorderSizePixel=0 bg.ZIndex=101
Instance.new("UICorner",bg).CornerRadius=UDim.new(0,4)
local bf=Instance.new("Frame",bg)
bf.Size=UDim2.new(0,0,1,0) bf.BackgroundColor3=Color3.fromRGB(255,90,170)
bf.BorderSizePixel=0 bf.ZIndex=102
Instance.new("UICorner",bf).CornerRadius=UDim.new(0,4)

-- Zone texte scrollable
local scroll=Instance.new("ScrollingFrame",f)
scroll.Size=UDim2.new(1,-16,1,-150) scroll.Position=UDim2.new(0,8,0,84)
scroll.BackgroundColor3=Color3.fromRGB(18,10,26) scroll.BorderSizePixel=0
scroll.ScrollBarThickness=4 scroll.ScrollBarImageColor3=Color3.fromRGB(220,50,140)
scroll.CanvasSize=UDim2.new(0,0,0,0) scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
scroll.ZIndex=101
Instance.new("UICorner",scroll).CornerRadius=UDim.new(0,8)
local spad=Instance.new("UIPadding",scroll)
spad.PaddingLeft=UDim.new(0,5) spad.PaddingTop=UDim.new(0,4) spad.PaddingRight=UDim.new(0,4)
local slist=Instance.new("UIListLayout",scroll)
slist.FillDirection=Enum.FillDirection.Vertical slist.Padding=UDim.new(0,1)

-- BOUTON COPIER — grand, visible, en bas
local btnCopy=Instance.new("TextButton",f)
btnCopy.Size=UDim2.new(1,-16,0,42) btnCopy.Position=UDim2.new(0,8,1,-96)
btnCopy.BackgroundColor3=Color3.fromRGB(80,180,100)
btnCopy.Text="📋 COPIER TOUT (presse-papier)"
btnCopy.TextColor3=Color3.fromRGB(255,255,255) btnCopy.Font=Enum.Font.GothamBold
btnCopy.TextSize=14 btnCopy.BorderSizePixel=0 btnCopy.AutoButtonColor=false
btnCopy.ZIndex=110
Instance.new("UICorner",btnCopy).CornerRadius=UDim.new(0,10)
Instance.new("UIStroke",btnCopy).Color=Color3.fromRGB(50,220,80)
btnCopy:FindFirstChildOfClass("UIStroke").Thickness=2

local btnClose=Instance.new("TextButton",f)
btnClose.Size=UDim2.new(1,-16,0,36) btnClose.Position=UDim2.new(0,8,1,-46)
btnClose.BackgroundColor3=Color3.fromRGB(160,30,60)
btnClose.Text="✕  Fermer"
btnClose.TextColor3=Color3.fromRGB(255,255,255) btnClose.Font=Enum.Font.GothamBold
btnClose.TextSize=13 btnClose.BorderSizePixel=0 btnClose.AutoButtonColor=false btnClose.ZIndex=110
Instance.new("UICorner",btnClose).CornerRadius=UDim.new(0,10)
btnClose.MouseButton1Click:Connect(function() sg:Destroy() end)

-- Helpers
local function status(t) sl.Text=t end
local function progress(p)
    bf.Size=UDim2.new(math.clamp(p,0,1),0,1,0)
end
local function autoScroll()
    scroll.CanvasPosition=Vector2.new(0,
        math.max(0, slist.AbsoluteContentSize.Y - scroll.AbsoluteSize.Y))
end

local PINK=Color3.fromRGB(255,90,170)
local function addLine(txt,col)
    local lbl=Instance.new("TextLabel",scroll)
    lbl.Size=UDim2.new(1,0,0,13) lbl.BackgroundTransparency=1
    lbl.Text=txt lbl.TextColor3=col or Color3.fromRGB(190,190,210)
    lbl.Font=Enum.Font.Code lbl.TextSize=10
    lbl.TextXAlignment=Enum.TextXAlignment.Left
    lbl.TextTruncate=Enum.TextTruncate.AtEnd lbl.ZIndex=102
    autoScroll()
end
local function sep(t) addLine("── "..t.." "..string.rep("─",math.max(0,28-#t)), PINK) end

-- Données
local out={} local rc,tc,dc=0,0,0
local function w(s) table.insert(out,s) end
local function wl(s,col) w(s) addLine(s,col) end

-- Collecte tous les enfants d'un nœud dans une liste plate
-- puis on les traite chunk par chunk avec task.wait() entre chunks
-- → UI jamais gelée
local function collectAll(root, path, depth, result)
    if depth>6 then return end
    local ok,ch=pcall(function() return root:GetChildren() end)
    if not ok then return end
    for _,o in ipairs(ch) do
        table.insert(result, {obj=o, path=path.."."..o.Name, depth=depth})
        collectAll(o, path.."."..o.Name, depth+1, result)
    end
end

local function processChunks(nodes, onDone)
    local CHUNK=40  -- objets par frame
    local i=1
    local function step()
        local limit=math.min(i+CHUNK-1, #nodes)
        for j=i,limit do
            local n=nodes[j]
            local o=n.obj local fp=n.path
            local nl=o.Name:lower()
            if o:IsA("RemoteEvent") or o:IsA("RemoteFunction") then
                rc+=1
                local tag,col="OTHER",Color3.fromRGB(180,180,200)
                if nl:find("attack") or nl:find("hit") or nl:find("damage") then
                    tag="COMBAT" col=Color3.fromRGB(255,100,100)
                elseif nl:find("skill") or nl:find("ability") or nl:find("spell") then
                    tag="SKILL"  col=Color3.fromRGB(255,180,80)
                elseif nl:find("skin") or nl:find("outfit") or nl:find("tenue") then
                    tag="SKIN"   col=Color3.fromRGB(220,100,255)
                elseif nl:find("shop") or nl:find("buy") or nl:find("chest") then
                    tag="SHOP"   col=Color3.fromRGB(80,200,255)
                elseif nl:find("guild") or nl:find("war") or nl:find("raid") then
                    tag="GUILD"  col=Color3.fromRGB(255,220,50)
                elseif nl:find("tele") or nl:find("spawn") or nl:find("zone") then
                    tag="MOVE"   col=Color3.fromRGB(100,255,160) end
                wl(string.format("[%-6s] %s",tag,fp), col)
            elseif (o:IsA("IntValue") or o:IsA("NumberValue")) and
                   (nl:find("time") or nl:find("timer") or nl:find("score")
                   or nl:find("kill") or nl:find("point") or nl:find("left")) then
                tc+=1
                wl(string.format("[TIMER ] %s = %s",o.Name,tostring(o.Value)),
                    Color3.fromRGB(100,220,255))
            elseif o:IsA("Shirt") or o:IsA("Pants") or o:IsA("ShirtGraphic") or o:IsA("Accessory") then
                dc+=1
                local tpl=o:IsA("Shirt") and o.ShirtTemplate
                       or o:IsA("Pants") and o.PantsTemplate
                       or o:IsA("ShirtGraphic") and o.Graphic or ""
                wl(string.format("[%-12s] %s",o.ClassName,o.Name.." "..tpl),
                    Color3.fromRGB(220,100,255))
            end
        end
        i=limit+1
        if i>#nodes then onDone() return end
        progress(0.10 + 0.45*(i/#nodes))
        status(string.format("🔌 Scan... %d/%d", i, #nodes))
        task.wait()  -- yield UNE fois par chunk → UI réactive
        step()
    end
    step()
end

-- Pipeline principal
task.spawn(function()
    task.wait(0.3)

    -- Meta
    status("📋 Meta...") progress(0.03)
    sep("META")
    wl("Player: "..PLR.Name.." | UserId: "..PLR.UserId)
    wl("PlaceId: "..tostring(game.PlaceId))
    wl("Date: "..os.date("%Y-%m-%d %H:%M:%S"))
    w("")
    task.wait()

    -- Collecte plate
    status("📦 Collecte objets...") progress(0.08)
    sep("REMOTES + TIMERS + TENUES")
    local nodes={}
    collectAll(RS,"RS",0,nodes)
    collectAll(WS,"WS",0,nodes)
    addLine("  "..#nodes.." objets trouvés — traitement...",
        Color3.fromRGB(200,200,100))
    task.wait()

    -- Traitement par chunks
    processChunks(nodes, function()
        -- suite après scan
        w("")
        progress(0.60)
        task.wait()

        -- HumanoidDesc
        status("👕 Descriptions...") progress(0.65)
        sep("HUMANOID DESCRIPTIONS")
        local function dumpDesc(name,hum)
            local ok,d=pcall(function() return hum:GetAppliedDescription() end)
            if not ok or not d then return end
            dc+=1
            wl("["..name.."]", Color3.fromRGB(255,150,220))
            wl(string.format("  Head=%-8s Shirt=%-8s Pants=%s",d.Head,d.Shirt,d.Pants),
                Color3.fromRGB(255,150,220))
            wl(string.format("  Face=%-8s Graphic=%s",d.Face,d.GraphicTShirt),
                Color3.fromRGB(255,150,220))
            wl(string.format("  Hair=%-8s Back=%s",d.HairAccessory,d.BackAccessory),
                Color3.fromRGB(255,150,220))
            wl(string.format("  Idle=%-8s Run=%-8s Walk=%s",
                d.IdleAnimation,d.RunAnimation,d.WalkAnimation),
                Color3.fromRGB(255,150,220))
            wl(string.format("  Jump=%-8s Climb=%s",d.JumpAnimation,d.ClimbAnimation),
                Color3.fromRGB(255,150,220))
            wl(string.format("  Scale body=%.2f head=%.2f h=%.2f w=%.2f",
                d.BodyTypeScale,d.HeadScale,d.HeightScale,d.WidthScale),
                Color3.fromRGB(255,150,220))
        end
        local lc=PLR.Character
        if lc then
            local h=lc:FindFirstChildOfClass("Humanoid")
            if h then dumpDesc("LocalPlayer",h) end
        end
        task.wait()
        for _,p in ipairs(game:GetService("Players"):GetPlayers()) do
            if p~=PLR then
                local c=p.Character
                if c then
                    local h=c:FindFirstChildOfClass("Humanoid")
                    if h then dumpDesc(p.Name,h) end
                end
            end
            task.wait()
        end
        w("")
        progress(0.78)

        -- Leaderstats
        status("📊 Leaderstats...") progress(0.80)
        sep("LEADERSTATS")
        local ls=PLR:FindFirstChild("leaderstats")
        if ls then
            for _,v in ipairs(ls:GetChildren()) do
                wl(string.format("  %-18s = %s",v.Name,tostring(v.Value)),
                    Color3.fromRGB(180,255,180))
            end
        else wl("  (aucun)") end
        w("")
        task.wait()

        -- Backpack
        status("🔧 Tools...") progress(0.85)
        sep("TOOLS / BACKPACK")
        local bp=PLR.Backpack
        if bp then
            for _,t in ipairs(bp:GetChildren()) do
                if t:IsA("Tool") then
                    wl("  TOOL: "..t.Name, Color3.fromRGB(255,180,80))
                    for _,c in ipairs(t:GetDescendants()) do
                        if c:IsA("RemoteEvent") or c:IsA("RemoteFunction") then
                            wl("    remote: "..c.Name, Color3.fromRGB(255,100,100))
                        end
                    end
                end
            end
        end
        w("")
        task.wait()

        -- WS notable
        status("🗺 Workspace...") progress(0.90)
        sep("WORKSPACE NOTABLE")
        for _,o in ipairs(WS:GetChildren()) do
            local nl=o.Name:lower()
            if nl:find("guild") or nl:find("zone") or nl:find("spawn") or nl:find("base")
            or nl:find("flag") or nl:find("capture") or nl:find("timer") or nl:find("war") then
                local pos=""
                if o:IsA("BasePart") then pos=" "..tostring(o.Position)
                elseif o:IsA("Model") then
                    local p=o:FindFirstChildOfClass("BasePart")
                    if p then pos=" ≈"..tostring(p.Position) end
                end
                wl("  "..o.ClassName.." | "..o.Name..pos, Color3.fromRGB(100,255,160))
            end
        end
        w("")

        -- Résumé + clipboard auto
        progress(1.0)
        sep("RÉSUMÉ")
        wl(string.format("  Remotes: %d  Timers: %d  Descs: %d",rc,tc,dc), PINK)
        w("")

        local fullText=table.concat(out,"\n")

        -- Clipboard AUTOMATIQUE dès la fin
        local clipOk=pcall(function() setclipboard(fullText) end)

        if clipOk then
            status("✅ Fini ! Presse-papier rempli automatiquement")
            btnCopy.Text="✅ Déjà copié — appuie encore pour recopier"
            btnCopy.BackgroundColor3=Color3.fromRGB(50,160,80)
        else
            status("✅ Fini ! Appuie sur le bouton vert pour copier")
            btnCopy.Text="📋 COPIER TOUT → presse-papier"
            btnCopy.BackgroundColor3=Color3.fromRGB(80,180,100)
        end

        -- Bouton copier (toujours dispo)
        btnCopy.MouseButton1Click:Connect(function()
            pcall(function() setclipboard(fullText) end)
            local orig=btnCopy.Text
            btnCopy.Text="✅ Copié dans le presse-papier !"
            btnCopy.BackgroundColor3=Color3.fromRGB(40,130,60)
            task.delay(2,function()
                btnCopy.Text=orig
                btnCopy.BackgroundColor3=Color3.fromRGB(80,180,100)
            end)
        end)
    end)
end)