-- Astra BSS (Bee Swarm Simulator)
-- File: bssatlas1.lua
-- Creators: uze271 and quater

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local SessionStart = os.clock()

-- Safe GUI Parent Resolution (fixes silent failure on mobile/PC executors)
local function GetSafeGuiParent()
    if type(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and typeof(res) == "Instance" then
            return res
        end
    end
    local okCore, core = pcall(function()
        return game:GetService("CoreGui")
    end)
    if okCore and typeof(core) == "Instance" then
        local test = Instance.new("Folder")
        local canParent = pcall(function()
            test.Parent = core
        end)
        test:Destroy()
        if canParent then
            return core
        end
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local ParentGui = GetSafeGuiParent()

-- Destroy ALL old Astra / Atlas menus so the new version always renders fresh
for _, obj in ipairs(ParentGui:GetChildren()) do
    if obj.Name == "AstraBSS_UI" or obj.Name == "AtlasBSS_UI" then
        pcall(function() obj:Destroy() end)
    end
end
if LocalPlayer:FindFirstChild("PlayerGui") then
    for _, obj in ipairs(LocalPlayer.PlayerGui:GetChildren()) do
        if obj.Name == "AstraBSS_UI" or obj.Name == "AtlasBSS_UI" then
            pcall(function() obj:Destroy() end)
        end
    end
end

-- State & Theme Configuration
local ThemeState = {
    Mode = "Gradient", -- "Solid", "Gradient", "NewYear"
    PrimaryColor = Color3.fromRGB(115, 75, 255),
    SecondaryColor = Color3.fromRGB(45, 195, 255),
    BackgroundColor = Color3.fromRGB(18, 19, 24),
    PanelColor = Color3.fromRGB(25, 27, 34),
    TextColor = Color3.fromRGB(242, 244, 248),
    SubTextColor = Color3.fromRGB(155, 162, 178)
}

local ColorPresets = {
    { Name = "Amethyst",   C1 = Color3.fromRGB(130, 80, 255),  C2 = Color3.fromRGB(65, 170, 255) },
    { Name = "Crimson",    C1 = Color3.fromRGB(235, 55, 85),   C2 = Color3.fromRGB(255, 145, 65) },
    { Name = "Emerald",    C1 = Color3.fromRGB(35, 200, 130),  C2 = Color3.fromRGB(40, 165, 220) },
    { Name = "Gold Honey", C1 = Color3.fromRGB(255, 185, 45),  C2 = Color3.fromRGB(255, 115, 40) },
    { Name = "Midnight",   C1 = Color3.fromRGB(70, 95, 235),   C2 = Color3.fromRGB(145, 65, 235) },
    { Name = "Sakura",     C1 = Color3.fromRGB(255, 105, 180), C2 = Color3.fromRGB(175, 110, 255) },
}

local AccentStrokes = {}
local AccentGradients = {}
local AccentFills = {}

local function FormatTime(seconds)
    local hrs = math.floor(seconds / 3600)
    local mins = math.floor((seconds % 3600) / 60)
    local secs = math.floor(seconds % 60)
    return string.format("%02d:%02d:%02d", hrs, mins, secs)
end

local function Create(className, props, children)
    local inst = Instance.new(className)
    for k, v in pairs(props or {}) do
        inst[k] = v
    end
    for _, child in ipairs(children or {}) do
        child.Parent = inst
    end
    return inst
end

-- Root ScreenGui
local ScreenGui = Create("ScreenGui", {
    Name = "AstraBSS_UI",
    ResetOnSpawn = false,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    Parent = ParentGui
})

-- Floating Toggle Button
local ToggleBtn = Create("TextButton", {
    Name = "AstraToggle",
    Size = UDim2.new(0, 48, 0, 48),
    Position = UDim2.new(0, 18, 0.5, -24),
    BackgroundColor3 = ThemeState.PanelColor,
    Text = "A",
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    TextColor3 = ThemeState.TextColor,
    AutoButtonColor = false,
    Parent = ScreenGui
}, {
    Create("UICorner", { CornerRadius = UDim.new(0, 14) })
})

local ToggleStroke = Create("UIStroke", {
    Thickness = 2,
    Color = Color3.new(1, 1, 1),
    Parent = ToggleBtn
})
local ToggleGrad = Create("UIGradient", {
    Color = ColorSequence.new(ThemeState.PrimaryColor, ThemeState.SecondaryColor),
    Rotation = 45,
    Parent = ToggleStroke
})
table.insert(AccentStrokes, ToggleStroke)
table.insert(AccentGradients, ToggleGrad)

-- Main Window
local MainFrame = Create("Frame", {
    Name = "MainWindow",
    Size = UDim2.new(0, 560, 0, 360),
    Position = UDim2.new(0.5, -280, 0.5, -180),
    BackgroundColor3 = ThemeState.BackgroundColor,
    ClipsDescendants = true,
    Visible = true,
    Parent = ScreenGui
}, {
    Create("UICorner", { CornerRadius = UDim.new(0, 14) })
})

local MainStroke = Create("UIStroke", {
    Thickness = 2,
    Color = Color3.new(1, 1, 1),
    Parent = MainFrame
})
local MainGrad = Create("UIGradient", {
    Color = ColorSequence.new(ThemeState.PrimaryColor, ThemeState.SecondaryColor),
    Rotation = 35,
    Parent = MainStroke
})
table.insert(AccentStrokes, MainStroke)
table.insert(AccentGradients, MainGrad)

-- Festive Snow Container
local SnowLayer = Create("Frame", {
    Name = "NewYearAtmosphere",
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 2,
    Parent = MainFrame
})

Create("Frame", {
    Name = "GarlandBar",
    Size = UDim2.new(1, 0, 0, 4),
    BackgroundColor3 = Color3.new(1, 1, 1),
    BorderSizePixel = 0,
    ZIndex = 6,
    Parent = SnowLayer
}, {
    Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.0, Color3.fromRGB(235, 50, 70)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 205, 65)),
            ColorSequenceKeypoint.new(0.66, Color3.fromRGB(45, 210, 115)),
            ColorSequenceKeypoint.new(1.0, Color3.fromRGB(70, 185, 255))
        })
    })
})

