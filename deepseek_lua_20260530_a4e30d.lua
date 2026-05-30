-- ☄️ ASTEROID HUB FINAL (DESYNC + DELTA WORKSPACE EDITION) - CRASH PROOF

-- FIX: Adds task.wait() support for older executors
if not task then task = {} end
if not task.wait then task.wait = wait end

repeat task.wait() until game:IsLoaded()

-- LOAD UI

local Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua"))()

if not Rayfield then
    warn("Rayfield failed to load")
    return
end

local Window = Rayfield:CreateWindow({
    Name = "Asteroid Hub ☄️",
    LoadingTitle = "Asteroid Hub",
    LoadingSubtitle = "Combat Enhancement Suite",
    ConfigurationSaving = {Enabled = false}
})

if not Window then return end

-- SERVICES

local rs = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local RunService = game:GetService("RunService")
local lplr = players and players.LocalPlayer
local camera = workspace and workspace.CurrentCamera
local httpService = game:GetService("HttpService")

if not lplr or not camera then
    warn("Failed to get player or camera")
    return
end

-- MODULES (with safety checks)

local enums = nil
local fighter = nil
local Items = {}

pcall(function()
    if rs and rs:FindFirstChild("Modules") then
        enums = require(rs.Modules.EnumLibrary)
    end
end)

pcall(function()
    if lplr and lplr.PlayerScripts and lplr.PlayerScripts:FindFirstChild("Controllers") then
        fighter = require(lplr.PlayerScripts.Controllers.FighterController)
    end
end)

pcall(function()
    if rs and rs:FindFirstChild("Modules") then
        local ItemLib = require(rs.Modules.ItemLibrary)
        Items = ItemLib and ItemLib.Items or {}
    end
end)

-- TABS

local CombatTab = Window:CreateTab("☄️ Combat")
local TPacksTab = Window:CreateTab("🛰️ TP Packs")
local AntiTab = Window:CreateTab("🛡️ Anti-Void")
local DesyncTab = Window:CreateTab("🔄 Desync")
local ControlsTab = Window:CreateTab("🎮 Controls")
local SettingsTab = Window:CreateTab("⚙️ Settings")
local InfoTab = Window:CreateTab("📘 Info")

if not (CombatTab and TPacksTab and AntiTab and DesyncTab and ControlsTab and SettingsTab and InfoTab) then
    warn("Failed to create tabs")
    return
end

-- SETTINGS

local Settings = {
    -- Combat
    Aim = false,
    RapidFire = false,
    VisibilityCheck = false,
    AutoCombo = false,
    TeleportUnder = false,
    ComboSpeed = 0.12,
    FOV = 150,

    -- TP Packs
    TeleportFront = false,
    TeleportBehind = false,
    TeleportAbove = false,
    TeleportLeft = false,
    TeleportRight = false,
    TeleportOrbit = false,
    OrbitSpeed = 3,
    OrbitRadius = 6,
    FrontDistance = 3,
    BehindDistance = 3,
    SideDistance = 3,
    AboveDistance = 8,
    UnderDistance = 6,

    -- Anti-Void
    AntiVoid = false,
    VoidHeight = 0,

    -- Desync Mode
    DesyncEnabled = false,
    DesyncMethod = "State", -- "State" or "Velocity"
    FreezePosition = false,
    DesyncPosition = nil,

    -- Auto Execute
    AutoExecute = false
}

-- DELTA WORKSPACE CONFIG SYSTEM

local WorkspacePath = "/storage/emulated/0/Delta/Workspace/AsteroidHub/"
local ConfigFile = WorkspacePath .. "Settings.json"

local function CreateDeltaWorkspace()
    local success = pcall(function()
        if makefolder then
            makefolder("/storage/emulated/0/Delta/Workspace/")
            makefolder(WorkspacePath)
            makefolder(WorkspacePath .. "Logs/")
            makefolder(WorkspacePath .. "Backups/")
            makefolder(WorkspacePath .. "Themes/")
        end
    end)
    return success
