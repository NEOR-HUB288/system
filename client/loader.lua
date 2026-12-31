local REPO_RAW = "https://github.com/NEOR-HUB288/system"

local function carregar(arquivo)
    local src = game:HttpGet(REPO_RAW .. "/" .. arquivo)
    local fn, err = loadstring(src)
    assert(fn, "Falha ao carregar " .. arquivo .. ": " .. tostring(err))
    return fn()
end

carregar("hud.lua")
carregar("modules/consoleBuffer.lua")
carregar("modules/serializer.lua")
carregar("modules/remoteSpy.lua")
carregar("bridge.lua")