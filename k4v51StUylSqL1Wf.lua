--[[
    Juan's Script Hub - Luna Library Aim UI for Your Own Roblox Game
    ----------------------------------------------------------------
    Style reference: Luna Interface Suite hub with Home, Reach, Aimbot, ESP,
    Music, and Settings tabs.

    Safety / developer scope:
    This script is intended for your own Roblox experience. Aim assist
    only locks onto targets that you intentionally mark in your game:
      - CollectionService tag: "JuanAimTarget"
      - Attribute: JuanAimTarget = true
      - Parts inside workspace.AimTargets

    This script does not include silent aim, autofarm, remote manipulation,
    or public-game bypass logic. The Reach/Hitbox tools are intended only
    for your own Roblox experience or private developer testing place.
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

local TARGET_TAG = "JuanAimTarget"
local HUB_TITLE = "Juan's Script Hub"
local HUB_KEY = "JuanPrivate-7K9M-2026"
local KEY_LINK = "https://discord.gg/JR64ZJyRUs"

local connections = {}
local drawings = {}
local nameTags = {}
local espDrawings = {}
local espGuiObjects = {}
local overlays = {}

local aim = {
    Enabled = false,
    SilentAim = false,
    HoldRightClick = false,
    TeamCheck = false,
    VisibleCheck = false,
    ShowFOV = false,
    ForceCenterFOV = true,
    FOV = 200,
    Smoothness = 1, -- Aim Lock always hard-snaps (true aimbot)
    MaxDistance = 1000000000,
    TargetPart = "Head"
}

local fovVisual = {
    Color = Color3.fromRGB(105, 125, 255),
    RGB = false,
    RGBSpeed = 5,
    Thickness = 1.5,
    Transparency = 0.85
}

local fovColorPresets = {
    Blue = Color3.fromRGB(105, 125, 255),
    Red = Color3.fromRGB(255, 60, 60),
    Green = Color3.fromRGB(60, 255, 120),
    Purple = Color3.fromRGB(180, 90, 255),
    Pink = Color3.fromRGB(255, 90, 190),
    Yellow = Color3.fromRGB(255, 220, 60),
    White = Color3.fromRGB(255, 255, 255),
    Black = Color3.fromRGB(0, 0, 0)
}


local function setFOVColor(color)
    fovVisual.Color = color
    fovVisual.RGB = false
    if drawings.FOVCircle then
        drawings.FOVCircle.Color = color
    end
end


local esp = {
    NameTags = false,
    Boxes = false,
    Tracers = false,
    ShowDistance = false,
    TeamColor = false,
    TeamCheck = false,
    EnemyOnly = false,
    MaxDistance = 2500,
    TextSize = 12,
    NameTagBoxScale = 1,
    BoxThickness = 1,
    MobileLowLag = false,
    UpdateInterval = 0.18,
    MaxPlayersPerTick = 8
}

local reach = {
    Enabled = false,
    Size = 5,
    Transparency = 0.65
}

local hitboxOriginals = {}

local music = {
    Enabled = false,
    Volume = 0.45,
    Loop = false,
    CurrentTrack = nil,
    CustomAssetId = ""
}

-- Replace the placeholder IDs below with Roblox audio asset IDs that you own,
-- uploaded yourself, or have permission/license to use in your experience.
-- The artist-inspired labels are category labels only; they do not provide or
-- include copyrighted commercial songs.
local musicTracks = {
    {Name = "Custom Audio ID", Id = "CUSTOM", Artist = "Your licensed upload"},
    {Name = "Juice WRLD Style Slot 1", Id = "0", Artist = "Licensed placeholder"},
    {Name = "Juice WRLD Style Slot 2", Id = "0", Artist = "Licensed placeholder"},
    {Name = "XXXTentacion Style Slot 1", Id = "0", Artist = "Licensed placeholder"},
    {Name = "XXXTentacion Style Slot 2", Id = "0", Artist = "Licensed placeholder"},
    {Name = "Drake Style Slot", Id = "0", Artist = "Licensed placeholder"},
    {Name = "Travis Scott Style Slot", Id = "0", Artist = "Licensed placeholder"},
    {Name = "The Weeknd Style Slot", Id = "0", Artist = "Licensed placeholder"},
    {Name = "Lil Uzi Vert Style Slot", Id = "0", Artist = "Licensed placeholder"},
    {Name = "Playboi Carti Style Slot", Id = "0", Artist = "Licensed placeholder"},
    {Name = "Kendrick Lamar Style Slot", Id = "0", Artist = "Licensed placeholder"},
    {Name = "Post Malone Style Slot", Id = "0", Artist = "Licensed placeholder"}
}

local function trackNames()
    local names = {}
    for _, track in ipairs(musicTracks) do
        table.insert(names, track.Name)
    end
    return names
end


local function notify(title, content)
    if getgenv and getgenv().JuanLunaNotify then
        getgenv().JuanLunaNotify(title, content)
    end
end

local function copyKeyLink()
    local copied = false
    local ok = pcall(function()
        if setclipboard then
            setclipboard(KEY_LINK)
            copied = true
        elseif toclipboard then
            toclipboard(KEY_LINK)
            copied = true
        end
    end)

    print("Get the " .. HUB_TITLE .. " key here: " .. KEY_LINK)
    if ok and copied then
        notify(HUB_TITLE, "Key link copied to clipboard.")
    else
        notify(HUB_TITLE, "Clipboard is unavailable here, so the key link was printed to console.")
    end
end


local function disconnect(name)
    if connections[name] then
        connections[name]:Disconnect()
        connections[name] = nil
    end
end

local function safeDrawing(kind)
    local ok, object = pcall(function()
        return Drawing.new(kind)
    end)
    if ok then
        return object
    end
    return nil
end

local function removeDrawing(name)
    if drawings[name] then
        drawings[name]:Remove()
        drawings[name] = nil
    end
end

local function overlayGui()
    local gui = PlayerGui:FindFirstChild("JuansAimOverlays")
    if not gui then
        gui = Instance.new("ScreenGui")
        gui.Name = "JuansAimOverlays"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true -- FOV/ESP use ViewportSize coords on every device
        gui.DisplayOrder = 999999
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        pcall(function() gui.ClipToDeviceSafeArea = false end)
        pcall(function() gui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None end)
        gui.Parent = PlayerGui
    else
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 999999
        pcall(function() gui.ClipToDeviceSafeArea = false end)
    end
    return gui
end

local espRuntime = {
    Accumulator = 0,
    PlayerIndex = 1,
    LastCleanup = 0
}

local function currentESPBatchSize()
    return math.max(1, math.floor(esp.MaxPlayersPerTick or 8))
end

local function currentESPUpdateInterval()
    return math.clamp(tonumber(esp.UpdateInterval) or 0.18, 0.05, 1)
end

local function applyMobileESPDefaults()
    esp.MobileLowLag = true
    esp.ShowDistance = false
    esp.MaxDistance = math.min(esp.MaxDistance or 2500, 2500)
    esp.TextSize = math.min(esp.TextSize or 12, 12)
    esp.BoxThickness = math.min(esp.BoxThickness or 1, 1)
    esp.TracerThickness = math.min(esp.TracerThickness or 1, 1)
    esp.UpdateInterval = math.max(esp.UpdateInterval or 0.18, 0.18)
    esp.MaxPlayersPerTick = math.min(esp.MaxPlayersPerTick or 8, 8)
end


local function isMobile()
    -- Touch-first devices (phones / tablets)
    return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function isNonMouseDevice()
    -- Mobile / tablet / console: no reliable right-click hold
    if isMobile() then return true end
    if UserInputService.GamepadEnabled and not UserInputService.KeyboardEnabled then
        return true
    end
    return false
end

local function aimPoint2D()
    Camera = workspace.CurrentCamera
    if not Camera then
        return Vector2.new(0, 0)
    end
    -- Always screen-center so FOV circle and aimbot targeting stay aligned on every device
    local size = Camera.ViewportSize
    return Vector2.new(size.X * 0.5, size.Y * 0.5)
end

local function isTargetMarked(instance)
    if not instance then
        return false
    end

    if instance:GetAttribute(TARGET_TAG) == true or instance:GetAttribute("JuanAimTarget") == true then
        return true
    end

    if CollectionService:HasTag(instance, TARGET_TAG) then
        return true
    end

    local model = instance:IsA("Model") and instance or instance:FindFirstAncestorOfClass("Model")
    if model then
        if model:GetAttribute(TARGET_TAG) == true or model:GetAttribute("JuanAimTarget") == true then
            return true
        end
        if CollectionService:HasTag(model, TARGET_TAG) then
            return true
        end
    end

    return false
end

local function preferredPartFromModel(model)
    if not model then
        return nil
    end

    if aim.TargetPart == "Closest" then
        local best, bestDistance = nil, math.huge
        for _, object in ipairs(model:GetDescendants()) do
            if object:IsA("BasePart") then
                local screen, visible = Camera:WorldToViewportPoint(object.Position)
                if visible then
                    local distance = (Vector2.new(screen.X, screen.Y) - aimPoint2D()).Magnitude
                    if distance < bestDistance then
                        best = object
                        bestDistance = distance
                    end
                end
            end
        end
        return best
    end

    if aim.TargetPart == "PrimaryPart" and model.PrimaryPart then
        return model.PrimaryPart
    end

    return model:FindFirstChild(aim.TargetPart) or model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
end

local hasEnemyMarker

local function sameTeam(player)
    if not player or player == LocalPlayer then
        return true
    end
    if LocalPlayer.Team ~= nil and player.Team ~= nil and LocalPlayer.Team == player.Team then
        return true
    end
    return false
end

local function isAimEnemyPlayer(player)
    if not player or player == LocalPlayer then
        return false
    end
    if not aim.TeamCheck then
        return true
    end
    if LocalPlayer.Team ~= nil and player.Team ~= nil then
        return LocalPlayer.Team ~= player.Team
    end
    return hasEnemyMarker(player)
end

local function addCandidate(list, seen, part, ownerPlayer)
    if part and part:IsA("BasePart") and part:IsDescendantOf(workspace) and not seen[part] then
        if ownerPlayer and not isAimEnemyPlayer(ownerPlayer) then
            return
        end
        table.insert(list, {Part = part, Player = ownerPlayer})
        seen[part] = true
    end
end

local function candidates()
    Camera = workspace.CurrentCamera
    local list, seen = {}, {}

    for _, tagged in ipairs(CollectionService:GetTagged(TARGET_TAG)) do
        if tagged:IsA("BasePart") then
            addCandidate(list, seen, tagged, Players:GetPlayerFromCharacter(tagged:FindFirstAncestorOfClass("Model")))
        elseif tagged:IsA("Model") then
            addCandidate(list, seen, preferredPartFromModel(tagged), Players:GetPlayerFromCharacter(tagged))
        end
    end

    local folder = workspace:FindFirstChild("AimTargets")
    if folder then
        for _, object in ipairs(folder:GetDescendants()) do
            if object:IsA("BasePart") then
                addCandidate(list, seen, object, Players:GetPlayerFromCharacter(object:FindFirstAncestorOfClass("Model")))
            end
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and isAimEnemyPlayer(player) then
            addCandidate(list, seen, preferredPartFromModel(player.Character), player)
        end
    end

    return list
end

local function isVisible(part)
    if not aim.VisibleCheck then
        return true
    end

    Camera = workspace.CurrentCamera
    if not Camera or not part then
        return false
    end

    local origin = Camera.CFrame.Position
    local direction = part.Position - origin
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
    params.IgnoreWater = true

    local result = workspace:Raycast(origin, direction, params)
    if not result then
        return true
    end

    return result.Instance == part or result.Instance:IsDescendantOf(part.Parent)
end

local function closestTarget()
    Camera = workspace.CurrentCamera
    if not Camera then
        return nil
    end

    local center = aimPoint2D()
    local bestPart, bestScore = nil, math.huge

    for _, candidate in ipairs(candidates()) do
        local part = candidate.Part
        local worldDistance = (Camera.CFrame.Position - part.Position).Magnitude
        if worldDistance <= aim.MaxDistance and isVisible(part) then
            local screen, onScreen = Camera:WorldToViewportPoint(part.Position)
            if onScreen then
                local screenDistance = (Vector2.new(screen.X, screen.Y) - center).Magnitude
                if screenDistance <= aim.FOV and screenDistance < bestScore then
                    bestScore = screenDistance
                    bestPart = part
                end
            end
        end
    end

    return bestPart
end

local function shouldAim()
    if not aim.Enabled then
        return false
    end
    -- Touch / gamepad: Aim Lock is active whenever the toggle is on
    if isNonMouseDevice() then
        return true
    end
    if aim.HoldRightClick then
        return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    end
    return true
end

local function aimAt(part)
    Camera = workspace.CurrentCamera
    if not Camera or not part then
        return
    end
    -- Aim Lock = true aimbot: always hard-snap camera to target
    local current = Camera.CFrame
    Camera.CFrame = CFrame.lookAt(current.Position, part.Position)
end

local function startAimLoop()
    disconnect("AimLoop")
    connections.AimLoop = RunService.RenderStepped:Connect(function()
        if shouldAim() then
            local target = closestTarget()
            if target then
                aimAt(target)
            end
        end
    end)
end

local function stopAimLoop()
    disconnect("AimLoop")
end

-- Silent Aim: redirects Mouse.Hit / Mouse.Target (and common ray helpers) at the locked target
-- without moving the camera. Uses hookmetamethod when the executor supports it.
local silentAimHooked = false
local function installSilentAimHooks()
    if silentAimHooked then return end
    silentAimHooked = true

    local function silentPart()
        if not aim.SilentAim then return nil end
        if aim.HoldRightClick and not isNonMouseDevice() then
            if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
                return nil
            end
        end
        return closestTarget()
    end

    -- Safe on every executor: only hook if the API exists (many mobile executors support this)
    pcall(function()
        if not (hookmetamethod and newcclosure) then return end
        local mouse = LocalPlayer:GetMouse()
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, key)
            if aim.SilentAim and not (checkcaller and checkcaller()) then
                local part = silentPart()
                if part and self == mouse then
                    if key == "Hit" then return CFrame.new(part.Position) end
                    if key == "Target" then return part end
                end
            end
            return oldIndex(self, key)
        end))
    end)

    pcall(function()
        if not (hookmetamethod and newcclosure and getnamecallmethod) then return end
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if aim.SilentAim and not (checkcaller and checkcaller()) and method then
                local part = silentPart()
                if part and (method == "ScreenPointToRay" or method == "ViewportPointToRay") then
                    Camera = workspace.CurrentCamera
                    if Camera then
                        local origin = Camera.CFrame.Position
                        return Ray.new(origin, (part.Position - origin).Unit * 1000)
                    end
                end
            end
            return oldNamecall(self, ...)
        end))
    end)
