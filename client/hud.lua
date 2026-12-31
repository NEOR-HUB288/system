-- Claude HUD v3.1 — Editorial Clean, Dark Mode & Context Menu
-- Requer: nada. Só execute. Expõe getgenv().ClaudeHUD

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")

-- Paletas de Tema (Claro e Escuro)
local TEMAS = {
	claro = {
		ink        = Color3.fromRGB(28, 25, 23),
		subtexto   = Color3.fromRGB(115, 110, 104),
		superficie = Color3.fromRGB(252, 251, 249),
		base       = Color3.fromRGB(244, 242, 238),
		hoverItem  = Color3.fromRGB(238, 235, 229),
		divisor    = Color3.fromRGB(224, 220, 213),
		borda      = Color3.fromRGB(28, 25, 23),
		ociosoBg   = Color3.fromRGB(235, 233, 228),
		ociosoDot  = Color3.fromRGB(130, 126, 120),
	},
	escuro = {
		ink        = Color3.fromRGB(245, 243, 239),
		subtexto   = Color3.fromRGB(165, 160, 154),
		superficie = Color3.fromRGB(32, 30, 28),
		base       = Color3.fromRGB(24, 22, 21),
		hoverItem  = Color3.fromRGB(48, 45, 42),
		divisor    = Color3.fromRGB(58, 54, 50),
		borda      = Color3.fromRGB(72, 68, 64),
		ociosoBg   = Color3.fromRGB(48, 45, 42),
		ociosoDot  = Color3.fromRGB(165, 160, 154),
	},
}

-- Cores Fixas de Destaque e Estado
local COR_CLAUDE     = Color3.fromRGB(217, 119, 87)
local COR_CLAUDE_HOV = Color3.fromRGB(201, 102, 70)
local COR_BRANCO     = Color3.fromRGB(255, 255, 255)
local COR_OK_BG      = Color3.fromRGB(220, 252, 231)
local COR_OK_DOT     = Color3.fromRGB(22, 163, 74)
local COR_ERRO_BG    = Color3.fromRGB(254, 226, 226)
local COR_ERRO_DOT   = Color3.fromRGB(220, 38, 38)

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

-- Estado Interno
local darkMode = false
local temaAtual = TEMAS.claro
local estado = "ocioso"
local hovering = false
local fixado = false
local menuAberto = false
local ignorarProximoClick = false
local tokenAnim = 0

-- Container raiz
local raiz = Instance.new("Frame")
raiz.Name = "Raiz"
raiz.AnchorPoint = Vector2.new(1, 0)
raiz.Position = UDim2.new(1, -18, 0, 18)
raiz.Size = UDim2.new(0, 40, 0, 40)
raiz.BackgroundTransparency = 1
raiz.Parent = gui

-- Sombra suave
local sombra = Instance.new("Frame")
sombra.Name = "Sombra"
sombra.AnchorPoint = Vector2.new(1, 0)
sombra.Position = UDim2.new(1, 0, 0, 4)
sombra.Size = UDim2.new(1, 0, 1, 0)
sombra.BackgroundColor3 = Color3.fromRGB(15, 14, 12)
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

local gradCaixa = Instance.new("UIGradient")
gradCaixa.Color = ColorSequence.new(temaAtual.superficie, temaAtual.base)
gradCaixa.Rotation = 90
gradCaixa.Parent = caixa

local tracoCaixa = Instance.new("UIStroke")
tracoCaixa.Color = temaAtual.borda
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

local badgeStatus = Instance.new("Frame")
badgeStatus.Name = "BadgeStatus"
badgeStatus.AnchorPoint = Vector2.new(0, 0.5)
badgeStatus.Position = UDim2.new(0, 0, 0.5, 0)
badgeStatus.Size = UDim2.new(0, 22, 0, 22)
badgeStatus.BackgroundColor3 = temaAtual.ociosoBg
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
pontoStatus.BackgroundColor3 = temaAtual.ociosoDot
pontoStatus.BackgroundTransparency = 1
pontoStatus.BorderSizePixel = 0
pontoStatus.ZIndex = 5
pontoStatus.Parent = badgeStatus

local cantoPonto = Instance.new("UICorner")
cantoPonto.CornerRadius = UDim.new(1, 0)
cantoPonto.Parent = pontoStatus

