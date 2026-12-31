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
local pages, tabBtns = {}, {}
local function createTab(name, icon, order)
    local page = Instance.new("ScrollingFrame", content)
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = C_ACCENT
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = (order == 1)
    page.ZIndex = 2
    local layout = Instance.new("UIListLayout", page)
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    pages[name] = page

    local btn = Instance.new("TextButton", side)
    btn.Size = UDim2.new(1, -12, 0, 32)
    btn.Position = UDim2.new(0, 6, 0, 8 + (order - 1) * 36)
    btn.BackgroundColor3 = (order == 1) and C_ROW or C_SIDE
    btn.BackgroundTransparency = (order == 1) and 0.15 or 0.45
    btn.Text = "  " .. icon .. " | " .. name
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.TextColor3 = (order == 1) and C_TEXT or C_MUTED
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.ZIndex = 3
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    tabBtns[name] = btn

    btn.MouseButton1Click:Connect(function()
        for k, p in pairs(pages) do p.Visible = (k == name) end
        for k, b in pairs(tabBtns) do
            b.BackgroundColor3 = (k == name) and C_ROW or C_SIDE
            b.BackgroundTransparency = (k == name) and 0.15 or 0.45
            b.TextColor3 = (k == name) and C_TEXT or C_MUTED
        end
    end)
    return page
end

local function addSection(parent, title)
    local bar = Instance.new("Frame", parent)
    bar.Size = UDim2.new(1, -6, 0, 26)
    bar.BackgroundColor3 = C_SIDE
    bar.BackgroundTransparency = 0.2
    bar.ZIndex = 3
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 6)
    local lbl = Instance.new("TextLabel", bar)
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = ">>   " .. title .. "   <<"
    lbl.TextColor3 = C_TEXT
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.ZIndex = 4
end

local function addToggle(parent, label, default, callback)
    local row = Instance.new("TextButton", parent)
    row.Size = UDim2.new(1, -6, 0, 36)
    row.BackgroundColor3 = C_ROW
    row.BackgroundTransparency = 0.22
    row.Text = ""
    row.AutoButtonColor = false
    row.ZIndex = 3
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local txt = Instance.new("TextLabel", row)
    txt.Size = UDim2.new(1, -60, 1, 0)
    txt.Position = UDim2.new(0, 12, 0, 0)
    txt.BackgroundTransparency = 1
    txt.Text = label
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.TextColor3 = C_TEXT
    txt.Font = Enum.Font.GothamSemibold
    txt.TextSize = 12
    txt.ZIndex = 4

    local pillTrack = Instance.new("Frame", row)
    pillTrack.Size = UDim2.new(0, 36, 0, 18)
    pillTrack.Position = UDim2.new(1, -46, 0.5, -9)
    pillTrack.BackgroundColor3 = default and C_ACCENT or Color3.fromRGB(50, 44, 70)
    pillTrack.ZIndex = 4
    Instance.new("UICorner", pillTrack).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame", pillTrack)
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = default and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.ZIndex = 5
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local state = default
    row.MouseButton1Click:Connect(function()
        state = not state
        pillTrack.BackgroundColor3 = state and C_ACCENT or Color3.fromRGB(50, 44, 70)
        knob.Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
        callback(state)
    end)
end

