local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local SCRIPT_NAME = "Flux"
local SCRIPT_CREATOR = "Xeno"
local SCRIPT_VERSION = "1.0"

local BASE_W = 400
local BASE_H = 250
local CONFIG_FILE = "FluxConfig.json"

local CONFIG = {
    lang = "id",
    theme = "Dark",
    uiSize = "medium",
    fpsLimit = 60,
    antiAfk = false,
}

pcall(function()
    if readfile and isfile and isfile(CONFIG_FILE) then
        local data = HttpService:JSONDecode(readfile(CONFIG_FILE))
        for k, v in pairs(data) do CONFIG[k] = v end
    end
end)

local function saveConfig()
    pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode(CONFIG))
    end)
end

local function safeCall(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then warn("[Flux] " .. tostring(err)) end
    return ok, err
end

if PlayerGui:FindFirstChild("Flux") then
    PlayerGui.Flux:Destroy()
end

local THEMES = {
    Dark = {
        bg = Color3.fromRGB(16, 18, 24),
        panel = Color3.fromRGB(20, 24, 33),
        header = Color3.fromRGB(26, 32, 44),
        accent = Color3.fromRGB(90, 170, 255),
        accentSoft = Color3.fromRGB(60, 120, 200),
        text = Color3.fromRGB(230, 235, 245),
        subtext = Color3.fromRGB(150, 160, 180),
        btn = Color3.fromRGB(32, 38, 50),
        btnHover = Color3.fromRGB(46, 54, 70),
        bar = Color3.fromRGB(42, 48, 62),
        border = Color3.fromRGB(80, 130, 200),
    },
    Light = {
        bg = Color3.fromRGB(235, 240, 250),
        panel = Color3.fromRGB(245, 248, 255),
        header = Color3.fromRGB(215, 225, 240),
        accent = Color3.fromRGB(40, 110, 200),
        accentSoft = Color3.fromRGB(90, 150, 220),
        text = Color3.fromRGB(20, 25, 35),
        subtext = Color3.fromRGB(90, 100, 120),
        btn = Color3.fromRGB(205, 215, 230),
        btnHover = Color3.fromRGB(185, 200, 220),
        bar = Color3.fromRGB(195, 205, 220),
        border = Color3.fromRGB(120, 160, 210),
    },
    Amoled = {
        bg = Color3.fromRGB(0, 0, 0),
        panel = Color3.fromRGB(6, 6, 10),
        header = Color3.fromRGB(10, 12, 18),
        accent = Color3.fromRGB(80, 180, 255),
        accentSoft = Color3.fromRGB(50, 120, 200),
        text = Color3.fromRGB(240, 245, 255),
        subtext = Color3.fromRGB(130, 140, 160),
        btn = Color3.fromRGB(14, 16, 24),
        btnHover = Color3.fromRGB(24, 28, 40),
        bar = Color3.fromRGB(20, 24, 34),
        border = Color3.fromRGB(60, 130, 210),
    },
}

local LANG = {
    id = {
        tab_dashboard = "Dashboard",
        tab_menu = "Menu",
        tab_info = "Informasi",
        profile = "Profil",
        username = "Username",
        displayname = "Nama Tampilan",
        live_char = "Live Karakter",
        monitor = "Monitor",
        fps = "FPS",
        ping = "Ping",
        cpu = "CPU",
        optim = "Optimisasi",
        optim_full = "Jalankan Optimisasi Penuh",
        preset = "Preset Grafis",
        low = "Low",
        normal = "Normal",
        high = "High",
        custom = "Custom Grafis",
        sunrays = "SunRaysEffect",
        bloom = "BloomEffect",
        blur = "BlurEffect",
        posteffect = "PostEffect",
        part = "3D / Part Quality",
        render = "Render Distance",
        fog = "Fog Density",
        ambient = "Ambient Level",
        gracieyl = "Gracieyl",
        unlock_fps = "Unlock FPS",
        anti_afk = "Anti-AFK",
        info = "Informasi",
        script_name = "Nama Script",
        creator = "Creator",
        version = "Version",
        description = "Deskripsi",
        desc_text = "Flux adalah GUI optimizer dan monitoring untuk Roblox yang berjalan di Delta Executor Android. Menyediakan pengaturan grafis, monitoring performa, preview karakter, dan penyesuaian tampilan.",
        language = "Bahasa",
        theme = "Tema",
        ui_size = "Ukuran UI",
        small = "Kecil",
        medium = "Sedang",
        large = "Besar",
        on = "Aktif",
        off = "Mati",
        opt_done = "Optimisasi selesai",
    },
    en = {
        tab_dashboard = "Dashboard",
        tab_menu = "Menu",
        tab_info = "Information",
        profile = "Profile",
        username = "Username",
        displayname = "Display Name",
        live_char = "Live Character",
        monitor = "Monitor",
        fps = "FPS",
        ping = "Ping",
        cpu = "CPU",
        optim = "Optimization",
        optim_full = "Run Full Optimization",
        preset = "Graphics Preset",
        low = "Low",
        normal = "Normal",
        high = "High",
        custom = "Custom Graphics",
        sunrays = "SunRaysEffect",
        bloom = "BloomEffect",
        blur = "BlurEffect",
        posteffect = "PostEffect",
        part = "3D / Part Quality",
        render = "Render Distance",
        fog = "Fog Density",
        ambient = "Ambient Level",
        gracieyl = "Gracieyl",
        unlock_fps = "Unlock FPS",
        anti_afk = "Anti-AFK",
        info = "Information",
        script_name = "Script Name",
        creator = "Creator",
        version = "Version",
        description = "Description",
        desc_text = "Flux is an optimizer and monitoring GUI for Roblox running on Delta Executor Android. Provides graphics settings, performance monitoring, character preview, and appearance adjustment.",
        language = "Language",
        theme = "Theme",
        ui_size = "UI Size",
        small = "Small",
        medium = "Medium",
        large = "Large",
        on = "On",
        off = "Off",
        opt_done = "Optimization done",
    },
}

local refreshFns = {}
local SIZE_SCALE = { small = 0.85, medium = 1.0, large = 1.15 }

local function T(key)
    local tbl = LANG[CONFIG.lang] or LANG.id
    return tbl[key] or key
end

local function getTheme()
    return THEMES[CONFIG.theme] or THEMES.Dark
end

local function addCorner(inst, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 16)
    c.Parent = inst
    return c
end

local function addStroke(inst, transparency)
    local s = Instance.new("UIStroke")
    s.Color = getTheme().border
    s.Thickness = 1.5
    s.Transparency = transparency or 0.25
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = inst
    return s
end

local screen = Instance.new("ScreenGui")
screen.Name = "Flux"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screen.DisplayOrder = 999
screen.Parent = PlayerGui

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "Toggle"
toggleBtn.Size = UDim2.new(0, 56, 0, 56)
toggleBtn.Position = UDim2.new(0, 16, 0.5, -28)
toggleBtn.Text = ""
toggleBtn.BorderSizePixel = 0
toggleBtn.Active = true
toggleBtn.AutoButtonColor = false
toggleBtn.BackgroundColor3 = getTheme().panel
toggleBtn.BackgroundTransparency = 0.1
toggleBtn.Parent = screen
addCorner(toggleBtn, 28)
addStroke(toggleBtn, 0.15)

local toggleIcon = Instance.new("ImageLabel")
toggleIcon.Size = UDim2.new(0.65, 0, 0.65, 0)
toggleIcon.Position = UDim2.new(0.175, 0, 0.175, 0)
toggleIcon.BackgroundTransparency = 1
toggleIcon.Image = "rbxassetid://6034684930"
toggleIcon.ImageColor3 = Color3.fromRGB(90, 170, 255)
toggleIcon.ScaleType = Enum.ScaleType.Fit
toggleIcon.Parent = toggleBtn

local main = Instance.new("Frame")
main.Name = "Main"
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.Size = UDim2.new(0, BASE_W, 0, BASE_H)
main.BorderSizePixel = 0
main.Active = true
main.Visible = false
main.BackgroundTransparency = 0.12
main.Parent = screen
addCorner(main, 20)
addStroke(main, 0.2)

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 44)
header.BorderSizePixel = 0
header.Active = true
header.BackgroundTransparency = 0.1
header.Parent = main
addCorner(header, 20)
local headerCover = Instance.new("Frame")
headerCover.Size = UDim2.new(1, 0, 0, 16)
headerCover.Position = UDim2.new(0, 0, 1, -16)
headerCover.BorderSizePixel = 0
headerCover.BackgroundTransparency = 0.1
headerCover.Parent = header

