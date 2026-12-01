--!strict
-- [[ Eclipse Hub — Complete Loader (Hardened + Polished) ]]

local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local player = game.Players.LocalPlayer

local function notify(title, text)
    pcall(function() game.StarterGui:SetCore("SendNotification", { Title = title, Text = text, Duration = 5 }) end)
end

-- ==========================================
-- 1. TOKEN (Split + XOR)
-- ==========================================
local function _xor(s: string, k: string): string
    local out = {}
    for i = 1, #s do
        out[i] = string.char(bit32.bxor(string.byte(s, i), string.byte(k, ((i - 1) % #k) + 1)))
    end
    return table.concat(out)
end

local _tk = { "Rw", "Nx", "aX", "Bz", "ZU", "xv", "YW", "Rl", "cj", "Iw", "Mj", "A0" }
local LOADER_TOKEN = _xor(table.concat(_tk), "\x13\x37\x42\x99")

-- ==========================================
-- 2. HWID (Strict)
-- ==========================================
local function getDeviceHWID(): string?
    local candidates = {
        function() return gethwid and gethwid() end,
        function() return syn and syn.get_hwid and syn.get_hwid() end,
        function() return krnl_gethwid and krnl_gethwid() end,
        function() return identifyexecutor and game:GetService("RbxAnalyticsService"):GetClientId() end,
    }
    for _, fn in ipairs(candidates) do
        local ok, res = pcall(fn)
        if ok and type(res) == "string" and #res >= 8 then
            return res
        end
    end
    return nil
end

local hwid = getDeviceHWID()
if not hwid then
    notify("Eclipse ERRO", "Nao foi possivel obter HWID. Executor nao suportado.")
    return
end

local userKey = getgenv().Key or _G.Key
if type(userKey) ~= "string" or #userKey < 8 then
    notify("Eclipse ERRO", "Key invalida ou ausente (getgenv().Key).")
    return
end
userKey = string.gsub(userKey, "[%s\"']", "")

notify("Eclipse", "A validar Key e Dispositivo...")

-- ==========================================
-- 3. HTTP GET (Unified)
-- ==========================================
local function httpGet(url: string): string?
    local ok, res = pcall(function()
        if request then
            local r = request({ Url = url, Method = "GET" })
            return r and r.Body
        end
        return game:HttpGet(url, true)
    end)
    if ok and type(res) == "string" then return res end
    return nil
end

local BASE = "https://eclipse-proxy.andrepequeno31.workers.dev/api"
local validateUrl = ("%s/validate?key=%s&hwid=%s&_t=%s"):format(
    BASE, HttpService:UrlEncode(userKey), HttpService:UrlEncode(hwid), tostring(tick())
)

local raw = httpGet(validateUrl)
if not raw then
    notify("Eclipse ERRO", "Servidor offline.")
    return
end

local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
if not ok or type(data) ~= "table" or data.valid ~= true then
    notify("Eclipse ERRO", (data and data.error) or "Key/HWID rejeitados.")
    return
end

notify("Eclipse", "Autorizado. Carregando...")

-- ==========================================
-- 4. MANIFEST
-- ==========================================
local manifestUrl = ("%s/manifest?token=%s"):format(BASE, HttpService:UrlEncode(LOADER_TOKEN))
local mRaw = httpGet(manifestUrl)
if not mRaw then
    notify("Eclipse ERRO", "Manifest inacessivel.")
    return
end

local mOk, GameScripts = pcall(function() return HttpService:JSONDecode(mRaw) end)
if not mOk or type(GameScripts) ~= "table" then
    notify("Eclipse ERRO", "Manifest corrompido.")
    return
end

-- ==========================================
-- 5. WINDUI LOADER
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
-- 6. EXECUTOR
-- ==========================================
local LoadedScripts: {[string]: thread} = {}
local FetchedCache: {[string]: string} = {}

local function executeScript(name: string, url: string): (boolean, string?)
    if LoadedScripts[name] then return false, "Ja rodando" end
    url = string.gsub(url, "%s+$", "")

    if not FetchedCache[name] then
        local src = httpGet(url)
        if type(src) ~= "string" or #src < 8 then
            return false, "Download falhou"
        end
        FetchedCache[name] = src
    end

    local chunk, cerr = loadstring(FetchedCache[name], "=" .. name)
    if not chunk then return false, "Compile: " .. tostring(cerr) end

    local co = coroutine.create(chunk)
    local rok, rerr = coroutine.resume(co)
    if not rok then return false, "Runtime: " .. tostring(rerr) end

    LoadedScripts[name] = co
    return true, nil
end

-- ==========================================
-- 7. LOGS TAB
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
-- 8. AUTO EXECUTE CONFIG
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

-- ==========================================
-- 9. FAVORITES CONFIG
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
-- 10. GAME TABS
-- ==========================================
for _, gameName in ipairs(Games) do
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
-- 11. KEYBIND CONFIG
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
        if gui then gui.Enabled = visible end
    end
end

local function toggleLoader()
    setLoaderVisible(not isLoaderOpen)
end

-- ==========================================
-- 12. SETTINGS TAB (UI POLISHED)
-- ==========================================
local SettingsTab = Window:Tab({ Title = "Settings", Icon = "settings" })

-- Section 1: Auto Execute
local AutoSec = SettingsTab:Section({ Title = "Auto Execute", TextXAlignment = "Left" })
AutoSec:Paragraph({ 
    Title = "Injeção Automática", 
    Desc = "Escolha um script para rodar assim que você entrar no jogo." 
})

AutoSec:Dropdown({
    Title = "Selecionar Script",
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

-- Section 2: Loader Keybind
local KeySec = SettingsTab:Section({ Title = "Tecla de Atalho", TextXAlignment = "Left" })

local keyStatusLabel = KeySec:Paragraph({
    Title = "Tecla Atual: " .. currentToggleKey.Name,
    Desc = "Pressione esta tecla a qualquer momento para abrir ou fechar o menu."
})

local captureBtn = KeySec:Button({
    Title = "Alterar Tecla do Loader",
    Desc = "Clique aqui e depois pressione a nova tecla.",
    Callback = function()
        captureActive = true
        keyStatusLabel:SetTitle("Tecla Atual: " .. currentToggleKey.Name .. " (Aguardando...)")
        captureBtn:SetTitle("Pressione a nova tecla...")
        notify("Eclipse", "Pressione a tecla desejada para definir como toggle.")
    end
})

local function refreshKeyUI()
    keyStatusLabel:SetTitle("Tecla Atual: " .. currentToggleKey.Name)
    captureBtn:SetTitle("Alterar Tecla do Loader")
end

-- ==========================================
-- 13. INPUT LISTENER & AUTO-EXEC
-- ==========================================
UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.Unknown then return end

    if captureActive then
        captureActive = false
        currentToggleKey = input.KeyCode
        saveKeybind()
        refreshKeyUI()
        notify("Eclipse", "Tecla alterada para: " .. input.KeyCode.Name)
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