local function addMultiDropdown(parent, label, items, selectedTable, onChanged)
    local holder = Instance.new("Frame", parent)
    holder.Size = UDim2.new(1, -6, 0, 38)
    holder.BackgroundColor3 = C_ROW
    holder.BackgroundTransparency = 0.22
    holder.ClipsDescendants = true
    holder.ZIndex = 3
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel", holder)
    lbl.Size = UDim2.new(0.45, 0, 0, 38)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = C_TEXT
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 12
    lbl.ZIndex = 4

    local boxBtn = Instance.new("TextButton", holder)
    boxBtn.Size = UDim2.new(0.5, -10, 0, 26)
    boxBtn.Position = UDim2.new(0.5, 0, 0, 6)
    boxBtn.BackgroundColor3 = C_SIDE
    boxBtn.BackgroundTransparency = 0.15
    boxBtn.TextColor3 = C_TEXT
    boxBtn.Font = Enum.Font.Gotham
    boxBtn.TextSize = 11
    boxBtn.ZIndex = 4
    Instance.new("UICorner", boxBtn).CornerRadius = UDim.new(0, 5)
    local bStroke = Instance.new("UIStroke", boxBtn)
    bStroke.Color = Color3.fromRGB(65, 52, 100)

    local function updateSummary()
        local names = {}
        for i, item in ipairs(items) do
            if selectedTable[i] then table.insert(names, item.name) end
        end
        if #names == 0 then boxBtn.Text = "None Selected  v"
        elseif #names == 1 then boxBtn.Text = names[1] .. "  v"
        else boxBtn.Text = #names .. " Selected (" .. names[1] .. "..)  v" end
    end
    updateSummary()

    local listHeight = math.min(#items * 26 + 4, 130)
    local list = Instance.new("ScrollingFrame", holder)
    list.Size = UDim2.new(1, -16, 0, listHeight)
    list.Position = UDim2.new(0, 8, 0, 42)
    list.BackgroundColor3 = C_BG
    list.BackgroundTransparency = 0.15
    list.ScrollBarThickness = 4
    list.ScrollBarImageColor3 = C_ACCENT
    list.CanvasSize = UDim2.new(0, 0, 0, #items * 26)
    list.ZIndex = 4
    Instance.new("UICorner", list).CornerRadius = UDim.new(0, 6)

    for i, item in ipairs(items) do
        local opt = Instance.new("TextButton", list)
        opt.Size = UDim2.new(1, -6, 0, 24)
        opt.Position = UDim2.new(0, 3, 0, (i - 1) * 26 + 2)
        opt.BackgroundColor3 = selectedTable[i] and Color3.fromRGB(48, 34, 78) or C_SIDE
        opt.BackgroundTransparency = 0.15
        opt.Text = (selectedTable[i] and "  [✓]  " or "  [   ]  ") .. item.label
        opt.TextXAlignment = Enum.TextXAlignment.Left
        opt.TextColor3 = selectedTable[i] and C_TEXT or C_MUTED
        opt.Font = Enum.Font.Gotham
        opt.TextSize = 11
        opt.ZIndex = 5
        Instance.new("UICorner", opt).CornerRadius = UDim.new(0, 4)

        opt.MouseButton1Click:Connect(function()
            selectedTable[i] = not selectedTable[i]
            opt.BackgroundColor3 = selectedTable[i] and Color3.fromRGB(48, 34, 78) or C_SIDE
            opt.Text = (selectedTable[i] and "  [✓]  " or "  [   ]  ") .. item.label
            opt.TextColor3 = selectedTable[i] and C_TEXT or C_MUTED
            updateSummary()
            onChanged()
        end)
    end

    local open = false
    boxBtn.MouseButton1Click:Connect(function()
        open = not open
        holder.Size = open and UDim2.new(1, -6, 0, 48 + listHeight) or UDim2.new(1, -6, 0, 38)
    end)
end
local function addSingleDropdown(parent, label, getItems, defaultText, onSelect, hasRefresh)
    local holder = Instance.new("Frame", parent)
    holder.Size = UDim2.new(1, -6, 0, 38)
    holder.BackgroundColor3 = C_ROW
    holder.BackgroundTransparency = 0.22
    holder.ClipsDescendants = true
    holder.ZIndex = 3
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel", holder)
    lbl.Size = UDim2.new(0.45, 0, 0, 38)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = C_TEXT
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 12
    lbl.ZIndex = 4

    local wOffset = hasRefresh and -42 or -10
    local boxBtn = Instance.new("TextButton", holder)
    boxBtn.Size = UDim2.new(0.5, wOffset, 0, 26)
    boxBtn.Position = UDim2.new(0.5, 0, 0, 6)
    boxBtn.BackgroundColor3 = C_SIDE
    boxBtn.BackgroundTransparency = 0.15
    boxBtn.Text = defaultText .. "  v"
    boxBtn.TextColor3 = C_TEXT
    boxBtn.Font = Enum.Font.Gotham
    boxBtn.TextSize = 11
    boxBtn.ZIndex = 4
    Instance.new("UICorner", boxBtn).CornerRadius = UDim.new(0, 5)

    local list = Instance.new("ScrollingFrame", holder)
    list.Size = UDim2.new(1, -16, 0, 90)
    list.Position = UDim2.new(0, 8, 0, 42)
    list.BackgroundColor3 = C_BG
    list.BackgroundTransparency = 0.15
    list.ScrollBarThickness = 4
    list.ZIndex = 4
    Instance.new("UICorner", list).CornerRadius = UDim.new(0, 6)

    local open = false
    local function populate()
        for _, c in ipairs(list:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        local items = getItems()
        list.CanvasSize = UDim2.new(0, 0, 0, #items * 24)
        for i, item in ipairs(items) do
            local opt = Instance.new("TextButton", list)
            opt.Size = UDim2.new(1, -6, 0, 22)
            opt.Position = UDim2.new(0, 3, 0, (i - 1) * 24 + 2)
            opt.BackgroundColor3 = C_SIDE
            opt.BackgroundTransparency = 0.15
            opt.Text = "  " .. item.label
            opt.TextXAlignment = Enum.TextXAlignment.Left
            opt.TextColor3 = C_TEXT
            opt.Font = Enum.Font.Gotham
            opt.TextSize = 11
            opt.ZIndex = 5
            Instance.new("UICorner", opt).CornerRadius = UDim.new(0, 4)
            opt.MouseButton1Click:Connect(function()
                boxBtn.Text = item.label .. "  v"
                open = false
                holder.Size = UDim2.new(1, -6, 0, 38)
                onSelect(item)
            end)
        end
    end

    if hasRefresh then
        local ref = Instance.new("TextButton", holder)
        ref.Size = UDim2.new(0, 26, 0, 26)
        ref.Position = UDim2.new(1, -34, 0, 6)
        ref.BackgroundColor3 = C_SIDE
        ref.BackgroundTransparency = 0.15
        ref.Text = "↻"
        ref.TextColor3 = C_ACCENT
        ref.Font = Enum.Font.GothamBold
        ref.TextSize = 14
        ref.ZIndex = 4
        Instance.new("UICorner", ref).CornerRadius = UDim.new(0, 5)
        ref.MouseButton1Click:Connect(function()
            local items = getItems()
            if #items > 0 then boxBtn.Text = items[1].label .. "  v"; onSelect(items[1]) end
            if open then populate() end
        end)
    end

    boxBtn.MouseButton1Click:Connect(function()
        open = not open
        if open then populate() end
        holder.Size = open and UDim2.new(1, -6, 0, 138) or UDim2.new(1, -6, 0, 38)
    end)
end

local function addSlider(parent, labelText, minV, maxV, defaultV, onChange)
    local row = Instance.new("Frame", parent)
    row.Size = UDim2.new(1, -6, 0, 42)
    row.BackgroundColor3 = C_ROW
    row.BackgroundTransparency = 0.22
    row.ZIndex = 3
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(0.45, 0, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = C_TEXT
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 12
    lbl.ZIndex = 4

    local val = Instance.new("TextLabel", row)
    val.Size = UDim2.new(0, 34, 1, 0)
    val.Position = UDim2.new(0.45, 0, 0, 0)
    val.BackgroundTransparency = 1
    val.Text = tostring(defaultV)
    val.TextColor3 = C_TEXT
    val.Font = Enum.Font.GothamBold
    val.TextSize = 11
    val.ZIndex = 4

    local bg = Instance.new("TextButton", row)
    bg.Size = UDim2.new(0.42, 0, 0, 6)
    bg.Position = UDim2.new(0.55, 0, 0.5, -3)
    bg.BackgroundColor3 = C_BG
    bg.Text = ""
    bg.ZIndex = 4
    Instance.new("UICorner", bg).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame", bg)
    fill.Size = UDim2.new((defaultV - minV) / (maxV - minV), 0, 1, 0)
    fill.BackgroundColor3 = C_ACCENT
    fill.ZIndex = 5
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame", fill)
    knob.Size = UDim2.new(0, 12, 0, 12)
    knob.Position = UDim2.new(1, -6, 0.5, -6)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.ZIndex = 6
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local dragging = false
    local function update(input)
        local pct = math.clamp((input.Position.X - bg.AbsolutePosition.X) / bg.AbsoluteSize.X, 0, 1)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        local v = math.floor((minV + pct * (maxV - minV)) * 10) / 10
        val.Text = tostring(v)
        onChange(v)
    end
    bg.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true; update(i) end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then update(i) end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end
