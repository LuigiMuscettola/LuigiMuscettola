local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local Mouse = LP:GetMouse()

local env = getgenv and getgenv() or _G
if not env.SilentAimState then
    env.SilentAimState = {Enabled = false, Target = nil, Installed = false}
end
local State = env.SilentAimState

if not hookmetamethod then
    warn("Hook non supportato dall'executor")
    return
end

local function GetTargetPart()
    if not State.Enabled then return nil end
    local target = State.Target
    if not target or target.Parent ~= Players then return nil end
    local char = target.Character
    if not char then return nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return nil end
    return char:FindFirstChild("HumanoidRootPart")
end

if not State.Installed then
    local oldIndex
    local handler = function(self, key)
        if self == Mouse and State.Enabled then
            local part = GetTargetPart()
            if part then
                if key == "Hit" or key == "hit" then
                    return part.CFrame
                elseif key == "Target" or key == "target" then
                    return part
                end
            end
        end
        return oldIndex(self, key)
    end
    oldIndex = hookmetamethod(game, "__index",
        newcclosure and newcclosure(handler) or handler)
    State.Installed = true
end

local parent = LP:WaitForChild("PlayerGui")
local previous = parent:FindFirstChild("SilentAimV1")
if previous then previous:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SilentAimV1"
gui.ResetOnSpawn = false
gui.Parent = parent

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(230, 240)
frame.Position = UDim2.new(0.5, -115, 0, 15)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame)

local function Button(text, y, height, holder)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -12, 0, height)
    b.Position = UDim2.fromOffset(6, y)
    b.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 14
    b.Text = text
    b.Parent = holder
    Instance.new("UICorner", b)
    return b
end

local title = Button("SILENT AIM V1.0", 5, 28, frame)
local toggle = Button("Silent Aim: OFF", 38, 30, frame)
local selected = Button("Target: Nessuno", 73, 28, frame)
local refresh = Button("Aggiorna giocatori", 106, 28, frame)

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -12, 0, 94)
list.Position = UDim2.fromOffset(6, 140)
list.BackgroundTransparency = 1
list.ScrollBarThickness = 4
list.CanvasSize = UDim2.fromOffset(0, 0)
list.Parent = frame

local function UpdateStatus()
    toggle.Text = State.Enabled and "Silent Aim: ON" or "Silent Aim: OFF"
    toggle.BackgroundColor3 = State.Enabled
        and Color3.fromRGB(25, 140, 80)
        or Color3.fromRGB(150, 40, 40)
    selected.Text = State.Target and "Target: " .. State.Target.Name
        or "Target: Nessuno"
end

local function RefreshPlayers()
    list:ClearAllChildren()
    local y = 0
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP then
            local b = Button(player.Name, y, 28, list)
            b.Activated:Connect(function()
                State.Target = player
                UpdateStatus()
            end)
            y = y + 32
        end
    end
    list.CanvasSize = UDim2.fromOffset(0, y)
end

toggle.Activated:Connect(function()
    State.Enabled = not State.Enabled
    UpdateStatus()
end)
refresh.Activated:Connect(RefreshPlayers)

local minimized = false
title.Activated:Connect(function()
    minimized = not minimized
    frame.Size = UDim2.fromOffset(230, minimized and 38 or 240)
    toggle.Visible = not minimized
    selected.Visible = not minimized
    refresh.Visible = not minimized
    list.Visible = not minimized
end)
RefreshPlayers()
UpdateStatus()
