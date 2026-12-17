--[[
    ███████████  █████                            █████                             █████   ███   █████
    ▒▒███▒▒▒▒▒███▒▒███                            ▒▒███                             ▒▒███   ▒███  ▒▒███
    ▒███    ▒███ ▒███████    ██████   ████████   ███████    ██████  █████████████   ▒███   ▒███   ▒███   ██████   ████████   ██████
    ▒██████████  ▒███▒▒███  ▒▒▒▒▒███ ▒▒███▒▒███ ▒▒▒███▒    ███▒▒███▒▒███▒▒███▒▒███  ▒███   ▒███   ▒███  ▒▒▒▒▒███ ▒▒███▒▒███ ███▒▒███
    ▒███▒▒▒▒▒▒   ▒███ ▒███   ███████  ▒███ ▒███   ▒███    ▒███ ▒███ ▒███ ▒███ ▒███  ▒▒███  █████  ███    ███████  ▒███ ▒▒▒ ▒███████
    ▒███         ▒███ ▒███  ███▒▒███  ▒███ ▒███   ▒███ ███▒███ ▒███ ▒███ ▒███ ▒███   ▒▒▒█████▒█████▒    ███▒▒███  ▒███     ▒███▒▒▒
    █████        ████ █████▒▒████████ ████ █████  ▒▒█████ ▒▒██████  █████▒███ █████    ▒▒███ ▒▒███     ▒▒████████ █████    ▒▒██████
    ▒▒▒▒▒        ▒▒▒▒ ▒▒▒▒▒  ▒▒▒▒▒▒▒▒ ▒▒▒▒ ▒▒▒▒▒    ▒▒▒▒▒   ▒▒▒▒▒▒  ▒▒▒▒▒ ▒▒▒ ▒▒▒▒▒      ▒▒▒   ▒▒▒       ▒▒▒▒▒▒▒▒ ▒▒▒▒▒      ▒▒▒▒▒▒

    -- Made by Nikoleto Scripts, if you encounter issues, open a ticket in the Discord server.
    GitHub: https://github.com/nikoladhima
    Discord: https://discord.gg/DsGCKtxxEN / @nikoleto._
]]

repeat task.wait() until game:IsLoaded()
local Shared = if getgenv then getgenv() else _G
if Shared.ns__PhantomWare__Loader then
    return
end
Shared.ns__PhantomWare__Loader = true

local Protected = setmetatable({clonerefFunction = cloneref or clone_ref or clonereference or clone_reference}, {__index = function(self, Object)
    local Success, Result = pcall(self.clonerefFunction, Object)
    return if Success and Result then Result else Object
end})

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local CoreGui = Protected[game:GetService("CoreGui")]
local LocalPlayer = Players.LocalPlayer

local Config = {
    Width = 700,
    Height = 434,
    Bar = 44,
    PageGap = 18,
    MobileBreakpoint = 620,
    TouchBreakpoint = 900,

    Card = Vector2.new(272, 276),
    SideScale = 0.82,
    SideOffset = 225,
    FocusedTop = 17,
    CaptionHeight = 47,
    FadeHeight = 40,
    HoverLift = 3,

    SwipeThreshold = 45,
    IntroDuration = 0.65,
    OutroDuration = 0.18,
}

local SideSize = Vector2.new(math.round(Config.Card.X * Config.SideScale), math.round(Config.Card.Y * Config.SideScale))
local SideTop = Config.FocusedTop + math.round((Config.Card.Y - SideSize.Y) * 0.5)

local Presets = {
    Desktop = {Arrow = Vector2.new(40, 38), ArrowInset = 14, Dot = 18, Close = 40, CloseIcon = 22, Discord = 28, Button = 40},
    Mobile = {Arrow = Vector2.new(42, 44), ArrowInset = 8, Dot = 24, Close = 44, CloseIcon = 24, Discord = 36, Button = 44},
}

local Fonts = {
    Regular = Font.fromName("Roboto", Enum.FontWeight.Regular),
    Medium = Font.fromName("Roboto", Enum.FontWeight.Medium),
    Bold = Font.fromName("Roboto", Enum.FontWeight.Bold),
}

local Colors = {
    Window = Color3.fromRGB(15, 15, 17),
    Bar = Color3.fromRGB(20, 20, 20),
    Panel = Color3.fromRGB(30, 30, 33),
    Border = Color3.fromRGB(65, 65, 70),
    BorderSoft = Color3.fromRGB(48, 48, 52),
    Accent = Color3.fromRGB(150, 150, 158),
    AccentLight = Color3.fromRGB(215, 215, 220),
    Text = Color3.fromRGB(236, 236, 238),
    Muted = Color3.fromRGB(150, 150, 155),
    MutedDark = Color3.fromRGB(110, 110, 116),
    Green = Color3.fromRGB(118, 211, 158),
    Changed = Color3.fromRGB(100, 162, 232),
    Removed = Color3.fromRGB(224, 108, 117),
    IconMuted = Color3.fromRGB(175, 175, 180),
    CloseHover = Color3.fromRGB(220, 220, 224),
    ButtonPress = Color3.fromRGB(31, 30, 36),
    DiscordHover = Color3.fromRGB(18, 18, 20),
}

