-- Quantum Raid AutoFarm V1.0
-- ServerScriptService
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = {
    Enabled = true,
    DetectionRadius = 16000,
    FlightHeight = 40,
    AttackRadius = 100,
    AttackDamage = 25,
    AttackInterval = 0.1,
    FlightSpeed = 180
}
local Enemies = workspace:WaitForChild("Enemies")
local States = {}
local function getNearestEnemy(position)
    local nearest = nil
    local minDistance = Config.DetectionRadius
    for _, npc in ipairs(Enemies:GetChildren()) do
        local humanoid = npc:FindFirstChildOfClass("Humanoid")
        local root = npc:FindFirstChild("HumanoidRootPart")
        if humanoid and root and humanoid.Health > 0 then
            local distance = (root.Position - position).Magnitude
            if distance < minDistance then
                nearest = root
                minDistance = distance
            end
        end
    end
    return nearest
end
local function attackArea(position)
    for _, npc in ipairs(Enemies:GetChildren()) do
        local humanoid = npc:FindFirstChildOfClass("Humanoid")
        local root = npc:FindFirstChild("HumanoidRootPart")
        if humanoid and root and humanoid.Health > 0 then
            if (root.Position - position).Magnitude <= Config.AttackRadius then
                humanoid:TakeDamage(Config.AttackDamage)
            end
        end
    end
end
RunService.Heartbeat:Connect(function(dt)
    if not Config.Enabled then return end
    for _, player in ipairs(Players:GetPlayers()) do
        local character = player.Character
        if not character then continue end
        local root = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not root or not humanoid or humanoid.Health <= 0 then continue end
        local target = getNearestEnemy(root.Position)
        if not target then continue end
        local destination = target.Position + Vector3.new(0, Config.FlightHeight, 0)
        local offset = destination - root.Position
        if offset.Magnitude > 0.1 then
            local movement = offset.Unit * math.min(offset.Magnitude, Config.FlightSpeed * dt)
            root.CFrame = root.CFrame + movement
            root.AssemblyLinearVelocity = Vector3.zero
        end
        local now = os.clock()
        local lastAttack = States[player] or 0
        if now - lastAttack >= Config.AttackInterval then
            attackArea(root.Position)
            States[player] = now
        end
    end
end)
Players.PlayerRemoving:Connect(function(player)
    States[player] = nil
end)
