local LogService = game:GetService("LogService")
local HttpService = game:GetService("HttpService")
local env = (getgenv and getgenv()) or _G

if env._MCPConsoleConn then
    env._MCPConsoleConn:Disconnect()
end

local buffer = {}
local MAX_LINES = 500

local function push(msg, msgType)
    if #buffer >= MAX_LINES then
        table.remove(buffer, 1)
    end
    table.insert(buffer, {
        tempo = os.date("%H:%M:%S"),
        tipo = tostring(msgType),
        mensagem = tostring(msg),
    })
end

env._MCPConsoleConn = LogService.MessageOut:Connect(push)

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