local BaseColor = Color3.fromRGB(24, 24, 27)
local Assets = {
    ChevronLeft = "rbxassetid://116987302787332",
    ChevronRight = "rbxassetid://101123073939577",
    ComingSoon = "rbxassetid://76052622444695",
    Close = "rbxassetid://137780448766135",
    PhantomForces = "rbxassetid://92837251516355",
    SniperArena = "rbxassetid://114311452204857",
    KAT = "rbxassetid://73516617074107",
}

local GameData = {
    {
        Name = "Phantom Forces",
        DisplayName = "Phantom Forces [PC]",
        ShortName = "PF",
        ImageAsset = Assets.PhantomForces,
        Status = "[ Undetected ]",
        StatusColor = Colors.Green,
        Date = "12/6/2026",
        ChangelogNote = "Finally, an update after a month.",
        Changelog = {
            {"+", "No Weapon Weight [Option to Ignore ADS - Weapon Mods]"},
            {"+", "Tung Tung Sahur [Only visible in Third Person - Extras]"},
            {"!", "Now when you use any Client-Side Unlock, the page will automatically refresh"},
            {"!", "Improved Loader"},
            {"!", "Script Optimizations"},
            {"!", "Improved Grenade On Impact"},
            {"!", "Changed Default Speed Value to 21"},
            {"!", "Rewrote Unlock Attachments [Now uses Hooks instead of Fake Kills]"},
            {"!", "Rapid Fire is now called Fire Rate Changer and you can go lower than 1x"},
            {"!", "Fixed being able to Unlock Knives & Attachments multiple times [This caused hooking issues]"},
            {"!", "Fixed Tooltips not showing on some labels"},
            {"!", "Fixed Config saving/loading issues"}
        }
    },

    {
        Name = "Sniper Arena",
        ShortName = "SA",
        ImageAsset = Assets.SniperArena,
        ComingSoon = true,
        ComingSoonImage = Assets.ComingSoon,
        Status = "[ Undetected ]",
        StatusColor = Colors.Green,
        Date = "1/1/2026",
        ChangelogNote = "Unreleased.",
        Changelog = {
            --
        }
    },

    {
        Name = "Knife Ability Test",
        ShortName = "KAT",
        ImageAsset = Assets.KAT,
        Status = "[ Undetected ]",
        StatusColor = Colors.Green,
        Date = "12/16/2026",
        ChangelogNote = "Rewrite soon 👀",
        Changelog = {
            {"+", "Merged with PhantomWare."}
        }
    }
}

local function Create(ClassName, Properties, Parent)
    local Object = Protected[Instance.new(ClassName)]
    for Property, Value in Properties do
        Object[Property] = Value
    end
    Object.Parent = Parent
    return Object
end

local function Corner(Parent, Radius)
    return Create("UICorner", {CornerRadius = UDim.new(0, Radius)}, Parent)
end

local function Stroke(Parent, Color, Thickness, Transparency)
    return Create("UIStroke", {
        Color = Color, Thickness = Thickness or 1, Transparency = Transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, Parent)
end

local function Divider(Parent, Position)
    return Create("Frame", {
        Name = "Divider", Position = Position or UDim2.new(), Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Colors.BorderSoft, BorderSizePixel = 0, ZIndex = 2,
    }, Parent)
end

local function Square(Frame, AtBottom, Radius)
    return Create("Frame", {
        Name = "Square", Position = if AtBottom then UDim2.new(0, 0, 1, -Radius) else UDim2.new(),
        Size = UDim2.new(1, 0, 0, Radius), BackgroundColor3 = Frame.BackgroundColor3, BorderSizePixel = 0, ZIndex = 1,
    }, Frame)
end

local function Label(Properties, Parent)
    local Merged = {
        BackgroundTransparency = 1,
        FontFace = Fonts.Regular,
        TextColor3 = Colors.Text,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }

    for Property, Value in Properties do
        Merged[Property] = Value
    end

    return Create("TextLabel", Merged, Parent)
end

local function Tween(Object, Duration, Properties, Style, Direction)
    local Playing = TweenService:Create(
        Object,
        TweenInfo.new(Duration, Style or Enum.EasingStyle.Sine, Direction or Enum.EasingDirection.InOut),
        Properties
    )
    Playing:Play()
    return Playing
end

local function IsMouseOrTouch(Input)
    return Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch
end

local Unloading = false
local function Fx(Object, Property, Normal, Hover, Press)
    return {Object = Object, Property = Property, Normal = Normal, Hover = Hover, Press = Press}
end

local function BindHover(Button, Targets)
    local Hovered = false

    local function SetState(State)
        if not Unloading then
            for _,Target in Targets do
                Tween(Target.Object, 0.12, {[Target.Property] = Target[State] or Target.Hover})
            end
        end
    end

    Button.MouseEnter:Connect(function()
        Hovered = true
        SetState("Hover")
    end)

    Button.MouseLeave:Connect(function()
        Hovered = false
        SetState("Normal")
    end)

    Button.InputBegan:Connect(function(Input)
        if IsMouseOrTouch(Input) then
            SetState("Press")
        end
    end)

    Button.InputEnded:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
            SetState(if Hovered then "Hover" else "Normal")
        elseif Input.UserInputType == Enum.UserInputType.Touch then
            SetState("Normal")
        end
    end)
end

