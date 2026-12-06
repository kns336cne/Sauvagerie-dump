-- SAUVAGERIE DUMP · Delta iOS · clipboard + affichage
local RS  = game:GetService("ReplicatedStorage")
local WS  = game:GetService("Workspace")
local PLR = game:GetService("Players").LocalPlayer
local CG  = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")

if CG:FindFirstChild("SDump") then CG:FindFirstChild("SDump"):Destroy() end
local sg = Instance.new("ScreenGui",CG)
sg.Name="SDump" sg.IgnoreGuiInset=true sg.ResetOnSpawn=false

-- Fenêtre
local f=Instance.new("Frame",sg)
f.Size=UDim2.new(0,350,0,500) f.Position=UDim2.new(0.5,-175,0.5,-250)
f.BackgroundColor3=Color3.fromRGB(14,8,20) f.BorderSizePixel=0 f.Active=true
Instance.new("UICorner",f).CornerRadius=UDim.new(0,12)
local us=Instance.new("UIStroke",f) us.Color=Color3.fromRGB(220,50,140) us.Thickness=2

-- Header
local hdr=Instance.new("Frame",f)
hdr.Size=UDim2.new(1,0,0,42) hdr.BackgroundColor3=Color3.fromRGB(180,30,100) hdr.BorderSizePixel=0
Instance.new("UICorner",hdr).CornerRadius=UDim.new(0,12)
Instance.new("Frame",hdr).Size=UDim2.new(1,0,0,12)
local hfix=hdr:FindFirstChildOfClass("Frame")
hfix.Position=UDim2.new(0,0,1,-12) hfix.BackgroundColor3=Color3.fromRGB(180,30,100) hfix.BorderSizePixel=0
local hl=Instance.new("TextLabel",hdr)
hl.Size=UDim2.new(1,0,1,0) hl.BackgroundTransparency=1
hl.Text="⚔ SAUVAGERIE DUMP · iOS"
hl.TextColor3=Color3.fromRGB(255,255,255) hl.Font=Enum.Font.GothamBold hl.TextSize=15

-- Status
local sl=Instance.new("TextLabel",f)
sl.Size=UDim2.new(1,-16,0,20) sl.Position=UDim2.new(0,8,0,48)
sl.BackgroundTransparency=1 sl.Text="Lancement..."
sl.TextColor3=Color3.fromRGB(255,180,220) sl.Font=Enum.Font.GothamBold
sl.TextSize=12 sl.TextXAlignment=Enum.TextXAlignment.Left

-- Barre
local bg=Instance.new("Frame",f)
bg.Size=UDim2.new(1,-16,0,6) bg.Position=UDim2.new(0,8,0,70)
bg.BackgroundColor3=Color3.fromRGB(40,20,55) bg.BorderSizePixel=0
Instance.new("UICorner",bg).CornerRadius=UDim.new(0,4)
local bf=Instance.new("Frame",bg)
bf.Size=UDim2.new(0,0,1,0) bf.BackgroundColor3=Color3.fromRGB(255,90,170) bf.BorderSizePixel=0
Instance.new("UICorner",bf).CornerRadius=UDim.new(0,4)

-- ScrollingFrame résultat
local scroll=Instance.new("ScrollingFrame",f)
scroll.Size=UDim2.new(1,-16,1,-160) scroll.Position=UDim2.new(0,8,0,84)
scroll.BackgroundColor3=Color3.fromRGB(18,10,26) scroll.BorderSizePixel=0
scroll.ScrollBarThickness=3 scroll.ScrollBarImageColor3=Color3.fromRGB(220,50,140)
scroll.CanvasSize=UDim2.new(0,0,0,0) scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
Instance.new("UICorner",scroll).CornerRadius=UDim.new(0,8)
local spad=Instance.new("UIPadding",scroll)
spad.PaddingLeft=UDim.new(0,6) spad.PaddingTop=UDim.new(0,4) spad.PaddingRight=UDim.new(0,4)
local slist=Instance.new("UIListLayout",scroll)
slist.FillDirection=Enum.FillDirection.Vertical slist.Padding=UDim.new(0,1)

-- Boutons
local function mkBtn(txt,col,px,pw)
    local b=Instance.new("TextButton",f)
    b.Size=UDim2.new(pw,0,0,34) b.Position=UDim2.new(px,px==0 and 8 or -pw*350-8+350,1,-44)
    b.BackgroundColor3=col b.Text=txt b.TextColor3=Color3.fromRGB(255,255,255)
    b.Font=Enum.Font.GothamBold b.TextSize=12 b.BorderSizePixel=0 b.AutoButtonColor=false
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
    return b
end

