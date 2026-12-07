-- Diagnostic passif : aucune invocation de remote ni modification de personnage.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local LogService = game:GetService("LogService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
assert(player, "ClientMenuDump doit être exécuté côté client")
local guiParent = player:WaitForChild("PlayerGui", 10)
assert(guiParent, "PlayerGui indisponible")
local previous = guiParent:FindFirstChild("ClientMenuDump")
if previous then previous:Destroy() end
local LIMIT = {nodes = 30000, remotes = 600, errors = 80, text = 1500, output = 100000}
local report = {
    version = 1,
    utc = os.date("!%Y-%m-%dT%H:%M:%SZ"),
    placeId = game.PlaceId,
    scope = "Inventaire client passif. Aucun résultat de validation serveur ou de détection AC.",
    remotes = {}, dependencies = {}, errors = {}, scans = {},
    capabilities = {
        drawing = typeof(Drawing) == "table" and typeof(Drawing.new) == "function",
        writefile = typeof(writefile) == "function",
        clipboard = typeof(setclipboard) == "function",
        touch = game:GetService("UserInputService").TouchEnabled,
    },
}
local connections = {}
local running = true
local errorCount = 0
local gui = Instance.new("ScreenGui")
gui.Name = "ClientMenuDump"
gui.ResetOnSpawn = false
gui.DisplayOrder = 200
local panel = Instance.new("Frame")
panel.Size = UDim2.fromScale(0.92, 0.8)
panel.Position = UDim2.fromScale(0.04, 0.1)
panel.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
panel.Parent = gui
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 0, 40)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 17
title.Text = "Diagnostic client — collecte en cours"
title.Parent = panel
local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(48, 40)
close.Position = UDim2.new(1, -48, 0, 0)
close.Text = "×"
close.TextSize = 24
close.Parent = panel
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -16, 0, 46)
status.Position = UDim2.fromOffset(8, 40)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(210, 210, 220)
status.TextWrapped = true
status.TextSize = 13
status.Text = "Attends la fin de l'inventaire, reproduis le bug du menu, puis exporte."
status.Parent = panel
local scroll = Instance.new("ScrollingFrame")
scroll.Position = UDim2.fromOffset(8, 92)
scroll.Size = UDim2.new(1, -16, 1, -150)
scroll.CanvasSize = UDim2.new()
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
scroll.Parent = panel
local output = Instance.new("TextBox")
output.Size = UDim2.new(1, -12, 0, 0)
output.AutomaticSize = Enum.AutomaticSize.Y
output.BackgroundTransparency = 1
output.TextColor3 = Color3.fromRGB(225, 225, 235)
output.Font = Enum.Font.Code
output.TextSize = 12
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextWrapped = true
output.MultiLine = true
output.ClearTextOnFocus = false
output.TextEditable = false
output.Text = "Collecte…"
output.Parent = scroll
local function button(text, x)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.32, -8, 0, 42)
    b.Position = UDim2.new(x, 8, 1, -50)
    b.Text = text
    b.TextSize = 13
    b.Parent = panel
    return b
end
local refresh = button("Actualiser", 0)
local copy = button("Copier JSON", 0.33)
local save = button("Enregistrer", 0.66)
local function connect(signal, callback)
    table.insert(connections, signal:Connect(callback))
end
connect(gui.Destroying, function()
    running = false
    for _, c in ipairs(connections) do c:Disconnect() end
    table.clear(connections)
end)
connect(close.Activated, function() gui:Destroy() end)
local function text(value)
    return string.sub(tostring(value), 1, LIMIT.text)
