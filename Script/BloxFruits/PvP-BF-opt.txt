local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local CONFIG_FILE = "ECLIPSE_HUB_CONFIG.json"
_G.G_FastAttack       = _G.G_FastAttack ~= true
_G.G_FastAttackMode   = _G.G_FastAttackMode or "Mode 2 (Some accounts may fail)"
_G.G_AttackMobs       = _G.G_AttackMobs ~= true
_G.G_AttackPlayers    = _G.G_AttackPlayers ~= true
_G.G_DragonGunM1      = _G.G_DragonGunM1 or false
_G.G_FruitM1          = _G.G_FruitM1 or false
_G.G_AutoHaki         = _G.G_AutoHaki or false
_G.G_AutoV3           = _G.G_AutoV3 or false
_G.G_AutoKen          = _G.G_AutoKen or false
_G.G_AutoV4           = _G.G_AutoV4 or false
_G.G_AutoFlee         = _G.G_AutoFlee or false
_G.G_AutoFleeHP       = _G.G_AutoFleeHP or 30
_G.G_translateSpeed   = _G.G_translateSpeed or 50
_G.G_translateAccel   = _G.G_translateAccel or false
_G.G_jumpHeight       = _G.G_jumpHeight or 50
_G.G_jumpEnabled      = _G.G_jumpEnabled or false
_G.G_Fly              = _G.G_Fly or false
_G.G_FlySpeed         = _G.G_FlySpeed or 60
_G.G_FlyKey           = _G.G_FlyKey or "Y"
_G.G_ESPEnabled       = _G.G_ESPEnabled ~= false
_G.G_ESP_Name         = _G.G_ESP_Name ~= false
_G.G_ESP_Level        = _G.G_ESP_Level ~= false
_G.G_ESP_Bounty       = _G.G_ESP_Bounty ~= false
_G.G_ESP_Fruit        = _G.G_ESP_Fruit ~= false
_G.G_ESP_Distance     = _G.G_ESP_Distance ~= false
_G.G_ESP_HP           = _G.G_ESP_HP ~= false
_G.G_ESP_TextSize     = _G.G_ESP_TextSize or 14
_G.G_ESP_Highlight    = _G.G_ESP_Highlight or false
_G.G_ESP_HighlightColor = _G.G_ESP_HighlightColor or "FF0000"

-- Misc
_G.G_currentZoom      = _G.G_currentZoom or 0
_G.G_DodgeNoCooldown  = _G.G_DodgeNoCooldown or false
_G.G_DashLengthEnabled= _G.G_DashLengthEnabled or false
_G.G_DashLength       = _G.G_DashLength or 5
_G.G_RemoveLava       = _G.G_RemoveLava or false
_G.G_RemoveFog        = _G.G_RemoveFog or false
_G.G_RemoveAnim       = _G.G_RemoveAnim or false
_G.G_RemoveGhostShip  = _G.G_RemoveGhostShip or false
_G.G_WalkOnWater      = _G.G_WalkOnWater or false
_G.G_spinEnabled      = _G.G_spinEnabled or false
_G.G_spinSpeed        = _G.G_spinSpeed or 10
_G.G_AutoFpsLock      = _G.G_AutoFpsLock or false
_G.G_NoMove           = _G.G_NoMove or false

_G.G_TeleportOffsetX  = _G.G_TeleportOffsetX or 0
_G.G_TeleportOffsetY  = _G.G_TeleportOffsetY or 0
_G.G_TeleportOffsetZ  = _G.G_TeleportOffsetZ or 0
_G.G_SelectPly        = _G.G_SelectPly or ""
_G.G_TeleportPly      = _G.G_TeleportPly or false
_G.G_Teleport         = _G.G_Teleport or false
_G.G_Lock2            = _G.G_Lock2 or false
_G.G_TeleportPredict  = _G.G_TeleportPredict or false
_G.G_SpectatePlys     = _G.G_SpectatePlys or false

_G.G_ServerRegion       = _G.G_ServerRegion or "Singapore"

_G.G_SilentAimM1R   = _G.G_SilentAimM1R or false
_G.G_SilentAimSkill = _G.G_SilentAimSkill or false
_G.G_SilentAimShowFOV = _G.G_SilentAimShowFOV or false
_G.G_SilentAimFOV     = _G.G_SilentAimFOV or 100
_G.G_SilentAimPart    = _G.G_SilentAimPart or "Head"
_G.G_SilentAimFOVThickness = _G.G_SilentAimFOVThickness or 2
_G.G_SilentAimFOVTransparency = _G.G_SilentAimFOVTransparency or 1
_G.G_SilentAimTargetPlayers = _G.G_SilentAimTargetPlayers or false
_G.G_SilentAimTargetMobs    = _G.G_SilentAimTargetMobs or false
_G.G_SilentAimShowLine      = _G.G_SilentAimShowLine or false
_G.G_SilentAimFOVMode       = _G.G_SilentAimFOVMode or "Follow Mouse"
_G.G_SilentAimTeamCheck     = _G.G_SilentAimTeamCheck or false
_G.G_SilentAimMethod        = _G.G_SilentAimMethod or "Closest to Mouse"
_G.G_LockHotkey              = _G.G_LockHotkey or false
_G.G_LockHotkeyMode          = _G.G_LockHotkeyMode or "Lock 1"

_G.G_AutoLoadConfig   = _G.G_AutoLoadConfig or false
_G.G_AutoSaveConfig   = _G.G_AutoSaveConfig or false
_G.G_Theme            = _G.G_Theme or "Light"
_G.G_Language         = "English"

local Translations = {
    ["English"] = {
        ["Eclipse Hub"] = "Eclipse Hub",
        ["Main"] = "Main",
        ["Aura"] = "Aura",
        ["ESP"] = "ESP",
        ["Aimbot"] = "Aimbot",
        ["Teleport"] = "Teleport",
        ["Misc"] = "Misc",
        ["Server"] = "Server",
        ["Settings"] = "Settings",
        ["FOV"] = "FOV",
        -- Aura
        ["Enable Fast Attack"] = "Enable Fast Attack",
        ["Fast Attack Mode"] = "Fast Attack Mode",
        ["Attack Mobs (All features)"] = "Attack Mobs (All features)",
        ["Attack Players (All features)"] = "Attack Players (All features)",
        ["Dragon Gun M1"] = "Dragon Gun M1",
        ["Fruit M1"] = "Fruit M1",
        -- Main
        ["Move Speed"] = "Move Speed",
        ["Speed Boost"] = "Speed Boost",
        ["Jump Height"] = "Jump Height",
        ["High Jump"] = "High Jump",
        ["Fly"] = "Fly",
        ["Fly Speed"] = "Fly Speed",
        ["Fly Key"] = "Fly Key",
        ["Auto Haki"] = "Auto Haki",
        ["Auto V3"] = "Auto V3",
        ["Auto Ken"] = "Auto Ken",
        ["Auto V4"] = "Auto V4",
        ["Auto Flee"] = "Auto Flee",
        ["Flee HP Threshold (%)"] = "Flee HP Threshold (%)",
        -- ESP
        ["ESP Toggle"] = "ESP Toggle",
        ["Show Player Name"] = "Show Player Name",
        ["Show Player Level"] = "Show Player Level",
        ["Show Bounty"] = "Show Bounty",
        ["Show Devil Fruit"] = "Show Devil Fruit",
        ["Show Distance"] = "Show Distance",
        ["Show HP"] = "Show HP",
        ["Highlight Players"] = "Highlight Players",
        ["Highlight Color"] = "Highlight Color",
        ["ESP Text Size"] = "ESP Text Size",
        -- Misc
        ["Camera Zoom"] = "Camera Zoom",
        ["Dodge No Cooldown"] = "Dodge No Cooldown",
        ["Dash Length Toggle"] = "Dash Length Toggle",
        ["Dash Length"] = "Dash Length",
        ["Reduce Graphics"] = "Reduce Graphics",
        ["Remove Lava (Rejoin to restore)"] = "Remove Lava (Rejoin to restore)",
        ["Remove Fog (Rejoin to restore)"] = "Remove Fog (Rejoin to restore)",
        ["Remove Player Anim (Stun)"] = "Remove Player Anim (Stun)",
        ["Remove Ghost Ship (Keep TP)"] = "Remove Ghost Ship (Keep TP)",
        ["Walk on Water"] = "Walk on Water",
        ["Unlock FPS (PC only)"] = "Unlock FPS (PC only)",
        ["Auto Blood FPS Lock"] = "Auto Blood FPS Lock",
        ["Spin"] = "Spin",
        ["Spin Speed"] = "Spin Speed",
        ["Anti-Move (Skill no move)"] = "Anti-Move (Skill no move)",
        -- Server
        ["Rejoin Server"] = "Rejoin Server",
        ["Select Server Region"] = "Select Server Region",
        ["Server Hop"] = "Server Hop",
        ["Server ID"] = "Server ID",
        ["Enter Server ID"] = "Enter Server ID",
        ["Join Server ID"] = "Join Server ID",
        -- Settings
        ["Select Theme"] = "Select Theme",
        ["Auto Save Config"] = "Auto Save Config",
        ["Auto Load Config"] = "Auto Load Config",
        ["Config Saved"] = "Save Config",
        ["Config Loaded"] = "Load Config",
        ["Toggle Window Key"] = "Toggle Window Key",
        -- Teleport
        ["Select Target Player"] = "Select Target Player",
        ["Refresh Player List"] = "Refresh Player List",
        ["Spectate Player"] = "Spectate Player",
        ["Smooth TP to Player"] = "Smooth TP to Player",
        ["Direct TP to Player"] = "Direct TP to Player",
        ["Lock 2"] = "Lock 2",
        ["Lock Predict (Anti-Fly)"] = "Lock Predict (Anti-Fly)",
        ["X Offset"] = "X Offset",
        ["Y Offset"] = "Y Offset",
        ["Z Offset"] = "Z Offset",
        -- Aimbot/FOV
        ["Aimbot Range Settings"] = "Aimbot Range Settings",
        ["Show FOV Range"] = "Show FOV Range",
        ["FOV Position"] = "FOV Position",
        ["FOV Radius"] = "FOV Radius",
        ["FOV Range Color"] = "FOV Range Color",
        ["Aimbot Settings"] = "Aimbot Settings",
        ["M1 Aimbot"] = "M1 Aimbot",
        ["Skill Aimbot"] = "Skill Aimbot",
        ["Target Players"] = "Target Players",
        ["Target NPCs"] = "Target NPCs",
        ["Team Check"] = "Team Check",
        ["Show Lock Line"] = "Show Lock Line",
        ["Target Part"] = "Target Part",
        ["Silent Aim Method"] = "Silent Aim Method",
        ["Closest to Mouse"] = "Closest to Mouse",
        ["Closest Player"] = "Closest Player",
        ["Selected Player"] = "Selected Player",
        ["Hotkey Lock (Press H)"] = "Hotkey Lock (Press H)",
        ["Lock Mode"] = "Lock Mode",
        ["Server region for server hop"] = "Server region for server hop",
        ["Toggle window visibility"] = "Toggle window visibility",
        ["Region Settings"] = "Region Settings",
        ["Switched to: "] = "Switched to: ",
        ["Preparing server hop..."] = "Preparing server hop...",
        ["Region set to: "] = "Region set to: ",
        ["Auto Server Hop"] = "Auto Server Hop",
        ["Server hop failed"] = "Server hop failed",
        ["Please rejoin the game"] = "Please rejoin the game",
        ["Copied"] = "Copied",
        ["Current server ID copied"] = "Current server ID copied",
        ["Operation Failed"] = "Operation Failed",
        ["Please enter server ID first"] = "Please enter server ID first",
        ["Set to "] = "Set to ",
        ["Refresh Player List"] = "Refresh Player List",
        ["Loaded"] = "Loaded",
        ["Config Saved"] = "Config Saved",
        ["Config Loaded"] = "Config Loaded",
        ["Spectate Interrupted"] = "Spectate Interrupted",
        ["Target player not found"] = "Target player not found",
        ["Teleport Started"] = "Teleport Started",
        ["Teleport Stopped"] = "Teleport Stopped",
        ["Stopped teleporting to target"] = "Stopped teleporting to target",
        ["Bypass Off"] = "Bypass Off",
        ["Target player state restored"] = "Target player state restored",
        ["Teleport Interrupted"] = "Teleport Interrupted",
        ["Target/local character error"] = "Target/local character error",
        ["Lock 2 Started"] = "Lock 2 Started",
        ["Auto nearest TP approach, direct lock within 300m"] = "Auto nearest TP approach, direct lock within 300m",
        ["Lock 2 Stopped"] = "Lock 2 Stopped",
        ["Stopped locking target"] = "Stopped locking target",
        ["Quick TP Point"] = "Quick TP Point",
        ["Language"] = "Language",
        
        ["Language switched to: English"] = "Language switched to: English",
        ["Locking: "] = "Locking: ",
        ["Locking..."] = "Locking...",
    }
}

local function L(text)
    if _G.G_Language == "English" and Translations["English"][text] then
        return Translations["English"][text]
    end
    return text
end

local function CollectConfig()
    return {
        Attack = {
            FastAttack     = _G.G_FastAttack,
            FastAttackMode = _G.G_FastAttackMode,
            AttackMobs     = _G.G_AttackMobs,
            AttackPlayers  = _G.G_AttackPlayers,
            DragonGunM1    = _G.G_DragonGunM1,
            FruitM1        = _G.G_FruitM1,
        },
        Auto = {
            AutoHaki = _G.G_AutoHaki,
            AutoV3   = _G.G_AutoV3,
            AutoKen  = _G.G_AutoKen,
            AutoV4   = _G.G_AutoV4,
            AutoFlee = _G.G_AutoFlee,
            AutoFleeHP = _G.G_AutoFleeHP,
        },
        Main = {
            translateSpeed   = _G.G_translateSpeed,
            translateAccel   = _G.G_translateAccel,
            jumpHeight       = _G.G_jumpHeight,
            jumpEnabled      = _G.G_jumpEnabled,
            Fly              = _G.G_Fly,
            FlySpeed         = _G.G_FlySpeed,
            FlyKey           = _G.G_FlyKey,
        },
        ESP = {
            ESPEnabled   = _G.G_ESPEnabled,
            ESP_Name     = _G.G_ESP_Name,
            ESP_Level    = _G.G_ESP_Level,
            ESP_Bounty   = _G.G_ESP_Bounty,
            ESP_Fruit    = _G.G_ESP_Fruit,
            ESP_Distance = _G.G_ESP_Distance,
            ESP_HP       = _G.G_ESP_HP,
            ESP_TextSize = _G.G_ESP_TextSize,
            ESP_Highlight = _G.G_ESP_Highlight,
            ESP_HighlightColor = _G.G_ESP_HighlightColor,
        },
        Misc = {
            currentZoom         = _G.G_currentZoom,
            DodgeNoCooldown     = _G.G_DodgeNoCooldown,
            DashLengthEnabled   = _G.G_DashLengthEnabled,
            DashLength          = _G.G_DashLength,
            RemoveLava      = _G.G_RemoveLava,
            RemoveFog       = _G.G_RemoveFog,
            RemoveAnim      = _G.G_RemoveAnim,
            RemoveGhostShip = _G.G_RemoveGhostShip,
            WalkOnWater     = _G.G_WalkOnWater,
            spinEnabled     = _G.G_spinEnabled,
            spinSpeed       = _G.G_spinSpeed,
            AutoFpsLock     = _G.G_AutoFpsLock,
            NoMove          = _G.G_NoMove,
            TeleportOffsetX = _G.G_TeleportOffsetX,
            TeleportOffsetY = _G.G_TeleportOffsetY,
            TeleportOffsetZ = _G.G_TeleportOffsetZ,
            TeleportPredict = _G.G_TeleportPredict,
        },
        Server = {
            ServerRegion = _G.G_ServerRegion,
        },
        Drawing = {
            SilentAimM1R   = _G.G_SilentAimM1R,
            SilentAimSkill = _G.G_SilentAimSkill,
            SilentAimShowFOV = _G.G_SilentAimShowFOV,
            SilentAimFOV     = _G.G_SilentAimFOV,
            SilentAimPart    = _G.G_SilentAimPart,
            SilentAimFOVThickness = _G.G_SilentAimFOVThickness,
            SilentAimFOVTransparency = _G.G_SilentAimFOVTransparency,
            SilentAimTargetPlayers = _G.G_SilentAimTargetPlayers,
            SilentAimTargetMobs    = _G.G_SilentAimTargetMobs,
            SilentAimShowLine      = _G.G_SilentAimShowLine,
            SilentAimFOVMode       = _G.G_SilentAimFOVMode,
            SilentAimTeamCheck     = _G.G_SilentAimTeamCheck,
            SilentAimMethod        = _G.G_SilentAimMethod,
            LockHotkey             = _G.G_LockHotkey,
            LockHotkeyMode         = _G.G_LockHotkeyMode,
        },
        Setting = {
            AutoLoadConfig = _G.G_AutoLoadConfig,
            AutoSaveConfig = _G.G_AutoSaveConfig,
        },
        UI = {
            Theme = _G.G_Theme,
            Language = _G.G_Language
        }
    }
