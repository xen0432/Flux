local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local SCRIPT_NAME = "Flux"
local SCRIPT_CREATOR = "Xeno"
local SCRIPT_VERSION = "1.2"

local BASE_W = 400
local BASE_H = 250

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
        panel = Color3.fromRGB(24, 28, 38),
        header = Color3.fromRGB(30, 36, 50),
        accent = Color3.fromRGB(90, 170, 255),
        accentSoft = Color3.fromRGB(60, 120, 200),
        text = Color3.fromRGB(230, 235, 245),
        subtext = Color3.fromRGB(150, 160, 180),
        btn = Color3.fromRGB(38, 44, 58),
        btnHover = Color3.fromRGB(52, 60, 78),
        bar = Color3.fromRGB(48, 54, 70),
        border = Color3.fromRGB(60, 90, 140),
    },
    Light = {
        bg = Color3.fromRGB(235, 240, 250),
        panel = Color3.fromRGB(250, 252, 255),
        header = Color3.fromRGB(220, 230, 245),
        accent = Color3.fromRGB(40, 110, 200),
        accentSoft = Color3.fromRGB(90, 150, 220),
        text = Color3.fromRGB(20, 25, 35),
        subtext = Color3.fromRGB(90, 100, 120),
        btn = Color3.fromRGB(210, 220, 235),
        btnHover = Color3.fromRGB(190, 205, 225),
        bar = Color3.fromRGB(200, 210, 225),
        border = Color3.fromRGB(140, 170, 210),
    },
    Amoled = {
        bg = Color3.fromRGB(0, 0, 0),
        panel = Color3.fromRGB(8, 8, 12),
        header = Color3.fromRGB(12, 14, 20),
        accent = Color3.fromRGB(80, 180, 255),
        accentSoft = Color3.fromRGB(50, 120, 200),
        text = Color3.fromRGB(240, 245, 255),
        subtext = Color3.fromRGB(130, 140, 160),
        btn = Color3.fromRGB(18, 20, 28),
        btnHover = Color3.fromRGB(28, 32, 44),
        bar = Color3.fromRGB(24, 28, 38),
        border = Color3.fromRGB(50, 110, 180),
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
        limit_fps = "Limit FPS",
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
        fps_limit_set = "Limit FPS diset ke",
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
        limit_fps = "Limit FPS",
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
        fps_limit_set = "FPS limit set to",
    },
}

local CONFIG = {
    lang = "id",
    theme = "Dark",
    uiSize = "medium",
    fpsLimit = 60,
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
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = inst
    return c
end

local function addStroke(inst)
    local s = Instance.new("UIStroke")
    s.Color = getTheme().border
    s.Thickness = 1
    s.Transparency = 0.4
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
toggleBtn.Size = UDim2.new(0, 52, 0, 52)
toggleBtn.Position = UDim2.new(0, 14, 0.5, -26)
toggleBtn.Text = ""
toggleBtn.BorderSizePixel = 0
toggleBtn.Active = true
toggleBtn.AutoButtonColor = false
toggleBtn.Parent = screen
addCorner(toggleBtn, 26)
addStroke(toggleBtn)

local toggleIcon = Instance.new("ImageLabel")
toggleIcon.Size = UDim2.new(0.7, 0, 0.7, 0)
toggleIcon.Position = UDim2.new(0.15, 0, 0.15, 0)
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
main.Parent = screen
addCorner(main, 14)
addStroke(main)

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 40)
header.BorderSizePixel = 0
header.Active = true
header.Parent = main
addCorner(header, 14)
local headerCover = Instance.new("Frame")
headerCover.Size = UDim2.new(1, 0, 0, 14)
headerCover.Position = UDim2.new(0, 0, 1, -14)
headerCover.BorderSizePixel = 0
headerCover.Parent = header

local headerIcon = Instance.new("ImageLabel")
headerIcon.Size = UDim2.new(0, 22, 0, 22)
headerIcon.Position = UDim2.new(0, 10, 0, 9)
headerIcon.BackgroundTransparency = 1
headerIcon.Image = "rbxassetid://6034684930"
headerIcon.ScaleType = Enum.ScaleType.Fit
headerIcon.Parent = header

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -120, 0, 22)
titleLbl.Position = UDim2.new(0, 38, 0, 4)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = SCRIPT_NAME
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 16
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = header

