--!strict
-- [[ Eclipse Hub — Secure API + HWID System + Auto Execute + Favorites + Keybind + Collapsible Games Folder (Fixed 100%) ]]

local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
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
-- 8. ABAS DOS JOGOS (BOTÃO REAL DE ESCONDER / MOSTRAR)
-- ==========================================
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
-- BOTÃO "JOGOS" NA SIDEBAR QUE ESCONDE E MOSTRA TUDO ABAIXO DELE
-- ==========================================
task.spawn(function()
    task.wait(1.5)

    local gui = getLoaderGui()
    if not gui then return end

    local gameNameSet: {[string]: boolean} = {}
    for _, gName in ipairs(Games) do
        gameNameSet[gName] = true
    end

    local firstGameLabel: TextLabel? = nil
    local gameRows: {GuiObject} = {}

    local function findListRow(label: TextLabel): GuiObject?
        local curr: Instance? = label.Parent
        while curr and curr ~= gui do
            if curr:IsA("GuiObject") and curr.Parent then
                local parent = curr.Parent
                if parent:IsA("ScrollingFrame") or parent.Name:lower():find("scroll") or parent.Name:lower():find("tab") or parent.Name:lower():find("list") then
                    return curr
                end
            end
            curr = curr.Parent
        end
        if label.Parent and label.Parent:IsA("GuiObject") then
            return label.Parent
        end
        return nil
    end

    for _, desc in ipairs(gui:GetDescendants()) do
        if desc:IsA("TextLabel") and gameNameSet[desc.Text] then
            if not firstGameLabel then
                firstGameLabel = desc
            end
            local row = findListRow(desc)
            if row and not table.find(gameRows, row) then
                table.insert(gameRows, row)
            end
        end
    end

    if not firstGameLabel then return end
    local firstGameRow = findListRow(firstGameLabel)
    if not firstGameRow or not firstGameRow.Parent then return end

    local listContainer = firstGameRow.Parent
    local templateRow: GuiObject? = nil
    for _, row in ipairs(gameRows) do
        if row.Parent == listContainer then
            templateRow = row
            break
        end
    end
    if not templateRow then templateRow = firstGameRow end

    -- Inclui qualquer item da lista abaixo de Jogos que não tenha sido apanhado
    local jogsExpanded = false

    local jogosBtn = Instance.new("TextButton")
    jogosBtn.Name = "JogosCollapseButton"
    jogosBtn.Text = ""
    jogosBtn.AutoButtonColor = false
    jogosBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 36)
    jogosBtn.BackgroundTransparency = 0.25
    jogosBtn.BorderSizePixel = 0
    jogosBtn.Size = UDim2.new(1, 0, 0, math.max(templateRow.AbsoluteSize.Y, 34))
    jogosBtn.LayoutOrder = math.max((templateRow.LayoutOrder or 1) - 1, 0)
    jogosBtn.Parent = listContainer

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = jogosBtn

    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 10)
    padding.PaddingRight = UDim.new(0, 10)
    padding.Parent = jogosBtn

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, -24, 1, 0)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextColor3 = Color3.fromRGB(235, 235, 240)
    label.Text = "📁  Jogos"
    label.Parent = jogosBtn

    local arrow = Instance.new("TextLabel")
    arrow.BackgroundTransparency = 1
    arrow.Size = UDim2.new(0, 20, 1, 0)
    arrow.Position = UDim2.new(1, -20, 0, 0)
    arrow.Font = Enum.Font.GothamBold
    arrow.TextSize = 13
    arrow.TextXAlignment = Enum.TextXAlignment.Right
    arrow.TextColor3 = Color3.fromRGB(185, 185, 195)
    arrow.Text = "▸"
    arrow.Parent = jogosBtn

    local allBelowRows: {GuiObject} = {}
    for _, child in ipairs(listContainer:GetChildren()) do
        if child:IsA("GuiObject") and child ~= jogosBtn then
            if child.LayoutOrder >= jogosBtn.LayoutOrder or table.find(gameRows, child) then
                table.insert(allBelowRows, child)
            end
        end
    end

    local savedHeights: {[GuiObject]: number} = {}
    for _, r in ipairs(allBelowRows) do
        savedHeights[r] = r.Size.Y.Offset > 0 and r.Size.Y.Offset or math.max(r.AbsoluteSize.Y, 32)
    end

    local function applyJogosState()
        arrow.Text = jogsExpanded and "▾" or "▸"
        for _, r in ipairs(allBelowRows) do
            if r and r.Parent then
                r.Visible = jogsExpanded
                if jogsExpanded then
                    r.Size = UDim2.new(1, 0, 0, savedHeights[r] or 32)
                else
                    r.Size = UDim2.new(1, 0, 0, 0)
                end
            end
        end
    end

    applyJogosState()

    jogosBtn.MouseButton1Click:Connect(function()
        jogsExpanded = not jogsExpanded
        applyJogosState()
    end)

    RunService.RenderStepped:Connect(function()
        if not gui or not gui.Parent then return end
        for _, r in ipairs(allBelowRows) do
            if r and r.Parent then
                if r.Visible ~= jogsExpanded then
                    r.Visible = jogsExpanded
                end
                if not jogsExpanded and r.Size.Y.Offset ~= 0 then
                    r.Size = UDim2.new(1, 0, 0, 0)
                end
            end
        end
    end)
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