local headerIcon = Instance.new("ImageLabel")
headerIcon.Size = UDim2.new(0, 24, 0, 24)
headerIcon.Position = UDim2.new(0, 12, 0, 10)
headerIcon.BackgroundTransparency = 1
headerIcon.Image = "rbxassetid://6034684930"
headerIcon.ScaleType = Enum.ScaleType.Fit
headerIcon.Parent = header

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -120, 0, 22)
titleLbl.Position = UDim2.new(0, 42, 0, 4)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = SCRIPT_NAME
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 16
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = header

local metaLbl = Instance.new("TextLabel")
metaLbl.Size = UDim2.new(1, -120, 0, 14)
metaLbl.Position = UDim2.new(0, 42, 0, 24)
metaLbl.BackgroundTransparency = 1
metaLbl.Text = SCRIPT_CREATOR .. "  |  v" .. SCRIPT_VERSION
metaLbl.Font = Enum.Font.Gotham
metaLbl.TextSize = 10
metaLbl.TextXAlignment = Enum.TextXAlignment.Left
metaLbl.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -36, 0, 8)
closeBtn.Text = "X"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.BorderSizePixel = 0
closeBtn.Parent = header
addCorner(closeBtn, 10)

local tabsBar = Instance.new("Frame")
tabsBar.Name = "Tabs"
tabsBar.Size = UDim2.new(1, -20, 0, 32)
tabsBar.Position = UDim2.new(0, 10, 0, 50)
tabsBar.BackgroundTransparency = 1
tabsBar.Parent = main