end
function SaveConfiguration()
    local data = CollectConfig()
    writefile(CONFIG_FILE, HttpService:JSONEncode(data))
end
function LoadConfiguration()
    if not isfile(CONFIG_FILE) then return end
    local data = HttpService:JSONDecode(readfile(CONFIG_FILE))
    for section, values in pairs(data) do
        for k, v in pairs(values) do
            _G["G_" .. k] = v
        end
    end
end
pcall(LoadConfiguration)
_G.G_Language = "English"
_G.FOVMode = _G.G_SilentAimFOVMode or "Follow Mouse"
local WindUI = loadstring(request({
    Url = "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"
}).Body)()
WindUI:SetTheme(_G.G_Theme)
local Window = WindUI:CreateWindow({
    Title = "Eclipse Hub",
    Icon = "",
    Author = "Eclipse Hub",
    Folder = "WindUI",
    Size = UDim2.fromOffset(580, 460),
    Transparent = true,
    Theme = _G.G_Theme,
    Acrylic = false,
    HideSearchBar = false,
    SideBarWidth = 200,
    OpenButton = {
        Title = "Eclipse Hub",
        CornerRadius = UDim.new(1, 0),
        StrokeThickness = 3,
        Enabled = true,
        OnlyMobile = false,
        Draggable = true,
        OnlyIcon = false,
        Color = ColorSequence.new(
            Color3.fromHex("#FF4444"),
            Color3.fromHex("#FF8800")
        ),
    },
    ToggleKey = Enum.KeyCode.G,
})
local Tabs = {
    [L("Main")] = Window:Section({ Title = L("Main"), Opened = true }),
    [L("Settings")] = Window:Section({ Title = L("Settings"), Opened = true }),
}
local EclipseHub = {
    [L("Main")] = Tabs[L("Main")]:Tab({ Title = L("Main"), Icon = "zap" }),
    [L("Aura")] = Tabs[L("Main")]:Tab({ Title = L("Aura"), Icon = "sword" }),
    ["ESP"]     = Tabs[L("Main")]:Tab({ Title = "ESP", Icon = "eye" }),
    [L("Aimbot")]     = Tabs[L("Main")]:Tab({ Title = L("FOV"), Icon = "pen-tool" }),
    [L("Teleport")]     = Tabs[L("Main")]:Tab({ Title = L("Teleport"), Icon = "users" }),
    [L("Misc")]     = Tabs[L("Main")]:Tab({ Title = L("Misc"), Icon = "list" }),
    [L("Store")]     = Tabs[L("Main")]:Tab({ Title = L("Store"), Icon = "shopping-cart" }),
    [L("Server")]   = Tabs[L("Settings")]:Tab({ Title = L("Server"), Icon = "server" }),
    [L("Settings")]     = Tabs[L("Settings")]:Tab({ Title = L("Settings"), Icon = "settings" }),
}
local function IsAlive(character)
    if not character then return false end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    return humanoid and humanoid.Health and humanoid.Health > 0
end
local function GetRandomValidPart(target)
    if not target then return nil end
    local hrp = target:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local parts = { target:FindFirstChild("Head"), target:FindFirstChild("UpperTorso"), target:FindFirstChild("LowerTorso"), target:FindFirstChild("Torso"), hrp }
    local validParts = {}
    for _, p in ipairs(parts) do
        if p and p:IsA("BasePart") then table.insert(validParts, p) end
    end
    if #validParts > 0 then return validParts[math.random(1, #validParts)] end
    return hrp
end
local M1_State = { consecutiveFailures = 0, maxConsecutiveFailures = 5, Remotes = nil, Net = nil, RegisterAttack = nil, RegisterHit = nil, Enemies = nil }
local function M1_CheckAndGetCoreComponents()
    if M1_State.Remotes and M1_State.Net and M1_State.RegisterAttack and M1_State.RegisterHit and M1_State.Enemies then
        return M1_State.Remotes, M1_State.Net, M1_State.RegisterAttack, M1_State.RegisterHit, M1_State.Enemies
    end
    local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local Modules = ReplicatedStorage:FindFirstChild("Modules")
    local Net = Modules and Modules:FindFirstChild("Net")
    local RegisterAttack = Net and (Net:FindFirstChild("RE/RegisterAttack") or Net:FindFirstChild("RegisterAttack"))
    local RegisterHit = Net and (Net:FindFirstChild("RE/RegisterHit") or Net:FindFirstChild("RegisterHit"))
    local Enemies = workspace:FindFirstChild("Enemies") or workspace:FindFirstChild("NPCs")
    if Remotes and Modules and Net and RegisterAttack and RegisterHit and Enemies then
        M1_State.Remotes = Remotes; M1_State.Net = Net; M1_State.RegisterAttack = RegisterAttack; M1_State.RegisterHit = RegisterHit; M1_State.Enemies = Enemies
        return Remotes, Net, RegisterAttack, RegisterHit, Enemies
    end
    return nil, nil, nil, nil, nil
end
local function M1_ProcessEnemies(OthersEnemies, Folder)
    if not Folder or not _G.G_AttackMobs then return nil end
    local BasePart = nil
    local myPos = LocalPlayer.Character and LocalPlayer.Character.PrimaryPart and LocalPlayer.Character.PrimaryPart.Position
    if not myPos then return nil end
    for _, Enemy in ipairs(Folder:GetChildren()) do
        if Enemy == LocalPlayer.Character or not IsAlive(Enemy) then continue end
        local enemyRoot = Enemy:FindFirstChild("HumanoidRootPart")
        if not enemyRoot then continue end
        if (enemyRoot.Position - myPos).Magnitude < 500 then
             local foundPart = GetRandomValidPart(Enemy)
             if foundPart then
                table.insert(OthersEnemies, {Enemy, foundPart})
                BasePart = foundPart
             end
        end
    end
    return BasePart
end
local function M1_ProcessRealPlayers(OthersEnemies)
    if not _G.G_AttackPlayers then return nil end
    local BasePart = nil
    local myPos = LocalPlayer.Character and LocalPlayer.Character.PrimaryPart and LocalPlayer.Character.PrimaryPart.Position
    if not myPos then return nil end
    for _, OtherPlayer in ipairs(Players:GetPlayers()) do
        if OtherPlayer == LocalPlayer then continue end
        local OtherChar = OtherPlayer.Character
        if not IsAlive(OtherChar) then continue end
        local foundPart = GetRandomValidPart(OtherChar)
        if foundPart and LocalPlayer:DistanceFromCharacter(foundPart.Position) < 500 then
            table.insert(OthersEnemies, {OtherChar, foundPart})
            BasePart = foundPart
        end
    end
    return BasePart
