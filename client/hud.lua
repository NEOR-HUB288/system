-- Claude HUD v3 — Editorial Clean & Warm Terracotta
-- Requer: nada. Só execute. Expõe getgenv().ClaudeHUD

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")

-- Paleta Editorial Clean
local COR_INK         = Color3.fromRGB(28, 25, 23)     -- Carvão suave (menos duro que preto puro)
local COR_CREME       = Color3.fromRGB(252, 251, 249)  -- Branco marfim clean
local COR_CREME_BASE  = Color3.fromRGB(244, 242, 238)  -- Base sutil do gradiente
local COR_CLAUDE      = Color3.fromRGB(217, 119, 87)   -- Terracota assinatura Claude
local COR_CLAUDE_HOV  = Color3.fromRGB(201, 102, 70)   -- Terracota no hover
local COR_BRANCO      = Color3.fromRGB(255, 255, 255)

-- Cores de estado
local COR_OCIOSO_BG   = Color3.fromRGB(235, 233, 228)
local COR_OCIOSO_DOT  = Color3.fromRGB(130, 126, 120)
local COR_TRAB_BG     = Color3.fromRGB(255, 237, 229)
local COR_OK_BG       = Color3.fromRGB(220, 252, 231)
local COR_OK_DOT      = Color3.fromRGB(22, 163, 74)
local COR_ERRO_BG     = Color3.fromRGB(254, 226, 226)
local COR_ERRO_DOT    = Color3.fromRGB(220, 38, 38)

local ENV = (getgenv and getgenv()) or _G

local function containerPai()
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then return hui end
    end
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then return cg end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

if ENV.ClaudeHUD and ENV.ClaudeHUD.remover then
    pcall(ENV.ClaudeHUD.remover)
end

local gui = Instance.new("ScreenGui")
gui.Name = "ClaudeHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 10000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = containerPai()

-- Container raiz
local raiz = Instance.new("Frame")
raiz.Name = "Raiz"
raiz.AnchorPoint = Vector2.new(1, 0)
raiz.Position = UDim2.new(1, -18, 0, 18)
raiz.Size = UDim2.new(0, 40, 0, 40)
raiz.BackgroundTransparency = 1
raiz.Parent = gui

-- Sombra suave (não pesada como bloco preto)
local sombra = Instance.new("Frame")
sombra.Name = "Sombra"
sombra.AnchorPoint = Vector2.new(1, 0)
sombra.Position = UDim2.new(1, 0, 0, 4)
sombra.Size = UDim2.new(1, 0, 1, 0)
sombra.BackgroundColor3 = Color3.fromRGB(20, 18, 16)
sombra.BackgroundTransparency = 0.78
sombra.BorderSizePixel = 0
sombra.ZIndex = 1
sombra.Parent = raiz

local cantoSombra = Instance.new("UICorner")
cantoSombra.CornerRadius = UDim.new(1, 0)
cantoSombra.Parent = sombra

-- Cápsula principal
local caixa = Instance.new("TextButton")
caixa.Name = "Caixa"
caixa.AnchorPoint = Vector2.new(1, 0)
caixa.Position = UDim2.new(1, 0, 0, 0)
caixa.Size = UDim2.new(1, 0, 1, 0)
caixa.BackgroundColor3 = COR_BRANCO
caixa.BorderSizePixel = 0
caixa.AutoButtonColor = false
caixa.Text = ""
caixa.ClipsDescendants = true
caixa.ZIndex = 2
caixa.Parent = raiz

local cantoCaixa = Instance.new("UICorner")
cantoCaixa.CornerRadius = UDim.new(1, 0)
cantoCaixa.Parent = caixa

-- Gradiente sutil de superfície para dar acabamento premium
local gradCaixa = Instance.new("UIGradient")
gradCaixa.Color = ColorSequence.new(COR_CREME, COR_CREME_BASE)
gradCaixa.Rotation = 90
gradCaixa.Parent = caixa

local tracoCaixa = Instance.new("UIStroke")
tracoCaixa.Color = COR_INK
tracoCaixa.Thickness = 1.5
tracoCaixa.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
tracoCaixa.Parent = caixa

-- Área esquerda (badge + texto)
local conteudo = Instance.new("Frame")
conteudo.Name = "Conteudo"
conteudo.AnchorPoint = Vector2.new(0, 0.5)
conteudo.Position = UDim2.new(0, 8, 0.5, 0)
conteudo.Size = UDim2.new(1, -52, 1, 0)
conteudo.BackgroundTransparency = 1
conteudo.ZIndex = 3
conteudo.Parent = caixa

-- Micro-badge circular do indicador de status
local badgeStatus = Instance.new("Frame")
badgeStatus.Name = "BadgeStatus"
badgeStatus.AnchorPoint = Vector2.new(0, 0.5)
badgeStatus.Position = UDim2.new(0, 0, 0.5, 0)
badgeStatus.Size = UDim2.new(0, 22, 0, 22)
badgeStatus.BackgroundColor3 = COR_OCIOSO_BG
badgeStatus.BackgroundTransparency = 1
badgeStatus.BorderSizePixel = 0
badgeStatus.ZIndex = 4
badgeStatus.Parent = conteudo