local tabsLayout = Instance.new("UIListLayout")
tabsLayout.FillDirection = Enum.FillDirection.Horizontal
tabsLayout.Padding = UDim.new(0, 8)
tabsLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabsLayout.Parent = tabsBar

local tabButtons = {}
local tabPages = {}
local currentTab = "dashboard"

local function makeTabButton(id, text)
    local b = Instance.new("TextButton")
    b.Name = "Tab_" .. id
    b.Size = UDim2.new(1/3, -6, 1, 0)
    b.Text = text
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 11
    b.BorderSizePixel = 0
    b.BackgroundTransparency = 0.1
    b.Parent = tabsBar
    addCorner(b, 10)
    addStroke(b, 0.3)
    tabButtons[id] = b
    b.MouseButton1Click:Connect(function()
        safeCall(function()
            for k, v in pairs(tabPages) do v.Visible = (k == id) end
            currentTab = id
            for k, btn in pairs(tabButtons) do
                btn.BackgroundColor3 = (k == id) and getTheme().accent or getTheme().btn
                btn.TextColor3 = (k == id) and Color3.fromRGB(255,255,255) or getTheme().text
            end
        end)
    end)
    return b
end

makeTabButton("dashboard", T("tab_dashboard"))
makeTabButton("menu", T("tab_menu"))
makeTabButton("info", T("tab_info"))

local function makePage(id)
    local f = Instance.new("Frame")
    f.Name = "Page_" .. id
    f.Size = UDim2.new(1, -20, 1, -96)
    f.Position = UDim2.new(0, 10, 0, 88)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.Visible = (id == "dashboard")
    f.Parent = main
    tabPages[id] = f
    return f
end

local pageDash = makePage("dashboard")
local pageMenu = makePage("menu")
local pageInfo = makePage("info")