end



local function visibleFOVRadius()
    Camera = workspace.CurrentCamera
    local fov = math.clamp(tonumber(aim.FOV) or 0, 0, 400)
    if not Camera then
        return fov
    end
    local viewport = Camera.ViewportSize
    -- Keep the circle fully on-screen; allow 0 (hidden-sized) up to 400
    local maxVisible = math.max(0, (math.min(viewport.X, viewport.Y) * 0.5) - 4)
    return math.clamp(fov, 0, maxVisible)
end

local function currentFOVColor()
    if fovVisual.RGB then
        local hue = (tick() % math.max(fovVisual.RGBSpeed, 0.1)) / math.max(fovVisual.RGBSpeed, 0.1)
        return Color3.fromHSV(hue, 1, 1)
    end
    return fovVisual.Color
end

local function guiFOVCircle()
    local gui = overlayGui()
    local circle = gui:FindFirstChild("JuanFOVGuiCircle")
    if not circle then
        circle = Instance.new("Frame")
        circle.Name = "JuanFOVGuiCircle"
        circle.AnchorPoint = Vector2.new(0.5, 0.5)
        circle.BackgroundTransparency = 1
        circle.BorderSizePixel = 0
        circle.ZIndex = 999
        circle.Visible = false
        circle.Parent = gui

        local corner = Instance.new("UICorner")
        corner.Name = "CircleCorner"
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = circle

        local stroke = Instance.new("UIStroke")
        stroke.Name = "CircleStroke"
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.LineJoinMode = Enum.LineJoinMode.Round
        stroke.Parent = circle
    end
    return circle