local function Artwork(Parent, Data, Size, Radius)
    Radius = Radius or 5

    local Image = Create("ImageLabel", {
        Name = Data.ShortName .. "Artwork", Size = Size, BackgroundColor3 = BaseColor, BorderSizePixel = 0,
        Image = Data.ImageAsset, ScaleType = Enum.ScaleType.Crop,
    }, Parent)
    Corner(Image, Radius)

    if Data.ComingSoon then
        Corner(Create("Frame", {
            Name = "ComingSoonShade", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.35, BorderSizePixel = 0, Active = false, ZIndex = 2,
        }, Image), Radius)
        Create("ImageLabel", {
            Name = "ComingSoonBadge", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(0.8, 0.8), BackgroundTransparency = 1, Image = Data.ComingSoonImage,
            ScaleType = Enum.ScaleType.Fit, ZIndex = 3,
        }, Image)
    end

    return Image
end

local ScreenGui = Create("ScreenGui", {
    Name = "ns__PhantomWare__Loader", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100,
}, CoreGui)

local Window = Create("Frame", {
    Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(Config.Width, Config.Height), BackgroundColor3 = Colors.Window, BorderSizePixel = 0,
    ClipsDescendants = true,
}, ScreenGui)
Corner(Window, 12)

Create("UIShadow", {
    Name = "WindowShadow", Mode = Enum.ApplyShadowMode.Shape, BlurRadius = UDim.new(0, 18),
    Color = Color3.new(0, 0, 0), Offset = UDim2.fromOffset(0, 6), Spread = UDim2.fromOffset(0, 6),
    Transparency = 0.45, Inset = false, ShowBehindParent = true, ZIndex = -1,
}, Window)
local WindowScale = Create("UIScale", {Scale = 1}, Window)

local Connections = {}
ScreenGui.Destroying:Connect(function()
    Shared.ns__PhantomWare__Loader, Unloading = nil, true
    for _,Connection in Connections do
        Connection:Disconnect()
    end
end)

local function Unload()
    if Unloading then
        return
    end
    Shared.ns__PhantomWare__Loader, Unloading = nil, true

    for _,Object in Window:QueryDescendants("GuiObject, UIStroke, UIShadow") do
        local Goal = {}

        if Object:IsA("GuiObject") then
            Goal.BackgroundTransparency = 1
        end

        if Object:IsA("TextLabel") or Object:IsA("TextButton") then
            Goal.TextTransparency = 1
        end

        if Object:IsA("ImageLabel") or Object:IsA("ImageButton") then
            Goal.ImageTransparency = 1
        end

        if Object:IsA("UIStroke") or Object:IsA("UIShadow") then
            Goal.Transparency = 1
        end

        if Object:IsA("ScrollingFrame") then
            Goal.ScrollBarImageTransparency = 1
        end

        if Object:IsA("GuiButton") then
            Object.Interactable = false
        end

        Tween(Object, Config.OutroDuration, Goal)
    end

    Tween(Window, Config.OutroDuration, {BackgroundTransparency = 1})
    task.delay(Config.OutroDuration + 0.05, function()
        ScreenGui:Destroy()
    end)
end

Create("Folder", {Name = "LoadedScript"}, ScreenGui).Destroying:Connect(Unload)
local Header = Create("Frame", {
    Name = "Header", Size = UDim2.new(1, 0, 0, Config.Bar), BackgroundColor3 = Colors.Bar, BorderSizePixel = 0,
    ZIndex = 5,
}, Window)

Corner(Header, 12)
Square(Header, true, 12)
Divider(Header, UDim2.new(0, 0, 1, -1))
Label({Text = "PhantomWare | Loader", TextSize = 16, FontFace = Fonts.Medium, Position = UDim2.fromOffset(20, 1), Size = UDim2.new(1, -66, 1, 0)}, Header)

local CloseButton = Create("TextButton", {
    Name = "CloseButton", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
    BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 7,
}, Header)

local CloseHover = Create("Frame", {
    Name = "CloseHoverBackground", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(32, 32), BackgroundColor3 = Color3.fromRGB(39, 39, 43), BackgroundTransparency = 1,
    BorderSizePixel = 0, Active = false, ZIndex = 7,
}, CloseButton)
Corner(CloseHover, 6)

local CloseIcon = Create("ImageLabel", {
    Name = "CloseIcon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    BackgroundTransparency = 1, Image = Assets.Close, ImageColor3 = Colors.Muted, ScaleType = Enum.ScaleType.Fit,
    ZIndex = 8,
}, CloseButton)

BindHover(CloseButton, {Fx(CloseHover, "BackgroundTransparency", 1, 0.2, 0), Fx(CloseIcon, "ImageColor3", Colors.Muted, Colors.CloseHover),})
CloseButton.Activated:Connect(Unload)

local PageContainer = Create("Frame", {
    Name = "PageContainer", Position = UDim2.fromOffset(0, Config.Bar), Size = UDim2.new(1, 0, 1, -Config.Bar * 2),
    BackgroundColor3 = Colors.Window, BorderSizePixel = 0, ClipsDescendants = true,
}, Window)

local GamesPage = Create("Frame", {
    Name = "GamesPage", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
}, PageContainer)

local DetailsPage = Create("Frame", {
    Name = "DetailsPage", Position = UDim2.new(1, Config.PageGap, 0, 0), Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1, Visible = false,
}, PageContainer)

local Selected = 1
local SideBias = 1
local DetailsOpen = false
local Sliding = false
local Mobile = false
local CardSize = Config.Card
local LastSwipe = 0
local Records = {}
local Select, OpenDetails