local function makeScroll(parent)
    local s = Instance.new("ScrollingFrame")
    s.Size = UDim2.new(1, 0, 1, 0)
    s.BackgroundTransparency = 1
    s.BorderSizePixel = 0
    s.ScrollBarThickness = 4
    s.CanvasSize = UDim2.new(0, 0, 0, 0)
    s.AutomaticCanvasSize = Enum.AutomaticSize.Y
    s.ScrollingDirection = Enum.ScrollingDirection.Y
    s.Parent = parent
    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, 8)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Parent = s
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 2)
    pad.PaddingBottom = UDim.new(0, 12)
    pad.PaddingLeft = UDim.new(0, 2)
    pad.PaddingRight = UDim.new(0, 2)
    pad.Parent = s
    return s
end

local dashScroll = makeScroll(pageDash)
local menuScroll = makeScroll(pageMenu)
local infoScroll = makeScroll(pageInfo)

local function makeSection(parent, key)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 20)
    lbl.BackgroundTransparency = 1
    lbl.Text = T(key)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = parent
    lbl:SetAttribute("sectionKey", key)
    table.insert(refreshFns, function() lbl.Text = T(key) end)
    return lbl
end

local function makeButton(parent, key, onClick)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 32)
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 11
    b.BorderSizePixel = 0
    b.Text = T(key)
    b.BackgroundTransparency = 0.1
    b.Parent = parent
    addCorner(b, 10)
    addStroke(b, 0.3)
    b:SetAttribute("btnKey", key)
    table.insert(refreshFns, function() b.Text = T(key) end)
    b.MouseButton1Click:Connect(function() safeCall(onClick) end)
    return b
end

local function makeInfoRow(parent, labelKey, valueGetter)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 28)
    row.BorderSizePixel = 0
    row.BackgroundTransparency = 0.1
    row.Parent = parent
    addCorner(row, 10)
    addStroke(row, 0.35)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.5, -8, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = T(labelKey)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row
    local val = Instance.new("TextLabel")
    val.Size = UDim2.new(0.5, -8, 1, 0)
    val.Position = UDim2.new(0.5, 0, 0, 0)
    val.BackgroundTransparency = 1
    val.Text = tostring(valueGetter and valueGetter() or "-")
    val.Font = Enum.Font.GothamBold
    val.TextSize = 10
    val.TextXAlignment = Enum.TextXAlignment.Right
    val.Parent = row
    table.insert(refreshFns, function() lbl.Text = T(labelKey) end)
    row:SetAttribute("rowKey", labelKey)
    return row, lbl, val
end

local function makeSlider(parent, labelKey, minV, maxV, default, onChange)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 52)
    frame.BorderSizePixel = 0
    frame.BackgroundTransparency = 0.1
    frame.Parent = parent
    addCorner(frame, 10)
    addStroke(frame, 0.35)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -80, 0, 16)
    lbl.Position = UDim2.new(0, 10, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = T(labelKey)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0, 70, 0, 16)
    valLbl.Position = UDim2.new(1, -78, 0, 4)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = tostring(default)
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextSize = 10
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = frame

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -20, 0, 12)
    bar.Position = UDim2.new(0, 10, 0, 30)
    bar.BorderSizePixel = 0
    bar.Parent = frame
    addCorner(bar, 6)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    addCorner(fill, 6)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(1, -8, 0.5, -8)
    knob.BorderSizePixel = 0
    knob.ZIndex = 2
    knob.Parent = fill
    addCorner(knob, 8)

    local current = default
    local function setValue(v)
        v = math.clamp(v, minV, maxV)
        current = v
        local alpha = (v - minV) / (maxV - minV)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        valLbl.Text = string.format("%.2f", v)
        safeCall(onChange, v)
    end

    local dragging = false
    local function updateFromX(x)
        local abs = bar.AbsolutePosition.X
        local size = bar.AbsoluteSize.X
        if size <= 0 then return end
        local alpha = math.clamp((x - abs) / size, 0, 1)
        setValue(minV + alpha * (maxV - minV))
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            updateFromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            updateFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    table.insert(refreshFns, function() lbl.Text = T(labelKey) end)
    setValue(default)
    return frame
end