end
local function M1_Attack(BasePart, OthersEnemies)
    local _, Net, temp_RegisterAttack, temp_RegisterHit, _ = M1_CheckAndGetCoreComponents()
    if not (BasePart and OthersEnemies and #OthersEnemies > 0 and temp_RegisterAttack and temp_RegisterHit) then
        M1_State.consecutiveFailures = M1_State.consecutiveFailures + 1
        if M1_State.consecutiveFailures >= M1_State.maxConsecutiveFailures then
            M1_State.Remotes = nil; M1_State.Net = nil; M1_State.RegisterAttack = nil; M1_State.RegisterHit = nil; M1_State.Enemies = nil; M1_State.consecutiveFailures = 0
        end
        return
    end
    M1_State.consecutiveFailures = 0
    local success, _ = pcall(function()
        temp_RegisterAttack:FireServer(0.3)
        temp_RegisterHit:FireServer(BasePart, OthersEnemies)
    end)
    if not success then M1_State.RegisterAttack = nil; M1_State.RegisterHit = nil end
end
local function PerformAttackMode1()
    local _, _, _, _, Enemies = M1_CheckAndGetCoreComponents()
    if not Enemies then M1_State.Enemies = nil; return end
    local OthersEnemies = {}
    local Part1 = M1_ProcessEnemies(OthersEnemies, Enemies)
    local Part2 = M1_ProcessRealPlayers(OthersEnemies)
    if #OthersEnemies > 0 then M1_Attack(Part1 or Part2, OthersEnemies) end
end
local Settings = { Range = 5000, AttackSpeed = 0.05, AutoScanRemotes = true }
local Net = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
local RegisterAttack = Net:WaitForChild("RE/RegisterAttack")
local RegisterHit = Net:WaitForChild("RE/RegisterHit")
local RemoteSeed = Net:FindFirstChild("seed")
local State = { FoundRemote = nil, FoundRemoteId = nil, LastAttack = 0 }
if Settings.AutoScanRemotes then
    task.spawn(function()
        local folders = { ReplicatedStorage:FindFirstChild("Util"), ReplicatedStorage:FindFirstChild("Common"), ReplicatedStorage:FindFirstChild("Remotes"), ReplicatedStorage:FindFirstChild("Assets"), ReplicatedStorage:FindFirstChild("FX") }
        local function checkChild(child)
            if child:IsA("RemoteEvent") and child:GetAttribute("Id") then
                State.FoundRemoteId = child:GetAttribute("Id")
                State.FoundRemote = child
            end
        end
        for _, folder in ipairs(folders) do
            if folder then
                for _, child in ipairs(folder:GetChildren()) do checkChild(child) end
                folder.ChildAdded:Connect(checkChild)
            end
        end
    end)
end
local function GetTargets()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return {} end
    local targets = {}
    local myPos = root.Position
    local folders = {workspace:FindFirstChild("Enemies"), workspace:FindFirstChild("Characters")}
    for _, folder in ipairs(folders) do
        if not folder then continue end
        for _, model in ipairs(folder:GetChildren()) do
            if model == char then continue end
            local tRoot = model:FindFirstChild("HumanoidRootPart")
            local tHum = model:FindFirstChild("Humanoid")
            if tRoot and tHum and tHum.Health > 0 then
                local dist = (tRoot.Position - myPos).Magnitude
                if dist <= Settings.Range then
                    table.insert(targets, { Model = model, Root = tRoot, Head = model:FindFirstChild("Head") or tRoot })
                end
            end
        end
    end
    return targets
end
local function PerformAttackMode2()
    local char = LocalPlayer.Character
    if not char then return end
    local hasTool = char:FindFirstChildOfClass("Tool") or char:FindFirstChild("EquippedWeapon")
    if not hasTool then return end
    local targets = GetTargets()
    if #targets == 0 then return end
    local mainTarget = targets[1]
    local hitList = {}
    for i, target in ipairs(targets) do table.insert(hitList, {target.Model, target.Root}) end
    RegisterAttack:FireServer()
    local fakeHash = tostring(LocalPlayer.UserId):sub(2,4) .. tostring(math.random(10000, 99999))
    pcall(function()
        RegisterHit:FireServer(mainTarget.Head, hitList, {}, fakeHash)
    end)
    if State.FoundRemote and State.FoundRemoteId then
        pcall(function()
            local seedValue = RemoteSeed and RemoteSeed:InvokeServer() or 1
            local encryptedId = bit32.bxor(State.FoundRemoteId + 909090, seedValue * 2)
            local rawName = "RE/RegisterHit"
            local timestamp = math.floor(workspace:GetServerTimeNow() / 10 % 10) + 1
            local encryptedName = string.gsub(rawName, ".", function(c) return string.char(bit32.bxor(string.byte(c), timestamp)) end)
            State.FoundRemote:FireServer(encryptedName, encryptedId, mainTarget.Head, hitList)
        end)
    end
end
local function PerformAttack()
    if not _G.G_FastAttack then return end
    if _G.G_FastAttackMode == "Mode 1" then
        local Character = LocalPlayer.Character
        local Equipped = Character and IsAlive(Character) and Character:FindFirstChildOfClass("Tool")
        if not Equipped or Equipped.ToolTip == "Gun" then return end
        PerformAttackMode1()
    else
        PerformAttackMode2()
    end
end
task.spawn(function()
    while true do
        local startTime = tick()
        pcall(PerformAttack)
        if _G.G_FastAttackMode == "Mode 1" then
             task.wait(0.3)
        else
             local elapsed = tick() - startTime
             local waitTime = math.max(0.05 - elapsed, 0.001)
             task.wait(waitTime)
        end
    end
end)
EclipseHub[L("Aura")]:Toggle({
    Title = L("Enable Fast Attack"),
    Value = _G.G_FastAttack,
    Callback = function(v)
        _G.G_FastAttack = v
        SaveConfiguration()
    end
})

EclipseHub[L("Aura")]:Dropdown({
    Title = L("Fast Attack Mode"),
    Values = {"Mode 1", "Mode 2 (Some accounts may fail)"},
    Value = _G.G_FastAttackMode,
    Callback = function(v)
        _G.G_FastAttackMode = v
        SaveConfiguration()
    end
})
EclipseHub[L("Aura")]:Toggle({
    Title = L("Attack Mobs (All features)"),
    Value = _G.G_AttackMobs,
    Callback = function(v) 
        _G.G_AttackMobs = v 
        SaveConfiguration()
    end
})
EclipseHub[L("Aura")]:Toggle({
    Title = L("Attack Players (All features)"),
    Value = _G.G_AttackPlayers,
    Callback = function(v) 
        _G.G_AttackPlayers = v 
        SaveConfiguration()
    end
})
task.spawn(function()
    local Modules = ReplicatedStorage:WaitForChild("Modules")
    local DragonNet = Modules:WaitForChild("Net")
    local ShootGunEvent = DragonNet:WaitForChild("RE/ShootGunEvent")
    local Validator2 = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Validator2")
    local getupval = debug.getupvalue or getupvalue
    local setupval = debug.setupvalue or setupvalue
    local getupvals = debug.getupvalues or getupvalues
    local ShootFunction
    local V_Idx = { v26 = 12, v22 = 13, v25 = 14, v21 = 15, v23 = 16, v24 = 17, v27 = 18 }
    local function InitDragonGun()
        local success, result = pcall(require, ReplicatedStorage:WaitForChild("Controllers"):WaitForChild("CombatController"))
        if success and type(result) == "table" and result.Attack then ShootFunction = getupval(result.Attack, 9) end
    end
    local function GetNextValidator()
        if not ShootFunction then InitDragonGun() end
        if not ShootFunction then return 0, 0 end
        local upvals = getupvals(ShootFunction)
        if not upvals then return 0, 0 end
        if upvals[V_Idx.v21] ~= 727595 then
            for i, v in pairs(upvals) do
                if v == 727595 then
                    local offset = i - 15
                    V_Idx.v21 = i; V_Idx.v22 = 13 + offset; V_Idx.v23 = 16 + offset; V_Idx.v24 = 17 + offset
                    V_Idx.v26 = 12 + offset; V_Idx.v25 = 14 + offset; V_Idx.v27 = 18 + offset
                    break
                end
            end
        end
        local v1 = getupval(ShootFunction, V_Idx.v21)
        local v2 = getupval(ShootFunction, V_Idx.v22)
        local v3 = getupval(ShootFunction, V_Idx.v23)
        local v4 = getupval(ShootFunction, V_Idx.v24)
        local v5 = getupval(ShootFunction, V_Idx.v25)
        local v6 = getupval(ShootFunction, V_Idx.v26)
        local v7 = getupval(ShootFunction, V_Idx.v27)
        if not (v1 and v2 and v3 and v4 and v5 and v6 and v7) then return 0, 0 end
        local v8 = v6 * v2
        local v9 = (v5 * v2 + v6 * v1) % v3
        v9 = (v9 * v3 + v8) % v4
        v5 = math.floor(v9 / v3)
        v6 = v9 - v5 * v3
        v7 = v7 + 1
        setupval(ShootFunction, V_Idx.v25, v5); setupval(ShootFunction, V_Idx.v26, v6); setupval(ShootFunction, V_Idx.v27, v7)
        return math.floor(v9 / v4 * 16777215), v7
    end
    local function GetClosestTarget()
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return nil end
        local closest, dist = nil, math.huge
        local myPos = root.Position
        if _G.G_AttackMobs then
            local enemiesFolder = workspace:FindFirstChild("Enemies")
            if enemiesFolder then
                for _, enemy in enemiesFolder:GetChildren() do
                    local eHum = enemy:FindFirstChildOfClass("Humanoid")
                    local eRoot = enemy:FindFirstChild("HumanoidRootPart")
                    if eHum and eHum.Health > 0 and eRoot then
                        local d = (eRoot.Position - myPos).Magnitude
                        if d < dist then dist = d; closest = eRoot end
                    end
                end
            end
        end
        if _G.G_AttackPlayers then
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    local pHum = player.Character:FindFirstChildOfClass("Humanoid")
                    local pRoot = player.Character:FindFirstChild("HumanoidRootPart")
                    if pHum and pHum.Health > 0 and pRoot then
                        local d = (pRoot.Position - myPos).Magnitude
                        if d < dist then dist = d; closest = pRoot end
                    end
                end
            end
        end
        return closest
    end
    while task.wait(0.085) do
        if not _G.G_DragonGunM1 then continue end
        pcall(function()
            local char = LocalPlayer.Character
            local tool = char and char:FindFirstChildOfClass("Tool")
            if not tool or tool.ToolTip ~= "Gun" then return end
            local targetPart = GetClosestTarget()
            if not targetPart then return end
            local valCode, valCount = GetNextValidator()
            if valCode ~= 0 then Validator2:FireServer(valCode, valCount) end
            tool:SetAttribute("LocalOverheat", 0)
            tool:SetAttribute("LocalTotalShots", (tool:GetAttribute("LocalTotalShots") or 0) + 1)
            ShootGunEvent:FireServer(targetPart.Position, { targetPart })
        end)
    end
end)
EclipseHub[L("Aura")]:Toggle({
    Title = L("Dragon Gun M1"),
    Value = _G.G_DragonGunM1,
    Callback = function(v) 
        _G.G_DragonGunM1 = v 
        SaveConfiguration()
    end
})
local FruitAttackConnection = nil
local FruitAttack = false
local function GetPlayerFruit()
    local char = LocalPlayer.Character
    if not char then return nil end
    for _, tool in pairs(char:GetChildren()) do
        if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
            return tool
        end
    end
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        for _, tool in pairs(backpack:GetChildren()) do
            if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
                return tool
            end
        end
    end
    return nil
end
local function SetFruitM1Enabled(enabled)
    FruitAttack = enabled
    if enabled then
        if FruitAttackConnection then
            task.cancel(FruitAttackConnection)
        end
        FruitAttackConnection = task.spawn(function()
            while FruitAttack do
                task.wait(0.1)
                local fruit = GetPlayerFruit()
                if not fruit then continue end
                local remote = fruit:FindFirstChild("LeftClickRemote")
                if not remote then continue end
                local char = LocalPlayer.Character
                local myHRP = char and char:FindFirstChild("HumanoidRootPart")
                if not myHRP then continue end
                if _G.G_AttackPlayers then
                    for _, player in pairs(game:GetService("Players"):GetPlayers()) do
                        if player ~= LocalPlayer and player.Character then
                            local targetHRP = player.Character:FindFirstChild("HumanoidRootPart")
                            local hum       = player.Character:FindFirstChild("Humanoid")
                            if targetHRP and hum and hum.Health > 0 then
                                  if (targetHRP.Position - myHRP.Position).Magnitude < 500 then
                                      local dir = (targetHRP.Position - myHRP.Position).Unit
                                    pcall(function() remote:FireServer(Vector3.new(dir.X, dir.Y, dir.Z), 1, true) end)
                                end
                            end
                        end
                    end
                end
                if _G.G_AttackMobs then
                    local enemiesFolder = workspace:FindFirstChild("Enemies")
                    if enemiesFolder then
                        for _, npc in pairs(enemiesFolder:GetChildren()) do
                            local targetHRP = npc:FindFirstChild("HumanoidRootPart")
                            local hum       = npc:FindFirstChild("Humanoid")
                              if targetHRP and hum and hum.Health > 0 then
                                  if (targetHRP.Position - myHRP.Position).Magnitude < 500 then
                                      local dir = (targetHRP.Position - myHRP.Position).Unit
                                      pcall(function() remote:FireServer(Vector3.new(dir.X, dir.Y, dir.Z), 1, true) end)
                                end
                            end
                        end
                    end
                end
            end
        end)
    else
        if FruitAttackConnection then
            task.cancel(FruitAttackConnection)
            FruitAttackConnection = nil
        end
    end
end
if _G.G_FruitM1 then
    SetFruitM1Enabled(true)
end
EclipseHub[L("Aura")]:Toggle({
    Title = L("Fruit M1"),
    Value = _G.G_FruitM1,
    Callback = function(vatt)
        _G.G_FruitM1 = vatt
        SetFruitM1Enabled(vatt)
        SaveConfiguration()
    end
})
local function startAutoHakiLoop()
    task.spawn(function()
        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        local remotes = ReplicatedStorage:WaitForChild("Remotes", 5)
        local commF = remotes and remotes:WaitForChild("CommF_", 5)
        while true do
            task.wait(2) 
            if _G.G_AutoHaki and commF then
                local Character = LocalPlayer.Character
                if Character and not Character:FindFirstChild("HasBuso") then
                    pcall(function()
                        commF:InvokeServer("Buso")
                    end)
                end
            end
        end
    end)
end
local function handleAbility(abilityType)
    task.spawn(function()
        while true do
            if (_G["G_Auto"..abilityType]) then
                if abilityType == "V4" then
                    local Awakening = LocalPlayer:FindFirstChild("Backpack") and LocalPlayer.Backpack:FindFirstChild("Awakening")
                    if Awakening and Awakening:FindFirstChild("RemoteFunction") then
                        pcall(function() Awakening.RemoteFunction:InvokeServer(true) end)
                    end
                elseif abilityType == "V3" then
                    local ReplicatedStorage = game:GetService("ReplicatedStorage")
                    local CommE = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommE")
                    if CommE then
                        pcall(function() CommE:FireServer("ActivateAbility") end)
                    end
                end
            end
            task.wait(1)
        end
    end)
end
startAutoHakiLoop()
do
    local CollectionService = game:GetService("CollectionService")
    local function AutoKenStep()
        local ch = LocalPlayer.Character
        local hm = ch and ch:FindFirstChildOfClass("Humanoid")
        if ch and hm and hm.Health > 0 and not ch:FindFirstChild("KenDisabled") and CollectionService:HasTag(ch, "Ken") then
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            local ce = remotes and remotes:FindFirstChild("CommE")
            if ce then ce:FireServer("Ken", true) end
        end
    end
    task.spawn(function()
        while true do
            task.wait(1.2)
            if _G.G_AutoKen then pcall(AutoKenStep) end
        end
    end)
end
handleAbility("V3")
handleAbility("V4")

local fleeConnection = nil
local FLEE_UP = Vector3.new(0, 20, 0)
local function AutoFleeStep()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChild("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp or hum.Health <= 0 then return end
    local hpPercent = (hum.Health / hum.MaxHealth) * 100
    if hpPercent <= _G.G_AutoFleeHP then
        hrp.CFrame = hrp.CFrame + FLEE_UP
    end
end
local function StartAutoFlee()
    if fleeConnection then return end
    fleeConnection = task.spawn(function()
        while _G.G_AutoFlee do
            task.wait(0.01)
            pcall(AutoFleeStep)
        end
        fleeConnection = nil
    end)
end
local function StopAutoFlee()
    fleeConnection = nil
end
if _G.G_AutoFlee then StartAutoFlee() end
EclipseHub[L("Main")]:Toggle({
    Title = L("Auto Haki"),
    Value = _G.G_AutoHaki,
    Callback = function(v)
        _G.G_AutoHaki = v
        SaveConfiguration()
    end
})
EclipseHub[L("Main")]:Toggle({
    Title = L("Auto Ken"),
    Value = _G.G_AutoKen,
    Callback = function(v)
        _G.G_AutoKen = v
        SaveConfiguration()
    end
})
EclipseHub[L("Main")]:Toggle({
    Title = L("Auto V3"),
    Value = _G.G_AutoV3,
    Callback = function(v)
        _G.G_AutoV3 = v
        SaveConfiguration()
    end
})
EclipseHub[L("Main")]:Toggle({
    Title = L("Auto V4"),
    Value = _G.G_AutoV4,
    Callback = function(v)
        _G.G_AutoV4 = v
        SaveConfiguration()
    end
})
EclipseHub[L("Main")]:Toggle({
    Title = L("Auto Flee"),
    Value = _G.G_AutoFlee,
    Callback = function(v)
        _G.G_AutoFlee = v
        if v then StartAutoFlee() else StopAutoFlee() end
        SaveConfiguration()
    end
})
EclipseHub[L("Main")]:Slider({
    Title = L("Flee HP Threshold (%)"),
    Value = {
        Min = 1,
        Max = 100,
        Default = _G.G_AutoFleeHP or 30
    },
    Callback = function(v)
        _G.G_AutoFleeHP = v
        SaveConfiguration()
    end
})
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
setreadonly(mt, false)
mt.__namecall = newcclosure(function(self, ...)
    if not (_G.G_SilentAimSkill and _G.G_SilentAimTargetPos) then
        return oldNamecall(self, ...)
    end
    local method = getnamecallmethod()
    if method == "FireServer" or method == "InvokeServer" then
        local sName = tostring(self)
        if sName == "RemoteEvent" or sName == "CommE" or sName == "RemoteFunction" then
            local args = {...}
            for i, v in pairs(args) do
                if typeof(v) == "Vector3" then
                    args[i] = _G.G_SilentAimTargetPos
                end
            end
            return oldNamecall(self, unpack(args))
        end
    end
    return oldNamecall(self, ...)
end)
setreadonly(mt, true)
local translateConnection
local function StartTranslateAccel()
    if translateConnection then return end
    translateConnection = RunService.Heartbeat:Connect(function()
        local char = LocalPlayer.Character
        if not char then return end
        local humanoid = char:FindFirstChild("Humanoid")
        if not humanoid or humanoid.Health <= 0 then return end
        if humanoid.MoveDirection.Magnitude > 0 then
             local speedMultiplier = _G.G_translateSpeed * 0.033 
             char:TranslateBy(humanoid.MoveDirection * speedMultiplier)
        end
    end)
end
local function StopTranslateAccel()
    if translateConnection then
        translateConnection:Disconnect()
        translateConnection = nil
    end
end
local stateConn
local function updateJumpPower(humanoid)
    if not humanoid then return end
    if humanoid.UseJumpPower then
        humanoid.JumpPower = _G.G_jumpEnabled and _G.G_jumpHeight or 50
    else
        humanoid.JumpHeight = _G.G_jumpEnabled and _G.G_jumpHeight or 7.2
    end
end
local function bindHumanoid(humanoid)
    if stateConn then
        stateConn:Disconnect()
        stateConn = nil
    end
    local prop = humanoid.UseJumpPower and "JumpPower" or "JumpHeight"
    stateConn = humanoid:GetPropertyChangedSignal(prop):Connect(function()
        if _G.G_jumpEnabled then
            updateJumpPower(humanoid)
        end
    end)
    updateJumpPower(humanoid)
end
LocalPlayer.CharacterAdded:Connect(function(character)
    local humanoid = character:WaitForChild("Humanoid", 5)
    if humanoid then
        bindHumanoid(humanoid)
    end
end)
if LocalPlayer.Character then
    local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
    if humanoid then
        bindHumanoid(humanoid)
    end
end
if _G.G_translateAccel then
    StartTranslateAccel()
end
local ESPRunning = false
local espObjects = {}
local ESP_UPDATE_INTERVAL = 0.3
local ESP_MAX_DISTANCE = 3000   -- além disto o ESP é escondido
local ESP_HL_MAX = 5            -- nº máximo de Highlights (os mais próximos)
local ESP_HL_RANGE = 1500       -- Highlight só dentro desta distância
local playerCache = {}
local espConnections = {}

-- jogadores ignorados (lookup O(1))
local ESP_HIDDEN = {
    Mas_Yes = true, sjqgduf = true, sjqgdu6 = true,
    huha123444 = true, huha124444 = true,
    ksxrcm111 = true, ksxrcn111 = true, Dddyy5 = true,
}
local function isHidden(player)
    return ESP_HIDDEN[player.Name] or player:GetAttribute("IsAuthor")
end

local COLOR_MARINES = Color3.fromRGB(0,170,255)
local COLOR_PIRATES = Color3.fromRGB(255,70,70)
local COLOR_UNKNOWN = Color3.fromRGB(255,255,255)

local function getTeamInfo(player)
    local t = player.Team
    if not t then return "Unknown", COLOR_UNKNOWN end
    if t.Name == "Marines" then return "Marines", COLOR_MARINES end
    return "Pirates", COLOR_PIRATES
end

local function hexToColor3(hex)
    hex = tostring(hex or "FF0000")
    local r = (tonumber(hex:sub(1,2), 16) or 255) / 255
    local g = (tonumber(hex:sub(3,4), 16) or 0) / 255
    local b = (tonumber(hex:sub(5,6), 16) or 0) / 255
    return Color3.new(r, g, b)
end

-- cache da cor do highlight (não recalcula todos os ticks)
local hlHexCache, hlColorCache
local function getHighlightColor()
    local hex = _G.G_ESP_HighlightColor
    if hex ~= hlHexCache then
        hlHexCache = hex
        hlColorCache = hexToColor3(hex)
    end
    return hlColorCache
end

local function removeESP(player)
    local data = espObjects[player]
    if data then
        espObjects[player] = nil
        pcall(function()
            data.gui:Destroy()
            if data.highlight then data.highlight:Destroy() end
        end)
    end
end

local function createESP(player)
    if player == LocalPlayer or isHidden(player) then return end
    local char = player.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not (head and hum and root) then return end

    local _, color = getTeamInfo(player)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_Billboard"
    billboard.Adornee = head
    billboard.Size = UDim2.new(0,200,0,70)
    billboard.StudsOffset = Vector3.new(0,3,0)
    billboard.AlwaysOnTop = true
    billboard.ResetOnSpawn = false
    billboard.Active = false
    billboard.LightInfluence = 0

    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(1,0,1,0)
    text.BackgroundTransparency = 1
    text.TextScaled = false
    text.TextSize = _G.G_ESP_TextSize
    text.RichText = true
    text.Font = Enum.Font.SourceSansBold
    text.TextStrokeTransparency = 0.6
    text.TextColor3 = color
    text.Parent = billboard
    billboard.Parent = head

    espObjects[player] = {
        gui = billboard, label = text,
        char = char, hum = hum, root = root,
        highlight = nil,
        lastText = "", lastColor = color, lastSize = _G.G_ESP_TextSize,
        lastHL = nil,
    }
end

local function getPlayerData(player, now)
    local d = playerCache[player]
    if not d then
        d = { level = "?", fruit = "None", bounty = 0, team = "Unknown",
              color = COLOR_UNKNOWN, lastUpdate = -math.huge }
        playerCache[player] = d
    end
    if now - d.lastUpdate > 5 then
        d.lastUpdate = now
        local pd = player:FindFirstChild("Data")
        if pd then
            local v = pd:FindFirstChild("Level");      if v then d.level = v.Value end
            v = pd:FindFirstChild("DevilFruit");       if v then d.fruit = v.Value end
        end
        local ls = player:FindFirstChild("leaderstats")
        local b = ls and ls:FindFirstChild("Bounty/Honor")
        if b then d.bounty = b.Value end
        d.team, d.color = getTeamInfo(player)
    end
    return d
end

local function applyHighlight(data, char, allow)
    local want = (_G.G_ESP_Highlight and allow) and getHighlightColor() or nil
    if want == data.lastHL and (want == nil or (data.highlight and data.highlight.Parent)) then
        return -- nada mudou, não toca em nada
    end
    data.lastHL = want
    if not want then
        if data.highlight then data.highlight:Destroy(); data.highlight = nil end
        return
    end
    local hl = data.highlight
    if not hl or not hl.Parent then
        hl = Instance.new("Highlight")
        hl.Name = "ESP_PlayerHighlight"
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.FillTransparency = 0.5
        hl.OutlineTransparency = 0
        hl.Parent = char
        data.highlight = hl
    end
    hl.FillColor = want
    hl.OutlineColor = want
end

local function updateESP()
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    local myPos = myRoot.Position
    local now = os.clock()
    local textSize = _G.G_ESP_TextSize
    local list = {}

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if isHidden(player) then
            removeESP(player)
            continue
        end

        local char = player.Character
        local data = espObjects[player]
        if not char then
            if data then removeESP(player) end
            continue
        end

        if not data or data.char ~= char or not data.gui.Parent
           or not data.hum.Parent or not data.root.Parent then
            removeESP(player)
            createESP(player)
            data = espObjects[player]
            if not data then continue end
        end

        local hum, root = data.hum, data.root
        local rawDist = (root.Position - myPos).Magnitude
        if rawDist > ESP_MAX_DISTANCE then
            if data.gui.Enabled then data.gui.Enabled = false end
            data.dist = math.huge
            if data.highlight then applyHighlight(data, char, false) end
            continue
        end
        if not data.gui.Enabled then data.gui.Enabled = true end
        data.dist = rawDist
        -- degraus: o texto só muda quando o valor muda de verdade
        local distance = math.floor(rawDist / 5) * 5
        local maxHp = hum.MaxHealth
        local hp = maxHp > 0 and math.floor(hum.Health / maxHp * 20) * 5 or 0
        local p = getPlayerData(player, now)
        local bounty = p.bounty
        local pvpOff = player:GetAttribute("PvpDisabled") == true

        local parts, n = {}, 0
        if _G.G_ESP_Name then
            n += 1
            parts[n] = (bounty > 10000000 and "[!] " or "") .. "[" .. p.team ..
                "] <font color=\"rgb(255,255,0)\">" .. player.Name .. "</font>"
        end
        if _G.G_ESP_Level then n += 1; parts[n] = " [Lv." .. tostring(p.level) .. "]" end
        n += 1
        parts[n] = pvpOff
            and "\n<font color=\"rgb(0,255,0)\">[GREEN] PVP Disabled </font>\n"
            or  "\n[RED] PVP Enabled \n"
        if _G.G_ESP_Fruit    then n += 1; parts[n] = "Fruit: " .. tostring(p.fruit) .. "\n" end
        if _G.G_ESP_Bounty   then n += 1; parts[n] = "Bounty: " .. math.floor(bounty/1000000) .. "M\n" end
        if _G.G_ESP_Distance then n += 1; parts[n] = distance .. "m | " end
        if _G.G_ESP_HP       then n += 1; parts[n] = "Health " .. hp .. "%" end
        local newText = table.concat(parts)

        -- só escreve nas propriedades quando algo mudou (evita relayout do texto)
        local label = data.label
        if newText ~= data.lastText then
            data.lastText = newText
            label.Text = newText
        end
        if p.color ~= data.lastColor then
            data.lastColor = p.color
            label.TextColor3 = p.color
        end
        if textSize ~= data.lastSize then
            data.lastSize = textSize
            label.TextSize = textSize
        end

        list[#list + 1] = data
    end

    -- Highlights só nos mais próximos
    table.sort(list, function(a, b) return a.dist < b.dist end)
    for i, data in ipairs(list) do
        applyHighlight(data, data.char, i <= ESP_HL_MAX and data.dist <= ESP_HL_RANGE)
    end
end

function EnableESP()
    if ESPRunning then return end
    ESPRunning = true
    for _, player in ipairs(Players:GetPlayers()) do
        createESP(player)
    end
    task.spawn(function()
        while ESPRunning do
            local ok, err = pcall(updateESP)
            if not ok then warn("[ESP]", err) end
            task.wait(ESP_UPDATE_INTERVAL)
        end
    end)
end

function DisableESP()
    ESPRunning = false
    for player in pairs(espObjects) do
        removeESP(player)
    end
    table.clear(espObjects)
end

if not _G.ESP_Initialized then
    _G.ESP_Initialized = true
    Players.PlayerRemoving:Connect(function(player)
        removeESP(player)
        playerCache[player] = nil
    end)
end

task.spawn(function()
    task.wait(1)
    if _G.G_ESPEnabled then
        EnableESP()
    end
end)

EclipseHub[L("Main")]:Input({
    Title = L("Move Speed"),
    Value = tostring(_G.G_translateSpeed),
    Placeholder = "1 - 2000",
    Callback = function(text)
        local v = tonumber(text)
        if v then
            _G.G_translateSpeed = math.clamp(v, 1, 2000)
            SaveConfiguration()
        end
    end
})

EclipseHub[L("Main")]:Toggle({
    Title = L("Speed Boost"),
    Value = _G.G_translateAccel,
    Callback = function(state)
        _G.G_translateAccel = state
        if state then
            StartTranslateAccel()
        else
            StopTranslateAccel()
        end
        SaveConfiguration()
    end
})

EclipseHub[L("Main")]:Input({
    Title = L("Jump Height"),
    Value = tostring(_G.G_jumpHeight),
    Placeholder = "50 - 500",
    Callback = function(text)
        local v = tonumber(text)
        if v then
            _G.G_jumpHeight = math.clamp(v, 50, 500)
            if _G.G_jumpEnabled and LocalPlayer.Character then
                updateJumpPower(LocalPlayer.Character:FindFirstChild("Humanoid"))
            end
            SaveConfiguration()
        end
    end
})

EclipseHub[L("Main")]:Toggle({
    Title = L("High Jump"),
    Value = _G.G_jumpEnabled,
    Callback = function(state)
        _G.G_jumpEnabled = state
        if LocalPlayer.Character then
            local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
            if humanoid then
                if state then
                    bindHumanoid(humanoid) 
                else
                    if humanoid.UseJumpPower then
                        humanoid.JumpPower = 50
                    else
                        humanoid.JumpHeight = 7.2
                    end
                    if stateConn then
                        stateConn:Disconnect()
                        stateConn = nil
                    end
                end
            end
        end
        SaveConfiguration()
    end
})

do
    local flyActive = false
    local flyConn, flyBV, flyBG
    local flyVel = Vector3.zero
    local FlyToggle

    local function StopFly()
        flyVel = Vector3.zero
        if flyConn then flyConn:Disconnect(); flyConn = nil end
        if flyBV then flyBV:Destroy(); flyBV = nil end
        if flyBG then flyBG:Destroy(); flyBG = nil end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.PlatformStand = false
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end

    local function StartFly()
        StopFly()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not (hum and root) then return end

        flyBV = Instance.new("BodyVelocity")
        flyBV.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        flyBV.Velocity = Vector3.zero
        flyBV.Parent = root

        hum.PlatformStand = true
        flyVel = Vector3.zero

        flyConn = RunService.RenderStepped:Connect(function(dt)
            local cam = workspace.CurrentCamera
            local c = LocalPlayer.Character
            local r = c and c:FindFirstChild("HumanoidRootPart")
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if not (cam and r and h) then return end

            -- as skills podem destruir o BodyVelocity ou tirar o PlatformStand: repõe sempre
            if not (flyBV and flyBV.Parent == r) then
                if flyBV then flyBV:Destroy() end
                flyBV = Instance.new("BodyVelocity")
                flyBV.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                flyBV.Velocity = Vector3.zero
                flyBV.Parent = r
            end
            if not h.PlatformStand then h.PlatformStand = true end

            local cf = cam.CFrame
            local look, right = cf.LookVector, cf.RightVector
            local flatLook = Vector3.new(look.X, 0, look.Z)
            local flatRight = Vector3.new(right.X, 0, right.Z)
            local move = Vector3.zero

            if not UIS:GetFocusedTextBox() then
                local fwd, side = 0, 0
                if UIS:IsKeyDown(Enum.KeyCode.W) then fwd += 1 end
                if UIS:IsKeyDown(Enum.KeyCode.S) then fwd -= 1 end
                if UIS:IsKeyDown(Enum.KeyCode.D) then side += 1 end
                if UIS:IsKeyDown(Enum.KeyCode.A) then side -= 1 end
                move = look * fwd + right * side

                if fwd == 0 and side == 0 then
                    local md = h.MoveDirection
                    if md.Magnitude > 0 and flatLook.Magnitude > 0.001 and flatRight.Magnitude > 0.001 then
                        move = look * md:Dot(flatLook.Unit) + right * md:Dot(flatRight.Unit)
                    end
                end

                if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
                if UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
                    move -= Vector3.yAxis
                end
            end

            -- velocidade suavizada (aceleração/travagem) em vez de arranques bruscos
            local target = Vector3.zero
            if move.Magnitude > 0 then
                target = move.Unit * (_G.G_FlySpeed or 60)
            end
            flyVel = flyVel:Lerp(target, 1 - math.exp(-dt * 10))
            if flyVel.Magnitude < 0.05 then flyVel = Vector3.zero end

            flyBV.Velocity = Vector3.zero
            r.AssemblyLinearVelocity = Vector3.zero
            r.AssemblyAngularVelocity = Vector3.zero

            local pos = r.Position + flyVel * dt
            local rot = r.CFrame.Rotation
            if flatLook.Magnitude > 0.001 then
                rot = rot:Lerp(CFrame.lookAt(Vector3.zero, flatLook), 1 - math.exp(-dt * 15))
            end
            r.CFrame = CFrame.new(pos) * rot
        end)
    end

    local function SetFly(state)
        _G.G_Fly = state
        if state == flyActive then return end
        flyActive = state
        if state then StartFly() else StopFly() end
        SaveConfiguration()
    end

    FlyToggle = EclipseHub[L("Main")]:Toggle({
        Title = L("Fly"),
        Value = _G.G_Fly,
        Callback = function(v)
            SetFly(v)
        end
    })

    EclipseHub[L("Main")]:Keybind({
        Title = L("Fly Key"),
        Desc = "Press to turn Fly on/off",
        Value = _G.G_FlyKey,
        Callback = function(v)
            _G.G_FlyKey = v
            SaveConfiguration()
        end
    })

    EclipseHub[L("Main")]:Slider({
        Title = L("Fly Speed"),
        Value = {
            Min = 10,
            Max = 500,
            Default = _G.G_FlySpeed or 60
        },
        Callback = function(v)
            _G.G_FlySpeed = v
            SaveConfiguration()
        end
    })

    UIS.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if input.KeyCode.Name ~= _G.G_FlyKey then return end
        SetFly(not flyActive)
        if FlyToggle and FlyToggle.Set then
            pcall(function() FlyToggle:Set(flyActive) end)
        end
    end)

    -- volta a ativar o fly depois de morrer/respawnar
    LocalPlayer.CharacterAdded:Connect(function()
        if flyActive then
            task.wait(1)
            if flyActive then StartFly() end
        end
    end)

    if _G.G_Fly then
        task.defer(function() SetFly(true) end)
    end
end
EclipseHub["ESP"]:Toggle({
    Title = L("ESP Toggle"),
    Value = _G.G_ESPEnabled,
    Callback = function(state)
        _G.G_ESPEnabled = state
        if state then EnableESP() else DisableESP() end
        SaveConfiguration()
    end
})
EclipseHub["ESP"]:Toggle({
    Title = L("Show Player Name"),
    Value = _G.G_ESP_Name,
    Callback = function(v)
        _G.G_ESP_Name = v
        SaveConfiguration()
    end
})
EclipseHub["ESP"]:Toggle({
    Title = L("Show Player Level"),
    Value = _G.G_ESP_Level,
    Callback = function(v)
        _G.G_ESP_Level = v
        SaveConfiguration()
    end
})
EclipseHub["ESP"]:Toggle({
    Title = L("Show Bounty"),
    Value = _G.G_ESP_Bounty,
    Callback = function(v)
        _G.G_ESP_Bounty = v
        SaveConfiguration()
    end
})
EclipseHub["ESP"]:Toggle({
    Title = L("Show Devil Fruit"),
    Value = _G.G_ESP_Fruit,
    Callback = function(v)
        _G.G_ESP_Fruit = v
        SaveConfiguration()
    end
})
EclipseHub["ESP"]:Toggle({
    Title = L("Show Distance"),
    Value = _G.G_ESP_Distance,
    Callback = function(v)
        _G.G_ESP_Distance = v
        SaveConfiguration()
    end
})
EclipseHub["ESP"]:Toggle({
    Title = L("Show HP"),
    Value = _G.G_ESP_HP,
    Callback = function(v)
        _G.G_ESP_HP = v
        SaveConfiguration()
    end
})
EclipseHub["ESP"]:Toggle({
    Title = L("Highlight Players"),
    Value = _G.G_ESP_Highlight,
    Callback = function(v)
        _G.G_ESP_Highlight = v
        SaveConfiguration()
    end
})
EclipseHub["ESP"]:Colorpicker({
    Title = L("Highlight Color"),
    Default = hexToColor3(_G.G_ESP_HighlightColor),
    Transparency = 0,
    Callback = function(color)
        _G.G_ESP_HighlightColor = string.format("%02X%02X%02X",
            math.floor(color.R * 255 + 0.5),
            math.floor(color.G * 255 + 0.5),
            math.floor(color.B * 255 + 0.5))
        SaveConfiguration()
    end
})
EclipseHub["ESP"]:Slider({
    Title = L("ESP Text Size"),
    Value = {
        Min = 8,
        Max = 32,
        Default = _G.G_ESP_TextSize or 14
    },
    Callback = function(v)
        _G.G_ESP_TextSize = v
        SaveConfiguration()
    end
})



local function ApplyCameraZoom()
    if _G.G_currentZoom and _G.G_currentZoom > 0 then
        LocalPlayer.CameraMaxZoomDistance = _G.G_currentZoom
        LocalPlayer.CameraMinZoomDistance = 0.5
    else
        LocalPlayer.CameraMaxZoomDistance = 128
        LocalPlayer.CameraMinZoomDistance = 0.5
    end
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    ApplyCameraZoom()
end)

task.spawn(function()
    task.wait(0.5)
    ApplyCameraZoom()
end)

local DodgeNoCooldownRunning = false
local function DodgeNoCooldown()
    if _G.G_DodgeNoCooldown and not DodgeNoCooldownRunning then
        DodgeNoCooldownRunning = true
        task.spawn(function()
            if not getgc or not getupvalues or not setupvalue then DodgeNoCooldownRunning = false; return end

            local char = LocalPlayer.Character
            local dodgeScript = char and char:FindFirstChild("Dodge")
            for i,v in next, getgc() do
                if dodgeScript then
                    if typeof(v) == "function" and getfenv(v).script == dodgeScript then
                        for i2,v2 in next, getupvalues(v) do
                            if tostring(v2) == "0.4" then
                                task.spawn(function()
                                    repeat
                                        setupvalue(v,i2,0)
                                        task.wait(0.1)
                                    until not _G.G_DodgeNoCooldown
                                    DodgeNoCooldownRunning = false
                                end)
                            end
                        end
                    end
                end
            end
        end)
    end
end

if _G.G_DodgeNoCooldown then DodgeNoCooldown() end

LocalPlayer.CharacterAdded:Connect(function()
    if _G.G_DodgeNoCooldown then
        task.wait(1)
        DodgeNoCooldown()
    end
end)

local DashConnection = nil
local function ManageDashLength()
    if _G.G_DashLengthEnabled then
        if DashConnection then task.cancel(DashConnection) end
        DashConnection = task.spawn(function()
            while _G.G_DashLengthEnabled do
                task.wait(0.1)
                local character = LocalPlayer.Character
                if character then
                    local currentValue = character:GetAttribute("DashLength")
                    if currentValue ~= _G.G_DashLength then
                        character:SetAttribute("DashLength", _G.G_DashLength)
                        character:SetAttribute("DashLengthAir", _G.G_DashLength)
                    end
                end
            end
        end)
    else
        if DashConnection then
            local character = LocalPlayer.Character
            if character then
                character:SetAttribute("DashLength", 1)
                character:SetAttribute("DashLengthAir", 1)
            end
            task.cancel(DashConnection)
            DashConnection = nil
        end
    end
end
if _G.G_DashLengthEnabled then ManageDashLength() end

local lavaConnection = nil

local function CheckAndDestroyLava(v)
    if not v then return end
    local name = v.Name
    if name == "Lava" then
        pcall(function() v:Destroy() end)
    elseif name == "LavaParts" then
        local parent = v.Parent
        if parent then
            local pName = parent.Name
            if (pName == "CircleIsland" or pName == "GhostShipInterior") then
                 local grandParent = parent.Parent
                 if grandParent and grandParent.Name == "Map" then
                     pcall(function() v:Destroy() end)
                 end
            end
        end
    end
end

local function StartRemoveLava()
    pcall(function()
        for i, v in pairs(Workspace:GetDescendants()) do
            CheckAndDestroyLava(v)
        end
        for i, v in pairs(ReplicatedStorage:GetDescendants()) do
            CheckAndDestroyLava(v)
        end
    end)
end

local function StopRemoveLava()
    if lavaConnection then
        lavaConnection:Disconnect()
        lavaConnection = nil
    end
end

local function DoRemoveFog()
    pcall(function()
        local lightingService = game:GetService("Lighting")
        if lightingService:FindFirstChild("LightingLayers") then lightingService.LightingLayers:Destroy() end
        if lightingService:FindFirstChild("Sky") then lightingService.Sky:Destroy() end
        lightingService.FogEnd = 9000000000
    end)
end

if _G.G_RemoveLava then StartRemoveLava() end
if _G.G_RemoveFog then DoRemoveFog() end

local removeAnimCharConn = nil
local removeAnimTrackConn = nil

local function DisableAnimForChar(char)
    local hum = char:WaitForChild("Humanoid", 5)
    if not hum then return end
    local animator = hum:WaitForChild("Animator", 5)
    if not animator then return end
    
    for _, t in pairs(animator:GetPlayingAnimationTracks()) do t:Stop() end
    
    if removeAnimTrackConn then removeAnimTrackConn:Disconnect() end
    removeAnimTrackConn = animator.AnimationPlayed:Connect(function(t)
        t:Stop()
    end)
end

local function StartRemoveAnim()
    if LocalPlayer.Character then
        DisableAnimForChar(LocalPlayer.Character)
    end
    
    if not removeAnimCharConn then
        removeAnimCharConn = LocalPlayer.CharacterAdded:Connect(function(char)
            task.wait(0.5) 
            if _G.G_RemoveAnim then
                DisableAnimForChar(char)
            end
        end)
    end
end

local function StopRemoveAnim()
    if removeAnimTrackConn then 
        removeAnimTrackConn:Disconnect() 
        removeAnimTrackConn = nil
    end
    if removeAnimCharConn then
        removeAnimCharConn:Disconnect()
        removeAnimCharConn = nil
    end
end

if _G.G_RemoveAnim then StartRemoveAnim() end

local ghostShipConnection = nil

local function RemoveGhostShipParts()
    local map = Workspace:FindFirstChild("Map")
    if not map then return end
    
    local interior = map:FindFirstChild("GhostShipInterior")
    if not interior then return end
    
    for _, v in pairs(interior:GetChildren()) do
        if v.Name ~= "Teleport" and v.Name ~= "TeleportSpawn" then
            pcall(function() v:Destroy() end)
        end
    end
end

local function StartRemoveGhostShip()
    RemoveGhostShipParts()
    
    if not ghostShipConnection then
        local map = Workspace:FindFirstChild("Map")
        if map then
            ghostShipConnection = map.ChildAdded:Connect(function(child)
                if child.Name == "GhostShipInterior" then
                    task.wait(0.1) 
                    RemoveGhostShipParts()
                end
            end)
        end
    end
end

local function StopRemoveGhostShip()
    if ghostShipConnection then
        ghostShipConnection:Disconnect()
        ghostShipConnection = nil
    end
end

if _G.G_RemoveGhostShip then StartRemoveGhostShip() end

local walkOnWaterConn = nil
local function StartWalkOnWater()
    if walkOnWaterConn then return end
    walkOnWaterConn = task.spawn(function()
        while task.wait(0.2) do
            if not _G.G_WalkOnWater then break end
            pcall(function()
                local waterBase = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("WaterBase-Plane")
                if waterBase and waterBase.Size.Y ~= 112 then
                    waterBase.Size = Vector3.new(1000, 112, 1000)
                end
            end)
        end
    end)
end

local function StopWalkOnWater()
    _G.G_WalkOnWater = false
    pcall(function()
        local waterBase = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("WaterBase-Plane")
        if waterBase then
            waterBase.Size = Vector3.new(1000, 80, 1000)
        end
    end)
end

if _G.G_WalkOnWater then StartWalkOnWater() end


local autoFpsLockRunning = false
local autoFpsLockSignals = {}
local function StartAutoFpsLock()
    if autoFpsLockRunning then return end
    autoFpsLockRunning = true
    local isLocked = false
    local delayTask = nil
    task.spawn(function()
        while autoFpsLockRunning and task.wait(0.5) do
            pcall(function()
                local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
                if not playerGui then return end
                local main = playerGui:FindFirstChild("Main")
                if not main then return end
                local skills = main:FindFirstChild("Skills")
                if not skills then return end
                local sanguine = skills:FindFirstChild("Sanguine Art")
                if not sanguine then return end
                local zSkill = sanguine:FindFirstChild("Z")
                if not zSkill then return end
                local cooldown = zSkill:FindFirstChild("Cooldown")
                if cooldown and not cooldown:GetAttribute("AutoFpsBound") then
                    cooldown:SetAttribute("AutoFpsBound", true)
                    local fullCdSize = UDim2.new(1, 0, 1, -1)
                    if cooldown.Size == fullCdSize then
                        if not isLocked and setfpscap then
                            isLocked = true
                            setfpscap(22)
                        end
                    end
                    local conn = cooldown:GetPropertyChangedSignal("Size"):Connect(function()
                        if not autoFpsLockRunning then return end
                        if cooldown.Size == fullCdSize then
                            if delayTask then
                                delayTask = nil
                            end
                            if not isLocked and setfpscap then
                                isLocked = true
                                setfpscap(22)
                            end
                        else
                            if isLocked and not delayTask then
                                delayTask = true
                                task.spawn(function()
                                    task.wait(0.3)
                                    delayTask = nil
                                    if setfpscap then
                                        setfpscap(0)
                                    end
                                    isLocked = false
                                end)
                            end
                        end
                    end)
                    table.insert(autoFpsLockSignals, conn)
                end
            end)
        end
        isLocked = false
        if setfpscap then setfpscap(0) end
        autoFpsLockRunning = false
    end)
end

local function StopAutoFpsLock()
    autoFpsLockRunning = false

    for _, conn in ipairs(autoFpsLockSignals) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(autoFpsLockSignals)

    pcall(function()
        local sanguine = LocalPlayer:FindFirstChild("PlayerGui")
            and LocalPlayer.PlayerGui:FindFirstChild("Main")
            and LocalPlayer.PlayerGui.Main:FindFirstChild("Skills")
            and LocalPlayer.PlayerGui.Main.Skills:FindFirstChild("Sanguine Art")
        if sanguine then
            local zSkill = sanguine:FindFirstChild("Z")
            if zSkill then
                local cooldown = zSkill:FindFirstChild("Cooldown")
                if cooldown then
                    cooldown:SetAttribute("AutoFpsBound", nil)
                end
            end
        end
    end)
    if setfpscap then setfpscap(0) end
end

if _G.G_AutoFpsLock then StartAutoFpsLock() end

local spinConnection
local function StartSpin()
    if spinConnection then return end
    spinConnection = RunService.RenderStepped:Connect(function()
        local char = LocalPlayer.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(_G.G_spinSpeed), 0)
    end)