local function Slide(ToDetails, Duration)
    Sliding = true
    Tween(GamesPage, Duration, {Position = if ToDetails then UDim2.new(-1, -Config.PageGap, 0, 0) else UDim2.new()}).Completed:Once(function()
        Sliding = false
        if not ToDetails and not DetailsOpen then
            DetailsPage.Visible = false
        end
    end)
    Tween(DetailsPage, Duration, {Position = if ToDetails then UDim2.new() else UDim2.new(1, Config.PageGap, 0, 0)})
end

local Stage = Create("Frame", {Name = "CarouselStage", Size = UDim2.new(1, 0, 1, -34), BackgroundTransparency = 1, ClipsDescendants = true}, GamesPage)
local Dots = {}
local DotButtons = {}

local function UpdateLift(Index)
    local Record = Records[Index]
    if not Record then
        return
    end

    local Focused = Index == Selected
    local Hot = Focused and Record.Hovered and not DetailsOpen and not GameData[Index].ComingSoon
    local StrokeTransparency = if not Focused then 1 elseif Hot then 0.15 else 0.45

    Tween(Record.Body, 0.14, {Position = UDim2.fromOffset(0, if Hot then -Config.HoverLift else 0)}, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    Tween(Record.Stroke, 0.14, {Transparency = StrokeTransparency}, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
end

local function RefreshLifts()
    for Index, Record in Records do
        if DetailsOpen then
            Record.Hovered = false
        end
        UpdateLift(Index)
    end
end

local function UpdateCarousel()
    local Count = #GameData
    for Index, Record in Records do
        local Focused = Index == Selected
        local Relative = Index - Selected

        if Relative > Count * 0.5 then
            Relative -= Count
        elseif Relative < -Count * 0.5 then
            Relative += Count
        elseif Count % 2 == 0 and math.abs(Relative) == Count * 0.5 then
            Relative = SideBias * math.abs(Relative)
        end

        Record.Side = if Relative >= 0 then 1 else -1
        Record.Group.Visible = Focused or (not Mobile and math.abs(Relative) == 1)
        Record.Group.ZIndex = if Focused then 4 else 2

        Tween(Record.Group, 0.32, {
            Position = if Focused then UDim2.new(0.5, 0, 0, Config.FocusedTop) else UDim2.new(0.5, Relative * Config.SideOffset, 0, SideTop),
            Size = if Focused then UDim2.fromOffset(CardSize.X, CardSize.Y) else UDim2.fromOffset(SideSize.X, SideSize.Y),
        }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        Tween(Record.Dim, 0.32, {BackgroundTransparency = if Focused then 1 else 0.82}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        UpdateLift(Index)
    end

    for Index, Dot in Dots do
        local IsSelected = Index == Selected
        Tween(Dot, 0.2, {Size = UDim2.fromOffset(if IsSelected then 19 else 6, 6), BackgroundColor3 = if IsSelected then Colors.Accent else Colors.MutedDark})
    end
end

Select = function(Index, Direction)
    if Index ~= Selected and not Sliding and not DetailsOpen then
        SideBias = -(Direction or SideBias)
        Selected = Index
        UpdateCarousel()
    end
end

local function Step(Delta)
    Select((Selected - 1 + Delta) % #GameData + 1, Delta)
end

for Index, Data in ipairs(GameData) do
    local Group = Create("Frame", {
        Name = Data.ShortName .. "CardGroup", AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, Config.FocusedTop), Size = UDim2.fromOffset(Config.Card.X, Config.Card.Y),
        BackgroundTransparency = 1, ZIndex = 2,
    }, Stage)

    local Body = Create("Frame", {
        Name = "CardBody", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ClipsDescendants = true, ZIndex = 2,
    }, Group)
    Corner(Body, 9)

    local Outline = Stroke(Body, Colors.Border, 2, 1)
    Artwork(Body, Data, UDim2.new(1, 0, 1, -37), 7).ZIndex = 2

    local Fade = Create("Frame", {
        Name = "CaptionFade", Position = UDim2.new(0, 0, 1, -(Config.CaptionHeight - 1 + Config.FadeHeight)),
        Size = UDim2.new(1, 0, 0, Config.FadeHeight), BackgroundColor3 = Colors.Panel, BorderSizePixel = 0,
        Active = false, ZIndex = 3,
    }, Body)

    Create("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)}),
    }, Fade)

    local Caption = Create("Frame", {
        Name = "Caption", Position = UDim2.new(0, 0, 1, -Config.CaptionHeight),
        Size = UDim2.new(1, 0, 0, Config.CaptionHeight), BackgroundColor3 = Colors.Panel, BorderSizePixel = 0,
        ZIndex = 4,
    }, Body)

    Corner(Caption, 9)
    Square(Caption, false, 12).ZIndex = 4
    Label({Text = Data.DisplayName or Data.Name, TextSize = 15, FontFace = Fonts.Medium, Position = UDim2.fromOffset(15, 0), Size = UDim2.new(1, -30, 1, 0), ZIndex = 5}, Caption)

    local Dim = Create("Frame", {
        Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Colors.Window, BackgroundTransparency = 1,
        BorderSizePixel = 0, Active = false, ZIndex = 9,
    }, Body)
    Corner(Dim, 9)

    local ClickButton = Create("TextButton", {
        Name = "CardButton", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
        AutoButtonColor = false, ZIndex = 10,
    }, Group)

    local Record = {
        Group = Group,
        Body = Body,
        Dim = Dim,
        Stroke = Outline,
        Hovered = false,
        Side = 1
    }
    Records[Index] = Record

    ClickButton.MouseEnter:Connect(function()
        Record.Hovered = true
        UpdateLift(Index)
    end)

    ClickButton.MouseLeave:Connect(function()
        Record.Hovered = false
        UpdateLift(Index)
    end)

    ClickButton.Activated:Connect(function()
        if os.clock() - LastSwipe < 0.25 then
            return
        end

        if Selected == Index then
            OpenDetails(Index)
        else
            Select(Index, Record.Side)
        end
    end)
end

local Arrows = {}

for _,Direction in {-1, 1} do
    local Button = Create("TextButton", {
        Name = if Direction < 0 then "PreviousGame" else "NextGame",
        AnchorPoint = Vector2.new(if Direction < 0 then 0 else 1, 0.5), BackgroundColor3 = Color3.fromRGB(30, 30, 30),
        BackgroundTransparency = 0.22, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 8,
    }, Stage)

    Corner(Button, 8)
    BindHover(Button, {Fx(Button, "BackgroundTransparency", 0.22, 0.1), Fx(Create("ImageLabel", {
        Name = "Icon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1,
        Image = if Direction < 0 then Assets.ChevronLeft else Assets.ChevronRight, ImageColor3 = Colors.IconMuted,
        ScaleType = Enum.ScaleType.Fit, ZIndex = 9,
    }, Button), "ImageColor3", Colors.IconMuted, Colors.AccentLight)})

    Button.Activated:Connect(function()
        Step(Direction)
    end)

    table.insert(Arrows, {Button = Button, Direction = Direction})
end

local Pagination = Create("Frame", {
    Name = "Pagination", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -9),
    Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1,
}, GamesPage)

Create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
    VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Pagination)

for Index, Data in ipairs(GameData) do
    local DotButton = Create("TextButton", {
        Name = Data.ShortName .. "Dot", BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
        LayoutOrder = Index,
    }, Pagination)

    Dots[Index] = Create("Frame", {
        Name = "DotVisual", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Colors.MutedDark, BorderSizePixel = 0, Active = false,
    }, DotButton)

    Corner(Dots[Index], 4)
    DotButtons[Index] = DotButton

    DotButton.Activated:Connect(function()
        Select(Index, if Index > Selected then 1 else -1)
    end)
end

local Content = Create("ScrollingFrame", {
    Name = "DetailsContent", Position = UDim2.fromOffset(13, 12), Size = UDim2.new(1, -26, 1, -12),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
    ScrollingDirection = Enum.ScrollingDirection.Y, AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(), VerticalScrollBarInset = Enum.ScrollBarInset.None,
}, DetailsPage)

local Root = Create("Frame", {
    Name = "Root", Position = UDim2.fromOffset(1, 0), Size = UDim2.new(1, -2, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
}, Content)

local RootLayout = Create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, Root)
local Left = Create("Frame", {Name = "Left", BackgroundTransparency = 1, LayoutOrder = 1}, Root)

Create("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center,
    Padding = UDim.new(0, 12),
}, Left)
Create("UIPadding", {PaddingTop = UDim.new(0, 6)}, Left)

