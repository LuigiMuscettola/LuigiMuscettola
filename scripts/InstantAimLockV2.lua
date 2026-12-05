local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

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
Frame.Position = UDim2.new(1, -235, 0.3, 0)
Frame.BackgroundColor3 = Color3.fromRGB(18, 18, 25)

Instance.new("UICorner", Frame)

local Title = Instance.new("TextLabel", Frame)
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundTransparency = 1
Title.Text = "INSTANT AIMLOCK V2.2"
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
local RetryInterval = 1

local KenToggle = Instance.new("TextButton", Frame)
KenToggle.Size = UDim2.new(1, -16, 0, 30)
KenToggle.Position = UDim2.fromOffset(8, 143)
KenToggle.TextColor3 = Color3.new(1, 1, 1)
KenToggle.BackgroundColor3 = Color3.fromRGB(25, 150, 80)
KenToggle.Text = "AUTO ISTINTO: ON"
Instance.new("UICorner", KenToggle)
KenToggle.Activated:Connect(function()
    AutoKenEnabled = not AutoKenEnabled
    KenToggle.Text = AutoKenEnabled and "AUTO ISTINTO: ON" or "AUTO ISTINTO: OFF"
    KenToggle.BackgroundColor3 = AutoKenEnabled and Color3.fromRGB(25, 150, 80) or Color3.fromRGB(150, 40, 45)
end)

local function SetKenStatus(message)
    if GUI.Parent and InstinctStatus.Text ~= message then
        InstinctStatus.Text = message
    end
end

task.spawn(function()
    while GUI.Parent do
        if AutoKenEnabled then
            local character = LP.Character
            if character and GetRoot(LP) then
                if CollectionService:HasTag(character, "Ken") then
                    SetKenStatus("Istinto: ATTIVO")
                else
                    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                    local remote = remotes and remotes:FindFirstChild("CommE")
                    if remote and remote:IsA("RemoteEvent") then
                        local ok = pcall(function()
                            remote:FireServer("Ken", true)
                        end)
                        SetKenStatus(ok and "Istinto: richiesta ON" or "Istinto: errore invio")
                    else
                        SetKenStatus("Istinto: CommE non disponibile")
                    end
                end
            else
                SetKenStatus("Istinto: attesa respawn")
            end
        else
            SetKenStatus("Istinto AUTO: OFF")
        end
        task.wait(RetryInterval)
    end
end)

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