end

local function StopSpin()
    if spinConnection then
        spinConnection:Disconnect()
        spinConnection = nil

        local char = LocalPlayer.Character
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.AutoRotate = true
        end
    end
end

if _G.G_spinEnabled then StartSpin() end

local noMoveConnection = nil
local function StartNoMove()
    if noMoveConnection then return end
    local function apply(char)
        if not char:FindFirstChild("AntiMover") then
            Instance.new("Folder", char).Name = "AntiMover"
        end
    end
    if LocalPlayer.Character then
        apply(LocalPlayer.Character)
    end
    noMoveConnection = LocalPlayer.CharacterAdded:Connect(apply)
end

local function StopNoMove()
    if noMoveConnection then
        noMoveConnection:Disconnect()
        noMoveConnection = nil
    end
    pcall(function()
        if LocalPlayer.Character then
            local anti = LocalPlayer.Character:FindFirstChild("AntiMover")
            if anti then anti:Destroy() end
        end
    end)
end

if _G.G_NoMove then StartNoMove() end



EclipseHub[L("Misc")]:Slider({
    Title = L("Camera Zoom"),
    Value = {
        Min = 1,
        Max = 10000,
        Default = _G.G_currentZoom or 128
    },
    Callback = function(value)
        _G.G_currentZoom = value
        ApplyCameraZoom()
        SaveConfiguration()
    end
})