local DetailsArt = Artwork(Left, GameData[1], UDim2.fromOffset(218, 222))
DetailsArt.LayoutOrder = 1

local Buttons = Create("Frame", {
    Name = "Buttons", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
    LayoutOrder = 2,
}, Left)
Create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8)}, Buttons)

local Right = Create("Frame", {Name = "Right", BackgroundTransparency = 1, LayoutOrder = 2}, Root)
Create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6)}, Right)

local TitleRow = Create("Frame", {
    Name = "TitleRow", Size = UDim2.new(1, 0, 0, 35), BackgroundTransparency = 1, LayoutOrder = 1,
}, Right)

Create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5),
}, TitleRow)

local function TitleLabel(Order, TextSize, BottomPadding)
    local Text = Label({Size = UDim2.fromOffset(0, 35), AutomaticSize = Enum.AutomaticSize.X, TextSize = TextSize, FontFace = Fonts.Medium, TextYAlignment = Enum.TextYAlignment.Bottom, LayoutOrder = Order}, TitleRow)
    Create("UIPadding", {PaddingBottom = UDim.new(0, BottomPadding)}, Text)
    return Text
end

local DetailsName = TitleLabel(1, 18, 3)
local DetailsStatus = TitleLabel(2, 12, 4)
Divider(Right).LayoutOrder = 2

local Instruction = Label({TextColor3 = Colors.Muted, TextWrapped = true, LayoutOrder = 3,}, Right)
local ChangelogCard = Create("Frame", {
    Name = "ChangelogCard", BackgroundColor3 = Colors.Window, BorderSizePixel = 0, LayoutOrder = 4,
}, Right)

Corner(ChangelogCard, 8)
Stroke(ChangelogCard, Colors.BorderSoft)

Label({Text = "Changelog:", TextSize = 13, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -106, 0, 28)}, ChangelogCard)

local ChangelogDate = Label({AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 0), Size = UDim2.fromOffset(90, 28), TextSize = 13, TextColor3 = Colors.Muted, TextXAlignment = Enum.TextXAlignment.Right,}, ChangelogCard)
Divider(ChangelogCard, UDim2.fromOffset(0, 28))

local NoteFooter = Create("Frame", {
    Name = "NoteFooter", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0),
    Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1,
}, ChangelogCard)

Divider(NoteFooter)

