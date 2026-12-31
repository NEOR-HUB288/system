local HttpService = game:GetService("HttpService")
local BASE = "http://127.0.0.1:16384"
local send = request or http_request or (syn and syn.request) or (http and http.request)
local env = (getgenv and getgenv()) or _G

if env.MCP_Loaded then
    warn("[ClaudeMCP] Ponte já está ativa.")
    return
end
env.MCP_Loaded = true

local ACOES_HUD = {
    list_scripts    = "LISTANDO SCRIPTS...",
    read_script     = "LENDO ARQUIVO...",
    grep_scripts    = "BUSCANDO NOS SCRIPTS...",
    get_script_meta = "VENDO METADADOS...",
    list_remotes    = "LISTANDO REMOTES...",
    remote_spy      = "MONITORANDO REMOTES...",
    get_console     = "LENDO CONSOLE...",
}

local function hud()
    return env.ClaudeHUD
end

task.spawn(function()
    while env.MCP_Loaded do
        local ok, res = pcall(send, { Url = BASE .. "/poll", Method = "GET" })
        if ok and res and tonumber(res.StatusCode) == 200 and res.Body and res.Body ~= "" then
            local decodedOk, job = pcall(HttpService.JSONDecode, HttpService, res.Body)
            if decodedOk and job then
                local statusTexto = ACOES_HUD[job.tool] or ("USANDO " .. tostring(job.tool or "FERRAMENTA"))

                if hud() then
                    hud().trabalho(statusTexto)
                end

                local chunk, compileErr = loadstring(job.source)
                local ran, result
                if chunk then
                    ran, result = pcall(chunk)
                else
                    ran, result = false, compileErr
                end

                pcall(send, {
                    Url = BASE .. "/result",
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = HttpService:JSONEncode({
                        id = job.id,
                        ok = ran,
                        result = ran and tostring(result or "") or nil,
                        error = not ran and tostring(result or "Erro desconhecido") or nil,
                    }),
                })

                if hud() then
                    if ran then
                        hud().concluido("CONCLUÍDO")
                    else
                        hud().erro("ERRO NA FERRAMENTA")
                    end
                end
            end
        end
        task.wait(0.25)
    end
end)