end
connect(LogService.MessageOut, function(message, kind)
    if kind ~= Enum.MessageType.MessageError and kind ~= Enum.MessageType.MessageWarning then return end
    errorCount += 1
    table.insert(report.errors, {utc = os.date("!%Y-%m-%dT%H:%M:%SZ"), kind = kind.Name, message = text(message)})
    if #report.errors > LIMIT.errors then table.remove(report.errors, 1) end
end)
local function inspect(root, label)
    -- Parcours borné ; GetChildren ne suit que les objets actuellement répliqués.
    local queue = {root}
    local at = 1
    local visited = 0
    local remotesTruncated = false
    while running and at <= #queue and visited < LIMIT.nodes do
        local object = queue[at]
        at += 1
        visited += 1
        if object:IsA("RemoteEvent") or object:IsA("RemoteFunction") or object:IsA("UnreliableRemoteEvent") then
            if #report.remotes < LIMIT.remotes then
                table.insert(report.remotes, {path = object:GetFullName(), class = object.ClassName})
            else
                remotesTruncated = true
            end
        end
        local children = object:GetChildren()
        for _, child in ipairs(children) do
            if #queue >= LIMIT.nodes then break end
            table.insert(queue, child)
        end
        if visited % 250 == 0 then task.wait() end
    end
    report.scans[label] = {visited = visited, nodeLimitReached = #queue >= LIMIT.nodes, remoteLimitReached = remotesTruncated}
end
local dependencyPaths = {
    "Remotes.Hit", "Events.DealDamage", "Weapons.BatteHit", "Weapons.BatteSwing",
    "Weapons.Remotes.Shoot", "Weapons.Remotes.Headshot", "Events.SetHealth", "Remotes.Heal",
    "Remotes.RemoteGodmode", "Remotes.KillPlayer", "Remotes.SetWalkSpeed", "Remotes.AddCash",
    "Events.AwardXP", "Events.AwardCash", "Events.GiveWeapon", "Remotes.GiveAllWeapons",
    "Remotes.UnlockAllSkins", "Remotes.TeleportPlayer", "Remotes.Respawn", "Events.ForceRespawn",
    "Remotes.FarmInstance", "Wardrobe.Apply", "Wardrobe.Save", "Remotes.Pain", "Remotes.Hurt",
    "Events.RefillAmmo", "Events.BreakArmor", "Events.ResetCooldowns",
}
local function resolve(path)
    local object = RS
    for name in string.gmatch(path, "[^.]+") do
        object = object:FindFirstChild(name)
        if not object then return nil end
    end
    return object
end
local collecting = true
local function render()
    report.observedWarningsAndErrors = errorCount
    report.camera = Workspace.CurrentCamera and {
        width = Workspace.CurrentCamera.ViewportSize.X,
        height = Workspace.CurrentCamera.ViewportSize.Y,
    } or {missing = true}
    local character = player.Character
    report.character = {
        present = character ~= nil,
        humanoid = character ~= nil and character:FindFirstChildOfClass("Humanoid") ~= nil,
        root = character ~= nil and character:FindFirstChild("HumanoidRootPart") ~= nil,
    }
    local json = HttpService:JSONEncode(report)
    if #json > LIMIT.output then
        output.Text = "Rapport trop volumineux ; export refusé pour éviter un JSON tronqué."
        return nil
    end
    output.Text = json
    return json
end
connect(refresh.Activated, function()
    if collecting then return end
    render()
    status.Text = "Erreurs et état caméra/personnage actualisés. Inventaire initial conservé."
end)
connect(copy.Activated, function()
    if collecting then return end
    local json = render()
    if not json then return end
    if typeof(setclipboard) ~= "function" then
        status.Text = "Presse-papiers indisponible ; utilise Enregistrer si disponible."
        return
    end
    local ok, err = pcall(setclipboard, json)
    status.Text = ok and "JSON copié." or ("Copie impossible : " .. text(err))
end)
connect(save.Activated, function()
    if collecting then return end
    local json = render()
    if not json then return end
    if typeof(writefile) ~= "function" then
        status.Text = "Écriture fichier indisponible ; utilise Copier JSON si disponible."
        return
    end
    local filename = "ClientMenuDump_" .. os.date("!%Y%m%d_%H%M%S") .. ".json"
    local ok, err = pcall(writefile, filename, json)
    status.Text = ok and ("Enregistré : " .. filename) or ("Écriture impossible : " .. text(err))
end)
gui.Parent = guiParent
task.spawn(function()
    local ok, err = pcall(function()
        inspect(RS, "ReplicatedStorage")
        if not running then return end
        inspect(Workspace, "Workspace")
        for _, path in ipairs(dependencyPaths) do
            local object = resolve(path)
            table.insert(report.dependencies, {
                path = "ReplicatedStorage." .. path,
                present = object ~= nil,
                class = object and object.ClassName or "absent",
                serverAcceptance = "inconnue",
            })
        end
        table.sort(report.remotes, function(a, b) return a.path < b.path end)
    end)
    if not running then return end
    collecting = false
    if not ok then report.collectionError = text(err) end
    title.Text = ok and "Diagnostic client — inventaire terminé" or "Diagnostic client — inventaire incomplet"
    render()
    status.Text = "Reproduis le bug, puis Actualiser et Copier JSON ou Enregistrer. Fermer arrête la collecte."
end)