local NoteText = Label({TextSize = 13, TextColor3 = Colors.Muted, Position = UDim2.fromOffset(8, 1), Size = UDim2.new(1, -16, 0, 28)}, NoteFooter)
local ChangelogList = Create("ScrollingFrame", {
    Name = "ChangelogList", Position = UDim2.fromOffset(8, 35), Size = UDim2.new(1, -16, 1, -72),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Colors.Border,
    ScrollingDirection = Enum.ScrollingDirection.Y, AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(), VerticalScrollBarInset = Enum.ScrollBarInset.None,
}, ChangelogCard)

Create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3)}, ChangelogList)

local ChangelogColors = {["+"] = Colors.Green, ["!"] = Colors.Changed, ["-"] = Colors.Removed}
local ChangelogRows = {}
local Faded = {}
local FadeToken = 0

local function Populate(Data, Index)
    DetailsName.Text = Data.DisplayName or Data.Name
    DetailsStatus.Text = Data.Status
    DetailsStatus.TextColor3 = Data.StatusColor
    Instruction.Text = "Make sure you are in " .. Data.Name .. " before loading the script."
    DetailsArt.Image = Data.ImageAsset
    DetailsArt.BackgroundColor3 = BaseColor
    ChangelogDate.Text = Data.Date
    NoteText.Text = "Note: " .. Data.ChangelogNote

    for _,Child in ChangelogList:QueryDescendants(">GuiObject") do
        Child:Destroy()
    end

    table.clear(ChangelogRows)
    ChangelogList.CanvasPosition = Vector2.zero

    local Transparency = if Faded[Index] then 0 else 1
    for Order, Entry in Data.Changelog do
        local Row = Create("Frame", {
            Name = "ChangelogRow", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, LayoutOrder = Order,
        }, ChangelogList)
        table.insert(ChangelogRows, {Label({Text = Entry[1], FontFace = Fonts.Bold, TextColor3 = ChangelogColors[Entry[1]] or Colors.Muted, Size = UDim2.fromOffset(
            18, 14
        ), TextTransparency = Transparency, TextYAlignment = Enum.TextYAlignment.Top}, Row), Label({
            Text = Entry[2], FontFace = Fonts.Medium, TextColor3 = Colors.Muted, TextTransparency = Transparency, TextWrapped = true, Position = UDim2.fromOffset(
                18, 0
            ), TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(
                1, -18, 0, 0
            ), AutomaticSize = Enum.AutomaticSize.Y,
        }, Row)})
    end
end
Populate(GameData[1], 1)

local function ActionButton(Name, Text, Order)
    local Button = Create("TextButton", {
        Name = Name, Size = UDim2.new(1, 0, 0, Presets.Desktop.Button), BackgroundColor3 = Colors.Panel,
        BackgroundTransparency = 1, BorderSizePixel = 0, Text = Text, TextSize = 13, FontFace = Fonts.Regular,
        TextColor3 = Colors.Muted, AutoButtonColor = false, LayoutOrder = Order,
    }, Buttons)

    Corner(Button, 7)
    local Border = Stroke(Button, Colors.BorderSoft)

    BindHover(Button, {
        Fx(Button, "BackgroundTransparency", 1, 0, 0),
        Fx(Button, "BackgroundColor3", Colors.Panel, Colors.Panel, Colors.ButtonPress),
        Fx(Button, "TextColor3", Colors.Muted, Colors.Text),
        Fx(Border, "Color", Colors.BorderSoft, Colors.Border),
    })

    return Button
end

local LoadButton = ActionButton("LoadButton", "Load", 1)
local BackButton = ActionButton("BackToGamesButton", "Back to Games", 2)
local Loading = false