local function makeSelect(parent, labelKey, options, default, onChange)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 50)
    frame.BorderSizePixel = 0
    frame.BackgroundTransparency = 0.1
    frame.Parent = parent
    addCorner(frame, 10)
    addStroke(frame, 0.35)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 16)
    lbl.Position = UDim2.new(0, 10, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = T(labelKey)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -20, 0, 24)
    row.Position = UDim2.new(0, 10, 0, 22)
    row.BackgroundTransparency = 1
    row.Parent = frame

    local rl = Instance.new("UIListLayout")
    rl.FillDirection = Enum.FillDirection.Horizontal
    rl.Padding = UDim.new(0, 6)
    rl.Parent = row

    local current = default
    local btns = {}
    local function refresh()
        for k, btn in pairs(btns) do
            btn.BackgroundColor3 = (k == current) and getTheme().accent or getTheme().btn
            btn.TextColor3 = (k == current) and Color3.fromRGB(255,255,255) or getTheme().text
        end
    end

    for _, opt in ipairs(options) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1/#options, -((6*(#options-1))/#options), 1, 0)
        b.Text = opt.label
        b.Font = Enum.Font.GothamMedium
        b.TextSize = 10
        b.BorderSizePixel = 0
        b.BackgroundTransparency = 0.1
        b.Parent = row
        addCorner(b, 8)
        addStroke(b, 0.3)
        btns[opt.value] = b
        b.MouseButton1Click:Connect(function()
            current = opt.value
            refresh()
            safeCall(onChange, opt.value)
        end)
    end

    table.insert(refreshFns, function() lbl.Text = T(labelKey); refresh() end)
    refresh()
    return frame
end

local function setLighting(props)
    for k, v in pairs(props) do
        safeCall(function() Lighting[k] = v end)
    end
end

local function setPostEffects(enabled)
    for _, obj in ipairs(Lighting:GetChildren()) do
        if obj:IsA("PostEffect") then
            safeCall(function() obj.Enabled = enabled end)
        end
    end
end

do
    makeInfoRow(dashScroll, "username", function() return LocalPlayer.Name end)
    makeInfoRow(dashScroll, "displayname", function() return LocalPlayer.DisplayName end)
end

makeSection(dashScroll, "live_char")

local viewportFrame = Instance.new("ViewportFrame")
viewportFrame.Size = UDim2.new(1, 0, 0, 110)
viewportFrame.BackgroundColor3 = getTheme().btn
viewportFrame.BackgroundTransparency = 0.2
viewportFrame.BorderSizePixel = 0
viewportFrame.Ambient = Color3.fromRGB(200, 200, 220)
viewportFrame.LightColor = Color3.fromRGB(255, 255, 255)
viewportFrame.Parent = dashScroll
addCorner(viewportFrame, 10)
addStroke(viewportFrame, 0.35)

local viewportCamera = Instance.new("Camera")
viewportCamera.FieldOfView = 25
viewportCamera.Parent = viewportFrame
viewportFrame.CurrentCamera = viewportCamera

local viewportModel = nil
local modelRotation = 0

local function buildCharacterPreview()
    safeCall(function()
        for _, c in ipairs(viewportFrame:GetChildren()) do
            if c:IsA("Model") then c:Destroy() end
        end
        local char = LocalPlayer.Character
        if not char then return end
        
        local clone = char:Clone()
        for _, d in ipairs(clone:GetDescendants()) do
            if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") then
                d:Destroy()
            end
        end
        
        for _, p in ipairs(clone:GetDescendants()) do
            if p:IsA("BasePart") then
                p.Anchored = true
                p.CanCollide = false
            end
        end
        
        local primary = clone.PrimaryPart or clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChildWhichIsA("BasePart")
        if primary then
            clone.PrimaryPart = primary
            clone:PivotTo(CFrame.new(0, 0, 0))
        end
        
        clone.Parent = viewportFrame
        viewportModel = clone
    end)
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1.5)
    buildCharacterPreview()
end)
task.spawn(function()
    task.wait(1)
    buildCharacterPreview()
end)

