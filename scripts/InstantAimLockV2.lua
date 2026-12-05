local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local ID = "InstantAimLock"
local Enabled = false
local MaxDistance = math.huge

RunService:UnbindFromRenderStep(ID)

if PG:FindFirstChild(ID) then
    PG[ID]:Destroy()
end

local GUI = Instance.new("ScreenGui")
GUI.Name = ID
GUI.ResetOnSpawn = false
GUI.Parent = PG

local Frame = Instance.new("Frame", GUI)
Frame.Size = UDim2.fromOffset(220, 217)
Frame.AnchorPoint = Vector2.new(0.5, 0)
Frame.Position = UDim2.new(0.5, 0, 0, 8)
Frame.ClipsDescendants = true
Frame.BackgroundColor3 = Color3.fromRGB(18, 18, 25)

Instance.new("UICorner", Frame)

local Title = Instance.new("TextButton", Frame)
Title.AutoButtonColor = false
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundTransparency = 1
Title.Text = "INSTANT AIMLOCK V2.4"
Title.TextColor3 = Color3.fromRGB(170, 130, 255)
Title.TextSize = 16

local Status = Instance.new("TextLabel", Frame)
Status.Size = UDim2.new(1, 0, 0, 40)
Status.Position = UDim2.fromOffset(0, 30)
Status.BackgroundTransparency = 1
Status.TextColor3 = Color3.new(1, 1, 1)
Status.Text = "Nessun bersaglio"
Status.TextWrapped = true

local Toggle = Instance.new("TextButton", Frame)
Toggle.Size = UDim2.new(1, -16, 0, 32)
Toggle.Position = UDim2.fromOffset(8, 73)
Toggle.BackgroundColor3 = Color3.fromRGB(150, 40, 45)
Toggle.TextColor3 = Color3.new(1, 1, 1)
Toggle.Text = "AUTO AIM: OFF"

Instance.new("UICorner", Toggle)

local Close = Instance.new("TextButton", Frame)
Close.Size = UDim2.new(1, -16, 0, 30)
Close.Position = UDim2.fromOffset(8, 179)
Close.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
Close.TextColor3 = Color3.new(1, 1, 1)
Close.Text = "CHIUDI"

Instance.new("UICorner", Close)

local function GetRoot(Player)
    local Character = Player.Character
    if not Character then return nil end

    local Humanoid = Character:FindFirstChildOfClass("Humanoid")

    if not Humanoid or Humanoid.Health <= 0 then
        return nil
    end

    return Character:FindFirstChild("HumanoidRootPart")
end

local InstinctStatus = Instance.new("TextLabel", Frame)
InstinctStatus.Size = UDim2.new(1, -12, 0, 30)
InstinctStatus.Position = UDim2.fromOffset(6, 108)
InstinctStatus.BackgroundTransparency = 1
InstinctStatus.TextColor3 = Color3.fromRGB(180, 190, 220)
InstinctStatus.TextSize = 12
InstinctStatus.TextWrapped = true
InstinctStatus.Text = "Istinto: in attesa"

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AutoKenEnabled = true
local CheckKen

local KenToggle = Instance.new("TextButton", Frame)
KenToggle.Size = UDim2.new(1, -16, 0, 30)
KenToggle.Position = UDim2.fromOffset(8, 143)
KenToggle.TextColor3 = Color3.new(1, 1, 1)
KenToggle.BackgroundColor3 = Color3.fromRGB(25, 150, 80)
KenToggle.Text = "AUTO ISTINTO: ON"
Instance.new("UICorner", KenToggle)
KenToggle.Activated:Connect(function()
    AutoKenEnabled = not AutoKenEnabled
    if CheckKen then CheckKen() end
    KenToggle.Text = AutoKenEnabled and "AUTO ISTINTO: ON" or "AUTO ISTINTO: OFF"
    KenToggle.BackgroundColor3 = AutoKenEnabled and Color3.fromRGB(25, 150, 80) or Color3.fromRGB(150, 40, 45)
end)

-- Only move or collapse this script's own GUI.
-- Never modify the game's mobile control positions.
local Expanded = not UIS.TouchEnabled
local Dragging = false
local DragInput = nil
local StartInput = nil
local StartPosition = nil
local Moved = false

local function SetExpanded(value)
    Expanded = value
    Frame.Size = UDim2.fromOffset(Expanded and 220 or 124, Expanded and 217 or 34)
    Title.Text = Expanded and "AIMLOCK V2.4 [-]" or "AIMLOCK [+]"
    for _, item in ipairs({Status, Toggle, InstinctStatus, KenToggle, Close}) do
        item.Visible = Expanded
    end
end

SetExpanded(Expanded)

Title.InputBegan:Connect(function(input)
    if Dragging then return end
    if input.UserInputType ~= Enum.UserInputType.Touch
        and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    Dragging = true
    DragInput = input
    StartInput = input.Position
    StartPosition = Frame.AbsolutePosition
    Moved = false
end)

local dragConnection = UIS.InputChanged:Connect(function(input)
    if not Dragging then return end
    if DragInput.UserInputType == Enum.UserInputType.Touch then
        if input ~= DragInput then return end
    elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
        return
    end
    local delta = input.Position - StartInput
    if delta.Magnitude < 8 and not Moved then return end
    Moved = true
    local area = GUI.AbsoluteSize
    local size = Frame.AbsoluteSize
    local x = math.clamp(StartPosition.X + delta.X, 0, math.max(0, area.X - size.X))
    local y = math.clamp(StartPosition.Y + delta.Y, 0, math.max(0, area.Y - size.Y))
    Frame.AnchorPoint = Vector2.zero
    Frame.Position = UDim2.fromOffset(x, y)
end)

