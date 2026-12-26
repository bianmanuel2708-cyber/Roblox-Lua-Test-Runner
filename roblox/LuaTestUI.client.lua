-- LuaTestUI.client.lua
-- Colocar en StarterPlayer/StarterPlayerScripts.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local event = ReplicatedStorage:WaitForChild("LuaTestRemotes"):WaitForChild("TestEvent")

local gui = Instance.new("ScreenGui")
gui.Name = "LuaTestInterface"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(500, 420)
frame.Position = UDim2.new(0.5, -250, 0.5, -210)
frame.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local function label(parent, text, size, position)
    local item = Instance.new("TextLabel")
    item.Size, item.Position = size, position
    item.BackgroundTransparency = 1
    item.Text, item.TextColor3 = text, Color3.fromRGB(235, 240, 248)
    item.Font, item.TextSize = Enum.Font.Gotham, 13
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.Parent = parent
    return item
end

local function button(parent, text, position, color)
    local item = Instance.new("TextButton")
    item.Size = UDim2.fromOffset(145, 34)
    item.Position = position
    item.BackgroundColor3 = color
    item.TextColor3 = Color3.new(1, 1, 1)
    item.Text, item.Font, item.TextSize = text, Enum.Font.GothamBold, 12
    item.Parent = parent
    Instance.new("UICorner", item).CornerRadius = UDim.new(0, 7)
    return item
end

label(frame, "LUA TEST RUNNER", UDim2.new(1, -30, 0, 35), UDim2.fromOffset(15, 10)).Font = Enum.Font.GothamBold
label(frame, "Módulos de prueba autorizados", UDim2.new(1, -30, 0, 22), UDim2.fromOffset(15, 45))

local moduleNames = { "Test_Math", "Test_PlayerData" }
local selected, choices = {}, {}

for index, name in ipairs(moduleNames) do
    local choice = button(frame, "[ ] " .. name, UDim2.fromOffset(15, 80 + (index - 1) * 40), Color3.fromRGB(48, 56, 72))
    choice.Size = UDim2.fromOffset(220, 32)
    choices[name] = choice
    choice.MouseButton1Click:Connect(function()
        selected[name] = not selected[name]
        choice.Text = (selected[name] and "[X] " or "[ ] ") .. name
        choice.BackgroundColor3 = selected[name] and Color3.fromRGB(42, 105, 160) or Color3.fromRGB(48, 56, 72)
    end)
end

local runButton = button(frame, "RUN", UDim2.fromOffset(15, 170), Color3.fromRGB(35, 140, 85))
local stopButton = button(frame, "STOP", UDim2.fromOffset(170, 170), Color3.fromRGB(170, 65, 65))
local clearButton = button(frame, "CLEAR", UDim2.fromOffset(325, 170), Color3.fromRGB(75, 85, 105))

label(frame, "REGISTRO DE EJECUCIÓN", UDim2.new(1, -30, 0, 24), UDim2.fromOffset(15, 215)).Font = Enum.Font.GothamBold

local log = Instance.new("ScrollingFrame")
log.Size = UDim2.new(1, -30, 0, 165)
log.Position = UDim2.fromOffset(15, 245)
log.BackgroundColor3 = Color3.fromRGB(12, 15, 21)
log.BorderSizePixel = 0
log.ScrollBarThickness = 5
log.Parent = frame
Instance.new("UICorner", log).CornerRadius = UDim.new(0, 7)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 4)
layout.Parent = log

local running = false

local function addLog(message, color)
    local line = Instance.new("TextLabel")
    line.Size = UDim2.new(1, -10, 0, 42)
    line.BackgroundTransparency = 1
    line.TextColor3 = color or Color3.fromRGB(215, 222, 235)
    line.Font, line.TextSize = Enum.Font.Code, 11
    line.TextWrapped = true
    line.TextXAlignment, line.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
    line.Text = message
    line.Parent = log

    task.defer(function()
        log.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 8)
        log.CanvasPosition = Vector2.new(0, math.max(0, layout.AbsoluteContentSize.Y))
    end)
end

local function selectedModules()
    local result = {}
    for _, name in ipairs(moduleNames) do
        if selected[name] then table.insert(result, name) end
    end
    return result
end

runButton.MouseButton1Click:Connect(function()
    if running then return end
    local list = selectedModules()
    if #list == 0 then
        addLog("Selecciona al menos un módulo.")
        return
    end
    running = true
    event:FireServer("Run", list)
end)

stopButton.MouseButton1Click:Connect(function()
    if running then
        event:FireServer("Stop")
        addLog("Solicitud de cancelación enviada.")
    end
end)

clearButton.MouseButton1Click:Connect(function()
    for _, child in ipairs(log:GetChildren()) do
        if child:IsA("TextLabel") then child:Destroy() end
    end
    log.CanvasSize = UDim2.new(0, 0, 0, 0)
end)

event.OnClientEvent:Connect(function(action, data)
    if type(data) ~= "table" then return end
    local time = tostring(data.time or "Sin fecha")

    if action == "Started" or action == "Log" then
        addLog(time .. " | " .. tostring(data.message), Color3.fromRGB(130, 190, 255))
    elseif action == "Result" then
        local status = tostring(data.status)
        local color = Color3.fromRGB(240, 190, 90)
        if status == "SUCCESS" then
            color = Color3.fromRGB(100, 220, 140)
        elseif status == "ERROR" or status == "DENIED" then
            color = Color3.fromRGB(255, 100, 100)
        end
        addLog(time .. " | " .. tostring(data.name) .. " | " .. status .. "\n" .. tostring(data.message), color)
    elseif action == "Finished" then
        running = false
        addLog(time .. " | " .. tostring(data.message), Color3.fromRGB(130, 190, 255))
    end
end)

addLog("Interfaz lista. Ejecuta las pruebas desde una sesión de Studio.")