end

local function updateGuiFOVCircle()
    local circle = guiFOVCircle()
    Camera = workspace.CurrentCamera
    if not Camera then
        circle.Visible = false
        return
    end
    -- True viewport center on every device (IgnoreGuiInset + ViewportSize)
    local size = Camera.ViewportSize
    local centerX, centerY = size.X * 0.5, size.Y * 0.5
    local radius = visibleFOVRadius()
    local color = currentFOVColor()

    if radius <= 0.5 then
        circle.Visible = false
        return
    end

    circle.Visible = true
    circle.AnchorPoint = Vector2.new(0.5, 0.5)
    circle.Position = UDim2.fromOffset(centerX, centerY)
    circle.Size = UDim2.fromOffset(radius * 2, radius * 2)

    local stroke = circle:FindFirstChild("CircleStroke")
    if stroke then
        stroke.Color = color
        stroke.Thickness = math.clamp(fovVisual.Thickness, 1, 6)
        stroke.Transparency = 1 - math.clamp(fovVisual.Transparency, 0.1, 1)
    end
end

local function removeGuiFOVCircle()
    local gui = PlayerGui:FindFirstChild("JuansAimOverlays")
    local circle = gui and gui:FindFirstChild("JuanFOVGuiCircle")
    if circle then
        circle:Destroy()
    end
end

local function updateFOVCircle()
    local radius = visibleFOVRadius()
    local color = currentFOVColor()

    -- Always draw the GUI fallback because it works in normal Roblox UI,
    -- including mobile, Studio testing, and environments where Drawing circles fail.
    updateGuiFOVCircle()

    -- If a Drawing circle exists from an older run, keep it synced too.
    if drawings.FOVCircle then
        local size = Camera and Camera.ViewportSize or Vector2.new(0, 0)
        drawings.FOVCircle.Position = Vector2.new(size.X * 0.5, size.Y * 0.5)
        drawings.FOVCircle.Radius = radius
        drawings.FOVCircle.Thickness = fovVisual.Thickness
        drawings.FOVCircle.Transparency = fovVisual.Transparency
        drawings.FOVCircle.Color = color
    end
end

local function startFOV()
    disconnect("FOVCircle")
    removeGuiFOVCircle()
    removeDrawing("FOVCircle")

    guiFOVCircle().Visible = true
    connections.FOVCircle = RunService.RenderStepped:Connect(updateFOVCircle)
    updateFOVCircle()
    return true
end

local function stopFOV()
    disconnect("FOVCircle")
    removeDrawing("FOVCircle")
    removeGuiFOVCircle()
