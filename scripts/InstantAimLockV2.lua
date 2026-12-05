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
Title.Text = "INSTANT AIMLOCK V2.5"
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
local ResetKenAttempt

local KenToggle = Instance.new("TextButton", Frame)
KenToggle.Size = UDim2.new(1, -16, 0, 30)
KenToggle.Position = UDim2.fromOffset(8, 143)
KenToggle.TextColor3 = Color3.new(1, 1, 1)
KenToggle.BackgroundColor3 = Color3.fromRGB(25, 150, 80)
KenToggle.Text = "AUTO ISTINTO: ON"
Instance.new("UICorner", KenToggle)
KenToggle.Activated:Connect(function()
    AutoKenEnabled = not AutoKenEnabled
    if ResetKenAttempt then ResetKenAttempt() end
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
    Title.Text = Expanded and "AIMLOCK V2.5 [-]" or "AIMLOCK [+]"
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

-- Multiple activation paths, with confirmation before another toggle.
local kenConnections = {}
local lastCharacter
local nextAttempt = 0
local attempts = 0
local alive = true
local wasActive = false
local inFlight = false
local lastMethod = ""
local lastError = ""
local CAS = game:GetService("ContextActionService")

local function Track(connection)
    table.insert(kenConnections, connection)
end

ResetKenAttempt = function()
    nextAttempt = 0
    attempts = 0
    lastMethod = ""
    lastError = ""
end

local function IsKenActive(character)
    if CollectionService:HasTag(character, "Ken") then
        return true, "Ken"
    end
    local screen = PG:FindFirstChild("ScreenGui")
    local effect = screen and screen:FindFirstChild("ImageLabel")
    if screen and screen:IsA("ScreenGui") and screen.Enabled
        and effect and effect:IsA("ImageLabel") and effect.Visible then
        return true, "HUD"
    end
    return false
end

local function TryMobileAction()
    if not UIS.TouchEnabled or type(firesignal) ~= "function" then
        error("azione touch non supportata")
    end
    local candidate
    for name, info in pairs(CAS:GetAllBoundActionInfo()) do
        local lower = string.lower(name)
        local match = lower == "ken" or lower == "instinct"
            or lower == "observation" or lower == "observationhaki"
            or lower == "kenhaki" or lower == "toggleinstinct"
            or lower == "toggleken"
        if match then
            local button = CAS:GetButton(name)
            if button and button:IsA("GuiButton") and button.Visible then
                if candidate and candidate ~= button then
                    error("azione touch ambigua")
                end
                candidate = button
            end
        end
    end
    if not candidate then error("azione touch non trovata") end
    firesignal(candidate.Activated)
end

local methods = {
    {name = "Touch", run = TryMobileAction},
    {name = "CommE", run = function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local remote = remotes and remotes:FindFirstChild("CommE")
        if not remote or not remote:IsA("RemoteEvent") then
            error("CommE assente")
        end
        remote:FireServer("Ken", true)
    end},
    {name = "VirtualUser", run = function()
        local vu = game:GetService("VirtualUser")
        vu:CaptureController()
        vu:SetKeyDown("0x65")
        vu:SetKeyUp("0x65")
    end},
    {name = "Tasto E", run = function()
        local vim = game:GetService("VirtualInputManager")
        vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
        RunService.Heartbeat:Wait()
        vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
    end},
}

CheckKen = function()
    if not alive or not GUI.Parent then return end
    if not AutoKenEnabled then
        SetKenStatus("Istinto AUTO: OFF")
        return
    end

    local character = LP.Character
    if character ~= lastCharacter then
        lastCharacter = character
        wasActive = false
        ResetKenAttempt()
    end
    if not character or not GetRoot(LP) then
        SetKenStatus("Istinto: attesa respawn")
        return
    end

    local active, source = IsKenActive(character)
    if active then
        if not wasActive then ResetKenAttempt() end
        wasActive = true
        SetKenStatus("Istinto: ATTIVO (" .. source .. ")")
        return
    end
    if wasActive then
        wasActive = false
        ResetKenAttempt()
    end
    if inFlight or UIS:GetFocusedTextBox() or os.clock() < nextAttempt then
        return
    end

    -- Try one method at a time; don't toggle again while waiting for confirmation.
    local method = methods[(attempts % #methods) + 1]
    attempts = attempts + 1
    lastMethod = method.name
    inFlight = true
    local thisAttempt = attempts
    task.spawn(function()
        local ok, err = pcall(method.run)
        inFlight = false
        if not alive or not GUI.Parent or LP.Character ~= character or not AutoKenEnabled then
            return
        end
        if IsKenActive(character) then
            CheckKen()
            return
        end
        if ok then
            nextAttempt = os.clock() + 1.5
            SetKenStatus("Istinto: " .. method.name .. " #" .. thisAttempt .. " / attesa")
        else
            lastError = tostring(err)
            warn("[AimLock Ken] " .. method.name .. ": " .. lastError)
            nextAttempt = os.clock() + 0.1
            SetKenStatus("Istinto: " .. method.name .. " non disponibile")
        end
    end)
end

Track(CollectionService:GetInstanceAddedSignal("Ken"):Connect(function(instance)
    if instance == LP.Character then CheckKen() end
end))
Track(CollectionService:GetInstanceRemovedSignal("Ken"):Connect(function(instance)
    if instance == LP.Character then CheckKen() end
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