OpenDetails = function(Index)
    if DetailsOpen or Sliding or GameData[Index].ComingSoon then
        return
    end

    Loading = false
    LoadButton.Text = "Load"
    LoadButton.TextTransparency = 0
    LoadButton.Interactable = true

    DetailsOpen = true
    Selected = Index

    RefreshLifts()
    Populate(GameData[Index], Index)
    Content.CanvasPosition = Vector2.zero

    FadeToken += 1
    if not Faded[Index] then
        local Token = FadeToken
        task.delay(0.05, function()
            for _,Row in ChangelogRows do
                if Token ~= FadeToken or Unloading then
                    return
                end
                Tween(Row[1], 0.1, {TextTransparency = 0}, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
                Tween(Row[2], 0.1, {TextTransparency = 0}, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
                task.wait(0.09)
            end

            task.wait(0.1)
            if Token == FadeToken and not Unloading then
                Faded[Index] = true
            end
        end)
    end

    DetailsPage.Visible = true
    Slide(true, 0.18)
end

BackButton.Activated:Connect(function()
    if DetailsOpen and not Sliding then
        DetailsOpen = false
        RefreshLifts()
        Slide(false, 0.24)
    end
end)

LoadButton.Activated:Connect(function()
    if Loading then
        return
    end

    Loading = true
    LoadButton.Interactable = false

    task.spawn(function()
        Tween(LoadButton, 0.1, {TextTransparency = 1}, Enum.EasingStyle.Sine, Enum.EasingDirection.Out).Completed:Wait()
        if Unloading then
            return
        end

        LoadButton.Text = "Loading..."
        Tween(LoadButton, 0.12, {TextTransparency = 0}, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
        loadstring(game:HttpGet("https://raw.githubusercontent.com/nikoladhima/PhantomWare/refs/heads/main/src/" .. string.gsub(GameData[Selected].Name, " ", "") .. "/Loader.luau"))()
    end)
end)

local Footer = Create("Frame", {
    Name = "Footer", Position = UDim2.new(0, 0, 1, -Config.Bar), Size = UDim2.new(1, 0, 0, Config.Bar),
    BackgroundColor3 = Colors.Bar, BorderSizePixel = 0, ZIndex = 5,
}, Window)

Corner(Footer, 12)
Square(Footer, false, 12)
Divider(Footer)

local Avatar = Create("ImageLabel", {
    Name = "LocalPlayerHeadshot", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 15, 0.5, 0),
    Size = UDim2.fromOffset(30, 30), BackgroundColor3 = Color3.fromRGB(40, 40, 44), BorderSizePixel = 0,
    ScaleType = Enum.ScaleType.Crop, ZIndex = 2,
}, Footer)

Corner(Avatar, 15)
Stroke(Avatar, Color3.fromRGB(82, 82, 88), 1, 0.2)

local Username = Label({Text = LocalPlayer.DisplayName, TextSize = 13, FontFace = Fonts.Medium, Position = UDim2.fromOffset(55, -2), Size = UDim2.new(1, -300, 1, 0), ZIndex = 2}, Footer)
local Discord = Create("TextButton", {
    Name = "DiscordInviteButton", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
    AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Colors.Panel, BackgroundTransparency = 0.86,
    BorderSizePixel = 0, Text = "discord.gg/DsGCKtxxEN", TextSize = 13, FontFace = Fonts.Medium,
    TextColor3 = Colors.Muted, AutoButtonColor = false, ZIndex = 2,
}, Footer)

Corner(Discord, 10)
Create("UIPadding", {PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7)}, Discord)
local DiscordStroke = Stroke(Discord, Colors.BorderSoft, 1, 0.5)

BindHover(Discord, {
    Fx(Discord, "BackgroundTransparency", 0.86, 0.15, 0.05),
    Fx(Discord, "BackgroundColor3", Colors.Panel, Colors.DiscordHover, Colors.ButtonPress),
    Fx(Discord, "TextColor3", Colors.Muted, Colors.Text),
    Fx(DiscordStroke, "Color", Colors.BorderSoft, Colors.Border, Colors.Border),
    Fx(DiscordStroke, "Transparency", 0.5, 0.15, 0.05),
})

Discord:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
    Username.Size = UDim2.new(1, -(Discord.AbsoluteSize.X + 80), 1, 0)
end)

local ActivePopup
Discord.Activated:Connect(function()
    local Message = if pcall(setclipboard or set_clipboard, Discord.Text) then "Copied." else "Failed to copy."
    if ActivePopup then
        ActivePopup:Destroy()
    end

    local Popup = Label({Name = "DiscordCopyPopup", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.XY, Position = UDim2.new(
        0.5, 0, 0.5, -8
    ), BackgroundColor3 = Colors.Panel, BackgroundTransparency = 1, Text = Message, TextSize = 12, TextTransparency = 1, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 200,}, Discord)

    Corner(Popup, 7)
    Create("UIPadding", {
        PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 4),
    }, Popup)

    local PopupStroke = Stroke(Popup, Colors.BorderSoft, 1, 1)
    local function Fade(Transparency)
        Tween(Popup, 0.1, {BackgroundTransparency = Transparency, TextTransparency = Transparency})
        Tween(PopupStroke, 0.1, {Transparency = Transparency})
    end

    ActivePopup = Popup
    Fade(0)

    task.delay(0.45, function()
        if ActivePopup ~= Popup then
            return
        end

        Fade(1)

        task.delay(0.1, function()
            if ActivePopup == Popup then
                ActivePopup = nil
            end
            Popup:Destroy()
        end)
    end)
end)

task.spawn(function()
    local Success, Thumbnail = pcall(function()
        return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)

    if Success and ScreenGui.Parent then
        Avatar.Image = Thumbnail
    end
end)

local SwipeStart
local SwipeType
local IntroDone

for _,Object in ipairs({Header, Footer}) do
    Object.InputBegan:Connect(function(Input)
        if not IsMouseOrTouch(Input) or not IntroDone or Unloading then
            return
        end

        local InputPosition, Start = Input.Position, Window.Position
        local InputOrigin = Vector2.new(InputPosition.X, InputPosition.Y)
        local InputChanged, InputChanged2

        InputChanged = UserInputService.InputChanged:Connect(function(Changed)
            local UserInputType = not Unloading and Changed.UserInputType
            if UserInputType and (UserInputType == Enum.UserInputType.MouseMovement or UserInputType == Enum.UserInputType.Touch) then
                local Screen, Half = ScreenGui.AbsoluteSize, Window.AbsoluteSize * 0.5
                local Delta = Vector2.new(Changed.Position.X, Changed.Position.Y) - InputOrigin
                Window.Position = UDim2.new(Start.X.Scale, math.clamp(Screen.X * Start.X.Scale + Start.X.Offset + Delta.X, Half.X, math.max(
                    Half.X, Screen.X - Half.X
                )) - Screen.X * Start.X.Scale, Start.Y.Scale, math.clamp(Screen.Y * Start.Y.Scale + Start.Y.Offset + Delta.Y, Half.Y, math.max(
                    Half.Y, Screen.Y - Half.Y
                )) - Screen.Y * Start.Y.Scale)
            end
        end)

        InputChanged2 = Input.Changed:Connect(function()
            if Input.UserInputState == Enum.UserInputState.End then
                InputChanged:Disconnect()
                InputChanged2:Disconnect()
            end
        end)
    end)