end

CreateDeltaWorkspace()

local function SaveConfig()
    CreateDeltaWorkspace()

    local configData = {
        ScriptName = "Asteroid Hub",
        Version = "2.1",
        LastSaved = os.date("%Y-%m-%d %H:%M:%S"),

        Aim = Settings.Aim,
        RapidFire = Settings.RapidFire,
        VisibilityCheck = Settings.VisibilityCheck,
        AutoCombo = Settings.AutoCombo,
        TeleportUnder = Settings.TeleportUnder,
        ComboSpeed = Settings.ComboSpeed,
        FOV = Settings.FOV,

        TeleportFront = Settings.TeleportFront,
        TeleportBehind = Settings.TeleportBehind,
        TeleportAbove = Settings.TeleportAbove,
        TeleportLeft = Settings.TeleportLeft,
        TeleportRight = Settings.TeleportRight,
        TeleportOrbit = Settings.TeleportOrbit,
        OrbitSpeed = Settings.OrbitSpeed,
        OrbitRadius = Settings.OrbitRadius,
        FrontDistance = Settings.FrontDistance,
        BehindDistance = Settings.BehindDistance,
        SideDistance = Settings.SideDistance,
        AboveDistance = Settings.AboveDistance,
        UnderDistance = Settings.UnderDistance,

        AntiVoid = Settings.AntiVoid,
        VoidHeight = Settings.VoidHeight,

        DesyncEnabled = Settings.DesyncEnabled,
        DesyncMethod = Settings.DesyncMethod,
        FreezePosition = Settings.FreezePosition,

        AutoExecute = Settings.AutoExecute
    }

    local success, err = pcall(function()
        writefile(ConfigFile, httpService:JSONEncode(configData))
    end)

    if success then
        Rayfield:Notify({Title = "✅ Config Saved", Content = "Saved to: Delta/Workspace/AsteroidHub/", Duration = 3})
    else
        Rayfield:Notify({Title = "❌ Save Failed", Content = "Error: " .. tostring(err), Duration = 3})
    end
end

local function LoadConfig()
    local success, data = pcall(function()
        return readfile(ConfigFile)
    end)

    if not success then
        Rayfield:Notify({Title = "📁 No Config Found", Content = "Save settings first", Duration = 3})
        return
    end

    local success2, configData = pcall(function()
        return httpService:JSONDecode(data)
    end)

    if not success2 then
        Rayfield:Notify({Title = "❌ Load Failed", Content = "Config file corrupted", Duration = 3})
        return
    end

    for key, value in pairs(configData) do
        if Settings[key] ~= nil then
            Settings[key] = value
        end
    end

    Rayfield:Notify({Title = "✅ Config Loaded", Content = "Loaded from Delta workspace", Duration = 3})
end

local function ShowConfigPath()
    local path = "/storage/emulated/0/Delta/Workspace/AsteroidHub/"
    pcall(setclipboard, path)
    Rayfield:Notify({Title = "📂 Config Location", Content = "Path copied! Open ZArchiver → Delta/Workspace/AsteroidHub/", Duration = 5})
end

local function OpenInZArchiver()
    local path = "/storage/emulated/0/Delta/Workspace/AsteroidHub/"
    pcall(setclipboard, path)
    Rayfield:Notify({Title = "📂 ZArchiver Path", Content = "Path copied! Paste in ZArchiver address bar", Duration = 4})
end