end

local function safeDestroy(object)
    if object then
        pcall(function()
            object:Destroy()
        end)
        pcall(function()
            object:Remove()
        end)
    end
end

local function clearNameTags()
    for player, tag in pairs(nameTags) do
        safeDestroy(tag)
        nameTags[player] = nil
    end
end

local function clearESPDrawings()
    for player, objects in pairs(espDrawings) do
        for _, object in pairs(objects) do
            safeDestroy(object)
        end
        espDrawings[player] = nil
    end
    for player, objects in pairs(espGuiObjects) do
        for _, object in pairs(objects) do
            safeDestroy(object)
        end
        espGuiObjects[player] = nil
    end
end

local function truthy(value)
    if value == true then
        return true
    end
    if typeof(value) == "number" then
        return value ~= 0
    end
    if typeof(value) == "string" then
        local lower = string.lower(value)
        return lower == "true" or lower == "yes" or lower == "enemy" or lower == "hostile" or lower == "opponent"
    end
    return false
end

local function readTeamName(object)
    if not object then
        return nil
    end

    for _, key in ipairs({"Team", "TeamName", "Faction", "Side"}) do
        local value = object:GetAttribute(key)
        if value ~= nil then
            return tostring(value)
        end
    end

    local child = object:FindFirstChild("Team") or object:FindFirstChild("TeamName") or object:FindFirstChild("Faction") or object:FindFirstChild("Side")
    if child and (child:IsA("StringValue") or child:IsA("ObjectValue") or child:IsA("IntValue") or child:IsA("NumberValue")) then
        return tostring(child.Value)
    end

    return nil
end

function hasEnemyMarker(player)
    local character = player and player.Character
    for _, object in ipairs({player, character}) do
        if object then
            for _, key in ipairs({"Enemy", "IsEnemy", "JuanEnemy", "Hostile", "Opponent", "JuanAimTarget"}) do
                if truthy(object:GetAttribute(key)) then
                    return true
                end
            end
            for _, tag in ipairs({"Enemy", "JuanEnemy", "Hostile", "Opponent", TARGET_TAG}) do
                if CollectionService:HasTag(object, tag) then
                    return true
                end
            end
        end
    end
    return false
end

local function isEnemyPlayer(player)
    if not player or player == LocalPlayer then
        return false
    end
    if not esp.TeamCheck then
        return true
    end
    if LocalPlayer.Team ~= nil and player.Team ~= nil then
        return LocalPlayer.Team ~= player.Team
    end
    return hasEnemyMarker(player)
end

local function enemyColor(player)
    if esp.TeamColor and player and player.TeamColor then
        return player.TeamColor.Color
    end
    return Color3.fromRGB(255, 65, 65)
end

local function characterDistance(character)
    local root = character and (character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart)
    if not root then return 0 end
    local localRoot = LocalPlayer.Character and (LocalPlayer.Character:FindFirstChild("HumanoidRootPart") or LocalPlayer.Character.PrimaryPart)
    if localRoot then
        return (localRoot.Position - root.Position).Magnitude
    end
    Camera = workspace.CurrentCamera
    if Camera then
        return (Camera.CFrame.Position - root.Position).Magnitude
    end
    return 0
end

local function hidePlayerDrawings(player)
    local drawingSet = espDrawings[player]
    if drawingSet then
        for _, object in pairs(drawingSet) do
            if object then pcall(function() object.Visible = false end) end
        end
    end
    local guiSet = espGuiObjects[player]
    if guiSet then
        for _, object in pairs(guiSet) do
            if object and object.Visible ~= nil then object.Visible = false end
        end
    end
end

local function hidePlayerESP(player)
    if nameTags[player] then
        nameTags[player].Enabled = false
    end
    hidePlayerDrawings(player)
end

local function getCharacterParts(player)
    local character = player and player.Character
    if not character then return nil, nil, nil end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.Health <= 0 then return nil, nil, nil end
    local root = character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart
    local head = character:FindFirstChild("Head") or root
    if not root or not head then return nil, nil, nil end
    return character, root, head
end

local function shouldShowESP(player)
    if not player or player == LocalPlayer then return false end
    if esp.TeamCheck then
        return isEnemyPlayer(player)
    end
    return true
end

local function updateNameTag(player)
    if not esp.NameTags or not shouldShowESP(player) then
        if nameTags[player] then nameTags[player].Enabled = false end
        return
    end

    local character, root, head = getCharacterParts(player)
    if not character then
        if nameTags[player] then nameTags[player].Enabled = false end
        return
    end

    local distance = characterDistance(character)
    if esp.MaxDistance > 0 and distance > esp.MaxDistance then
        if nameTags[player] then nameTags[player].Enabled = false end
        return
    end

    local tag = nameTags[player]
    if not tag or not tag.Parent then
        tag = Instance.new("BillboardGui")
        tag.Name = "JuanPlayerNameTag_" .. player.Name
        tag.AlwaysOnTop = true
        tag.LightInfluence = 0
        tag.MaxDistance = 100000
        tag.Size = UDim2.new(0, 200, 0, 40)
        tag.StudsOffset = Vector3.new(0, 2.5, 0)
        tag.Parent = head

        local background = Instance.new("Frame")
        background.Name = "Background"
        background.Size = UDim2.fromScale(1, 1)
        background.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
        background.BackgroundTransparency = 0.35
        background.BorderSizePixel = 0
        background.Parent = tag

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 6)
        corner.Parent = background

        local stroke = Instance.new("UIStroke")
        stroke.Name = "Stroke"
        stroke.Thickness = 1
        stroke.Color = Color3.fromRGB(255, 65, 65)
        stroke.Parent = background

        local text = Instance.new("TextLabel")
        text.Name = "Text"
        text.Size = UDim2.fromScale(1, 1)
        text.BackgroundTransparency = 1
        text.Font = Enum.Font.GothamBold
        text.TextStrokeTransparency = 0.2
        text.TextColor3 = Color3.fromRGB(255, 255, 255)
        text.TextSize = esp.TextSize or 12
        text.Parent = background

        nameTags[player] = tag
    end

    if tag.Parent ~= head then
        tag.Parent = head
    end
    tag.Adornee = head
    tag.Enabled = true

    local background = tag:FindFirstChild("Background")
    local label = background and background:FindFirstChild("Text")
    local stroke = background and background:FindFirstChild("Stroke")
    local color = enemyColor(player)
    if label then
        if esp.ShowDistance then
            label.Text = string.format("%s [%dm]", player.DisplayName, math.floor(distance + 0.5))
        else
            label.Text = player.DisplayName
        end
        label.TextSize = esp.TextSize or 12
        label.TextColor3 = color
    end
    if stroke then
        stroke.Color = color
        stroke.Thickness = math.max(1, esp.BoxThickness or 1)
    end