makeSection(dashScroll, "monitor")
local fpsVal, pingVal, cpuVal
do
    local _, _, v = makeInfoRow(dashScroll, "fps", function() return "-" end)
    fpsVal = v
    local _, _, v2 = makeInfoRow(dashScroll, "ping", function() return "-" end)
    pingVal = v2
    local _, _, v3 = makeInfoRow(dashScroll, "cpu", function() return "-" end)
    cpuVal = v3
end

makeSection(menuScroll, "optim")
makeButton(menuScroll, "optim_full", function()
    setPostEffects(false)
    safeCall(function()
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                obj.Material = Enum.Material.SmoothPlastic
                obj.Reflectance = 0
            end
        end
    end)
    safeCall(function()
        local t = Workspace:FindFirstChildOfClass("Terrain")
        if t then
            t.Decoration = false
            t.WaterWaveSize = 0
            t.WaterWaveSpeed = 0
        end
    end)
    safeCall(function()
        Lighting.GlobalShadows = false
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
    end)
end)

makeSection(menuScroll, "preset")
makeButton(menuScroll, "low", function()
    setPostEffects(false)
    setLighting({ Brightness = 0.5, GlobalShadows = false, FogEnd = 300 })
end)
makeButton(menuScroll, "normal", function()
    setPostEffects(true)
    setLighting({ Brightness = 2, GlobalShadows = true, FogEnd = 1000 })
end)
makeButton(menuScroll, "high", function()
    setPostEffects(true)
    setLighting({ Brightness = 3, GlobalShadows = true, FogEnd = 5000 })
end)

makeSection(menuScroll, "custom")

makeSlider(menuScroll, "sunrays", 0, 1, 0.5, function(v)
    safeCall(function()
        for _, obj in ipairs(Lighting:GetChildren()) do
            if obj:IsA("SunRaysEffect") then obj.Enabled = v > 0; obj.Intensity = v end
        end
    end)
end)
makeSlider(menuScroll, "bloom", 0, 1, 0.5, function(v)
    safeCall(function()
        for _, obj in ipairs(Lighting:GetChildren()) do
            if obj:IsA("BloomEffect") then obj.Enabled = v > 0; obj.Intensity = v end
        end
    end)
end)
makeSlider(menuScroll, "blur", 0, 1, 0.5, function(v)
    safeCall(function()
        for _, obj in ipairs(Lighting:GetChildren()) do
            if obj:IsA("BlurEffect") then obj.Enabled = v > 0; obj.Size = v * 24 end
        end
    end)
end)
makeSlider(menuScroll, "posteffect", 0, 1, 0.5, function(v)
    safeCall(function()
        for _, obj in ipairs(Lighting:GetChildren()) do
            if obj:IsA("PostEffect") then obj.Enabled = v > 0 end
        end
    end)
end)
makeSlider(menuScroll, "part", 0, 1, 0.5, function(v)
    safeCall(function()
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then obj.CastShadow = v > 0.3 end
        end
    end)
end)
makeSlider(menuScroll, "render", 100, 5000, 1000, function(v)
    safeCall(function() Lighting.FogEnd = v; Lighting.FogStart = v * 0.3 end)
end)
makeSlider(menuScroll, "fog", 0, 1, 0.3, function(v)
    safeCall(function()
        Lighting.FogColor = Color3.fromRGB(255 * (1 - v), 255 * (1 - v), 255)
        Lighting.FogEnd = 200 + (1 - v) * 4800
    end)
end)
makeSlider(menuScroll, "ambient", 0, 255, 130, function(v)
    safeCall(function()
        Lighting.Ambient = Color3.fromRGB(v, v, v)
        Lighting.OutdoorAmbient = Color3.fromRGB(v, v, v)
    end)
end)
makeSlider(menuScroll, "gracieyl", 0, 1, 0.5, function(v)
    safeCall(function()
        local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
        if cc then
            cc.Brightness = (v - 0.5) * 0.4
            cc.Contrast = (v - 0.5) * 0.4
            cc.Saturation = (v - 0.5) * 0.6
        end
    end)
end)