local Snowflakes = {}
for i = 1, 24 do
    local sz = math.random(3, 6)
    local flake = Create("Frame", {
        Size = UDim2.new(0, sz, 0, sz),
        Position = UDim2.new(math.random(), 0, math.random(), 0),
        BackgroundColor3 = Color3.fromRGB(240, 248, 255),
        BackgroundTransparency = math.random(20, 60) / 100,
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = SnowLayer
    }, {
        Create("UICorner", { CornerRadius = UDim.new(1, 0) })
    })
    table.insert(Snowflakes, {
        Obj = flake,
        Speed = math.random(12, 28) / 100,
        Drift = math.random(-8, 8) / 100
    })
end

-- Top Header
local Header = Create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = ThemeState.PanelColor,
    BorderSizePixel = 0,
    ZIndex = 3,
    Parent = MainFrame
})

local TitleLabel = Create("TextLabel", {
    Size = UDim2.new(0, 220, 1, 0),
    Position = UDim2.new(0, 16, 0, 0),
    BackgroundTransparency = 1,
    Text = "ASTRA <font color='rgb(160,170,190)'>| BSS v1</font>",
    RichText = true,
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    TextColor3 = ThemeState.TextColor,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 4,
    Parent = Header
})

local ThemeBadge = Create("TextLabel", {
    Size = UDim2.new(0, 160, 0, 22),
    Position = UDim2.new(1, -210, 0.5, -11),
    BackgroundColor3 = Color3.fromRGB(34, 37, 46),
    Text = "Theme: Gradient",
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    TextColor3 = ThemeState.SubTextColor,
    ZIndex = 4,
    Parent = Header
}, {
    Create("UICorner", { CornerRadius = UDim.new(0, 6) })
})