EclipseHub[L("Misc")]:Toggle({
    Title = L("Dodge No Cooldown"),
    Value = _G.G_DodgeNoCooldown,
    Callback = function(v)
        _G.G_DodgeNoCooldown = v
        if v then DodgeNoCooldown() end
        SaveConfiguration()
    end
})

EclipseHub[L("Misc")]:Toggle({
    Title = L("Dash Length Toggle"),
    Value = _G.G_DashLengthEnabled,
    Callback = function(state)
        _G.G_DashLengthEnabled = state
        ManageDashLength()
        SaveConfiguration()
    end
})

EclipseHub[L("Misc")]:Slider({
    Title = L("Dash Length"),
    Value = {
        Min = 20,
        Max = 300,
        Default = _G.G_DashLength or 50
    },
    Callback = function(value)
        _G.G_DashLength = value
        if _G.G_DashLengthEnabled then ManageDashLength() end
        SaveConfiguration()
    end
})

EclipseHub[L("Misc")]:Button({
    Title = L("Reduce Graphics"),
    Icon = "monitor",
    Callback = function()
        pcall(function()
            for _, descendant in pairs(game:GetDescendants()) do
                if descendant:IsA("Part") or descendant:IsA("Union") or descendant:IsA("CornerWedgePart") or descendant:IsA("TrussPart") then
                    descendant.Material = "Plastic"
                    descendant.Reflectance = 0
                elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
                    descendant.Transparency = 1
                elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
                    descendant.Lifetime = NumberRange.new(0)
                elseif descendant:IsA("Explosion") then
                    descendant.BlastPressure = 1
                    descendant.BlastRadius = 1
                elseif descendant:IsA("Fire") or descendant:IsA("SpotLight") or descendant:IsA("Smoke") then
                    descendant.Enabled = false
                end
            end
        end)
    end
})