makeSection(menuScroll, "unlock_fps")
makeSelect(menuScroll, "unlock_fps", {
    { value = 60, label = "60" },
    { value = 120, label = "120" },
    { value = 144, label = "144" },
    { value = 999, label = "Max" },
}, CONFIG.fpsLimit, function(v)
    CONFIG.fpsLimit = v
    saveConfig()
    safeCall(function()
        if setfpscap then setfpscap(v) end
    end)
end)

pcall(function()
    if setfpscap then setfpscap(CONFIG.fpsLimit) end
end)

makeSection(menuScroll, "anti_afk")
local antiAfkConnection = nil
local function updateAntiAfk(state)
    if state then
        local vu = game:GetService("VirtualUser")
        antiAfkConnection = LocalPlayer.Idled:Connect(function()
            vu:Button2Down(Vector2.new(0,0), Workspace.CurrentCamera.CFrame)
            task.wait(1)
            vu:Button2Up(Vector2.new(0,0), Workspace.CurrentCamera.CFrame)
        end)
    else
        if antiAfkConnection then
            antiAfkConnection:Disconnect()
            antiAfkConnection = nil
        end
    end
end

makeSelect(menuScroll, "anti_afk", {
    { value = true, label = "Aktif" },
    { value = false, label = "Mati" },
}, CONFIG.antiAfk, function(v)
    CONFIG.antiAfk = v
    saveConfig()
    updateAntiAfk(v)
end)

updateAntiAfk(CONFIG.antiAfk)

makeSection(infoScroll, "info")
do
    local _, _, v1 = makeInfoRow(infoScroll, "script_name", function() return SCRIPT_NAME end)
    local _, _, v2 = makeInfoRow(infoScroll, "creator", function() return SCRIPT_CREATOR end)
    local _, _, v3 = makeInfoRow(infoScroll, "version", function() return SCRIPT_VERSION end)
    v1.Text = SCRIPT_NAME
    v2.Text = SCRIPT_CREATOR
    v3.Text = SCRIPT_VERSION
end
makeSection(infoScroll, "description")
local descLbl = Instance.new("TextLabel")
descLbl.Size = UDim2.new(1, 0, 0, 70)
descLbl.BackgroundTransparency = 1
descLbl.Text = T("desc_text")
descLbl.Font = Enum.Font.Gotham
descLbl.TextSize = 10
descLbl.TextWrapped = true
descLbl.TextXAlignment = Enum.TextXAlignment.Left
descLbl.TextYAlignment = Enum.TextYAlignment.Top
descLbl.Parent = infoScroll
table.insert(refreshFns, function() descLbl.Text = T("desc_text") end)

makeSelect(infoScroll, "language", {
    { value = "id", label = "Indonesia" },
    { value = "en", label = "English" },
}, CONFIG.lang, function(v)
    CONFIG.lang = v
    saveConfig()
    for _, fn in ipairs(refreshFns) do safeCall(fn) end
end)

makeSelect(infoScroll, "theme", {
    { value = "Light", label = "Light" },
    { value = "Dark", label = "Dark" },
    { value = "Amoled", label = "Amoled" },
}, CONFIG.theme, function(v)
    CONFIG.theme = v
    saveConfig()
    local th = getTheme()
    main.BackgroundColor3 = th.panel
    header.BackgroundColor3 = th.header
    headerCover.BackgroundColor3 = th.header
    titleLbl.TextColor3 = th.accent
    metaLbl.TextColor3 = th.subtext
    toggleBtn.BackgroundColor3 = th.panel
    toggleIcon.ImageColor3 = th.accent
    viewportFrame.BackgroundColor3 = th.btn
    for k, btn in pairs(tabButtons) do
        btn.BackgroundColor3 = (k == currentTab) and th.accent or th.btn
        btn.TextColor3 = (k == currentTab) and Color3.fromRGB(255,255,255) or th.text
    end
end)

makeSelect(infoScroll, "ui_size", {
    { value = "small", label = "Kecil" },
    { value = "medium", label = "Sedang" },
    { value = "large", label = "Besar" },
}, CONFIG.uiSize, function(v)
    CONFIG.uiSize = v
    saveConfig()
end)