local CloseBtn = Create("TextButton", {
    Size = UDim2.new(0, 28, 0, 28),
    Position = UDim2.new(1, -38, 0.5, -14),
    BackgroundColor3 = Color3.fromRGB(36, 38, 48),
    Text = "×",
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    TextColor3 = ThemeState.TextColor,
    ZIndex = 4,
    Parent = Header
}, {
    Create("UICorner", { CornerRadius = UDim.new(0, 8) })
})

local function MakeDraggable(dragHandle, targetFrame)
    local dragging, dragInput, dragStart, startPos
    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = targetFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    dragHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            targetFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

MakeDraggable(Header, MainFrame)
MakeDraggable(ToggleBtn, ToggleBtn)

CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)
ToggleBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

-- Sidebar & Content
local Sidebar = Create("Frame", {
    Name = "Sidebar",
    Size = UDim2.new(0, 138, 1, -44),
    Position = UDim2.new(0, 0, 0, 44),
    BackgroundColor3 = Color3.fromRGB(21, 23, 29),
    BorderSizePixel = 0,
    ZIndex = 3,
    Parent = MainFrame
}, {
    Create("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10)
    }),
    Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6)
    })
})

local ContentHolder = Create("Frame", {
    Name = "ContentHolder",
    Size = UDim2.new(1, -138, 1, -44),
    Position = UDim2.new(0, 138, 0, 44),
    BackgroundTransparency = 1,
    ZIndex = 3,
    Parent = MainFrame
})

local Tabs = {}
local TabButtons = {}

local function CreateTab(name, order)
    local btn = Create("TextButton", {
        Name = name .. "TabBtn",
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Color3.fromRGB(30, 33, 42),
        BackgroundTransparency = 1,
        Text = "  " .. name,
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        TextColor3 = ThemeState.SubTextColor,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = order,
        AutoButtonColor = false,
        ZIndex = 4,
        Parent = Sidebar
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 8) })
    })

    local indicator = Create("Frame", {
        Name = "ActiveBar",
        Size = UDim2.new(0, 3, 0, 18),
        Position = UDim2.new(0, 0, 0.5, -9),
        BackgroundColor3 = Color3.new(1, 1, 1),
        Visible = false,
        ZIndex = 5,
        Parent = btn
    }, {
        Create("UICorner", { CornerRadius = UDim.new(1, 0) })
    })
    local indGrad = Create("UIGradient", {
        Color = ColorSequence.new(ThemeState.PrimaryColor, ThemeState.SecondaryColor),
        Rotation = 90,
        Parent = indicator
    })
    table.insert(AccentFills, indicator)
    table.insert(AccentGradients, indGrad)

    local page = Create("ScrollingFrame", {
        Name = name .. "Page",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Color3.fromRGB(80, 85, 100),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        ZIndex = 3,
        Parent = ContentHolder
    }, {
        Create("UIPadding", {
            PaddingTop = UDim.new(0, 12),
            PaddingBottom = UDim.new(0, 12),
            PaddingLeft = UDim.new(0, 14),
            PaddingRight = UDim.new(0, 14)
        }),
        Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 10)
        })
    })

    Tabs[name] = page
    TabButtons[name] = { Button = btn, Indicator = indicator }

    btn.MouseButton1Click:Connect(function()
        for tName, tPage in pairs(Tabs) do
            local active = (tName == name)
            tPage.Visible = active
            TabButtons[tName].Button.BackgroundTransparency = active and 0 or 1
            TabButtons[tName].Button.TextColor3 = active and ThemeState.TextColor or ThemeState.SubTextColor
            TabButtons[tName].Indicator.Visible = active
        end
    end)

    return page
end

