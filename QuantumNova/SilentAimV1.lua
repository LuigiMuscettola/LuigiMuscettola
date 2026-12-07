-- QuantumNova | Silent Aim V2.0 Fluid
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local Mouse = LP:GetMouse()
local env = getgenv and getgenv() or _G
local State = env.SilentAimState or {Enabled = false, Target = nil, Installed = false}
env.SilentAimState = State

if State.Cleanup then State.Cleanup() end
State.Enabled = false
if State.Target and State.Target.Parent ~= Players then State.Target = nil end

local connections = {}
local targetConnections = {}
local function connect(signal, fn, bucket)
    local c = signal:Connect(fn)
    table.insert(bucket or connections, c)
    return c
end
local function disconnectAll(bucket)
    for _, c in ipairs(bucket) do c:Disconnect() end
    table.clear(bucket)
end

-- Read current position only when a consumer requests mouse aim.
-- No polling loops, waits, camera writes or automated attacks.
State.Resolve = function()
    if not State.Enabled then return nil end
    local target = State.Target
    if not target or target.Parent ~= Players then return nil end
    local char = target.Character
    if not char then return nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return nil end
    return char:FindFirstChild("HumanoidRootPart")
end

local hookError
if not State.Installed then
    if type(hookmetamethod) ~= "function" then
        hookError = "Hook non disponibile"
    else
        local oldIndex
        local handler = function(self, key)
            if self == Mouse and State.Enabled and
                (key == "Hit" or key == "hit" or key == "Target" or key == "target") then
                local part = State.Resolve()
                if part then
                    if key == "Hit" or key == "hit" then return part.CFrame end
                    return part
                end
            end
            return oldIndex(self, key)
        end
        local ok, original = pcall(function()
            return hookmetamethod(game, "__index", newcclosure and newcclosure(handler) or handler)
        end)
        if ok and type(original) == "function" then
            oldIndex = original
            State.Installed = true
            State.HookVersion = 2
        else
            hookError = "Installazione hook fallita"
        end
    end
elseif State.HookVersion ~= 2 then
    hookError = "Rientra nel gioco per aggiornare V1"
end

local parent = LP:WaitForChild("PlayerGui")
local previous = parent:FindFirstChild("SilentAimV1")
if previous then previous:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SilentAimV1"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = parent

local C = {
    bg = Color3.fromRGB(20, 23, 31),
    panel = Color3.fromRGB(33, 39, 51),
    text = Color3.fromRGB(240, 244, 250),
    muted = Color3.fromRGB(165, 176, 195),
    green = Color3.fromRGB(28, 132, 91),
    red = Color3.fromRGB(128, 48, 57),
    blue = Color3.fromRGB(47, 94, 151)
}

local function make(class, holder, props)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = holder
    return obj
end
local function corner(obj, radius)
    make("UICorner", obj, {CornerRadius = UDim.new(0, radius or 8)})
end

local frame = make("Frame", gui, {
    Size = UDim2.fromOffset(250, 262),
    Position = UDim2.new(0.5, -125, 0, 10),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true,
    ClipsDescendants = true
})
corner(frame, 12)
local header = make("TextLabel", frame, {
    Size = UDim2.new(1, -82, 0, 34), Position = UDim2.fromOffset(10, 0),
    Text = "SILENT AIM V2.0", TextColor3 = C.text, TextSize = 14,
    Font = Enum.Font.GothamBold, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left, Active = true
})

local function button(holder, text, pos, size)
    local b = make("TextButton", holder, {
        Position = pos, Size = size, BackgroundColor3 = C.panel,
        BorderSizePixel = 0, TextColor3 = C.text,
        Font = Enum.Font.GothamMedium, TextSize = 13, Text = text,
        TextTruncate = Enum.TextTruncate.AtEnd
    })
    corner(b)
    return b
end
local minimize = button(frame, "-", UDim2.new(1, -68, 0, 4), UDim2.fromOffset(30, 26))
local close = button(frame, "X", UDim2.new(1, -34, 0, 4), UDim2.fromOffset(30, 26))
local body = make("Frame", frame, {
    Position = UDim2.fromOffset(8, 36), Size = UDim2.new(1, -16, 1, -44),
    BackgroundTransparency = 1
})
local toggle = button(body, "OFF", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 32))
local status = make("TextLabel", body, {
    Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 0, 26),
    BackgroundTransparency = 1, TextColor3 = C.muted, TextSize = 12,
    Font = Enum.Font.Gotham, TextTruncate = Enum.TextTruncate.AtEnd
})
local search = make("TextBox", body, {
    Position = UDim2.fromOffset(0, 66), Size = UDim2.new(1, 0, 0, 30),
    BackgroundColor3 = C.panel, BorderSizePixel = 0,
    Text = "", PlaceholderText = "Cerca giocatore...",
    PlaceholderColor3 = C.muted, TextColor3 = C.text,
    Font = Enum.Font.Gotham, TextSize = 13, ClearTextOnFocus = false
})
corner(search)
local list = make("ScrollingFrame", body, {
    Position = UDim2.fromOffset(0, 102), Size = UDim2.new(1, 0, 1, -102),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 4, CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y
})
make("UIListLayout", list, {
    Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder
})