local texto = Instance.new("TextLabel")
texto.Name = "Rotulo"
texto.AnchorPoint = Vector2.new(0, 0.5)
texto.Position = UDim2.new(0, 29, 0.5, 0)
texto.Size = UDim2.new(1, -29, 1, 0)
texto.BackgroundTransparency = 1
texto.Font = Enum.Font.GothamBlack
texto.TextSize = 12
texto.TextColor3 = temaAtual.ink
texto.TextXAlignment = Enum.TextXAlignment.Left
texto.TextTruncate = Enum.TextTruncate.AtEnd
texto.TextTransparency = 1
texto.Text = "OCIOSO"
texto.ZIndex = 4
texto.Parent = conteudo

-- Botão circular Terracota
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

criarRaio(2.6, 15, 0)
criarRaio(15, 2.6, 0)
criarRaio(1.8, 9, 45)
criarRaio(9, 1.8, 45)

----------------------------------------------------------------------
-- Menu de Contexto (Botão Direito / Segurar Dedo no Mobile)
----------------------------------------------------------------------
local menu = Instance.new("Frame")
menu.Name = "ContextMenu"
menu.AnchorPoint = Vector2.new(1, 0)
menu.Position = UDim2.new(1, -18, 0, 64)
menu.Size = UDim2.new(0, 216, 0, 0)
menu.AutomaticSize = Enum.AutomaticSize.Y
menu.BackgroundColor3 = temaAtual.superficie
menu.BorderSizePixel = 0
menu.Visible = false
menu.ZIndex = 20
menu.Parent = gui

local cantoMenu = Instance.new("UICorner")
cantoMenu.CornerRadius = UDim.new(0, 10)
cantoMenu.Parent = menu

local tracoMenu = Instance.new("UIStroke")
tracoMenu.Color = temaAtual.borda
tracoMenu.Thickness = 1.2
tracoMenu.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
tracoMenu.Parent = menu

local padMenu = Instance.new("UIPadding")
padMenu.PaddingTop = UDim.new(0, 6)
padMenu.PaddingBottom = UDim.new(0, 6)
padMenu.PaddingLeft = UDim.new(0, 6)
padMenu.PaddingRight = UDim.new(0, 6)
padMenu.Parent = menu

local layoutMenu = Instance.new("UIListLayout")
layoutMenu.SortOrder = Enum.SortOrder.LayoutOrder
layoutMenu.Padding = UDim.new(0, 2)
layoutMenu.Parent = menu

local itensMenu = {}
local divisoresMenu = {}

local function adicionarDivisor(ordem)
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.new(1, 0, 0, 7)
	wrap.BackgroundTransparency = 1
	wrap.LayoutOrder = ordem
	wrap.ZIndex = 21
	wrap.Parent = menu

	local linha = Instance.new("Frame")
	linha.AnchorPoint = Vector2.new(0.5, 0.5)
	linha.Position = UDim2.new(0.5, 0, 0.5, 0)
	linha.Size = UDim2.new(1, -8, 0, 1)
	linha.BackgroundColor3 = temaAtual.divisor
	linha.BorderSizePixel = 0
	linha.ZIndex = 22
	linha.Parent = wrap

	table.insert(divisoresMenu, linha)
end