local function CreateCard(parent, title, order)
    local card = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = ThemeState.PanelColor,
        LayoutOrder = order or 1,
        ZIndex = 3,
        Parent = parent
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
        Create("UIPadding", {
            PaddingTop = UDim.new(0, 10),
            PaddingBottom = UDim.new(0, 10),
            PaddingLeft = UDim.new(0, 12),
            PaddingRight = UDim.new(0, 12)
        }),
        Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6)
        })
    })

    if title and title ~= "" then
        Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 18),
            BackgroundTransparency = 1,
            Text = title,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            TextColor3 = ThemeState.TextColor,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 0,
            ZIndex = 4,
            Parent = card
        })
    end

    return card
end

local function AddInfoRow(parent, labelText, valueText, order)
    local row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        LayoutOrder = order or 1,
        ZIndex = 4,
        Parent = parent
    })

    Create("TextLabel", {
        Size = UDim2.new(0.48, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = labelText,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = ThemeState.SubTextColor,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
        Parent = row
    })

    local right = Create("TextLabel", {
        Size = UDim2.new(0.52, 0, 1, 0),
        Position = UDim2.new(0.48, 0, 0, 0),
        BackgroundTransparency = 1,
        Text = valueText,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextColor3 = ThemeState.TextColor,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 4,
        Parent = row
    })

    return right
end

local HomePage = CreateTab("Home", 1)
local FarmPage = CreateTab("Farm", 2)
local PlayerPage = CreateTab("Player", 3)
local GuiPage = CreateTab("Gui", 4)

-- HOME TAB
local InfoCard = CreateCard(HomePage, "Session & Script Info", 1)
local SessionTimeVal = AddInfoRow(InfoCard, "Session Time:", "00:00:00", 1)
AddInfoRow(InfoCard, "Player:", LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")", 2)
AddInfoRow(InfoCard, "Experience:", "Bee Swarm Simulator", 3)
AddInfoRow(InfoCard, "Status:", "Active / Ready", 4)

local CreatorsRow = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 26),
    BackgroundColor3 = Color3.fromRGB(32, 35, 45),
    LayoutOrder = 5,
    ZIndex = 4,
    Parent = InfoCard
}, {
    Create("UICorner", { CornerRadius = UDim.new(0, 7) })
})

local CreatorsStroke = Create("UIStroke", {
    Thickness = 1.2,
    Color = Color3.new(1, 1, 1),
    Parent = CreatorsRow
})
local CreatorsGrad = Create("UIGradient", {
    Color = ColorSequence.new(ThemeState.PrimaryColor, ThemeState.SecondaryColor),
    Parent = CreatorsStroke
})
table.insert(AccentStrokes, CreatorsStroke)
table.insert(AccentGradients, CreatorsGrad)

Create("TextLabel", {
    Size = UDim2.new(1, -16, 1, 0),
    Position = UDim2.new(0, 8, 0, 0),
    BackgroundTransparency = 1,
    Text = "creators: uze271 and quater",
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextColor3 = ThemeState.TextColor,
    TextXAlignment = Enum.TextXAlignment.Center,
    ZIndex = 5,
    Parent = CreatorsRow
})

local NotesCard = CreateCard(HomePage, "Quick Notes", 2)
Create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 36),
    BackgroundTransparency = 1,
    Text = "Welcome to Astra! Customize colors, two-tone gradients, or enable the festive New Year atmosphere in the Gui tab.",
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextWrapped = true,
    TextColor3 = ThemeState.SubTextColor,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 1,
    ZIndex = 4,
    Parent = NotesCard
})

-- FARM & PLAYER TABS
local FarmCard = CreateCard(FarmPage, "Auto Farm Controls", 1)
AddInfoRow(FarmCard, "Auto Dig:", "Ready", 1)
AddInfoRow(FarmCard, "Field Selection:", "Sunflower Field", 2)
AddInfoRow(FarmCard, "Auto Convert:", "At 100% Backpack", 3)

local MoveCard = CreateCard(PlayerPage, "Movement & Utilities", 1)
AddInfoRow(MoveCard, "WalkSpeed:", "Default (16)", 1)
AddInfoRow(MoveCard, "JumpPower:", "Default (50)", 2)
AddInfoRow(MoveCard, "Anti-AFK:", "Enabled", 3)

