-- LuaTestRunner.server.lua
-- Colocar en ServerScriptService de una copia de desarrollo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local ALLOWED_USER_IDS = {
    [123456789] = true, -- REEMPLAZAR por tu UserId numérico
}

local MAX_MODULES_PER_RUN = 10
local ALLOWED_MODULES = {
    Test_Math = true,
    Test_PlayerData = true,
}

local folder = ServerStorage:WaitForChild("AuthorizedTests")
local remotes = ReplicatedStorage:FindFirstChild("LuaTestRemotes") or Instance.new("Folder")
remotes.Name = "LuaTestRemotes"
remotes.Parent = ReplicatedStorage

local event = remotes:FindFirstChild("TestEvent") or Instance.new("RemoteEvent")
event.Name = "TestEvent"
event.Parent = remotes

local activeRuns = {}

local function timestamp()
    return os.date("!%Y-%m-%d %H:%M:%S UTC")
end

local function send(player, action, data)
    if player.Parent == Players then
        event:FireClient(player, action, data)
    end
end

local function runModule(player, name, token)
    local module = folder:FindFirstChild(name)

    if not ALLOWED_MODULES[name]
        or not module
        or not module:IsA("ModuleScript")
        or module.Parent ~= folder then
        send(player, "Result", {
            name = name,
            status = "DENIED",
            message = "ModuleScript no autorizado o ubicación incorrecta.",
            time = timestamp()
        })
        return
    end

    if token.cancelled then return end

    local context = {}

    function context:Log(message)
        if not token.cancelled then
            send(player, "Log", {
                message = "[" .. name .. "] " .. tostring(message),
                time = timestamp()
            })
        end
    end

    function context:CheckCancelled()
        return token.cancelled
    end

    local ok, result = xpcall(function()
        local testFunction = require(module)
        assert(type(testFunction) == "function",
            "El ModuleScript debe devolver una función.")
        testFunction(context)
    end, debug.traceback)

    if token.cancelled then
        send(player, "Result", {
            name = name,
            status = "STOPPED",
            message = "Cancelación cooperativa solicitada.",
            time = timestamp()
        })
    elseif ok then
        send(player, "Result", {
            name = name,
            status = "SUCCESS",
            message = "Ejecución completada correctamente.",
            time = timestamp()
        })
    else
        send(player, "Result", {
            name = name,
            status = "ERROR",
            message = tostring(result),
            time = timestamp()
        })
    end
end

event.OnServerEvent:Connect(function(player, action, data)
    if ALLOWED_USER_IDS[player.UserId] ~= true then return end

    if action == "Stop" then
        local token = activeRuns[player]
        if token then token.cancelled = true end
        return
    end

    if action ~= "Run" or activeRuns[player] then return end
    if type(data) ~= "table" or #data == 0 or #data > MAX_MODULES_PER_RUN then return end

    local names, seen = {}, {}
    for _, name in ipairs(data) do
        if type(name) ~= "string" or not ALLOWED_MODULES[name] or seen[name] then
            return
        end
        seen[name] = true
        table.insert(names, name)
    end

    local token = { cancelled = false }
    activeRuns[player] = token
    send(player, "Started", { message = "Ejecución iniciada.", time = timestamp() })

    task.spawn(function()
        for _, name in ipairs(names) do
            if token.cancelled then break end
            runModule(player, name, token)
        end

        if activeRuns[player] == token then
            activeRuns[player] = nil
        end

        send(player, "Finished", {
            message = token.cancelled and "Ejecución detenida." or "Todas las pruebas finalizaron.",
            time = timestamp()
        })
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    local token = activeRuns[player]
    if token then token.cancelled = true end
    activeRuns[player] = nil
end)