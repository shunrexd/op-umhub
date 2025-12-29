-- ═══════════════════════════════════════════════════════════════════════════
-- HYPERSHOT UI LIBRARY
-- ═══════════════════════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer

-- ═══════════════════════════════════════════════════════════════════════════
-- NEBULA THEME - Premium Dark with Cyan/Purple Accents
-- ═══════════════════════════════════════════════════════════════════════════

local Theme = {
    -- Deep Space Backgrounds
    Background = Color3.fromRGB(8, 8, 14),
    WindowBg = Color3.fromRGB(12, 12, 20),
    GroupBg = Color3.fromRGB(16, 16, 26),
    ElementBg = Color3.fromRGB(22, 22, 36),
    ElementHover = Color3.fromRGB(32, 32, 50),
    
    -- Nebula Accents (Cyan/Magenta Gradient)
    Accent = Color3.fromRGB(0, 210, 255),           -- Electric Cyan
    AccentSecondary = Color3.fromRGB(180, 80, 255), -- Vibrant Purple
    AccentPink = Color3.fromRGB(255, 60, 150),      -- Hot Pink
    AccentGlow = Color3.fromRGB(100, 220, 255),     -- Soft Glow
    AccentMuted = Color3.fromRGB(60, 140, 180),     -- Muted Cyan
    
    -- Glass Effect
    GlassBg = Color3.fromRGB(20, 20, 35),
    GlassStroke = Color3.fromRGB(60, 60, 100),
    GlassHighlight = Color3.fromRGB(80, 80, 120),
    
    -- Borders
    Border = Color3.fromRGB(35, 35, 55),
    BorderLight = Color3.fromRGB(50, 50, 75),
    BorderAccent = Color3.fromRGB(0, 180, 220),
    
    -- Text
    Text = Color3.fromRGB(235, 235, 245),
    TextDim = Color3.fromRGB(120, 120, 150),
    TextAccent = Color3.fromRGB(0, 220, 255),
    TextTitle = Color3.fromRGB(255, 255, 255),
    TextMuted = Color3.fromRGB(80, 80, 110),
    
    -- Sidebar
    Sidebar = Color3.fromRGB(10, 10, 18),
    SidebarHover = Color3.fromRGB(25, 25, 45),
    SidebarActive = Color3.fromRGB(0, 180, 220),
    SidebarIcon = Color3.fromRGB(100, 100, 130),
    SidebarIconActive = Color3.fromRGB(0, 220, 255),
    
    -- Status
    Success = Color3.fromRGB(0, 230, 150),
    Warning = Color3.fromRGB(255, 180, 50),
    Error = Color3.fromRGB(255, 70, 90),
    Online = Color3.fromRGB(0, 255, 170),
    
    -- Toggle
    ToggleOn = Color3.fromRGB(0, 200, 255),
    ToggleOff = Color3.fromRGB(45, 45, 65),
    ToggleKnob = Color3.fromRGB(255, 255, 255),
    
    -- Avatar Ring
    AvatarRing1 = Color3.fromRGB(0, 210, 255),
    AvatarRing2 = Color3.fromRGB(180, 80, 255)
}

local Library = {}

-- ═══════════════════════════════════════════════════════════════════════════
-- UTILITIES
-- ═══════════════════════════════════════════════════════════════════════════

local function Tween(obj, props, duration, style, direction)
    local ti = TweenInfo.new(
        duration or 0.2, 
        style or Enum.EasingStyle.Quint, 
        direction or Enum.EasingDirection.Out
    )
    local tween = TweenService:Create(obj, ti, props)
    tween:Play()
    return tween
end