-- GUI TAB
local ApplyTheme

local ModeCard = CreateCard(GuiPage, "Theme Mode", 1)
local ModeRow = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 30),
    BackgroundTransparency = 1,
    LayoutOrder = 1,
    ZIndex = 4,
    Parent = ModeCard
}, {
    Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.SpaceBetween,
        Padding = UDim.new(0, 6)
    })
})

local ModeButtons = {}
local ModesList = {
    { Id = "Solid", Label = "1 Color (Solid)" },
    { Id = "Gradient", Label = "2 Colors (Gradient)" },
    { Id = "NewYear", Label = "New Year Theme" }
}

for _, m in ipairs(ModesList) do
    local mBtn = Create("TextButton", {
        Size = UDim2.new(0.32, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(34, 37, 48),
        Text = m.Label,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextColor3 = ThemeState.TextColor,
        ZIndex = 4,
        Parent = ModeRow
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 7) })
    })
    ModeButtons[m.Id] = mBtn
    mBtn.MouseButton1Click:Connect(function()
        ThemeState.Mode = m.Id
        ApplyTheme()
    end)
end

local PaletteCard = CreateCard(GuiPage, "Custom Colors (Color 1 & Color 2)", 2)
local SwatchRow = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 26),
    BackgroundTransparency = 1,
    LayoutOrder = 1,
    ZIndex = 4,
    Parent = PaletteCard
})

local Color1Preview = Create("Frame", {
    Size = UDim2.new(0.48, 0, 1, 0),
    BackgroundColor3 = ThemeState.PrimaryColor,
    ZIndex = 4,
    Parent = SwatchRow
}, {
    Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
    Create("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "Color 1 (Primary)",
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = Color3.new(1, 1, 1),
        ZIndex = 5
    })
})

local Color2Preview = Create("Frame", {
    Size = UDim2.new(0.48, 0, 1, 0),
    Position = UDim2.new(0.52, 0, 0, 0),
    BackgroundColor3 = ThemeState.SecondaryColor,
    ZIndex = 4,
    Parent = SwatchRow
}, {
    Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
    Create("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "Color 2 (Gradient)",
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = Color3.new(1, 1, 1),
        ZIndex = 5
    })
})

local PresetsGrid = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 64),
    BackgroundTransparency = 1,
    LayoutOrder = 2,
    ZIndex = 4,
    Parent = PaletteCard
}, {
    Create("UIGridLayout", {
        CellSize = UDim2.new(0.315, 0, 0, 28),
        CellPadding = UDim.new(0.025, 0, 0, 6)
    })
})

for _, preset in ipairs(ColorPresets) do
    local pBtn = Create("TextButton", {
        BackgroundColor3 = Color3.fromRGB(33, 36, 46),
        Text = preset.Name,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextColor3 = ThemeState.TextColor,
        ZIndex = 4,
        Parent = PresetsGrid
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
        Create("UIStroke", {
            Thickness = 1.5,
            Color = Color3.new(1, 1, 1)
        }, {
            Create("UIGradient", {
                Color = ColorSequence.new(preset.C1, preset.C2)
            })
        })
    })

    pBtn.MouseButton1Click:Connect(function()
        ThemeState.PrimaryColor = preset.C1
        ThemeState.SecondaryColor = preset.C2
        if ThemeState.Mode == "NewYear" then
            ThemeState.Mode = "Gradient"
        end
        ApplyTheme()
    end)
end

local SelectedTarget = 1
local TargetSwitchBtn = Create("TextButton", {
    Size = UDim2.new(1, 0, 0, 26),
    BackgroundColor3 = Color3.fromRGB(36, 40, 52),
    Text = "Editing: Color 1 (Click to switch to Color 2)",
    Font = Enum.Font.GothamSemibold,
    TextSize = 11,
    TextColor3 = ThemeState.TextColor,
    LayoutOrder = 3,
    ZIndex = 4,
    Parent = PaletteCard
}, {
    Create("UICorner", { CornerRadius = UDim.new(0, 6) })
})

