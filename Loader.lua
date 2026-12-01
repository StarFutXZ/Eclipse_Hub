--!strict
-- [[ Eclipse Hub — Secure API + HWID System + Auto Execute + Favorites + Keybind + Injected Sidebar Search ]]

local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local player = game.Players.LocalPlayer

local function notify(title, text)
	pcall(function()
		game.StarterGui:SetCore("SendNotification", { Title = title, Text = text, Duration = 5 })
	end)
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

local LOADER_TOKEN = _d("RWNsaXBzZUxvYWRlcjIwMjQ=")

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
local API_URL = "https://eclipse-proxy.andrepequeno31.workers.dev/api/validate?key="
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
-- 2. CARREGAR SCRIPTS VIA CLOUDFLARE
-- ==========================================
local SCRIPT_LIST_URL = "https://eclipse-proxy.andrepequeno31.workers.dev/api/manifest?token=" .. LOADER_TOKEN
local rawJson = getData(SCRIPT_LIST_URL)

if not rawJson then
	notify("Eclipse ERRO", "Falha ao carregar a lista de scripts.")
	return
end

if string.find(rawJson, "ACESSO NEGADO") then
	notify("Eclipse ERRO", "Token inválido. Verifica o Cloudflare.")
	return
end

local parseSuccess, GameScripts = pcall(function()
	return HttpService:JSONDecode(rawJson)
end)
if not parseSuccess or type(GameScripts) ~= "table" then
	notify("Eclipse ERRO", "Erro no formato da lista de scripts.")
	return
end

-- ==========================================
-- 3. WINDUI LOADER
-- ==========================================
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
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
		Icon = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150",
		Callback = function()
			print("Perfil clicado, https://discord.gg/76tHHGBrfz")
		end,
	},
})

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

	local chunk, compileErr = loadstring(FetchedCache[scriptName], "=" .. scriptName)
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
-- 6. SISTEMA DE FAVORITOS (1ª ABA)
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

local function getFavKey(game, script)
	return game .. "|" .. script
end

local FavTab = Window:Tab({ Title = "Favoritos", Icon = "star" })
FavTab:Paragraph({
	Title = "Gerenciar Favoritos",
	Desc = "Selecione um script no menu abaixo para adicionar ou remover dos favoritos.",
})

local allScriptsOptions = { "None" }
local scriptDataMap = {}

for _, gameName in ipairs(Games) do
	local scriptsForGame = GameScripts[gameName]
	if scriptsForGame and #scriptsForGame > 0 then
		for _, scriptInfo in ipairs(scriptsForGame) do
			local displayStr = scriptInfo.name .. " (" .. gameName .. ")"
			table.insert(allScriptsOptions, displayStr)
			scriptDataMap[displayStr] = { game = gameName, name = scriptInfo.name, url = scriptInfo.url }
		end
	end
end

local favSection = nil

local function refreshFavoritesUI()
	if favSection then
		pcall(function()
			favSection:Destroy()
		end)
	end

	favSection = FavTab:Section({ Title = "Meus Favoritos" })

	local count = 0
	for _, fdata in pairs(favoritesData) do
		count = count + 1
		favSection:Button({
			Title = fdata.name .. " (" .. fdata.game .. ")",
			Desc = "Clique para executar.",
			Callback = function()
				task.spawn(function()
					local ok, err = executeScript(fdata.name, fdata.url)
					log(ok and ("FAV OK: " .. fdata.name) or ("FAV ERRO: " .. tostring(err)))
				end)
			end,
		})
	end

	if count == 0 then
		favSection:Paragraph({ Title = "Vazio", Desc = "Você ainda não adicionou nenhum script aos favoritos." })
	end
end

FavTab:Dropdown({
	Title = "Adicionar / Remover",
	Desc = "Selecionar um script aqui irá alternar o status de favorito.",
	Values = allScriptsOptions,
	Value = "None",
	Callback = function(option)
		if option == "None" then
			return
		end
		local data = scriptDataMap[option]
		if not data then
			return
		end

		local fKey = getFavKey(data.game, data.name)
		if favoritesData[fKey] then
			favoritesData[fKey] = nil
			notify("Eclipse", "Removido dos Favoritos: " .. data.name)
		else
			favoritesData[fKey] = { game = data.game, name = data.name, url = data.url }
			notify("Eclipse", "Adicionado aos Favoritos: " .. data.name)
		end
		saveFavorites()
		refreshFavoritesUI()
	end,
})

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

