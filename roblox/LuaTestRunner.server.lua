-- LuaTestRunner.server.lua
-- ServerScriptService. Runs only developer-approved ModuleScripts.
-- Submitted text is parsed as a tiny command format; it is never evaluated as Lua.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local ALLOWED_USER_IDS = {
    [123456789] = true, -- Replace with your numeric Roblox UserId.
}

local MAX_COMMANDS = 5
local MAX_SCRIPT_LENGTH = 2000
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

local function parseScript(source)
    if type(source) ~= "string" or #source == 0 or #source > MAX_SCRIPT_LENGTH then
        return nil, "El texto está vacío o supera el límite de 2000 caracteres."
    end

    local names = {}
    for line in string.gmatch(source, "[^\r\n]+") do
        local trimmed = string.match(line, "^%s*(.-)%s*$")
        -- Permit blank lines, full-line comments, inline comments and an optional
        -- trailing semicolon, while keeping the accepted command itself strict.
        trimmed = string.gsub(trimmed, "%s*%-%-.*$", "")
        trimmed = string.gsub(trimmed, "%s*;%s*$", "")
        trimmed = string.match(trimmed, "^%s*(.-)%s*$")

        if trimmed ~= "" then
            local name = string.match(trimmed, '^Runner%.Run%(%s*"([%w_]+)"%s*%)$')
            if not name or not ALLOWED_MODULES[name] then
                return nil, 'Línea no permitida: usa Runner.Run("Test_Math") o Runner.Run("Test_PlayerData").'
            end
            table.insert(names, name)
            if #names > MAX_COMMANDS then
                return nil, "Máximo 5 comandos por ejecución."
            end
        end
    end

    if #names == 0 then
        return nil, 'Escribe al menos un comando, por ejemplo: Runner.Run("Test_Math")'
    end
    return names
end

local function runModule(player, name, token)
    local module = folder:FindFirstChild(name)
    if not ALLOWED_MODULES[name] or not module or not module:IsA("ModuleScript") or module.Parent ~= folder then
        send(player, "Result", {name=name, status="DENIED", message="ModuleScript no autorizado o ubicación incorrecta.", time=timestamp()})
        return
    end
    if token.cancelled then return end

    local context = {}
    function context:Log(message)
        if not token.cancelled then
            send(player, "Log", {message="[" .. name .. "] " .. tostring(message), time=timestamp()})
        end
    end
    function context:CheckCancelled()
        return token.cancelled
    end

    local ok, result = xpcall(function()
        local testFunction = require(module)
        assert(type(testFunction) == "function", "El ModuleScript debe devolver una función.")
        testFunction(context)
    end, debug.traceback)

    if token.cancelled then
        send(player, "Result", {name=name, status="STOPPED", message="Cancelación cooperativa solicitada.", time=timestamp()})
    elseif ok then
        send(player, "Result", {name=name, status="SUCCESS", message="Ejecución completada.", time=timestamp()})
    else
        send(player, "Result", {name=name, status="ERROR", message=tostring(result), time=timestamp()})
    end
end

event.OnServerEvent:Connect(function(player, action, data)
    if ALLOWED_USER_IDS[player.UserId] ~= true then return end

    if action == "Stop" then
        local token = activeRuns[player]
        if token then token.cancelled = true end
        return
    end

    if action ~= "RunScript" or activeRuns[player] then return end
    local names, parseError = parseScript(data)
    if not names then
        send(player, "Rejected", {message=parseError, time=timestamp()})
        return
    end

    local token = {cancelled=false}
    activeRuns[player] = token
    send(player, "Started", {message="Comandos validados. Iniciando módulos autorizados.", time=timestamp()})

    task.spawn(function()
        for _, name in ipairs(names) do
            if token.cancelled then break end
            runModule(player, name, token)
        end
        if activeRuns[player] == token then activeRuns[player] = nil end
        send(player, "Finished", {
            message=token.cancelled and "Ejecución detenida." or "Todos los módulos finalizaron.",
            time=timestamp()
        })
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    local token = activeRuns[player]
    if token then token.cancelled = true end
    activeRuns[player] = nil
end)