local function ResetConfig()
    Settings.Aim = false
    Settings.RapidFire = false
    Settings.VisibilityCheck = false
    Settings.AutoCombo = false
    Settings.TeleportUnder = false
    Settings.ComboSpeed = 0.12
    Settings.FOV = 150
    Settings.TeleportFront = false
    Settings.TeleportBehind = false
    Settings.TeleportAbove = false
    Settings.TeleportLeft = false
    Settings.TeleportRight = false
    Settings.TeleportOrbit = false
    Settings.OrbitSpeed = 3
    Settings.OrbitRadius = 6
    Settings.FrontDistance = 3
    Settings.BehindDistance = 3
    Settings.SideDistance = 3
    Settings.AboveDistance = 8
    Settings.UnderDistance = 6
    Settings.AntiVoid = false
    Settings.VoidHeight = 0
    Settings.DesyncEnabled = false
    Settings.DesyncMethod = "State"
    Settings.FreezePosition = false
    Settings.AutoExecute = false

    Rayfield:Notify({Title = "🔄 Settings Reset", Content = "All settings restored to default", Duration = 3})
end

local function DeleteConfig()
    local success, err = pcall(function()
        delfile(ConfigFile)
    end)

    if success then
        Rayfield:Notify({Title = "🗑️ Config Deleted", Content = "Settings.json removed", Duration = 3})
    else
        Rayfield:Notify({Title = "❌ Delete Failed", Content = "No config file to delete", Duration = 3})
    end
end

local function EnableAllCombat()
    Settings.Aim = true
    Settings.RapidFire = true
    Settings.VisibilityCheck = true
    Settings.AutoCombo = true
    Settings.TeleportUnder = true
    Rayfield:Notify({Title = "Auto Execute", Content = "All combat features enabled!", Duration = 3})
end

local function DisableAllCombat()
    Settings.Aim = false
    Settings.RapidFire = false
    Settings.VisibilityCheck = false
    Settings.AutoCombo = false
    Settings.TeleportUnder = false
    Settings.TeleportFront = false
    Settings.TeleportBehind = false
    Settings.TeleportAbove = false
    Settings.TeleportLeft = false
    Settings.TeleportRight = false
    Settings.TeleportOrbit = false
    Settings.AntiVoid = false
    Settings.DesyncEnabled = false
    Rayfield:Notify({Title = "Auto Execute", Content = "All combat features disabled!", Duration = 3})
end

local function UnloadUI()
    Rayfield:Notify({Title = "Unloading UI", Content = "Asteroid Hub is shutting down...", Duration = 2})
    task.wait(2)
    if Window and Window.Destroy then Window:Destroy() end
    print("Asteroid Hub unloaded successfully")
end

-- TEAM CHECK

local function sameTeam(p)
    if not p then return false end
    if lplr.Team and p.Team and lplr.Team == p.Team then return true end
    local my = lplr.GetAttribute and lplr:GetAttribute("TeamID")
    local th = p.GetAttribute and p:GetAttribute("TeamID")
    return my and th and my == th
end

-- VALID PLAYER

local function validPlayer(p)
    if not p then return false end
    if p == lplr then return false end
    if sameTeam(p) then return false end
    local char = p.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local head = char:FindFirstChild("Head")
    if not hum or hum.Health <= 0 then return false end
    if not head then return false end
    return true
end

-- TARGET SYSTEM

local function getTarget()
    local char = lplr.Character
    if not char then return nil end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local best, dist = nil, math.huge
    local allPlayers = players:GetPlayers()
    if not allPlayers then return nil end
    for _, p in ipairs(allPlayers) do
        if validPlayer(p) then
            local character = p.Character
            if character then
                local head = character:FindFirstChild("Head")
                if head and head.Position then
                    local d = (root.Position - head.Position).Magnitude
                    if d < dist and d <= (Settings.FOV or 150) then
                        dist = d
                        best = head
                    end
                end
            end
        end
    end
    return best
end

-- INSTANT TELEPORT FUNCTION

local function instantTP(position, lookAt)
    local char = lplr.Character
    if not char then return false end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
    if lookAt then
        hrp.CFrame = CFrame.new(position, lookAt)
    else
        hrp.CFrame = CFrame.new(position)
    end
    hrp.Velocity = Vector3.new(0, 0, 0)
    hrp.RotVelocity = Vector3.new(0, 0, 0)
    return true
