local uiParent = (gethui and gethui()) or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
if uiParent:FindFirstChild("HubUI") then
    uiParent.HubUI:Destroy()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local BG_ASSET_ID = "rbxassetid://5206932266"
local STRIKES_CENTER = Vector3.new(141, 3723, 999)

-- 1. Timed / Server Bosses (Main Tab - Top Priority)
local TIMED_BOSSES = {
    {name = "Zoro", label = "Zoro (Boss)"},
    {name = "Shanks", label = "Shanks (Boss)"},
    {name = "Sung Jin-Woo", label = "Sung Jin-Woo (Boss)"},
    {name = "Grimmjow", label = "Grimmjow (Boss)"},
    {name = "Choso", label = "Choso (Boss)"},
    {name = "Killua", label = "Killua (Boss)"},
    {name = "Guts", label = "Guts (Boss)"},
    {name = "Kizaru", label = "Kizaru (Boss)"},
    {name = "Daki & Gyutaro", names = {"Daki", "Gyutaro"}, label = "Daki & Gyutaro (Boss)"}
}

-- 2. Quest Bosses (Main Tab - Priority 1)
local QUEST_BOSSES = {
    {name = "Usopp", label = "Usopp (Lv 70+)"},
    {name = "Yasopp", label = "Yasopp (Lv 260+)"},
    {name = "Igris", label = "Igris (Lv 500+)"},
    {name = "Nelliel", label = "Nelliel (Lv 910+)"},
    {name = "Sengoku", label = "Sengoku (Lv 1400+)"},
    {name = "Rui", label = "Rui (Boss)"}
}

-- 3. Normal Mobs (Main Tab - Priority 2)
local NORMAL_MOBS = {
    {name = "Bandit", label = "Bandit (Lv 1+)"},
    {name = "Bandit Brute", label = "Bandit Brute (Lv 35+)"},
    {name = "Mountain Bandit", label = "Mountain Bandit (Lv 110+)"},
    {name = "Lucky Roo", label = "Lucky Roo (Lv 190+)"},
    {name = "Goblin", label = "Goblin (Lv 310+)"},
    {name = "High Orc", label = "High Orc (Lv 420+)"},
    {name = "Hollow", label = "Hollow (Lv 560+)"},
    {name = "Fraccion", label = "Fraccion (Lv 740+)"},
    {name = "Marine", label = "Marine (Lv 1010+)"},
    {name = "Kuma", label = "Kuma (Lv 1220+)"},
    {name = "Lesser Demon", label = "Lesser Demon (Lv 1500+)"}
}

-- 4. Endless Dream Vision Priority (5 = Mythic -> 1 = Common, -99 = Never Pick)
local VISION_TIERS = {
    ["Void Heart"] = 5,
    ["Thermal Shock"] = 4, ["Last Moon"] = 4,
    ["Glass Heart"] = -99,
    ["Chain Reaction"] = 3, ["Blood Moon"] = 3, ["Last Stand"] = 3, ["Frostbite"] = 3,
    ["Storm Call"] = 3, ["Falling Stars"] = 3, ["Doom Mark"] = 3, ["Guardian Moon"] = 3,
    ["Shatter"] = 3, ["Overcharge"] = 3, ["Thorns"] = 3, ["Rising Dream"] = 3,
    ["Second Wind"] = 2, ["Deep Breath"] = 2, ["Keen Eye"] = 2, ["Opening Strike"] = 2,
    ["Blaze"] = 2, ["Venom"] = 2, ["Restless Souls"] = 2, ["Tidal Pull"] = 2,
    ["Wildfire"] = 2, ["Plague"] = 2,
    ["Quick Hands"] = 1, ["Iron Skin"] = 1, ["Sharp Edge"] = 1, ["Light Feet"] = 1,
    ["Thick Blood"] = 1, ["Shockwave"] = 1, ["Lucky Dice"] = 1,
}

local VISION_LOOKUP = {}
for name, tier in pairs(VISION_TIERS) do
    VISION_LOOKUP[string.lower(name)] = {name = name, tier = tier}
end

