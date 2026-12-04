-- Quantum Raid Client Test V1.0
-- Standalone client UI diagnostic; no automation, game-state changes or remote calls.
local ok, err = pcall(function()
    local Players = game:GetService("Players")
    local player = Players.LocalPlayer
    assert(player, "LocalPlayer non disponibile")
    local playerGui = player:WaitForChild("PlayerGui", 10)
    assert(playerGui, "PlayerGui non disponibile")
    local old = playerGui:FindFirstChild("QuantumRaidClientTest")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "QuantumRaidClientTest"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 50
    local panel = Instance.new("Frame")
    panel.Size = UDim2.new(0.82, 0, 0, 172)
    panel.Position = UDim2.fromScale(0.5, 0.5)
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.BackgroundColor3 = Color3.fromRGB(20, 22, 31)
    panel.Parent = gui
    local constraint = Instance.new("UISizeConstraint")
    constraint.MaxSize = Vector2.new(360, 172)
    constraint.Parent = panel
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = panel

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -24, 0, 40)
    title.Position = UDim2.fromOffset(12, 8)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 19
    title.TextColor3 = Color3.fromRGB(190, 160, 255)
    title.Text = "QUANTUM | CLIENT TEST"
    title.Parent = panel

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -24, 0, 60)
    status.Position = UDim2.fromOffset(12, 52)
    status.BackgroundTransparency = 1
    status.Font = Enum.Font.Gotham
    status.TextSize = 15
    status.TextWrapped = true
    status.TextColor3 = Color3.fromRGB(230, 235, 240)
    status.Text = "Avvio client riuscito.\nInterfaccia disponibile."
    status.Parent = panel

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(1, -24, 0, 36)
    close.Position = UDim2.fromOffset(12, 124)
    close.BackgroundColor3 = Color3.fromRGB(63, 53, 90)
    close.TextColor3 = Color3.fromRGB(255, 255, 255)
    close.Font = Enum.Font.GothamBold
    close.TextSize = 15
    close.Text = "Chiudi"
    close.Parent = panel
    local buttonCorner = Instance.new("UICorner")
    buttonCorner.Parent = close
    close.Activated:Connect(function() gui:Destroy() end)
    gui.Parent = playerGui
    print("[Quantum] Client UI avviata")
end)
if not ok then
    warn("[Quantum] Errore avvio: " .. tostring(err))
end