local Sliders = {}
local function CreateRGBSlider(channelName, channelColor, order)
    local holder = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        LayoutOrder = order,
        ZIndex = 4,
        Parent = PaletteCard
    })

    local lbl = Create("TextLabel", {
        Size = UDim2.new(0, 52, 1, 0),
        BackgroundTransparency = 1,
        Text = channelName .. ": 255",
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = ThemeState.SubTextColor,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
        Parent = holder
    })

    local bar = Create("TextButton", {
        Size = UDim2.new(1, -58, 0, 10),
        Position = UDim2.new(0, 58, 0.5, -5),
        BackgroundColor3 = Color3.fromRGB(38, 41, 52),
        Text = "",
        AutoButtonColor = false,
        ZIndex = 4,
        Parent = holder
    }, {
        Create("UICorner", { CornerRadius = UDim.new(1, 0) })
    })

    local fill = Create("Frame", {
        Size = UDim2.new(0.5, 0, 1, 0),
        BackgroundColor3 = channelColor,
        ZIndex = 5,
        Parent = bar
    }, {
        Create("UICorner", { CornerRadius = UDim.new(1, 0) })
    })

    local sliding = false
    local function UpdateFromInput(input)
        local rel = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local val = math.floor(rel * 255 + 0.5)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        lbl.Text = channelName .. ": " .. tostring(val)

        local cur = (SelectedTarget == 1) and ThemeState.PrimaryColor or ThemeState.SecondaryColor
        local r, g, b = math.floor(cur.R * 255 + 0.5), math.floor(cur.G * 255 + 0.5), math.floor(cur.B * 255 + 0.5)
        if channelName == "R" then r = val
        elseif channelName == "G" then g = val
        elseif channelName == "B" then b = val end

        local newCol = Color3.fromRGB(r, g, b)
        if SelectedTarget == 1 then
            ThemeState.PrimaryColor = newCol
        else
            ThemeState.SecondaryColor = newCol
        end
        if ThemeState.Mode == "NewYear" then
            ThemeState.Mode = "Gradient"
        end
        ApplyTheme()
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            UpdateFromInput(input)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            UpdateFromInput(input)
        end
    end)

    Sliders[channelName] = { Label = lbl, Fill = fill }
end

CreateRGBSlider("R", Color3.fromRGB(235, 75, 85), 4)
CreateRGBSlider("G", Color3.fromRGB(75, 215, 125), 5)
CreateRGBSlider("B", Color3.fromRGB(75, 155, 245), 6)

local function SyncSlidersToTarget()
    local cur = (SelectedTarget == 1) and ThemeState.PrimaryColor or ThemeState.SecondaryColor
    local r, g, b = math.floor(cur.R * 255 + 0.5), math.floor(cur.G * 255 + 0.5), math.floor(cur.B * 255 + 0.5)
    Sliders.R.Fill.Size = UDim2.new(r / 255, 0, 1, 0)
    Sliders.R.Label.Text = "R: " .. r
    Sliders.G.Fill.Size = UDim2.new(g / 255, 0, 1, 0)
    Sliders.G.Label.Text = "G: " .. g
    Sliders.B.Fill.Size = UDim2.new(b / 255, 0, 1, 0)
    Sliders.B.Label.Text = "B: " .. b
end

TargetSwitchBtn.MouseButton1Click:Connect(function()
    SelectedTarget = (SelectedTarget == 1) and 2 or 1
    TargetSwitchBtn.Text = (SelectedTarget == 1)
        and "Editing: Color 1 (Click to switch to Color 2)"
        or  "Editing: Color 2 (Click to switch to Color 1)"
    SyncSlidersToTarget()
end)