local rows = {}
local alive = true
local function update()
    if not alive then return end
    toggle.Text = State.Enabled and "SILENT AIM: ON" or "SILENT AIM: OFF"
    toggle.BackgroundColor3 = State.Enabled and C.green or C.red
    local target = State.Target
    if hookError then
        status.Text = hookError
    elseif not target then
        status.Text = "Seleziona un giocatore"
    else
        local char = target.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local ready = hum and hum.Health > 0 and char:FindFirstChild("HumanoidRootPart")
        status.Text = target.Name .. (ready and " | Pronto" or " | Attesa respawn")
    end
    for player, row in pairs(rows) do
        row.BackgroundColor3 = player == target and C.blue or C.panel
    end
end

local function bindTarget()
    disconnectAll(targetConnections)
    local target = State.Target
    if not target then update(); return end
    local function onCharacter()
        if alive then bindTarget() end
    end
    connect(target.CharacterAdded, onCharacter, targetConnections)
    connect(target.CharacterRemoving, function()
        if alive then task.defer(update) end
    end, targetConnections)
    local char = target.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            connect(hum.Died, update, targetConnections)
        end
        connect(char.ChildAdded, function(child)
            if child:IsA("Humanoid") then
                onCharacter()
            elseif child.Name == "HumanoidRootPart" then
                update()
            end
        end, targetConnections)
        connect(char.ChildRemoved, function(child)
            if child.Name == "HumanoidRootPart" then update() end
        end, targetConnections)
    end
    update()
end

local function refresh()
    if not alive then return end
    local query = string.lower(search.Text)
    local ordered = {}
    local present = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP then
            present[player] = true
            local match = query == "" or string.find(string.lower(player.Name), query, 1, true)
                or string.find(string.lower(player.DisplayName), query, 1, true)
            if match then table.insert(ordered, player) end
        end
    end
    for player, row in pairs(rows) do
        if not present[player] then
            row:Destroy()
            rows[player] = nil
        else
            row.Visible = false
        end
    end
    table.sort(ordered, function(a, b)
        return string.lower(a.Name) < string.lower(b.Name)
    end)
    for index, player in ipairs(ordered) do
        local row = rows[player]
        if not row then
            local p = player
            local name = p.DisplayName == p.Name and p.Name or p.DisplayName .. " (@" .. p.Name .. ")"
            row = button(list, name, UDim2.fromOffset(0, 0), UDim2.new(1, -6, 0, 30))
            rows[p] = row
            row.Activated:Connect(function()
                if p.Parent == Players then
                    State.Target = p
                    bindTarget()
                end
            end)
        end
        row.LayoutOrder = index
        row.Visible = true
    end
    update()
end

local pending = false
local function queueRefresh()
    if pending or not alive then return end
    pending = true
    task.defer(function()
        pending = false
        refresh()
    end)
end

connect(search:GetPropertyChangedSignal("Text"), queueRefresh)
connect(Players.PlayerAdded, queueRefresh)
connect(Players.PlayerRemoving, function(player)
    if State.Target == player then
        State.Enabled = false
        State.Target = nil
        bindTarget()
    end
    queueRefresh()
end)

connect(toggle.Activated, function()
    if hookError or not State.Installed or not State.Target then update(); return end
    State.Enabled = not State.Enabled
    update()
end)

local collapsed = false
connect(minimize.Activated, function()
    collapsed = not collapsed
    body.Visible = not collapsed
    frame.Size = UDim2.fromOffset(250, collapsed and 34 or 262)
    minimize.Text = collapsed and "+" or "-"
end)

-- Touch/mouse drag only on the header; game controls remain untouched.
local dragInput, dragStart, startPosition
connect(header.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.Touch or
        input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragInput = input
        dragStart = input.Position
        startPosition = frame.AbsolutePosition
    end
end)
connect(UIS.InputChanged, function(input)
    if not dragInput then return end
    local isTouch = dragInput.UserInputType == Enum.UserInputType.Touch
    if (isTouch and input ~= dragInput) or
        (not isTouch and input.UserInputType ~= Enum.UserInputType.MouseMovement) then return end
    local delta = input.Position - dragStart
    local size = gui.AbsoluteSize
    frame.Position = UDim2.fromOffset(
        math.clamp(startPosition.X + delta.X, 0, math.max(0, size.X - frame.AbsoluteSize.X)),
        math.clamp(startPosition.Y + delta.Y, 0, math.max(0, size.Y - frame.AbsoluteSize.Y))
    )
end)
connect(UIS.InputEnded, function(input)
    if input == dragInput then dragInput = nil end
end)

local function cleanup()
    if not alive then return end
    alive = false
    State.Enabled = false
    disconnectAll(targetConnections)
    disconnectAll(connections)
    gui:Destroy()
    if State.Cleanup == cleanup then State.Cleanup = nil end
end
State.Cleanup = cleanup
connect(close.Activated, cleanup)

bindTarget()
refresh()