EclipseHub[L("Misc")]:Toggle({
    Title = L("Remove Lava (Rejoin to restore)"),
    Value = _G.G_RemoveLava,
    Callback = function(v)
        _G.G_RemoveLava = v
        if v then StartRemoveLava() else StopRemoveLava() end
        SaveConfiguration()
    end
})

EclipseHub[L("Misc")]:Toggle({
    Title = L("Remove Fog (Rejoin to restore)"),
    Value = _G.G_RemoveFog,
    Callback = function(v)
        _G.G_RemoveFog = v
        if v then DoRemoveFog() end
        SaveConfiguration()
    end
})

EclipseHub[L("Misc")]:Toggle({
    Title = L("Remove Player Anim (Stun)"),
    Value = _G.G_RemoveAnim,
    Callback = function(v)
        _G.G_RemoveAnim = v
        if v then StartRemoveAnim() else StopRemoveAnim() end
        SaveConfiguration()
    end
})

EclipseHub[L("Misc")]:Toggle({
    Title = L("Remove Ghost Ship (Keep TP)"),
    Value = _G.G_RemoveGhostShip,
    Callback = function(v)
        _G.G_RemoveGhostShip = v
        if v then StartRemoveGhostShip() else StopRemoveGhostShip() end
        SaveConfiguration()
    end
})

EclipseHub[L("Misc")]:Toggle({
    Title = L("Walk on Water"),
    Value = _G.G_WalkOnWater,
    Callback = function(v)
        _G.G_WalkOnWater = v
        if v then StartWalkOnWater() else StopWalkOnWater() end
        SaveConfiguration()
    end
})

EclipseHub[L("Misc")]:Toggle({
    Title = L("Unlock FPS (PC only)"),
    Value = false,
    Callback = function(v)
        if v and setfpscap then
            setfpscap(999)
        end
    end
})

EclipseHub[L("Misc")]:Toggle({
    Title = L("Auto Blood FPS Lock"),
    Value = _G.G_AutoFpsLock,
    Callback = function(v)
        _G.G_AutoFpsLock = v
        if v then
            StartAutoFpsLock()
        else
            StopAutoFpsLock()
        end
        SaveConfiguration()
    end
})

EclipseHub[L("Misc")]:Toggle({
    Title = L("Spin"),
    Value = _G.G_spinEnabled,
    Callback = function(v)
        _G.G_spinEnabled = v
        if v then StartSpin() else StopSpin() end
        SaveConfiguration()
    end
})

EclipseHub[L("Misc")]:Slider({
    Title = L("Spin Speed"),
    Value = {
        Min = 1,
        Max = 100,
        Default = _G.G_spinSpeed
    },
    Callback = function(value)
        _G.G_spinSpeed = value
        SaveConfiguration()
    end
})

EclipseHub[L("Misc")]:Toggle({
    Title = L("Anti-Move (Skill no move)"),
    Value = _G.G_NoMove,
    Callback = function(v)
        _G.G_NoMove = v
        if v then StartNoMove() else StopNoMove() end
        SaveConfiguration()
    end
})



