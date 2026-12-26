-- LuaTestUI.client.lua
-- StarterPlayer/StarterPlayerScripts.
-- In-game editor for the restricted Runner.Run("ModuleName") command format.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local event = ReplicatedStorage:WaitForChild("LuaTestRemotes"):WaitForChild("TestEvent")

local gui = Instance.new("ScreenGui")
gui.Name = "LuaTestInterface"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(parent, radius)
    local item = Instance.new("UICorner")
    item.CornerRadius = UDim.new(0, radius)
    item.Parent = parent
end

local function makeButton(parent, text, size, position, color)
    local item = Instance.new("TextButton")
    item.Size = size
    item.Position = position
    item.BackgroundColor3 = color
    item.TextColor3 = Color3.new(1, 1, 1)
    item.Text = text
    item.Font = Enum.Font.GothamBold
    item.TextSize = 13
    item.AutoButtonColor = true
    item.Parent = parent
    corner(item, 8)
    return item
end

local toggle = makeButton(gui, "L", UDim2.fromOffset(52, 52), UDim2.new(1, -70, 1, -78), Color3.fromRGB(104, 76, 210))
toggle.Name = "LuaRunnerToggle"
toggle.TextSize = 21
corner(toggle, 26)

local panel = Instance.new("Frame")
panel.Name = "LuaRunnerPanel"
panel.Size = UDim2.new(0.88, 0, 0.76, 0)
panel.Position = UDim2.new(0.06, 0, 0.12, 0)
panel.BackgroundColor3 = Color3.fromRGB(19, 21, 30)
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
corner(panel, 14)

local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MinSize = Vector2.new(300, 330)
sizeLimit.MaxSize = Vector2.new(680, 620)
sizeLimit.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 0, 42)
title.Position = UDim2.fromOffset(16, 8)
title.BackgroundTransparency = 1
title.Text = "ROBLOX LUA RUNNER"
title.TextColor3 = Color3.fromRGB(235, 232, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local close = makeButton(panel, "—", UDim2.fromOffset(36, 32), UDim2.new(1, -48, 0, 10), Color3.fromRGB(55, 57, 72))
close.MouseButton1Click:Connect(function() panel.Visible = false end)

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -32, 0, 42)
hint.Position = UDim2.fromOffset(16, 50)
hint.BackgroundTransparency = 1
hint.Text = 'Pega comandos autorizados. Ejemplo: Runner.Run("Test_Math")'
hint.TextColor3 = Color3.fromRGB(165, 174, 195)
hint.TextWrapped = true
hint.Font = Enum.Font.Gotham
hint.TextSize = 11
hint.TextXAlignment = Enum.TextXAlignment.Left
hint.Parent = panel

local editor = Instance.new("TextBox")
editor.Name = "LuaEditor"
editor.Size = UDim2.new(1, -32, 0.42, 0)
editor.Position = UDim2.fromOffset(16, 98)
editor.BackgroundColor3 = Color3.fromRGB(10, 12, 19)
editor.TextColor3 = Color3.fromRGB(206, 220, 248)
editor.PlaceholderColor3 = Color3.fromRGB(115, 125, 145)
editor.PlaceholderText = 'Runner.Run("Test_Math")'
editor.Text = 'Runner.Run("Test_Math")'
editor.ClearTextOnFocus = false
editor.MultiLine = true
editor.TextWrapped = false
editor.TextXAlignment = Enum.TextXAlignment.Left
editor.TextYAlignment = Enum.TextYAlignment.Top
editor.Font = Enum.Font.Code
editor.TextSize = 14
editor.Parent = panel
corner(editor, 8)

local runButton = makeButton(panel, "EJECUTAR", UDim2.new(0.34, -8, 0, 36), UDim2.new(0, 16, 0.42, 108), Color3.fromRGB(42, 145, 94))
local stopButton = makeButton(panel, "DETENER", UDim2.new(0.30, -8, 0, 36), UDim2.new(0.35, 8, 0.42, 108), Color3.fromRGB(166, 75, 75))
local clearButton = makeButton(panel, "LIMPIAR", UDim2.new(0.30, -8, 0, 36), UDim2.new(0.67, 8, 0.42, 108), Color3.fromRGB(67, 76, 98))

