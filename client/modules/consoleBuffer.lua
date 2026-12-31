local LogService = game:GetService("LogService")
local HttpService = game:GetService("HttpService")
local env = (getgenv and getgenv()) or _G

if env._MCPConsoleConn then
    env._MCPConsoleConn:Disconnect()
end

local buffer = {}
local MAX_LINES = 500

local function push(msg, msgType, timestamp)
    if #buffer >= MAX_LINES then
        table.remove(buffer, 1)
    end
    table.insert(buffer, {
        tempo = timestamp or os.date("%H:%M:%S"),
        tipo = tostring(msgType),
        mensagem = tostring(msg),
    })
end

-- Preenche com o histórico que já estava no F9 antes do script carregar
local ok, history = pcall(function()
    return LogService:GetLogHistory()
end)
if ok and type(history) == "table" then
    local startIdx = math.max(1, #history - MAX_LINES + 1)
    for i = startIdx, #history do
        local item = history[i]
        push(item.message, item.messageType, os.date("%H:%M:%S", item.timestamp or os.time()))
    end
end

env._MCPConsoleConn = LogService.MessageOut:Connect(function(msg, msgType)
    push(msg, msgType)
end)

env.MCPGetConsole = function(n)
    n = math.clamp(tonumber(n) or 50, 1, MAX_LINES)
    local total = #buffer
    local startIdx = math.max(1, total - n + 1)
    local slice = {}
    for i = startIdx, total do
        table.insert(slice, buffer[i])
    end
    return HttpService:JSONEncode({ totalBuffer = total, retornadas = #slice, linhas = slice })
end