end

table.insert(Connections, UserInputService.InputBegan:Connect(function(Input)
    if IsMouseOrTouch(Input) and IntroDone and not Unloading and not DetailsOpen and not Sliding then
        local Position = Vector2.new(Input.Position.X, Input.Position.Y)
        local GuiPosition, GuiSize = Stage.AbsolutePosition, Stage.AbsoluteSize
        if Position.X >= GuiPosition.X and Position.X <= GuiPosition.X + GuiSize.X and Position.Y >= GuiPosition.Y and Position.Y <= GuiPosition.Y + GuiSize.Y then
            SwipeStart, SwipeType = Position, Input.UserInputType
        end
    end
end))

table.insert(Connections, UserInputService.InputEnded:Connect(function(Input)
    if SwipeStart and Input.UserInputType == SwipeType then
        local Delta = Vector2.new(Input.Position.X, Input.Position.Y) - SwipeStart
        SwipeStart = nil
        if math.abs(Delta.X) >= Config.SwipeThreshold and math.abs(Delta.X) > math.abs(Delta.Y) * 1.5 then
            LastSwipe = os.clock()
            Step(if Delta.X < 0 then 1 else -1)
        end
    end
end))

local function UpdateLayout()
    local Screen = ScreenGui.AbsoluteSize

    Mobile = Screen.X < Config.MobileBreakpoint or (UserInputService.TouchEnabled and Screen.X < Config.TouchBreakpoint)
    local Preset = if Mobile then Presets.Mobile else Presets.Desktop

    if Mobile then
        Window.Size = UDim2.fromOffset(math.max(1, math.min(Config.Width, Screen.X - 20)), math.max(1, math.min(760, Screen.Y - 20)))
        WindowScale.Scale = 1
    else
        Window.Size = UDim2.fromOffset(Config.Width, Config.Height)
        WindowScale.Scale = math.clamp(math.min((Screen.X - 30) / Config.Width, (Screen.Y - 30) / Config.Height, 1), 0.35, 1)
    end

    local WindowWidth, WindowHeight = Window.Size.X.Offset, Window.Size.Y.Offset

    if Mobile then
        local CardHeight = math.max(120, math.min(Config.Card.Y, WindowHeight - Config.Bar * 2 - 34 - 48))
        CardSize = Vector2.new(math.max(120, math.min(Config.Card.X, WindowWidth - 72, CardHeight * Config.Card.X / Config.Card.Y)), CardHeight)
    else
        CardSize = Config.Card
    end

    for _,Arrow in Arrows do
        Arrow.Button.Position = UDim2.new(if Arrow.Direction < 0 then 0 else 1, -Arrow.Direction * Preset.ArrowInset, 0.47, 0)
        Arrow.Button.Size = UDim2.fromOffset(Preset.Arrow.X, Preset.Arrow.Y)
    end

    for _,DotButton in DotButtons do
        DotButton.Size = UDim2.fromOffset(Preset.Dot, Preset.Dot)
    end

    CloseButton.Size = UDim2.fromOffset(Preset.Close, Preset.Close)
    CloseIcon.Size = UDim2.fromOffset(Preset.CloseIcon, Preset.CloseIcon)
    Discord.Size = UDim2.new(0, 0, 0, Preset.Discord)

    local ArtWidth = math.min(260, WindowWidth - 28)
    local ArtHeight = math.max(96, math.min(188, ArtWidth * 0.84, (WindowHeight - Config.Bar * 2 - 24) * 0.3))
    local Auto = if Mobile then Enum.AutomaticSize.Y else Enum.AutomaticSize.None
    Content.ClipsDescendants = Mobile

    RootLayout.FillDirection = if Mobile then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal
    RootLayout.Padding = UDim.new(0, if Mobile then 8 else 12)

    Left.AutomaticSize = Auto
    Left.Size = if Mobile then UDim2.new(1, 0, 0, 0) else UDim2.fromOffset(218, 328)
    Right.AutomaticSize = Auto
    Right.Size = if Mobile then UDim2.new(1, 0, 0, 0) else UDim2.new(1, -230, 0, 328)

    Buttons.Parent = if Mobile then Root else Left
    Buttons.LayoutOrder = if Mobile then 3 else 2

    DetailsArt.Size = if Mobile then UDim2.fromOffset(ArtWidth, ArtHeight) else UDim2.fromOffset(218, 222)
    Instruction.Size = UDim2.new(1, 0, 0, if Mobile then 38 else 20)
    ChangelogCard.Size = UDim2.new(1, 0, 0, if Mobile then math.max(120, WindowHeight - ArtHeight - 310) else 254)
    LoadButton.Size = UDim2.new(1, 0, 0, Preset.Button)
    BackButton.Size = UDim2.new(1, 0, 0, Preset.Button)

    UpdateCarousel()
end

ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateLayout)
UpdateLayout()

local IntroCover = Create("Frame", {
    Name = "IntroCover", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Colors.Window, BorderSizePixel = 0,
    Active = false, ZIndex = 100,
}, Window)

Corner(IntroCover, 12)
Tween(IntroCover, Config.IntroDuration * 0.85, {BackgroundTransparency = 1}, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

task.delay(Config.IntroDuration, function()
    IntroDone = true
    IntroCover:Destroy()
end)
