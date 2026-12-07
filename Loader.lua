--!strict
-- [[ Eclipse Hub — Secure API + HWID System + Auto Execute + Favorites + Keybind + Injected Sidebar Search ]]

local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local player = game.Players.LocalPlayer

-- ==========================================
-- NOTIFICAÇÕES PRÓPRIAS (canto superior direito, estilo do loader)
-- Usam os MESMOS ícones (Lucide) do WindUI, num selo arredondado com a cor do tipo.
-- Barrinha de tempo no fundo. Máximo de 3 no ecrã. Toca numa notificação para a fechar.
-- ==========================================
local TweenSvc = game:GetService("TweenService")
local NOTIF_W = 200 -- largura FIXA de todas as notificações (pixels); altura ajusta-se ao texto
local NOTIF_MARGIN = 8 -- distância à borda direita/superior
local NOTIF_TIME = 3.5 -- segundos no ecrã
local NOTIF_MAX = 3 -- máximo de notificações ao mesmo tempo

-- WindUI é carregado já aqui só para ir buscar os ícones (a janela usa a mesma instância)
local WindUILib: any = nil
do
	local okLib, lib = pcall(function()
		return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
	end)
	if okLib and lib then
		WindUILib = lib
	end
end

local notifHolder: Frame? = nil
local notifCounter = 0
local activeNotifs: { Frame } = {}

-- tipo -> ícones Lucide (tenta por ordem) + símbolo de reserva + cor
local NOTIF_KINDS = {
	default = { icons = { "moon" }, draw = "moon", glyph = "•", color = Color3.fromRGB(225, 225, 240) },
	star = { icons = { "star" }, glyph = "★", color = Color3.fromRGB(255, 200, 40) },
	["trash-2"] = { icons = { "trash-2" }, glyph = "×", color = Color3.fromRGB(235, 95, 95) },
	error = {
		icons = { "triangle-alert", "alert-triangle", "circle-alert", "alert-circle" },
		glyph = "!",
		color = Color3.fromRGB(235, 95, 95),
	},
}

-- Põe um ícone Lucide do WindUI num ImageLabel. Devolve true se funcionou.
local function applyLucide(img: ImageLabel, names: { string }): boolean
	if not WindUILib then
		return false
	end
	for _, name in ipairs(names) do
		local ok = pcall(function()
			local ic = WindUILib.Creator.Icon(name)
			if type(ic) == "string" then
				img.Image = ic
			elseif type(ic) == "table" then
				if type(ic[1]) == "string" and type(ic[2]) == "table" then
					img.Image = ic[1]
					img.ImageRectSize = ic[2].ImageRectSize
					img.ImageRectPosition = ic[2].ImageRectPosition
				elseif ic.Image then
					img.Image = ic.Image
					if ic.ImageRectSize then
						img.ImageRectSize = ic.ImageRectSize
						img.ImageRectPosition = ic.ImageRectPosition
					end
				else
					error("formato de ícone desconhecido")
				end
			else
				error("ícone inexistente")
			end
			if img.Image == "" then
				error("ícone vazio")
			end
		end)
		if ok then
			return true
		end
		pcall(function()
			img.Image = ""
			img.ImageRectSize = Vector2.new(0, 0)
			img.ImageRectPosition = Vector2.new(0, 0)
		end)
	end
	return false
end

local function getNotifHolder(): Frame
	if notifHolder and notifHolder.Parent then
		return notifHolder
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "NotifHost" -- sem "Eclipse"/"WindUI" no nome, para não confundir com o loader
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 1000
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local okParent = pcall(function()
		gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
	end)
	if not okParent or not gui.Parent then
		gui.Parent = player:WaitForChild("PlayerGui")
	end

	local holder = Instance.new("Frame")
	holder.Name = "Holder"
	holder.AnchorPoint = Vector2.new(1, 0)
	holder.Position = UDim2.new(1, -NOTIF_MARGIN, 0, NOTIF_MARGIN)
	holder.Size = UDim2.fromOffset(NOTIF_W, 0)
	holder.AutomaticSize = Enum.AutomaticSize.Y
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.Parent = gui

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	layout.Parent = holder

	notifHolder = holder
	return holder
end

local function dismissNotif(wrapper: Frame, card: GuiObject)
	local idx = table.find(activeNotifs, wrapper)
	if not idx then
		return
	end
	table.remove(activeNotifs, idx)

	local tw = TweenSvc:Create(
		card,
		TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ Position = UDim2.new(1, 300, 0, 0) }
	)
	tw.Completed:Connect(function()
		wrapper:Destroy()
	end)
	tw:Play()
end

local function buildNotif(title, text, icon)
	local holder = getNotifHolder()

	local kind = NOTIF_KINDS[icon or ""] or NOTIF_KINDS.default
	if string.find(tostring(title), "ERRO") then
		kind = NOTIF_KINDS.error
	end
	local accent = kind.color

	-- medidas (tudo em pixels fixos, para todas as notificações terem o mesmo tamanho)
	local PAD_L, PAD_R, PAD_V = 8, 12, 8
	local BADGE, GAP = 26, 9
	local rowW = NOTIF_W - PAD_L - PAD_R
	local textW = rowW - BADGE - GAP

	local cardBg = Color3.fromRGB(26, 26, 30)
	local badgeBg = cardBg:Lerp(accent, 0.14) -- tinta suave, opaca (serve também de "recorte" da lua)

	-- no máximo 3: a mais antiga sai para dar lugar à nova
	while #activeNotifs >= NOTIF_MAX do
		local oldest = activeNotifs[1]
		local oldCard = oldest:FindFirstChild("Card")
		if oldCard then
			dismissNotif(oldest, oldCard)
		else
			table.remove(activeNotifs, 1)
			oldest:Destroy()
		end
	end

	notifCounter += 1

	local wrapper = Instance.new("Frame")
	wrapper.Name = "Notif"
	wrapper.BackgroundTransparency = 1
	wrapper.BorderSizePixel = 0
	wrapper.Size = UDim2.new(1, 0, 0, 0)
	wrapper.AutomaticSize = Enum.AutomaticSize.Y
	wrapper.LayoutOrder = notifCounter
	wrapper.Parent = holder

	local card = Instance.new("TextButton")
	card.Name = "Card"
	card.AutoButtonColor = false
	card.Text = ""
	card.AnchorPoint = Vector2.new(1, 0)
	card.Position = UDim2.new(1, NOTIF_W + 30, 0, 0)
	card.Size = UDim2.fromOffset(NOTIF_W, 0)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.BackgroundColor3 = cardBg
	card.BackgroundTransparency = 0.05
	card.BorderSizePixel = 0
	card.Parent = wrapper

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 13)
	corner.Parent = card

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.Transparency = 0.9
	stroke.Thickness = 1
	stroke.Parent = card

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, PAD_V)
	pad.PaddingBottom = UDim.new(0, PAD_V)
	pad.PaddingLeft = UDim.new(0, PAD_L)
	pad.PaddingRight = UDim.new(0, PAD_R)
	pad.Parent = card

	local cardList = Instance.new("UIListLayout")
	cardList.SortOrder = Enum.SortOrder.LayoutOrder
	cardList.Parent = card

	-- linha: selo do ícone + texto
	local row = Instance.new("Frame")
	row.Name = "Row"
	row.BackgroundTransparency = 1
	row.BorderSizePixel = 0
	row.Size = UDim2.fromOffset(rowW, 0)
	row.AutomaticSize = Enum.AutomaticSize.Y
	row.LayoutOrder = 1
	row.Parent = card

	local rowList = Instance.new("UIListLayout")
	rowList.FillDirection = Enum.FillDirection.Horizontal
	rowList.VerticalAlignment = Enum.VerticalAlignment.Center
	rowList.Padding = UDim.new(0, GAP)
	rowList.SortOrder = Enum.SortOrder.LayoutOrder
	rowList.Parent = row

	-- selo arredondado com contorno na cor do tipo
	local badge = Instance.new("Frame")
	badge.Name = "Badge"
	badge.Size = UDim2.fromOffset(BADGE, BADGE)
	badge.BackgroundColor3 = badgeBg
	badge.BorderSizePixel = 0
	badge.LayoutOrder = 1
	badge.Parent = row

	local badgeCorner = Instance.new("UICorner")
	badgeCorner.CornerRadius = UDim.new(0, 9)
	badgeCorner.Parent = badge

	local badgeStroke = Instance.new("UIStroke")
	badgeStroke.Color = accent
	badgeStroke.Transparency = 0.72
	badgeStroke.Thickness = 1
	badgeStroke.Parent = badge

	-- ícone Lucide do WindUI (se existir)
	local okIcon = pcall(function()
		local iconImg = Instance.new("ImageLabel")
		iconImg.Name = "Icon"
		iconImg.BackgroundTransparency = 1
		iconImg.AnchorPoint = Vector2.new(0.5, 0.5)
		iconImg.Position = UDim2.fromScale(0.5, 0.5)
		iconImg.Size = UDim2.fromOffset(14, 14)
		iconImg.ImageColor3 = accent
		iconImg.Parent = badge
		if not applyLucide(iconImg, kind.icons) then
			iconImg:Destroy()
			error("sem ícone lucide")
		end
	end)

	if not okIcon then
		pcall(function()
			if kind.draw == "moon" then
				-- lua crescente desenhada com 2 círculos (igual ao logo do loader)
				local body = Instance.new("Frame")
				body.Name = "MoonBody"
				body.AnchorPoint = Vector2.new(0.5, 0.5)
				body.Position = UDim2.fromOffset(12, 14)
				body.Size = UDim2.fromOffset(13, 13)
				body.BackgroundColor3 = accent
				body.BorderSizePixel = 0
				body.Parent = badge
				local bc = Instance.new("UICorner")
				bc.CornerRadius = UDim.new(1, 0)
				bc.Parent = body

				local cut = Instance.new("Frame")
				cut.Name = "MoonCut"
				cut.AnchorPoint = Vector2.new(0.5, 0.5)
				cut.Position = UDim2.fromOffset(16, 10)
				cut.Size = UDim2.fromOffset(11, 11)
				cut.BackgroundColor3 = badgeBg
				cut.BorderSizePixel = 0
				cut.ZIndex = 2
				cut.Parent = badge
				local cc = Instance.new("UICorner")
				cc.CornerRadius = UDim.new(1, 0)
				cc.Parent = cut
			else
				local glyph = Instance.new("TextLabel")
				glyph.BackgroundTransparency = 1
				glyph.Size = UDim2.fromScale(1, 1)
				glyph.Font = Enum.Font.GothamBold
				glyph.TextSize = 14
				glyph.Text = kind.glyph
				glyph.TextColor3 = accent
				glyph.Parent = badge
			end
		end)
	end

	-- coluna de texto (largura fixa)
	local col = Instance.new("Frame")
	col.Name = "Text"
	col.BackgroundTransparency = 1
	col.BorderSizePixel = 0
	col.Size = UDim2.fromOffset(textW, 0)
	col.AutomaticSize = Enum.AutomaticSize.Y
	col.LayoutOrder = 2
	col.Parent = row

	local colList = Instance.new("UIListLayout")
	colList.Padding = UDim.new(0, 1)
	colList.SortOrder = Enum.SortOrder.LayoutOrder
	colList.Parent = col

	local function makeLabel(content, font, size, color, order)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Size = UDim2.fromOffset(textW, 0)
		l.AutomaticSize = Enum.AutomaticSize.Y
		l.Font = font
		l.TextSize = size
		l.TextColor3 = color
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextWrapped = true
		l.Text = content
		l.LayoutOrder = order
		l.Parent = col
		return l
	end

	makeLabel(tostring(title), Enum.Font.GothamBold, 12, Color3.fromRGB(255, 255, 255), 1)
	if text and text ~= "" then
		makeLabel(tostring(text), Enum.Font.Gotham, 11, Color3.fromRGB(165, 165, 178), 2)
	end

	table.insert(activeNotifs, wrapper)

	card.Activated:Connect(function()
		dismissNotif(wrapper, card)
	end)

	TweenSvc:Create(
		card,
		TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{ Position = UDim2.new(1, 0, 0, 0) }
	):Play()

	task.delay(NOTIF_TIME, function()
		if wrapper.Parent then
			dismissNotif(wrapper, card)
		end
	end)

	-- barrinha de tempo no fundo (protegida: é só um extra)
	pcall(function()
		local spacer = Instance.new("Frame")
		spacer.BackgroundTransparency = 1
		spacer.BorderSizePixel = 0
		spacer.Size = UDim2.fromOffset(0, 7)
		spacer.LayoutOrder = 2
		spacer.Parent = card

		local barHolder = Instance.new("Frame")
		barHolder.BackgroundTransparency = 1
		barHolder.BorderSizePixel = 0
		barHolder.Size = UDim2.fromOffset(rowW, 2)
		barHolder.LayoutOrder = 3
		barHolder.Parent = card

		local bar = Instance.new("Frame")
		bar.Name = "TimeBar"
		bar.BackgroundColor3 = accent
		bar.BackgroundTransparency = 0.3
		bar.BorderSizePixel = 0
		bar.Size = UDim2.fromOffset(rowW, 2)
		bar.Parent = barHolder

		local barCorner = Instance.new("UICorner")
		barCorner.CornerRadius = UDim.new(1, 0)
		barCorner.Parent = bar

		TweenSvc:Create(bar, TweenInfo.new(NOTIF_TIME, Enum.EasingStyle.Linear), {
			Size = UDim2.fromOffset(0, 2),
		}):Play()
	end)