local function Create(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then inst[k] = v end
    end
    if props and props.Parent then inst.Parent = props.Parent end
    return inst
end

local function AddStroke(inst, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.Border
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.Parent = inst
    return s
end

local function AddCorner(inst, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 6)
    c.Parent = inst
    return c
end

local function AddGradient(inst, colors, rotation)
    local g = Instance.new("UIGradient")
    if type(colors) == "table" then
        local keypoints = {}
        for i, col in ipairs(colors) do
            table.insert(keypoints, ColorSequenceKeypoint.new((i-1)/(#colors-1), col))
        end
        g.Color = ColorSequence.new(keypoints)
    else
        g.Color = colors
    end
    g.Rotation = rotation or 0
    g.Parent = inst
    return g
end

local function AddShadow(inst, intensity)
    local shadow = Create("ImageLabel", {
        Size = UDim2.new(1, 60, 1, 60),
        Position = UDim2.fromOffset(-30, -30),
        BackgroundTransparency = 1,
        Image = "rbxassetid://5554236805",
        ImageColor3 = Color3.new(0, 0, 0),
        ImageTransparency = intensity or 0.3,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(23, 23, 277, 277),
        ZIndex = -1,
        Parent = inst
    })
    return shadow
end

-- Get player avatar thumbnail
local function GetAvatarUrl(userId, size)
    size = size or "150x150"
    return "https://www.roblox.com/headshot-thumbnail/image?userId=" .. userId .. "&width=150&height=150&format=png"
end

-- ═══════════════════════════════════════════════════════════════════════════
-- CREATE WINDOW
-- ═══════════════════════════════════════════════════════════════════════════

function Library.new(title, width, height)
    local self = {}
    self.Tabs = {}
    self.CurrentPage = nil
    self.LeftColumn = nil
    self.RightColumn = nil
    
    width = width or 720
    height = height or 500
    
    -- ScreenGui
    local gui = Instance.new("ScreenGui")
    gui.Name = "HypershotNebula"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 999
    gui.IgnoreGuiInset = true
    pcall(function() gui.Parent = CoreGui end)
    if not gui.Parent then gui.Parent = Player:WaitForChild("PlayerGui") end
    self.Gui = gui
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- ANIMATED BACKGROUND OVERLAY
    -- ═══════════════════════════════════════════════════════════════════════
    
    local overlay = Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        Parent = gui
    })
    
    -- Subtle gradient animation on overlay
    local overlayGradient = AddGradient(overlay, {
        Color3.fromRGB(0, 0, 0),
        Color3.fromRGB(5, 5, 15),
        Color3.fromRGB(0, 0, 0)
    }, 45)
    
    Create("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        Parent = overlay
    })
    self.Overlay = overlay
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- MAIN WINDOW FRAME
    -- ═══════════════════════════════════════════════════════════════════════
    
    local main = Create("Frame", {
        Size = UDim2.fromOffset(width, height),
        Position = UDim2.new(0.5, -width/2, 0.5, -height/2),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        Parent = gui
    })
    AddCorner(main, 12)
    AddStroke(main, Theme.Border, 1)
    AddShadow(main, 0.25)
    self.Main = main
    
    -- Inner glow frame
    local innerGlow = Create("Frame", {
        Size = UDim2.new(1, -2, 1, -2),
        Position = UDim2.fromOffset(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = main
    })
    AddCorner(innerGlow, 11)
    local glowStroke = AddStroke(innerGlow, Theme.Accent, 1, 0.8)
    AddGradient(glowStroke, {Theme.Accent, Theme.AccentSecondary, Theme.Accent}, 90)
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- HEADER - AVATAR & BRANDING
    -- ═══════════════════════════════════════════════════════════════════════
    
    local header = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 70),
        BackgroundColor3 = Theme.WindowBg,
        BorderSizePixel = 0,
        Parent = main
    })
    AddCorner(header, 12)
    
    -- Fix bottom corners
    Create("Frame", {
        Size = UDim2.new(1, 0, 0, 15),
        Position = UDim2.new(0, 0, 1, -15),
        BackgroundColor3 = Theme.WindowBg,
        BorderSizePixel = 0,
        Parent = header
    })
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- AVATAR CONTAINER WITH ANIMATED RING
    -- ═══════════════════════════════════════════════════════════════════════
    
    local avatarContainer = Create("Frame", {
        Size = UDim2.fromOffset(54, 54),
        Position = UDim2.fromOffset(16, 8),
        BackgroundTransparency = 1,
        Parent = header
    })
    
    -- Outer glow ring (animated)
    local outerRing = Create("Frame", {
        Size = UDim2.fromOffset(54, 54),
        Position = UDim2.fromOffset(0, 0),
        BackgroundColor3 = Theme.Accent,
        BackgroundTransparency = 0.5,
        BorderSizePixel = 0,
        Parent = avatarContainer
    })
    AddCorner(outerRing, 27)
    
    -- Ring gradient
    local ringGradient = AddGradient(outerRing, {
        Theme.AvatarRing1,
        Theme.AvatarRing2,
        Theme.AccentPink,
        Theme.AvatarRing1
    }, 0)
    
    -- Animate ring rotation
    spawn(function()
        local rotation = 0
        while gui.Parent do
            rotation = (rotation + 1) % 360
            ringGradient.Rotation = rotation
            RunService.RenderStepped:Wait()
        end
    end)
    
    -- Inner ring
    local innerRing = Create("Frame", {
        Size = UDim2.fromOffset(48, 48),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        Parent = avatarContainer
    })
    AddCorner(innerRing, 24)
    
    -- Avatar image
    local avatarImage = Create("ImageLabel", {
        Size = UDim2.fromOffset(44, 44),
        Position = UDim2.fromOffset(5, 5),
        BackgroundColor3 = Theme.ElementBg,
        BorderSizePixel = 0,
        Image = "",
        Parent = avatarContainer
    })
    AddCorner(avatarImage, 22)
    
    -- Load avatar
    spawn(function()
        local userId = Player.UserId
        local thumbType = Enum.ThumbnailType.HeadShot
        local thumbSize = Enum.ThumbnailSize.Size150x150
        local content, isReady = Players:GetUserThumbnailAsync(userId, thumbType, thumbSize)
        if isReady then
            avatarImage.Image = content
        end
    end)
    
    -- Online status indicator
    local statusDot = Create("Frame", {
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.fromOffset(40, 40),
        BackgroundColor3 = Theme.Online,
        BorderSizePixel = 0,
        Parent = avatarContainer
    })
    AddCorner(statusDot, 7)
    AddStroke(statusDot, Theme.Background, 2)
    
    -- Pulse animation for status dot
    spawn(function()
        while gui.Parent do
            Tween(statusDot, {BackgroundTransparency = 0.3}, 0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
            wait(0.8)
            Tween(statusDot, {BackgroundTransparency = 0}, 0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
            wait(0.8)
        end
    end)
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- USER INFO & BRANDING
    -- ═══════════════════════════════════════════════════════════════════════
    
    local userInfoContainer = Create("Frame", {
        Size = UDim2.new(0, 200, 0, 50),
        Position = UDim2.fromOffset(78, 10),
        BackgroundTransparency = 1,
        Parent = header
    })
    
    -- Username
    local usernameLabel = Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22),
        Position = UDim2.fromOffset(0, 0),
        BackgroundTransparency = 1,
        Text = "op!um",
        TextColor3 = Theme.TextTitle,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = userInfoContainer
    })
    
    -- Username subtext (actual username if different)
    local usernameSubtext = Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        Position = UDim2.fromOffset(0, 22),
        BackgroundTransparency = 1,
        Text = "@op!um",
        TextColor3 = Theme.TextDim,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- TITLE & CONTROLS (Right side of header)
    -- ═══════════════════════════════════════════════════════════════════════
    
    local titleContainer = Create("Frame", {
        Size = UDim2.new(0, 200, 0, 50),
        Position = UDim2.new(1, -220, 0, 10),
        BackgroundTransparency = 1,
        Parent = header
    })
    
    -- Title with gradient
    local titleLabel = Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 24),
        Position = UDim2.fromOffset(0, 5),
        BackgroundTransparency = 1,
        Text = title or "HYPERSHOT",
        TextColor3 = Theme.TextTitle,
        TextSize = 18,
        Font = Enum.Font.GothamBlack,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = titleContainer
    })
    AddGradient(titleLabel, {Theme.Accent, Theme.AccentSecondary}, 90)
    
    -- Version/subtitle
    Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 14),
        Position = UDim2.fromOffset(0, 30),
        BackgroundTransparency = 1,
        Text = "op!um hub",
        TextColor3 = Theme.TextMuted,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = titleContainer
    })
    
    -- Window controls
    local controlsContainer = Create("Frame", {
        Size = UDim2.fromOffset(70, 28),
        Position = UDim2.new(1, -85, 0, 6),
        BackgroundTransparency = 1,
        Parent = header
    })
    
    -- Minimize button
    local minBtn = Create("TextButton", {
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.fromOffset(0, 0),
        BackgroundColor3 = Theme.ElementBg,
        BackgroundTransparency = 0.5,
        Text = "─",
        TextColor3 = Theme.TextDim,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        Parent = controlsContainer
    })
    AddCorner(minBtn, 6)
    
    minBtn.MouseEnter:Connect(function()
        Tween(minBtn, {BackgroundTransparency = 0, BackgroundColor3 = Theme.Warning})
    end)
    minBtn.MouseLeave:Connect(function()
        Tween(minBtn, {BackgroundTransparency = 0.5, BackgroundColor3 = Theme.ElementBg})
    end)
    
    -- Close button
    local closeBtn = Create("TextButton", {
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.fromOffset(34, 0),
        BackgroundColor3 = Theme.ElementBg,
        BackgroundTransparency = 0.5,
        Text = "×",
        TextColor3 = Theme.TextDim,
        TextSize = 18,
        Font = Enum.Font.GothamBold,
        Parent = controlsContainer
    })
    AddCorner(closeBtn, 6)
    
    closeBtn.MouseEnter:Connect(function()
        Tween(closeBtn, {BackgroundTransparency = 0, BackgroundColor3 = Theme.Error, TextColor3 = Theme.Text})
    end)
    closeBtn.MouseLeave:Connect(function()
        Tween(closeBtn, {BackgroundTransparency = 0.5, BackgroundColor3 = Theme.ElementBg, TextColor3 = Theme.TextDim})
    end)
    closeBtn.MouseButton1Click:Connect(function()
        self:Hide()
    end)
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- GRADIENT ACCENT LINE
    -- ═══════════════════════════════════════════════════════════════════════
    
    local accentLine = Create("Frame", {
        Size = UDim2.new(1, -24, 0, 2),
        Position = UDim2.new(0, 12, 1, -2),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Parent = header
    })
    AddCorner(accentLine, 1)
    
    local lineGradient = AddGradient(accentLine, {
        Theme.Accent,
        Theme.AccentSecondary,
        Theme.AccentPink,
        Theme.AccentSecondary,
        Theme.Accent
    }, 0)
    
    -- Animate line gradient
    spawn(function()
        local offset = 0
        while gui.Parent do
            offset = (offset + 0.005) % 1
            lineGradient.Offset = Vector2.new(offset, 0)
            RunService.RenderStepped:Wait()
        end
    end)
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- SIDEBAR
    -- ═══════════════════════════════════════════════════════════════════════
    
    local sidebar = Create("Frame", {
        Size = UDim2.new(0, 56, 1, -78),
        Position = UDim2.fromOffset(6, 72),
        BackgroundColor3 = Theme.Sidebar,
        BorderSizePixel = 0,
        Parent = main
    })
    AddCorner(sidebar, 10)
    AddStroke(sidebar, Theme.Border, 1, 0.5)
    
    local sidebarLayout = Create("UIListLayout", {
        Padding = UDim.new(0, 6),
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        Parent = sidebar
    })
    Create("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        Parent = sidebar
    })
    self.Sidebar = sidebar
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- CONTENT AREA
    -- ═══════════════════════════════════════════════════════════════════════
    
    local content = Create("Frame", {
        Size = UDim2.new(1, -72, 1, -80),
        Position = UDim2.fromOffset(66, 74),
        BackgroundTransparency = 1,
        Parent = main
    })
    self.Content = content
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- DRAGGING
    -- ═══════════════════════════════════════════════════════════════════════
    
    local dragging, dragStart, startPos = false, nil, nil
    
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
        end
    end)
    
    header.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    
    -- Toggle key
    UserInputService.InputBegan:Connect(function(input, gp)
        if not gp and input.KeyCode == Enum.KeyCode.Delete then
            self:Toggle()
        end
    end)
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- ADD TAB
    -- ═══════════════════════════════════════════════════════════════════════
    
    function self:AddTab(icon, tooltip)
        local tabIndex = #self.Tabs + 1
        local tab = {Index = tabIndex, Page = nil, Active = tabIndex == 1}
        
        -- Sidebar button with glassmorphism
        local iconBtn = Create("TextButton", {
            Size = UDim2.fromOffset(42, 42),
            BackgroundColor3 = tabIndex == 1 and Theme.SidebarActive or Theme.Sidebar,
            BackgroundTransparency = tabIndex == 1 and 0 or 0.5,
            Text = icon or "⚙",
            TextColor3 = tabIndex == 1 and Theme.TextTitle or Theme.SidebarIcon,
            TextSize = 18,
            Font = Enum.Font.GothamBold,
            Parent = sidebar
        })
        AddCorner(iconBtn, 10)
        
        if tabIndex == 1 then
            AddStroke(iconBtn, Theme.Accent, 1, 0.3)
        end
        
        tab.Button = iconBtn
        tab.Stroke = tabIndex == 1 and iconBtn:FindFirstChildOfClass("UIStroke") or nil
        
        -- Active indicator
        local activeIndicator = Create("Frame", {
            Size = UDim2.fromOffset(3, 20),
            Position = UDim2.new(0, -6, 0.5, -10),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = tabIndex == 1 and 0 or 1,
            BorderSizePixel = 0,
            Parent = iconBtn
        })
        AddCorner(activeIndicator, 2)
        tab.Indicator = activeIndicator
        
        -- Page container
        local page = Create("Frame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Visible = tabIndex == 1,
            Parent = content
        })
        tab.Page = page
        
        -- Two column layout
        local leftCol = Create("ScrollingFrame", {
            Size = UDim2.new(0.5, -8, 1, 0),
            Position = UDim2.fromOffset(0, 0),
            BackgroundTransparency = 1,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Accent,
            ScrollBarImageTransparency = 0.5,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            Parent = page
        })
        Create("UIListLayout", {Padding = UDim.new(0, 10), Parent = leftCol})
        Create("UIPadding", {PaddingRight = UDim.new(0, 8), Parent = leftCol})
        
        local rightCol = Create("ScrollingFrame", {
            Size = UDim2.new(0.5, -8, 1, 0),
            Position = UDim2.new(0.5, 8, 0, 0),
            BackgroundTransparency = 1,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Accent,
            ScrollBarImageTransparency = 0.5,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            Parent = page
        })
        Create("UIListLayout", {Padding = UDim.new(0, 10), Parent = rightCol})
        Create("UIPadding", {PaddingLeft = UDim.new(0, 8), Parent = rightCol})
        
        tab.LeftColumn = leftCol
        tab.RightColumn = rightCol
        
        iconBtn.MouseEnter:Connect(function()
            if not tab.Active then
                Tween(iconBtn, {BackgroundTransparency = 0.3, BackgroundColor3 = Theme.SidebarHover})
                Tween(iconBtn, {TextColor3 = Theme.TextAccent})
            end
        end)
        iconBtn.MouseLeave:Connect(function()
            if not tab.Active then
                Tween(iconBtn, {BackgroundTransparency = 0.5, BackgroundColor3 = Theme.Sidebar})
                Tween(iconBtn, {TextColor3 = Theme.SidebarIcon})
            end
        end)
        
        iconBtn.MouseButton1Click:Connect(function()
            for _, t in ipairs(self.Tabs) do
                t.Page.Visible = false
                t.Active = false
                if t.Stroke then t.Stroke:Destroy() t.Stroke = nil end
                Tween(t.Button, {BackgroundTransparency = 0.5, BackgroundColor3 = Theme.Sidebar, TextColor3 = Theme.SidebarIcon})
                Tween(t.Indicator, {BackgroundTransparency = 1})
            end
            tab.Page.Visible = true
            tab.Active = true
            tab.Stroke = AddStroke(iconBtn, Theme.Accent, 1, 0.3)
            Tween(iconBtn, {BackgroundTransparency = 0, BackgroundColor3 = Theme.SidebarActive, TextColor3 = Theme.TextTitle})
            Tween(activeIndicator, {BackgroundTransparency = 0})
            self.CurrentPage = tab
            self.LeftColumn = leftCol
            self.RightColumn = rightCol
        end)
        
        table.insert(self.Tabs, tab)
        if tabIndex == 1 then
            self.CurrentPage = tab
            self.LeftColumn = leftCol
            self.RightColumn = rightCol
        end
        
        return tab
    end
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- ADD GROUPBOX
    -- ═══════════════════════════════════════════════════════════════════════
    
    function self:AddGroupbox(title, column)
        local parent = column == "right" and self.RightColumn or self.LeftColumn
        if not parent then return end
        
        local group = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.GroupBg,
            BorderSizePixel = 0,
            Parent = parent
        })
        AddCorner(group, 10)
        AddStroke(group, Theme.Border, 1, 0.5)
        
        -- Glass effect gradient
        local glassGradient = AddGradient(group, {
            Theme.GroupBg,
            Color3.fromRGB(Theme.GroupBg.R * 255 + 5, Theme.GroupBg.G * 255 + 5, Theme.GroupBg.B * 255 + 10)
        }, 180)
        
        -- Title with accent
        local titleHolder = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundTransparency = 1,
            Parent = group
        })
        
        -- Title accent bar
        local titleAccent = Create("Frame", {
            Size = UDim2.fromOffset(3, 16),
            Position = UDim2.fromOffset(12, 8),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            Parent = titleHolder
        })
        AddCorner(titleAccent, 2)
        AddGradient(titleAccent, {Theme.Accent, Theme.AccentSecondary}, 180)
        
        Create("TextLabel", {
            Size = UDim2.new(1, -28, 1, 0),
            Position = UDim2.fromOffset(22, 0),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = Theme.TextAccent,
            TextSize = 13,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = titleHolder
        })
        
        -- Content area
        local groupContent = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            Position = UDim2.fromOffset(0, 32),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = group
        })
        Create("UIListLayout", {Padding = UDim.new(0, 6), Parent = groupContent})
        Create("UIPadding", {
            PaddingLeft = UDim.new(0, 14),
            PaddingRight = UDim.new(0, 14),
            PaddingBottom = UDim.new(0, 14),
            Parent = groupContent
        })
        
        return {Group = group, Content = groupContent}
    end
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- ADD DIVIDER
    -- ═══════════════════════════════════════════════════════════════════════
    
    function self:AddDivider(text, groupbox)
        local parent = groupbox and groupbox.Content or self.LeftColumn
        if not parent then return end
        
        local holder = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 24),
            BackgroundTransparency = 1,
            Parent = parent
        })
        
        -- Left gradient line
        local leftLine = Create("Frame", {
            Size = UDim2.new(0.3, 0, 0, 1),
            Position = UDim2.new(0, 0, 0.5, 0),
            BackgroundColor3 = Theme.Border,
            BorderSizePixel = 0,
            Parent = holder
        })
        AddGradient(leftLine, {Color3.fromRGB(0,0,0), Theme.BorderLight}, 0)
        
        -- Text
        Create("TextLabel", {
            Size = UDim2.new(0.4, 0, 1, 0),
            Position = UDim2.new(0.3, 0, 0, 0),
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = Theme.TextMuted,
            TextSize = 10,
            Font = Enum.Font.GothamBold,
            Parent = holder
        })
        
        -- Right gradient line
        local rightLine = Create("Frame", {
            Size = UDim2.new(0.3, 0, 0, 1),
            Position = UDim2.new(0.7, 0, 0.5, 0),
            BackgroundColor3 = Theme.Border,
            BorderSizePixel = 0,
            Parent = holder
        })
        AddGradient(rightLine, {Theme.BorderLight, Color3.fromRGB(0,0,0)}, 0)
        
        return holder
    end
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- ADD TOGGLE
    -- ═══════════════════════════════════════════════════════════════════════
    
    function self:AddToggle(name, default, callback, groupbox)
        local parent = groupbox and groupbox.Content or self.LeftColumn
        if not parent then return end
        
        local value = default or false
        
        local holder = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundTransparency = 1,
            Parent = parent
        })
        
        -- Modern Switch Background
        local switchBg = Create("Frame", {
            Size = UDim2.fromOffset(42, 22),
            Position = UDim2.new(1, -42, 0.5, -11),
            BackgroundColor3 = value and Theme.ToggleOn or Theme.ToggleOff,
            BorderSizePixel = 0,
            Parent = holder
        })
        AddCorner(switchBg, 11)
        
        -- Glow effect when on
        local glow = Create("Frame", {
            Size = UDim2.new(1, 10, 1, 10),
            Position = UDim2.fromOffset(-5, -5),
            BackgroundColor3 = Theme.ToggleOn,
            BackgroundTransparency = value and 0.7 or 1,
            BorderSizePixel = 0,
            ZIndex = 0,
            Parent = switchBg
        })
        AddCorner(glow, 14)
        
        -- Switch Knob
        local knob = Create("Frame", {
            Size = UDim2.fromOffset(18, 18),
            Position = value and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2),
            BackgroundColor3 = Theme.ToggleKnob,
            BorderSizePixel = 0,
            Parent = switchBg
        })
        AddCorner(knob, 9)
        
        -- Label on left
        Create("TextLabel", {
            Size = UDim2.new(1, -55, 1, 0),
            Position = UDim2.fromOffset(0, 0),
            BackgroundTransparency = 1,
            Text = name,
            TextColor3 = Theme.Text,
            TextSize = 13,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = holder
        })
        
        local btn = Create("TextButton", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            Parent = holder
        })
        
        btn.MouseButton1Click:Connect(function()
            value = not value
            Tween(switchBg, {BackgroundColor3 = value and Theme.ToggleOn or Theme.ToggleOff})
            Tween(knob, {Position = value and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)})
            Tween(glow, {BackgroundTransparency = value and 0.7 or 1})
            if callback then callback(value) end
        end)
        
        btn.MouseEnter:Connect(function()
            Tween(switchBg, {BackgroundColor3 = value and Theme.AccentGlow or Theme.ElementHover})
        end)
        btn.MouseLeave:Connect(function()
            Tween(switchBg, {BackgroundColor3 = value and Theme.ToggleOn or Theme.ToggleOff})
        end)
        
        return {
            Set = function(_, v)
                value = v
                switchBg.BackgroundColor3 = v and Theme.ToggleOn or Theme.ToggleOff
                knob.Position = v and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)
                glow.BackgroundTransparency = v and 0.7 or 1
            end,
            Get = function() return value end
        }
    end
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- ADD SLIDER
    -- ═══════════════════════════════════════════════════════════════════════
    
    function self:AddSlider(name, min, max, default, callback, groupbox)
        local parent = groupbox and groupbox.Content or self.LeftColumn
        if not parent then return end
        
        local value = default or min
        
        local holder = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 46),
            BackgroundTransparency = 1,
            Parent = parent
        })
        
        -- Top row: value box + name
        local valueBox = Create("Frame", {
            Size = UDim2.new(0.35, 0, 0, 22),
            Position = UDim2.fromOffset(0, 0),
            BackgroundColor3 = Theme.ElementBg,
            BorderSizePixel = 0,
            Parent = holder
        })
        AddCorner(valueBox, 6)
        AddStroke(valueBox, Theme.Border, 1, 0.5)
        
        -- Accent bar
        local accentBar = Create("Frame", {
            Size = UDim2.fromOffset(3, 22),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            Parent = valueBox
        })
        AddCorner(accentBar, 2)
        AddGradient(accentBar, {Theme.Accent, Theme.AccentSecondary}, 180)
        
        -- Value text
        local valueLabel = Create("TextLabel", {
            Size = UDim2.new(1, -12, 1, 0),
            Position = UDim2.fromOffset(10, 0),
            BackgroundTransparency = 1,
            Text = tostring(math.floor(value)) .. "/" .. tostring(max),
            TextColor3 = Theme.Text,
            TextSize = 12,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = valueBox
        })
        
        -- Name label
        Create("TextLabel", {
            Size = UDim2.new(0.6, 0, 0, 22),
            Position = UDim2.new(0.38, 8, 0, 0),
            BackgroundTransparency = 1,
            Text = name,
            TextColor3 = Theme.Text,
            TextSize = 13,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = holder
        })
        
        -- Slider track
        local track = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 8),
            Position = UDim2.new(0, 0, 0, 30),
            BackgroundColor3 = Theme.ElementBg,
            BorderSizePixel = 0,
            Parent = holder
        })
        AddCorner(track, 4)
        
        -- Slider fill with gradient
        local fill = Create("Frame", {
            Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            Parent = track
        })
        AddCorner(fill, 4)
        AddGradient(fill, {Theme.Accent, Theme.AccentSecondary}, 0)
        
        -- Knob
        local knobContainer = Create("Frame", {
            Size = UDim2.fromOffset(16, 16),
            Position = UDim2.new((value - min) / (max - min), -8, 0.5, -8),
            BackgroundColor3 = Theme.AccentGlow,
            BorderSizePixel = 0,
            Parent = track
        })
        AddCorner(knobContainer, 8)
        AddStroke(knobContainer, Theme.Accent, 2)
        
        local sliderBtn = Create("TextButton", {
            Size = UDim2.new(1, 0, 1, 12),
            Position = UDim2.fromOffset(0, -6),
            BackgroundTransparency = 1,
            Text = "",
            Parent = track
        })
        
        local sliderDragging = false
        
        local function updateSlider(input)
            local pct = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
            value = min + (max - min) * pct
            
            if max <= 1 then
                value = math.floor(value * 100) / 100
                valueLabel.Text = string.format("%.2f", value)
            else
                value = math.floor(value)
                valueLabel.Text = tostring(value) .. "/" .. tostring(max)
            end
            
            fill.Size = UDim2.new(pct, 0, 1, 0)
            knobContainer.Position = UDim2.new(pct, -8, 0.5, -8)
            if callback then callback(value) end
        end
        
        sliderBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                sliderDragging = true
                updateSlider(input)
            end
        end)
        sliderBtn.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                sliderDragging = false
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if sliderDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                updateSlider(input)
            end
        end)
        
        return {
            Set = function(_, v)
                value = v
                local pct = (v - min) / (max - min)
                fill.Size = UDim2.new(pct, 0, 1, 0)
                knobContainer.Position = UDim2.new(pct, -8, 0.5, -8)
                if max <= 1 then
                    valueLabel.Text = string.format("%.2f", v)
                else
                    valueLabel.Text = tostring(math.floor(v)) .. "/" .. tostring(max)
                end
            end,
            Get = function() return value end
        }
    end
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- ADD DROPDOWN
    -- ═══════════════════════════════════════════════════════════════════════
    
    function self:AddDropdown(name, options, default, callback, groupbox)
        local parent = groupbox and groupbox.Content or self.LeftColumn
        if not parent then return end
        
        options = options or {}
        local value = default or (options[1] or "")
        local isOpen = false
        
        local holder = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 28),
            BackgroundTransparency = 1,
            ClipsDescendants = false,
            ZIndex = 10,
            Parent = parent
        })
        
        -- Value display box
        local valueBox = Create("TextButton", {
            Size = UDim2.new(0.48, 0, 0, 24),
            Position = UDim2.fromOffset(0, 2),
            BackgroundColor3 = Theme.ElementBg,
            BorderSizePixel = 0,
            Text = "",
            ZIndex = 10,
            Parent = holder
        })
        AddCorner(valueBox, 6)
        AddStroke(valueBox, Theme.Border, 1, 0.5)
        
        local valueLabel = Create("TextLabel", {
            Size = UDim2.new(1, -28, 1, 0),
            Position = UDim2.fromOffset(10, 0),
            BackgroundTransparency = 1,
            Text = tostring(value),
            TextColor3 = Theme.TextAccent,
            TextSize = 12,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 11,
            Parent = valueBox
        })
        
        -- Arrow using simple character
        local arrow = Create("TextLabel", {
            Size = UDim2.fromOffset(20, 24),
            Position = UDim2.new(1, -22, 0, 0),
            BackgroundTransparency = 1,
            Text = "v",
            TextColor3 = Theme.Accent,
            TextSize = 11,
            Font = Enum.Font.GothamBold,
            ZIndex = 11,
            Parent = valueBox
        })
        
        -- Name label
        Create("TextLabel", {
            Size = UDim2.new(0.48, -10, 1, 0),
            Position = UDim2.new(0.52, 0, 0, 0),
            BackgroundTransparency = 1,
            Text = name,
            TextColor3 = Theme.Text,
            TextSize = 13,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 10,
            Parent = holder
        })
        
        -- Options container - parent to main for overlay
        local optionsContainer = Create("Frame", {
            Size = UDim2.fromOffset(150, #options * 28 + 10),
            Position = UDim2.fromOffset(0, 0),
            BackgroundColor3 = Theme.WindowBg,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 999,
            Parent = main
        })
        AddCorner(optionsContainer, 8)
        AddStroke(optionsContainer, Theme.Accent, 1, 0.5)
        
        -- Create option buttons directly in container with padding
        local optionsLayout = Create("UIListLayout", {
            Padding = UDim.new(0, 3),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = optionsContainer
        })
        Create("UIPadding", {
            PaddingTop = UDim.new(0, 5),
            PaddingBottom = UDim.new(0, 5),
            PaddingLeft = UDim.new(0, 5),
            PaddingRight = UDim.new(0, 5),
            Parent = optionsContainer
        })
        
        -- Track option buttons
        local optionButtons = {}
        
        -- Create option buttons
        for i, opt in ipairs(options) do
            local isSelected = (opt == value)
            
            local optBtn = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundColor3 = isSelected and Theme.Accent or Theme.ElementBg,
                BackgroundTransparency = isSelected and 0.3 or 0.6,
                Text = tostring(opt),
                TextColor3 = isSelected and Theme.Text or Theme.TextDim,
                TextSize = 12,
                Font = Enum.Font.Gotham,
                LayoutOrder = i,
                ZIndex = 1000,
                AutoButtonColor = false,
                Parent = optionsContainer
            })
            AddCorner(optBtn, 4)
            optionButtons[opt] = optBtn
            
            optBtn.MouseEnter:Connect(function()
                if opt ~= value then
                    optBtn.BackgroundTransparency = 0.4
                    optBtn.BackgroundColor3 = Theme.SidebarHover
                    optBtn.TextColor3 = Theme.Text
                end
            end)
            
            optBtn.MouseLeave:Connect(function()
                if opt ~= value then
                    optBtn.BackgroundTransparency = 0.6
                    optBtn.BackgroundColor3 = Theme.ElementBg
                    optBtn.TextColor3 = Theme.TextDim
                end
            end)
            
            optBtn.MouseButton1Click:Connect(function()
                -- Update all buttons
                for optName, btn in pairs(optionButtons) do
                    if optName == opt then
                        btn.BackgroundTransparency = 0.3
                        btn.BackgroundColor3 = Theme.Accent
                        btn.TextColor3 = Theme.Text
                    else
                        btn.BackgroundTransparency = 0.6
                        btn.BackgroundColor3 = Theme.ElementBg
                        btn.TextColor3 = Theme.TextDim
                    end
                end
                
                value = opt
                valueLabel.Text = tostring(opt)
                optionsContainer.Visible = false
                arrow.Text = "v"
                isOpen = false
                if callback then callback(value) end
            end)
        end
        
        -- Function to update dropdown position
        local function updateDropdownPosition()
            local absPos = valueBox.AbsolutePosition
            local absSize = valueBox.AbsoluteSize
            local mainPos = main.AbsolutePosition
            
            optionsContainer.Position = UDim2.fromOffset(
                absPos.X - mainPos.X,
                absPos.Y - mainPos.Y + absSize.Y + 4
            )
            optionsContainer.Size = UDim2.fromOffset(absSize.X, #options * 27 + 10)
        end
        
        -- Toggle dropdown
        valueBox.MouseButton1Click:Connect(function()
            isOpen = not isOpen
            
            if isOpen then
                updateDropdownPosition()
                optionsContainer.Visible = true
                arrow.Text = "^"
            else
                optionsContainer.Visible = false
                arrow.Text = "v"
            end
        end)
        
        valueBox.MouseEnter:Connect(function()
            Tween(valueBox, {BackgroundColor3 = Theme.SidebarHover})
        end)
        valueBox.MouseLeave:Connect(function()
            if not isOpen then
                Tween(valueBox, {BackgroundColor3 = Theme.ElementBg})
            end
        end)
        
        return {
            Set = function(_, v)
                value = v
                valueLabel.Text = tostring(v)
                for optName, btn in pairs(optionButtons) do
                    if optName == v then
                        btn.BackgroundTransparency = 0.3
                        btn.BackgroundColor3 = Theme.Accent
                        btn.TextColor3 = Theme.Text
                    else
                        btn.BackgroundTransparency = 0.6
                        btn.BackgroundColor3 = Theme.ElementBg
                        btn.TextColor3 = Theme.TextDim
                    end
                end
            end,
            Get = function() return value end,
            Close = function()
                optionsContainer.Visible = false
                arrow.Text = "v"
                isOpen = false
            end
        }
    end
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- ADD BUTTON
    -- ═══════════════════════════════════════════════════════════════════════
    
    function self:AddButton(name, callback, groupbox)
        local parent = groupbox and groupbox.Content or self.LeftColumn
        if not parent then return end
        
        local btn = Create("TextButton", {
            Size = UDim2.new(0, 90, 0, 28),
            BackgroundColor3 = Theme.ElementBg,
            Text = name,
            TextColor3 = Theme.Text,
            TextSize = 12,
            Font = Enum.Font.GothamSemibold,
            Parent = parent
        })
        AddCorner(btn, 6)
        AddStroke(btn, Theme.Border, 1, 0.5)
        
        btn.MouseEnter:Connect(function()
            Tween(btn, {BackgroundColor3 = Theme.Accent, TextColor3 = Theme.TextTitle})
        end)
        btn.MouseLeave:Connect(function()
            Tween(btn, {BackgroundColor3 = Theme.ElementBg, TextColor3 = Theme.Text})
        end)
        btn.MouseButton1Click:Connect(function()
            -- Click effect
            Tween(btn, {BackgroundColor3 = Theme.AccentSecondary}, 0.1)
            wait(0.1)
            Tween(btn, {BackgroundColor3 = Theme.Accent}, 0.1)
            if callback then callback() end
        end)
        
        return btn
    end
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- ADD KEYBIND (Interactive - Click to change)
    -- ═══════════════════════════════════════════════════════════════════════
    
    -- Global flag to prevent multiple keybinds listening at once
    local isAnyKeybindListening = false
    local activeKeybindConnection = nil
    
    function self:AddKeybind(defaultKey, name, callback, groupbox)
        local parent = groupbox and groupbox.Content or self.LeftColumn
        if not parent then return end
        
        local currentKey = defaultKey or "None"
        local isListening = false
        local thisConnection = nil
        
        local holder = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 28),
            BackgroundTransparency = 1,
            Parent = parent
        })
        
        -- Key badge (clickable)
        local keyBadge = Create("TextButton", {
            Size = UDim2.fromOffset(70, 24),
            Position = UDim2.fromOffset(0, 2),
            BackgroundColor3 = Theme.ElementBg,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            Parent = holder
        })
        AddCorner(keyBadge, 6)
        AddStroke(keyBadge, Theme.Accent, 1, 0.5)
        
        local keyLabel = Create("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = currentKey,
            TextColor3 = Theme.TextAccent,
            TextSize = 11,
            Font = Enum.Font.GothamBold,
            Parent = keyBadge
        })
        
        -- Name label
        Create("TextLabel", {
            Size = UDim2.new(1, -80, 1, 0),
            Position = UDim2.fromOffset(78, 0),
            BackgroundTransparency = 1,
            Text = name,
            TextColor3 = Theme.Text,
            TextSize = 13,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = holder
        })
        
        -- Function to stop listening
        local function stopListening()
            if thisConnection then
                thisConnection:Disconnect()
                thisConnection = nil
            end
            isListening = false
            isAnyKeybindListening = false
            activeKeybindConnection = nil
            keyLabel.TextColor3 = Theme.TextAccent
            Tween(keyBadge, {BackgroundColor3 = Theme.ElementBg}, 0.2)
        end
        
        -- Hover effect
        keyBadge.MouseEnter:Connect(function()
            if not isListening then
                Tween(keyBadge, {BackgroundColor3 = Theme.SidebarHover})
            end
        end)
        keyBadge.MouseLeave:Connect(function()
            if not isListening then
                Tween(keyBadge, {BackgroundColor3 = Theme.ElementBg})
            end
        end)
        
        -- Click to listen for new key
        keyBadge.MouseButton1Click:Connect(function()
            -- If already listening on this keybind, stop
            if isListening then
                keyLabel.Text = currentKey
                stopListening()
                return
            end
            
            -- If another keybind is listening, cancel it first
            if isAnyKeybindListening and activeKeybindConnection then
                activeKeybindConnection:Disconnect()
            end
            
            isListening = true
            isAnyKeybindListening = true
            keyLabel.Text = "..."
            keyLabel.TextColor3 = Theme.Warning
            Tween(keyBadge, {BackgroundColor3 = Theme.Warning}, 0.2)
            
            -- Small delay to ignore the click that opened this
            local startTime = tick()
            
            thisConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
                -- Ignore inputs in the first 0.1 seconds (to skip the initial click)
                if tick() - startTime < 0.1 then return end
                
                local keyName = nil
                
                -- Handle keyboard input
                if input.UserInputType == Enum.UserInputType.Keyboard then
                    keyName = input.KeyCode.Name
                -- Handle mouse input (don't check gameProcessed for mouse)
                elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
                    keyName = "Mouse1"
                elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                    keyName = "Mouse2"
                elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
                    keyName = "Mouse3"
                end
                
                if keyName then
                    -- Escape to cancel
                    if keyName == "Escape" then
                        keyLabel.Text = currentKey
                    else
                        currentKey = keyName
                        keyLabel.Text = keyName
                        if callback then callback(keyName) end
                    end
                    
                    stopListening()
                end
            end)
            
            activeKeybindConnection = thisConnection
        end)
        
        return {
            Get = function() return currentKey end,
            Set = function(_, newKey)
                currentKey = newKey
                keyLabel.Text = newKey
            end,
            GetKeyCode = function()
                -- Convert string to KeyCode or InputType
                if currentKey == "Mouse1" then
                    return Enum.UserInputType.MouseButton1
                elseif currentKey == "Mouse2" then
                    return Enum.UserInputType.MouseButton2
                elseif currentKey == "Mouse3" then
                    return Enum.UserInputType.MouseButton3
                else
                    return Enum.KeyCode[currentKey] or Enum.KeyCode.Unknown
                end
            end,
            IsListening = function() return isListening end
        }
    end
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- VISIBILITY
    -- ═══════════════════════════════════════════════════════════════════════
    
    local isAnimating = false
    
    -- Helper to set transparency on all descendants
    local function setDescendantsTransparency(parent, mult)
        for _, child in pairs(parent:GetDescendants()) do
            if child:IsA("Frame") then
                if child:GetAttribute("OriginalBgTransparency") == nil then
                    child:SetAttribute("OriginalBgTransparency", child.BackgroundTransparency)
                end
                child.BackgroundTransparency = 1 - ((1 - child:GetAttribute("OriginalBgTransparency")) * mult)
            elseif child:IsA("TextLabel") or child:IsA("TextButton") then
                if child:GetAttribute("OriginalTextTransparency") == nil then
                    child:SetAttribute("OriginalTextTransparency", child.TextTransparency)
                end
                if child:GetAttribute("OriginalBgTransparency") == nil then
                    child:SetAttribute("OriginalBgTransparency", child.BackgroundTransparency)
                end
                child.TextTransparency = 1 - ((1 - child:GetAttribute("OriginalTextTransparency")) * mult)
                child.BackgroundTransparency = 1 - ((1 - child:GetAttribute("OriginalBgTransparency")) * mult)
            elseif child:IsA("ImageLabel") then
                if child:GetAttribute("OriginalImageTransparency") == nil then
                    child:SetAttribute("OriginalImageTransparency", child.ImageTransparency)
                end
                child.ImageTransparency = 1 - ((1 - child:GetAttribute("OriginalImageTransparency")) * mult)
            elseif child:IsA("UIStroke") then
                if child:GetAttribute("OriginalStrokeTransparency") == nil then
                    child:SetAttribute("OriginalStrokeTransparency", child.Transparency)
                end
                child.Transparency = 1 - ((1 - child:GetAttribute("OriginalStrokeTransparency")) * mult)
            end
        end
    end
    
    function self:Show()
        if isAnimating then return end
        isAnimating = true
        
        gui.Enabled = true
        main.Visible = true
        overlay.Visible = true
        
        -- Set everything transparent first
        main.BackgroundTransparency = 1
        overlay.BackgroundTransparency = 1
        setDescendantsTransparency(main, 0)
        
        -- Animate in
        local startTime = tick()
        local duration = 0.25
        
        local connection
        connection = RunService.RenderStepped:Connect(function()
            local elapsed = tick() - startTime
            local progress = math.min(elapsed / duration, 1)
            local eased = 1 - math.pow(1 - progress, 3) -- Ease out cubic
            
            main.BackgroundTransparency = 1 - eased
            overlay.BackgroundTransparency = 1 - (eased * 0.65)
            setDescendantsTransparency(main, eased)
            
            if progress >= 1 then
                connection:Disconnect()
                isAnimating = false
            end
        end)
    end
    
    function self:Hide()
        if isAnimating then return end
        isAnimating = true
        
        -- Animate out
        local startTime = tick()
        local duration = 0.2
        
        local connection
        connection = RunService.RenderStepped:Connect(function()
            local elapsed = tick() - startTime
            local progress = math.min(elapsed / duration, 1)
            local eased = math.pow(progress, 2) -- Ease in quad
            
            main.BackgroundTransparency = eased
            overlay.BackgroundTransparency = 0.35 + (eased * 0.65)
            setDescendantsTransparency(main, 1 - eased)
            
            if progress >= 1 then
                connection:Disconnect()
                main.Visible = false
                overlay.Visible = false
                gui.Enabled = false
                isAnimating = false
                
                -- Reset transparencies for next show
                setDescendantsTransparency(main, 1)
            end
        end)
    end
    
    function self:Toggle()
        if isAnimating then return end
        if main.Visible then self:Hide() else self:Show() end
    end
    
    function self:Destroy()
        if self._toggleConnection then
            self._toggleConnection:Disconnect()
        end
        gui:Destroy()
    end
    
    -- ═══════════════════════════════════════════════════════════════════════
    -- TOGGLE KEYBIND HANDLER (Dynamic from config)
    -- ═══════════════════════════════════════════════════════════════════════
    
    local function isKeyMatch(input, keyName)
        if not keyName then return false end
        
        -- Mouse buttons
        if keyName == "Mouse1" and input.UserInputType == Enum.UserInputType.MouseButton1 then
            return true
        elseif keyName == "Mouse2" and input.UserInputType == Enum.UserInputType.MouseButton2 then
            return true
        elseif keyName == "Mouse3" and input.UserInputType == Enum.UserInputType.MouseButton3 then
            return true
        end
        
        -- Keyboard
        if input.UserInputType == Enum.UserInputType.Keyboard then
            return input.KeyCode.Name == keyName
        end
        
        return false
    end
    
    -- Store connection for cleanup
    self._toggleConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        -- Get toggle key from config (supports dynamic changes)
        local toggleKey = nil
        pcall(function()
            if getgenv().HS_Config and getgenv().HS_Config.Keybinds then
                toggleKey = getgenv().HS_Config.Keybinds.ToggleMenu
            end
        end)
        
        -- Default fallback
        if not toggleKey then
            toggleKey = "Delete"
        end
        
        if isKeyMatch(input, toggleKey) then
            self:Toggle()
        end
    end)
    
    self:Show()
    return self
end

return Library