local outputTitle = Instance.new("TextLabel")
outputTitle.Size = UDim2.new(1, -32, 0, 22)
outputTitle.Position = UDim2.new(0, 16, 0.42, 154)
outputTitle.BackgroundTransparency = 1
outputTitle.Text = "RESULTADOS"
outputTitle.TextColor3 = Color3.fromRGB(185, 192, 212)
outputTitle.Font = Enum.Font.GothamBold
outputTitle.TextSize = 11
outputTitle.TextXAlignment = Enum.TextXAlignment.Left
outputTitle.Parent = panel

local output = Instance.new("ScrollingFrame")
output.Size = UDim2.new(1, -32, 0.42, -8)
output.Position = UDim2.new(0, 16, 0.42, 178)
output.BackgroundColor3 = Color3.fromRGB(10, 12, 19)
output.BorderSizePixel = 0
output.ScrollBarThickness = 5
output.CanvasSize = UDim2.new()
output.Parent = panel
corner(output, 8)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 4)
layout.Parent = output

local running = false
local function addOutput(message, color)
    local line = Instance.new("TextLabel")
    line.Size = UDim2.new(1, -12, 0, 38)
    line.BackgroundTransparency = 1
    line.TextColor3 = color or Color3.fromRGB(215, 222, 235)
    line.Font = Enum.Font.Code
    line.TextSize = 11
    line.TextWrapped = true
    line.TextXAlignment = Enum.TextXAlignment.Left
    line.TextYAlignment = Enum.TextYAlignment.Top
    line.Text = tostring(message)
    line.Parent = output
    task.defer(function()
        output.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 8)
        output.CanvasPosition = Vector2.new(0, math.max(0, layout.AbsoluteContentSize.Y))
    end)
end

toggle.MouseButton1Click:Connect(function()
    panel.Visible = not panel.Visible
end)

runButton.MouseButton1Click:Connect(function()
    if running then return end
    if editor.Text == "" then
        addOutput("Pega un comando antes de ejecutar.", Color3.fromRGB(245, 190, 100))
        return
    end
    running = true
    event:FireServer("RunScript", editor.Text)
end)

stopButton.MouseButton1Click:Connect(function()
    if running then
        event:FireServer("Stop")
        addOutput("Solicitud de detención enviada.", Color3.fromRGB(245, 190, 100))
    end
end)

clearButton.MouseButton1Click:Connect(function()
    for _, child in ipairs(output:GetChildren()) do
        if child:IsA("TextLabel") then child:Destroy() end
    end
    output.CanvasSize = UDim2.new()
end)

event.OnClientEvent:Connect(function(action, data)
    if type(data) ~= "table" then return end
    local stamp = tostring(data.time or "")
    if action == "Started" or action == "Log" then
        addOutput(stamp .. " | " .. tostring(data.message), Color3.fromRGB(135, 190, 255))
    elseif action == "Rejected" then
        running = false
        addOutput(stamp .. " | RECHAZADO | " .. tostring(data.message), Color3.fromRGB(255, 120, 120))
    elseif action == "Result" then
        local status = tostring(data.status)
        local color = status == "SUCCESS" and Color3.fromRGB(110, 225, 150) or Color3.fromRGB(255, 120, 120)
        addOutput(stamp .. " | " .. tostring(data.name) .. " | " .. status .. "\n" .. tostring(data.message), color)
    elseif action == "Finished" then
        running = false
        addOutput(stamp .. " | " .. tostring(data.message), Color3.fromRGB(135, 190, 255))
    end
end)

addOutput("Interfaz lista. Solo se ejecutan módulos aprobados por el creador.")