end

local function notify(title, text, icon)
	local ok, err = pcall(buildNotif, title, text, icon)
	if not ok then
		warn("[Eclipse Notif] erro a criar notificação: " .. tostring(err))
		-- Plano B: notificação padrão do Roblox
		pcall(function()
			game.StarterGui:SetCore("SendNotification", { Title = title, Text = text, Duration = 5 })
		end)
	end
end

-- ==========================================
-- OFUSCAÇÃO DO TOKEN (BASE64)
-- ==========================================
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function _d(data)
	data = string.gsub(data, "[^" .. B64 .. "=]", "")
	return (data:gsub(".", function(x)
		if x == "=" then
			return ""
		end
		local r, f = "", (B64:find(x) - 1)
		for i = 6, 1, -1 do
			r = r .. (f % 2 ^ i - f % 2 ^ (i - 1) > 0 and "1" or "0")
		end
		return r
	end):gsub("%d%d%d?%d?%d?%d?%d?%d?", function(x)
		if #x ~= 8 then
			return ""
		end
		local c = 0
		for i = 1, 8 do
			c = c + (x:sub(i, i) == "1" and 2 ^ (8 - i) or 0)
		end
		return string.char(c)
	end))
end

-- URL do servidor (Cloudflare) mascarado em Base64: não aparece em texto no script
local BASE_URL = _d("aHR0cHM6Ly9lY2xpcHNlLXByb3h5LmFuZHJlcGVxdWVubzMxLndvcmtlcnMuZGV2")

-- ==========================================
-- SISTEMA DE HWID DO DISPOSITIVO
-- ==========================================
local function getDeviceHWID()
	local hwid = nil
	if gethwid then
		local ok, result = pcall(gethwid)
		if ok and type(result) == "string" and #result > 0 then
			hwid = result
		end
	end
	if not hwid and syn and syn.get_hwid then
		local ok, result = pcall(syn.get_hwid)
		if ok and type(result) == "string" and #result > 0 then
			hwid = result
		end
	end
	if not hwid and krnl_gethwid then
		local ok, result = pcall(krnl_gethwid)
		if ok and type(result) == "string" and #result > 0 then
			hwid = result
		end
	end
	if not hwid then
		hwid = "USER_" .. tostring(player.UserId)
	end
	return hwid
end

-- ==========================================
-- 1. SISTEMA DE SEGURANÇA (KEY + HWID)
-- ==========================================
local userKey = getgenv().Key or _G.Key

if not userKey or userKey == "" then
	notify("Eclipse", "ERRO: Nenhuma Key! (getgenv().Key)")
	return
end

userKey = string.gsub(userKey, "[%s\"']", "")
notify("Eclipse", "A validar Key e Dispositivo...")

local hwid = getDeviceHWID()
local API_URL = BASE_URL .. "/api/validate?key="
	.. HttpService:UrlEncode(userKey)
	.. "&hwid="
	.. HttpService:UrlEncode(hwid)
	.. "&_t="
	.. tostring(os.time())

local function getData(url)
	if request then
		local ok, res = pcall(request, { Url = url, Method = "GET" })
		if ok and res and res.Body then
			return res.Body
		end
	end
	local ok, res = pcall(function()
		return game:HttpGet(url, true)
	end)
	if ok and res then
		return res
	end
	return nil
end

local res = getData(API_URL)
if not res then
	notify("Eclipse ERRO", "Erro ao ligar ao servidor.")
	return
end

local success, data = pcall(function()
	return HttpService:JSONDecode(res)
end)

if not success or not data or not data.valid then
	local erro = (data and data.error) or "Key Inválida ou bloqueada."
	notify("Eclipse ERRO", erro)
	return
end

notify("Eclipse", "Acesso Autorizado! A carregar...")

-- ==========================================
-- 2. LISTA DE SCRIPTS (quem decide é o Cloudflare)
-- O loader NÃO valida nada sozinho: só envia key + HWID e usa o que o Cloudflare responder.
-- Se não aprovar, não vem lista de scripts e o loader pára aqui.
-- ==========================================
local GameScripts = data.scripts

if type(GameScripts) ~= "table" then
	notify("Eclipse ERRO", "Resposta inválida do servidor.")
	return
end

-- ==========================================
-- 3. WINDUI LOADER
-- ==========================================
local WindUI = WindUILib or loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
if not WindUI then
	return warn("[Eclipse Hub] WindUI falhou.")
end

local Games = {}
for gameName, _ in pairs(GameScripts) do
	table.insert(Games, gameName)
end

table.sort(Games, function(a, b)
	local aNum = tonumber(a:sub(1, 1))
	local bNum = tonumber(b:sub(1, 1))
	if aNum and not bNum then
		return false
	end
	if not aNum and bNum then
		return true
	end
	return a:lower() < b:lower()
end)

local Window = WindUI:CreateWindow({
	Title = "Eclipse Hub",
	Icon = "moon",
	Author = "@By_Andryx",
	Folder = "EclipseHub",
	Size = UDim2.fromOffset(680, 500),
	Transparent = true,
	Theme = "Dark",
	SideBarWidth = 200,
	HasOutline = true,
	User = {
		Enabled = true,
		Name = player.DisplayName,
		Desc = "@" .. player.Name,
		Icon = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150",
		Callback = function()
			print("Perfil clicado, https://discord.gg/76tHHGBrfz")
		end,
	},
})

-- Botão de abrir o loader: contorno branco/cinza suave (em vez do degradê azul/rosa)
local OPEN_BTN_COLOR = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(165, 165, 178)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
})
pcall(function()
	Window:EditOpenButton({
		Color = OPEN_BTN_COLOR,
	})
end)

-- ==========================================
-- CONFIGURAÇÃO DE SCRIPTS (ex.: Blox Fruits > Eclipse Hub Kaitun)
--
-- O código do script (o loadstring) NÃO muda. O loader só troca os valores do
-- getgenv().Config no momento de executar: os true/false, números, textos e o URL do webhook
-- que escolheres no editor (lápis ✎ no cartão do script) são os que vão para o jogo.
--
-- O NOME tem de ser igual ao do manifest. Para dar configuração a outro script, copia o bloco.
-- Formato de cada linha: { "Nome", valorPadrão } ; grupos: { "Grupo", { ...linhas... } } ;
-- lista de opções: { "Team", "Pirates", options = { "Pirates", "Marines" } }
-- ==========================================
local ScriptConfigSpecs = {
	["Eclipse Hub Kaitun"] = {
		{ "Team", "Pirates", options = { "Pirates", "Marines" } },
		{ "FastTween", true },
		{ "AutoHop", false },
		{ "HopWhenIdle", false },
		{ "FpsBoost", true },
		{ "FpsCap", 60 },
		{ "RemoveSFX", true },
		{ "BlockAcc", true },
		{ "BlackScreen", false },
		{ "DisableIslandLOD", false },
		{ "Buy Haki", {
			{ "Skyjump", true },
			{ "Buso", true },
			{ "Soru", true },
			{ "Observation", true },
		} },
		{ "CursedDualKatana", true },
		{ "SoulGuitar", true },
		{ "FarmBoneForx2EXP", false },
		{ "Auto Hop API", {
			{ "RipIndra", true },
			{ "DoughKing", true },
			{ "FullMoon", true },
			{ "Darkbeard", true },
			{ "SoulReaper", true },
			{ "CakePrince", true },
			{ "PirateRaid", true },
		} },
		{ "WebhookEnabled", false },
		{ "WebhookUrl", "" },
		{ "WebhookIntervalMinutes", 5 },
	},
}

local ScriptConfigFile = "EclipseHub_ScriptConfigs.json"
local savedScriptConfigs = {} -- [nomeDoScript] = valores guardados
local liveScriptConfigs = {} -- [nomeDoScript] = tabela editada pela interface

if isfile and isfile(ScriptConfigFile) then
	local ok, content = pcall(readfile, ScriptConfigFile)
	if ok and content then
		local parsedOk, parsedData = pcall(function()
			return HttpService:JSONDecode(content)
		end)
		if parsedOk and type(parsedData) == "table" then
			savedScriptConfigs = parsedData
		end
	end
end

local warnedNoSave = false
local function saveScriptConfigs()
	if not writefile then
		if not warnedNoSave then
			warnedNoSave = true
			notify("Configuração", "O teu executor não consegue guardar ficheiros: as opções não ficam guardadas.")
		end
		return
	end

	-- junta o que já estava guardado (de outros scripts) com o que foi editado agora
	local out = {}
	for k, v in pairs(savedScriptConfigs) do
		out[k] = v
	end
	for k, v in pairs(liveScriptConfigs) do
		out[k] = v
	end

	local ok, err = pcall(function()
		writefile(ScriptConfigFile, HttpService:JSONEncode(out))
	end)
	if not ok then
		warn("[Eclipse] Não consegui guardar a configuração: " .. tostring(err))
	end
end

-- valores padrão a partir da lista ordenada
local function specToDefaults(spec)
	local t = {}
	for _, item in ipairs(spec) do
		local key, val = item[1], item[2]
		if type(val) == "table" then
			t[key] = specToDefaults(val)
		else
			t[key] = val
		end
	end
	return t
end

-- copia de "source" para "target" só as chaves que já existem e com o mesmo tipo
local function mergeInto(target, source)
	for k, v in pairs(source) do
		local cur = target[k]
		if cur ~= nil then
			if type(cur) == "table" and type(v) == "table" then
				mergeInto(cur, v)
			elseif type(cur) == type(v) then
				target[k] = v
			end
		end
	end
end

-- configuração atual de um script = padrão + o que o utilizador guardou
local function getLiveConfig(scriptName)
	local live = liveScriptConfigs[scriptName]
	if not live then
		live = specToDefaults(ScriptConfigSpecs[scriptName])
		if type(savedScriptConfigs[scriptName]) == "table" then
			mergeInto(live, savedScriptConfigs[scriptName])
		end
		liveScriptConfigs[scriptName] = live
	end
	return live
end

-- Chamado ao executar: faz o script usar a configuração do menu.
-- O script costuma fazer "getgenv().Config = DefaultConfig"; trocamos essa linha, em memória,
-- por uma que aplica os valores do menu por cima do DefaultConfig. O resto do script fica igual.
local function applyScriptConfig(scriptName, source)
	local cfg = getLiveConfig(scriptName)

	getgenv().EclipseApplyConfig = function(default)
		if type(default) == "table" then
			mergeInto(default, cfg)
			return default
		end
		return cfg
	end

	local patched, n = string.gsub(source, "getgenv%(%)%.Config%s*=%s*([%w_]+)", "getgenv().Config = getgenv().EclipseApplyConfig(%1)")
	if n > 0 then
		return patched
	end

	-- script sem essa linha (ex.: o script final direto): define a Config antes de correr
	getgenv().Config = cfg
	return source
end

-- Copia (em profundidade) os valores de "src" para "dst"
local function assignDeep(dst, src)
	for k, v in pairs(src) do
		if type(v) == "table" and type(dst[k]) == "table" then
			assignDeep(dst[k], v)
		else
			dst[k] = v
		end
	end
end