end

-- DESYNC SYSTEM (NEW)

local desyncConnection = nil
local lastDesyncPos = nil

local function EnableDesync()
    if desyncConnection then desyncConnection:Disconnect() end

    desyncConnection = RunService.RenderStepped:Connect(function()
        if not Settings.DesyncEnabled then return end

        local char = lplr.Character
        if not char then return end

        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return end

        -- Method 1: Force GettingUp state (blocks network updates)
        if Settings.DesyncMethod == "State" then
            if hum:GetState() ~= Enum.HumanoidStateType.GettingUp then
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
        end

        -- Method 2: Zero out velocity (prevents rubberbanding)
        if Settings.DesyncMethod == "Velocity" then
            hrp.Velocity = Vector3.new(0, 0, 0)
            hrp.RotVelocity = Vector3.new(0, 0, 0)
        end

        -- Freeze position at a specific location
        if Settings.FreezePosition and Settings.DesyncPosition then
            hrp.CFrame = CFrame.new(Settings.DesyncPosition)
            hrp.Velocity = Vector3.new(0, 0, 0)
            hrp.RotVelocity = Vector3.new(0, 0, 0)
        end

        -- Store last position for unfreeze
        if not Settings.FreezePosition then
            lastDesyncPos = hrp.Position
        end
    end)
end

local function DisableDesync()
    if desyncConnection then
        desyncConnection:Disconnect()
        desyncConnection = nil
    end

    -- Reset humanoid state
    local char = lplr.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and hum:GetState() == Enum.HumanoidStateType.GettingUp then
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end
    end
end

local function SetDesyncPosition()
    local char = lplr.Character
    if not char then
        Rayfield:Notify({Title = "Desync", Content = "No character found", Duration = 2})
        return
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then
        Rayfield:Notify({Title = "Desync", Content = "No HRP found", Duration = 2})
        return
    end

    Settings.DesyncPosition = hrp.Position
    Rayfield:Notify({Title = "Desync", Content = "Position saved! Enable Freeze to lock", Duration = 3})
end

local function TeleportToDesyncPosition()
    if Settings.DesyncPosition then
        instantTP(Settings.DesyncPosition, nil)
        Rayfield:Notify({Title = "Desync", Content = "Teleported to saved position", Duration = 2})
    else
        Rayfield:Notify({Title = "Desync", Content = "No saved position. Set position first.", Duration = 2})
    end
end

-- VISIBILITY CHECK

local params = RaycastParams.new()
if params then
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true
end

local function visible(t)
    if not t or not camera or not lplr.Character then return false end
    if not params then return false end
    params.FilterDescendantsInstances = {lplr.Character}
    local r = workspace:Raycast(camera.CFrame.Position, t.Position - camera.CFrame.Position, params)
    return r and r.Instance and r.Instance:IsDescendantOf(t.Parent)
end

-- AIM DATA BUILDER

local function buildData(pos, target)
    if not pos or not target then return {} end
    local predicted = target.Position + (target.Velocity or Vector3.new(0,0,0)) * 0.04
    local look = CFrame.lookAt(pos, predicted)
    local x, y, z = look:ToOrientation()
    return {
        Data = {
            Position = {X = pos.X, Y = pos.Y, Z = pos.Z, Pitch = x, Yaw = y, Roll = z},
            Target = target
        }
    }
end

-- COMBAT TAB UI

CombatTab:CreateToggle({Name = "Enable Aim", Callback = function(v) Settings.Aim = v end})
CombatTab:CreateToggle({Name = "Rapid Fire", Callback = function(v) Settings.RapidFire = v end})
CombatTab:CreateToggle({Name = "Visibility Check", Callback = function(v) Settings.VisibilityCheck = v end})
CombatTab:CreateToggle({Name = "Auto Kill Combo", Callback = function(v) Settings.AutoCombo = v end})
CombatTab:CreateToggle({Name = "Teleport Under Enemy", Callback = function(v) Settings.TeleportUnder = v end})