local function criarItemMenu(ordem, icone, titulo, atalho, perigoso, aoClicar)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 30)
	btn.BackgroundColor3 = temaAtual.hoverItem
	btn.BackgroundTransparency = 1
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.LayoutOrder = ordem
	btn.ZIndex = 21
	btn.Parent = menu

	local cr = Instance.new("UICorner")
	cr.CornerRadius = UDim.new(0, 6)
	cr.Parent = btn

	local lblIcone = Instance.new("TextLabel")
	lblIcone.AnchorPoint = Vector2.new(0, 0.5)
	lblIcone.Position = UDim2.new(0, 8, 0.5, 0)
	lblIcone.Size = UDim2.new(0, 18, 0, 18)
	lblIcone.BackgroundTransparency = 1
	lblIcone.Font = Enum.Font.GothamBold
	lblIcone.TextSize = 13
	lblIcone.Text = icone
	lblIcone.TextColor3 = perigoso and COR_ERRO_DOT or temaAtual.ink
	lblIcone.ZIndex = 22
	lblIcone.Parent = btn

	local lblTitulo = Instance.new("TextLabel")
	lblTitulo.AnchorPoint = Vector2.new(0, 0.5)
	lblTitulo.Position = UDim2.new(0, 30, 0.5, 0)
	lblTitulo.Size = UDim2.new(1, -76, 1, 0)
	lblTitulo.BackgroundTransparency = 1
	lblTitulo.Font = Enum.Font.GothamMedium
	lblTitulo.TextSize = 12
	lblTitulo.TextXAlignment = Enum.TextXAlignment.Left
	lblTitulo.Text = titulo
	lblTitulo.TextColor3 = perigoso and COR_ERRO_DOT or temaAtual.ink
	lblTitulo.ZIndex = 22
	lblTitulo.Parent = btn
	local lblAtalho = Instance.new("TextLabel")
	lblAtalho.AnchorPoint = Vector2.new(1, 0.5)
	lblAtalho.Position = UDim2.new(1, -8, 0.5, 0)
	lblAtalho.Size = UDim2.new(0, 44, 1, 0)
	lblAtalho.BackgroundTransparency = 1
	lblAtalho.Font = Enum.Font.Gotham
	lblAtalho.TextSize = 10
	lblAtalho.TextXAlignment = Enum.TextXAlignment.Right
	lblAtalho.Text = atalho or ""
	lblAtalho.TextColor3 = temaAtual.subtexto
	lblAtalho.ZIndex = 22
	lblAtalho.Parent = btn
	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundTransparency = 1 }):Play()
	end)
	btn.MouseButton1Click:Connect(function()
		aoClicar()
	end)
	local registro = {
		btn = btn,
		icone = lblIcone,
		titulo = lblTitulo,
		atalho = lblAtalho,
		perigoso = perigoso,
	}
	table.insert(itensMenu, registro)
	return registro
end

-- Funções de Animação, Tema e Controle

local function calcularLarguraIdeal()
	local bounds = TextService:GetTextSize(texto.Text, 12, Enum.Font.GothamBlack, Vector2.new(1000, 40))
	return math.clamp(bounds.X + 86, 124, 340)
end
local function aplicarTemaEstado(corBadgeBg, corPonto, corOrbulo)
	TweenService:Create(badgeStatus, TweenInfo.new(0.22), { BackgroundColor3 = corBadgeBg }):Play()
	TweenService:Create(pontoStatus, TweenInfo.new(0.22), { BackgroundColor3 = corPonto }):Play()
	TweenService:Create(orbulo, TweenInfo.new(0.22), { BackgroundColor3 = corOrbulo }):Play()
end
local function atualizarCoresTema()
	temaAtual = darkMode and TEMAS.escuro or TEMAS.claro
	gradCaixa.Color = ColorSequence.new(temaAtual.superficie, temaAtual.base)
	tracoCaixa.Color = temaAtual.borda
	if estado ~= "erro" then
		texto.TextColor3 = temaAtual.ink
	end
	if estado == "ocioso" then
		aplicarTemaEstado(temaAtual.ociosoBg, temaAtual.ociosoDot, hovering and COR_CLAUDE_HOV or COR_CLAUDE)
	end
	menu.BackgroundColor3 = temaAtual.superficie
	tracoMenu.Color = temaAtual.borda
	for _, div in ipairs(divisoresMenu) do
		div.BackgroundColor3 = temaAtual.divisor
	end
	for _, item in ipairs(itensMenu) do
		item.btn.BackgroundColor3 = temaAtual.hoverItem
		item.atalho.TextColor3 = temaAtual.subtexto
		if not item.perigoso then
			item.icone.TextColor3 = temaAtual.ink
			item.titulo.TextColor3 = temaAtual.ink
		end
	end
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
	if hovering or fixado or menuAberto or estado == "trabalho" or estado == "erro" then return end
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
local itemTema, itemFixar
local function fecharMenu()
	if not menuAberto then return end
	menuAberto = false
	menu.Visible = false
	recolher()
end
local function abrirMenu()
	if itemTema then
		itemTema.icone.Text = darkMode and "☀" or "☾"
		itemTema.titulo.Text = darkMode and "Modo claro" or "Modo escuro"
	end
	if itemFixar then
		itemFixar.titulo.Text = fixado and "Desafixar HUD" or "Fixar expandido"
		itemFixar.atalho.Text = fixado and "ON" or "OFF"
	end
	menuAberto = true
	menu.Visible = true
	expandir()