-- Lápis do cartão: ícone Lucide do WindUI, ou um lápis desenhado se não houver ícone
local function makePencilButton(): TextButton
	local GRAY = Color3.fromRGB(150, 150, 160)
	local btn = Instance.new("TextButton")
	btn.Name = "EditPencil"
	btn.Text = ""
	btn.BackgroundTransparency = 1
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.AnchorPoint = Vector2.new(0.5, 0.5)

	local tint = {} -- objetos que mudam de cor ao passar o rato

	local okIcon = pcall(function()
		local img = Instance.new("ImageLabel")
		img.Name = "Icon"
		img.BackgroundTransparency = 1
		img.AnchorPoint = Vector2.new(0.5, 0.5)
		img.Position = UDim2.fromScale(0.5, 0.5)
		img.Size = UDim2.fromScale(0.8, 0.8)
		img.ImageColor3 = GRAY
		img.Parent = btn
		if not applyLucide(img, { "pencil", "square-pen", "pen", "edit" }) then
			img:Destroy()
			error("sem ícone lucide")
		end
		table.insert(tint, { obj = img, prop = "ImageColor3" })
	end)

	if not okIcon then
		-- lápis desenhado: corpo + ponta, rodados 45°
		local body = Instance.new("Frame")
		body.AnchorPoint = Vector2.new(0.5, 0.5)
		body.Position = UDim2.fromScale(0.56, 0.44)
		body.Size = UDim2.fromScale(0.62, 0.2)
		body.Rotation = -45
		body.BackgroundColor3 = GRAY
		body.BorderSizePixel = 0
		body.Parent = btn
		local bc = Instance.new("UICorner")
		bc.CornerRadius = UDim.new(0.3, 0)
		bc.Parent = body
		table.insert(tint, { obj = body, prop = "BackgroundColor3" })

		local tip = Instance.new("Frame")
		tip.AnchorPoint = Vector2.new(0.5, 0.5)
		tip.Position = UDim2.fromScale(0.2, 0.8)
		tip.Size = UDim2.fromScale(0.2, 0.2)
		tip.Rotation = 45
		tip.BackgroundColor3 = GRAY
		tip.BorderSizePixel = 0
		tip.Parent = btn
		table.insert(tint, { obj = tip, prop = "BackgroundColor3" })
	end

	local function paint(c)
		for _, t in ipairs(tint) do
			pcall(function()
				t.obj[t.prop] = c
			end)
		end
	end
	btn.MouseEnter:Connect(function()
		paint(Color3.new(1, 1, 1))
	end)
	btn.MouseLeave:Connect(function()
		paint(GRAY)
	end)
	return btn
end