CombatTab:CreateSlider({Name = "Combo Speed", Range = {0.05, 0.5}, Increment = 0.05, CurrentValue = 0.12, Callback = function(v) Settings.ComboSpeed = v end})
CombatTab:CreateSlider({Name = "Aim FOV", Range = {30, 360}, Increment = 10, CurrentValue = 150, Callback = function(v) Settings.FOV = v end})

-- TP PACKS TAB

TPacksTab:CreateToggle({Name = "Teleport Front", Callback = function(v) Settings.TeleportFront = v end})
TPacksTab:CreateToggle({Name = "Teleport Behind", Callback = function(v) Settings.TeleportBehind = v end})
TPacksTab:CreateToggle({Name = "Teleport Above", Callback = function(v) Settings.TeleportAbove = v end})
TPacksTab:CreateToggle({Name = "Teleport Left", Callback = function(v) Settings.TeleportLeft = v end})
TPacksTab:CreateToggle({Name = "Teleport Right", Callback = function(v) Settings.TeleportRight = v end})
TPacksTab:CreateToggle({Name = "Orbit Enemy", Callback = function(v) Settings.TeleportOrbit = v end})

TPacksTab:CreateSlider({Name = "Orbit Speed", Range = {1, 10}, Increment = 0.5, CurrentValue = 3, Callback = function(v) Settings.OrbitSpeed = v end})
TPacksTab:CreateSlider({Name = "Orbit Radius", Range = {3, 15}, Increment = 1, CurrentValue = 6, Callback = function(v) Settings.OrbitRadius = v end})

-- ANTI-VOID TAB

AntiTab:CreateToggle({Name = "Anti-Void (Fall Protection)", Callback = function(v) Settings.AntiVoid = v end})
AntiTab:CreateSlider({Name = "Void Height (Y level)", Range = {-100, 100}, Increment = 5, CurrentValue = 0, Callback = function(v) Settings.VoidHeight = v end})

-- DESYNC TAB UI

DesyncTab:CreateSection("🔄 Desync Mode (Anti-Rubberband)")

DesyncTab:CreateToggle({
    Name = "Enable Desync Mode",
    Callback = function(v)
        Settings.DesyncEnabled = v
        if v then
            EnableDesync()
            Rayfield:Notify({Title = "Desync", Content = "Desync mode enabled! Combine with TP for best effect.", Duration = 3})
        else
            DisableDesync()
            Rayfield:Notify({Title = "Desync", Content = "Desync mode disabled", Duration = 2})
        end
    end
})

DesyncTab:CreateDropdown({
    Name = "Desync Method",
    Options = {"State (GettingUp)", "Velocity (Zero)"},
    CurrentOption = {"State (GettingUp)"},
    Callback = function(option)
        if option and option[1] then
            if option[1] == "State (GettingUp)" then
                Settings.DesyncMethod = "State"
            elseif option[1] == "Velocity (Zero)" then
                Settings.DesyncMethod = "Velocity"
            end
            if Settings.DesyncEnabled then
                EnableDesync() -- Restart with new method
            end
            Rayfield:Notify({Title = "Desync", Content = "Method changed to: " .. option[1], Duration = 2})
        end
    end
})

DesyncTab:CreateSection("📌 Position Freeze")

DesyncTab:CreateToggle({
    Name = "Freeze at Saved Position",
    Callback = function(v)
        Settings.FreezePosition = v
        if v and not Settings.DesyncPosition then
            Rayfield:Notify({Title = "Desync", Content = "No saved position. Set position first.", Duration = 2})
            Settings.FreezePosition = false
        elseif v then
            Rayfield:Notify({Title = "Desync", Content = "Position frozen! Disable to move again.", Duration = 2})
        else
            Rayfield:Notify({Title = "Desync", Content = "Position unfrozen", Duration = 2})
        end
    end
})