local metaLbl = Instance.new("TextLabel")
metaLbl.Size = UDim2.new(1, -120, 0, 14)
metaLbl.Position = UDim2.new(0, 38, 0, 22)
metaLbl.BackgroundTransparency = 1
metaLbl.Text = SCRIPT_CREATOR .. "  |  v" .. SCRIPT_VERSION
metaLbl.Font = Enum.Font.Gotham
metaLbl.TextSize = 10
metaLbl.TextXAlignment = Enum.TextXAlignment.Left
metaLbl.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -34, 0, 7)
closeBtn.Text = "X"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.BorderSizePixel = 0
closeBtn.Parent = header
addCorner(closeBtn, 8)

local tabsBar = Instance.new("Frame")
tabsBar.Name = "Tabs"
tabsBar.Size = UDim2.new(1, -16, 0, 28)
tabsBar.Position = UDim2.new(0, 8, 0, 44)
tabsBar.BackgroundTransparency = 1
tabsBar.Parent = main

local tabsLayout = Instance.new("UIListLayout")
tabsLayout.FillDirection = Enum.FillDirection.Horizontal
tabsLayout.Padding = UDim.new(0, 6)
tabsLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabsLayout.Parent = tabsBar

local tabButtons = {}
local tabPages = {}
local currentTab = "dashboard"

local function makeTabButton(id, text)
    local b = Instance.new("TextButton")
    b.Name = "Tab_" .. id
    b.Size = UDim2.new(1/3, -4, 1, 0)
    b.Text = text
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 11
    b.BorderSizePixel = 0
    b.Parent = tabsBar
    addCorner(b, 6)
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
    f.Size = UDim2.new(1, -16, 1, -88)
    f.Position = UDim2.new(0, 8, 0, 78)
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
    l.Padding = UDim.new(0, 6)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Parent = s
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 2)
    pad.PaddingBottom = UDim.new(0, 10)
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
    lbl.Size = UDim2.new(1, 0, 0, 18)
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
    b.Size = UDim2.new(1, 0, 0, 28)
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 11
    b.BorderSizePixel = 0
    b.Text = T(key)
    b.Parent = parent
    addCorner(b, 6)
    b:SetAttribute("btnKey", key)
    table.insert(refreshFns, function() b.Text = T(key) end)
    b.MouseButton1Click:Connect(function() safeCall(onClick) end)
    return b
end

