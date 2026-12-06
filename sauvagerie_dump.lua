-- SAUVAGERIE GUILD WARS | SERVER DUMP + REMOTE SPY
-- Colle ce script AVANT le cheat principal pour collecter toutes les infos manquantes
-- Output dans la console + fichier JSON

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer
local dump = {
    remotes = {},
    tools = {},
    npcs = {},
    players = {},
    workspace_values = {},
    replicated_values = {},
    remote_calls = {},
    humanoid_descriptions = {},
}

-- ═══════════════════════════════════════
--   1. DUMP TOUTES LES REMOTES DU JEU
-- ═══════════════════════════════════════

local function dumpRemotes(parent, path)
    path = path or parent.Name
    for _, obj in ipairs(parent:GetDescendants()) do
        local fullPath = obj:GetFullName()
        if obj:IsA("RemoteEvent") then
            table.insert(dump.remotes, {
                type = "RemoteEvent",
                name = obj.Name,
                path = fullPath,
                parent = obj.Parent.Name,
                parent_class = obj.Parent.ClassName,
            })
        elseif obj:IsA("RemoteFunction") then
            table.insert(dump.remotes, {
                type = "RemoteFunction",
                name = obj.Name,
                path = fullPath,
                parent = obj.Parent.Name,
                parent_class = obj.Parent.ClassName,
            })
        elseif obj:IsA("BindableEvent") then
            table.insert(dump.remotes, {
                type = "BindableEvent",
                name = obj.Name,
                path = fullPath,
            })
        end
    end
end

dumpRemotes(ReplicatedStorage)
dumpRemotes(Workspace)

-- ServerStorage inaccessible côté client, on skippe

-- ═══════════════════════════════════════
--   2. DUMP LES TOOLS EQUIPABLES + LEURS REMOTES
-- ═══════════════════════════════════════

local function dumpTools(parent, source)
    for _, obj in ipairs(parent:GetDescendants()) do
        if obj:IsA("Tool") then
            local toolData = {
                name = obj.Name,
                source = source,
                path = obj:GetFullName(),
                remotes = {},
                local_scripts = {},
                scripts = {},
                animations = {},
                values = {},
            }
            for _, child in ipairs(obj:GetDescendants()) do
                if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
                    table.insert(toolData.remotes, {
                        name = child.Name,
                        type = child.ClassName,
                        path = child:GetFullName(),
                    })
                elseif child:IsA("LocalScript") or child:IsA("Script") then
                    table.insert(toolData.local_scripts, {
                        name = child.Name,
                        class = child.ClassName,
                        disabled = child.Disabled,
                    })
                elseif child:IsA("Animation") then
                    table.insert(toolData.animations, {
                        name = child.Name,
                        id = child.AnimationId,
                    })
                elseif child:IsA("IntValue") or child:IsA("StringValue") or child:IsA("BoolValue") or child:IsA("NumberValue") then
                    table.insert(toolData.values, {
                        name = child.Name,
                        class = child.ClassName,
                        value = tostring(child.Value),
                    })
                end
            end
            table.insert(dump.tools, toolData)
        end
    end
end

-- Tools dans le backpack et le perso
dumpTools(LP.Backpack, "Backpack")
dumpTools(LP.Character or Workspace, "Character")
dumpTools(ReplicatedStorage, "ReplicatedStorage")

-- ═══════════════════════════════════════
--   3. DUMP LES NPC DU WORKSPACE
-- ═══════════════════════════════════════