local endConnection = UIS.InputEnded:Connect(function(input)
    if not Dragging then return end
    if input ~= DragInput then return end
    Dragging = false
    DragInput = nil
    if not Moved then
        SetExpanded(not Expanded)
        local area = GUI.AbsoluteSize
        local size = Frame.AbsoluteSize
        local p = Frame.AbsolutePosition
        Frame.AnchorPoint = Vector2.zero
        Frame.Position = UDim2.fromOffset(
            math.clamp(p.X, 0, math.max(0, area.X - size.X)),
            math.clamp(p.Y, 0, math.max(0, area.Y - size.Y))
        )
    end
end)

GUI.Destroying:Connect(function()
    dragConnection:Disconnect()
    endConnection:Disconnect()
end)

local function SetKenStatus(message)
    if GUI.Parent and InstinctStatus.Text ~= message then
        InstinctStatus.Text = message
    end
end

-- Reactive controller; no fixed wait before the first activation.
local kenConnections = {}
local lastCharacter = nil
local nextAttempt = 0
local attempts = 0
local alive = true

local function Track(connection)
    table.insert(kenConnections, connection)
end

local function ResetKenAttempt()
    nextAttempt = 0
    attempts = 0
end

CheckKen = function()
    if not alive or not GUI.Parent then return end
    if not AutoKenEnabled then
        SetKenStatus("Istinto AUTO: OFF")
        return
    end

    local character = LP.Character
    if character ~= lastCharacter then
        lastCharacter = character
        ResetKenAttempt()
    end
    if not character or not GetRoot(LP) then
        SetKenStatus("Istinto: attesa respawn")
        return
    end

    if CollectionService:HasTag(character, "Ken") then
        ResetKenAttempt()
        SetKenStatus("Istinto: ATTIVO")
        return
    end

    local now = os.clock()
    if now < nextAttempt then return end

    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local remote = remotes and remotes:FindFirstChild("CommE")
    if not remote or not remote:IsA("RemoteEvent") then
        nextAttempt = now + 0.5
        SetKenStatus("Istinto: remoto non disponibile")
        return
    end

    -- Bound retries when the server does not confirm activation.
    attempts = attempts + 1
    nextAttempt = now + (attempts <= 4 and 0.25 or 0.5)

    local ok = pcall(function()
        remote:FireServer("Ken", true)
    end)
    SetKenStatus(ok and "Istinto: attesa conferma" or "Istinto: errore invio")
end

Track(CollectionService:GetInstanceAddedSignal("Ken"):Connect(function(instance)
    if instance == LP.Character then
        CheckKen()
    end
end))

Track(CollectionService:GetInstanceRemovedSignal("Ken"):Connect(function(instance)
    if instance == LP.Character then
        ResetKenAttempt()
        CheckKen()
    end
end))

Track(LP.CharacterAdded:Connect(function()
    ResetKenAttempt()
    CheckKen()
end))

Track(RunService.Heartbeat:Connect(CheckKen))

GUI.Destroying:Connect(function()
    alive = false
    for _, connection in ipairs(kenConnections) do
        connection:Disconnect()
    end
    table.clear(kenConnections)
end)

CheckKen()

local function GetNearestTarget()
    local MyRoot = GetRoot(LP)
    if not MyRoot then return nil end

    local NearestPlayer = nil
    local NearestRoot = nil
    local NearestDistance = MaxDistance

    for _, Player in ipairs(Players:GetPlayers()) do
        if Player ~= LP then
            local Root = GetRoot(Player)

            if Root then
                local Distance = (
                    Root.Position - MyRoot.Position
                ).Magnitude

                if Distance < NearestDistance then
                    NearestDistance = Distance
                    NearestPlayer = Player
                    NearestRoot = Root
                end
            end
        end
    end

    return NearestPlayer, NearestRoot, NearestDistance
end

Toggle.Activated:Connect(function()
    Enabled = not Enabled

    Toggle.Text = Enabled
        and "AUTO AIM: ON"
        or "AUTO AIM: OFF"

    Toggle.BackgroundColor3 = Enabled
        and Color3.fromRGB(25, 150, 80)
        or Color3.fromRGB(150, 40, 45)

    if not Enabled then
        Status.Text = "Disattivato"
    end
end)

Close.Activated:Connect(function()
    Enabled = false
    RunService:UnbindFromRenderStep(ID)
    GUI:Destroy()
end)

RunService:BindToRenderStep(
    ID,
    Enum.RenderPriority.Camera.Value + 1,
    function()
        if not Enabled then return end

        local Target, Root, Distance = GetNearestTarget()
        local Camera = workspace.CurrentCamera

        if Target and Root and Camera then
            Camera.CFrame = CFrame.lookAt(
                Camera.CFrame.Position,
                Root.Position
            )

            Status.Text = string.format(
                "%s | %d studs",
                Target.Name,
                math.floor(Distance)
            )
        else
            Status.Text = "Ricerca bersaglio..."
        end
    end
)
