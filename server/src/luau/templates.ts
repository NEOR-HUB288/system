const RESOLVE_INSTANCE = `
local function resolvePath(path)
    local current = game
    for part in string.gmatch(path, "[^%.]+") do
        if part ~= "game" then
            current = current:FindFirstChild(part)
            if not current then return nil end
        end
    end
    return current
end
`;

export function listScripts(): string {
  return `
local HttpService = game:GetService("HttpService")
local list = {}
for _, inst in ipairs(game:GetDescendants()) do
    if inst:IsA("LocalScript") or inst:IsA("ModuleScript") then
        table.insert(list, { caminho = inst:GetFullName(), classe = inst.ClassName })
    end
end
return HttpService:JSONEncode({ total = #list, scripts = list })
`;
}

export function readScript(caminho: string, de: number, ate: number): string {
  return `
local HttpService = game:GetService("HttpService")
${RESOLVE_INSTANCE}
local scr = resolvePath(${JSON.stringify(caminho)})
assert(scr and (scr:IsA("LuaSourceContainer")), "Script não encontrado")
local ok, src = pcall(decompile or function(s) return s.Source end, scr)
assert(ok and type(src) == "string", "Não foi possível ler o código-fonte")

local lines = string.split(src, "\\n")
local out = {}
local fim = math.min(${ate}, #lines)
for i = ${de}, fim do
    table.insert(out, string.format("%d | %s", i, lines[i]))
end
return HttpService:JSONEncode({ total = #lines, faixa = { ${de}, fim }, texto = table.concat(out, "\\n") })
`;
}

export function grepScripts(regex: string): string {
  return `
local HttpService = game:GetService("HttpService")
local pattern = ${JSON.stringify(regex)}
local results = {}
for _, inst in ipairs(game:GetDescendants()) do
    if #results >= 40 then break end
    if inst:IsA("LocalScript") or inst:IsA("ModuleScript") then
        local ok, src = pcall(decompile or function(s) return s.Source end, inst)
        if ok and type(src) == "string" then
            local countInScript = 0
            for idx, line in ipairs(string.split(src, "\\n")) do
                if string.find(line, pattern) then
                    table.insert(results, { caminho = inst:GetFullName(), linha = idx, trecho = line })
                    countInScript += 1
                    if countInScript >= 5 or #results >= 40 then break end
                end
            end
        end
    end
end
return HttpService:JSONEncode(results)
`;
}

export function getScriptMeta(caminho: string): string {
  return `
local HttpService = game:GetService("HttpService")
${RESOLVE_INSTANCE}
local scr = resolvePath(${JSON.stringify(caminho)})
assert(scr, "Instância não encontrada")
local ok, src = pcall(decompile or function(s) return s.Source end, scr)
local totalLines = (ok and type(src) == "string") and #string.split(src, "\\n") or 0
return HttpService:JSONEncode({
    ClassName = scr.ClassName,
    Parent = scr.Parent and scr.Parent:GetFullName() or "nil",
    Enabled = scr:IsA("BaseScript") and scr.Enabled or nil,
    RunContext = scr:IsA("BaseScript") and tostring(scr.RunContext) or nil,
    Attributes = scr:GetAttributes(),
    linhas = totalLines
})
`;
}

export function listRemotes(): string {
  return `
local HttpService = game:GetService("HttpService")
local remotes = {}
for _, inst in ipairs(game:GetDescendants()) do
    if inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") or inst:IsA("UnreliableRemoteEvent") then
        table.insert(remotes, { caminho = inst:GetFullName(), classe = inst.ClassName, lado = "Client->Server" })
    end
end
return HttpService:JSONEncode(remotes)
`;
}

export function remoteSpy(acao: "start" | "stop" | "log" | "clear"): string {
  return `
local env = (getgenv and getgenv()) or _G
assert(env.MCPRemoteSpy, "Módulo remoteSpy não carregado no cliente")
return env.MCPRemoteSpy(${JSON.stringify(acao)})
`;
}

export function getConsole(n: number): string {
  return `
local env = (getgenv and getgenv()) or _G
assert(env.MCPGetConsole, "Módulo consoleBuffer não carregado no cliente")
return env.MCPGetConsole(${n})
`;
}