local cantoBadge = Instance.new("UICorner")
cantoBadge.CornerRadius = UDim.new(1, 0)
cantoBadge.Parent = badgeStatus

local pontoStatus = Instance.new("Frame")
pontoStatus.Name = "PontoStatus"
pontoStatus.AnchorPoint = Vector2.new(0.5, 0.5)
pontoStatus.Position = UDim2.new(0.5, 0, 0.5, 0)
pontoStatus.Size = UDim2.new(0, 8, 0, 8)
pontoStatus.BackgroundColor3 = COR_OCIOSO_DOT
pontoStatus.BackgroundTransparency = 1
pontoStatus.BorderSizePixel = 0
pontoStatus.ZIndex = 5
pontoStatus.Parent = badgeStatus

local cantoPonto = Instance.new("UICorner")
cantoPonto.CornerRadius = UDim.new(1, 0)
cantoPonto.Parent = pontoStatus

-- Rótulo principal
local texto = Instance.new("TextLabel")
texto.Name = "Rotulo"
texto.AnchorPoint = Vector2.new(0, 0.5)
texto.Position = UDim2.new(0, 29, 0.5, 0)
texto.Size = UDim2.new(1, -29, 1, 0)
texto.BackgroundTransparency = 1
texto.Font = Enum.Font.GothamBlack
texto.TextSize = 12
texto.TextColor3 = COR_INK
texto.TextXAlignment = Enum.TextXAlignment.Left
texto.TextTruncate = Enum.TextTruncate.AtEnd
texto.TextTransparency = 1
texto.Text = "OCIOSO"
texto.ZIndex = 4
texto.Parent = conteudo

-- Botão circular Terracota (sem UIStroke duplicado)
local orbulo = Instance.new("Frame")
orbulo.Name = "Orbulo"
orbulo.AnchorPoint = Vector2.new(1, 0.5)
orbulo.Position = UDim2.new(1, -4, 0.5, 0)
orbulo.Size = UDim2.new(0, 32, 0, 32)
orbulo.BackgroundColor3 = COR_CLAUDE
orbulo.BorderSizePixel = 0
orbulo.ZIndex = 5
orbulo.Parent = caixa

local cantoOrb = Instance.new("UICorner")
cantoOrb.CornerRadius = UDim.new(1, 0)
cantoOrb.Parent = orbulo

-- Ícone Sparkle / Estrela de IA (4 pontas cruzadas + núcleo)
local giro = Instance.new("Frame")
giro.Name = "Sparkle"
giro.AnchorPoint = Vector2.new(0.5, 0.5)
giro.Position = UDim2.new(0.5, 0, 0.5, 0)
giro.Size = UDim2.new(0, 18, 0, 18)
giro.BackgroundTransparency = 1
giro.ZIndex = 6
giro.Parent = orbulo




local function criarRaio(largura, altura, rotacao)
    local raio = Instance.new("Frame")
    raio.AnchorPoint = Vector2.new(0.5, 0.5)
    raio.Position = UDim2.new(0.5, 0, 0.5, 0)
    raio.Size = UDim2.new(0, largura, 0, altura)
    raio.BackgroundColor3 = COR_BRANCO
    raio.BorderSizePixel = 0
    raio.Rotation = rotacao
    raio.ZIndex = 7

    local cr = Instance.new("UICorner")
    cr.CornerRadius = UDim.new(1, 0)
    cr.Parent = raio

    raio.Parent = giro
    return raio
end

-- Estrela de 4 pontas principais + 2 diagonais menores (estilo sparkle Claude)
criarRaio(2.6, 15, 0)
criarRaio(15, 2.6, 0)
criarRaio(1.8, 9, 45)
criarRaio(9, 1.8, 45)

-- Estado e Controle
local estado = "ocioso"
local hovering = false
local fixado = false
local tokenAnim = 0

local function calcularLarguraIdeal()
    local bounds = TextService:GetTextSize(texto.Text, 12, Enum.Font.GothamBlack, Vector2.new(1000, 40))
    return math.clamp(bounds.X + 86, 124, 340)
end

local function aplicarTemaEstado(corBadgeBg, corPonto, corOrbulo)
    TweenService:Create(badgeStatus, TweenInfo.new(0.22), { BackgroundColor3 = corBadgeBg }):Play()
    TweenService:Create(pontoStatus, TweenInfo.new(0.22), { BackgroundColor3 = corPonto }):Play()
    TweenService:Create(orbulo, TweenInfo.new(0.22), { BackgroundColor3 = corOrbulo }):Play()
end

local function pararAnimacoes()
    tokenAnim += 1
    pontoStatus.Size = UDim2.new(0, 8, 0, 8)
    giro.Size = UDim2.new(0, 18, 0, 18)
end