end
-- Itens do Menu de Contexto
itemTema = criarItemMenu(1, "☾", "Modo escuro", "Tema", false, function()
	darkMode = not darkMode
	atualizarCoresTema()
	fecharMenu()
end)
itemFixar = criarItemMenu(2, "📌", "Fixar expandido", "OFF", false, function()
	fixado = not fixado
	fecharMenu()
	if fixado then expandir() else recolher() end
end)
adicionarDivisor(3)
criarItemMenu(4, "↺", "Resetar para ocioso", "Idle", false, function()
	fixado = false
	fecharMenu()
	if ENV.ClaudeHUD then
		ENV.ClaudeHUD.ocioso()
	end
end)
criarItemMenu(5, "👁", "Ocultar interface", "Hide", false, function()
	fecharMenu()
	gui.Enabled = false
end)
adicionarDivisor(6)
criarItemMenu(7, "✕", "Fechar completamente", "Sair", true, function()
	fecharMenu()
	if ENV.ClaudeHUD then
		ENV.ClaudeHUD.remover()
	end
end)

-- Eventos de Mouse (Direito/Esquerdo) e Mobile (Segurar o Dedo)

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
-- Botão direito no PC
caixa.MouseButton2Click:Connect(function()
	if menuAberto then
		fecharMenu()
	else
		abrirMenu()
	end
end)
-- Segurar o dedo no Mobile (TouchLongPress + fallback cronometrado de 0.45s)
local touchHoldToken = 0
caixa.TouchLongPress:Connect(function(_, state)
	if state == Enum.UserInputState.Begin then
		ignorarProximoClick = true
		abrirMenu()
	end
end)
caixa.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		touchHoldToken += 1
		local meuToken = touchHoldToken
		task.delay(0.45, function()
			if touchHoldToken == meuToken and not menuAberto then
				ignorarProximoClick = true
				abrirMenu()
			end
		end)
	end
end)
caixa.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		touchHoldToken += 1
	end
end)
-- Clique esquerdo normal (ou toque rápido no mobile)
caixa.MouseButton1Click:Connect(function()
	if ignorarProximoClick then
		ignorarProximoClick = false
		return
	end
	if menuAberto then
		fecharMenu()
		return
	end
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
-- Fecha o menu ao clicar/tocar em qualquer lugar fora da cápsula ou do menu
local connFora = UserInputService.InputBegan:Connect(function(input)
	if not menuAberto then return end
	if input.UserInputType ~= Enum.UserInputType.MouseButton1
		and input.UserInputType ~= Enum.UserInputType.MouseButton2
		and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local pos = input.Position
	local function dentroDe(obj)
		local p = obj.AbsolutePosition
		local s = obj.AbsoluteSize
		return pos.X >= p.X and pos.X <= (p.X + s.X) and pos.Y >= p.Y and pos.Y <= (p.Y + s.Y)
	end
	if not dentroDe(menu) and not dentroDe(caixa) then
		fecharMenu()
	end
end)

-- API Pública

local API = {}
function API.ocioso()
	estado = "ocioso"
	pararAnimacoes()
	texto.Text = "OCIOSO"
	texto.TextColor3 = temaAtual.ink
	aplicarTemaEstado(temaAtual.ociosoBg, temaAtual.ociosoDot, hovering and COR_CLAUDE_HOV or COR_CLAUDE)
	if hovering or fixado or menuAberto then
		expandir()
	else
		recolher()
	end
end
function API.trabalho(rotulo)
	estado = "trabalho"
	texto.Text = string.upper(tostring(rotulo or "EXECUTANDO..."))
	texto.TextColor3 = temaAtual.ink
	aplicarTemaEstado(COR_OK_BG, COR_OK_DOT, COR_CLAUDE)
	iniciarAnimacaoTrabalho()
	expandir()
end
function API.concluido(rotulo)
	estado = "ocioso"
	pararAnimacoes()
	texto.Text = string.upper(tostring(rotulo or "CONCLUÍDO"))
	texto.TextColor3 = temaAtual.ink
	aplicarTemaEstado(COR_OK_BG, COR_OK_DOT, COR_CLAUDE)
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
function API.darkMode(ativo)
	darkMode = ativo and true or false
	atualizarCoresTema()
end
function API.visivel(v)
	gui.Enabled = v and true or false
end
function API.remover()
	pararAnimacoes()
	if connFora then connFora:Disconnect() end
	gui:Destroy()
	ENV.ClaudeHUD = nil
end
ENV.ClaudeHUD = API
-- Inicia recolhido como um botão terracota clean
raiz.Size = UDim2.new(0, 40, 0, 40)
giro.Rotation = 0