-- Editor da configuração: janela por cima do menu (abre ao clicar no lápis do cartão)
local function openScriptConfigEditor(scriptName, card)
	local spec = ScriptConfigSpecs[scriptName]
	if not spec or not card then
		return
	end
	local live = getLiveConfig(scriptName)

	local screenGui = card:FindFirstAncestorOfClass("ScreenGui")
	if not screenGui then
		return
	end
	-- o editor fica dentro da JANELA do WindUI (acompanha-a quando a arrastas e herda a escala).
	-- A janela = o ancestral mais alto do cartão que NÃO ocupa quase o ecrã todo.
	local screenW = screenGui.AbsoluteSize.X
	local win: Instance? = nil
	local node: Instance? = card.Parent
	while node and node ~= screenGui do
		if node:IsA("GuiObject") and node.AbsoluteSize.X >= 300 and node.AbsoluteSize.X < screenW * 0.9 then
			win = node
		end
		node = node.Parent
	end
	local host: Instance = win or screenGui

	local old = host:FindFirstChild("EclipseConfigEditor")
	if old then
		old:Destroy()
	end

	local Z = 600
	local WHITE = Color3.new(1, 1, 1)
	local TEXT = Color3.fromRGB(225, 225, 235)
	local MUTED = Color3.fromRGB(165, 165, 178)

	local overlay = Instance.new("TextButton")
	overlay.Name = "EclipseConfigEditor"
	overlay.Text = ""
	overlay.AutoButtonColor = false
	overlay.BackgroundColor3 = Color3.new(0, 0, 0)
	overlay.BackgroundTransparency = 1 -- invisível: só serve para fechar ao tocar fora do painel
	overlay.BorderSizePixel = 0
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.ZIndex = Z
	overlay.Parent = host

	-- caixas de texto: valores ainda por gravar (garante que nada se perde ao fechar)
	local commits = {}
	local saveToken = 0
	local function saveSoon()
		saveToken += 1
		local t = saveToken
		task.delay(0.4, function()
			if t == saveToken then
				saveScriptConfigs()
			end
		end)
	end

	local function close()
		if overlay.Parent then
			for _, c in ipairs(commits) do
				pcall(c)
			end
			saveScriptConfigs()
			overlay:Destroy()
		end
	end
	overlay.Activated:Connect(close)

	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.Active = true -- apanha os cliques (não fecha ao clicar dentro)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromOffset(400, 340) -- tamanho do editor (largura, altura) — muda aqui
	panel.Visible = false -- aparece já posicionado (logo abaixo)
	panel.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
	panel.BackgroundTransparency = 0.02
	panel.BorderSizePixel = 0
	panel.ZIndex = Z + 1
	panel.Parent = overlay
	local pCorner = Instance.new("UICorner")
	pCorner.CornerRadius = UDim.new(0, 14)
	pCorner.Parent = panel
	local pStroke = Instance.new("UIStroke")
	pStroke.Color = WHITE
	pStroke.Transparency = 0.9
	pStroke.Parent = panel

	-- posiciona o painel ao centro da área de conteúdo do menu e limita-o para caber lá dentro
	task.spawn(function()
		game:GetService("RunService").RenderStepped:Wait()
		if not overlay.Parent then
			return
		end

		-- escala (UIScale) acumulada entre o ecrã e o editor: converte pixéis em unidades da interface
		local k = 1
		local n: Instance? = overlay
		while n and n ~= game do
			for _, c in ipairs(n:GetChildren()) do
				if c:IsA("UIScale") then
					k *= c.Scale
				end
			end
			n = n.Parent
		end
		if k <= 0 then
			k = 1
		end

		local area: GuiObject = card:FindFirstAncestorOfClass("ScrollingFrame") or card
		local op = overlay.AbsolutePosition
		local cx = area.AbsolutePosition.X + area.AbsoluteSize.X / 2
		local cy = area.AbsolutePosition.Y + area.AbsoluteSize.Y / 2

		local w = math.clamp(area.AbsoluteSize.X / k - 24, 260, 400)
		local h = math.clamp(area.AbsoluteSize.Y / k - 16, 220, 340)
		panel.Size = UDim2.fromOffset(w, h)
		panel.Position = UDim2.fromOffset((cx - op.X) / k, (cy - op.Y) / k)
		panel.Visible = true
	end)

	-- cabeçalho
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.new(0, 16, 0, 0)
	title.Size = UDim2.new(1, -60, 0, 44)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 14
	title.TextColor3 = WHITE
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = "Configuração · " .. scriptName
	title.ZIndex = Z + 2
	title.Parent = panel

	local closeBtn = Instance.new("TextButton")
	closeBtn.AutoButtonColor = false
	closeBtn.BackgroundTransparency = 1
	closeBtn.AnchorPoint = Vector2.new(1, 0)
	closeBtn.Position = UDim2.new(1, -8, 0, 6)
	closeBtn.Size = UDim2.fromOffset(32, 32)
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 22
	closeBtn.TextColor3 = MUTED
	closeBtn.Text = "×"
	closeBtn.ZIndex = Z + 2
	closeBtn.Parent = panel
	closeBtn.Activated:Connect(close)

	-- corpo com scroll
	local body = Instance.new("ScrollingFrame")
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.Position = UDim2.new(0, 0, 0, 44)
	body.Size = UDim2.new(1, 0, 1, -96)
	body.CanvasSize = UDim2.new(0, 0, 0, 0)
	body.AutomaticCanvasSize = Enum.AutomaticSize.Y
	body.ScrollBarThickness = 3
	body.ScrollBarImageColor3 = Color3.fromRGB(120, 120, 130)
	body.ZIndex = Z + 2
	body.Parent = panel
	local bodyList = Instance.new("UIListLayout")
	bodyList.Padding = UDim.new(0, 6)
	bodyList.SortOrder = Enum.SortOrder.LayoutOrder
	bodyList.Parent = body
	local bodyPad = Instance.new("UIPadding")
	bodyPad.PaddingLeft = UDim.new(0, 12)
	bodyPad.PaddingRight = UDim.new(0, 12)
	bodyPad.PaddingBottom = UDim.new(0, 8)
	bodyPad.Parent = body

	-- rodapé
	local function footerButton(text, primary, anchorX)
		local b = Instance.new("TextButton")
		b.AutoButtonColor = false
		b.AnchorPoint = Vector2.new(anchorX, 1)
		b.Position = UDim2.new(anchorX, anchorX == 1 and -12 or 12, 1, -10)
		b.Size = UDim2.fromOffset(120, 30)
		b.BackgroundColor3 = primary and WHITE or Color3.fromRGB(255, 255, 255)
		b.BackgroundTransparency = primary and 0 or 0.9
		b.BorderSizePixel = 0
		b.Font = Enum.Font.GothamBold
		b.TextSize = 12
		b.TextColor3 = primary and Color3.fromRGB(20, 20, 24) or TEXT
		b.Text = text
		b.ZIndex = Z + 2
		b.Parent = panel
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 9)
		c.Parent = b
		return b
	end

	local doneBtn = footerButton("Concluído", true, 1)
	doneBtn.Activated:Connect(function()
		close()
		notify("Configuração", "Guardada.")
	end)
	local resetBtn = footerButton("Repor padrão", false, 0)

	local render -- definido abaixo

	resetBtn.Activated:Connect(function()
		assignDeep(live, specToDefaults(spec))
		saveScriptConfigs()
		render()
		notify("Configuração", "Valores padrão repostos.")
	end)

	-- linhas
	local order = 0
	local function makeRow(labelText)
		order += 1
		local row = Instance.new("Frame")
		row.BackgroundColor3 = WHITE
		row.BackgroundTransparency = 0.94
		row.BorderSizePixel = 0
		row.Size = UDim2.new(1, 0, 0, 36)
		row.LayoutOrder = order
		row.ZIndex = Z + 3
		row.Parent = body
		local rc = Instance.new("UICorner")
		rc.CornerRadius = UDim.new(0, 8)
		rc.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Position = UDim2.new(0, 12, 0, 0)
		lbl.Size = UDim2.new(1, -170, 1, 0)
		lbl.Font = Enum.Font.Gotham
		lbl.TextSize = 13
		lbl.TextColor3 = TEXT
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Text = labelText
		lbl.ZIndex = Z + 4
		lbl.Parent = row
		return row
	end

	local function makeGroupHeader(text)
		order += 1
		local h = Instance.new("TextLabel")
		h.BackgroundTransparency = 1
		h.Size = UDim2.new(1, 0, 0, 26)
		h.Font = Enum.Font.GothamBold
		h.TextSize = 13
		h.TextColor3 = WHITE
		h.TextXAlignment = Enum.TextXAlignment.Left
		h.Text = text
		h.LayoutOrder = order
		h.ZIndex = Z + 3
		h.Parent = body
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 4)
		pad.PaddingTop = UDim.new(0, 8)
		pad.Parent = h
	end

	local function addItems(items, tbl)
		for _, item in ipairs(items) do
			local key, default = item[1], item[2]

			if type(default) == "table" then
				makeGroupHeader(key)
				addItems(default, tbl[key])
			elseif type(default) == "boolean" then
				local row = makeRow(key)
				local track = Instance.new("TextButton")
				track.Text = ""
				track.AutoButtonColor = false
				track.AnchorPoint = Vector2.new(1, 0.5)
				track.Position = UDim2.new(1, -12, 0.5, 0)
				track.Size = UDim2.fromOffset(42, 22)
				track.BorderSizePixel = 0
				track.ZIndex = Z + 4
				track.Parent = row
				local tc = Instance.new("UICorner")
				tc.CornerRadius = UDim.new(1, 0)
				tc.Parent = track
				local knob = Instance.new("Frame")
				knob.AnchorPoint = Vector2.new(0, 0.5)
				knob.Size = UDim2.fromOffset(16, 16)
				knob.BorderSizePixel = 0
				knob.ZIndex = Z + 5
				knob.Parent = track
				local kc = Instance.new("UICorner")
				kc.CornerRadius = UDim.new(1, 0)
				kc.Parent = knob

				local function paint()
					local on = tbl[key] == true
					track.BackgroundColor3 = on and WHITE or Color3.fromRGB(70, 70, 78)
					knob.BackgroundColor3 = on and Color3.fromRGB(26, 26, 30) or Color3.fromRGB(170, 170, 180)
					knob.Position = on and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
				end
				paint()
				track.Activated:Connect(function()
					tbl[key] = not (tbl[key] == true)
					paint()
					saveScriptConfigs()
				end)
			elseif item.options then
				local row = makeRow(key)
				local btn = Instance.new("TextButton")
				btn.AutoButtonColor = false
				btn.AnchorPoint = Vector2.new(1, 0.5)
				btn.Position = UDim2.new(1, -10, 0.5, 0)
				btn.Size = UDim2.fromOffset(110, 26)
				btn.BackgroundColor3 = WHITE
				btn.BackgroundTransparency = 0.9
				btn.BorderSizePixel = 0
				btn.Font = Enum.Font.GothamBold
				btn.TextSize = 12
				btn.TextColor3 = WHITE
				btn.Text = tostring(tbl[key])
				btn.ZIndex = Z + 4
				btn.Parent = row
				local bc = Instance.new("UICorner")
				bc.CornerRadius = UDim.new(0, 8)
				bc.Parent = btn
				btn.Activated:Connect(function()
					local opts = item.options
					local idx = table.find(opts, tbl[key]) or 0
					tbl[key] = opts[(idx % #opts) + 1]
					btn.Text = tostring(tbl[key])
					saveScriptConfigs()
				end)
			else
				local isNumber = type(default) == "number"
				local row = makeRow(key)
				local box = Instance.new("TextBox")
				box.AnchorPoint = Vector2.new(1, 0.5)
				box.Position = UDim2.new(1, -10, 0.5, 0)
				box.Size = UDim2.fromOffset(isNumber and 90 or 150, 26)
				box.BackgroundColor3 = WHITE
				box.BackgroundTransparency = 0.9
				box.BorderSizePixel = 0
				box.Font = Enum.Font.Gotham
				box.TextSize = 12
				box.TextColor3 = WHITE
				box.PlaceholderColor3 = Color3.fromRGB(130, 130, 140)
				box.PlaceholderText = isNumber and tostring(default) or "cola aqui o URL..."
				box.ClearTextOnFocus = false
				box.TextXAlignment = Enum.TextXAlignment.Left
				box.TextTruncate = Enum.TextTruncate.AtEnd
				box.Text = tostring(tbl[key])
				box.ZIndex = Z + 4
				box.Parent = row
				local bc = Instance.new("UICorner")
				bc.CornerRadius = UDim.new(0, 8)
				bc.Parent = box
				local bp = Instance.new("UIPadding")
				bp.PaddingLeft = UDim.new(0, 8)
				bp.PaddingRight = UDim.new(0, 8)
				bp.Parent = box

				-- passa o texto da caixa para a configuração (devolve false se o número for inválido)
				local function commit(): boolean
					if isNumber then
						local n = tonumber(box.Text)
						if not n then
							return false
						end
						tbl[key] = n
					else
						tbl[key] = box.Text
					end
					return true
				end
				table.insert(commits, commit)

				box:GetPropertyChangedSignal("Text"):Connect(function()
					if commit() then
						saveSoon()
					end
				end)

				box.FocusLost:Connect(function()
					if not commit() then
						notify("Valor inválido", key .. " tem de ser um número.")
						box.Text = tostring(tbl[key])
						return
					end
					saveScriptConfigs()
				end)
			end
		end
	end

	render = function()
		table.clear(commits)
		for _, c in ipairs(body:GetChildren()) do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		order = 0
		addItems(spec, live)
	end
	render()
end

-- ==========================================
-- 4. SISTEMA DE EXECUÇÃO DE SCRIPTS
-- ==========================================
local LoadedScripts: { [string]: thread } = {}
local FetchedCache: { [string]: string } = {}

local function executeScript(scriptName: string, url: string): (boolean, string?)
	local existing = LoadedScripts[scriptName]
	if existing and coroutine.status(existing) ~= "dead" then
		return false, "Já rodando"
	end
	LoadedScripts[scriptName] = nil

	local cleanUrl = string.gsub(url, "%s+$", "")

	if not FetchedCache[scriptName] then
		local ok, result = pcall(function()
			return game:HttpGet(cleanUrl, true)
		end)
		if not ok or type(result) ~= "string" or #result < 8 then
			return false, "Falha no download"
		end
		FetchedCache[scriptName] = result
	end

	local source = FetchedCache[scriptName]
	if ScriptConfigSpecs[scriptName] then
		source = applyScriptConfig(scriptName, source)
	end

	local chunk, compileErr = loadstring(source, "=" .. scriptName)
	if not chunk then
		return false, "Compile: " .. tostring(compileErr)
	end

	local co = coroutine.create(chunk)
	local ok, runErr = coroutine.resume(co)
	if not ok then
		return false, "Runtime: " .. tostring(runErr)
	end

	LoadedScripts[scriptName] = co
	return true, nil
end

-- ==========================================
-- 5. LOG (console apenas)
-- ==========================================
local function log(msg: string)
	print(("[Eclipse %s] %s"):format(os.date("%H:%M:%S"), msg))
end

-- ==========================================
-- OPÇÕES GERAIS (guardadas em ficheiro; podem ser forçadas no código com getgenv())
--   getgenv().CloseOnExecute = true/false  -> fechar o loader ao executar um script
-- ==========================================
local SettingsFile = "EclipseHub_Settings.json"
local settingsData = { closeOnExecute = false }

if isfile and isfile(SettingsFile) then
	local ok, content = pcall(readfile, SettingsFile)
	if ok and content then
		local parsedOk, parsedData = pcall(function()
			return HttpService:JSONDecode(content)
		end)
		if parsedOk and type(parsedData) == "table" then
			settingsData.closeOnExecute = parsedData.closeOnExecute == true
		end
	end
end

local function saveSettings()
	if writefile then
		pcall(function()
			writefile(SettingsFile, HttpService:JSONEncode(settingsData))
		end)
	end
end

-- o valor definido no código (se existir) tem prioridade, tal como o AutoExecute
if getgenv().CloseOnExecute ~= nil then
	settingsData.closeOnExecute = getgenv().CloseOnExecute and true or false
end

-- definido na secção 8 (precisa do Window já criado)
local closeLoaderFn: () -> () = function() end

-- chamar depois de um script executar com sucesso
local function afterExecuteSuccess()
	if settingsData.closeOnExecute then
		task.delay(0.15, function()
			closeLoaderFn()
		end)
	end
end

-- ==========================================
-- 6. SISTEMA DE FAVORITOS (1ª ABA)
--    Favoritar: estrela ★ no canto superior direito de cada script, na aba do jogo.
--    Gerir: aba Favoritos (botões Executar / Remover).
-- ==========================================
local FavsFile = "EclipseHub_Favs.json"
local favoritesData = {}

if isfile and isfile(FavsFile) then
	local ok, content = pcall(readfile, FavsFile)
	if ok and content then
		local parsedOk, parsedData = pcall(function()
			return HttpService:JSONDecode(content)
		end)
		if parsedOk and type(parsedData) == "table" then
			favoritesData = parsedData
		end
	end
end

local function saveFavorites()
	if writefile then
		pcall(function()
			writefile(FavsFile, HttpService:JSONEncode(favoritesData))
		end)
	end
end

local function getFavKey(gameName, scriptName)
	return gameName .. "|" .. scriptName
end

local FavTab = Window:Tab({ Title = "Favoritos", Icon = "star" })
FavTab:Paragraph({
	Title = "Como adicionar favoritos",
	Desc = "Na aba de um jogo, clica na estrela ★ no canto superior direito do script. Fica amarela e o script aparece aqui.",
})

local FavStarRefresh = {} -- fKey -> função que repinta a estrela desse script (ver secção 9B)
local favElements = {} -- cartões da lista de favoritos (sempre visíveis, sem secção recolhível)
local refreshFavoritesUI: () -> () = function() end
local compactButtonsFn: () -> () = function() end -- botões compactos no PC (definido na secção 8)

-- Idempotente: define o estado pedido; se já for esse, não faz nada.
local function setFavorite(gameName, scriptName, url, state)
	local fKey = getFavKey(gameName, scriptName)
	local isFav = favoritesData[fKey] ~= nil
	if state == isFav then
		return
	end

	if state then
		favoritesData[fKey] = { game = gameName, name = scriptName, url = url }
		notify("Adicionado aos favoritos", scriptName, "star")
	else
		favoritesData[fKey] = nil
		notify("Removido dos favoritos", scriptName, "trash-2")
	end
	saveFavorites()
	local repaint = FavStarRefresh[fKey]
	if repaint then
		repaint()
	end
	refreshFavoritesUI()
end

refreshFavoritesUI = function()
	for _, el in ipairs(favElements) do
		pcall(function()
			el:Destroy()
		end)
	end
	favElements = {}

	local function addFav(cfg)
		table.insert(favElements, FavTab:Paragraph(cfg))
		task.delay(0.3, function()
			compactButtonsFn()
		end)
	end

	local keys = {}
	for k in pairs(favoritesData) do
		table.insert(keys, k)
	end
	table.sort(keys)

	addFav({
		Title = "Meus Favoritos",
		Desc = (#keys == 0) and "Ainda não tens favoritos." or (#keys .. ((#keys == 1) and " script" or " scripts")),
	})

	if #keys == 0 then
		addFav({
			Title = "Vazio",
			Desc = "Clica na estrela de um script, na aba do jogo.",
		})
		return
	end

	for _, k in ipairs(keys) do
		local fdata = favoritesData[k]
		addFav({
			Title = fdata.name,
			Desc = fdata.game,
			Buttons = {
				{
					Title = "Executar",
					Icon = "play",
					Callback = function()
						task.spawn(function()
							local ok, err = executeScript(fdata.name, fdata.url)
							log(ok and ("FAV OK: " .. fdata.name) or ("FAV ERRO: " .. tostring(err)))
							if ok then
								afterExecuteSuccess()
							end
						end)
					end,
				},
				{
					Title = "Remover",
					Icon = "trash-2",
					Variant = "Secondary",
					Callback = function()
						setFavorite(fdata.game, fdata.name, fdata.url, false)
					end,
				},
			},
		})
	end
end

refreshFavoritesUI()

-- ==========================================
-- 7. CONFIGURAÇÕES + AUTO EXECUTE (2ª ABA)
-- ==========================================
local AutoExecFile = "EclipseHub_AutoExec.json"
local autoExecData = { enabled = false, game = "None", script = "None", url = "None", placeId = 0 }

if isfile and isfile(AutoExecFile) then
	local ok, content = pcall(readfile, AutoExecFile)
	if ok and content then
		local parsedOk, parsedData = pcall(function()
			return HttpService:JSONDecode(content)
		end)
		if parsedOk and type(parsedData) == "table" then
			autoExecData = parsedData
		end
	end
end

local function saveAutoExec()
	if writefile then
		pcall(function()
			writefile(AutoExecFile, HttpService:JSONEncode(autoExecData))
		end)
	end
end

local SettingsTab = Window:Tab({ Title = "Configurações", Icon = "settings" })
local AutoExecSection = SettingsTab:Section({ Title = "Auto Execute" })

local autoStatus = AutoExecSection:Paragraph({
	Title = "Estado: Desativado",
	Desc = "Nenhum script escolhido. Na aba de um jogo, toca em \"Auto Execute\" no script que queres.",
})

local autoToggle = nil
local autoReady = false -- ignora callbacks automáticos durante a criação da UI
task.delay(0.5, function()
	autoReady = true
end)

-- marca (no cartão de cada script) qual é o do Auto Execute; é definido na secção 9
local refreshAutoMarks: () -> () = function() end
local refreshAutoIconsFn: () -> () = function() end -- só atualiza os ícones (definido na secção 9)

local function refreshAutoStatus()
	local hasScript = autoExecData.script ~= "None"
	local on = autoExecData.enabled and hasScript
	pcall(function()
		autoStatus:SetTitle(on and "Estado: Ativo" or "Estado: Desativado")
		if hasScript then
			autoStatus:SetDesc(tostring(autoExecData.script) .. "  ·  " .. tostring(autoExecData.game))
		else
			autoStatus:SetDesc("Nenhum script escolhido. Na aba de um jogo, toca em \"Auto Execute\" no script que queres.")
		end
	end)
	pcall(refreshAutoMarks)
end

local function setToggleVisual(state: boolean)
	if autoToggle then
		pcall(function()
			autoToggle:Set(state)
		end)
	end
end

local function clearAutoExec()
	autoExecData.enabled = false
	autoExecData.game = "None"
	autoExecData.script = "None"
	autoExecData.url = "None"
	autoExecData.placeId = 0
	saveAutoExec()
	refreshAutoStatus()
	setToggleVisual(false)
end

-- escolhe o script do Auto Execute (o jogo é o PlaceId onde estás agora)
local function selectAutoExec(gameName: string, scriptName: string, url: string)
	autoExecData.enabled = true
	autoExecData.game = gameName
	autoExecData.script = scriptName
	autoExecData.url = url
	autoExecData.placeId = game.PlaceId
	saveAutoExec()
	refreshAutoStatus()
	setToggleVisual(true)
end

autoToggle = AutoExecSection:Toggle({
	Title = "Ativar Auto Execute",
	Desc = "Injeta o script escolhido automaticamente neste jogo.",
	Value = (autoExecData.enabled and autoExecData.script ~= "None") and true or false,
	Callback = function(state)
		if not autoReady then
			return
		end
		if state and autoExecData.script == "None" then
			notify("Auto Execute", "Escolhe um script na aba de um jogo.")
			if autoToggle then
				pcall(function()
					autoToggle:Set(false)
				end)
			end
			return
		end
		autoExecData.enabled = state
		saveAutoExec()
		refreshAutoStatus()
	end,
})

AutoExecSection:Button({
	Title = "Limpar seleção",
	Desc = "Remove o script escolhido do Auto Execute.",
	Icon = "trash-2",
	Callback = function()
		if autoExecData.script == "None" then
			notify("Auto Execute", "Não há nenhum script escolhido.")
			return
		end
		clearAutoExec()
		notify("Auto Execute", "Seleção removida.", "trash-2")
	end,
})

refreshAutoStatus()

-- Execução: o que acontece quando executas um script
local ExecSection = SettingsTab:Section({ Title = "Execução" })
local settingsReady = false
task.delay(0.5, function()
	settingsReady = true
end)

ExecSection:Toggle({
	Title = "Fechar o loader ao executar",
	Desc = "Depois de executares um script, o menu fecha sozinho.",
	Value = settingsData.closeOnExecute,
	Callback = function(state)
		if not settingsReady then
			return
		end
		settingsData.closeOnExecute = state and true or false
		saveSettings()
	end,
})

-- ==========================================
-- 8. SISTEMA DE KEYBIND (dentro de Configurações)
-- ==========================================
local KeybindFile = "EclipseHub_Keybind.json"
local currentToggleKey: Enum.KeyCode = Enum.KeyCode.Insert
local isLoaderOpen: boolean = true
local captureActive: boolean = false

if isfile and isfile(KeybindFile) then
	local ok, content = pcall(readfile, KeybindFile)
	if ok and content then
		local parsedOk, parsedData = pcall(function()
			return HttpService:JSONDecode(content)
		end)
		if parsedOk and type(parsedData) == "table" and type(parsedData.key) == "string" then
			local kc = Enum.KeyCode[parsedData.key]
			if kc then
				currentToggleKey = kc
			end
		end
	end
end

local function saveKeybind()
	if writefile then
		pcall(function()
			writefile(KeybindFile, HttpService:JSONEncode({ key = currentToggleKey.Name }))
		end)
	end
end

local function getLoaderGui(): ScreenGui?
	local containers = {}
	pcall(function()
		table.insert(containers, game:GetService("CoreGui"))
	end)
	if gethui then
		pcall(function()
			local hui = gethui()
			if hui then
				table.insert(containers, hui)
			end
		end)
	end

	for _, parentObj in ipairs(containers) do
		for _, v in ipairs(parentObj:GetChildren()) do
			if v:IsA("ScreenGui") and (v.Name == "WindUI" or v.Name:find("WindUI") or v.Name:find("Eclipse")) then
				return v
			end
		end
	end
	return nil
end

local function setLoaderVisible(visible: boolean)
	isLoaderOpen = visible
	local done = false

	pcall(function()
		if visible then
			if Window.Open then
				Window:Open()
				done = true
			end
		else
			if Window.Close then
				Window:Close()
				done = true
			end
		end
	end)

	if not done then
		local gui = getLoaderGui()
		if gui then
			gui.Enabled = visible
		end
	end
end

local function toggleLoader()
	setLoaderVisible(not isLoaderOpen)
end

closeLoaderFn = function()
	setLoaderVisible(false)
end

local KeybindSection = SettingsTab:Section({ Title = "Interface" })

local captureBtn = nil

local function refreshKeyUI()
	if captureBtn then
		pcall(function()
			captureBtn:SetTitle("Tecla do menu: " .. currentToggleKey.Name)
		end)
	end
end

captureBtn = KeybindSection:Button({
	Title = "Tecla do menu: " .. currentToggleKey.Name,
	Desc = "Clica aqui e pressiona a nova tecla. Abre e fecha o menu em qualquer momento.",
	Icon = "keyboard",
	Callback = function()
		captureActive = true
		if captureBtn then
			pcall(function()
				captureBtn:SetTitle("Pressiona uma tecla...")
			end)
		end
		notify("Eclipse", "Pressiona a tecla desejada para abrir/fechar o menu.")
	end,
})

KeybindSection:Button({
	Title = "Repor tecla padrão (Insert)",
	Desc = "Volta à tecla original do menu.",
	Icon = "rotate-ccw",
	Callback = function()
		captureActive = false
		currentToggleKey = Enum.KeyCode.Insert
		saveKeybind()
		refreshKeyUI()
		notify("Eclipse", "Tecla do menu: Insert")
	end,
})

UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
	if input.KeyCode == Enum.KeyCode.Unknown then
		return
	end

	if captureActive then
		if processed then
			return
		end
		captureActive = false
		currentToggleKey = input.KeyCode
		saveKeybind()
		refreshKeyUI()
		notify("Eclipse", "Tecla do loader alterada para: " .. input.KeyCode.Name)
		return
	end

	-- Não alterna o menu enquanto estiveres a escrever numa caixa de texto (ex.: pesquisa)
	if input.KeyCode == currentToggleKey and not UserInputService:GetFocusedTextBox() then
		toggleLoader()
	end
end)

setLoaderVisible(true)

task.spawn(function()
	task.wait(0.2)
	local gui = getLoaderGui()
	if gui then
		for _, v in ipairs(gui:GetDescendants()) do
			if v:IsA("TextButton") and (v.Name == "Close" or v.Name:find("Close")) then
				v.Visible = false
			end
		end
	end
end)

-- Cartão do utilizador (em baixo na sidebar): linha de cima = nome de exibição,
-- linha de baixo = @username. Garante o "@" na linha de baixo.
task.spawn(function()
	local wanted = "@" .. player.Name
	for _, delaySec in ipairs({ 0.6, 1.5, 3 }) do
		task.wait(delaySec)
		local gui = getLoaderGui()
		if gui then
			local candidates = {}
			local alreadyOk = false
			for _, d in ipairs(gui:GetDescendants()) do
				if d:IsA("TextLabel") then
					if d.Text == wanted then
						alreadyOk = true
					elseif d.Text == player.Name then
						table.insert(candidates, d)
					end
				end
			end
			if alreadyOk then
				return
			end
			-- a linha de baixo é a que está mais abaixo no ecrã
			local lowest: TextLabel? = nil
			for _, l in ipairs(candidates) do
				if not lowest or l.AbsolutePosition.Y > lowest.AbsolutePosition.Y then
					lowest = l
				end
			end
			if lowest then
				lowest.Text = wanted
				return
			end
		end
	end
end)

-- Barra de título: fica só  -  e  X  (remove o □ de ecrã inteiro).
-- Seguro: só esconde o □ se houver exatamente 3 botões visíveis e, no fim,
-- confirma que ficaram 2; se não ficarem, desfaz tudo e mostra os botões todos.
task.spawn(function()
	task.wait(0.9)
	local gui = getLoaderGui()
	if not gui then
		return
	end

	local titleLabel: TextLabel? = nil
	for _, d in ipairs(gui:GetDescendants()) do
		if d:IsA("TextLabel") and d.Text == "Eclipse Hub" then
			titleLabel = d
			break
		end
	end
	if not titleLabel then
		return
	end

	local screen = gui.AbsoluteSize
	local ty = titleLabel.AbsolutePosition.Y + titleLabel.AbsoluteSize.Y / 2
	local tx = titleLabel.AbsolutePosition.X
	local maxSide = screen.X * 0.06
	local rowTol = screen.Y * 0.05

	-- visível de verdade = o próprio e todos os pais visíveis
	local function shown(o: Instance): boolean
		local n: Instance? = o
		while n and n ~= gui do
			if n:IsA("GuiObject") and not n.Visible then
				return false
			end
			n = n.Parent
		end
		return true
	end

	local function hasImage(o: Instance): boolean
		if o:IsA("ImageLabel") or o:IsA("ImageButton") then
			return true
		end
		for _, c in ipairs(o:GetDescendants()) do
			if c:IsA("ImageLabel") or c:IsA("ImageButton") then
				return true
			end
		end
		return false
	end

	-- botões pequenos e quadrados na linha do título, à direita dele
	local function collect(includeHidden: boolean)
		local found = {}
		for _, d in ipairs(gui:GetDescendants()) do
			if d:IsA("GuiObject") and (includeHidden or shown(d)) then
				local sz, pos = d.AbsoluteSize, d.AbsolutePosition
				local cy = pos.Y + sz.Y / 2
				local ratio = (sz.Y > 0) and (sz.X / sz.Y) or 0
				if
					sz.X >= 8
					and sz.X <= maxSide
					and sz.Y <= maxSide
					and ratio > 0.7
					and ratio < 1.4
					and math.abs(cy - ty) < rowTol
					and pos.X > tx + 40
					and hasImage(d)
				then
					table.insert(found, d)
				end
			end
		end
		-- só os mais "de fora" (ignora ícones dentro de outros botões)
		local outer = {}
		for _, d in ipairs(found) do
			local nested = false
			for _, o in ipairs(found) do
				if o ~= d and d:IsDescendantOf(o) then
					nested = true
					break
				end
			end
			if not nested then
				table.insert(outer, d)
			end
		end
		table.sort(outer, function(a, b)
			return a.AbsolutePosition.X < b.AbsolutePosition.X
		end)
		return outer
	end

	local hiddenByUs = {}
	local before = collect(false)
	print("[Eclipse] botões visíveis na barra de título: " .. #before)

	if #before == 3 then
		local fullscreenBtn = before[2] -- o do meio: □
		local minimizeBtn = before[1] -- o da esquerda: -
		local fullscreenPos = fullscreenBtn.Position
		fullscreenBtn.Visible = false
		table.insert(hiddenByUs, fullscreenBtn)

		-- se a barra não usar layout automático, o "-" ocupa o lugar do □
		local parent = minimizeBtn.Parent
		if parent and parent == fullscreenBtn.Parent and not parent:FindFirstChildOfClass("UIListLayout") then
			minimizeBtn.Position = fullscreenPos
		end
	end

	-- verificação final: têm de ficar pelo menos 2 botões (- e X)
	task.wait(0.4)
	local after = collect(false)
	if #after < 2 then
		warn("[Eclipse] Só ficaram " .. #after .. " botões na barra de título; a repor os botões.")
		for _, o in ipairs(hiddenByUs) do
			o.Visible = true
		end
		for _, o in ipairs(collect(true)) do
			o.Visible = true
		end
	end
end)

-- Reserva: se o EditOpenButton não existir nesta versão, repinta o degradê colorido do contorno
task.spawn(function()
	for _, delaySec in ipairs({ 1, 2.5, 5 }) do
		task.wait(delaySec)
		local gui = getLoaderGui()
		if gui then
			for _, d in ipairs(gui:GetDescendants()) do
				if d:IsA("UIGradient") and d.Parent and d.Parent:IsA("UIStroke") then
					local colorful = false
					for _, kp in ipairs(d.Color.Keypoints) do
						local _, sat = kp.Value:ToHSV()
						if sat > 0.35 then
							colorful = true
							break
						end
					end
					if colorful then
						d.Color = OPEN_BTN_COLOR
					end
				end
			end
		end
	end
end)

-- Botões dos cartões mais pequenos e lado a lado.
-- PC: [Auto Execute 25%] [Executar 75%]   |   Favoritos: [Remover 25%] [Executar 75%]
-- Telemóvel: igual, mas o botão da esquerda (20%) mostra só o ícone, sem texto.
local function compactButtons()
	local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local gui = getLoaderGui()
	if not gui then
		return
	end

	local BTN_H = 28 -- altura dos botões (pixels) — muda aqui
	-- largura do botão da esquerda (Auto Execute / Remover); o Executar fica com o resto
	-- PC: 25% com texto  |  telemóvel: 20% só com o ícone
	local SIDE_PCT = isMobile and 0.2 or 0.25
	local GAP = 6

	local function depthOf(inst: Instance): number
		local n, node = 0, inst.Parent
		while node do
			n += 1
			node = node.Parent
		end
		return n
	end

	local function commonAncestor(a: Instance, b: Instance): Instance?
		local node: Instance? = a
		while node do
			if b:IsDescendantOf(node) then
				return node
			end
			node = node.Parent
		end
		return nil
	end

	local function childOf(container: Instance, inst: Instance): GuiObject?
		local node: Instance? = inst
		while node and node.Parent ~= container do
			node = node.Parent
		end
		if node and node:IsA("GuiObject") then
			return node
		end
		return nil
	end

	local runLabels, otherLabels = {}, {}
	for _, d in ipairs(gui:GetDescendants()) do
		if d:IsA("TextLabel") then
			if d.Text == "Executar" then
				table.insert(runLabels, d)
			elseif d.Text == "Auto Execute" or d.Text == "Remover" then
				table.insert(otherLabels, d)
			end
		end
	end

	for _, e in ipairs(runLabels) do
		-- o par certo é o que partilha o contentor mais "fundo" (o mesmo cartão)
		local bestCa: Instance? = nil
		local bestO: TextLabel? = nil
		local bestDepth = -1
		for _, o in ipairs(otherLabels) do
			local ca = commonAncestor(e, o)
			if ca then
				local dp = depthOf(ca)
				if dp > bestDepth then
					bestDepth, bestCa, bestO = dp, ca, o
				end
			end
		end

		if bestCa and bestO and not bestCa:GetAttribute("EclipseCompact") then
			local b1 = childOf(bestCa, e)
			local b2 = childOf(bestCa, bestO)
			local count = 0
			for _, c in ipairs(bestCa:GetChildren()) do
				if c:IsA("GuiObject") then
					count += 1
				end
			end
			local lay = bestCa:FindFirstChildOfClass("UIListLayout")

			-- só mexe se o contentor tiver exatamente estes 2 botões (não estraga o resto do cartão)
			if b1 and b2 and b1 ~= b2 and count == 2 and lay then
				lay.FillDirection = Enum.FillDirection.Horizontal
				lay.SortOrder = Enum.SortOrder.LayoutOrder
				lay.Padding = UDim.new(0, GAP)

				-- esquerda: Auto Execute / Remover (25%)   |   direita: Executar (75%)
				b2.LayoutOrder = 1
				b1.LayoutOrder = 2
				if bestO.Text == "Auto Execute" then
					b2:SetAttribute("EclipseAutoBtn", true) -- para achar o ícone do raio mesmo com o texto escondido
				end
				b2.AutomaticSize = Enum.AutomaticSize.None
				b1.AutomaticSize = Enum.AutomaticSize.None
				b2.Size = UDim2.new(SIDE_PCT, -GAP / 2, 0, BTN_H)
				b1.Size = UDim2.new(1 - SIDE_PCT, -GAP / 2, 0, BTN_H)

				local sideLabel = bestO :: TextLabel
				if isMobile then
					-- telemóvel: só o ícone (sem texto)
					sideLabel.Visible = false
				elseif sideLabel.Text == "Auto Execute" then
					-- PC: se "Auto Execute" não couber nos 25%, encurta para "Auto"
					task.spawn(function()
						task.wait(0.2)
						if sideLabel.Parent and sideLabel.TextBounds.X > b2.AbsoluteSize.X - 46 then
							sideLabel.Text = "Auto"
						end
					end)
				end
				local ca = bestCa :: GuiObject
				if ca:IsA("GuiObject") and ca.AutomaticSize == Enum.AutomaticSize.None then
					ca.Size = UDim2.new(ca.Size.X.Scale, ca.Size.X.Offset, 0, BTN_H)
				end
				bestCa:SetAttribute("EclipseCompact", true)
			end
		end
	end
end

compactButtonsFn = compactButtons
task.spawn(function()
	for _, delaySec in ipairs({ 1.5, 2, 4 }) do
		task.wait(delaySec)
		pcall(compactButtons)
		pcall(refreshAutoMarks)
	end
	-- verificação leve: aplica o ícone também nas abas que só ficaram visíveis depois
	while getLoaderGui() do
		task.wait(1.5)
		pcall(refreshAutoIconsFn)
	end
end)

-- ==========================================
-- BARRA SEPARADORA (Configurações -> Jogos)
-- ==========================================
Window:Divider()

-- ==========================================
-- 9. ABAS DOS JOGOS
--    Cada script é um cartão (Paragraph) com título, nome do jogo e botão Executar,
--    igual ao da aba Favoritos (sem o botão Remover).
-- ==========================================
local GameTabs = {}

-- cartões dos scripts (para mostrar "Auto Execute ativo" e o estado "rodando")
local ScriptCards = {}

local function cardDesc(entry): string
	local parts = { entry.game }
	if autoExecData.script == entry.name and autoExecData.game == entry.game then
		table.insert(parts, autoExecData.enabled and "Auto Execute ativo" or "Auto Execute pausado")
	end
	if entry.status ~= "" then
		table.insert(parts, entry.status)
	end
	return table.concat(parts, "  ·  ")
end

-- Ícone do raio do botão "Auto Execute": ligado = branco, mais forte e "preenchido"; desligado = como estava.
-- (os ícones do WindUI são só contorno, por isso o preenchimento é feito sobrepondo cópias do ícone)
local CardInstances = {} -- fKey -> cartão (GuiObject), preenchido na secção 9B
local AutoIconCache = {}

-- Procura o ícone do botão: a imagem pequena que está na MESMA linha do texto "Auto Execute"/"Auto"
-- e mais perto dele (assim não confunde com o ícone do botão Executar).
local function findAutoIcon(card: Instance): (ImageLabel?, TextLabel?)
	-- tamanho máximo do ícone: no telemóvel a interface vem ampliada, por isso o limite acompanha o ecrã
	local screenGui = card:FindFirstAncestorOfClass("ScreenGui")
	local screenW = screenGui and screenGui.AbsoluteSize.X or 1000
	local maxIcon = math.max(40, screenW * 0.04)

	-- 1) botão marcado pelo layout compacto (funciona mesmo com o texto escondido no telemóvel)
	for _, d in ipairs(card:GetDescendants()) do
		if d:GetAttribute("EclipseAutoBtn") then
			for _, c in ipairs(d:GetDescendants()) do
				if c:IsA("ImageLabel") and c.Name ~= "AutoFill" then
					local sz = c.AbsoluteSize
					if sz.X >= 8 and sz.X <= maxIcon and sz.Y >= 8 and sz.Y <= maxIcon then
						return c, nil
					end
				end
			end
		end
	end

	-- 2) senão: pela posição, junto ao texto "Auto Execute"/"Auto"
	local label: TextLabel? = nil
	for _, d in ipairs(card:GetDescendants()) do
		if d:IsA("TextLabel") and (d.Text == "Auto Execute" or d.Text == "Auto") then
			label = d
			break
		end
	end
	if not label then
		return nil, nil
	end

	local lcx = label.AbsolutePosition.X + label.AbsoluteSize.X / 2
	local lcy = label.AbsolutePosition.Y + label.AbsoluteSize.Y / 2

	local best: ImageLabel? = nil
	local bestDx = math.huge
	for _, c in ipairs(card:GetDescendants()) do
		if c:IsA("ImageLabel") and c.Name ~= "AutoFill" and c.Visible then
			local sz = c.AbsoluteSize
			if sz.X >= 8 and sz.X <= maxIcon and sz.Y >= 8 and sz.Y <= maxIcon then
				local cx = c.AbsolutePosition.X + sz.X / 2
				local cy = c.AbsolutePosition.Y + sz.Y / 2
				if math.abs(cy - lcy) < math.max(label.AbsoluteSize.Y, sz.Y) * 0.8 then
					local dx = math.abs(cx - lcx)
					if dx < bestDx then
						best, bestDx = c, dx
					end
				end
			end
		end
	end
	return best, label
end

local function applyAutoIcon(key: string, active: boolean)
	local card = CardInstances[key]
	if not card or not card.Parent then
		return
	end

	local icon = AutoIconCache[key]
	local label: TextLabel? = nil
	if not icon or not icon.Parent then
		icon, label = findAutoIcon(card)
		if icon then
			AutoIconCache[key] = icon
		end
	end

	if icon then
		if icon:GetAttribute("EclipseActive") == active then
			return -- já está no estado certo
		end
		icon:SetAttribute("EclipseActive", active)

		-- guarda o aspeto "desligado" original (1ª vez)
		if icon:GetAttribute("EclipseOffColor") == nil then
			icon:SetAttribute("EclipseOffColor", icon.ImageColor3)
			icon:SetAttribute("EclipseOffTransp", icon.ImageTransparency)
		end

		for _, c in ipairs(icon:GetChildren()) do
			if c.Name == "AutoFill" then
				c:Destroy()
			end
		end

		if not active then
			icon.ImageColor3 = icon:GetAttribute("EclipseOffColor")
			icon.ImageTransparency = icon:GetAttribute("EclipseOffTransp")
			return
		end

		local white = Color3.new(1, 1, 1)
		icon.ImageColor3 = white
		icon.ImageTransparency = 0

		local size = icon.AbsoluteSize.X
		if size < 8 then
			size = 18
		end
		-- 4 anéis x 16 direções: cobre também o centro dos dois "triângulos" do raio (que ficavam vazios)
		for _, ring in ipairs({ 0.04, 0.08, 0.115, 0.14 }) do
			local r = size * ring
			for i = 0, 15 do
				local ang = i * math.pi / 8
				local c = Instance.new("ImageLabel")
				c.Name = "AutoFill"
				c.BackgroundTransparency = 1
				c.Image = icon.Image
				c.ImageRectOffset = icon.ImageRectOffset
				c.ImageRectSize = icon.ImageRectSize
				c.ImageColor3 = white
				c.Size = UDim2.fromScale(1, 1)
				c.Position = UDim2.fromOffset(math.cos(ang) * r, math.sin(ang) * r)
				c.ZIndex = icon.ZIndex
				c.Parent = icon
			end
		end
	elseif label then
		-- reserva: se não achar o ícone, pelo menos o texto fica branco quando ligado
		if label:GetAttribute("EclipseOffColor") == nil then
			label:SetAttribute("EclipseOffColor", label.TextColor3)
		end
		label.TextColor3 = active and Color3.new(1, 1, 1) or label:GetAttribute("EclipseOffColor")
	end
end

refreshAutoIconsFn = function()
	for key, e in pairs(ScriptCards) do
		local active = autoExecData.enabled and autoExecData.script == e.name and autoExecData.game == e.game
		pcall(applyAutoIcon, key, active and true or false)
	end
end

refreshAutoMarks = function()
	for _, e in pairs(ScriptCards) do
		if e.card then
			pcall(function()
				e.card:SetDesc(cardDesc(e))
			end)
		end
	end
	refreshAutoIconsFn()
end

for _, gameName in ipairs(Games) do
	local Tab = Window:Tab({ Title = gameName, Icon = "gamepad-2" })
	GameTabs[gameName] = Tab

	Tab:Paragraph({ Title = gameName .. " :: Scripts", Desc = "Selecione um script abaixo para injetar no jogo." })

	local scriptsForGame = GameScripts[gameName]

	if scriptsForGame and #scriptsForGame > 0 then
		for _, scriptInfo in ipairs(scriptsForGame) do
			local entry = { game = gameName, name = scriptInfo.name, status = "", card = nil }
			ScriptCards[gameName .. "|" .. scriptInfo.name] = entry

			entry.card = Tab:Paragraph({
				Title = scriptInfo.name,
				Desc = cardDesc(entry),
				Buttons = {
					{
						Title = "Executar",
						Icon = "play",
						Callback = function()
							task.spawn(function()
								local ok, err = executeScript(scriptInfo.name, scriptInfo.url)
								log(ok and ("OK: " .. scriptInfo.name) or ("ERRO: " .. tostring(err)))
								entry.status = ok and "● rodando" or ("○ " .. tostring(err))
								if ok then
									afterExecuteSuccess()
								end
								pcall(function()
									entry.card:SetDesc(cardDesc(entry))
								end)
							end)
						end,
					},
					{
						Title = "Auto Execute",
						Icon = "zap",
						Variant = "Secondary",
						Callback = function()
							local selected = autoExecData.script == scriptInfo.name and autoExecData.game == gameName
							if selected then
								clearAutoExec()
								notify("Auto Execute desativado", scriptInfo.name, "trash-2")
							else
								selectAutoExec(gameName, scriptInfo.name, scriptInfo.url)
								notify("Auto Execute ativado", scriptInfo.name)
							end
						end,
					},
				},
			})
		end
	else
		Tab:Paragraph({ Title = "Nenhum script", Desc = "Os scripts para " .. gameName .. " serão injetados aqui." })
	end
end

-- ==========================================
-- 9B. ESTRELAS DE FAVORITO (★ no canto superior direito de cada script, nas abas dos jogos)
--
-- Cada estrela é filha do PRÓPRIO cartão do script (dentro de um Frame
-- transparente sem layout), por isso o Roblox move-a, recorta-a e esconde-a
-- junto com o cartão: zero atraso ao arrastar o menu, sem polling.
-- Só se o cartão tiver um UIListLayout/UIGrid direto (a estrela entraria no
-- layout) é que se usa o modo "flutuante": um Frame por cima da janela, dentro
-- do mesmo ScreenGui, que segue o cartão a cada frame.
-- ==========================================
task.spawn(function()
	task.wait(0.8) -- deixa o WindUI acabar de montar as abas

	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")

	local STAR_OFF = Color3.fromRGB(150, 150, 160)
	local STAR_ON = Color3.fromRGB(255, 200, 40)

	-- ScreenGui do WindUI
	local found: ScreenGui? = nil
	local okM, settingsMain = pcall(function()
		return SettingsTab.UIElements.Main
	end)
	if okM and typeof(settingsMain) == "Instance" then
		found = settingsMain:FindFirstAncestorOfClass("ScreenGui")
	end
	if not found then
		found = getLoaderGui()
	end
	if not found then
		warn("[Eclipse Stars] ScreenGui do WindUI não encontrado.")
		return
	end
	local windGui: ScreenGui = found

	-- Índice de todos os TextLabels da GUI por texto
	local labelsByText: { [string]: { TextLabel } } = {}
	for _, d in ipairs(windGui:GetDescendants()) do
		if d:IsA("TextLabel") and d.Text ~= "" then
			local bucket = labelsByText[d.Text]
			if not bucket then
				bucket = {}
				labelsByText[d.Text] = bucket
			end
			table.insert(bucket, d)
		end
	end

	local function commonAncestor(a: Instance, b: Instance): Instance?
		local node: Instance? = a
		while node do
			if b:IsDescendantOf(node) then
				return node
			end
			node = node.Parent
		end
		return nil
	end

	local function depthOf(inst: Instance): number
		local n = 0
		local node = inst.Parent
		while node do
			n += 1
			node = node.Parent
		end
		return n
	end

	local function childOf(container: Instance, inst: Instance): GuiObject?
		local node: Instance? = inst
		while node and node.Parent ~= container do
			node = node.Parent
		end
		if node and node:IsA("GuiObject") then
			return node
		end
		return nil
	end

	-- Encontra o cartão de cada script (o mais "dentro" da aba do próprio jogo)
	local entries = {}
	local usedCards: { [Instance]: boolean } = {}

	for _, gName in ipairs(Games) do
		local headers = labelsByText[gName .. " :: Scripts"]
		local header = headers and headers[1]
		local scripts = GameScripts[gName]

		if scripts then
			for _, info in ipairs(scripts) do
				local bestCard: GuiObject? = nil
				local bestDepth = -1

				if header then
					for _, cand in ipairs(labelsByText[info.name] or {}) do
						local lst = commonAncestor(header, cand)
						if lst and cand ~= header then
							local card = childOf(lst, cand)
							local headerCard = childOf(lst, header)
							if card and card ~= headerCard and not usedCards[card] then
								local dep = depthOf(lst)
								if dep > bestDepth then
									bestDepth = dep
									bestCard = card
								end
							end
						end
					end
				end

				if bestCard then
					usedCards[bestCard] = true
					CardInstances[getFavKey(gName, info.name)] = bestCard
					table.insert(entries, { game = gName, name = info.name, url = info.url, card = bestCard })
				else
					-- Plano B: botão normal no fim da aba, para nunca ficares sem poder favoritar
					warn("[Eclipse Stars] Cartão não encontrado para: " .. info.name .. " (" .. gName .. ")")
					local fKey = getFavKey(gName, info.name)
					GameTabs[gName]:Button({
						Title = "Favorito: " .. info.name,
						Icon = "star",
						Callback = function()
							setFavorite(gName, info.name, info.url, favoritesData[fKey] == nil)
						end,
					})
				end
			end
		end
	end

	if #entries == 0 then
		return
	end

	-- Geometria da estrela: canto superior direito do cartão, alinhada com o título.
	-- Ajusta os 3 valores se precisares: tamanho (0.058), distância à direita (0.022), altura (0.036) — em fração da largura do cartão.
	local function starGeom(cp: Vector2, cs: Vector2): (number, number, number)
		-- medidas pela LARGURA do cartão (a altura varia com o nº de botões)
		local d = cs.X * 0.058
		local cx = cp.X + cs.X - cs.X * 0.022 - d / 2
		local cy = cp.Y + cs.X * 0.036
		return d, cx, cy
	end

	local function hasLayout(inst: Instance): boolean
		for _, c in ipairs(inst:GetChildren()) do
			if c:IsA("UIGridStyleLayout") then
				return true
			end
		end
		return false
	end

	-- Modo principal: estrela filha do cartão (sem atraso ao mexer no menu)
	local function attachStar(card: GuiObject, star: TextButton): boolean
		if hasLayout(card) then
			return false
		end

		for _, c in ipairs(card:GetChildren()) do
			if c.Name == "FavStarHost" then
				c:Destroy()
			end
		end

		-- Frame transparente com tamanho ZERO (sem layout, não bloqueia cliques).
		-- Tem de ser zero: um tamanho em escala (1,1) dentro de um cartão com
		-- AutomaticSize "prende" o cartão ao tamanho que ele já tem e fá-lo crescer.
		local wrap = Instance.new("Frame")
		wrap.Name = "FavStarHost"
		wrap.BackgroundTransparency = 1
		wrap.BorderSizePixel = 0
		wrap.Active = false
		wrap.Size = UDim2.fromOffset(0, 0)
		wrap.ZIndex = 100
		wrap.Parent = card

		-- Sonda minúscula (10x10) só para medir a escala local (UIScale)
		local probe = Instance.new("Frame")
		probe.Name = "Probe"
		probe.BackgroundTransparency = 1
		probe.BorderSizePixel = 0
		probe.Active = false
		probe.Size = UDim2.fromOffset(10, 10)
		probe.ZIndex = 100
		probe.Parent = wrap

		star.AnchorPoint = Vector2.new(0.5, 0.5)
		star.ZIndex = 101
		star.Visible = true
		star.Parent = wrap

		-- A posição é calculada UMA vez por mudança de tamanho (não a cada frame):
		-- depois disso o Roblox move a estrela com o cartão. Usa a origem real do
		-- frame (wrap), por isso funciona mesmo que o cartão tenha UIPadding.
		local function layout()
			local k = probe.AbsoluteSize.X / 10
			local cs = card.AbsoluteSize
			if k <= 0 or cs.X < 8 or cs.Y < 8 then
				return
			end
			local cp = card.AbsolutePosition
			local wp = wrap.AbsolutePosition

			local d, cx, cy = starGeom(cp, cs)

			star.Size = UDim2.fromOffset(d / k, d / k)
			star.Position = UDim2.fromOffset((cx - wp.X) / k, (cy - wp.Y) / k)
		end

		layout()
		card:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
		probe:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
		task.delay(0.5, layout)
		task.delay(1.5, layout)
		return true
	end

	-- Cola um botão extra (ex.: o lápis) ao canto do cartão, ao lado da estrela
	-- "shift" = quantos tamanhos de estrela fica à esquerda da estrela
	local function attachCorner(card: GuiObject, obj: GuiObject, hostName: string, shift: number): boolean
		if hasLayout(card) then
			return false
		end
		for _, c in ipairs(card:GetChildren()) do
			if c.Name == hostName then
				c:Destroy()
			end
		end

		local wrap = Instance.new("Frame")
		wrap.Name = hostName
		wrap.BackgroundTransparency = 1
		wrap.BorderSizePixel = 0
		wrap.Active = false
		wrap.Size = UDim2.fromOffset(0, 0)
		wrap.ZIndex = 100
		wrap.Parent = card

		local probe = Instance.new("Frame")
		probe.Name = "Probe"
		probe.BackgroundTransparency = 1
		probe.BorderSizePixel = 0
		probe.Active = false
		probe.Size = UDim2.fromOffset(10, 10)
		probe.ZIndex = 100
		probe.Parent = wrap

		obj.AnchorPoint = Vector2.new(0.5, 0.5)
		obj.ZIndex = 101
		obj.Visible = true
		obj.Parent = wrap

		local function layout()
			local k = probe.AbsoluteSize.X / 10
			local cs = card.AbsoluteSize
			if k <= 0 or cs.X < 8 or cs.Y < 8 then
				return
			end
			local cp = card.AbsolutePosition
			local wp = wrap.AbsolutePosition
			local d, cx, cy = starGeom(cp, cs)
			cx = cx - d * shift
			obj.Size = UDim2.fromOffset(d / k, d / k)
			obj.Position = UDim2.fromOffset((cx - wp.X) / k, (cy - wp.Y) / k)
		end

		layout()
		card:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
		probe:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
		task.delay(0.5, layout)
		task.delay(1.5, layout)
		return true
	end

	-- Modo flutuante (só se algum cartão tiver layout direto)
	local floating = {}
	local overlay: Frame? = nil
	local floatProbe: Frame? = nil

	local function ensureOverlay()
		if overlay then
			return
		end
		for _, old in ipairs(windGui:GetChildren()) do
			if old.Name == "EclipseStars" then
				old:Destroy()
			end
		end

		local ov = Instance.new("Frame")
		ov.Name = "EclipseStars"
		ov.BackgroundTransparency = 1
		ov.BorderSizePixel = 0
		ov.Active = false
		ov.Size = UDim2.fromScale(1, 1)
		ov.ZIndex = 9999
		ov.Parent = windGui

		-- Sonda 100x100 na origem local: dá a origem e a escala reais do ScreenGui
		local pr = Instance.new("Frame")
		pr.Name = "Probe"
		pr.BackgroundTransparency = 1
		pr.BorderSizePixel = 0
		pr.Active = false
		pr.Position = UDim2.fromOffset(0, 0)
		pr.Size = UDim2.fromOffset(100, 100)
		pr.ZIndex = 9999
		pr.Parent = ov

		overlay = ov
		floatProbe = pr
	end

	local attachedCount = 0
	local warnedFloating = false

	for _, e in ipairs(entries) do
		local fKey = getFavKey(e.game, e.name)

		local star = Instance.new("TextButton")
		star.Name = "FavStar"
		star.AnchorPoint = Vector2.new(0.5, 0.5)
		star.BackgroundTransparency = 1
		star.BorderSizePixel = 0
		star.AutoButtonColor = false
		star.Font = Enum.Font.GothamBold
		star.Text = "★"
		star.TextScaled = true
		star.TextColor3 = (favoritesData[fKey] ~= nil) and STAR_ON or STAR_OFF

		-- chamado por setFavorite (também quando removes na aba Favoritos)
		FavStarRefresh[fKey] = function()
			local on = favoritesData[fKey] ~= nil
			TweenService:Create(star, TweenInfo.new(0.15), { TextColor3 = on and STAR_ON or STAR_OFF }):Play()
		end

		star.Activated:Connect(function()
			setFavorite(e.game, e.name, e.url, favoritesData[fKey] == nil)
		end)

		if attachStar(e.card, star) then
			attachedCount += 1
		else
			if not warnedFloating then
				warnedFloating = true
				local kinds = {}
				for _, c in ipairs(e.card:GetChildren()) do
					table.insert(kinds, c.ClassName)
				end
				warn("[Eclipse Stars] Cartão com layout direto (" .. table.concat(kinds, ", ") .. ") -> modo flutuante.")
			end
			ensureOverlay()
			star.ZIndex = 10000
			star.Visible = false
			star.Parent = overlay
			table.insert(floating, { card = e.card, star = star })
		end

		-- lápis ✎ (editar a configuração do script), ao lado da estrela
		if ScriptConfigSpecs[e.name] then
			local pencil = makePencilButton()
			pencil.Activated:Connect(function()
				openScriptConfigEditor(e.name, e.card)
			end)
			if not attachCorner(e.card, pencil, "EditHost", 1.5) then
				pencil:Destroy()
				-- plano B: botão normal na aba
				GameTabs[e.game]:Button({
					Title = "Configurar: " .. e.name,
					Icon = "settings",
					Callback = function()
						openScriptConfigEditor(e.name, e.card)
					end,
				})
			end
		end
	end

	if #floating > 0 and overlay and floatProbe then
		local ov: Frame = overlay
		local pr: Frame = floatProbe

		-- Mede um cartão (em pixels absolutos): visível?, tamanho, centro da estrela
		local function measure(card: GuiObject): (boolean, number, number, number)
			local size = card.AbsoluteSize
			local pos = card.AbsolutePosition
			if not windGui.Enabled or size.X < 8 or size.Y < 8 then
				return false, 0, 0, 0
			end

			local d, cx, cy = starGeom(pos, size)
			local half = d / 2

			local node: Instance? = card
			while node and node ~= windGui do
				if node:IsA("GuiObject") then
					if not node.Visible then
						return false, 0, 0, 0
					end
					if node ~= card and (node.ClipsDescendants or node:IsA("ScrollingFrame")) then
						local p, s = node.AbsolutePosition, node.AbsoluteSize
						if cx - half < p.X - 1 or cx + half > p.X + s.X + 1 or cy - half < p.Y - 1 or cy + half > p.Y + s.Y + 1 then
							return false, 0, 0, 0
						end
					end
				end
				node = node.Parent
			end
			if node ~= windGui then
				return false, 0, 0, 0
			end
			return true, d, cx, cy
		end

		local conn: RBXScriptConnection
		conn = RunService.RenderStepped:Connect(function()
			if not windGui.Parent then -- WindUI foi destruído
				conn:Disconnect()
				ov:Destroy()
				return
			end

			-- 1) lê tudo, 2) escreve tudo (evita misturar leituras com escritas)
			local o = pr.AbsolutePosition
			local k = pr.AbsoluteSize.X / 100
			local results = {}
			for i, s in ipairs(floating) do
				local vis, d, cx, cy = measure(s.card)
				results[i] = { vis, d, cx, cy }
			end
			for i, s in ipairs(floating) do
				local r = results[i]
				if r[1] and k > 0 then
					s.star.Size = UDim2.fromOffset(r[2] / k, r[2] / k)
					s.star.Position = UDim2.fromOffset((r[3] - o.X) / k, (r[4] - o.Y) / k)
					s.star.Visible = true
				else
					s.star.Visible = false
				end
			end
		end)
	end

	pcall(refreshAutoMarks)

	log("Estrelas de favorito prontas: " .. attachedCount .. " coladas ao cartão, " .. #floating .. " flutuantes")
end)

-- ==========================================
-- 10. PESQUISA NA SIDEBAR (filtra a lista de jogos)
--
-- Em vez de procurar um ScrollingFrame por texto, partimos dos frames que o
-- próprio WindUI criou para as abas (Tab.UIElements.Main), descobrimos o
-- contentor REAL da lista (ancestral comum entre "Configurações" e o 1º jogo)
-- e só depois inserimos os nossos elementos nesse mesmo contentor.
--
-- O botão "Pesquisar" é um CLONE de uma aba-molde do próprio WindUI
-- (ícone "search" + fonte + estilo iguais às outras). A aba-molde fica escondida.
-- A caixa de pesquisa esconde-se sempre que clicas noutro item da sidebar.
-- ==========================================

-- Aba-molde: só serve para o WindUI desenhar o ícone/fonte/estilo certos.
local SearchHelperMain: GuiObject? = nil
do
	local okTab, tab = pcall(function()
		return Window:Tab({ Title = "Pesquisar", Icon = "search" })
	end)
	if okTab and tab then
		local okMain, main = pcall(function()
			return tab.UIElements.Main
		end)
		if okMain and typeof(main) == "Instance" and main:IsA("GuiObject") then
			SearchHelperMain = main
			main.Visible = false -- esconde já, antes de ser desenhada
		end
	end
end

task.spawn(function()
	task.wait(0.6) -- deixa o WindUI acabar de montar/animar a sidebar

	-- 1) Âncora = botão da aba na sidebar
	local function getAnchor(tab: any, title: string): GuiObject?
		local ok, main = pcall(function()
			return tab.UIElements.Main
		end)
		if ok and typeof(main) == "Instance" and main:IsA("GuiObject") then
			return main
		end
		-- Plano B (frágil): procura o texto do título na GUI do WindUI
		local gui = getLoaderGui()
		if gui then
			for _, d in ipairs(gui:GetDescendants()) do
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text == title then
					return d
				end
			end
		end
		return nil
	end

	local firstGame = Games[1]
	if not firstGame then
		return
	end

	local settingsAnchor = getAnchor(SettingsTab, "Configurações")
	local gameAnchor = getAnchor(GameTabs[firstGame], firstGame)
	if not settingsAnchor or not gameAnchor then
		warn("[Eclipse Search] Passo 1 falhou: não encontrei os botões das abas na sidebar.")
		return
	end

	-- 2) Contentor real da lista = ancestral comum mais próximo
	local found: Instance? = settingsAnchor
	while found and not gameAnchor:IsDescendantOf(found) do
		found = found.Parent
	end
	local listLayout = found and found:FindFirstChildOfClass("UIListLayout")
	if not found or not listLayout then
		warn("[Eclipse Search] Passo 2 falhou: contentor da sidebar sem UIListLayout direto.")
		return
	end
	local list: Instance = found

	-- Dado qualquer descendente, devolve a "linha" (filho direto do contentor)
	local function rowOf(inst: Instance): GuiObject?
		local node: Instance? = inst
		while node and node.Parent ~= list do
			node = node.Parent
		end
		if node and node:IsA("GuiObject") then
			return node
		end
		return nil
	end

	local settingsRow = rowOf(settingsAnchor)
	if not settingsRow then
		warn("[Eclipse Search] Passo 3 falhou: linha de Configurações não encontrada.")
		return
	end

	local gameRows: { [string]: GuiObject } = {}
	for _, gName in ipairs(Games) do
		local a = getAnchor(GameTabs[gName], gName)
		if a then
			local r = rowOf(a)
			if r and r ~= settingsRow then
				gameRows[gName] = r
			end
		end
	end

	-- Limpa restos de execuções/versões anteriores
	local gui = list:FindFirstAncestorOfClass("ScreenGui")
	if gui then
		for _, d in ipairs(gui:GetDescendants()) do
			if d.Name == "CustomSearchButton" or d.Name == "CustomSidebarSearch" then
				d:Destroy()
			end
		end
	end

	-- 3) Foto da ordem VISUAL atual (posição Y -> LayoutOrder -> ordem de criação)
	local snapshot = {}
	for i, child in ipairs(list:GetChildren()) do
		if child:IsA("GuiObject") then
			table.insert(snapshot, { obj = child, idx = i, y = child.AbsolutePosition.Y, lo = child.LayoutOrder })
		end
	end
	table.sort(snapshot, function(a, b)
		if a.y ~= b.y then
			return a.y < b.y
		end
		if a.lo ~= b.lo then
			return a.lo < b.lo
		end
		return a.idx < b.idx
	end)

	-- Fonte/tamanho/cor de referência = texto de "Configurações"
	local refLabel: TextLabel? = nil
	for _, d in ipairs(settingsRow:GetDescendants()) do
		if d:IsA("TextLabel") then
			if d.Text == "Configurações" then
				refLabel = d
				break
			end
			refLabel = refLabel or d
		end
	end

	local w = settingsRow.Size.X
	if w.Scale == 0 and w.Offset == 0 then
		w = UDim.new(1, -7)
	end

	-- 4) Botão "Pesquisar" = clone da aba-molde (igual às outras linhas)
	local SearchButton: GuiObject
	local ClickTarget: GuiButton

	local helperRow: GuiObject? = nil
	if SearchHelperMain then
		helperRow = rowOf(SearchHelperMain)
	end

	if helperRow then
		helperRow.Visible = false -- a aba-molde original fica escondida
		local clone = helperRow:Clone()
		clone.Name = "CustomSearchButton"
		clone.Visible = true
		clone.Parent = list

		-- O clone não tem os eventos do WindUI (não abre aba nenhuma);
		-- pomos um botão invisível por cima só para detetar o clique.
		local overlay = Instance.new("TextButton")
		overlay.Name = "ClickArea"
		overlay.BackgroundTransparency = 1
		overlay.BorderSizePixel = 0
		overlay.AutoButtonColor = false
		overlay.Text = ""
		overlay.Size = UDim2.fromScale(1, 1)
		overlay.ZIndex = 1000
		overlay.Parent = clone

		SearchButton = clone
		ClickTarget = overlay
	else
		-- Plano B: botão simples, sem emoji, com a fonte copiada de Configurações
		local btn = Instance.new("TextButton")
		btn.Name = "CustomSearchButton"
		btn.Size = UDim2.new(w.Scale, w.Offset, 0, 34)
		btn.AutoButtonColor = false
		btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		btn.BackgroundTransparency = 0.93
		btn.BorderSizePixel = 0
		btn.Text = "Pesquisar"
		btn.TextColor3 = Color3.fromRGB(235, 235, 240)
		btn.TextSize = 14
		btn.TextXAlignment = Enum.TextXAlignment.Left
		if refLabel then
			btn.FontFace = refLabel.FontFace
			btn.TextSize = refLabel.TextSize
			btn.TextColor3 = refLabel.TextColor3
		end
		btn.Parent = list

		local btnPad = Instance.new("UIPadding")
		btnPad.PaddingLeft = UDim.new(0, 12)
		btnPad.Parent = btn
		local btnCorner = Instance.new("UICorner")
		btnCorner.CornerRadius = UDim.new(0, 8)
		btnCorner.Parent = btn

		SearchButton = btn
		ClickTarget = btn
	end

	-- Caixa de pesquisa (escondida por defeito), com a mesma fonte das abas
	local SearchBox = Instance.new("TextBox")
	SearchBox.Name = "CustomSidebarSearch"
	SearchBox.Size = UDim2.new(w.Scale, w.Offset, 0, 34)
	SearchBox.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
	SearchBox.BackgroundTransparency = 0.2
	SearchBox.BorderSizePixel = 0
	SearchBox.PlaceholderText = "Pesquisar jogo..."
	SearchBox.PlaceholderColor3 = Color3.fromRGB(145, 145, 155)
	SearchBox.Text = ""
	SearchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
	SearchBox.TextSize = 14
	SearchBox.TextXAlignment = Enum.TextXAlignment.Left
	SearchBox.ClearTextOnFocus = false
	SearchBox.Visible = false
	if refLabel then
		SearchBox.FontFace = refLabel.FontFace
		SearchBox.TextSize = refLabel.TextSize
		SearchBox.TextColor3 = refLabel.TextColor3
	else
		SearchBox.Font = Enum.Font.Gotham
	end
	SearchBox.Parent = list

	local boxPad = Instance.new("UIPadding")
	boxPad.PaddingLeft = UDim.new(0, 12)
	boxPad.PaddingRight = UDim.new(0, 8)
	boxPad.Parent = SearchBox
	local boxCorner = Instance.new("UICorner")
	boxCorner.CornerRadius = UDim.new(0, 8)
	boxCorner.Parent = SearchBox
	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color = Color3.fromRGB(255, 255, 255)
	boxStroke.Transparency = 0.88
	boxStroke.Parent = SearchBox

	-- 5) Renumera TUDO por ordem visual e mete Pesquisar + caixa logo a seguir a Configurações
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	local order = 0
	for _, s in ipairs(snapshot) do
		order += 10
		s.obj.LayoutOrder = order
		if s.obj == settingsRow then
			SearchButton.LayoutOrder = order + 1
			SearchBox.LayoutOrder = order + 2
		end
	end

	-- 6) Filtro em tempo real (só mexe nas linhas dos jogos; Favoritos/Configurações ficam intactos)
	local function applyFilter(raw: string)
		local q = string.lower((string.gsub(raw, "^%s*(.-)%s*$", "%1")))
		for gName, row in pairs(gameRows) do
			row.Visible = (q == "") or (string.find(string.lower(gName), q, 1, true) ~= nil)
		end
	end

	-- Fecha a pesquisa: esconde a caixa, limpa o texto e mostra todos os jogos outra vez
	local function closeSearch()
		if not SearchBox.Visible then
			return
		end
		SearchBox:ReleaseFocus()
		SearchBox.Visible = false
		SearchBox.Text = ""
		applyFilter("")
	end

	ClickTarget.Activated:Connect(function()
		if SearchBox.Visible then
			closeSearch()
		else
			SearchBox.Visible = true
			task.defer(function()
				SearchBox:CaptureFocus()
			end)
		end
	end)

	SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
		applyFilter(SearchBox.Text)
	end)

	-- 7) Clicar em QUALQUER outro item da sidebar (Favoritos, Configurações, jogos...) fecha a pesquisa
	local function hookRow(row: GuiObject)
		if row:IsA("GuiButton") then
			row.Activated:Connect(closeSearch)
		else
			row.InputBegan:Connect(function(input: InputObject)
				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				then
					closeSearch()
				end
			end)
		end
		for _, d in ipairs(row:GetDescendants()) do
			if d:IsA("GuiButton") then
				d.Activated:Connect(closeSearch)
			end
		end
	end

	for _, s in ipairs(snapshot) do
		hookRow(s.obj)
	end

	log("Pesquisa da sidebar pronta.")
end)

-- ==========================================
-- 11. EXECUÇÃO DO AUTO EXECUTE AO ABRIR
-- ==========================================
if getgenv().AutoExecute ~= nil then
	autoExecData.enabled = getgenv().AutoExecute
end

if autoExecData.enabled and autoExecData.script ~= "None" and autoExecData.url ~= "None" then
	if autoExecData.placeId == game.PlaceId then
		task.spawn(function()
			task.wait(3)
			local ok, err = executeScript(autoExecData.script, autoExecData.url)
			if ok then
				notify("Eclipse", "Auto Executado: " .. autoExecData.script)
				log("AUTO-EXEC OK: " .. autoExecData.script)
			else
				log("AUTO-EXEC ERRO: " .. tostring(err))
			end
		end)
	else
		log("AUTO-EXEC: Ignorado (Estás no jogo errado).")
	end
end