local btnCopy=Instance.new("TextButton",f)
btnCopy.Size=UDim2.new(0.48,-4,0,34) btnCopy.Position=UDim2.new(0,8,1,-44)
btnCopy.BackgroundColor3=Color3.fromRGB(80,180,100) btnCopy.Text="📋 Copier tout"
btnCopy.TextColor3=Color3.fromRGB(255,255,255) btnCopy.Font=Enum.Font.GothamBold
btnCopy.TextSize=12 btnCopy.BorderSizePixel=0 btnCopy.AutoButtonColor=false
Instance.new("UICorner",btnCopy).CornerRadius=UDim.new(0,8)

local btnClose=Instance.new("TextButton",f)
btnClose.Size=UDim2.new(0.48,-4,0,34) btnClose.Position=UDim2.new(0.52,-4,1,-44)
btnClose.BackgroundColor3=Color3.fromRGB(180,30,80) btnClose.Text="✕ Fermer"
btnClose.TextColor3=Color3.fromRGB(255,255,255) btnClose.Font=Enum.Font.GothamBold
btnClose.TextSize=12 btnClose.BorderSizePixel=0 btnClose.AutoButtonColor=false
Instance.new("UICorner",btnClose).CornerRadius=UDim.new(0,8)
btnClose.MouseButton1Click:Connect(function() sg:Destroy() end)

-- Drag
local dr,ds,dp=false,nil,nil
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

-- Helpers
local function status(t) sl.Text=t end
local function progress(p) bf.Size=UDim2.new(math.clamp(p,0,1),0,1,0) end

local COLORS={
    COMBAT = Color3.fromRGB(255,100,100),
    SKILL  = Color3.fromRGB(255,180,80),
    SKIN   = Color3.fromRGB(220,100,255),
    SHOP   = Color3.fromRGB(80,200,255),
    GUILD  = Color3.fromRGB(255,220,50),
    MOVE   = Color3.fromRGB(100,255,160),
    TIMER  = Color3.fromRGB(100,220,255),
    DESC   = Color3.fromRGB(255,150,220),
    STAT   = Color3.fromRGB(180,255,180),
    INFO   = Color3.fromRGB(180,180,200),
    HEAD   = Color3.fromRGB(255,90,170),
}

local out={}
local function addLine(txt, col)
    table.insert(out, txt)
    local lbl=Instance.new("TextLabel",scroll)
    lbl.Size=UDim2.new(1,0,0,14)
    lbl.BackgroundTransparency=1
    lbl.Text=txt
    lbl.TextColor3=col or COLORS.INFO
    lbl.Font=Enum.Font.Code
    lbl.TextSize=10
    lbl.TextXAlignment=Enum.TextXAlignment.Left
    lbl.TextTruncate=Enum.TextTruncate.AtEnd
    -- auto scroll
    scroll.CanvasPosition=Vector2.new(0, math.max(0, slist.AbsoluteContentSize.Y - scroll.AbsoluteSize.Y))
end