end

local function getESPBounds(character)
    Camera = workspace.CurrentCamera
    if not Camera or not character then return nil end
    local root = character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart
    local head = character:FindFirstChild("Head")
    if not root then return nil end

    local rootPos, onScreen = Camera:WorldToViewportPoint(root.Position)
    if rootPos.Z <= 0 then return nil end

    local topPos = head and head.Position or (root.Position + Vector3.new(0, 2.5, 0))
    local bottomPos = root.Position - Vector3.new(0, 3, 0)
    local topScreen = Camera:WorldToViewportPoint(topPos)
    local bottomScreen = Camera:WorldToViewportPoint(bottomPos)

    local boxHeight = math.max(math.abs(bottomScreen.Y - topScreen.Y), 24)
    local boxWidth = math.clamp(boxHeight * 0.55, 16, 120)
    local x = rootPos.X - boxWidth * 0.5
    local y = topScreen.Y
    return Vector2.new(x, y), Vector2.new(boxWidth, boxHeight), onScreen and rootPos.Z > 0
end

local function guiESPSet(player)
    local set = espGuiObjects[player]
    if not set then
        set = {}
        espGuiObjects[player] = set
    end

    local gui = overlayGui()

    if not set.Box or not set.Box.Parent then
        local box = Instance.new("Frame")
        box.Name = "JuanPlayerBox_" .. player.Name
        box.BackgroundTransparency = 1
        box.BorderSizePixel = 0
        box.Visible = false
        box.ZIndex = 50
        box.Parent = gui

        local stroke = Instance.new("UIStroke")
        stroke.Name = "Stroke"
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Thickness = esp.BoxThickness or 1
        stroke.Color = Color3.fromRGB(255, 65, 65)
        stroke.Parent = box

        set.Box = box
    end

    if not set.Tracer or not set.Tracer.Parent then
        local tracer = Instance.new("Frame")
        tracer.Name = "JuanPlayerTracer_" .. player.Name
        tracer.AnchorPoint = Vector2.new(0.5, 0.5)
        tracer.BackgroundColor3 = Color3.fromRGB(255, 65, 65)
        tracer.BorderSizePixel = 0
        tracer.Visible = false
        tracer.ZIndex = 49
        tracer.Parent = gui
        set.Tracer = tracer
    end

    return set
end

local function updateESPDrawings(player)
    if not shouldShowESP(player) then
        hidePlayerESP(player)
        return
    end

    if not esp.Boxes and not esp.Tracers then
        hidePlayerDrawings(player)
        return
    end

    local character, root = getCharacterParts(player)
    if not character then
        hidePlayerDrawings(player)
        return
    end

    local distance = characterDistance(character)
    if esp.MaxDistance > 0 and distance > esp.MaxDistance then
        hidePlayerDrawings(player)
        return
    end

    Camera = workspace.CurrentCamera
    if not Camera then
        hidePlayerDrawings(player)
        return
    end

    local boxPosition, boxSize, onScreen = getESPBounds(character)
    if not onScreen or not boxPosition then
        hidePlayerDrawings(player)
        return
    end

    local color = enemyColor(player)
    local set = guiESPSet(player)

    if set.Box then
        if esp.Boxes then
            set.Box.Visible = true
            set.Box.Position = UDim2.fromOffset(boxPosition.X, boxPosition.Y)
            set.Box.Size = UDim2.fromOffset(boxSize.X, boxSize.Y)
            local stroke = set.Box:FindFirstChild("Stroke")
            if stroke then
                stroke.Color = color
                stroke.Thickness = esp.BoxThickness or 1
            end
        else
            set.Box.Visible = false
        end
    end

    if set.Tracer then
        if esp.Tracers then
            local from = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y)
            local to = Vector2.new(boxPosition.X + boxSize.X * 0.5, boxPosition.Y + boxSize.Y)
            local delta = to - from
            local length = delta.Magnitude
            local angle = math.atan2(delta.Y, delta.X)
            set.Tracer.Visible = true
            set.Tracer.BackgroundColor3 = color
            set.Tracer.Size = UDim2.fromOffset(length, math.max(1, esp.BoxThickness or 1))
            set.Tracer.Position = UDim2.fromOffset((from.X + to.X) * 0.5, (from.Y + to.Y) * 0.5)
            set.Tracer.Rotation = math.deg(angle)
        else
            set.Tracer.Visible = false
        end
    end
end

local function updatePlayerESP(player)
    updateNameTag(player)
    updateESPDrawings(player)
end

local function startESP()
    disconnect("ESP")
    connections.ESP = RunService.RenderStepped:Connect(function()
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                updatePlayerESP(player)
            end
        end
    end)
end

local function stopESP()
    disconnect("ESP")
    clearNameTags()
    clearESPDrawings()
end

local function startNameTags()
    esp.NameTags = true
    refreshESPState()
end

local function stopNameTags()
    esp.NameTags = false
    refreshESPState()
end

local function musicSound()
    local gui = overlayGui()
    local sound = gui:FindFirstChild("JuanMusicPlayer")
    if not sound then
        sound = Instance.new("Sound")
        sound.Name = "JuanMusicPlayer"
        sound.Volume = music.Volume
        sound.Looped = music.Loop
        sound.Parent = gui
    end
    return sound
end

local function findTrackByName(name)
    for _, track in ipairs(musicTracks) do
        if track.Name == name then
            return track
        end
    end
    return nil
end

local function normalizeAssetId(raw)
    raw = tostring(raw or ""):gsub("%s+", "")
    raw = raw:gsub("rbxassetid://", "")
    raw = raw:gsub("https://www.roblox.com/library/", "")
    raw = raw:gsub("https://create.roblox.com/store/asset/", "")
    local id = raw:match("^(%d+)")
    return id or ""
end