local AutoExecOptions = { "None" }
local autoExecMap = {}

for _, gameName in ipairs(Games) do
	local scriptsForGame = GameScripts[gameName]
	if scriptsForGame and #scriptsForGame > 0 then
		for _, scriptInfo in ipairs(scriptsForGame) do
			local displayStr = scriptInfo.name .. " (" .. gameName .. ")"
			table.insert(AutoExecOptions, displayStr)
			autoExecMap[displayStr] = { game = gameName, script = scriptInfo.name, url = scriptInfo.url }
		end
	end
end

local currentDisplay = "None"
if autoExecData.script ~= "None" then
	for displayStr, adata in pairs(autoExecMap) do
		if adata.game == autoExecData.game and adata.script == autoExecData.script then
			currentDisplay = displayStr
			break
		end
	end
end

local SettingsTab = Window:Tab({ Title = "Configurações", Icon = "settings" })
local AutoExecSection = SettingsTab:Section({ Title = "Auto Execute" })

AutoExecSection:Paragraph({
	Title = "Injeção Automática",
	Desc = "Escolhe um script para ser injetado automaticamente quando entrares no jogo correspondente.",
})

AutoExecSection:Dropdown({
	Title = "Selecionar Script",
	Desc = "Seleciona 'None' para desativar.",
	Values = AutoExecOptions,
	Value = currentDisplay,
	Callback = function(option)
		if option == "None" then
			autoExecData.enabled = false
			autoExecData.game = "None"
			autoExecData.script = "None"
			autoExecData.url = "None"
			autoExecData.placeId = 0
		else
			local adata = autoExecMap[option]
			if adata then
				autoExecData.enabled = true
				autoExecData.game = adata.game
				autoExecData.script = adata.script
				autoExecData.url = adata.url
				autoExecData.placeId = game.PlaceId
			end
		end
		saveAutoExec()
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

local KeybindSection = SettingsTab:Section({ Title = "Keybind & Interface" })

local keyStatusLabel = KeybindSection:Paragraph({
	Title = "Tecla atual: " .. currentToggleKey.Name,
	Desc = "Pressiona esta tecla em qualquer momento para abrir ou fechar o menu.",
})

local captureBtn = KeybindSection:Button({
	Title = "Alterar Tecla do Loader",
	Desc = "Clica aqui e depois pressiona a nova tecla no teu teclado.",
	Icon = "keyboard",
	Callback = function()
		captureActive = true
		keyStatusLabel:SetTitle("Tecla atual: " .. currentToggleKey.Name .. " (Aguardando...)")
		captureBtn:SetTitle("Aguardando tecla...")
		notify("Eclipse", "Pressiona a tecla desejada para definir como toggle.")
	end,
})

local function refreshKeyUI()
	keyStatusLabel:SetTitle("Tecla atual: " .. currentToggleKey.Name)
	captureBtn:SetTitle("Alterar Tecla do Loader")
end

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

	if input.KeyCode == currentToggleKey then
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

-- ==========================================
-- BARRA SEPARADORA (Configurações -> Jogos)
-- ==========================================
Window:Divider()

-- ==========================================
-- 9. ABAS DOS JOGOS
-- ==========================================
local GameTabs = {}
for _, gameName in ipairs(Games) do
	local Tab = Window:Tab({ Title = gameName, Icon = "gamepad-2" })
	GameTabs[gameName] = Tab

	Tab:Paragraph({ Title = gameName .. " :: Scripts", Desc = "Selecione um script abaixo para injetar no jogo." })

	local scriptsForGame = GameScripts[gameName]

	if scriptsForGame and #scriptsForGame > 0 then
		for _, scriptInfo in ipairs(scriptsForGame) do
			local btn = Tab:Button({
				Title = scriptInfo.name,
				Desc = "○ parado (Clique para executar)",
				Callback = function()
					task.spawn(function()
						local ok, err = executeScript(scriptInfo.name, scriptInfo.url)
						log(ok and ("OK: " .. scriptInfo.name) or ("ERRO: " .. tostring(err)))
						if btn then
							btn:SetDesc(ok and "● rodando" or "○ erro de execução")
						end
					end)
				end,
			})
		end
	else
		Tab:Paragraph({ Title = "Nenhum script", Desc = "Os scripts para " .. gameName .. " serão injetados aqui." })
	end
end

-- ==========================================
-- 10. BARRA DE PESQUISA DIRETA ABAIXO DE CONFIGURAÇÕES
-- ==========================================
task.spawn(function()
	local gui: ScreenGui? = nil
	for _ = 1, 30 do
		gui = getLoaderGui()
		if gui then
			break
		end
		task.wait(0.25)
	end
	if not gui then
		warn("[Eclipse Hub Search] ScreenGui não encontrado.")
		return
	end

	local sideScroll: ScrollingFrame? = nil
	local settingsText: GuiObject? = nil

	for _, desc in ipairs(gui:GetDescendants()) do
		if desc:IsA("ScrollingFrame") then
			local foundCfg: GuiObject? = nil
			local foundGame = false
			for _, sub in ipairs(desc:GetDescendants()) do
				if sub:IsA("TextLabel") or sub:IsA("TextButton") then
					local lower = string.lower(sub.Text)
					if string.find(lower, "config", 1, true) then
						foundCfg = sub
					else
						for _, gName in ipairs(Games) do
							if string.find(lower, string.lower(gName), 1, true) then
								foundGame = true
								break
							end
						end
					end
				end
			end
			if foundCfg and foundGame then
				sideScroll = desc
				settingsText = foundCfg
				break
			end
		end
	end

	if not sideScroll or not settingsText then
		warn("[Eclipse Hub Search] Barra lateral com Configurações e jogos não encontrada.")
		return
	end

	-- Garante que o UIListLayout ordena por LayoutOrder
	local listLayout = sideScroll:FindFirstChildWhichIsA("UIListLayout", true)
	if listLayout then
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	end

	for _, oldName in ipairs({ "CustomSearchButton", "CustomSidebarSearch" }) do
		for _, existing in ipairs(gui:GetDescendants()) do
			if existing.Name == oldName then
				existing:Destroy()
			end
		end
	end

	-- Mapeia filhos diretos de sideScroll para ordenar: Favoritos (10) -> Configurações (20) -> Pesquisar (30) -> SearchBox (40) -> Jogos (50+)
	local gameEntries: { { name: string, guiObj: GuiObject } } = {}
	local favObj: GuiObject? = nil
	local cfgObj: GuiObject? = nil
	local otherObjs: { GuiObject } = {}

	for _, child in ipairs(sideScroll:GetChildren()) do
		if child:IsA("GuiObject") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
			local matchedGame: string? = nil
			local isFav = false
			local isCfg = false

			for _, lbl in ipairs(child:GetDescendants()) do
				if lbl:IsA("TextLabel") or lbl:IsA("TextButton") then
					local lowerText = string.lower(lbl.Text)
					if string.find(lowerText, "favorit", 1, true) then
						isFav = true
						break
					elseif string.find(lowerText, "config", 1, true) then
						isCfg = true
						break
					else
						for _, gName in ipairs(Games) do
							local lowerGame = string.lower(gName)
							if lowerText == lowerGame or string.find(lowerText, lowerGame, 1, true) then
								matchedGame = gName
								break
							end
						end
						if matchedGame then
							break
						end
					end
				end
			end

			if isFav then
				favObj = child
			elseif isCfg then
				cfgObj = child
			elseif matchedGame then
				table.insert(gameEntries, { name = matchedGame, guiObj = child })
			else
				table.insert(otherObjs, child)
			end
		end
	end

	if favObj then
		favObj.LayoutOrder = 10
	end
	if cfgObj then
		cfgObj.LayoutOrder = 20
	end

	-- Botão "Pesquisar" diretamente abaixo de Configurações (LayoutOrder = 30)
	local SearchButton = Instance.new("TextButton")
	SearchButton.Name = "CustomSearchButton"
	SearchButton.Size = UDim2.new(1, -12, 0, 32)
	SearchButton.BackgroundColor3 = Color3.fromRGB(36, 36, 40)
	SearchButton.BackgroundTransparency = 0.35
	SearchButton.TextColor3 = Color3.fromRGB(240, 240, 245)
	SearchButton.Text = "  🔍  Pesquisar"
	SearchButton.Font = Enum.Font.GothamMedium
	SearchButton.TextSize = 13
	SearchButton.TextXAlignment = Enum.TextXAlignment.Left
	SearchButton.LayoutOrder = 30
	SearchButton.Parent = sideScroll

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 6)
	btnCorner.Parent = SearchButton

	-- Caixa de texto logo abaixo de Pesquisar (LayoutOrder = 40)
	local SearchBox = Instance.new("TextBox")
	SearchBox.Name = "CustomSidebarSearch"
	SearchBox.Size = UDim2.new(1, -12, 0, 32)
	SearchBox.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
	SearchBox.BackgroundTransparency = 0.1
	SearchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
	SearchBox.PlaceholderText = "Pesquisar jogo..."
	SearchBox.PlaceholderColor3 = Color3.fromRGB(145, 145, 155)
	SearchBox.Text = ""
	SearchBox.ClearTextOnFocus = false
	SearchBox.Font = Enum.Font.Gotham
	SearchBox.TextSize = 13
	SearchBox.TextXAlignment = Enum.TextXAlignment.Left
	SearchBox.LayoutOrder = 40
	SearchBox.Visible = false
	SearchBox.Parent = sideScroll

	local boxPadding = Instance.new("UIPadding")
	boxPadding.PaddingLeft = UDim.new(0, 10)
	boxPadding.PaddingRight = UDim.new(0, 8)
	boxPadding.Parent = SearchBox

	local boxCorner = Instance.new("UICorner")
	boxCorner.CornerRadius = UDim.new(0, 6)
	boxCorner.Parent = SearchBox

	local nextGameOrder = 50
	for _, obj in ipairs(otherObjs) do
		obj.LayoutOrder = nextGameOrder
		nextGameOrder += 10
	end
	for _, entry in ipairs(gameEntries) do
		entry.guiObj.LayoutOrder = nextGameOrder
		nextGameOrder += 10
	end

	local function collectGameEntries()
		local entries: { { name: string, guiObj: GuiObject } } = {}
		for _, child in ipairs(sideScroll:GetChildren()) do
			if child:IsA("GuiObject") and child ~= SearchButton and child ~= SearchBox and child ~= favObj and child ~= cfgObj then
				local matchedGame: string? = nil
				for _, lbl in ipairs(child:GetDescendants()) do
					if lbl:IsA("TextLabel") or lbl:IsA("TextButton") then
						local lowerText = string.lower(lbl.Text)
						for _, gName in ipairs(Games) do
							local lowerGame = string.lower(gName)
							if lowerText == lowerGame or string.find(lowerText, lowerGame, 1, true) then
								matchedGame = gName
								break
							end
						end
						if matchedGame then
							break
						end
					end
				end
				if matchedGame then
					table.insert(entries, { name = matchedGame, guiObj = child })
				end
			end
		end
		return entries
	end

	gameEntries = collectGameEntries()

	local function applyGameFilter(rawQuery: string)
		local query = string.lower(string.gsub(rawQuery, "^%s*(.-)%s*$", "%1"))
		for _, entry in ipairs(gameEntries) do
			if query == "" or string.find(string.lower(entry.name), query, 1, true) then
				entry.guiObj.Visible = true
			else
				entry.guiObj.Visible = false
			end
		end
	end

	sideScroll.ChildAdded:Connect(function()
		task.wait(0.05)
		gameEntries = collectGameEntries()
		if SearchBox.Visible and SearchBox.Text ~= "" then
			applyGameFilter(SearchBox.Text)
		end
	end)

	SearchButton.MouseButton1Click:Connect(function()
		SearchBox.Visible = not SearchBox.Visible
		if SearchBox.Visible then
			SearchBox:CaptureFocus()
			applyGameFilter(SearchBox.Text)
		else
			SearchBox.Text = ""
			applyGameFilter("")
		end
	end)

	SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
		applyGameFilter(SearchBox.Text)
	end)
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
