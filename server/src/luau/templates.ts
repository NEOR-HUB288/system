const SHARED_HELPERS = `
local function resolvePath(path)
    if type(path) ~= "string" or path == "" then return nil end
    local clean = path
    if string.sub(clean, 1, 16) == "game:GetService(" or string.sub(clean, 1, 16) == "game.GetService(" then
        local closeIdx = string.find(clean, ")", 17, true)
        if closeIdx then
            local svcName = string.sub(clean, 18, closeIdx - 2)
            local rest = string.sub(clean, closeIdx + 1)
            clean = svcName .. rest
        end
    end

    local current = game
    for part in string.gmatch(clean, "[^%.]+") do
        if part ~= "game" then
            local nextInst = current:FindFirstChild(part)
            if not nextInst and part == "LocalPlayer" and current == game:GetService("Players") then
                nextInst = game:GetService("Players").LocalPlayer
            end
            current = nextInst
            if not current then return nil end
        end
    end
    return current
end

local function isInternalPath(fullName)
    if string.find(fullName, "^CoreGui") or string.find(fullName, "^CorePackages") then
        return true
    end
    if string.find(fullName, "%.PlayerScripts%.PlayerModule")
        or string.find(fullName, "%.PlayerScripts%.ChatScript")
        or string.find(fullName, "%.PlayerScripts%.BubbleChat")
        or string.find(fullName, "%.PlayerScripts%.RbxCharacterSounds") then
        return true
    end
    return false
end

local function getClientRoots(customRootPath)
    if type(customRootPath) == "string" and customRootPath ~= "" then
        local target = resolvePath(customRootPath)
        assert(target, "Local não encontrado: " .. customRootPath)
        return { target }
    end

    local Players = game:GetService("Players")
    local roots = {
        Players.LocalPlayer,
        game:GetService("ReplicatedStorage"),
        game:GetService("ReplicatedFirst"),
        game:GetService("StarterGui"),
        game:GetService("StarterPack"),
        game:GetService("StarterPlayer"),
        workspace,
    }
    local valid = {}
    for _, r in ipairs(roots) do
        if r then table.insert(valid, r) end
    end
    return valid
end

local function cleanSource(raw)
    if type(raw) ~= "string" then return nil end
    local lines = string.split(raw, "\\n")

    -- 1. Remove linhas de cabeçalho do decompilador e linhas vazias iniciais
    while #lines > 0 do
        local first = lines[1]
        if string.match(first, "^%s*%-%-%s*Script path:")
            or string.match(first, "^%s*%-%-%s*Decompile time:")
            or string.match(first, "^%s*%-%-%s*Decompiled")
            or string.match(first, "^%s*%-%-%s*Konstant")
            or string.match(first, "^%s*%-%-%s*Medal")
            or string.match(first, "^%s*$") then
            table.remove(lines, 1)
        else
            break
        end
    end

    -- 2. Remove anotações inline de linha/upvalues/protos no meio do código
    for i, line in ipairs(lines) do
        line = string.gsub(line, "%s*%-%-%s*Line:%s*%d+[^\\r\\n]*$", "")
        line = string.gsub(line, "%s*%-%-%s*upvalues:[^\\r\\n]*$", "")
        lines[i] = line
    end

    return table.concat(lines, "\\n")
end

local function readCleanSource(scr)
    if type(decompile) == "function" then
        local ok, res = pcall(decompile, scr)
        if ok and type(res) == "string" and res ~= "" then
            return cleanSource(res)
        end
    end
    local ok, src = pcall(function() return scr.Source end)
    if ok and type(src) == "string" and src ~= "" then
        return cleanSource(src)
    end
    return nil
end
`;

export function listScripts(
  caminhoLocal?: string,
  busca?: string,
  pagina = 1,
  limite = 150,
  incluirInternos = false
): string {
  return `
local HttpService = game:GetService("HttpService")
${SHARED_HELPERS}
local customPath = ${JSON.stringify(caminhoLocal ?? "")}
local query = ${JSON.stringify(busca ?? "")}
local incluirInternos = ${incluirInternos ? "true" : "false"}
local page = math.max(1, ${pagina})
local pageSize = math.clamp(${limite}, 1, 300)

local seen = {}
local filtered = {}

for _, root in ipairs(getClientRoots(customPath)) do
    local candidates = root:GetDescendants()
    table.insert(candidates, 1, root)

    for _, inst in ipairs(candidates) do
        if inst:IsA("LocalScript") or inst:IsA("ModuleScript") then
            local fullName = inst:GetFullName()
            if not seen[fullName] then
                seen[fullName] = true
                local skip = (not incluirInternos) and customPath == "" and isInternalPath(fullName)
                if not skip then
                    if query == "" or string.find(string.lower(fullName), string.lower(query), 1, true) then
                        table.insert(filtered, { caminho = fullName, classe = inst.ClassName })
                    end
                end
            end
        end
    end
end

table.sort(filtered, function(a, b) return a.caminho < b.caminho end)

local total = #filtered
local totalPaginas = math.max(1, math.ceil(total / pageSize))
local startIdx = (page - 1) * pageSize + 1
local endIdx = math.min(total, startIdx + pageSize - 1)
local slice = {}

for i = startIdx, endIdx do
    table.insert(slice, filtered[i])
end

return HttpService:JSONEncode({
    localBuscado = customPath ~= "" and customPath or "Todos os locais do cliente",
    total = total,
    pagina = page,
    totalPaginas = totalPaginas,
    scripts = slice
})
`;
}