local cfg = {
    farmTimed = false, farmQuest = false, farmMob = false,
    selectedTimed = {[1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [6] = true, [7] = true, [8] = true, [9] = true},
    selectedQuest = {[1] = true},
    selectedMobs = {[1] = true},
    autoPresent = false, farmNicholas = false, autoBell = false,
    dungeonFarm = false, autoVision = false, autoDoor = false, doorMode = "Priority",
    strikesFarm = false, autoRule = false, ruleChoice = 1,
    strikesOffX = 0, strikesOffY = 0, strikesOffZ = 0,
    autoEquip = true, noclip = true, weapon = "None", method = "Behind", dist = 4, speed = 85
}

local lockedTarget = nil

local C_BG = Color3.fromRGB(16, 13, 24)
local C_SIDE = Color3.fromRGB(22, 18, 34)
local C_ROW = Color3.fromRGB(30, 24, 46)
local C_ACCENT = Color3.fromRGB(157, 78, 221)
local C_TEXT = Color3.fromRGB(240, 238, 248)
local C_MUTED = Color3.fromRGB(185, 178, 206)
local gui = Instance.new("ScreenGui")
gui.Name = "HubUI"
gui.ResetOnSpawn = false
gui.Parent = uiParent

local reopenBtn = Instance.new("TextButton", gui)
reopenBtn.Size = UDim2.new(0, 44, 0, 44)
reopenBtn.Position = UDim2.new(0.08, 0, 0.2, 0)
reopenBtn.BackgroundColor3 = C_SIDE
reopenBtn.Text = "K"
reopenBtn.TextColor3 = C_ACCENT
reopenBtn.Font = Enum.Font.GothamBlack
reopenBtn.TextSize = 20
reopenBtn.Visible = false
reopenBtn.Active = true
reopenBtn.Draggable = true
Instance.new("UICorner", reopenBtn).CornerRadius = UDim.new(1, 0)
local rStroke = Instance.new("UIStroke", reopenBtn)
rStroke.Color = C_ACCENT
rStroke.Thickness = 2

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 480, 0, 315)
main.Position = UDim2.new(0.5, -240, 0.5, -157)
main.BackgroundColor3 = C_BG
main.ClipsDescendants = true
main.Active = true
main.Draggable = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)
local mStroke = Instance.new("UIStroke", main)
mStroke.Color = Color3.fromRGB(52, 40, 82)
mStroke.Thickness = 1.5

local bgImg = Instance.new("ImageLabel", main)
bgImg.Size = UDim2.new(1, 0, 1, 0)
bgImg.BackgroundTransparency = 1
bgImg.Image = BG_ASSET_ID
bgImg.ScaleType = Enum.ScaleType.Crop
bgImg.ZIndex = 0
Instance.new("UICorner", bgImg).CornerRadius = UDim.new(0, 8)

local bgTint = Instance.new("Frame", main)
bgTint.Size = UDim2.new(1, 0, 1, 0)
bgTint.BackgroundColor3 = C_BG
bgTint.BackgroundTransparency = 0.45
bgTint.BorderSizePixel = 0
bgTint.ZIndex = 1
Instance.new("UICorner", bgTint).CornerRadius = UDim.new(0, 8)

local topBar = Instance.new("Frame", main)
topBar.Size = UDim2.new(1, 0, 0, 34)
topBar.BackgroundColor3 = C_SIDE
topBar.BackgroundTransparency = 0.2
topBar.BorderSizePixel = 0
topBar.ZIndex = 2
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 8)

local titleLbl = Instance.new("TextLabel", topBar)
titleLbl.Size = UDim2.new(1, -90, 1, 0)
titleLbl.Position = UDim2.new(0, 14, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "Kim's Hub"
titleLbl.TextColor3 = C_TEXT
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 13
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.ZIndex = 3

local minBtn = Instance.new("TextButton", topBar)
minBtn.Size = UDim2.new(0, 26, 0, 26)
minBtn.Position = UDim2.new(1, -60, 0, 4)
minBtn.BackgroundTransparency = 1
minBtn.Text = "—"
minBtn.TextColor3 = C_TEXT
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 13
minBtn.ZIndex = 3

local closeBtn = Instance.new("TextButton", topBar)
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -30, 0, 4)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "✕"
closeBtn.TextColor3 = C_TEXT
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.ZIndex = 3

minBtn.MouseButton1Click:Connect(function() main.Visible = false; reopenBtn.Visible = true end)
reopenBtn.MouseButton1Click:Connect(function() main.Visible = true; reopenBtn.Visible = false end)
closeBtn.MouseButton1Click:Connect(function()
    cfg.farmNicholas = false; cfg.autoBell = false; cfg.autoPresent = false
    cfg.farmTimed = false; cfg.farmQuest = false; cfg.farmMob = false
    cfg.dungeonFarm = false; cfg.autoVision = false; cfg.autoDoor = false
    cfg.strikesFarm = false; cfg.autoRule = false
    gui:Destroy()
end)

local side = Instance.new("Frame", main)
side.Size = UDim2.new(0, 125, 1, -36)
side.Position = UDim2.new(0, 0, 0, 36)
side.BackgroundColor3 = C_SIDE
side.BackgroundTransparency = 0.25
side.BorderSizePixel = 0
side.ZIndex = 2

local statusLbl = Instance.new("TextLabel", side)
statusLbl.Size = UDim2.new(1, -12, 0, 46)
statusLbl.Position = UDim2.new(0, 6, 1, -52)
statusLbl.BackgroundColor3 = C_BG
statusLbl.BackgroundTransparency = 0.2
statusLbl.Text = "Status: Idle"
statusLbl.TextColor3 = C_MUTED
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 10
statusLbl.TextWrapped = true
statusLbl.ZIndex = 3
Instance.new("UICorner", statusLbl).CornerRadius = UDim.new(0, 6)

local content = Instance.new("Frame", main)
content.Size = UDim2.new(1, -133, 1, -42)
content.Position = UDim2.new(0, 129, 0, 38)
content.BackgroundTransparency = 1
content.ZIndex = 2