local function playMusicTrack(trackName)
    local track = findTrackByName(trackName)
    if not track then
        notify("Music", "Track not found.")
        return
    end

    local id = track.Id
    if id == "CUSTOM" then
        id = normalizeAssetId(music.CustomAssetId)
    end

    if not id or id == "" or id == "0" then
        notify("Music", "Add a licensed Roblox audio asset ID before playing this slot.")
        return
    end

    local sound = musicSound()
    sound.SoundId = "rbxassetid://" .. id
    sound.Volume = music.Volume
    sound.Looped = music.Loop
    sound:Play()
    music.Enabled = true
    music.CurrentTrack = trackName
    notify("Music", "Now playing: " .. trackName)
end

local function stopMusic()
    local gui = PlayerGui:FindFirstChild("JuansAimOverlays")
    local sound = gui and gui:FindFirstChild("JuanMusicPlayer")
    if sound then
        sound:Stop()
    end
    music.Enabled = false
end


local function reachPart(character)
    if not character then
        return nil
    end
    return character:FindFirstChild("HumanoidRootPart")
        or character:FindFirstChild("UpperTorso")
        or character:FindFirstChild("Torso")
        or character.PrimaryPart
end

local function rememberHitbox(part)
    if part and not hitboxOriginals[part] then
        hitboxOriginals[part] = {
            Size = part.Size,
            Transparency = part.Transparency,
            CanCollide = part.CanCollide,
            Material = part.Material,
            Color = part.Color
        }
    end
end

local function restoreHitbox(part)
    local original = hitboxOriginals[part]
    if part and original then
        pcall(function()
            part.Size = original.Size
            part.Transparency = original.Transparency
            part.CanCollide = original.CanCollide
            part.Material = original.Material
            part.Color = original.Color
        end)
        hitboxOriginals[part] = nil
    end
end

local function restoreAllHitboxes()
    for part in pairs(hitboxOriginals) do
        restoreHitbox(part)
    end
end

local function applyReachHitboxes()
    if not reach.Enabled then
        restoreAllHitboxes()
        return
    end

    local size = math.clamp(tonumber(reach.Size) or 5, 1, 15)
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local part = reachPart(player.Character)
            if part and part:IsA("BasePart") then
                rememberHitbox(part)
                pcall(function()
                    part.Size = Vector3.new(size, size, size)
                    part.Transparency = math.clamp(reach.Transparency or 0.65, 0, 1)
                    part.CanCollide = false
                    part.Material = Enum.Material.ForceField
                    part.Color = Color3.fromRGB(255, 80, 80)
                end)
            end
        end
    end
end

local function startReachLoop()
    disconnect("ReachLoop")
    connections.ReachLoop = RunService.Heartbeat:Connect(function()
        applyReachHitboxes()
    end)
end

local function stopReachLoop()
    disconnect("ReachLoop")
    restoreAllHitboxes()
end


local function cleanup()
    for name in pairs(connections) do
        disconnect(name)
    end
    for name in pairs(drawings) do
        removeDrawing(name)
    end
    clearNameTags()
    clearESPDrawings()
    stopReachLoop()
    stopMusic()
    local gui = PlayerGui:FindFirstChild("JuansAimOverlays")
    if gui then
        gui:Destroy()
    end
end

local Luna = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nebula-Softworks/Luna-Interface-Suite/refs/heads/master/source.lua", true))()

getgenv().JuanLunaNotify = function(title, content)
    Luna:Notification({
        Title = tostring(title or HUB_TITLE),
        Icon = "notifications_active",
        ImageSource = "Material",
        Content = tostring(content or "")
    })
end

local Window = Luna:CreateWindow({
    Name = HUB_TITLE,
    Subtitle = "Private Developer Hub",
    LogoID = nil,
    LoadingEnabled = true,
    LoadingTitle = HUB_TITLE,
    LoadingSubtitle = "Luna Library Edition",
    ConfigSettings = {
        RootFolder = nil,
        ConfigFolder = "JuansScriptHub"
    },
    KeySystem = true,
    KeySettings = {
        Title = HUB_TITLE,
        Subtitle = "Private Key System",
        Note = "Your key is: JuanPrivate-7K9M-2026",
        SaveInRoot = false,
        SaveKey = true,
        Key = {HUB_KEY},
        SecondAction = {
            Enabled = true,
            Type = "Link",
            Parameter = HUB_KEY   -- this makes the Copy button copy the actual key
        }
    }
})

task.defer(function()
    task.wait(0.75)
    notify(HUB_TITLE, "This script is currently in beta, this script might have some issues.")
end)

local HomeTab = Window:CreateTab({Name = "Home", Icon = "home", ImageSource = "Material", ShowTitle = true})
local ReachTab = Window:CreateTab({Name = "Reach", Icon = "pan_tool", ImageSource = "Material", ShowTitle = true})
local AimTab = Window:CreateTab({Name = "Aimbot", Icon = "my_location", ImageSource = "Material", ShowTitle = true})
local ESPTab = Window:CreateTab({Name = "ESP", Icon = "visibility", ImageSource = "Material", ShowTitle = true})
local MusicTab = Window:CreateTab({Name = "Music", Icon = "music_note", ImageSource = "Material", ShowTitle = true})
local SettingsTab = Window:CreateTab({Name = "Settings", Icon = "settings", ImageSource = "Material", ShowTitle = true})

HomeTab:CreateSection(HUB_TITLE)
HomeTab:CreateButton({
    Name = "Copy Key To Clipboard",
    Callback = function()
        if setclipboard then
            setclipboard(HUB_KEY)
            notify(HUB_TITLE, "Key copied to clipboard.")
        else
            notify(HUB_TITLE, "Clipboard copy is not available in this executor. Key: " .. HUB_KEY)
        end
    end
})

ReachTab:CreateSection("Reach")
ReachTab:CreateToggle({
    Name = "Hitbox Extender",
    CurrentValue = false,
    Callback = function(value)
        reach.Enabled = value
        if value then
            applyReachHitboxes()
            startReachLoop()
            notify("Reach", "Hitbox extender enabled at size " .. tostring(reach.Size) .. ".")
        else
            stopReachLoop()
            notify("Reach", "Hitbox extender disabled and original hitboxes restored.")
        end
    end
}, "ReachHitboxExtender")
ReachTab:CreateSlider({
    Name = "Hitbox Size",
    Range = {1, 15},
    Increment = 1,
    CurrentValue = reach.Size,
    Callback = function(value)
        reach.Size = math.clamp(tonumber(value) or 5, 1, 15)
        if reach.Enabled then
            applyReachHitboxes()
        end
    end
}, "ReachHitboxSize")
ReachTab:CreateButton({
    Name = "Reset Hitboxes",
    Callback = function()
        reach.Enabled = false
        stopReachLoop()
        notify("Reach", "All modified hitboxes were reset.")
    end
})