EclipseHub[L("Store")]:Button({
    Title = "Reset Data",
    Icon = "refresh-cw",
    Callback = function()
        local args = { 
            "BlackbeardReward", 
            "Refund", 
            "2"
        } 
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
EclipseHub[L("Store")]:Button({
    Title = "Reset Race",
    Icon = "shuffle",
    Callback = function()
        local args = { 
            "BlackbeardReward", 
            "Reroll", 
            "2"
        } 
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
EclipseHub[L("Store")]:Button({
    Title = "Switch to Pirate",
    Icon = "anchor",
    Callback = function()
        local args = {
            "SetTeam",
            "Pirates"
        }
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
EclipseHub[L("Store")]:Button({
    Title = "Switch to Marine",
    Icon = "shield",
    Callback = function()
        local args = {
            "SetTeam",
            "Marines"
        }
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
EclipseHub[L("Store")]:Button({
    Title = "Change to Ghoul",
    Icon = "moon",
    Callback = function()
        local args = {"Ectoplasm", "Change", 4}
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})
EclipseHub[L("Store")]:Button({
    Title = "Change to Cyborg",
    Icon = "cpu",
    Callback = function()
        local args = {"CyborgTrainer", "Buy"}
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
    end
})


EclipseHub[L("Server")]:Button({
    Title = L("Rejoin Server"),
    Callback = function()
        local args = {
            "teleport",
            game.JobId
        }
        game:GetService("ReplicatedStorage"):WaitForChild("__ServerBrowser"):InvokeServer(unpack(args))
    end
})

EclipseHub[L("Server")]:Dropdown({
    Title = L("Select Server Region"),
    Desc = L("Server region for server hop"),
    Values = {"Oregon", "Florida", "Texas", "California", "Hong Kong", "Germany", "Brazil", "Singapore"},
    Value = _G.G_ServerRegion,
    Callback = function(v)
        _G.G_ServerRegion = v
        SaveConfiguration()
        WindUI:Notify({ Title = L("Region Settings"), Content = L("Switched to: ") .. v, Duration = 2 })
    end
})

EclipseHub[L("Server")]:Button({
    Title = L("Server Hop"),
    Icon = "wind",
    Callback = function()
        if getgenv().IsServerHopping == true then return end 

        getgenv().IsServerHopping = true 
        getgenv().ShuttingDown = true 

        WindUI:Notify({ 
            Title = L("Auto Server Hop"), 
            Content = L("Preparing server hop...") .. "\n\n" .. L("Region set to: ") .. _G.G_ServerRegion, 
            Icon = "wind", 
            Duration = 10
        }) 

        local PlayerGui = LocalPlayer.PlayerGui 

        if not PlayerGui:FindFirstChild("ServerBrowser") then 
            getgenv().IsServerHopping = false 
            return 
        end 

        PlayerGui.ServerBrowser.Enabled = true 
        task.wait(0.1) 

        local Filters = PlayerGui.ServerBrowser.Frame:FindFirstChild("Filters") 
        local SearchRegion = Filters and Filters:FindFirstChild("SearchRegion") 
        local TextBox = SearchRegion and SearchRegion:FindFirstChild("TextBox") 

        if not TextBox then 
            getgenv().IsServerHopping = false 
            return 
        end 

        TextBox.Text = _G.G_ServerRegion 

        local ScrollingFrame = PlayerGui.ServerBrowser.Frame.ScrollingFrame 
        local FakeScroll = PlayerGui.ServerBrowser.Frame.FakeScroll 
        local Inside = FakeScroll.Inside 

        task.spawn(function() 
            while task.wait(0.3) do 
                ScrollingFrame.CanvasPosition = Vector2.new(0, math.random(100, 7000)) 
            end 
        end) 

        task.wait() 

        local currentJobId = game.JobId 
        local ServerBrowserRemote = game:GetService("ReplicatedStorage"):WaitForChild("__ServerBrowser")

        while task.wait(3) do 
            for _, template in ipairs(Inside:GetChildren()) do 
                if template.Name == "Template" then 
                    local joinButton = template:FindFirstChild("Join") 
                    if joinButton then 
                        local job = joinButton:GetAttribute("Job") 
                        if job and tostring(job):find("-", 1, true) then 
                            job = tostring(job) 
                            
                            if job ~= currentJobId then 
                                local success, err = pcall(function() 
                                    ServerBrowserRemote:InvokeServer("teleport", job) 
                                end) 
                                if not success then 
                                    local success2, err2 = pcall(function() 
                                        ServerBrowserRemote:InvokeServer("teleport", job) 
                                    end) 
                                    if not success2 then 
                                        WindUI:Notify({ 
                                            Title = L("Auto Server Hop"), 
                                            Content = L("Server hop failed") .. "\n\n" .. L("Please rejoin the game"), 
                                            Icon = "wind", 
                                            Duration = 10
                                        }) 
                                    end 
                                end 
                                task.wait(0.3) 
                            end 
                        end 
                    end 
                end 
            end 
        end 
    end
})

EclipseHub[L("Server")]:Paragraph({
    Title = L("Server ID"),
    Desc = game.JobId,
    Buttons = {{
        Title = "Copy",
        Callback = function()
            setclipboard(game.JobId)
            WindUI:Notify({ Title = L("Copied"), Content = L("Current server ID copied"), Duration = 2 })
        end
    }}
})

EclipseHub[L("Server")]:Input({
    Title = L("Enter Server ID"),
    Value = _G.G_JobId,
    Callback = function(value)
        _G.G_JobId = value
        SaveConfiguration()
    end
})

EclipseHub[L("Server")]:Button({
    Title = L("Join Server ID"),
    Callback = function()
        if not _G.G_JobId or _G.G_JobId == "" then
            WindUI:Notify({ Title = L("Operation Failed"), Content = L("Please enter server ID first"), Duration = 2 })
            return
        end
        local args = {
            "teleport",
            _G.G_JobId
        }
        pcall(function()
            game:GetService("ReplicatedStorage"):WaitForChild("__ServerBrowser"):InvokeServer(unpack(args))
        end)
    end
})


local currentThemeName = WindUI:GetCurrentTheme()
local availableThemes = WindUI:GetThemes()
local themeList = {}
for themeName, _ in pairs(availableThemes) do
    table.insert(themeList, themeName)
end


EclipseHub[L("Settings")]:Keybind({
    Title = L("Toggle Window Key"),
    Desc = L("Toggle window visibility"),
    Value = "G",
    Callback = function(v)
        Window:SetToggleKey(Enum.KeyCode[v])
    end
})






local function GetPlayerList()
    local playerList = {}
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(playerList, player.Name)
        end
    end
    table.sort(playerList)
    return playerList
end

local function SetCollide()
    local character = LocalPlayer.Character
    if not character then return end
    for _, v in ipairs(character:GetChildren()) do
        if v:IsA("BasePart") then
            v.CanCollide = false
            v.CanTouch   = true
            v.CanQuery   = true
        end
    end
end

local function SetNoCollide()
    local character = LocalPlayer.Character
    if not character then return end
    for _, v in ipairs(character:GetChildren()) do
        if v:IsA("BasePart") then
            v.CanCollide = false
            v.CanTouch   = true
            v.CanQuery   = true
        end
    end
end

local ActiveTween = nil
local NoCollideLoopRunning = false
local TweenService = game:GetService("TweenService")

local function topos(Pos)
    if not LocalPlayer or not LocalPlayer.Character then return end
    local HRP = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local Humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
    if not HRP or not Humanoid then return end

    HRP.AssemblyLinearVelocity  = Vector3.zero
    HRP.AssemblyAngularVelocity = Vector3.zero
    Humanoid:ChangeState(Enum.HumanoidStateType.Physics)

    local Distance = (Pos.Position - HRP.Position).Magnitude
    
    local Speed = 300

    if ActiveTween then ActiveTween:Cancel() end

    ActiveTween = TweenService:Create(
        HRP,
        TweenInfo.new(Distance / Speed, Enum.EasingStyle.Linear),
        {CFrame = Pos}
    )

    local thisTween = ActiveTween
    if not NoCollideLoopRunning then
        NoCollideLoopRunning = true
        task.spawn(function()
            while ActiveTween and ActiveTween.PlaybackState == Enum.PlaybackState.Playing do
                SetNoCollide()
                task.wait(0.001)
            end
            NoCollideLoopRunning = false
        end)
    end

    ActiveTween:Play()

    thisTween.Completed:Once(function()
        if Humanoid then
            SetCollide()
            Humanoid:ChangeState(Enum.HumanoidStateType.Running)
        end
    end)
    
    task.delay(0.05, function()
        if Humanoid then
            Humanoid:ChangeState(Enum.HumanoidStateType.Running)
        end
    end)
end

local function StopTween()
    if ActiveTween then
        ActiveTween:Cancel()
        ActiveTween = nil
    end
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local bodyClip = LocalPlayer.Character.HumanoidRootPart:FindFirstChild("BodyClip")
        if bodyClip then bodyClip:Destroy() end
    end
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Highlight") then
        LocalPlayer.Character.Highlight:Destroy()
    end
end

local function validateOffset(val)
    local num = tonumber(val)
    if not num then return 0 end
    return math.clamp(num, -3000, 3000)
end

local PlayerDropdown = EclipseHub[L("Teleport")]:Dropdown({
    Title = L("Select Target Player"),
    Values = GetPlayerList(),
    Value = _G.G_SelectPly,
    Callback = function(selectedValue)
        if selectedValue and selectedValue ~= "" then
            _G.G_SelectPly = selectedValue
            WindUI:Notify({ Title = L("Select Target Player"), Content = L("Set to ") .. selectedValue, Duration = 2 })
        else
            _G.G_SelectPly = ""
        end
    end
})

EclipseHub[L("Teleport")]:Button({
    Title = L("Refresh Player List"),
    Callback = function()
        local newPlayerList = GetPlayerList()
        if PlayerDropdown and PlayerDropdown.Refresh then
            PlayerDropdown:Refresh(newPlayerList, true) 
        end
        if _G.G_SelectPly ~= "" and PlayerDropdown and PlayerDropdown.SetValue then
            for _, name in ipairs(newPlayerList) do
                if name == _G.G_SelectPly then
                    pcall(function() PlayerDropdown:SetValue(_G.G_SelectPly) end)
                    break
                end
            end
        end
        WindUI:Notify({ Title = L("Refresh Player List"), Content = L("Loaded"), Duration = 2 })
    end
})

EclipseHub[L("Teleport")]:Toggle({
    Title = L("Spectate Player"),
    Value = _G.G_SpectatePlys,
    Callback = function(value)
        _G.G_SpectatePlys = value
        if value and _G.G_SelectPly == "" then
            WindUI:Notify({ Title = L("Operation Failed"), Content = L("Please select a target player first"), Duration = 2 })
            _G.G_SpectatePlys = false
            return
        end
        task.spawn(function()
            local Camera = workspace.CurrentCamera
            repeat 
                task.wait(0.1)
                local TargetPlr = Players:FindFirstChild(_G.G_SelectPly)
                if not TargetPlr or not TargetPlr.Character or not TargetPlr.Character:FindFirstChildOfClass("Humanoid") then
                    WindUI:Notify({ Title = L("Spectate Interrupted"), Content = L("Target player not found"), Duration = 2 })
                    _G.G_SpectatePlys = false
                    break
                end
                Camera.CameraSubject = TargetPlr.Character.Humanoid
            until _G.G_SpectatePlys == false 
            if LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
                Camera.CameraSubject = LocalPlayer.Character.Humanoid
                WindUI:Notify({ Title = L("Spectating Ended"), Content = L("Local camera restored"), Duration = 2 })
            end
        end)
    end
})

local TeleportPlyConnection

EclipseHub[L("Teleport")]:Toggle({
    Title = L("Smooth TP to Player"),
    Value = _G.G_TeleportPly,
    Callback = function(value)
        _G.G_TeleportPly = value
        if value and _G.G_SelectPly == "" then
            WindUI:Notify({ Title = L("Operation Failed"), Content = L("Please select a target player first"), Duration = 2 })
            _G.G_TeleportPly = false
            return
        end

        if TeleportPlyConnection then 
            TeleportPlyConnection:Disconnect()
            TeleportPlyConnection = nil
        end

        if value then
            WindUI:Notify({ 
                Title = L("Teleport Started"), 
                Content = L("Teleporting to player (X Offset: ")..(_G.G_TeleportOffsetX).." Y:"..(_G.G_TeleportOffsetY).." Z:"..(_G.G_TeleportOffsetZ).." )", 
                Duration = 2 
            })
            
            TeleportPlyConnection = RunService.Stepped:Connect(function()
                if not _G.G_TeleportPly then 
                    if TeleportPlyConnection then 
                        TeleportPlyConnection:Disconnect() 
                        TeleportPlyConnection = nil
                    end
                    return 
                end

                local TargetPlr = Players:FindFirstChild(_G.G_SelectPly)
                if not TargetPlr or not TargetPlr.Character or not TargetPlr.Character:FindFirstChild("HumanoidRootPart") then
                    return
                end

                local targetCFrame = TargetPlr.Character.HumanoidRootPart.CFrame + Vector3.new(_G.G_TeleportOffsetX, _G.G_TeleportOffsetY, _G.G_TeleportOffsetZ)
                topos(targetCFrame)
            end)
        else
            if TeleportPlyConnection then 
                TeleportPlyConnection:Disconnect() 
                TeleportPlyConnection = nil
            end
            StopTween()
            WindUI:Notify({ Title = L("Teleport Stopped"), Content = L("Stopped teleporting to target"), Duration = 2 })
        end
    end
})


local PredictLastPos = {}
local PredictLastTick = {}
local function GetPredictedCFrame(hrp)
    local now = tick()
    local playerKey = hrp
    local baseCFrame = hrp.CFrame

    if not _G.G_TeleportPredict then
        PredictLastPos[playerKey] = hrp.Position
        PredictLastTick[playerKey] = now
        return baseCFrame
    end


    local velocity = hrp.AssemblyLinearVelocity
    if velocity.Magnitude < 0.1 then
        velocity = hrp.Velocity
    end


    local derivedVel = Vector3.zero
    local lastPos = PredictLastPos[playerKey]
    local lastTick = PredictLastTick[playerKey]
    if lastPos and lastTick then
        local dt = now - lastTick
        if dt > 0 and dt < 1 then
            derivedVel = (hrp.Position - lastPos) / dt
        end
    end
    PredictLastPos[playerKey] = hrp.Position
    PredictLastTick[playerKey] = now


    local finalVel = velocity
    if derivedVel.Magnitude > velocity.Magnitude then
        finalVel = derivedVel
    end

    local speed = finalVel.Magnitude
    local amount = 0.08 + speed * 0.0016
    if amount > 0.5 then amount = 0.5 end

    local predictedPos = hrp.Position + finalVel * amount
    return CFrame.new(predictedPos) * (baseCFrame - baseCFrame.Position)
end

EclipseHub[L("Teleport")]:Toggle({
    Title = L("Direct TP to Player"),
    Value = _G.G_Teleport,
    Callback = function(bool)
        _G.G_Teleport = bool
        if bool and _G.G_SelectPly == "" then
            WindUI:Notify({ Title = L("Operation Failed"), Content = L("Please select a target player first"), Duration = 2 })
            _G.G_Teleport = false
            return
        end
        task.spawn(function()
            local VirtualUser = game:GetService("VirtualUser")
            if _G.G_Teleport == false then
                local TargetPlr = Players:FindFirstChild(_G.G_SelectPly)
                if TargetPlr and TargetPlr.Character and TargetPlr.Character:FindFirstChild("HumanoidRootPart") then
                    TargetPlr.Character.HumanoidRootPart.Size = Vector3.new(2, 2, 1)
                end
                WindUI:Notify({ Title = L("Bypass Off"), Content = L("Target player state restored"), Duration = 2 })
                return
            end
            WindUI:Notify({ 
                Title = L("Teleport Started"), 
                Content = L("Teleport started (X Offset: ").._G.G_TeleportOffsetX.." Y:".._G.G_TeleportOffsetY.." Z:".._G.G_TeleportOffsetZ.." )", 
                Duration = 2 
            })
            while _G.G_Teleport do task.wait()
                pcall(function()
                    local TargetPlr = Players:FindFirstChild(_G.G_SelectPly)
                    if not LocalPlayer.Character or not LocalPlayer.Character.HumanoidRootPart or not TargetPlr or not TargetPlr.Character or not TargetPlr.Character.HumanoidRootPart then
                        _G.G_Teleport = false
                        if TargetPlr and TargetPlr.Character and TargetPlr.Character.HumanoidRootPart then
                            TargetPlr.Character.HumanoidRootPart.Size = Vector3.new(2,2,1)
                        end
                        WindUI:Notify({ Title = L("Teleport Interrupted"), Content = L("Target/local character error"), Duration = 2 })
                        return
                    end
                    local targetCFrame = GetPredictedCFrame(TargetPlr.Character.HumanoidRootPart) + Vector3.new(_G.G_TeleportOffsetX, _G.G_TeleportOffsetY, _G.G_TeleportOffsetZ)
                    LocalPlayer.Character.HumanoidRootPart.CFrame = targetCFrame
                    TargetPlr.Character.HumanoidRootPart.Size = Vector3.new(60,60,60)
                    VirtualUser:CaptureController()
                    VirtualUser:Button1Down(Vector2.new(1280, 672))
                end)
            end
        end)
    end
})

local function requestEntrance(pos)
    local args = {
        [1] = "requestEntrance",
        [2] = pos
    }
    game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
end

local World2 = game.PlaceId == 4442272183 or game.PlaceId == 79091703265657
local World3 = game.PlaceId == 7449423635 or game.PlaceId == 100117331123089

local TeleportLocations = {}
if World2 then
    TeleportLocations = {
        ["Mansion"] = Vector3.new(-390, 332, 673),
        ["Swan Room"] = Vector3.new(2285, 15, 905),
        ["Ghost Ship"] = Vector3.new(923, 126, 32852),
        ["Zombie Island"] = Vector3.new(-6509, 83, -133),
    }
elseif World3 then
    TeleportLocations = {
        ["Sea Castle"] = Vector3.new(-12463.6, 376.26, -7566.08),
        ["Turtle Mansion"] = Vector3.new(-5060.41, 316.43, -3192.30),
        ["Judiciary"] = Vector3.new(-5096.48, 316.43, -3177.91),
        ["Hydra"] = Vector3.new(-5027.03, 316.43, -3206.07),
        ["P2"] = Vector3.new(5650.94482, 1034.45056, -350.383636),
    }
end

local function GetNearestEntranceToTarget(targetPos, myPos)
    local bestName, bestPos = nil, nil
    local bestDist = (targetPos - myPos).Magnitude  
    for name, pos in pairs(TeleportLocations) do
        local d = (targetPos - pos).Magnitude
        if d < bestDist then
            bestDist = d
            bestName = name
            bestPos = pos
        end
    end
    return bestName, bestPos
end

local Lock2Connection
local Lock2LastEntrance = 0

EclipseHub[L("Teleport")]:Toggle({
    Title = L("Lock 2"),
    Value = _G.G_Lock2,
    Callback = function(value)
        _G.G_Lock2 = value
        if value and _G.G_SelectPly == "" then
            WindUI:Notify({ Title = L("Operation Failed"), Content = L("Please select a target player first"), Duration = 2 })
            _G.G_Lock2 = false
            return
        end

        if Lock2Connection then
            Lock2Connection:Disconnect()
            Lock2Connection = nil
        end

        if value then
            WindUI:Notify({ Title = L("Lock 2 Started"), Content = L("Auto nearest TP approach, direct lock within 300m"), Duration = 2 })
            Lock2LastEntrance = 0

            Lock2Connection = RunService.Stepped:Connect(function()
                if not _G.G_Lock2 then
                    if Lock2Connection then
                        Lock2Connection:Disconnect()
                        Lock2Connection = nil
                    end
                    return
                end

                local myChar = LocalPlayer.Character
                local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
                local TargetPlr = Players:FindFirstChild(_G.G_SelectPly)
                if not myHRP or not TargetPlr or not TargetPlr.Character or not TargetPlr.Character:FindFirstChild("HumanoidRootPart") then
                    return
                end
                local tHRP = TargetPlr.Character.HumanoidRootPart

                local targetCFrame = GetPredictedCFrame(tHRP) + Vector3.new(_G.G_TeleportOffsetX, _G.G_TeleportOffsetY, _G.G_TeleportOffsetZ)
                local targetPos = targetCFrame.Position
                local myPos = myHRP.Position
                local distance = (targetPos - myPos).Magnitude

    
                if math.abs(myPos.Y - targetPos.Y) > 0.5 then
                    myHRP.CFrame = CFrame.new(myPos.X, targetPos.Y, myPos.Z)
                end

            
                if distance > 1000 and tick() - Lock2LastEntrance > 3 then
                    local entName, entPos = GetNearestEntranceToTarget(targetPos, myPos)
                    if entName and entPos and entName ~= "P1" and entName ~= "P2" then
                        requestEntrance(entPos)
                        Lock2LastEntrance = tick()
                        return
                    end
                end
                if distance > 300 then
                    topos(targetCFrame)
                else             
                    StopTween()
                    myHRP.CFrame = targetCFrame
                end
            end)
        else
            if Lock2Connection then
                Lock2Connection:Disconnect()
                Lock2Connection = nil
            end
            StopTween()
            WindUI:Notify({ Title = L("Lock 2 Stopped"), Content = L("Stopped locking target"), Duration = 2 })
        end
    end
})

EclipseHub[L("Teleport")]:Toggle({
    Title = L("Lock Predict (Anti-Fly)"),
    Value = _G.G_TeleportPredict,
    Callback = function(v)
        _G.G_TeleportPredict = v
        SaveConfiguration()
    end
})

EclipseHub[L("Teleport")]:Divider()

for name, pos in pairs(TeleportLocations) do
    EclipseHub[L("Teleport")]:Button({
        Title = L(name),
        Icon = "map",
        Callback = function()
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                requestEntrance(pos)
                WindUI:Notify({
                    Title = L("Quick TP Point"),
                    Content = L("Set to  ") .. name,
                    Duration = 2
                })
            end
        end
    })
end

EclipseHub[L("Teleport")]:Input({
    Title = L("X Offset"),
    Value = tostring(_G.G_TeleportOffsetX),
    Placeholder = "-3000 - 3000",
    Callback = function(inputVal)
        _G.G_TeleportOffsetX = validateOffset(inputVal)
        SaveConfiguration()
    end
})

EclipseHub[L("Teleport")]:Input({
    Title = L("Y Offset"),
    Value = tostring(_G.G_TeleportOffsetY),
    Placeholder = "-3000 - 3000",
    Callback = function(inputVal)
        _G.G_TeleportOffsetY = validateOffset(inputVal)
        SaveConfiguration()
    end
})

EclipseHub[L("Teleport")]:Input({
    Title = L("Z Offset"),
    Value = tostring(_G.G_TeleportOffsetZ),
    Placeholder = "-3000 - 3000",
    Callback = function(inputVal)
        _G.G_TeleportOffsetZ = validateOffset(inputVal)
        SaveConfiguration()
    end
})



EclipseHub[L("Settings")]:Dropdown({
    Title = L("Select Theme"),
    Values = themeList,
    Value = _G.G_Theme,
    Callback = function(v)
        _G.G_Theme = v
        WindUI:SetTheme(v)
        if _G.G_AutoSaveConfig then SaveConfiguration() end
    end
})

EclipseHub[L("Settings")]:Toggle({
    Title = L("Auto Save Config"),
    Value = _G.G_AutoSaveConfig,
    Callback = function(v)
        _G.G_AutoSaveConfig = v
    end
})

EclipseHub[L("Settings")]:Toggle({
    Title = L("Auto Load Config"),
    Value = _G.G_AutoLoadConfig,
    Callback = function(v)
        _G.G_AutoLoadConfig = v
    end
})

EclipseHub[L("Settings")]:Button({
    Title = L("Config Saved"),
    Callback = function()
        SaveConfiguration()
        WindUI:Notify({ Title = L("Config Saved"), Content = L("Loaded"), Duration = 2 })
    end
})

EclipseHub[L("Settings")]:Button({
    Title = L("Config Loaded"),
    Callback = function()
        LoadConfiguration()
        WindUI:Notify({ Title = L("Config Loaded"), Content = L("Loaded"), Duration = 2 })
    end
})




local function IsAlive(character)
    if not character then return false end
    local hum = character:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

local c = Drawing.new("Circle")
c.Visible = false
c.Color = Color3.fromRGB(255, 0, 0)
c.Radius = 150
c.Thickness = 2
c.Filled = false


local Line = Drawing.new("Line")
Line.Thickness = 2
Line.Color = Color3.fromRGB(255, 0, 0)
Line.Transparency = 1
Line.Visible = false

if _G.G_SilentAimShowFOV then c.Visible = true end
if _G.G_SilentAimFOV then c.Radius = _G.G_SilentAimFOV end

task.spawn(function()
    RunService.RenderStepped:Connect(function()
        if not c.Visible then return end

        local p
        if _G.FOVMode == "Screen Center" then
            local v = workspace.CurrentCamera.ViewportSize
            p = Vector2.new(v.X / 2, v.Y / 2)
        else
            p = UIS:GetMouseLocation()
            if p.X <= 0 or p.Y <= 0 then
                local v = workspace.CurrentCamera.ViewportSize
                p = Vector2.new(v.X / 2, v.Y / 2)
            end
        end
        c.Position = p
    end)
end)

local currentSilentAimTarget = nil

local allyFrameCache = nil
local function IsSilentAimAlly(player)
    local frame = allyFrameCache
    if not (frame and frame.Parent) then
        local main = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("Main")
        frame = main and main:FindFirstChild("Allies")
            and main.Allies:FindFirstChild("Container")
            and main.Allies.Container:FindFirstChild("Allies")
            and main.Allies.Container.Allies:FindFirstChild("ScrollingFrame")
            and main.Allies.Container.Allies.ScrollingFrame:FindFirstChild("Frame")
        allyFrameCache = frame or nil
    end
    if not frame then return false end
    return frame:FindFirstChild(player.Name) ~= nil
end

local function IsSilentAimEnemy(player)
    if not player or player == LocalPlayer then return false end
    if IsSilentAimAlly(player) then return false end
    local myTeam, targetTeam = LocalPlayer.Team, player.Team
    if myTeam and targetTeam and myTeam.Name == "Marines" and targetTeam.Name == "Marines" then
        return false
    end
    return true
end

local function GetSilentAimOrigin()
    local p = UIS:GetMouseLocation()
    if _G.FOVMode == "Screen Center" or p.X <= 0 or p.Y <= 0 then
        local v = workspace.CurrentCamera.ViewportSize
        return Vector2.new(v.X / 2, v.Y / 2)
    end
    return p
end

local function GetClosestTargetToMouse()
    local method = _G.G_SilentAimMethod or "Closest to Mouse"

    if method == "Selected Player" then
        if not _G.G_SilentAimTargetPlayers then return nil end
        local name = _G.G_SilentAimSelectedPlayer
        if not name or name == "" then return nil end
        local player = Players:FindFirstChild(name)
        if not player or player == LocalPlayer then return nil end
        if _G.G_SilentAimTeamCheck and not IsSilentAimEnemy(player) then return nil end
        local character = player.Character
        if not IsAlive(character) then return nil end
        return character:FindFirstChild(_G.G_SilentAimPart) or character:FindFirstChild("HumanoidRootPart")
    end

    if method == "Closest Player" then
        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myRoot then return nil end
        local closest, shortest = nil, math.huge
        local myPos = myRoot.Position

        local function checkNearest(character)
            if not IsAlive(character) then return end
            local part = character:FindFirstChild(_G.G_SilentAimPart) or character:FindFirstChild("HumanoidRootPart")
            if not part then return end
            local d = (part.Position - myPos).Magnitude
            if d < shortest then closest, shortest = part, d end
        end

        if _G.G_SilentAimTargetPlayers then
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer then
                    if not _G.G_SilentAimTeamCheck or IsSilentAimEnemy(player) then
                        checkNearest(player.Character)
                    end
                end
            end
        end
        if _G.G_SilentAimTargetMobs and workspace:FindFirstChild("Enemies") then
            for _, enemy in ipairs(workspace.Enemies:GetChildren()) do
                checkNearest(enemy)
            end
        end
        return closest
    end

    local origin = GetSilentAimOrigin()
    local closest, shortest = nil, c.Radius

    local function check(character)
        if not IsAlive(character) then return end
        local part = character:FindFirstChild(_G.G_SilentAimPart) or character:FindFirstChild("HumanoidRootPart")
        if not part then return end
        local pos, onScreen = workspace.CurrentCamera:WorldToViewportPoint(part.Position)
        if onScreen then
            local dist = (Vector2.new(pos.X, pos.Y) - origin).Magnitude
            if dist < shortest then closest, shortest = part, dist end
        end
    end

    if _G.G_SilentAimTargetPlayers then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                if not _G.G_SilentAimTeamCheck or IsSilentAimEnemy(player) then
                    check(player.Character)
                end
            end
        end
    end
    if _G.G_SilentAimTargetMobs and workspace:FindFirstChild("Enemies") then
        for _, enemy in ipairs(workspace.Enemies:GetChildren()) do
            check(enemy)
        end
    end
    return closest
end

local MouseModuleInstance = ReplicatedStorage:FindFirstChild("Mouse")
local MouseModule = nil
if MouseModuleInstance then
    pcall(function() MouseModule = require(MouseModuleInstance) end)
end
if MouseModule and typeof(MouseModule) == "table" then
    pcall(function()
        local realStore = { Hit = rawget(MouseModule, "Hit"), Target = rawget(MouseModule, "Target") }
        local mmt = getrawmetatable(MouseModule)
        if mmt then setreadonly(mmt, false) else mmt = {}; setmetatable(MouseModule, mmt) end
        rawset(MouseModule, "Hit", nil); rawset(MouseModule, "Target", nil)
        mmt.__index = function(self, key)
            if key == "Hit" then
                if _G.G_SilentAimSkill and currentSilentAimTarget then return CFrame.new(currentSilentAimTarget.Position) end
                return realStore.Hit
            elseif key == "Target" then
                if _G.G_SilentAimSkill and currentSilentAimTarget then return currentSilentAimTarget end
                return realStore.Target
            end
        end
        mmt.__newindex = function(self, key, value)
            if key == "Hit" or key == "Target" then realStore[key] = value else rawset(self, key, value) end
        end
        setreadonly(mmt, true)
    end)
end


local mouse = LocalPlayer:GetMouse()
local oldIndex
pcall(function()
    oldIndex = hookmetamethod(game, "__index", function(self, key)
        if _G.G_SilentAimM1R and currentSilentAimTarget and not checkcaller() and self == mouse then
            local tp = currentSilentAimTarget.Position
            local cp = workspace.CurrentCamera.CFrame.Position
            if key == "Hit" then return CFrame.new(tp)
            elseif key == "Target" then return currentSilentAimTarget
            elseif key == "UnitRay" then return Ray.new(cp, (tp - cp).Unit)
            elseif key == "Origin" then return cp
            elseif key == "Direction" then return (tp - cp).Unit
            end
        end
        return oldIndex(self, key)
    end)
end)


RunService.RenderStepped:Connect(function()
    if _G.G_SilentAimM1R or _G.G_SilentAimSkill then
        currentSilentAimTarget = GetClosestTargetToMouse()
    else
        currentSilentAimTarget = nil
        if Line.Visible then Line.Visible = false end
        return
    end

    if _G.G_SilentAimShowLine and currentSilentAimTarget then
        local p = UIS:GetMouseLocation()
        if _G.FOVMode == "Screen Center" or p.X <= 0 or p.Y <= 0 then
            local v = workspace.CurrentCamera.ViewportSize
            p = Vector2.new(v.X / 2, v.Y / 2)
        end
        local pos, onScreen = workspace.CurrentCamera:WorldToViewportPoint(currentSilentAimTarget.Position)
        if onScreen then
            Line.Visible = true
            Line.From = p
            Line.To = Vector2.new(pos.X, pos.Y)
        else
            Line.Visible = false
        end
    else
        Line.Visible = false
    end
end)

local LockHotkeyLabel
local LockHotkeyConn
local LockHotkeyLoopConn
local lockHotkeyActive = false
local lockHotkeyTarget = nil
local Lock2EntranceTick = 0

local function LockHotkeyUpdateUI()
    if LockHotkeyLabel then
        if lockHotkeyActive and lockHotkeyTarget then
            LockHotkeyLabel.Text = L("Locking: ") .. lockHotkeyTarget.Name
            LockHotkeyLabel.Visible = true
        elseif lockHotkeyActive then
            LockHotkeyLabel.Text = L("Locking...")
            LockHotkeyLabel.Visible = true
        else
            LockHotkeyLabel.Visible = false
        end
    end
end

local function LockHotkeyStartLoop()
   
    lockHotkeyTarget = nil
    local firstTarget = GetClosestTargetToMouse()
    if firstTarget then
        local tc = firstTarget.Parent
        if tc and tc:IsA("Model") then
            lockHotkeyTarget = Players:GetPlayerFromCharacter(tc)
        end
    end
    if not lockHotkeyTarget then return end

    if LockHotkeyLoopConn then
        LockHotkeyLoopConn:Disconnect()
        LockHotkeyLoopConn = nil
    end

    lockHotkeyActive = true
    LockHotkeyUpdateUI()
    Lock2EntranceTick = 0
    local VirtualUser = game:GetService("VirtualUser")

    LockHotkeyLoopConn = RunService.Stepped:Connect(function()
        if not lockHotkeyActive then
            if LockHotkeyLoopConn then
                LockHotkeyLoopConn:Disconnect()
                LockHotkeyLoopConn = nil
            end
            return
        end

        pcall(function()
            local tPlayer = lockHotkeyTarget
            if not tPlayer or not tPlayer.Character then
                LockHotkeyStopLoop()
                return
            end
            local tHRP = tPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not tHRP then return end
            local myChar = LocalPlayer.Character
            local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if not myHRP then return end

            local targetCFrame = GetPredictedCFrame(tHRP) + Vector3.new(_G.G_TeleportOffsetX, _G.G_TeleportOffsetY, _G.G_TeleportOffsetZ)

            if _G.G_LockHotkeyMode == "Lock 2" then
                local targetPos = targetCFrame.Position
                local myPos = myHRP.Position
                local distance = (targetPos - myPos).Magnitude
            
                if math.abs(myPos.Y - targetPos.Y) > 0.5 then
                    myHRP.CFrame = CFrame.new(myPos.X, targetPos.Y, myPos.Z)
                end
      
                if distance > 1000 and tick() - Lock2EntranceTick > 3 then
                    local entName, entPos = GetNearestEntranceToTarget(targetPos, myPos)
                    if entName and entPos then
                        requestEntrance(entPos)
                        Lock2EntranceTick = tick()
                        return
                    end
                end
                if distance > 300 then
                    topos(targetCFrame)
                else
                    StopTween()
                    myHRP.CFrame = targetCFrame
                end
            else
                myHRP.CFrame = targetCFrame
                VirtualUser:CaptureController()
                VirtualUser:Button1Down(Vector2.new(1280, 672))
            end
        end)
    end)
end

local function LockHotkeyStopLoop()
    lockHotkeyActive = false
    if LockHotkeyLoopConn then
        LockHotkeyLoopConn:Disconnect()
        LockHotkeyLoopConn = nil
    end
    StopTween()
    lockHotkeyTarget = nil
    LockHotkeyUpdateUI()
end

local function StartLockHotkey()
    if LockHotkeyConn then return end

    pcall(function()
        local old = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("LockHotkeyGui")
        if old then old:Destroy() end
    end)
    pcall(function()
        local old = game:GetService("CoreGui"):FindFirstChild("LockHotkeyGui")
        if old and old ~= LockHotkeyLabel then old:Destroy() end
    end)
    if not LockHotkeyLabel then
        local sgui = Instance.new("ScreenGui")
        sgui.Name = "LockHotkeyGui"
        sgui.Parent = LocalPlayer:FindFirstChild("PlayerGui") or game:GetService("CoreGui")
        LockHotkeyLabel = Instance.new("TextLabel")
        LockHotkeyLabel.Parent = sgui
        LockHotkeyLabel.AnchorPoint = Vector2.new(0.5, 0)
        LockHotkeyLabel.Position = UDim2.new(0.5, 0, 0, 5)
        LockHotkeyLabel.Size = UDim2.new(0, 300, 0, 30)
        LockHotkeyLabel.BackgroundTransparency = 1
        LockHotkeyLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
        LockHotkeyLabel.TextStrokeTransparency = 0
        LockHotkeyLabel.Font = Enum.Font.SourceSansBold
        LockHotkeyLabel.TextSize = 20
    end

    LockHotkeyConn = game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
        if not _G.G_LockHotkey then return end
        if gameProcessed then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if input.KeyCode.Name ~= "H" then return end
        if lockHotkeyActive then
            LockHotkeyStopLoop()
        else
            LockHotkeyStartLoop()
        end
    end)
end

local function StopLockHotkey()
    LockHotkeyStopLoop()
    if LockHotkeyConn then
        LockHotkeyConn:Disconnect()
        LockHotkeyConn = nil
    end
    if LockHotkeyLabel then
        LockHotkeyLabel.Visible = false
    end
end

EclipseHub[L("Aimbot")]:Divider()
local FOVSection = EclipseHub[L("Aimbot")]:Section({ Title = L("Aimbot Range Settings") })


FOVSection:Toggle({
    Title = L("Show FOV Range"),
    Value = _G.G_SilentAimShowFOV,
    Callback = function(v)
        c.Visible = v
        _G.G_SilentAimShowFOV = v
        SaveConfiguration()
    end
})

FOVSection:Dropdown({
    Title = L("FOV Position"),
    Values = {"Follow Mouse", "Screen Center"},
    Value = _G.FOVMode,
    Callback = function(v)
        _G.FOVMode = v
        _G.G_SilentAimFOVMode = v
        SaveConfiguration()
    end
})

FOVSection:Slider({
    Title = L("FOV Radius"),
    Value = {
        Min = 10,
        Max = 1500,
        Default = _G.G_SilentAimFOV or 150
    },
    Callback = function(value)
        c.Radius = value
        _G.G_SilentAimFOV = value
        SaveConfiguration()
    end
})

FOVSection:Colorpicker({
    Title = L("FOV Range Color"),
    Default = Color3.fromRGB(255, 0, 0),
    Callback = function(v)
        c.Color = v
    end
})

EclipseHub[L("Aimbot")]:Divider()


local AimSection = EclipseHub[L("Aimbot")]:Section({ Title = L("Aimbot Settings") })

AimSection:Toggle({
    Title = L("M1 R Aimbot"),
    Value = _G.G_SilentAimM1R,
    Callback = function(v) _G.G_SilentAimM1R = v; SaveConfiguration() end
})

AimSection:Toggle({
    Title = L("Skill Aimbot"),
    Value = _G.G_SilentAimSkill,
    Callback = function(v) _G.G_SilentAimSkill = v; SaveConfiguration() end
})

AimSection:Dropdown({
    Title = L("Silent Aim Method"),
    Values = {"Closest to Mouse", "Closest Player", "Selected Player"},
    Value = _G.G_SilentAimMethod or "Closest to Mouse",
    Callback = function(v)
        _G.G_SilentAimMethod = v
        SaveConfiguration()
    end
})

AimSection:Toggle({
    Title = L("Target Players"),
    Value = _G.G_SilentAimTargetPlayers,
    Callback = function(v) _G.G_SilentAimTargetPlayers = v; SaveConfiguration() end
})

AimSection:Toggle({
    Title = L("Target NPCs"),
    Value = _G.G_SilentAimTargetMobs,
    Callback = function(v) _G.G_SilentAimTargetMobs = v; SaveConfiguration() end
})

AimSection:Toggle({
    Title = L("Team Check"),
    Value = _G.G_SilentAimTeamCheck,
    Callback = function(v) _G.G_SilentAimTeamCheck = v; SaveConfiguration() end
})

AimSection:Toggle({
    Title = L("Show Lock Line"),
    Value = _G.G_SilentAimShowLine,
    Callback = function(v) _G.G_SilentAimShowLine = v; SaveConfiguration() end
})

AimSection:Dropdown({
    Title = L("Target Part"),
    Values = {"HumanoidRootPart", "Head", "Torso", "UpperTorso", "LowerTorso"},
    Value = _G.G_SilentAimPart,
    Callback = function(v) _G.G_SilentAimPart = v; SaveConfiguration() end
})

EclipseHub[L("Aimbot")]:Divider()

local SilentAimPlayerDropdown = EclipseHub[L("Aimbot")]:Dropdown({
    Title = L("Select Target Players"),
    Values = GetPlayerList(),
    Value = _G.G_SilentAimSelectedPlayer,
    Callback = function(v)
        _G.G_SilentAimSelectedPlayer = v or ""
        SaveConfiguration()
    end
})

EclipseHub[L("Aimbot")]:Button({
    Title = L("Refresh Player List"),
    Callback = function()
        local newPlayerList = GetPlayerList()
        if SilentAimPlayerDropdown and SilentAimPlayerDropdown.Refresh then
            SilentAimPlayerDropdown:Refresh(newPlayerList, true)
        end
        if _G.G_SilentAimSelectedPlayer ~= "" and SilentAimPlayerDropdown and SilentAimPlayerDropdown.SetValue then
            for _, name in ipairs(newPlayerList) do
                if name == _G.G_SilentAimSelectedPlayer then
                    pcall(function() SilentAimPlayerDropdown:SetValue(_G.G_SilentAimSelectedPlayer) end)
                    break
                end
            end
        end
    end
})

EclipseHub[L("Aimbot")]:Toggle({
    Title = L("Hotkey Lock (Press H)"),
    Value = _G.G_LockHotkey,
    Callback = function(v)
        _G.G_LockHotkey = v
        if v then
            StartLockHotkey()
        else
            StopLockHotkey()
        end
        SaveConfiguration()
    end
})

EclipseHub[L("Aimbot")]:Dropdown({
    Title = L("Lock Mode"),
    Values = {"Lock 1", "Lock 2"},
    Value = _G.G_LockHotkeyMode,
    Callback = function(v)
        _G.G_LockHotkeyMode = v
        SaveConfiguration()
    end
})

if _G.G_LockHotkey then StartLockHotkey() end