local FestiveCard = CreateCard(GuiPage, "New Year Atmosphere", 3)
Create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 32),
    BackgroundTransparency = 1,
    Text = "Activates falling snow particles, festive red-gold-emerald holiday gradients, and a glowing top garland.",
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextWrapped = true,
    TextColor3 = ThemeState.SubTextColor,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 1,
    ZIndex = 4,
    Parent = FestiveCard
})

ApplyTheme = function()
    local seq
    if ThemeState.Mode == "Solid" then
        seq = ColorSequence.new(ThemeState.PrimaryColor, ThemeState.PrimaryColor)
        MainFrame.BackgroundColor3 = Color3.fromRGB(18, 19, 24)
        Header.BackgroundColor3 = Color3.fromRGB(25, 27, 34)
        SnowLayer.Visible = false
        TitleLabel.Text = "ASTRA <font color='rgb(160,170,190)'>| BSS v1</font>"
        ThemeBadge.Text = "Theme: Solid"
    elseif ThemeState.Mode == "Gradient" then
        seq = ColorSequence.new(ThemeState.PrimaryColor, ThemeState.SecondaryColor)
        MainFrame.BackgroundColor3 = Color3.fromRGB(18, 19, 24)
        Header.BackgroundColor3 = Color3.fromRGB(25, 27, 34)
        SnowLayer.Visible = false
        TitleLabel.Text = "ASTRA <font color='rgb(160,170,190)'>| BSS v1</font>"
        ThemeBadge.Text = "Theme: Gradient"
    elseif ThemeState.Mode == "NewYear" then
        seq = ColorSequence.new({
            ColorSequenceKeypoint.new(0.0, Color3.fromRGB(235, 55, 75)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 210, 80)),
            ColorSequenceKeypoint.new(1.0, Color3.fromRGB(45, 205, 130))
        })
        MainFrame.BackgroundColor3 = Color3.fromRGB(14, 20, 30)
        Header.BackgroundColor3 = Color3.fromRGB(20, 29, 44)
        SnowLayer.Visible = true
        TitleLabel.Text = "ASTRA <font color='rgb(130,220,255)'>| New Year v1</font>"
        ThemeBadge.Text = "Theme: New Year"
    end

    for _, grad in ipairs(AccentGradients) do
        grad.Color = seq
    end

    Color1Preview.BackgroundColor3 = ThemeState.PrimaryColor
    Color2Preview.BackgroundColor3 = (ThemeState.Mode == "Solid") and ThemeState.PrimaryColor or ThemeState.SecondaryColor

    for id, btn in pairs(ModeButtons) do
        if id == ThemeState.Mode then
            btn.BackgroundColor3 = Color3.fromRGB(52, 58, 76)
            btn.TextColor3 = Color3.new(1, 1, 1)
        else
            btn.BackgroundColor3 = Color3.fromRGB(32, 35, 45)
            btn.TextColor3 = ThemeState.SubTextColor
        end
    end

    SyncSlidersToTarget()
end

Tabs["Home"].Visible = true
TabButtons["Home"].Button.BackgroundTransparency = 0
TabButtons["Home"].Button.TextColor3 = ThemeState.TextColor
TabButtons["Home"].Indicator.Visible = true
ApplyTheme()

local LastTimerUpdate = 0
RunService.Heartbeat:Connect(function(dt)
    local now = os.clock()
    if now - LastTimerUpdate >= 0.5 then
        LastTimerUpdate = now
        SessionTimeVal.Text = FormatTime(now - SessionStart)
    end

    if SnowLayer.Visible then
        for _, flake in ipairs(Snowflakes) do
            local pos = flake.Obj.Position
            local newY = pos.Y.Scale + flake.Speed * dt
            local newX = pos.X.Scale + flake.Drift * dt
            if newY > 1.02 then
                newY = -0.04
                newX = math.random()
            end
            if newX > 1 then newX = 0 elseif newX < 0 then newX = 1 end
            flake.Obj.Position = UDim2.new(newX, 0, newY, 0)
        end
    end
end)
