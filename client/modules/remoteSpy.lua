local HttpService = game:GetService("HttpService")
local env = (getgenv and getgenv()) or _G
local serialize = env.MCPSerialize or tostring

local active = false
local logs = {}
local MAX_LOGS = 100
local hooked = false

local function installHook()
    if hooked then return end
    assert(hookmetamethod and getnamecallmethod, "Ambiente não suporta hookmetamethod.")
    hooked = true

    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if active and not checkcaller() and (method == "FireServer" or method == "InvokeServer") then
            if typeof(self) == "Instance" and (
                self:IsA("RemoteEvent") or
                self:IsA("RemoteFunction") or
                self:IsA("UnreliableRemoteEvent")
            ) then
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
        end
        return oldNamecall(self, ...)
    end))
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