local function sep(title)
    addLine("── "..title.." "..string.rep("─",math.max(0,30-#title)), COLORS.HEAD)
end

-- Scan synchrone
local rc,tc,dc=0,0,0
local function scanNode(root,path,depth)
    if depth>6 then return end
    local ok,ch=pcall(function() return root:GetChildren() end)
    if not ok then return end
    for _,o in ipairs(ch) do
        local fp=path.."."..o.Name
        local nl=o.Name:lower()
        if o:IsA("RemoteEvent") or o:IsA("RemoteFunction") then
            rc+=1
            local tag,col="OTHER",COLORS.INFO
            if nl:find("attack") or nl:find("hit") or nl:find("damage") then tag="COMBAT" col=COLORS.COMBAT
            elseif nl:find("skill") or nl:find("ability") or nl:find("spell") then tag="SKILL" col=COLORS.SKILL
            elseif nl:find("skin") or nl:find("outfit") or nl:find("tenue") then tag="SKIN" col=COLORS.SKIN
            elseif nl:find("shop") or nl:find("buy") or nl:find("chest") then tag="SHOP" col=COLORS.SHOP
            elseif nl:find("guild") or nl:find("war") or nl:find("raid") then tag="GUILD" col=COLORS.GUILD
            elseif nl:find("tele") or nl:find("spawn") or nl:find("zone") then tag="MOVE" col=COLORS.MOVE end
            addLine(string.format("[%-6s] %s",tag,fp), col)
        elseif (o:IsA("IntValue") or o:IsA("NumberValue")) and
               (nl:find("time") or nl:find("timer") or nl:find("score")
               or nl:find("kill") or nl:find("point") or nl:find("left")) then
            tc+=1
            addLine(string.format("[TIMER ] %s = %s",o.Name,tostring(o.Value)), COLORS.TIMER)
        elseif o:IsA("Shirt") or o:IsA("Pants") or o:IsA("ShirtGraphic") or o:IsA("Accessory") then
            dc+=1
            local tpl=o:IsA("Shirt") and o.ShirtTemplate
                   or o:IsA("Pants") and o.PantsTemplate
                   or o:IsA("ShirtGraphic") and o.Graphic or ""
            addLine(string.format("[%-12s] %s  %s",o.ClassName,o.Name,tpl), COLORS.SKIN)
        end
        scanNode(o,fp,depth+1)
    end
end

task.spawn(function()
    task.wait(0.3)

    -- Meta
    status("📋 Meta...") progress(0.05)
    sep("META")
    addLine("Player: "..PLR.Name.." | UserId: "..PLR.UserId)
    addLine("PlaceId: "..tostring(game.PlaceId))
    addLine("Date: "..os.date("%Y-%m-%d %H:%M:%S"))

    -- Scan
    status("🔌 Scan RS + WS...") progress(0.10)
    sep("REMOTES + TIMERS")
    scanNode(RS,"RS",0)
    scanNode(WS,"WS",0)
    progress(0.55)

    -- Descriptions
    status("👕 HumanoidDesc...") progress(0.60)
    sep("HUMANOID DESCRIPTIONS")
    local function dumpDesc(name,hum)
        local ok,d=pcall(function() return hum:GetAppliedDescription() end)
        if not ok or not d then return end
        dc+=1
        addLine("["..name.."]", COLORS.DESC)
        addLine(string.format("  Head=%-8s Shirt=%-8s Pants=%s",d.Head,d.Shirt,d.Pants), COLORS.DESC)
        addLine(string.format("  Face=%-8s Graphic=%s",d.Face,d.GraphicTShirt), COLORS.DESC)
        addLine(string.format("  Hair=%-8s Back=%-8s Front=%s",d.HairAccessory,d.BackAccessory,d.FrontAccessory), COLORS.DESC)
        addLine(string.format("  Idle=%-8s Run=%-8s Walk=%s",d.IdleAnimation,d.RunAnimation,d.WalkAnimation), COLORS.DESC)
        addLine(string.format("  Jump=%-8s Climb=%s",d.JumpAnimation,d.ClimbAnimation), COLORS.DESC)
        addLine(string.format("  Scale: body=%.2f head=%.2f h=%.2f w=%.2f",
            d.BodyTypeScale,d.HeadScale,d.HeightScale,d.WidthScale), COLORS.DESC)
    end
    local lc=PLR.Character
    if lc then local h=lc:FindFirstChildOfClass("Humanoid") if h then dumpDesc("LocalPlayer",h) end end
    for _,p in ipairs(game:GetService("Players"):GetPlayers()) do
        if p~=PLR then
            local c=p.Character
            if c then local h=c:FindFirstChildOfClass("Humanoid") if h then dumpDesc(p.Name,h) end end
        end
    end
    progress(0.75)

    -- Leaderstats
    status("📊 Leaderstats...") progress(0.78)
    sep("LEADERSTATS")
    local ls=PLR:FindFirstChild("leaderstats")
    if ls then
        for _,v in ipairs(ls:GetChildren()) do
            addLine(string.format("  %-18s = %s",v.Name,tostring(v.Value)), COLORS.STAT)
        end
    else addLine("  (aucun)", COLORS.INFO) end

    -- Backpack
    status("🔧 Backpack...") progress(0.83)
    sep("TOOLS")
    local bp=PLR.Backpack
    if bp then
        for _,t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then
                addLine("  TOOL: "..t.Name, COLORS.SKILL)
                for _,c in ipairs(t:GetDescendants()) do
                    if c:IsA("RemoteEvent") or c:IsA("RemoteFunction") then
                        addLine("    remote: "..c.Name, COLORS.COMBAT) end
                end
            end
        end
    end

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
                if p then pos=" ≈"..tostring(p.Position) end end
            addLine("  "..o.ClassName.." | "..o.Name..pos, COLORS.MOVE)
        end
    end

    -- Résumé
    progress(1.0)
    sep("TOTAL")
    addLine(string.format("  Remotes: %d  |  Timers: %d  |  Descs: %d",rc,tc,dc), COLORS.HEAD)
    status("✅ Terminé · appuie sur Copier tout")

    -- Bouton copier
    local fullText=table.concat(out,"\n")
    btnCopy.MouseButton1Click:Connect(function()
        pcall(function() setclipboard(fullText) end)
        btnCopy.Text="✅ Copié !"
        btnCopy.BackgroundColor3=Color3.fromRGB(50,140,70)
        task.delay(2, function()
            btnCopy.Text="📋 Copier tout"
            btnCopy.BackgroundColor3=Color3.fromRGB(80,180,100)
        end)
    end)
end)