local function makeInfoRow(parent, labelKey, valueGetter)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 24)
    row.BorderSizePixel = 0
    row.Parent = parent
    addCorner(row, 5)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.5, -6, 1, 0)
    lbl.Position = UDim2.new(0, 6, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = T(labelKey)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row
    local val = Instance.new("TextLabel")
    val.Size = UDim2.new(0.5, -6, 1, 0)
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
    frame.Size = UDim2.new(1, 0, 0, 48)
    frame.BorderSizePixel = 0
    frame.Parent = parent
    addCorner(frame, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -80, 0, 16)
    lbl.Position = UDim2.new(0, 8, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Text = T(labelKey)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0, 70, 0, 16)
    valLbl.Position = UDim2.new(1, -78, 0, 2)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = tostring(default)
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextSize = 10
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = frame

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -16, 0, 10)
    bar.Position = UDim2.new(0, 8, 0, 26)
    bar.BorderSizePixel = 0
    bar.Parent = frame
    addCorner(bar, 5)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    addCorner(fill, 5)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(0, -7, 0.5, -7)
    knob.BorderSizePixel = 0
    knob.ZIndex = 2
    knob.Parent = fill
    addCorner(knob, 7)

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
    frame.Size = UDim2.new(1, 0, 0, 46)
    frame.BorderSizePixel = 0
    frame.Parent = parent
    addCorner(frame, 6)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -16, 0, 14)
    lbl.Position = UDim2.new(0, 8, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Text = T(labelKey)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -16, 0, 24)
    row.Position = UDim2.new(0, 8, 0, 18)
    row.BackgroundTransparency = 1
    row.Parent = frame
    local rl = Instance.new("UIListLayout")
    rl.FillDirection = Enum.FillDirection.Horizontal
    rl.Padding = UDim.new(0, 4)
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
        b.Size = UDim2.new(1/#options, -3, 1, 0)
        b.Text = opt.label
        b.Font = Enum.Font.GothamMedium
        b.TextSize = 10
        b.BorderSizePixel = 0
        b.Parent = row
        addCorner(b, 5)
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

local profileUsernameVal, profileDisplayVal
do
    local _, _, v1 = makeInfoRow(dashScroll, "username", function() return LocalPlayer.Name end)
    profileUsernameVal = v1
    local _, _, v2 = makeInfoRow(dashScroll, "displayname", function() return LocalPlayer.DisplayName end)
    profileDisplayVal = v2
end

makeSection(dashScroll, "live_char")

local viewportFrame = Instance.new("ViewportFrame")
viewportFrame.Size = UDim2.new(1, 0, 0, 100)
viewportFrame.BackgroundColor3 = getTheme().btn
viewportFrame.BorderSizePixel = 0
viewportFrame.Ambient = Color3.fromRGB(180, 180, 200)
viewportFrame.LightColor = Color3.fromRGB(255, 255, 255)
viewportFrame.Parent = dashScroll
addCorner(viewportFrame, 6)

local viewportCamera = Instance.new("Camera")
viewportCamera.FieldOfView = 30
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
        local arch = char:FindFirstChildOfClass("Humanoid") and char:FindFirstChildOfClass("Humanoid").RigType
        local clone = char:Clone()
        for _, d in ipairs(clone:GetDescendants()) do
            if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") then
                d:Destroy()
            end
        end
        local hum = clone:FindFirstChildOfClass("Humanoid")
        if hum then hum:Destroy() end
        for _, p in ipairs(clone:GetDescendants()) do
            if p:IsA("BasePart") then
                p.Anchored = true
                p.CanCollide = false
            end
        end
        local primary = clone.PrimaryPart or clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChildWhichIsA("BasePart")
        if primary then
            clone.PrimaryPart = primary
            local pos = primary.Position
            clone:PivotTo(CFrame.new(0, 0, 0))
        end
        clone.Parent = viewportFrame
        viewportModel = clone
    end)
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    buildCharacterPreview()
end)
buildCharacterPreview()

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
    warn("[Flux] " .. T("opt_done"))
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

makeSection(menuScroll, "limit_fps")
makeSelect(menuScroll, "limit_fps", {
    { value = 60, label = "60" },
    { value = 90, label = "90" },
    { value = 120, label = "120" },
}, 60, function(v)
    CONFIG.fpsLimit = v
    warn("[Flux] " .. T("fps_limit_set") .. " " .. tostring(v))
end)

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
    for _, fn in ipairs(refreshFns) do safeCall(fn) end
end)

makeSelect(infoScroll, "theme", {
    { value = "Light", label = "Light" },
    { value = "Dark", label = "Dark" },
    { value = "Amoled", label = "Amoled" },
}, CONFIG.theme, function(v)
    CONFIG.theme = v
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
    local s = SIZE_SCALE[v] or 1
    main.Size = UDim2.new(0, math.floor(BASE_W * s), 0, math.floor(BASE_H * s))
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
        modelRotation = modelRotation + dt * 30
        safeCall(function()
            local pivot = viewportModel:GetPivot()
            viewportModel:PivotTo(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.rad(modelRotation), 0))
            local size = 4
            viewportCamera.CFrame = CFrame.new(Vector3.new(0, 0, size), Vector3.new(0, 0, 0))
        end)
    end
end)

toggleBtn.MouseButton1Click:Connect(function()
    if main.Visible then
        main.Visible = false
    else
        main.Visible = true
        main.AnchorPoint = Vector2.new(0.5, 0.5)
        main.Position = UDim2.new(0.5, 0, 0.5, 0)
    end
end)
closeBtn.MouseButton1Click:Connect(function()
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

warn("[Flux] Loaded. Toggle button di sisi layar.")