DesyncTab:CreateButton({
    Name = "Save Current Position",
    Callback = SetDesyncPosition
})

DesyncTab:CreateButton({
    Name = "Teleport to Saved Position",
    Callback = TeleportToDesyncPosition
})

DesyncTab:CreateSection("⚠️ Info")
DesyncTab:CreateParagraph({
    Title = "How Desync Works",
    Content = [[
State Method: Forces humanoid into GettingUp state - blocks network position updates.
Velocity Method: Constantly zeroes out velocity - prevents rubberbanding.

Combine with Teleport Packs for best effect!
Note: Desync may not work in all games or after updates.
]]
})

-- SETTINGS TAB UI

SettingsTab:CreateSection("📁 Delta Workspace")
SettingsTab:CreateButton({Name = "📂 Show Config Path", Callback = ShowConfigPath})
SettingsTab:CreateButton({Name = "🔓 Open in ZArchiver (Copy Path)", Callback = OpenInZArchiver})

SettingsTab:CreateSection("⚙️ Config Management")
SettingsTab:CreateButton({Name = "💾 Save Configuration", Callback = SaveConfig})
SettingsTab:CreateButton({Name = "📂 Load Configuration", Callback = LoadConfig})
SettingsTab:CreateButton({Name = "🗑️ Delete Config File", Callback = DeleteConfig})
SettingsTab:CreateButton({Name = "🔄 Reset to Default", Callback = ResetConfig})

SettingsTab:CreateSection("🚀 Auto Execute")
SettingsTab:CreateToggle({Name = "Auto Execute on Load", Callback = function(v) 
    Settings.AutoExecute = v
    Rayfield:Notify({Title = "Auto Execute", Content = v and "Will auto-enable features next load" or "Auto execute disabled", Duration = 2})
end})
SettingsTab:CreateButton({Name = "Enable All Features Now", Callback = EnableAllCombat})
SettingsTab:CreateButton({Name = "Disable All Features", Callback = DisableAllCombat})

SettingsTab:CreateSection("🛑 UI Controls")
SettingsTab:CreateButton({Name = "Unload UI (Close Hub)", Callback = function()
    Rayfield:Notify({Title = "Confirm Unload", Content = "Unloading Asteroid Hub in 2 seconds...", Duration = 2})
    task.wait(2)
    UnloadUI()
end})

-- INSTANT TP ENGINE

local orbitTick = 0
local lastTPTime = 0
local TP_COOLDOWN = 0.01

RunService.Stepped:Connect(function()
    -- Skip TP if desync freeze is on (to maintain frozen position)
    if Settings.FreezePosition then return end

    local char = lplr.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local target = getTarget()
    if not target then return end
    local enemyParent = target.Parent
    if not enemyParent then return end
    local enemyHRP = enemyParent:FindFirstChild("HumanoidRootPart")
    if not enemyHRP then return end

    local now = tick()
    if now - lastTPTime < TP_COOLDOWN then return end
    lastTPTime = now

    if Settings.TeleportOrbit then
        orbitTick = orbitTick + (Settings.OrbitSpeed or 3) * 0.1
        local x = math.cos(orbitTick) * (Settings.OrbitRadius or 6)
        local z = math.sin(orbitTick) * (Settings.OrbitRadius or 6)
        local pos = enemyHRP.Position + Vector3.new(x, 2, z)
        if pos and enemyHRP.Position then instantTP(pos, enemyHRP.Position) end
    elseif Settings.TeleportFront then
        local dist = Settings.FrontDistance or 3
        local pos = enemyHRP.CFrame * CFrame.new(0, 0, -dist)
        if pos and pos.Position then instantTP(pos.Position, enemyHRP.Position) end
    elseif Settings.TeleportBehind then
        local dist = Settings.BehindDistance or 3
        local pos = enemyHRP.CFrame * CFrame.new(0, 0, dist)
        if pos and pos.Position then instantTP(pos.Position, enemyHRP.Position) end
    elseif Settings.TeleportAbove then
        local dist = Settings.AboveDistance or 8
        local pos = enemyHRP.CFrame * CFrame.new(0, dist, 0)
        if pos and pos.Position then instantTP(pos.Position, enemyHRP.Position) end
    elseif Settings.TeleportLeft then
        local dist = Settings.SideDistance or 3
        local pos = enemyHRP.CFrame * CFrame.new(-dist, 0, 0)
        if pos and pos.Position then instantTP(pos.Position, enemyHRP.Position) end
    elseif Settings.TeleportRight then
        local dist = Settings.SideDistance or 3
        local pos = enemyHRP.CFrame * CFrame.new(dist, 0, 0)
        if pos and pos.Position then instantTP(pos.Position, enemyHRP.Position) end
    end
end)

