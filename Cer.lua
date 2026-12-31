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
