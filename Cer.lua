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

-- 1. Timed / Server Bosses (Top Priority)
local TIMED_BOSSES = {
    {name = "Zoro", label = "Zoro (Boss)"},
    {name = "Shanks", label = "Shanks (Boss)"},
    {name = "Sung Jin-Woo", label = "Sung Jin-Woo (Boss)"},
    {name = "Grimmjow", label = "Grimmjow (Boss)"},
    {name = "Choso", label = "Choso (Boss)"},
    {name = "Killua", label = "Killua (Boss)"},
    {name = "Guts", label = "Guts (Boss)"},
    {name = "Kizaru", label = "Kizaru (Boss)"}
}

-- 2. Quest Bosses (Priority 1)
local QUEST_BOSSES = {
    {name = "Usopp", label = "Usopp (Lv 70+)"},
    {name = "Yasopp", label = "Yasopp (Lv 260+)"},
    {name = "Igris", label = "Igris (Lv 500+)"},
    {name = "Nelliel", label = "Nelliel (Lv 910+)"},
    {name = "Sengoku", label = "Sengoku (Lv 1400+)"}
}

-- 3. Normal Mobs (Priority 2)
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
    {name = "Kuma", label = "Kuma (Lv 1220+)"}
}

local cfg = {
    farmNicholas = false,
    autoBell = false,
    autoPresent = false,
    farmTimed = false,
    farmQuest = false,
    farmMob = false,
    autoEquip = true,
    noclip = true,
    selectedTimed = {[1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [6] = true, [7] = true, [8] = true},
    selectedQuest = {[1] = true},
    selectedMobs = {[1] = true},
    weapon = "None",
    method = "Behind",
    dist = 4,
    speed = 85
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
main.Size = UDim2.new(0, 480, 0, 310)
main.Position = UDim2.new(0.5, -240, 0.5, -155)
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
bgImg.Position = UDim2.new(0, 0, 0, 0)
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

-- Create Tabs: Main, Event, Settings
local mainTab = createTab("Main", "👤", 1)
local eventTab = createTab("Event", "🎁", 2)
local setTab = createTab("Settings", "⚙", 3)

-- MAIN TAB
addSection(mainTab, "Timed Bosses (Top Priority)")
addMultiDropdown(mainTab, "Select Timed", TIMED_BOSSES, cfg.selectedTimed, function() lockedTarget = nil end)
addToggle(mainTab, "Farm Timed Bosses", false, function(v) cfg.farmTimed = v; lockedTarget = nil end)

addSection(mainTab, "Quest Bosses (Priority 1)")
addMultiDropdown(mainTab, "Select Quest Boss", QUEST_BOSSES, cfg.selectedQuest, function() lockedTarget = nil end)
addToggle(mainTab, "Farm Quest Bosses", false, function(v) cfg.farmQuest = v; lockedTarget = nil end)

addSection(mainTab, "Normal Mobs (Priority 2)")
addMultiDropdown(mainTab, "Select Mobs", NORMAL_MOBS, cfg.selectedMobs, function() lockedTarget = nil end)
addToggle(mainTab, "Farm Normal Mobs", false, function(v) cfg.farmMob = v; lockedTarget = nil end)

-- EVENT TAB (Christmas Presents + Nicholas Boss + Christmas Bell)
addSection(eventTab, "Christmas Event")
addToggle(eventTab, "Auto Collect Presents (1.5s)", false, function(v) cfg.autoPresent = v; lockedTarget = nil end)
addToggle(eventTab, "Farm Nicholas (Event Boss)", false, function(v) cfg.farmNicholas = v; lockedTarget = nil end)
addToggle(eventTab, "Auto Ring Christmas Bell", false, function(v) cfg.autoBell = v end)

-- SETTINGS TAB
addSection(setTab, "Combat & Tween Settings")
addToggle(setTab, "Auto Equip Weapon", true, function(v) cfg.autoEquip = v end)
addSingleDropdown(setTab, "Weapon", function()
    local tools, seen = {}, {}
    for _, container in ipairs({LP.Backpack, LP.Character}) do
        if container then
            for _, t in ipairs(container:GetChildren()) do
                if t:IsA("Tool") and not seen[t.Name] then seen[t.Name] = true; table.insert(tools, {name = t.Name, label = t.Name}) end
            end
        end
    end
    if #tools == 0 then table.insert(tools, {name = "None", label = "No Tools Found"}) end
    return tools
end, "Auto / Refresh", function(item) cfg.weapon = item.name end, true)

addSingleDropdown(setTab, "Hit Position", function()
    return {{name = "Behind", label = "Behind"}, {name = "Above", label = "Above"}, {name = "Below", label = "Below"}}
end, "Behind", function(item) cfg.method = item.name end, false)

addSlider(setTab, "Distance Offset", 1, 15, cfg.dist, function(v) cfg.dist = v end)
addSlider(setTab, "Tween Speed", 25, 220, cfg.speed, function(v) cfg.speed = v end)
addToggle(setTab, "Noclip During Tween", true, function(v) cfg.noclip = v end)
local function getOffsetCFrame()
    local d = cfg.dist
    if cfg.method == "Above" then return CFrame.new(0, d, 0) * CFrame.Angles(math.rad(-90), 0, 0)
    elseif cfg.method == "Below" then return CFrame.new(0, -d, 0) * CFrame.Angles(math.rad(90), 0, 0)
    else return CFrame.new(0, 0, d) end
end

local function isAlive(model)
    if not model or not model.Parent then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    local tHrp = model:FindFirstChild("HumanoidRootPart")
    return hum ~= nil and hum.Health > 0 and tHrp ~= nil
end

local function getActiveNames(items, selectedTable)
    local names = {}
    for i, item in ipairs(items) do
        if selectedTable[i] then names[item.name] = true end
    end
    return names
end

local function findClosestInEnemyNPCs(nameMap)
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or not next(nameMap) then return nil end

    local ignore = workspace:FindFirstChild("Ignore")
    local chars = ignore and ignore:FindFirstChild("Characters")
    local npcs = chars and chars:FindFirstChild("NPCs")
    local enemies = npcs and npcs:FindFirstChild("EnemyNPCs")
    if not enemies then return nil end

    local closest, shortest = nil, math.huge
    for _, obj in ipairs(enemies:GetChildren()) do
        if nameMap[obj.Name] and obj:IsA("Model") and isAlive(obj) then
            local dist = (hrp.Position - obj.HumanoidRootPart.Position).Magnitude
            if dist < shortest then
                shortest = dist
                closest = obj
            end
        end
    end
    return closest
end

local function findClosestPresent()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil, nil end

    local ignore = workspace:FindFirstChild("Ignore")
    local xmas = ignore and ignore:FindFirstChild("Christmas")
    local runtime = xmas and xmas:FindFirstChild("Runtime")
    if not runtime then return nil, nil end

    local closestObj, closestPart, shortest = nil, nil, math.huge
    for _, obj in ipairs(runtime:GetChildren()) do
        local part = nil
        if obj:IsA("BasePart") then
            part = obj
        elseif obj:IsA("Model") then
            part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
        end
        if part then
            local dist = (hrp.Position - part.Position).Magnitude
            if dist < shortest then
                shortest = dist
                closestObj = obj
                closestPart = part
            end
        end
    end
    return closestObj, closestPart
end

local function getChristmasBell()
    local ignore = workspace:FindFirstChild("Ignore")
    local chars = ignore and ignore:FindFirstChild("Characters")
    local npcs = chars and chars:FindFirstChild("NPCs")
    local friendly = npcs and npcs:FindFirstChild("FriendlyNPCs")
    local gatehaven = friendly and friendly:FindFirstChild("Gatehaven")
    local bell = gatehaven and gatehaven:FindFirstChild("Christmas Bell")
    if not bell then return nil, nil end

    local part = bell:IsA("BasePart") and bell or (bell.PrimaryPart or bell:FindFirstChildWhichIsA("BasePart", true))
    return bell, part
end

local function triggerPrompt(targetObj)
    for _, desc in ipairs(targetObj:GetDescendants()) do
        if desc:IsA("ProximityPrompt") then
            if desc.HoldDuration <= 0.1 and fireproximityprompt then
                fireproximityprompt(desc)
            else
                pcall(function() desc:InputHoldBegin() end)
                if fireproximityprompt then
                    pcall(function() fireproximityprompt(desc) end)
                end
            end
        end
    end
end

local function equipSelectedWeapon(char, hum)
    if not cfg.autoEquip then return end
    if cfg.weapon ~= "None" then
        local tool = char:FindFirstChild(cfg.weapon) or LP.Backpack:FindFirstChild(cfg.weapon)
        if tool and tool.Parent == LP.Backpack then hum:EquipTool(tool) end
    elseif not char:FindFirstChildOfClass("Tool") then
        local firstTool = LP.Backpack:FindFirstChildOfClass("Tool")
        if firstTool then cfg.weapon = firstTool.Name; hum:EquipTool(firstTool) end
    end
end

local function fireM1()
    local remotes = RS:FindFirstChild("Remotes")
    local events = remotes and remotes:FindFirstChild("Events")
    local m1 = events and events:FindFirstChild("M1")
    if m1 then
        m1:FireServer("Action", 1)
    end
end

RunService.Stepped:Connect(function()
    if (cfg.farmNicholas or cfg.autoBell or cfg.autoPresent or cfg.farmTimed or cfg.farmQuest or cfg.farmMob) and cfg.noclip and LP.Character then
        for _, part in ipairs(LP.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end)
task.spawn(function()
    local lastAttack, lastBellTry = 0, 0
    local holdingPresent, presentHoldStart = nil, 0

    while gui and gui.Parent do
        local ok, err = pcall(function()
            local char = LP.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")

            if not cfg.farmNicholas and not cfg.autoBell and not cfg.autoPresent and not cfg.farmTimed and not cfg.farmQuest and not cfg.farmMob then
                lockedTarget = nil
                holdingPresent = nil
                statusLbl.Text = "Status: Idle"
                return
            end
            if not hrp or not hum then
                statusLbl.Text = "Status: Respawning..."
                return
            end

            -- 1. Top Priority: Auto Collect Presents (holds 1.5s prompt cleanly)
            if cfg.autoPresent then
                local presentObj, presentPart = findClosestPresent()
                if presentObj and presentPart then
                    local goal = presentPart.CFrame * CFrame.new(0, 2, 0)
                    local diff = goal.Position - hrp.Position
                    local dist = diff.Magnitude

                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero

                    if dist > 4 then
                        holdingPresent = nil
                        statusLbl.Text = "Gift:\n" .. presentObj.Name .. " (" .. math.floor(dist) .. "m)"
                        local step = math.min(dist, cfg.speed * 0.05)
                        hrp.CFrame = CFrame.new(hrp.Position + diff.Unit * step)
                    else
                        hrp.CFrame = goal
                        if holdingPresent ~= presentObj then
                            holdingPresent = presentObj
                            presentHoldStart = tick()
                            triggerPrompt(presentObj)
                        end
                        local elapsed = tick() - presentHoldStart
                        statusLbl.Text = string.format("Opening Gift:\n%.1f / 1.6s", math.min(elapsed, 1.6))
                        if elapsed >= 1.75 then
                            for _, desc in ipairs(presentObj:GetDescendants()) do
                                if desc:IsA("ProximityPrompt") then
                                    pcall(function() desc:InputHoldEnd() end)
                                end
                            end
                            holdingPresent = nil
                        end
                    end
                    return
                else
                    holdingPresent = nil
                end
            end

            equipSelectedWeapon(char, hum)

            local timedMap = cfg.farmTimed and getActiveNames(TIMED_BOSSES, cfg.selectedTimed) or {}
            local questMap = cfg.farmQuest and getActiveNames(QUEST_BOSSES, cfg.selectedQuest) or {}
            local mobMap = cfg.farmMob and getActiveNames(NORMAL_MOBS, cfg.selectedMobs) or {}

            -- 2. Event Boss Priority: Nicholas
            local nicholasAlive = findClosestInEnemyNPCs({["Nicholas"] = true})
            if cfg.farmNicholas and nicholasAlive then
                lockedTarget = nicholasAlive
            end

            -- Auto Ring Christmas Bell when Nicholas is not currently spawned
            if cfg.autoBell and not nicholasAlive and not isAlive(lockedTarget) then
                local bellObj, bellPart = getChristmasBell()
                if bellObj and bellPart then
                    local goal = bellPart.CFrame * CFrame.new(0, 0, 3)
                    local diff = goal.Position - hrp.Position
                    local dist = diff.Magnitude

                    statusLbl.Text = "Bell:\nRinging (" .. math.floor(dist) .. "m)"
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero

                    if dist > 4 then
                        local step = math.min(dist, cfg.speed * 0.05)
                        hrp.CFrame = CFrame.new(hrp.Position + diff.Unit * step)
                    else
                        hrp.CFrame = goal
                        if tick() - lastBellTry >= 1.2 then
                            lastBellTry = tick()
                            triggerPrompt(bellObj)
                        end
                    end
                    return
                end
            end

            -- 3. Timed Boss Priority
            if not isAlive(lockedTarget) and next(timedMap) then
                local tb = findClosestInEnemyNPCs(timedMap)
                if tb then lockedTarget = tb end
            end

            -- 4. Quest Boss Priority
            if not isAlive(lockedTarget) and next(questMap) then
                local qb = findClosestInEnemyNPCs(questMap)
                if qb then lockedTarget = qb end
            end

            -- Acquire target if previous target died
            if not isAlive(lockedTarget) then
                lockedTarget = nil
                if cfg.farmNicholas and nicholasAlive then lockedTarget = nicholasAlive end
                if not lockedTarget and next(timedMap) then lockedTarget = findClosestInEnemyNPCs(timedMap) end
                if not lockedTarget and next(questMap) then lockedTarget = findClosestInEnemyNPCs(questMap) end
                if not lockedTarget and next(mobMap) then lockedTarget = findClosestInEnemyNPCs(mobMap) end
            end

            if lockedTarget and isAlive(lockedTarget) then
                local tHrp = lockedTarget.HumanoidRootPart
                local goal = tHrp.CFrame * getOffsetCFrame()
                local diff = goal.Position - hrp.Position
                local dist = diff.Magnitude

                statusLbl.Text = "Tweening:\n" .. lockedTarget.Name .. " (" .. math.floor(dist) .. "m)"

                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                if dist > 3 then
                    local step = math.min(dist, cfg.speed * 0.05)
                    hrp.CFrame = CFrame.new(hrp.Position + diff.Unit * step) * goal.Rotation
                else
                    hrp.CFrame = goal
                end

                if dist <= 10 and tick() - lastAttack >= 0.12 then
                    lastAttack = tick()
                    fireM1()
                end
            else
                hrp.AssemblyLinearVelocity = Vector3.zero
                statusLbl.Text = "Status:\nWaiting Spawn..."
            end
        end)

        if not ok then
            statusLbl.Text = "Err:\n" .. tostring(err):sub(1, 30)
        end
        task.wait(0.05)
    end
end)