local function iniciarAnimacaoTrabalho()
    tokenAnim += 1
    local meu = tokenAnim
    task.spawn(function()
        while tokenAnim == meu do
            TweenService:Create(giro, TweenInfo.new(1.4, Enum.EasingStyle.Linear), {
                Rotation = giro.Rotation + 180
            }):Play()
            TweenService:Create(pontoStatus, TweenInfo.new(0.45, Enum.EasingStyle.Sine), {
                Size = UDim2.new(0, 11, 0, 11)
            }):Play()
            task.wait(0.45)
            if tokenAnim ~= meu then break end
            TweenService:Create(pontoStatus, TweenInfo.new(0.45, Enum.EasingStyle.Sine), {
                Size = UDim2.new(0, 7, 0, 7)
            }):Play()
            task.wait(0.45)
        end
    end)
end

local function expandir()
    local largura = calcularLarguraIdeal()
    TweenService:Create(raiz, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, largura, 0, 40)
    }):Play()
    if estado ~= "trabalho" then
        TweenService:Create(giro, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Rotation = 45
        }):Play()
    end
    TweenService:Create(texto, TweenInfo.new(0.2), { TextTransparency = 0 }):Play()
    TweenService:Create(badgeStatus, TweenInfo.new(0.2), { BackgroundTransparency = 0 }):Play()
    TweenService:Create(pontoStatus, TweenInfo.new(0.2), { BackgroundTransparency = 0 }):Play()
end

local function recolher()
    if hovering or fixado or estado == "trabalho" or estado == "erro" then return end

    TweenService:Create(raiz, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 40, 0, 40)
    }):Play()
    TweenService:Create(giro, TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Rotation = 0
    }):Play()
    TweenService:Create(texto, TweenInfo.new(0.14), { TextTransparency = 1 }):Play()
    TweenService:Create(badgeStatus, TweenInfo.new(0.14), { BackgroundTransparency = 1 }):Play()
    TweenService:Create(pontoStatus, TweenInfo.new(0.14), { BackgroundTransparency = 1 }):Play()
end

-- Interações de Mouse
caixa.MouseEnter:Connect(function()
    hovering = true
    if estado == "ocioso" then
        TweenService:Create(orbulo, TweenInfo.new(0.18), { BackgroundColor3 = COR_CLAUDE_HOV }):Play()
    end
    TweenService:Create(caixa, TweenInfo.new(0.16), { Position = UDim2.new(1, 0, 0, -1) }):Play()
    expandir()
end)
caixa.MouseLeave:Connect(function()
hovering = false
if estado == "ocioso" then
TweenService:Create(orbulo, TweenInfo.new(0.18), { BackgroundColor3 = COR_CLAUDE }):Play()
end
TweenService:Create(caixa, TweenInfo.new(0.16), { Position = UDim2.new(1, 0, 0, 0) }):Play()
recolher()
end)
caixa.MouseButton1Click:Connect(function()
TweenService:Create(caixa, TweenInfo.new(0.08), { Position = UDim2.new(1, 0, 0, 2) }):Play()
task.delay(0.08, function()
TweenService:Create(caixa, TweenInfo.new(0.12), {
Position = hovering and UDim2.new(1, 0, 0, -1) or UDim2.new(1, 0, 0, 0)
}):Play()
end)
if estado == "erro" then
fixado = false
ENV.ClaudeHUD.ocioso()
else
fixado = not fixado
if fixado then expandir() else recolher() end
end
end)
-- API Pública
local API = {}
function API.ocioso()
estado = "ocioso"
pararAnimacoes()
texto.Text = "OCIOSO"
texto.TextColor3 = COR_INK
aplicarTemaEstado(COR_OCIOSO_BG, COR_OCIOSO_DOT, hovering and COR_CLAUDE_HOV or COR_CLAUDE)
if hovering or fixado then
expandir()
else
recolher()
end
end
function API.trabalho(rotulo)
estado = "trabalho"
texto.Text = string.upper(tostring(rotulo or "EXECUTANDO..."))
texto.TextColor3 = COR_INK
aplicarTemaEstado(COR_TRAB_BG, COR_CLAUDE, COR_CLAUDE)
iniciarAnimacaoTrabalho()
expandir()
end
function API.concluido(rotulo)
estado = "ocioso"
pararAnimacoes()
texto.Text = string.upper(tostring(rotulo or "CONCLUÍDO"))
texto.TextColor3 = COR_INK
aplicarTemaEstado(COR_OK_BG, COR_OK_DOT, COR_OK_DOT)
expandir()
task.delay(1.2, function()
if estado == "ocioso" then
API.ocioso()
end
end)
end
function API.erro(rotulo)
estado = "erro"
pararAnimacoes()
texto.Text = string.upper(tostring(rotulo or "ERRO NA PONTE"))
texto.TextColor3 = COR_ERRO_DOT
aplicarTemaEstado(COR_ERRO_BG, COR_ERRO_DOT, COR_ERRO_DOT)
expandir()
end
function API.visivel(v)
gui.Enabled = v and true or false
end
function API.remover()
pararAnimacoes()
gui:Destroy()
ENV.ClaudeHUD = nil
end
ENV.ClaudeHUD = API
-- Inicia recolhido como um botão terracota clean com borda marfim/preta
raiz.Size = UDim2.new(0, 40, 0, 40)
giro.Rotation = 0