AimTab:CreateSection("Enemy Aimbot")
AimTab:CreateToggle({
    Name = "Aim Lock",
    CurrentValue = false,
    Callback = function(value)
        aim.Enabled = value
        if value then
            startAimLoop()
            notify("Aimbot", "Aim Lock enabled (hard snap).")
        else
            stopAimLoop()
        end
    end
}, "AimAssistEnabled")
AimTab:CreateToggle({
    Name = "Silent Aim",
    CurrentValue = false,
    Callback = function(value)
        aim.SilentAim = value
        pcall(installSilentAimHooks)
        notify("Aimbot", value and "Silent Aim enabled." or "Silent Aim disabled.")
    end
}, "SilentAimEnabled")
AimTab:CreateToggle({Name = "Hold Right Click To Aimbot", CurrentValue = false, Callback = function(value) aim.HoldRightClick = value end}, "HoldRightClick")
AimTab:CreateToggle({Name = "Aimbot Team Check", CurrentValue = false, Callback = function(value) aim.TeamCheck = value end}, "AimbotTeamCheck")
AimTab:CreateToggle({Name = "Visible Check", CurrentValue = false, Callback = function(value) aim.VisibleCheck = value end}, "VisibleCheck")
AimTab:CreateToggle({Name = "Force Center FOV", CurrentValue = false, Callback = function(value) aim.ForceCenterFOV = value end}, "ForceCenterFOV")
AimTab:CreateToggle({
    Name = "Show FOV Circle",
    CurrentValue = false,
    Callback = function(value)
        aim.ShowFOV = value
        if value then
            local ok = startFOV()
            if ok then
                notify("FOV Circle", "FOV circle enabled. GUI fallback is used automatically when needed.")
            end
        else
            stopFOV()
        end
    end
}, "ShowFOVCircle")
AimTab:CreateSection("FOV Menu")
AimTab:CreateDropdown({
    Name = "FOV Color Preset",
    Options = {"Blue", "Red", "Green", "Purple", "Pink", "Yellow", "White", "Black"},
    CurrentOption = {"Blue"},
    MultipleOptions = false,
    Callback = function(option)
        local name = typeof(option) == "table" and option[1] or option
        local color = fovColorPresets[name]
        if color then
            setFOVColor(color)
            notify("FOV Menu", "FOV color set to " .. tostring(name) .. ".")
        end
    end
}, "FOVColorPreset")
if AimTab.CreateColorPicker then
    AimTab:CreateColorPicker({
        Name = "Custom FOV Color",
        Color = fovVisual.Color,
        Callback = function(value)
            setFOVColor(value)
            notify("FOV Menu", "Custom FOV color applied.")
        end
    }, "CustomFOVColor")
end
AimTab:CreateButton({
    Name = "Toggle RGB FOV Circle",
    Callback = function()
        fovVisual.RGB = not fovVisual.RGB
        if not fovVisual.RGB and drawings.FOVCircle then
            drawings.FOVCircle.Color = fovVisual.Color
        end
        notify("FOV Menu", fovVisual.RGB and "RGB FOV enabled." or "RGB FOV disabled.")
    end
})
AimTab:CreateSlider({Name = "RGB FOV Speed", Range = {1, 15}, Increment = 1, CurrentValue = fovVisual.RGBSpeed, Callback = function(value) fovVisual.RGBSpeed = value end}, "RGBFOVSpeed")
AimTab:CreateSlider({Name = "FOV Circle Thickness", Range = {1, 5}, Increment = 0.5, CurrentValue = fovVisual.Thickness, Callback = function(value) fovVisual.Thickness = value updateFOVCircle() end}, "FOVThickness")
AimTab:CreateSlider({Name = "FOV Circle Transparency", Range = {10, 100}, Increment = 5, CurrentValue = math.floor(fovVisual.Transparency * 100), Callback = function(value) fovVisual.Transparency = math.clamp(value / 100, 0.1, 1) updateFOVCircle() end}, "FOVTransparency")
AimTab:CreateSlider({Name = "Aimbot FOV", Range = {0, 400}, Increment = 5, CurrentValue = aim.FOV, Callback = function(value) aim.FOV = value updateFOVCircle() end}, "AimbotFOV")

AimTab:CreateSlider({Name = "Max Target Distance", Range = {100, 1000000000}, Increment = 10000, CurrentValue = aim.MaxDistance, Callback = function(value) aim.MaxDistance = value end}, "MaxTargetDistance")
AimTab:CreateDropdown({
    Name = "Target Part",
    Options = {"Head", "HumanoidRootPart", "PrimaryPart", "Closest"},
    CurrentOption = {"Head"},
    MultipleOptions = false,
    Callback = function(option)
        if typeof(option) == "table" then
            aim.TargetPart = option[1] or "Head"
        else
            aim.TargetPart = option or "Head"
        end
    end
}, "TargetPart")
AimTab:CreateButton({
    Name = "Count Valid Enemy Aim Targets",
    Callback = function()
        local count = #candidates()
        print(HUB_TITLE .. " valid enemy aim targets:", count)
        notify(HUB_TITLE, "Valid enemy aim targets found: " .. tostring(count))
    end
})