local frameCount = 0
local lastFpsTime = tick()

RunService.RenderStepped:Connect(function(dt)
    frameCount = frameCount + 1
    local now = tick()
    if now - lastFpsTime >= 0.5 then
        local fps = frameCount / (now - lastFpsTime)
        frameCount = 0
        lastFpsTime = now
        if fpsVal then fpsVal.Text = string.format("%.0f", fps) end
        safeCall(function()
            local ping = Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
            if pingVal then pingVal.Text = string.format("%.0f ms", ping) end
        end)
        safeCall(function()
            local perf = Stats.PerformanceStats
            local cpu = 0
            if perf and perf.CPUStatsItem then cpu = perf.CPUStatsItem:GetValue() end
            if cpuVal then cpuVal.Text = string.format("%.1f %%", cpu) end
        end)
    end

    if viewportModel then
        modelRotation = modelRotation + dt * 25
        safeCall(function()
            viewportModel:PivotTo(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.rad(modelRotation), 0))
            viewportCamera.CFrame = CFrame.new(Vector3.new(0, 1.5, 4.5), Vector3.new(0, 1, 0))
        end)
    end
end)

local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

toggleBtn.MouseButton1Click:Connect(function()
    local scale = SIZE_SCALE[CONFIG.uiSize] or 1
    local targetW = math.floor(BASE_W * scale)
    local targetH = math.floor(BASE_H * scale)
    
    if main.Visible then
        local closeTween = TweenService:Create(main, tweenInfo, {Size = UDim2.new(0, 0, 0, 0)})
        closeTween:Play()
        closeTween.Completed:Wait()
        main.Visible = false
    else
        main.Size = UDim2.new(0, 0, 0, 0)
        main.Visible = true
        local openTween = TweenService:Create(main, tweenInfo, {Size = UDim2.new(0, targetW, 0, targetH)})
        openTween:Play()
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    local closeTween = TweenService:Create(main, tweenInfo, {Size = UDim2.new(0, 0, 0, 0)})
    closeTween:Play()
    closeTween.Completed:Wait()
    main.Visible = false
end)

local toggleDragStart = nil
local toggleDragging = false
toggleBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        toggleDragStart = input.Position
        toggleDragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if toggleDragStart and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - toggleDragStart
        if math.abs(delta.X) > 6 or math.abs(delta.Y) > 6 then toggleDragging = true end
        if toggleDragging then
            toggleBtn.Position = UDim2.new(0, toggleBtn.AbsolutePosition.X + delta.X, 0, toggleBtn.AbsolutePosition.Y + delta.Y)
            toggleDragStart = input.Position
        end
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        toggleDragStart = nil
    end
end)

local headerDragStart = nil
local headerDragPos = nil
local headerDragging = false
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        headerDragStart = input.Position
        headerDragPos = main.Position
        headerDragging = true
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if headerDragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - headerDragStart
        main.Position = UDim2.new(
            headerDragPos.X.Scale,
            headerDragPos.X.Offset + delta.X,
            headerDragPos.Y.Scale,
            headerDragPos.Y.Offset + delta.Y
        )
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        headerDragging = false
    end
end)

local th = getTheme()
main.BackgroundColor3 = th.panel
header.BackgroundColor3 = th.header
headerCover.BackgroundColor3 = th.header
titleLbl.TextColor3 = th.accent
metaLbl.TextColor3 = th.subtext
toggleBtn.BackgroundColor3 = th.panel
toggleIcon.ImageColor3 = th.accent
closeBtn.BackgroundColor3 = Color3.fromRGB(220, 70, 70)
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
viewportFrame.BackgroundColor3 = th.btn
for k, btn in pairs(tabButtons) do
    btn.BackgroundColor3 = (k == currentTab) and th.accent or th.btn
    btn.TextColor3 = (k == currentTab) and Color3.fromRGB(255,255,255) or th.text
end

for _, fn in ipairs(refreshFns) do safeCall(fn) end