-- AUTO COMBO LOOP

local comboIndex = 1
local lastSwitch = 0

RunService.Stepped:Connect(function()
    if not Settings.AutoCombo then return end
    if Settings.FreezePosition then return end -- Skip if frozen

    local char = lplr.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local target = getTarget()
    if not target then return end
    local enemyParent = target.Parent
    if not enemyParent then return end
    local enemyHRP = enemyParent:FindFirstChild("HumanoidRootPart")
    if not enemyHRP then return end

    local now = tick()
    local speed = Settings.ComboSpeed or 0.12
    if now - lastSwitch > speed then
        comboIndex = (comboIndex % 5) + 1
        lastSwitch = now
    end

    local behind = Settings.BehindDistance or 3
    local front = Settings.FrontDistance or 3
    local under = Settings.UnderDistance or 6
    local above = Settings.AboveDistance or 8

    local positions = {
        enemyHRP.CFrame * CFrame.new(0, 3, behind),
        enemyHRP.CFrame * CFrame.new(0, 2, -front),
        enemyHRP.CFrame * CFrame.new(0, -under, behind),
        enemyHRP.CFrame * CFrame.new(0, -under, -front),
        enemyHRP.CFrame * CFrame.new(0, above, 0)
    }

    local pos = positions[comboIndex]
    if pos and pos.Position and enemyHRP.Position then
        instantTP(pos.Position, enemyHRP.Position)
    end
end)

-- TELEPORT UNDER LOOP

RunService.Stepped:Connect(function()
    if not Settings.TeleportUnder or Settings.AutoCombo then return end
    if Settings.FreezePosition then return end

    local char = lplr.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local target = getTarget()
    if not target then return end
    local enemyParent = target.Parent
    if not enemyParent then return end
    local enemyHRP = enemyParent:FindFirstChild("HumanoidRootPart")
    if not enemyHRP then return end

    local under = Settings.UnderDistance or 6
    local behind = Settings.BehindDistance or 3
    local pos = enemyHRP.CFrame * CFrame.new(0, -under, behind)
    if pos and pos.Position and enemyHRP.Position then
        instantTP(pos.Position, enemyHRP.Position)
    end
end)

-- ANTI-VOID LOOP

RunService.Heartbeat:Connect(function()
    if not Settings.AntiVoid then return end

    local char = lplr.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if hrp.Position.Y < Settings.VoidHeight then
        local safePos = Vector3.new(hrp.Position.X, 50, hrp.Position.Z)
        hrp.CFrame = CFrame.new(safePos)
        hrp.Velocity = Vector3.new(0, 0, 0)
    end
end)

-- AIM LOOP