export function readScript(caminho: string, de: number, ate: number): string {
  return `
local HttpService = game:GetService("HttpService")
${SHARED_HELPERS}
local scr = resolvePath(${JSON.stringify(caminho)})
assert(scr and scr:IsA("LuaSourceContainer"), "Script não encontrado")
local src = readCleanSource(scr)
assert(type(src) == "string", "Não foi possível ler o código-fonte")

local lines = string.split(src, "\\n")
local out = {}
local inicio = math.max(1, ${de})
local fim = math.min(${ate}, #lines)
for i = inicio, fim do
    table.insert(out, string.format("%d | %s", i, lines[i]))
end
return HttpService:JSONEncode({ total = #lines, faixa = { inicio, fim }, texto = table.concat(out, "\\n") })
`;
}

export function grepScripts(regex: string, incluirInternos = false): string {
  return `
local HttpService = game:GetService("HttpService")
${SHARED_HELPERS}
local pattern = ${JSON.stringify(regex)}
local incluirInternos = ${incluirInternos ? "true" : "false"}
local seen = {}
local results = {}

for _, root in ipairs(getClientRoots("")) do
    if #results >= 40 then break end
    for _, inst in ipairs(root:GetDescendants()) do
        if #results >= 40 then break end
        if inst:IsA("LocalScript") or inst:IsA("ModuleScript") then
            local fullName = inst:GetFullName()
            if not seen[fullName] then
                seen[fullName] = true
                local skip = (not incluirInternos) and isInternalPath(fullName)
                if not skip then
                    local src = readCleanSource(inst)
                    if type(src) == "string" then
                        local countInScript = 0
                        for idx, line in ipairs(string.split(src, "\\n")) do
                            if string.find(line, pattern) then
                                table.insert(results, { caminho = fullName, linha = idx, trecho = line })
                                countInScript += 1
                                if countInScript >= 5 or #results >= 40 then break end
                            end
                        end
                    end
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
${SHARED_HELPERS}
local scr = resolvePath(${JSON.stringify(caminho)})
assert(scr, "Instância não encontrada")
local src = readCleanSource(scr)
local totalLines = (type(src) == "string") and #string.split(src, "\\n") or 0

local enabled = nil
local runContext = nil
if scr:IsA("BaseScript") then
    enabled = scr.Enabled
    runContext = tostring(scr.RunContext)
end

local attributes = {}
for nome, valor in pairs(scr:GetAttributes()) do
    local tipo = type(valor)
    attributes[nome] = (tipo == "string" or tipo == "number" or tipo == "boolean") and valor or tostring(valor)
end

return HttpService:JSONEncode({
    ClassName = scr.ClassName,
    Parent = scr.Parent and scr.Parent:GetFullName() or "nil",
    Enabled = enabled,
    RunContext = runContext,
    Attributes = attributes,
    linhas = totalLines
})
`;
}

export function listRemotes(incluirInternos = false): string {
  return `
local HttpService = game:GetService("HttpService")
${SHARED_HELPERS}
local incluirInternos = ${incluirInternos ? "true" : "false"}
local seenInstances = {}
local seenPaths = {}
local remotes = {}

for _, root in ipairs(getClientRoots("")) do
    for _, inst in ipairs(root:GetDescendants()) do
        if not seenInstances[inst] then
            seenInstances[inst] = true
            if inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") or inst:IsA("UnreliableRemoteEvent") then
                local fullName = inst:GetFullName()
                local skip = (not incluirInternos) and (
                    string.find(fullName, "^ReplicatedStorage%.DefaultChatSystemChatEvents")
                    or string.find(fullName, "^CoreGui")
                    or string.find(fullName, "^CorePackages")
                )
                if not skip and not seenPaths[fullName] then
                    seenPaths[fullName] = true
                    local tipoCanal = inst:IsA("RemoteFunction")
                        and "Request/Response (Invoke)"
                        or "Event (FireClient / FireServer)"
                    table.insert(remotes, {
                        caminho = fullName,
                        classe = inst.ClassName,
                        canal = tipoCanal
                    })
                end
            end
        end
    end
end

table.sort(remotes, function(a, b) return a.caminho < b.caminho end)
return HttpService:JSONEncode({ total = #remotes, remotes = remotes })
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