for _, obj in ipairs(Workspace:GetDescendants()) do
    if obj:IsA("Model") then
        local hum = obj:FindFirstChildOfClass("Humanoid")
        local root = obj:FindFirstChild("HumanoidRootPart")
        if hum and root then
            -- Vérifie que c'est pas un joueur
            local isPlayer = false
            for _, p in ipairs(Players:GetPlayers()) do
                if p.Character == obj then isPlayer = true; break end
            end
            if not isPlayer then
                local npcData = {
                    name = obj.Name,
                    path = obj:GetFullName(),
                    health = hum.Health,
                    max_health = hum.MaxHealth,
                    position = {
                        x = math.floor(root.Position.X),
                        y = math.floor(root.Position.Y),
                        z = math.floor(root.Position.Z),
                    },
                    tags = {},
                    children_classes = {},
                    remotes = {},
                    values = {},
                }
                -- CollectionService tags
                local ok, tags = pcall(function()
                    return game:GetService("CollectionService"):GetTags(obj)
                end)
                if ok then npcData.tags = tags end

                -- Children classes pour identifier le type NPC
                for _, child in ipairs(obj:GetChildren()) do
                    table.insert(npcData.children_classes, child.ClassName .. ":" .. child.Name)
                    if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
                        table.insert(npcData.remotes, {name=child.Name, type=child.ClassName})
                    end
                    if child:IsA("IntValue") or child:IsA("StringValue") or child:IsA("NumberValue") or child:IsA("BoolValue") then
                        table.insert(npcData.values, {name=child.Name, value=tostring(child.Value)})
                    end
                end
                table.insert(dump.npcs, npcData)
            end
        end
    end
end

-- ═══════════════════════════════════════
--   4. DUMP LES VALEURS REPLICATEDSTORAGE
-- ═══════════════════════════════════════

local function dumpValues(parent, store)
    for _, obj in ipairs(parent:GetDescendants()) do
        if obj:IsA("IntValue") or obj:IsA("StringValue") or obj:IsA("NumberValue")
        or obj:IsA("BoolValue") or obj:IsA("ObjectValue") then
            table.insert(store, {
                name = obj.Name,
                class = obj.ClassName,
                path = obj:GetFullName(),
                value = typeof(obj.Value) == "Instance"
                    and (obj.Value and obj.Value:GetFullName() or "nil")
                    or tostring(obj.Value),
            })
        end
    end
end

dumpValues(ReplicatedStorage, dump.replicated_values)
dumpValues(Workspace, dump.workspace_values)

-- ═══════════════════════════════════════
--   5. DUMP HUMANOID DESCRIPTION DU PERSO
--      (pour reverse les tenues)
-- ═══════════════════════════════════════

local function dumpHumDesc(player)
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local ok, desc = pcall(function() return hum:GetAppliedDescription() end)
    if not ok or not desc then return end

    table.insert(dump.humanoid_descriptions, {
        player = player.Name,
        HatAccessory        = desc.HatAccessory,
        HairAccessory       = desc.HairAccessory,
        FaceAccessory       = desc.FaceAccessory,
        NeckAccessory       = desc.NeckAccessory,
        ShouldersAccessory  = desc.ShouldersAccessory,
        FrontAccessory      = desc.FrontAccessory,
        BackAccessory       = desc.BackAccessory,
        WaistAccessory      = desc.WaistAccessory,
        Shirt               = tostring(desc.Shirt),
        Pants               = tostring(desc.Pants),
        GraphicTShirt       = tostring(desc.GraphicTShirt),
        Face                = tostring(desc.Face),
        Head                = tostring(desc.Head),
        LeftArm             = tostring(desc.LeftArm),
        RightArm            = tostring(desc.RightArm),
        LeftLeg             = tostring(desc.LeftLeg),
        RightLeg            = tostring(desc.RightLeg),
        Torso               = tostring(desc.Torso),
        BodyTypeScale       = desc.BodyTypeScale,
        HeadScale           = desc.HeadScale,
        HeightScale         = desc.HeightScale,
        ProportionScale     = desc.ProportionScale,
        WidthScale          = desc.WidthScale,
    })
end

for _, p in ipairs(Players:GetPlayers()) do
    dumpHumDesc(p)
end

-- ═══════════════════════════════════════
--   6. REMOTE SPY EN TEMPS REEL
--      (intercepte tous les FireServer pendant 30s)
-- ═══════════════════════════════════════

local spyCalls = {}
local spyActive = true
local spyStart = tick()
local SPY_DURATION = 30 -- secondes

