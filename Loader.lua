--!strict
-- [[ Eclipse Hub — Secure API + HWID System + Auto Execute + Favorites + Keybind + Collapsible Games Folder (Fixed 100%) ]]

local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local player = game.Players.LocalPlayer

local function notify(title, text)
    pcall(function() game.StarterGui:SetCore("SendNotification", { Title = title, Text = text, Duration = 5 }) end)
end

local function getLoaderGui(): ScreenGui?
    local ok, coreGui = pcall(function() return game:GetService("CoreGui") end)
    if not ok or not coreGui then return nil end
    for _, v in ipairs(coreGui:GetDescendants()) do
        if v:IsA("ScreenGui") and (v.Name == "WindUI" or v.Name:find("WindUI") or v.Name:find("Eclipse")) then
            return v
        end
    end
    return nil
end

-- ==========================================
-- OFUSCAÇÃO DO TOKEN (BASE64)
-- ==========================================
local B64 = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
local function _d(data)
    data = string.gsub(data, '[^' .. B64 .. '=]', '')
    return (data:gsub('.', function(x)
        if (x == '=') then return '' end
        local r, f = '', (B64:find(x) - 1)
        for i = 6, 1, -1 do r = r .. (f % 2^i - f % 2^(i-1) > 0 and '1' or '0') end
        return r;
    end):gsub('%d%d%d?%d?%d?%d?%d?%d?', function(x)
        if (#x ~= 8) then return '' end
        local c = 0
        for i = 1, 8 do c = c + (x:sub(i, i) == '1' and 2^(8-i) or 0) end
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
        if ok and type(result) == "string" and #result > 0 then hwid = result end
    end
    if not hwid and syn and syn.get_hwid then
        local ok, result = pcall(syn.get_hwid)
        if ok and type(result) == "string" and #result > 0 then hwid = result end
    end
    if not hwid and krnl_gethwid then
        local ok, result = pcall(krnl_gethwid)
        if ok and type(result) == "string" and #result > 0 then hwid = result end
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
local API_URL = "https://eclipse-proxy.andrepequeno31.workers.dev/api/validate?key=" .. HttpService:UrlEncode(userKey) .. "&hwid=" .. HttpService:UrlEncode(hwid) .. "&_t=" .. tostring(tick())

local function getData(url)
    if request then 
        local ok, res = pcall(request, {Url = url, Method = "GET"})
        if ok and res and res.Body then return res.Body end
    end
    local ok, res = pcall(function() return game:HttpGet(url, true) end)
    if ok and res then return res end
    return nil
end

local res = getData(API_URL)
if not res then
    notify("Eclipse ERRO", "Erro ao ligar ao servidor.")
    return
end

local success, data = pcall(function() return HttpService:JSONDecode(res) end)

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

local parseSuccess, GameScripts = pcall(function() return HttpService:JSONDecode(rawJson) end)
if not parseSuccess or type(GameScripts) ~= "table" then
    notify("Eclipse ERRO", "Erro no formato da lista de scripts.")
    return
end

-- ==========================================
-- 3. WINDUI LOADER
-- ==========================================
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
if not WindUI then return warn("[Eclipse Hub] WindUI falhou.") end

local Games = {}
for gameName, _ in pairs(GameScripts) do
    table.insert(Games, gameName)
end

table.sort(Games, function(a, b)
    local aNum = tonumber(a:sub(1, 1))
    local bNum = tonumber(b:sub(1, 1))
    if aNum and not bNum then return false end
    if not aNum and bNum then return true end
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
        Callback = function() print("Perfil clicado, https://discord.gg/76tHHGBrfz") end
    }
})

-- ==========================================
-- 4. SISTEMA DE EXECUÇÃO DE SCRIPTS
-- ==========================================
local LoadedScripts: {[string]: thread} = {}
local FetchedCache: {[string]: string} = {}

local function executeScript(scriptName: string, url: string): (boolean, string?)
    if LoadedScripts[scriptName] then return false, "Já rodando" end
    local cleanUrl = string.gsub(url, "%s+$", "")
    
    if not FetchedCache[scriptName] then
        local ok, result = pcall(function() return game:HttpGet(cleanUrl, true) end)
        if not ok or type(result) ~= "string" or #result < 8 then
            return false, "Falha no download"
        end
        FetchedCache[scriptName] = result
    end
    
    local chunk, compileErr = loadstring(FetchedCache[scriptName], "=" .. scriptName)
    if not chunk then return false, "Compile: " .. tostring(compileErr) end
    
    local co = coroutine.create(chunk)
    local ok, runErr = coroutine.resume(co)
    if not ok then return false, "Runtime: " .. tostring(runErr) end
    
    LoadedScripts[scriptName] = co
    return true, nil
end

-- ==========================================
-- 5. INTERFACE E LOGS
-- ==========================================
local LogTab = Window:Tab({ Title = "Logs", Icon = "scroll-text" })
local LogBox = LogTab:Paragraph({ Title = "Status", Desc = "Loader inicializado. Key e HWID Validados." })

local logLines: {string} = {}
local function log(msg: string)
    local stamp = os.date("%H:%M:%S")
    table.insert(logLines, 1, ("[%s] %s"):format(stamp, msg))
    while #logLines > 60 do table.remove(logLines) end
    LogBox:SetDesc(table.concat(logLines, "\n"))
end

-- ==========================================
-- 6. SISTEMA DE AUTO EXECUTE
-- ==========================================
local AutoExecFile = "EclipseHub_AutoExec.json"
local autoExecData = { enabled = false, game = "None", script = "None", url = "None" }

if isfile and isfile(AutoExecFile) then
    local ok, content = pcall(readfile, AutoExecFile)
    if ok and content then
        local parsedOk, parsedData = pcall(function() return HttpService:JSONDecode(content) end)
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
            local shortGame = #gameName > 10 and string.sub(gameName, 1, 8) .. ".." or gameName
            local displayStr = scriptInfo.name .. " (" .. shortGame .. ")"
            table.insert(AutoExecOptions, displayStr)
            autoExecMap[displayStr] = { game = gameName, script = scriptInfo.name, url = scriptInfo.url }
        end
    end
end

local currentDisplay = "None"
if autoExecData.script ~= "None" then
    for displayStr, data in pairs(autoExecMap) do
        if data.game == autoExecData.game and data.script == autoExecData.script then
            currentDisplay = displayStr
            break
        end
    end
end

local SettingsTab = Window:Tab({ Title = "Settings", Icon = "settings" })
SettingsTab:Paragraph({ Title = "Auto Execute", Desc = "Escolhe um script para ser executado automaticamente assim que o jogo abrir." })

SettingsTab:Dropdown({
    Title = "Selecionar Script",
    Desc = "O script será injetado automaticamente quando entrares no jogo.",
    Values = AutoExecOptions,
    Value = currentDisplay,
    Callback = function(option)
        if option == "None" then
            autoExecData.enabled = false
            autoExecData.game = "None"
            autoExecData.script = "None"
            autoExecData.url = "None"
        else
            local data = autoExecMap[option]
            if data then
                autoExecData.enabled = true
                autoExecData.game = data.game
                autoExecData.script = data.script
                autoExecData.url = data.url
            end
        end
        saveAutoExec()
    end
})

-- ==========================================
-- 7. SISTEMA DE FAVORITOS
-- ==========================================
local FavsFile = "EclipseHub_Favs.json"
local favoritesData = {}

if isfile and isfile(FavsFile) then
    local ok, content = pcall(readfile, FavsFile)
    if ok and content then
        local parsedOk, parsedData = pcall(function() return HttpService:JSONDecode(content) end)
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
FavTab:Paragraph({ Title = "Gerenciar Favoritos", Desc = "Selecione um script no menu abaixo para adicionar ou remover dos favoritos." })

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
        pcall(function() favSection:Destroy() end)
    end
    
    favSection = FavTab:Section({ Title = "Meus Favoritos" })

    local count = 0
    for _, data in pairs(favoritesData) do
        count = count + 1
        favSection:Button({
            Title = data.name .. " (" .. data.game .. ")",
            Desc = "Clique para executar.",
            Callback = function()
                task.spawn(function()
                    local ok, err = executeScript(data.name, data.url)
                    log(ok and ("FAV OK: " .. data.name) or ("FAV ERRO: " .. tostring(err)))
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
        if option == "None" then return end
        local data = scriptDataMap[option]
        if not data then return end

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
    end
})

refreshFavoritesUI()

-- ==========================================
-- BARRA SEPARADORA (FAVORITOS / JOGOS)
-- ==========================================
pcall(function()
    Window:Divider()
end)

-- ==========================================
-- 8. ABAS DOS JOGOS (BOTÃO TOGGLE REAL)
-- ==========================================
local GamesFolderTab = Window:Tab({ Title = "Jogos ▸", Icon = "folder" })
GamesFolderTab:Paragraph({ Title = "Pasta de Jogos", Desc = "Clique em 'Jogos' na sidebar para esconder ou mostrar tudo o que está abaixo." })

local gameTabNames = {}
for _, gameName in ipairs(Games) do
    table.insert(gameTabNames, gameName)
    local Tab = Window:Tab({ Title = gameName, Icon = "gamepad-2" })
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

LogTab:Paragraph({ Title = "Log", Desc = "Join our discord: https://discord.gg/76tHHGBrfz\nMade by @By_Andryx on discord" })

-- ==========================================
-- LÓGICA DA PASTA (ESCONDER/MOSTRAR TUDO ABAIXO DE "JOGOS")
-- ==========================================
task.spawn(function()
    task.wait(1.5)

    local gui = getLoaderGui()
    if not gui then return end

    local gamesExpanded = false -- false = tudo abaixo de Jogos escondido ao iniciar

    local jogosLabel: TextLabel? = nil
    for _, desc in ipairs(gui:GetDescendants()) do
        if desc:IsA("TextLabel") and (desc.Text == "Jogos" or desc.Text:match("^Jogos%s*[▸▾]?$")) then
            jogosLabel = desc
            break
        end
    end
    if not jogosLabel then return end

    -- Sobe até ao container que guarda todas as linhas da sidebar e identifica a linha exata de "Jogos"
    local jogosRow: GuiObject? = nil
    local sidebarContainer: Instance? = nil

    local curr: Instance? = jogosLabel
    while curr and curr ~= gui do
        if curr:IsA("GuiObject") and curr.Parent then
            local p = curr.Parent
            local layoutCount = 0
            local rowCount = 0
            for _, ch in ipairs(p:GetChildren()) do
                if ch:IsA("UIListLayout") then
                    layoutCount += 1
                elseif ch:IsA("GuiObject") then
                    rowCount += 1
                end
            end
            if layoutCount > 0 and rowCount >= 3 then
                jogosRow = curr
                sidebarContainer = p
                break
            end
        end
        curr = curr.Parent
    end

    if not jogosRow or not sidebarContainer then return end

    -- Coleta todos os itens visuais da sidebar que aparecem DEPOIS de "Jogos" (ordenados por LayoutOrder / AbsolutePosition.Y)
    local belowItems: {GuiObject} = {}
    local foundJogos = false

    local orderedChildren: {GuiObject} = {}
    for _, ch in ipairs(sidebarContainer:GetChildren()) do
        if ch:IsA("GuiObject") then
            table.insert(orderedChildren, ch)
        end
    end
    table.sort(orderedChildren, function(a, b)
        if a.LayoutOrder ~= b.LayoutOrder then
            return a.LayoutOrder < b.LayoutOrder
        end
        return a.AbsolutePosition.Y < b.AbsolutePosition.Y
    end)

    for _, child in ipairs(orderedChildren) do
        if child == jogosRow then
            foundJogos = true
        elseif foundJogos then
            table.insert(belowItems, child)
        end
    end

    local function updateLabel()
        if jogosLabel then
            jogosLabel.Text = gamesExpanded and "Jogos ▾" or "Jogos ▸"
        end
    end

    local function setBelowVisible(visible: boolean)
        for _, item in ipairs(belowItems) do
            if item and item.Parent then
                item.Visible = visible
            end
        end
        updateLabel()
    end

    setBelowVisible(gamesExpanded)

    -- Acha o GuiButton real dentro ou acima de jogosRow e bloqueia Sink/ativação padrão da aba
    local triggerButton: GuiButton? = nil
    if jogosRow:IsA("GuiButton") then
        triggerButton = jogosRow
    else
        triggerButton = jogosRow:FindFirstChildWhichIsA("GuiButton", true)
    end

    local lastToggle = 0
    local function toggleFolder()
        local now = os.clock()
        if now - lastToggle < 0.1 then return end
        lastToggle = now

        gamesExpanded = not gamesExpanded
        setBelowVisible(gamesExpanded)
    end

    -- Botão de captura invisível posicionado sobre jogosRow com Active = true
    local captureBtn = Instance.new("TextButton")
    captureBtn.Name = "JogosFolderToggleBtn"
    captureBtn.Text = ""
    captureBtn.BackgroundTransparency = 1
    captureBtn.AutoButtonColor = false
    captureBtn.Active = true
    captureBtn.Modal = false
    captureBtn.ZIndex = (jogosRow.ZIndex or 1) + 50
    captureBtn.Size = UDim2.new(1, 0, 1, 0)
    captureBtn.Position = UDim2.new(0, 0, 0, 0)
    captureBtn.Parent = jogosRow

    local function syncCaptureSize()
        if jogosRow.AbsoluteSize.X > 0 and jogosRow.AbsoluteSize.Y > 0 then
            captureBtn.Size = UDim2.fromOffset(jogosRow.AbsoluteSize.X, jogosRow.AbsoluteSize.Y)
        end
    end
    syncCaptureSize()
    jogosRow:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncCaptureSize)

    captureBtn.MouseButton1Down:Connect(toggleFolder)
    captureBtn.Activated:Connect(toggleFolder)

    if triggerButton then
        triggerButton.Active = false
        triggerButton.MouseButton1Click:Connect(toggleFolder)
    end
end)

-- ==========================================
-- 9. SISTEMA DE KEYBIND (ABRIR / FECHAR LOADER)
-- ==========================================
local KeybindFile = "EclipseHub_Keybind.json"
local currentToggleKey: Enum.KeyCode = Enum.KeyCode.Insert
local isLoaderOpen: boolean = true
local captureActive: boolean = false

if isfile and isfile(KeybindFile) then
    local ok, content = pcall(readfile, KeybindFile)
    if ok and content then
        local parsedOk, parsedData = pcall(function() return HttpService:JSONDecode(content) end)
        if parsedOk and type(parsedData) == "table" and type(parsedData.key) == "string" then
            local kc = Enum.KeyCode[parsedData.key]
            if kc then currentToggleKey = kc end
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

local function setLoaderVisible(visible: boolean)
    isLoaderOpen = visible
    local done = false

    pcall(function()
        if visible then
            if Window.Open then Window:Open(); done = true end
        else
            if Window.Close then Window:Close(); done = true end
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

local keyStatusLabel = SettingsTab:Paragraph({
    Title = "Tecla atual: " .. currentToggleKey.Name,
    Desc = "Pressione esta tecla em qualquer momento para abrir ou fechar o loader."
})

local captureBtn = SettingsTab:Button({
    Title = "Alterar Tecla do Loader",
    Desc = "Clique aqui e depois pressione a nova tecla que quiser usar.",
    Callback = function()
        captureActive = true
        keyStatusLabel:SetTitle("Tecla atual: " .. currentToggleKey.Name .. " (a capturar...)")
        captureBtn:SetTitle("Aguardando tecla...")
        notify("Eclipse", "Pressione a tecla desejada para definir como toggle.")
    end
})

local function refreshKeyUI()
    keyStatusLabel:SetTitle("Tecla atual: " .. currentToggleKey.Name)
    captureBtn:SetTitle("Alterar Tecla do Loader")
end

UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.Unknown then return end

    if captureActive then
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
-- 10. EXECUÇÃO DO AUTO EXECUTE AO ABRIR
-- ==========================================
if getgenv().AutoExecute ~= nil then
    autoExecData.enabled = getgenv().AutoExecute
end

if autoExecData.enabled and autoExecData.script ~= "None" and autoExecData.url ~= "None" then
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
end