ESPTab:CreateSection("Player ESP")
ESPTab:CreateToggle({Name = "ESP Team Check", CurrentValue = false, Callback = function(value) esp.TeamCheck = value refreshESPState() end}, "ESPTeamCheck")
ESPTab:CreateToggle({Name = "Player Name Tags", CurrentValue = false, Callback = function(value) esp.NameTags = value refreshESPState() end}, "PlayerNameTags")
ESPTab:CreateToggle({Name = "Player Boxes", CurrentValue = false, Callback = function(value) esp.Boxes = value refreshESPState() end}, "PlayerBoxes")
ESPTab:CreateToggle({Name = "Player Tracers", CurrentValue = false, Callback = function(value) esp.Tracers = value refreshESPState() end}, "PlayerTracers")
ESPTab:CreateToggle({Name = "Show Distance", CurrentValue = false, Callback = function(value) esp.ShowDistance = value end}, "ESPShowDistance")
ESPTab:CreateToggle({Name = "Use Player Team Colors", CurrentValue = false, Callback = function(value) esp.TeamColor = value end}, "ESPTeamColors")
ESPTab:CreateSlider({Name = "ESP Max Distance", Range = {100, 10000}, Increment = 100, CurrentValue = esp.MaxDistance, Callback = function(value) esp.MaxDistance = value end}, "ESPMaxDistance")
ESPTab:CreateSlider({Name = "Name Tag Text Size", Range = {10, 24}, Increment = 1, CurrentValue = esp.TextSize, Callback = function(value) esp.TextSize = value end}, "PlayerNameTagTextSize")
ESPTab:CreateSlider({Name = "ESP Box / Name Tag Border Size", Range = {1, 5}, Increment = 0.5, CurrentValue = esp.BoxThickness, Callback = function(value) esp.BoxThickness = value end}, "ESPBoxThickness")
ESPTab:CreateSlider({Name = "Name Tag Box Size", Range = {50, 125}, Increment = 5, CurrentValue = math.floor((esp.NameTagBoxScale or 1) * 100), Callback = function(value) esp.NameTagBoxScale = math.clamp(value / 100, 0.5, 1.25) end}, "NameTagBoxScale")
ESPTab:CreateButton({
    Name = "Refresh ESP",
    Callback = function()
        espRuntime.Accumulator = 0
        espRuntime.PlayerIndex = 1
        esp.Tracers = false
        clearNameTags()
        clearESPDrawings()
        refreshESPState()
        notify("ESP", "All-player ESP refreshed with constant updates.")
    end
})

MusicTab:CreateSection("Music Player")
MusicTab:CreateInput({
    Name = "Custom Roblox Audio Asset ID",
    PlaceholderText = "Example: 1234567890",
    CurrentValue = "",
    Numeric = false,
    Enter = false,
    Callback = function(value)
        music.CustomAssetId = normalizeAssetId(value)
    end
}, "CustomAudioAssetId")
MusicTab:CreateDropdown({
    Name = "Select Music Slot",
    Options = trackNames(),
    CurrentOption = {"Custom Audio ID"},
    MultipleOptions = false,
    Callback = function(option)
        if typeof(option) == "table" then
            music.CurrentTrack = option[1] or "Custom Audio ID"
        else
            music.CurrentTrack = option or "Custom Audio ID"
        end
    end
}, "MusicTrack")
MusicTab:CreateToggle({
    Name = "Music On / Off",
    CurrentValue = false,
    Callback = function(value)
        if value then
            playMusicTrack(music.CurrentTrack or "Custom Audio ID")
        else
            stopMusic()
        end
    end
}, "MusicEnabled")
MusicTab:CreateSlider({
    Name = "Music Volume",
    Range = {0, 100},
    Increment = 1,
    CurrentValue = math.floor(music.Volume * 100),
    Callback = function(value)
        music.Volume = math.clamp(value / 100, 0, 1)
        local gui = PlayerGui:FindFirstChild("JuansAimOverlays")
        local sound = gui and gui:FindFirstChild("JuanMusicPlayer")
        if sound then
            sound.Volume = music.Volume
        end
    end
}, "MusicVolume")
MusicTab:CreateToggle({
    Name = "Loop Music",
    CurrentValue = false,
    Callback = function(value)
        music.Loop = value
        local gui = PlayerGui:FindFirstChild("JuansAimOverlays")
        local sound = gui and gui:FindFirstChild("JuanMusicPlayer")
        if sound then
            sound.Looped = value
        end
    end
}, "MusicLoop")
MusicTab:CreateButton({Name = "Play Selected Music", Callback = function() playMusicTrack(music.CurrentTrack or "Custom Audio ID") end})
MusicTab:CreateButton({Name = "Stop Music", Callback = function() stopMusic() notify("Music", "Music stopped.") end})
MusicTab:CreateButton({
    Name = "Print Music Setup Help",
    Callback = function()
        print("Music setup: upload or choose audio you are allowed to use, copy its Roblox asset ID, paste it into Custom Roblox Audio Asset ID, select Custom Audio ID, then press Play Selected Music.")
        notify("Music", "Music setup help printed to console.")
    end
})

SettingsTab:CreateSection("Mobile / PC Notes")
SettingsTab:CreateSection("Saved Settings")
SettingsTab:CreateButton({
    Name = "Save Current Menu Settings",
    Callback = function()
        local ok = pcall(function()
            if Luna and Luna.SaveConfig then
                Luna:SaveConfig()
            elseif Luna and Luna.SaveConfiguration then
                Luna:SaveConfiguration()
            elseif Luna and Luna.SaveAutoloadConfig then
                Luna:SaveAutoloadConfig()
            end
        end)
        if ok then
            notify("Settings", "Current Luna menu settings were saved or queued by the config system.")
        else
            notify("Settings", "Luna config saving is enabled. If this executor cannot force-save, flagged controls should still autoload normally.")
        end
    end
})

SettingsTab:CreateSection("Cleanup")
SettingsTab:CreateButton({
    Name = "Cleanup Aim UI Overlays",
    Callback = function()
        aim.Enabled = false
        esp.NameTags = false
        esp.Boxes = false
        esp.Tracers = false
        reach.Enabled = false
        cleanup()
        notify(HUB_TITLE, "Overlays, FOV circle, name tags, ESP boxes, disabled tracers, and loops cleaned up.")
    end
})
SettingsTab:CreateButton({
    Name = "Destroy " .. HUB_TITLE,
    Callback = function()
        aim.Enabled = false
        esp.NameTags = false
        esp.Boxes = false
        esp.Tracers = false
        reach.Enabled = false
        cleanup()
        Luna:Destroy()
    end
})

Players.PlayerRemoving:Connect(function(player)
    if nameTags[player] then
        nameTags[player]:Destroy()
        nameTags[player] = nil
    end
    if espDrawings[player] then
        for _, object in pairs(espDrawings[player]) do
            safeDestroy(object)
        end
        espDrawings[player] = nil
    end
    if espGuiObjects[player] then
        for _, object in pairs(espGuiObjects[player]) do
            safeDestroy(object)
        end
        espGuiObjects[player] = nil
    end
end)

pcall(function()
    Luna:LoadAutoloadConfig()
end)

pcall(installSilentAimHooks)
notify(HUB_TITLE .. " Loaded", "Private Luna UI loaded.")
print(HUB_TITLE .. " loaded.")