local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    local args = {...}

    if spyActive and (method == "FireServer" or method == "InvokeServer" or method == "Fire") then
        local callData = {
            method   = method,
            remote   = self:GetFullName(),
            remote_name = self.Name,
            class    = self.ClassName,
            time     = math.floor((tick() - spyStart) * 1000) / 1000,
            args     = {},
        }

        for i, arg in ipairs(args) do
            local t = typeof(arg)
            if t == "Instance" then
                callData.args[i] = "Instance:" .. arg:GetFullName()
            elseif t == "Vector3" then
                callData.args[i] = string.format("Vector3(%.2f,%.2f,%.2f)", arg.X, arg.Y, arg.Z)
            elseif t == "CFrame" then
                callData.args[i] = string.format("CFrame(%.2f,%.2f,%.2f)", arg.X, arg.Y, arg.Z)
            elseif t == "boolean" or t == "number" or t == "string" then
                callData.args[i] = tostring(arg)
            else
                callData.args[i] = t
            end
        end

        table.insert(spyCalls, callData)
        table.insert(dump.remote_calls, callData)

        -- Print immédiat dans console
        local argStr = table.concat(callData.args, ", ")
        print(string.format("[SPY] %s::%s(%s)", callData.remote_name, method, argStr))
    end

    return oldNamecall(self, ...)
end)

-- Stop le spy après SPY_DURATION secondes
task.delay(SPY_DURATION, function()
    spyActive = false
    print("[SPY] Arrêt après " .. SPY_DURATION .. "s — " .. #spyCalls .. " calls interceptés.")
end)

-- ═══════════════════════════════════════
--   7. SAUVEGARDE JSON + PRINT CONSOLE
-- ═══════════════════════════════════════

local function saveDump()
    local ok, encoded = pcall(function()
        return HttpService:JSONEncode(dump)
    end)
    if ok then
        writefile("sauvagerie_dump.json", encoded)
        print("[DUMP] Sauvegardé dans sauvagerie_dump.json")
    else
        print("[DUMP] Erreur encodage JSON: " .. tostring(encoded))
    end
end

-- Dump initial immédiat (remotes, npcs, tools, values, humdescs)
saveDump()

-- Dump final après le spy (avec les remote_calls)
task.delay(SPY_DURATION + 1, function()
    saveDump()
    print("[DUMP FINAL] Fichier mis à jour avec " .. #dump.remote_calls .. " remote calls.")
end)

-- ═══════════════════════════════════════
--   8. PRINT RESUME CONSOLE
-- ═══════════════════════════════════════

task.wait(1)
print("════════════════════════════════")
print("[DUMP] RESUME GUILD WARS")
print("════════════════════════════════")
print("Remotes trouvées    : " .. #dump.remotes)
print("Tools trouvés       : " .. #dump.tools)
print("NPCs trouvés        : " .. #dump.npcs)
print("Values RS           : " .. #dump.replicated_values)
print("Values WS           : " .. #dump.workspace_values)
print("HumDesc players     : " .. #dump.humanoid_descriptions)
print("Remote spy actif    : " .. SPY_DURATION .. "s — joue avec tes outils/frappe des NPCs")
print("Output              : sauvagerie_dump.json")
print("════════════════════════════════")

-- Print liste remotes directement
print("\n[REMOTES LIST]")
for _, r in ipairs(dump.remotes) do
    print(string.format("  [%s] %s  →  %s", r.type, r.name, r.path))
end

print("\n[TOOLS LIST]")
for _, t in ipairs(dump.tools) do
    print(string.format("  TOOL: %s (%s)", t.name, t.source))
    for _, r in ipairs(t.remotes) do
        print(string.format("    └─ [%s] %s", r.type, r.path))
    end
end

print("\n[NPC LIST]")
for _, n in ipairs(dump.npcs) do
    print(string.format("  NPC: %s | HP: %d/%d | pos(%d,%d,%d)",
        n.name, math.floor(n.health), math.floor(n.max_health),
        n.position.x, n.position.y, n.position.z))
end
