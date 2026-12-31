local HttpService = game:GetService("HttpService")
local env = (getgenv and getgenv()) or _G
local serialize = env.MCPSerialize or tostring

local active = false
local logs = {}
local MAX_LOGS = 100
local hooked = false

local function recordCall(self, method, ...)
    if not active or checkcaller() then return end
    if typeof(self) ~= "Instance" then return end
    if not (self:IsA("RemoteEvent") or self:IsA("RemoteFunction") or self:IsA("UnreliableRemoteEvent")) then
        return
    end

    local args = { ... }
    local serializedArgs = {}
    for i = 1, select("#", ...) do
        serializedArgs[i] = serialize(args[i])
    end

    if #logs >= MAX_LOGS then
        table.remove(logs, 1)
    end

    table.insert(logs, {
        tempo = os.date("%H:%M:%S"),
        remote = self:GetFullName(),
        metodo = method,
        args = serializedArgs,
    })
end

local function installHook()
    if hooked then return end
    assert(hookmetamethod and getnamecallmethod, "Ambiente não suporta hookmetamethod.")
    hooked = true

    -- 1. Chamadas via método (remote:FireServer(...))
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if method == "FireServer" or method == "InvokeServer" then
            recordCall(self, method, ...)
        end
        return oldNamecall(self, ...)
    end))

    -- 2. Chamadas diretas via função em cache (FireServer(remote, ...))
    if hookfunction then
        local ev = Instance.new("RemoteEvent")
        local fn = Instance.new("RemoteFunction")

        local oldFire
        oldFire = hookfunction(ev.FireServer, newcclosure(function(self, ...)
            recordCall(self, "FireServer", ...)
            return oldFire(self, ...)
        end))

        local oldInvoke
        oldInvoke = hookfunction(fn.InvokeServer, newcclosure(function(self, ...)
            recordCall(self, "InvokeServer", ...)
            return oldInvoke(self, ...)
        end))

        ev:Destroy()
        fn:Destroy()
    end
end

env.MCPRemoteSpy = function(acao)
    if acao == "start" then
        installHook()
        active = true
        return HttpService:JSONEncode({ status = "started", totalLogs = #logs })
    elseif acao == "stop" then
        active = false
        return HttpService:JSONEncode({ status = "stopped", totalLogs = #logs })
    elseif acao == "clear" then
        table.clear(logs)
        return HttpService:JSONEncode({ status = "cleared" })
    elseif acao == "log" then
        return HttpService:JSONEncode({ ativo = active, total = #logs, logs = logs })
    end
    error("Ação inválida para remote_spy: " .. tostring(acao))
end