task.spawn(function()
    while task.wait(0.05) do
        if not Settings.Aim then goto skip_aim end
        if not fighter or not fighter.LocalFighter then goto skip_aim end
        local f = fighter.LocalFighter
        if not f then goto skip_aim end
        local i = f.EquippedItem
        if not i or not i.Info then goto skip_aim end
        local t = getTarget()
        if not t then goto skip_aim end
        if Settings.VisibilityCheck and not visible(t) then goto skip_aim end
        if camera and t.Position then
            local success, err = pcall(function()
                camera.CFrame = CFrame.new(camera.CFrame.Position, t.Position)
            end)
            if not success then goto skip_aim end
        end
        local oid = nil
        pcall(function()
            if i.Get then oid = i:Get("ObjectID") end
        end)
        local se = nil
        pcall(function()
            if enums and enums:ToEnum then se = enums:ToEnum("StartShooting") end
        end)
        if oid and se and rs and rs.Remotes and rs.Remotes.Replication and rs.Remotes.Replication.Fighter then
            local useItemRemote = rs.Remotes.Replication.Fighter.UseItem
            if useItemRemote then
                pcall(function()
                    useItemRemote:FireServer(oid, se, buildData(camera.CFrame.Position, t), nil)
                end)
            end
        end
        ::skip_aim::
    end
end)

-- CONTROLS TAB

local function SetControl(controlType)
    if not rs or not rs.Remotes or not rs.Remotes.Replication or not rs.Remotes.Replication.Fighter then
        if Rayfield then Rayfield:Notify({Title = "Error", Content = "Could not find Fighter remote", Duration = 3}) end
        return
    end
    local FighterRemote = rs.Remotes.Replication.Fighter.SetControls
    if not FighterRemote then
        if Rayfield then Rayfield:Notify({Title = "Error", Content = "Could not find SetControls remote", Duration = 3}) end
        return
    end
    FighterRemote:FireServer(controlType)
    if Rayfield then Rayfield:Notify({Title = "Controls Changed", Content = "Switched to " .. tostring(controlType), Duration = 3}) end
end

ControlsTab:CreateDropdown({
    Name = "Select Control Type",
    Options = {"Mobile", "PC", "Controller", "VR"},
    CurrentOption = {"PC"},
    Callback = function(option)
        if not option or not option[1] then return end
        local map = {Mobile = "Touch", PC = "MouseKeyboard", Controller = "Gamepad", VR = "VR"}
        SetControl(map[option[1]])
    end
})

-- INFO TAB

InfoTab:CreateParagraph({
    Title = "Asteroid Hub ☄️",
    Content = [[
Developer: rblxrivalsscript
Controller: asteroidhubOwner

Recommended setup:
- Enable Aim
- Enable Rapid Fire
- Enable Auto Kill Combo
- Enable Anti-Void (set height to 0)
- Enable Desync Mode + Teleport Packs
]]
})

InfoTab:CreateParagraph({
    Title = "Script Log",
    Content = [[
Version v2.1 (Desync + Delta Workspace Edition)
- Added predictive aim
- Added orbit system
- Added TP packs
- Added controls tab
- Added nil guards (crash proof)
- INSTANT teleport (no delay)
- Anti-Void fall protection
- Delta Workspace config system
- DESYNC MODE (Anti-Rubberband)
- Position Freeze & Save/Load
- Save/Load settings via ZArchiver
]]
})

InfoTab:CreateButton({
    Name = "Join Support Discord",
    Callback = function()
        local success, err = pcall(setclipboard, "https://discord.gg/zfFs5hkBPF")
        if success and Rayfield then Rayfield:Notify({Title = "Discord Copied", Content = "Invite copied to clipboard", Duration = 4}) end
    end
})

-- CLEANUP ON EXIT

game:GetService("Players").LocalPlayer.CharacterRemoving:Connect(function()
    DisableDesync()
end)

-- LOAD NOTIFICATION

if Rayfield then
    Rayfield:Notify({Title = "Asteroid Hub ☄️", Content = "Loaded
One more step before you proceed...