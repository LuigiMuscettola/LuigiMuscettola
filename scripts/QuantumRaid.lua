-- Quantum Raid AutoFarm V1.1 - Roblox Studio server-side mechanic
-- Install as a Script in ServerScriptService in an experience you own.
-- Create workspace.RaidEnemies and place raid NPC models inside it.
-- Opt in each participant with the server-set Player attribute RaidAutoFarmEnabled.
local RunService = game:GetService("RunService")
if not RunService:IsServer() then
    warn("Quantum Raid requires Roblox Studio server execution.")
    return
end

local Players = game:GetService("Players")
local Config = table.freeze({
    Enabled = true,
    DetectionRadius = 16000,
    FlightHeight = 40,
    AttackRadius = 100,
    AttackDamage = 25,
    AttackInterval = 0.1,
    ScanInterval = 0.15,
    FlightSpeed = 180,
    MaxStepTime = 0.1,
    FolderName = "RaidEnemies",
    PlayerAttribute = "RaidAutoFarmEnabled"
})

local states = {}
local folder = nil
local enemies = {}
local nextScan = 0
local runningTime = 0
local detectionRadius2 = Config.DetectionRadius ^ 2
local attackRadius2 = Config.AttackRadius ^ 2

local function distance2(a, b)
    local offset = a - b
    return offset:Dot(offset)
end

local function isValid(entry)
    return entry ~= nil and folder ~= nil
        and entry.model.Parent == folder
        and entry.root.Parent == entry.model
        and entry.humanoid.Parent == entry.model
        and entry.humanoid.Health > 0
end

local function refreshEnemies()
    local nextFolder = workspace:FindFirstChild(Config.FolderName)
    if folder ~= nextFolder then
        folder = nextFolder
        enemies = {}
    end
    if runningTime < nextScan then return end
    nextScan = runningTime + Config.ScanInterval
    table.clear(enemies)
    if not folder then return end
    for _, model in ipairs(folder:GetChildren()) do
        if not model:IsA("Model") then continue end
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        local root = model:FindFirstChild("HumanoidRootPart")
        if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart")
            and not Players:GetPlayerFromCharacter(model) then
            table.insert(enemies, {model = model, humanoid = humanoid, root = root})
        end
    end
end

local function nearest(position)
    local best, bestDistance = nil, detectionRadius2
    for _, entry in ipairs(enemies) do
        if isValid(entry) then
            local d = distance2(position, entry.root.Position)
            if d <= bestDistance then
                best, bestDistance = entry, d
            end
        end
    end
    return best
end

local function releaseFlight(state)
    if state.ownsAnchor then
        if state.root and state.root.Parent then
            state.root.Anchored = state.previousAnchor
            state.root.AssemblyLinearVelocity = Vector3.zero
            state.root.AssemblyAngularVelocity = Vector3.zero
        end
        state.ownsAnchor = false
    end
end

local function clearState(player)
    local state = states[player]
    if state then
        releaseFlight(state)
        states[player] = nil
    end
end

local function attackArea(position)
    for _, entry in ipairs(enemies) do
        if isValid(entry) and distance2(position, entry.root.Position) <= attackRadius2 then
            entry.humanoid:TakeDamage(Config.AttackDamage)
        end
    end
end

local function updatePlayer(player, dt)
    if not Config.Enabled or player:GetAttribute(Config.PlayerAttribute) ~= true then
        clearState(player)
        return
    end
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
        clearState(player)
        return
    end
    local state = states[player]
    if not state or state.root ~= root then
        clearState(player)
        state = {root = root, target = nil, nextTargetScan = 0,
            nextAttack = 0, ownsAnchor = false, previousAnchor = false}
        states[player] = state
    end
    if not isValid(state.target) or
        distance2(root.Position, state.target.root.Position) > detectionRadius2 then
        state.target = nil
        if runningTime >= state.nextTargetScan then
            state.nextTargetScan = runningTime + Config.ScanInterval
            state.target = nearest(root.Position)
        end
    end
    if not state.target then
        releaseFlight(state)
        return
    end
    -- Do not interfere with an anchor owned by another game mechanic.
    if not state.ownsAnchor then
        if root.Anchored then return end
        state.previousAnchor = root.Anchored
        root.Anchored = true
        state.ownsAnchor = true
    end
    local destination = state.target.root.Position + Vector3.new(0, Config.FlightHeight, 0)
    local offset = destination - root.Position
    local remaining = offset.Magnitude
    if remaining > 0.001 then
        local step = math.min(remaining, Config.FlightSpeed * dt)
        root.CFrame = root.CFrame + offset * (step / remaining)
    end
    -- Never burst missed attacks after a server stall.
    if runningTime >= state.nextAttack and
        distance2(root.Position, state.target.root.Position) <= attackRadius2 then
        state.nextAttack = runningTime + Config.AttackInterval
        attackArea(root.Position)
    end
end

local heartbeat = RunService.Heartbeat:Connect(function(dt)
    runningTime += dt
    refreshEnemies()
    local stepTime = math.min(dt, Config.MaxStepTime)
    for _, player in ipairs(Players:GetPlayers()) do
        updatePlayer(player, stepTime)
    end
end)

local leaving = Players.PlayerRemoving:Connect(clearState)
script.Destroying:Connect(function()
    heartbeat:Disconnect()
    leaving:Disconnect()
    for player in pairs(states) do
        clearState(player)
    end
end)
