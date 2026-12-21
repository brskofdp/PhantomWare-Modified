--[[
    This is a modified version of Linoria Library, credits to them.
]]

local Protected = setmetatable({clonerefFunction = cloneref or clone_ref or clonereference or clone_reference}, {__index = function(self, Object)
    local Success, Result = pcall(self.clonerefFunction, Object)
    return if Success and Result then Result else Object
end})

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local CoreGui = Protected[game:GetService("CoreGui")]
local Players = game:GetService("Players")
local DataPing = game:GetService("Stats"):WaitForChild("Network", 9e9):WaitForChild("ServerStatsItem", 9e9):WaitForChild("Data Ping", 9e9)

local PreRender = RunService.PreRender
local Heartbeat = RunService.Heartbeat

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

local ScreenGui = Protected[Instance.new("ScreenGui")]
ScreenGui.Name = "PhantomWare"
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
ScreenGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
ScreenGui.Enabled = false
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 999
ScreenGui.Parent = CoreGui

local TouchTapSlop = 16
local PointerPosition = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()

local function IsPressInput(Input)
    return Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch
end

local function GetViewportSize()
    local Viewport = ScreenGui.AbsoluteSize
    if Viewport.X <= 0 or Viewport.Y <= 0 then
        Viewport = Camera.ViewportSize
    end
    return Viewport
end

local function IsPointInside(Instance, Position)
    local AbsolutePosition, AbsoluteSize = Instance.AbsolutePosition, Instance.AbsoluteSize
    return Position.X >= AbsolutePosition.X and Position.X <= AbsolutePosition.X + AbsoluteSize.X and Position.Y >= AbsolutePosition.Y and Position.Y <= AbsolutePosition.Y + AbsoluteSize.Y
end

-- Mouse activates on press; touch taps activate on release so swipes scroll instead of pressing.
local function OnClick(Instance, Callback)
    Instance.Active = true
    Instance.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
            Callback(Input)
        elseif Input.UserInputType == Enum.UserInputType.Touch then
            local StartPosition = Input.Position
            local Ended
            Ended = UserInputService.InputEnded:Connect(function(Next)
                if Next ~= Input then
                    return
                end
                Ended:Disconnect()
                local Delta = Next.Position - StartPosition
                if math.abs(Delta.X) <= TouchTapSlop and math.abs(Delta.Y) <= TouchTapSlop and IsPointInside(Instance, Next.Position) then
                    Callback(Next)
                end
            end)
        end
    end)
end

UserInputService.InputBegan:Connect(function(Input)
    if IsPressInput(Input) then
        PointerPosition = Input.Position
    end
end)

UserInputService.InputChanged:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
        PointerPosition = Input.Position
    end
end)

local Toggles = {}
local Options = {}

local Library = {
    Toggled = true,
    OptimizedDragging = false,

    Toggles = Toggles,
    Options = Options,

    FontColor = Color3.fromRGB(255, 255, 255),
    MainColor = Color3.fromRGB(28, 28, 28),
    BackgroundColor = Color3.fromRGB(20, 20, 20),
    AccentColor = Color3.fromRGB(127, 0, 255),
    OutlineColor = Color3.fromRGB(50, 50, 50),
    RiskColor = Color3.fromRGB(255, 50, 50),

    Black = Color3.new(0, 0, 0),
    Font = Enum.Font.Code,

    OpenedFrames = {},
    DependencyBoxes = {},

    ScreenGui = ScreenGui
}

UserInputService.InputEnded:Connect(function(Input)
    if Library.ToggleInput == Input then
        Library.ToggleInput = nil
    end
end)

local UITweenInfo = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local ToggleTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local UIPropertyTweens = setmetatable({}, {__mode = 'k'})

local function TweenGUIProperty(Instance, Property, Target, TweenInfoOverride)
    local PropertyTweens = UIPropertyTweens[Instance]
    if not PropertyTweens then
        PropertyTweens = {}
        UIPropertyTweens[Instance] = PropertyTweens
    end

    local CurrentTween = PropertyTweens[Property]
    if CurrentTween and CurrentTween.Target == Target then
        return
    end

    if CurrentTween then
        CurrentTween.Tween:Cancel()
    end

    if Instance[Property] == Target then
        PropertyTweens[Property] = nil
        return
    end

    local Tween = TweenService:Create(Instance, TweenInfoOverride or UITweenInfo, {[Property] = Target})
    local TweenState = {Tween = Tween, Target = Target}
    PropertyTweens[Property] = TweenState
    Tween.Completed:Connect(function()
        if PropertyTweens[Property] == TweenState then
            PropertyTweens[Property] = nil
        end
    end)
    Tween:Play()
end

function Library:SafeCallback(Function, ...)
    if Function then
        return Function(...)
    end
end

function Library:Create(Class, Properties)
    local _Instance = Class
    if type(Class) == "string" then
        _Instance = Protected[Instance.new(Class)]
    end
    for Property, Value in next, Properties do
        _Instance[Property] = Value
    end
    return _Instance
end

function Library:CreateLocalTextPopup(Title, Placeholder, Action, MultiLine, Callback)
    local Popup = {}
    local Frame = self:Create("Frame", {
        Active = true,
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = self.BackgroundColor,
        BorderColor3 = self.OutlineColor,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = MultiLine and UDim2.fromOffset(560, 360) or UDim2.fromOffset(320, 112),
        Visible = false,
        ZIndex = 12000,
        Parent = ScreenGui
    })

    self:Create("Frame", {
        BackgroundColor3 = self.AccentColor,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 2),
        ZIndex = 12001,
        Parent = Frame
    })

    Popup.Title = self:CreateLabel({
        Position = UDim2.fromOffset(10, 7),
        Size = UDim2.new(1, -20, 0, MultiLine and 40 or 20),
        TextWrapped = MultiLine,
        Text = Title,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 12002,
        Parent = Frame
    })

    local InputParent = Frame
    if MultiLine then
        InputParent = self:Create("ScrollingFrame", {
            Active = true,
            BackgroundColor3 = self.MainColor,
            BorderColor3 = self.OutlineColor,
            Position = UDim2.fromOffset(10, 55),
            Size = UDim2.new(1, -20, 1, -97),
            CanvasSize = UDim2.fromOffset(0, 0),
            ClipsDescendants = true,
            ScrollBarThickness = 4,
            ZIndex = 12002,
            Parent = Frame
        })
    end

    Popup.Input = self:Create("TextBox", {
        BackgroundColor3 = self.MainColor,
        BackgroundTransparency = MultiLine and 1 or 0,
        BorderColor3 = self.OutlineColor,
        BorderSizePixel = MultiLine and 0 or 1,
        Position = MultiLine and UDim2.fromOffset(4, 4) or UDim2.fromOffset(10, 35),
        Size = MultiLine and UDim2.new(1, -14, 1, -8) or UDim2.new(1, -20, 0, 26),
        ClearTextOnFocus = false,
        MultiLine = MultiLine,
        TextWrapped = MultiLine,
        PlaceholderText = Placeholder,
        Text = "",
        TextColor3 = self.FontColor,
        TextSize = 13,
        Font = self.Font,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = MultiLine and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
        ZIndex = 12003,
        Parent = InputParent
    })

    if MultiLine then
        local function ResizeInput()
            local Height = TextService:GetTextSize(Popup.Input.Text, 13, Popup.Input.Font, Vector2.new(math.max(1, InputParent.AbsoluteSize.X - 14), math.huge)).Y + 8
            Popup.Input.Size = UDim2.new(1, -14, 0, math.max(26, InputParent.AbsoluteSize.Y - 8, Height))
            InputParent.CanvasSize = UDim2.fromOffset(0, Height + 8)
        end
        Popup.Input:GetPropertyChangedSignal("Text"):Connect(ResizeInput)
        InputParent:GetPropertyChangedSignal("AbsoluteSize"):Connect(ResizeInput)
    end

    function Popup:Hide()
        self.Input:ReleaseFocus()
        Frame.Visible = false
        Library.OpenedFrames[Frame] = nil
    end

    function Popup:Show(Text)
        local Focused = UserInputService:GetFocusedTextBox()
        if Focused then
            Focused:ReleaseFocus()
        end
        local Viewport = GetViewportSize()
        Frame.Size = UDim2.fromOffset(
            math.min(MultiLine and 560 or 320, math.max(200, Viewport.X - 16)),
            math.min(MultiLine and 360 or 112, math.max(80, Viewport.Y - 16))
        )
        self.Input.Text = Text or ""
        Frame.Visible = true
        Library.OpenedFrames[Frame] = Frame
        self.Input:CaptureFocus()
    end

    local function Submit()
        if Callback(Popup.Input.Text) then
            Popup:Hide()
        end
    end

    local Buttons = {Action}
    if MultiLine and setclipboard then
        Buttons[#Buttons + 1] = "Copy"
    end
    Buttons[#Buttons + 1] = "Cancel"

    for Index, Text in ipairs(Buttons) do
        local Button = self:Create("TextButton", {
            Active = true,
            AutoButtonColor = false,
            BackgroundColor3 = self.MainColor,
            BorderColor3 = self.OutlineColor,
            Position = Index == #Buttons and UDim2.new(1, -88, 1, -32) or UDim2.new(0, 10 + (Index - 1) * 84, 1, -32),
            Size = UDim2.fromOffset(78, 22),
            Text = Text,
            TextColor3 = self.FontColor,
            TextSize = 13,
            Font = self.Font,
            ZIndex = 12003,
            Parent = Frame
        })
        self:OnHighlight(Button, Button, {BorderColor3 = "AccentColor"}, {BorderColor3 = "OutlineColor"})
        Button.Activated:Connect(function()
            if not Library:MouseIsOverOpenedFrame(Button, Frame) then
                if Index == 1 then
                    Submit()
                elseif Text == "Copy" then
                    setclipboard(Popup.Input.Text)
                else
                    Popup:Hide()
                end
            end
        end)
    end

    if not MultiLine then
        Popup.Input.FocusLost:Connect(function(EnterPressed)
            if EnterPressed then
                Submit()
            end
        end)
    end

    return Popup
end

function Library:ApplyTextStroke(Inst)
    Inst.TextStrokeTransparency = 1
    Library:Create("UIStroke", {
        Color = Color3.new(0, 0, 0),
        Thickness = 1,
        LineJoinMode = Enum.LineJoinMode.Miter,
        Parent = Inst,
    })
end

function Library:CreateLabel(Properties)
    local _Instance = Library:Create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Library.Font,
        TextColor3 = Library.FontColor,
        TextSize = 16,
        TextStrokeTransparency = 0,
    })

    Library:ApplyTextStroke(_Instance)

    return Library:Create(_Instance, Properties)
end

function Library:MakeDraggable(Instance, Cutoff)
    Instance.Active = true
    Instance.InputBegan:Connect(function(Input)
        if not IsPressInput(Input) or Library:MouseIsOverOpenedFrame(Instance, nil, Input.Position) then
            return
        end

        local ObjPos = Vector2.new(
            Input.Position.X - Instance.AbsolutePosition.X,
            Input.Position.Y - Instance.AbsolutePosition.Y
        )

        if ObjPos.Y > (Cutoff or 40) then
            return
        end

        local Outline
        if Library.OptimizedDragging then
            Outline = Library:Create("Frame", {
                BackgroundTransparency = 1, BorderSizePixel = 0,
                Position = UDim2.fromOffset(Instance.AbsolutePosition.X, Instance.AbsolutePosition.Y),
                Size = UDim2.fromOffset(Instance.AbsoluteSize.X, Instance.AbsoluteSize.Y),
                ZIndex = 20000, Parent = ScreenGui
            })
            Library:Create("UIStroke", {Color = Library.FontColor, Thickness = 1, Parent = Outline})
        end

        local Anchor = Instance.AnchorPoint
        local Size = Instance.AbsoluteSize
        local CurrentPosition = Input.Position
        local function SetPosition()
            local X = CurrentPosition.X - ObjPos.X
            local Y = CurrentPosition.Y - ObjPos.Y
            if Outline then
                Outline.Position = UDim2.fromOffset(X, Y)
            else
                Instance.Position = UDim2.fromOffset(X + Size.X * Anchor.X, Y + Size.Y * Anchor.Y)
            end
        end

        SetPosition()

        local IsTouch = Input.UserInputType == Enum.UserInputType.Touch
        local Moved, Ended
        Moved = UserInputService.InputChanged:Connect(function(Next)
            if (IsTouch and Next ~= Input) or (not IsTouch and Next.UserInputType ~= Enum.UserInputType.MouseMovement) then
                return
            end
            CurrentPosition = Next.Position
            SetPosition()
        end)
        Ended = UserInputService.InputEnded:Connect(function(Next)
            if (IsTouch and Next ~= Input) or (not IsTouch and Next.UserInputType ~= Enum.UserInputType.MouseButton1) then
                return
            end
            Moved:Disconnect()
            Ended:Disconnect()
            if Outline then
                Outline:Destroy()
                Instance.Position = UDim2.fromOffset(
                    CurrentPosition.X - ObjPos.X + Size.X * Anchor.X,
                    CurrentPosition.Y - ObjPos.Y + Size.Y * Anchor.Y
                )
            end
        end)
    end)
end

local ActiveTooltip

function Library:AddToolTip(InfoStr, HoverInstance)
    local X, Y = Library:GetTextBounds(InfoStr, Library.Font, 14)
    local Tooltip = Library:Create("Frame", {
        BackgroundColor3 = Library.MainColor,
        BorderColor3 = Library.OutlineColor,
        Size = UDim2.fromOffset(X + 5, Y + 4),
        ZIndex = 100,
        Parent = Library.ScreenGui,
        Visible = false
    })

    Library:CreateLabel({
        Position = UDim2.fromOffset(3, 1),
        Size = UDim2.fromOffset(X, Y),
        TextSize = 14,
        Text = InfoStr,
        TextColor3 = Library.FontColor,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = Tooltip.ZIndex + 1,
        Parent = Tooltip
    })

    local IsHovering = false
    local TouchToken = 0

    local function GetTooltipPosition(Pointer)
        local Viewport = GetViewportSize()
        return UDim2.fromOffset(
            math.clamp(Pointer.X + 15, 4, math.max(4, Viewport.X - X - 9)),
            math.clamp(Pointer.Y + 12, 4, math.max(4, Viewport.Y - Y - 8))
        )
    end

    local function ShowTooltip()
        if ActiveTooltip and ActiveTooltip ~= Tooltip then
            ActiveTooltip.Visible = false
        end
        ActiveTooltip = Tooltip
        Tooltip.Visible = true
    end

    HoverInstance.MouseEnter:Connect(function()
        if Library:MouseIsOverOpenedFrame(HoverInstance) then
            return
        end

        IsHovering = true
        Tooltip.Position = GetTooltipPosition(PointerPosition)
        ShowTooltip()

        while IsHovering do
            Heartbeat:Wait()
            Tooltip.Position = GetTooltipPosition(PointerPosition)
        end
    end)

    HoverInstance.MouseLeave:Connect(function()
        IsHovering = false
        Tooltip.Visible = false
    end)

    UserInputService.InputBegan:Connect(function(Input)
        if Input.UserInputType ~= Enum.UserInputType.Touch or not Library.Toggled or not IsPointInside(HoverInstance, Input.Position) or not Library:IsInputActive(HoverInstance) or Library:MouseIsOverOpenedFrame(HoverInstance, nil, Input.Position) then
            return
        end

        TouchToken += 1
        local Token = TouchToken
        Tooltip.Position = GetTooltipPosition(Input.Position)
        ShowTooltip()
        task.delay(2.5, function()
            if Token == TouchToken then
                Tooltip.Visible = false
            end
        end)
    end)
end

function Library:OnHighlight(HighlightInstance, Instance, Properties, PropertiesDefault)
    HighlightInstance.MouseEnter:Connect(function()
        local Blockers = Library.HoverBlockers and Library.HoverBlockers[HighlightInstance]
        if Blockers then
            for _,Blocker in next, Blockers do
                if Blocker.Visible and Library:IsMouseOverFrame(Blocker) then
                    return
                end
            end
        end

        for Property, ColorIdx in next, Properties do
            local Value = Library[ColorIdx] or ColorIdx
            if typeof(Value) == "Color3" then
                TweenGUIProperty(Instance, Property, Value)
            else
                Instance[Property] = Value
            end
        end
    end)

    HighlightInstance.MouseLeave:Connect(function()
        for Property, ColorIdx in next, PropertiesDefault do
            local Value = Library[ColorIdx] or ColorIdx
            if typeof(Value) == "Color3" then
                TweenGUIProperty(Instance, Property, Value)
            else
                Instance[Property] = Value
            end
        end
    end)
end

function Library:IsInputActive(Target)
    local Current = Target
    while Current and Current ~= ScreenGui do
        if Current:IsA("GuiObject") and not Current.Visible then
            return
        end
        Current = Current.Parent
    end
    return true
end

function Library:ClosePopups(Parent)
    for Frame, Anchor in next, self.OpenedFrames do
        if Anchor == Parent or Anchor:IsDescendantOf(Parent) then
            self.OpenedFrames[Frame] = nil
            Frame.Visible = false
            self:ClosePopups(Frame)
        end
    end

    local HasMenu = false
    for Frame in next, self.OpenedFrames do
        if Frame.Name == 'ConfigMenu' then
            HasMenu = true
            break
        end
    end

    self.ConfigOverlay.Visible = HasMenu
end

function Library:IsMouseOverFrame(Frame, Position)
    return IsPointInside(Frame, Position or PointerPosition)
end

function Library:MouseIsOverOpenedFrame(Target, InputRoot, InputPosition)
    if Target and not Library:IsInputActive(Target) then
        return true
    end

    local Position = InputPosition or PointerPosition
    local Topmost
    if Target then
        local Success, GuiObjects = pcall(function()
            return PlayerGui:GetGuiObjectsAtPosition(Position.X, Position.Y)
        end)

        if Success then
            for _,Object in ipairs(GuiObjects) do
                if Object:IsDescendantOf(ScreenGui) and Library:IsInputActive(Object) and (not Topmost or Object.ZIndex > Topmost.ZIndex) then
                    Topmost = Object
                end
            end
        end

        local Root = InputRoot or Target
        if Topmost and Topmost ~= Root and not Topmost:IsDescendantOf(Root) and not Root:IsDescendantOf(Topmost) then
            return true
        end
    end

    for Frame in next, Library.OpenedFrames do
        if Library:IsMouseOverFrame(Frame, Position) and not (Target and (Target == Frame or Target:IsDescendantOf(Frame))) then
            local TargetHasTopmost = Target and Topmost and (Topmost == Target or Topmost:IsDescendantOf(Target) or Target:IsDescendantOf(Topmost))
            if not TargetHasTopmost then
                return true
            end
        end
    end
end

function Library:AddHoverBlocker(Toggle, Blocker)
    Library.HoverBlockers = Library.HoverBlockers or setmetatable({}, {__mode = 'k'})
    local Region = Toggle.HoverRegion
    if not Region then
        return
    end

    local List = Library.HoverBlockers[Region]
    if not List then
        List = {}
        Library.HoverBlockers[Region] = List
        Region.MouseMoved:Connect(function()
            Library:RefreshToggleHover(Toggle)
        end)
    end
    List[#List + 1] = Blocker
end

function Library:RefreshToggleHover(Toggle)
    local Outer = Toggle.HoverOuter
    if not Outer then
        return
    end

    local Blocked, Blockers = false, Library.HoverBlockers and Library.HoverBlockers[Toggle.HoverRegion]
    if Blockers then
        for _,Blocker in next, Blockers do
            if Blocker.Visible and Library:IsMouseOverFrame(Blocker) then
                Blocked = true
                break
            end
        end
    end

    TweenGUIProperty(Outer, "BorderColor3", Blocked and Color3.new(0, 0, 0) or Library.AccentColor)
end

function Library:UpdateDependencyBoxes()
    for _,Dependencybox in next, Library.DependencyBoxes do
        Dependencybox:Update()
    end
end

function Library:MapValue(Value, MinA, MaxA, MinB, MaxB)
    return (1 - ((Value - MinA) / (MaxA - MinA))) * MinB + ((Value - MinA) / (MaxA - MinA)) * MaxB
end

function Library:GetTextBounds(Text, Font, Size, Resolution)
    local Bounds = TextService:GetTextSize(Text, Size, Font, Resolution or Vector2.new(1920, 1080))
    return Bounds.X, Bounds.Y
end

function Library:GetDarkerColor(Color)
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, S, V / 1.5)
end
Library.AccentColorDark = Library:GetDarkerColor(Library.AccentColor)

local BaseAddons = {}

do
    local Funcs = {}

    local function IsOutsidePopup(Position, Size, Pointer)
        Pointer = Pointer or PointerPosition
        return Pointer.X < Position.X or Pointer.X > Position.X + Size.X or Pointer.Y < Position.Y - 21 or Pointer.Y > Position.Y + Size.Y
    end


    function Funcs:AddColorPicker(Index, Info)
        local ToggleLabel = self.TextLabel

        assert(Info.Default, 'AddColorPicker: Missing default value.')

        local function ClampTransparency(Value)
            return type(Value) == "number" and math.clamp(Value, 0, 1) or 0
        end

        local ColorPicker = {
            Value = Info.Default,
            Transparency = ClampTransparency(Info.Transparency),
            Type = 'ColorPicker',
            Callback = Info.Callback or function(Color) end,
        }

        function ColorPicker:SetHSVFromRGB(Color)
            local H, S, V = Color:ToHSV()

            ColorPicker.Hue = H
            ColorPicker.Saturation = S
            ColorPicker.Vib = V
        end

        ColorPicker:SetHSVFromRGB(ColorPicker.Value)

        local DisplayFrame = Library:Create("TextButton", {
            Active = true,
            AutoButtonColor = false,
            BackgroundColor3 = ColorPicker.Value,
            BorderColor3 = Library:GetDarkerColor(ColorPicker.Value),
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(0, 28, 0, 14),
            Text = "",
            Selectable = false,
            ZIndex = 6,
            Parent = ToggleLabel,
        })

        Library:Create("ImageLabel", {
            BorderSizePixel = 0,
            Size = UDim2.new(0, 27, 0, 13),
            ZIndex = 5,
            Image = 'http://www.roblox.com/asset/?id=12977615774',
            Visible = not not Info.Transparency,
            Parent = DisplayFrame,
        })

        local PickerHeight = Info.Transparency and 252 or 234
        local PickerFrameOuter = Library:Create("Frame", {
            Active = true,
            Name = "Color",
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderColor3 = Color3.new(0, 0, 0),
            Position = UDim2.fromOffset(DisplayFrame.AbsolutePosition.X, DisplayFrame.AbsolutePosition.Y + 18),
            Size = UDim2.fromOffset(230, PickerHeight),
            Visible = false,
            ZIndex = 35,
            Parent = ScreenGui
        })

        local function UpdatePickerPosition(Force)
            if not PickerFrameOuter.Visible and not Force then
                return
            end
            local Viewport = ScreenGui.AbsoluteSize
            if Viewport.X <= 0 or Viewport.Y <= 0 then
                Viewport = Camera.ViewportSize
            end

            local AnchorPosition = DisplayFrame.AbsolutePosition
            local AnchorSize = DisplayFrame.AbsoluteSize
            local BelowY = AnchorPosition.Y + AnchorSize.Y + 4
            local AboveY = AnchorPosition.Y - PickerHeight - 4
            local Y

            if BelowY + PickerHeight <= Viewport.Y - 4 then
                Y = BelowY
            elseif AboveY >= 4 then
                Y = AboveY
            else
                Y = BelowY
            end

            local X = math.clamp(AnchorPosition.X, 4, math.max(4, Viewport.X - 234))
            Y = math.clamp(Y, 4, math.max(4, Viewport.Y - PickerHeight - 4))
            PickerFrameOuter.Position = UDim2.fromOffset(X, Y)
        end
        DisplayFrame:GetPropertyChangedSignal("AbsolutePosition"):Connect(UpdatePickerPosition)
        DisplayFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdatePickerPosition)
        ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdatePickerPosition)
        UpdatePickerPosition()

        local PickerFrameInner = Library:Create("Frame", {
            BackgroundColor3 = Library.BackgroundColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 36,
            Parent = PickerFrameOuter
        })

        Library:Create("Frame", {
            BackgroundColor3 = Library.AccentColor,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 2),
            ZIndex = 37,
            Parent = PickerFrameInner
        })

        local SatVibMapOuter = Library:Create("Frame", {
            Active = true,
            BorderColor3 = Color3.new(0, 0, 0),
            Position = UDim2.new(0, 4, 0, 6),
            Size = UDim2.new(0, 200, 0, 200),
            ZIndex = 37,
            Parent = PickerFrameInner
        })

        local SatVibMapInner = Library:Create("Frame", {
            Active = true,
            BackgroundColor3 = Library.BackgroundColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 38,
            Parent = SatVibMapOuter
        })

        local SatVibMap = Library:Create("ImageLabel", {
            Active = true,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 38,
            Image = 'rbxassetid://4155801252',
            Parent = SatVibMapInner
        })

        local CursorOuter = Library:Create("ImageLabel", {
            Active = false,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.new(0, 6, 0, 6),
            BackgroundTransparency = 1,
            Image = 'http://www.roblox.com/asset/?id=9619665977',
            ImageColor3 = Color3.new(0, 0, 0),
            ZIndex = 39,
            Parent = SatVibMap
        })

        Library:Create("ImageLabel", {
            Active = false,
            Size = UDim2.new(0, CursorOuter.Size.X.Offset - 2, 0, CursorOuter.Size.Y.Offset - 2),
            Position = UDim2.new(0, 1, 0, 1),
            BackgroundTransparency = 1,
            Image = 'http://www.roblox.com/asset/?id=9619665977',
            ZIndex = 40,
            Parent = CursorOuter
        })

        local HueSelectorOuter = Library:Create("Frame", {
            Active = true,
            BorderColor3 = Color3.new(0, 0, 0),
            Position = UDim2.new(0, 208, 0, 6),
            Size = UDim2.new(0, 15, 0, 200),
            ZIndex = 37,
            Parent = PickerFrameInner
        })

        local HueSelectorInner = Library:Create("Frame", {
            Active = true,
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 38,
            Parent = HueSelectorOuter
        })

        local HueCursor = Library:Create("Frame", {
            Active = false,
            BackgroundColor3 = Color3.new(1, 1, 1),
            AnchorPoint = Vector2.new(0, 0.5),
            BorderColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(1, 0, 0, 1),
            ZIndex = 38,
            Parent = HueSelectorInner
        })

        local CursorTween, HueTween, TransparencyTween
        local DragMode, DragInput

        local HueBoxOuter = Library:Create("Frame", {
            BorderColor3 = Color3.new(0, 0, 0),
            Position = UDim2.fromOffset(4, 209),
            Size = UDim2.new(0.5, -6, 0, 20),
            ZIndex = 38,
            Parent = PickerFrameInner
        })

        local HueBoxInner = Library:Create("Frame", {
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 38,
            Parent = HueBoxOuter
        })

        Library:Create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 212, 212))
            }),
            Rotation = 90,
            Parent = HueBoxInner
        })

        local HueBox = Library:Create("TextBox", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 5, 0, 0),
            Size = UDim2.new(1, -5, 1, 0),
            Font = Library.Font,
            PlaceholderColor3 = Color3.fromRGB(190, 190, 190),
            PlaceholderText = 'Hex color',
            ClearTextOnFocus = false,
            Text = '#FFFFFF',
            TextColor3 = Library.FontColor,
            TextSize = 14,
            TextStrokeTransparency = 0,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 40,
            Parent = HueBoxInner,
        })

        Library:ApplyTextStroke(HueBox)

        local RGBBoxBase = Library:Create(HueBoxOuter:Clone(), {
            Position = UDim2.new(0.5, 2, 0, 209),
            Size = UDim2.new(0.5, -6, 0, 20),
            Parent = PickerFrameInner
        })

        local RGBBox = Library:Create(RGBBoxBase.Frame:FindFirstChild("TextBox"), {
            Text = '255, 255, 255',
            PlaceholderText = 'RGB color',
            TextColor3 = Library.FontColor
        })

        local TransparencyBoxOuter, TransparencyBoxInner, TransparencyCursor

        if Info.Transparency then 
            TransparencyBoxOuter = Library:Create("Frame", {
                Active = true,
                BorderColor3 = Color3.new(0, 0, 0),
                Position = UDim2.fromOffset(4, 232),
                Size = UDim2.new(1, -8, 0, 15),
                ZIndex = 39,
                Parent = PickerFrameInner,
            })

            TransparencyBoxInner = Library:Create("Frame", {
                Active = true,
                BackgroundColor3 = ColorPicker.Value,
                BorderColor3 = Library.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 39,
                Parent = TransparencyBoxOuter,
            })

            Library:Create("ImageLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Image = 'http://www.roblox.com/asset/?id=12978095818',
                ZIndex = 40,
                Parent = TransparencyBoxInner,
            })

            Library:Create("UIGradient", {
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(1, 0)
                }),
                Parent = TransparencyBoxInner
            })

            TransparencyCursor = Library:Create("Frame", {
                BackgroundColor3 = Color3.new(1, 1, 1),
                AnchorPoint = Vector2.new(0.5, 0),
                BorderColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(0, 1, 1, 0),
                ZIndex = 41,
                Parent = TransparencyBoxInner,
            })
        end

        local SequenceTable = {}

        for Hue = 0, 1, 0.1 do
            table.insert(SequenceTable, ColorSequenceKeypoint.new(Hue, Color3.fromHSV(Hue, 1, 1)))
        end

        Library:Create("UIGradient", {
            Color = ColorSequence.new(SequenceTable),
            Rotation = 90,
            Parent = HueSelectorInner
        })

        HueBox.FocusLost:Connect(function(Enter)
            if Enter then
                local Success, Result = pcall(Color3.fromHex, HueBox.Text)
                if Success and typeof(Result) == "Color3" then
                    ColorPicker.Hue, ColorPicker.Saturation, ColorPicker.Vib = Result:ToHSV()
                end
            end
            ColorPicker:Display()
        end)

        RGBBox.FocusLost:Connect(function(Enter)
            if Enter then
                local R, G, B = string.match(RGBBox.Text, '^%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*$')
                if R then
                    R, G, B = tonumber(R), tonumber(G), tonumber(B)
                    if R <= 255 and G <= 255 and B <= 255 then
                        ColorPicker.Hue, ColorPicker.Saturation, ColorPicker.Vib = Color3.fromRGB(R, G, B):ToHSV()
                    end
                end
            end
            ColorPicker:Display()
        end)

        local LastValue, LastTransparency

        function ColorPicker:Display(Silent)
            local OldValue, OldTransparency = LastValue, LastTransparency
            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Saturation, ColorPicker.Vib)
            SatVibMap.BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1)

            DisplayFrame:SetAttribute("FadeTransparency", ColorPicker.Transparency)
            Library:Create(DisplayFrame, {
                BackgroundColor3 = ColorPicker.Value,
                BackgroundTransparency = ColorPicker.Transparency,
                BorderColor3 = Library:GetDarkerColor(ColorPicker.Value)
            })
            TweenGUIProperty(DisplayFrame, "BackgroundTransparency", ColorPicker.Transparency)

            local function TweenCursor(Object, Current, Target, Duration)
                if Current then
                    Current:Cancel()
                end
        
                if ColorPicker.Dragging then
                    Object.Position = Target
                    return
                end

                local Tween = TweenService:Create(Object, TweenInfo.new(Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = Target})
                Tween:Play()
                return Tween
            end

            CursorTween = TweenCursor(CursorOuter, CursorTween, UDim2.new(ColorPicker.Saturation, 0, 1 - ColorPicker.Vib, 0), 0.08)
            HueTween = TweenCursor(HueCursor, HueTween, UDim2.new(0, 0, ColorPicker.Hue, 0), 0.08)
            if TransparencyBoxInner then
                TransparencyTween = TweenCursor(TransparencyCursor, TransparencyTween, UDim2.new(1 - ColorPicker.Transparency, 0, 0, 0), 0.08)
                TransparencyBoxInner.BackgroundColor3 = ColorPicker.Value
            end

            HueBox.Text = '#' .. ColorPicker.Value:ToHex()
            RGBBox.Text = table.concat({math.floor(ColorPicker.Value.R * 255), math.floor(ColorPicker.Value.G * 255), math.floor(ColorPicker.Value.B * 255) }, ', ')

            local Changed = OldValue and (ColorPicker.Value ~= OldValue or ColorPicker.Transparency ~= OldTransparency)
            LastValue, LastTransparency = ColorPicker.Value, ColorPicker.Transparency
            if not Silent and Changed then
                Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value, ColorPicker.Transparency)
            end
        end

        PickerFrameOuter.ZIndex += 5000
        for _,Descendant in ipairs(PickerFrameOuter:QueryDescendants("GuiObject")) do
            Descendant.ZIndex += 5000
        end

        function ColorPicker:Show()
            for Frame, Value in next, Library.OpenedFrames do
                if Frame.Name == "Color" then
                    Frame.Visible = false
                    Library.OpenedFrames[Frame] = nil
                end
            end

            UpdatePickerPosition(true)
            PickerFrameOuter.Visible = true
            Library.OpenedFrames[PickerFrameOuter] = DisplayFrame
        end

        function ColorPicker:Hide()
            ColorPicker.Dragging = false
            DragMode = nil
            DragInput = nil
            PickerFrameOuter.Visible = false
            Library.OpenedFrames[PickerFrameOuter] = nil
        end

        function ColorPicker:SetValueRGB(Color, Transparency, Silent)
            ColorPicker.Transparency = ClampTransparency(Transparency)
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Display(Silent)
        end

        local function UpdateDragValue(Pointer)
            if not DragMode or not PickerFrameOuter.Visible then
                return
            end

            if DragMode == 'SaturationValue' then
                local Position, Size = SatVibMap.AbsolutePosition, SatVibMap.AbsoluteSize
                ColorPicker.Saturation = (math.clamp(Pointer.X, Position.X, Position.X + Size.X) - Position.X) / math.max(Size.X, 1)
                ColorPicker.Vib = 1 - ((math.clamp(Pointer.Y, Position.Y, Position.Y + Size.Y) - Position.Y) / math.max(Size.Y, 1))
            elseif DragMode == 'Hue' then
                local Position, Size = HueSelectorInner.AbsolutePosition, HueSelectorInner.AbsoluteSize
                ColorPicker.Hue = (math.clamp(Pointer.Y, Position.Y, Position.Y + Size.Y) - Position.Y) / math.max(Size.Y, 1)
            elseif DragMode == 'Transparency' and TransparencyBoxInner then
                local Position, Size = TransparencyBoxInner.AbsolutePosition, TransparencyBoxInner.AbsoluteSize
                ColorPicker.Transparency = 1 - ((math.clamp(Pointer.X, Position.X, Position.X + Size.X) - Position.X) / math.max(Size.X, 1))
            end

            ColorPicker:Display()
        end

        local function BeginColorDrag(Input, Mode)
            if not IsPressInput(Input) or not PickerFrameOuter.Visible or not Library:IsInputActive(PickerFrameOuter) then
                return
            end

            DragMode = Mode
            DragInput = Input
            ColorPicker.Dragging = true
            UpdateDragValue(Input.Position)
        end

        local function IsDragInputChanged(Input)
            if not DragMode then
                return false
            end
            if DragInput.UserInputType == Enum.UserInputType.Touch then
                return Input == DragInput
            end
            return Input.UserInputType == Enum.UserInputType.MouseMovement
        end

        local function IsDragInputEnded(Input)
            if not DragMode then
                return false
            end
            if DragInput.UserInputType == Enum.UserInputType.Touch then
                return Input == DragInput
            end
            return Input.UserInputType == Enum.UserInputType.MouseButton1
        end

        UserInputService.InputChanged:Connect(function(Input)
            if IsDragInputChanged(Input) then
                UpdateDragValue(Input.Position)
            end
        end)

        UserInputService.InputEnded:Connect(function(Input)
            if IsDragInputEnded(Input) then
                UpdateDragValue(Input.Position)
                DragMode = nil
                DragInput = nil
                ColorPicker.Dragging = false
                ColorPicker:Display()
            end
        end)

        SatVibMap.InputBegan:Connect(function(Input)
            BeginColorDrag(Input, 'SaturationValue')
        end)

        HueSelectorInner.InputBegan:Connect(function(Input)
            BeginColorDrag(Input, 'Hue')
        end)

        DisplayFrame.Activated:Connect(function()
            if PickerFrameOuter.Visible then
                ColorPicker:Hide()
            else
                ColorPicker:Show()
            end
        end)

        if TransparencyBoxInner then
            TransparencyBoxInner.InputBegan:Connect(function(Input)
                BeginColorDrag(Input, 'Transparency')
            end)
        end

        UserInputService.InputBegan:Connect(function(Input)
            if not IsPressInput(Input) or not Library:IsInputActive(DisplayFrame) then
                return
            end

            local AbsolutePosition, AbsoluteSize = PickerFrameOuter.AbsolutePosition, PickerFrameOuter.AbsoluteSize
            if IsOutsidePopup(AbsolutePosition, AbsoluteSize, Input.Position) and not Library:IsMouseOverFrame(DisplayFrame, Input.Position) then
                ColorPicker:Hide()
            end
        end)

        ColorPicker.DisplayFrame = DisplayFrame
        Options[Index] = ColorPicker

        ColorPicker:Display()
        return ColorPicker
    end

    function Funcs:AddKeyPicker(Index, Info)
        local ParentToggle = self.ParentToggle or (self.Type == "Toggle" and self)
        local ToggleLabel = self.TextLabel

        assert(Info.Default, 'AddKeyPicker: Missing default value.')

        local function GetKeyDisplayName(Key)
            if Key == 'LeftControl' then
                return 'LeftCtrl'
            elseif Key == 'RightControl' then
                return 'RightCtrl'
            elseif Key == 'LeftBracket' then
                return 'LeftBrkt'
            elseif Key == 'RightBracket' then
                return 'RightBrkt'
            end
            return Key
        end

        local KeyPicker = {
            Value = Info.Default,
            Toggled = false,
            Mode = Info.Mode or "Toggle",
            Type = 'KeyPicker',
            Callback = Info.Callback or function() end,
            SyncToggleState = Info.SyncToggleState or false
        }

        local PickOuter = Library:Create("TextButton", {
            Active = true,
            AutoButtonColor = false,
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(0, 28, 0, 15),
            Text = "",
            ZIndex = 6,
            Parent = ToggleLabel
        })

        local PickInner = Library:Create("Frame", {
            BackgroundColor3 = Library.BackgroundColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 7,
            Parent = PickOuter
        })

        local DisplayLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 1, 0),
            TextSize = 13,
            Text = GetKeyDisplayName(Info.Default),
            TextWrapped = true,
            ZIndex = 8,
            Parent = PickInner
        })

        local Modes = Info.Modes or {"Always", "Toggle", "Hold"}
        KeyPicker.Modes = Modes
        KeyPicker.Mode = table.find(Modes, KeyPicker.Mode) and KeyPicker.Mode or Modes[1]

        local ModeSelectOuter = Library:Create("Frame", {
            Active = true,
            Name = 'ModeSelect',
            BorderColor3 = Color3.new(0, 0, 0),
            Position = UDim2.fromOffset(ToggleLabel.AbsolutePosition.X + ToggleLabel.AbsoluteSize.X + 4, ToggleLabel.AbsolutePosition.Y + 1),
            Size = UDim2.fromOffset(60, #Modes * 15 + 2),
            Visible = false,
            ZIndex = 12010,
            Parent = ScreenGui
        })

        local function UpdateModePosition(Force)
            if not ModeSelectOuter.Visible and not Force then
                return
            end
            local Viewport = ScreenGui.AbsoluteSize
            if Viewport.X <= 0 or Viewport.Y <= 0 then
                Viewport = Camera.ViewportSize
            end

            local AnchorPosition = PickOuter.AbsolutePosition
            local AnchorSize = PickOuter.AbsoluteSize
            local PopupSize = ModeSelectOuter.AbsoluteSize
            local X, Y

            if ToggleLabel:FindFirstAncestor("ConfigMenu") then
                X = AnchorPosition.X + AnchorSize.X - PopupSize.X
                Y = AnchorPosition.Y + AnchorSize.Y + 2
                if Y + PopupSize.Y > Viewport.Y then
                    Y = AnchorPosition.Y - PopupSize.Y - 2
                end
            else
                X = AnchorPosition.X + AnchorSize.X + 4
                Y = AnchorPosition.Y
                if X + PopupSize.X > Viewport.X then
                    X = AnchorPosition.X - PopupSize.X - 4
                end
            end

            X = math.clamp(X, 0, math.max(0, Viewport.X - PopupSize.X))
            Y = math.clamp(Y, 0, math.max(0, Viewport.Y - PopupSize.Y))
            ModeSelectOuter.Position = UDim2.fromOffset(X, Y)
        end

        PickOuter:GetPropertyChangedSignal("AbsolutePosition"):Connect(UpdateModePosition)
        PickOuter:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateModePosition)
        ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateModePosition)

        local ModeSelectInner = Library:Create("Frame", {
            BackgroundColor3 = Library.BackgroundColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 12011,
            Parent = ModeSelectOuter
        })

        Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ModeSelectInner
        })

        local ContainerLabel = Library:CreateLabel({
            TextXAlignment = Enum.TextXAlignment.Left,
            Size = UDim2.new(1, 0, 0, 18),
            TextSize = 13,
            Visible = false,
            ZIndex = 110,
            Parent = Library.ActiveKeybindContainer
        })

        local ModeButtons = {}

        for Index, Mode in next, Modes do
            local ModeButton = {}

            local Label = Library:CreateLabel({
                Active = true,
                Size = UDim2.new(1, 0, 0, 15),
                TextSize = 13,
                Text = Mode,
                LayoutOrder = Index,
                ZIndex = 12012,
                Parent = ModeSelectInner
            })

            function ModeButton:Select(Silent)
                local Changed = KeyPicker.Mode ~= Mode
                for _,Button in next, ModeButtons do
                    Button:Deselect()
                end

                KeyPicker.Mode = Mode

                Label.TextColor3 = Library.AccentColor

                ModeSelectOuter.Visible = false
                Library.OpenedFrames[ModeSelectOuter] = nil
                if Changed and not Silent then
                    KeyPicker:DoClick()
                    KeyPicker:Update()
                end
            end

            function ModeButton:Deselect()
                Label.TextColor3 = Library.FontColor
            end

            OnClick(Label, function(Input)
                if not Library:MouseIsOverOpenedFrame(Label, nil, Input.Position) then
                    ModeButton:Select()
                end
            end)

            ModeButtons[Mode] = ModeButton
        end

        function KeyPicker:Update()
            TweenGUIProperty(PickOuter, 'Size', UDim2.new(0, math.max(28, math.ceil(select(1, Library:GetTextBounds(DisplayLabel.Text, Library.Font, DisplayLabel.TextSize)) + 12)), 0, 15))
            if Info.NoUI then
                return
            end

            local State = KeyPicker:GetState()
            ContainerLabel.Text = string.format('[%s] %s (%s)', GetKeyDisplayName(KeyPicker.Value), Info.Text, KeyPicker.Mode)
            ContainerLabel.Visible = KeyPicker.ParentToggle and KeyPicker.ParentToggle.Value or State
            ContainerLabel.TextColor3 = State and Library.AccentColor or Library.FontColor

            local YSize = 0
            local XSize = 0

            for _,Label in next, Library.ActiveKeybindContainer:QueryDescendants(">TextLabel[Visible = true]") do
                YSize += 18
                if (Label.TextBounds.X > XSize) then
                    XSize = Label.TextBounds.X
                end
            end

            TweenGUIProperty(Library.ActiveKeybindFrame, 'Size', UDim2.new(0, math.max(XSize + 10, 210), 0, YSize + 23))
        end

        function KeyPicker:GetState()
            if KeyPicker.Mode == "Always" then
                return true
            elseif KeyPicker.Mode == "Hold" then
                if KeyPicker.Value == 'None' or UserInputService:GetFocusedTextBox() then
                    return false
                end
                return UserInputService:IsKeyDown(Enum.KeyCode[KeyPicker.Value])
            else
                return KeyPicker.Toggled
            end
        end

        function KeyPicker:SetValue(Data, Silent)
            if type(Data) ~= "table" then
                Data = {Data, KeyPicker.Mode or "Toggle"}
            end

            local Key = Data[1]
            if Key == "MB1" or Key == "MB2" then
                Key = "None"
            end
            if typeof(Key) ~= "string" or Key == "" then
                Key = Info.Default or "None"
            end

            local Mode = Data[2]
            if typeof(Mode) ~= "string" or not ModeButtons[Mode] then
                Mode = KeyPicker.Mode or "Toggle"
            end

            local PreviousMode = KeyPicker.Mode
            local Changed = Key ~= KeyPicker.Value or Mode ~= PreviousMode
            DisplayLabel.Text = GetKeyDisplayName(Key)
            KeyPicker.Value = Key
            ModeButtons[Mode]:Select(true)
            if not Silent and Changed then
                if Mode ~= PreviousMode or Mode == "Hold" then
                    KeyPicker:DoClick()
                end
                Library:SafeCallback(KeyPicker.Callback, Key)
            end
            KeyPicker:Update()
        end

        if ParentToggle then
            table.insert(ParentToggle.Addons, KeyPicker)
            KeyPicker.ParentToggle = ParentToggle
            if KeyPicker.SyncToggleState then
                KeyPicker.Toggled = ParentToggle.Value
            end
        end

        function KeyPicker:DoClick(State)
            if State == nil then
                State = KeyPicker:GetState()
            end

            if ParentToggle and KeyPicker.SyncToggleState then
                ParentToggle:SetValue(State)
            end

            Library:SafeCallback(KeyPicker.Callback, State)
        end

        local Picking = false
        local function MatchesKey(Input)
            return Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode.Name == KeyPicker.Value
        end

        local function OpenModeSelect()
            UpdateModePosition(true)
            ModeSelectOuter.Visible = true
            Library.OpenedFrames[ModeSelectOuter] = PickOuter
        end

        local function BeginPicking()
            Picking = true
            Library.PickingKeyPicker = KeyPicker
            if KeyPicker.Mode == "Hold" then
                KeyPicker:DoClick(false)
            end

            DisplayLabel.Text = ''

            local Break, Event
            local function StopPicking()
                Break = true
                Picking = false
                task.defer(function()
                    if Library.PickingKeyPicker == KeyPicker then
                        Library.PickingKeyPicker = nil
                    end
                end)
                if Event then
                    Event:Disconnect()
                end
                DisplayLabel.Text = GetKeyDisplayName(KeyPicker.Value)
            end

            task.spawn(function()
                local Text, NextUpdate = '', 0
                while not Break do
                    if not Library.Toggled or not Library:IsInputActive(PickOuter) then
                        StopPicking()
                        return
                    end
                    local Now = os.clock()
                    if Now >= NextUpdate then
                        Text = Text == '...' and '.' or Text .. '.'
                        DisplayLabel.Text = Text
                        NextUpdate = Now + 0.4
                    end
                    PreRender:Wait()
                end
            end)

            task.wait(0.2)
            if Break then
                return
            end

            if not Library.Toggled or not Library:IsInputActive(PickOuter) then
                StopPicking()
                return
            end

            Event = UserInputService.InputBegan:Connect(function(Input)
                if not Library.Toggled or not Library:IsInputActive(PickOuter) then
                    StopPicking()
                    return
                end

                local Key

                if Input.UserInputType == Enum.UserInputType.Keyboard then
                    Key = Input.KeyCode.Name
                elseif IsPressInput(Input) then
                    Key = "None"
                else
                    return
                end

                if Key == "Escape" then
                    Key = "None"
                end

                KeyPicker.Value = Key
                StopPicking()

                if KeyPicker.Mode == "Hold" then
                    KeyPicker:DoClick()
                end

                Library:SafeCallback(KeyPicker.Callback, Key)
                KeyPicker:Update()
            end)
        end

        PickOuter.InputBegan:Connect(function(Input)
            if Library.PickingKeyPicker or Library:MouseIsOverOpenedFrame(PickOuter, nil, Input.Position) then
                return
            end

            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                BeginPicking()
            elseif Input.UserInputType == Enum.UserInputType.MouseButton2 then
                OpenModeSelect()
            elseif Input.UserInputType == Enum.UserInputType.Touch then
                -- Tap binds (or clears) the key; hold opens the mode list in place of right-click.
                local StartPosition = Input.Position
                local Finished = false
                local Ended
                Ended = UserInputService.InputEnded:Connect(function(Next)
                    if Next ~= Input then
                        return
                    end
                    Finished = true
                    Ended:Disconnect()
                    if not Library.Toggled or not Library:IsInputActive(PickOuter) then
                        return
                    end
                    local Delta = Next.Position - StartPosition
                    if math.abs(Delta.X) <= TouchTapSlop and math.abs(Delta.Y) <= TouchTapSlop and IsPointInside(PickOuter, Next.Position) then
                        BeginPicking()
                    end
                end)
                task.delay(0.45, function()
                    if Finished then
                        return
                    end
                    Finished = true
                    Ended:Disconnect()
                    local Delta = Input.Position - StartPosition
                    if math.abs(Delta.X) <= TouchTapSlop and math.abs(Delta.Y) <= TouchTapSlop and Library.Toggled and Library:IsInputActive(PickOuter) and not Library.PickingKeyPicker and not Library:MouseIsOverOpenedFrame(PickOuter, nil, Input.Position) then
                        OpenModeSelect()
                    end
                end)
            end
        end)

        UserInputService.InputBegan:Connect(function(Input)
            if not Library.PickingKeyPicker and not UserInputService:GetFocusedTextBox() and MatchesKey(Input) then
                if KeyPicker.Mode == "Toggle" then
                    KeyPicker.Toggled = not KeyPicker.Toggled
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Hold" then
                    KeyPicker:DoClick(true)
                end
                KeyPicker:Update()
            end

            if IsPressInput(Input) then
                if not Library:IsInputActive(PickOuter) then
                    return
                end

                if IsOutsidePopup(ModeSelectOuter.AbsolutePosition, ModeSelectOuter.AbsoluteSize, Input.Position) then
                    ModeSelectOuter.Visible = false
                    Library.OpenedFrames[ModeSelectOuter] = nil
                end
            end
        end)

        UserInputService.InputEnded:Connect(function(Input)
            if not Picking and KeyPicker.Mode == "Hold" and MatchesKey(Input) then
                KeyPicker:DoClick(false)
                KeyPicker:Update()
            end
        end)

        ModeButtons[KeyPicker.Mode]:Select(true)
        KeyPicker:Update()
        Options[Index] = KeyPicker
        KeyPicker.Outer = PickOuter
        return KeyPicker
    end

    function Funcs:AddSettingsMenu(Title)
        local ToggleLabel = self.TextLabel
        assert(ToggleLabel, 'AddSettingsMenu: Must be called on a Toggle.')

        local ConfigOuter = Library:Create('TextButton', {
            Active = true,
            AutoButtonColor = false,
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(0, select(1, Library:GetTextBounds('\u{2022}\u{2022}\u{2022}', Library.Font, 13)) + 10, 0, 15),
            Text = "",
            ZIndex = 9,
            Parent = ToggleLabel,
        })

        local ConfigInner = Library:Create('Frame', {
            BackgroundColor3 = Library.BackgroundColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 10,
            Parent = ConfigOuter,
        })

        local ConfigLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 1, 0),
            TextSize = 13,
            Text = '\u{2022}\u{2022}\u{2022}',
            ZIndex = 11,
            Parent = ConfigInner,
        })

        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 4),
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ConfigLabel,
        })

        Library:OnHighlight(ConfigOuter, ConfigInner,
            {BorderColor3 = 'AccentColor'},
            {BorderColor3 = 'OutlineColor'}
        )

        Library:AddHoverBlocker(self, ConfigOuter)
        ConfigOuter.MouseEnter:Connect(function()
            Library:RefreshToggleHover(self)
        end)

        local RegionResized = false
        ConfigOuter:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            if RegionResized then
                return
            end

            local Region = self.HoverRegion
            if Region and ConfigOuter.AbsolutePosition.X > 0 and Region.AbsolutePosition.X > 0 then
                RegionResized = true
                Region.Size = UDim2.new(0, math.min(Region.Size.X.Offset, math.max(50, ConfigOuter.AbsolutePosition.X - Region.AbsolutePosition.X - 2)), 1, 0)
            end
        end)

        local ParentMenu = ConfigOuter:FindFirstAncestor('ConfigMenu')
        local MenuZIndex = ParentMenu and ParentMenu.ZIndex + 100 or 1001
        local MenuOuter = Library:Create('Frame', {
            Active = true,
            Name = 'ConfigMenu',
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderColor3 = Color3.new(0, 0, 0),
            Size = UDim2.fromOffset(250, 50),
            Visible = false,
            ZIndex = MenuZIndex,
            Parent = ParentMenu or ScreenGui,
        })

        local MenuInner = Library:Create('Frame', {
            Active = true,
            BackgroundColor3 = Library.BackgroundColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = MenuZIndex + 1,
            Parent = MenuOuter,
        })

        Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 2),
            ZIndex = MenuZIndex + 2,
            Parent = MenuInner,
        })

        local MenuContainer = Library:Create('Frame', {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 4, 0, 6),
            Size = UDim2.new(1, -8, 1, -10),
            ZIndex = MenuZIndex + 1,
            Parent = MenuInner,
        })

        local MenuLayout = Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = MenuContainer,
        })

        local Menu = {Container = MenuContainer}

        function Menu:Resize()
            MenuOuter.Size = UDim2.fromOffset(250, MenuLayout.AbsoluteContentSize.Y + 10)
            for _,Descendant in next, MenuContainer:QueryDescendants("GuiObject") do
                if not Descendant:GetAttribute("ZBoosted") then
                    Descendant:SetAttribute("ZBoosted", true)
                    Descendant.ZIndex = Descendant.ZIndex + MenuZIndex - 1
                end
            end
        end

        MenuLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
            Menu:Resize()
        end)

        local function UpdateMenuPosition(Force)
            if not MenuOuter.Visible and not Force then
                return
            end

            local X = ConfigOuter.AbsolutePosition.X + ConfigOuter.AbsoluteSize.X + 4
            local Viewport = GetViewportSize()
            if X + 250 > Viewport.X then
                X = ConfigOuter.AbsolutePosition.X - 250 - 4
            end

            local Y = math.clamp(ConfigOuter.AbsolutePosition.Y - 4, 10, math.max(10, Viewport.Y - MenuOuter.AbsoluteSize.Y - 10))
            local Origin = ParentMenu and ParentMenu.AbsolutePosition or Vector2.zero
            MenuOuter.Position = UDim2.fromOffset(X - Origin.X, Y - Origin.Y)
        end

        ConfigOuter:GetPropertyChangedSignal("AbsolutePosition"):Connect(UpdateMenuPosition)
        MenuOuter:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateMenuPosition)
        Camera:GetPropertyChangedSignal('ViewportSize'):Connect(UpdateMenuPosition)
        ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateMenuPosition)

        function Menu:Show()
            local Open = {}
            for Frame in next, Library.OpenedFrames do
                if (Frame.Name == 'ConfigMenu' and not ConfigOuter:IsDescendantOf(Frame)) or Frame.Name == 'Color' or Frame.Name == 'Dropdown' or Frame.Name == 'ModeSelect' then
                    Open[#Open + 1] = Frame
                end
            end

            for _,Frame in ipairs(Open) do
                Frame.Visible = false
                Library.OpenedFrames[Frame] = nil
            end

            Menu:Resize()
            UpdateMenuPosition(true)
            MenuOuter.Visible = true
            Library.OpenedFrames[MenuOuter] = ConfigOuter
            Library.ConfigOverlay.Visible = true
        end

        function Menu:Hide()
            local Open = {}
            for Frame in next, Library.OpenedFrames do
                if Frame == MenuOuter or Frame:IsDescendantOf(MenuOuter) or Frame.Name == 'Color' or Frame.Name == 'Dropdown' or Frame.Name == 'ModeSelect' then
                    Open[#Open + 1] = Frame
                end
            end

            for _,Frame in ipairs(Open) do
                Frame.Visible = false
                Library.OpenedFrames[Frame] = nil
            end

            local HasMenu = false
            for Frame in next, Library.OpenedFrames do
                if Frame.Name == 'ConfigMenu' then
                    HasMenu = true
                    break
                end
            end

            Library.ConfigOverlay.Visible = HasMenu
        end

        UserInputService.InputBegan:Connect(function(Input)
            if not IsPressInput(Input) or Library.ToggleInput == Input or not Library:IsInputActive(ConfigOuter) then
                return
            end

            local Position = Input.Position
            local ButtonPosition, ButtonSize = ConfigOuter.AbsolutePosition, ConfigOuter.AbsoluteSize
            local PositionX, PositionY = Position.X, Position.Y
            local ButtonX, ButtonY = ButtonPosition.X, ButtonPosition.Y

            if PositionX >= ButtonX and PositionX <= ButtonX + ButtonSize.X and PositionY >= ButtonY and PositionY <= ButtonY + ButtonSize.Y then
                for Frame in next, Library.OpenedFrames do
                    if Frame.Visible and Library:IsMouseOverFrame(Frame, Position) and not ConfigOuter:IsDescendantOf(Frame) then
                        return
                    end
                end

                if MenuOuter.Visible then
                    Menu:Hide()
                else
                    Menu:Show()
                end

                return
            end

            if MenuOuter.Visible then
                local MenuPosition, MenuSize = MenuOuter.AbsolutePosition, MenuOuter.AbsoluteSize
                local _PositionX, _PositionY, MenuX, MenuY = Position.X, Position.Y, MenuPosition.X, MenuPosition.Y
                
                if not (_PositionX >= MenuX and _PositionX <= MenuX + MenuSize.X and _PositionY >= MenuY and _PositionY <= MenuY + MenuSize.Y) and not Library:MouseIsOverOpenedFrame(nil, nil, Position) then
                    Menu:Hide()
                end
            end
        end)

        setmetatable(Menu, Library.BaseGroupbox)

        local TitleRow = Menu:AddLabel(Title or 'Settings')
        TitleRow.TextLabel.TextYAlignment = Enum.TextYAlignment.Center

        local TitleLayout = TitleRow.TextLabel:FindFirstChildOfClass('UIListLayout')
        if TitleLayout then
            TitleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        end

        local TitleProxy = {TextLabel = TitleRow.TextLabel, Container = MenuContainer, ParentToggle = self}
        setmetatable(TitleProxy, BaseAddons)

        function Menu:AddColorPicker(Index, Info)
            local Picker = TitleProxy:AddColorPicker(Index, Info)
            local DisplayFrame = Picker.DisplayFrame
            local ZOffset = DisplayFrame.Parent.ZIndex + 20 - DisplayFrame.ZIndex

            DisplayFrame.ZIndex += ZOffset
            DisplayFrame:SetAttribute("ZBoosted", true)

            for _,Descendant in next, DisplayFrame:QueryDescendants("GuiObject") do
                Descendant.ZIndex += ZOffset
                Descendant:SetAttribute("ZBoosted", true)
            end

            return Picker
        end

        function Menu:AddKeyPicker(Index, Info)
            local Picker = TitleProxy:AddKeyPicker(Index, Info)
            local ZOffset = MenuInner.ZIndex + 20 - Picker.Outer.ZIndex

            Picker.Outer.ZIndex += ZOffset
            Picker.Outer:SetAttribute("ZBoosted", true)

            for _,Descendant in next, Picker.Outer:QueryDescendants("GuiObject") do
                Descendant.ZIndex += ZOffset
                Descendant:SetAttribute("ZBoosted", true)
            end

            return Picker
        end

        return Menu
    end

    function Funcs:AddDropdown(Index, Info)
        local ToggleLabel = self.TextLabel
        assert(ToggleLabel, 'AddDropdown: Must be called on a Toggle.')

        Info.Compact = true
        Info.Parent = ToggleLabel
        Info.ArrowShift = Info.ArrowShift or 2
        if not Info.Width then
            local Widest = 0
            for _,Value in next, Info.Values do
                Widest = math.max(Widest, select(1, Library:GetTextBounds(Value, Library.Font, 14)))
            end
            Info.Width = math.max(60, math.ceil(Widest) + 44)
        end
        Info.Height = Info.Height or 13

        local Proxy = {Container = ToggleLabel}
        function Proxy:AddBlank() end
        function Proxy:Resize() end
        setmetatable(Proxy, Library.BaseGroupbox)

        local Dropdown = Proxy:AddDropdown(Index, Info)
        local ZIndex = ToggleLabel.ZIndex
        local Parent = ToggleLabel.Parent
        while Parent and Parent ~= ScreenGui do
            if Parent:IsA("GuiObject") then
                ZIndex = math.max(ZIndex, Parent.ZIndex)
            end
            Parent = Parent.Parent
        end

        local ZOffset = ZIndex + 20 - Dropdown.Outer.ZIndex
        local function BoostZ(Instance)
            Instance.ZIndex += ZOffset
            Instance:SetAttribute("ZBoosted", true)
        end

        BoostZ(Dropdown.Outer)
        for _,Descendant in next, Dropdown.Outer:QueryDescendants("GuiObject") do
            BoostZ(Descendant)
        end

        local DropdownResized = false
        Dropdown.Outer:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            if DropdownResized then
                return
            end

            local Region = self.HoverRegion
            if Region and Dropdown.Outer.AbsolutePosition.X > 0 and Region.AbsolutePosition.X > 0 then
                DropdownResized = true
                Region.Size = UDim2.new(0, math.min(Region.Size.X.Offset, math.max(50, Dropdown.Outer.AbsolutePosition.X - Region.AbsolutePosition.X - 2)), 1, 0)
            end
        end)

        Library:AddHoverBlocker(self, Dropdown.Outer)
        Dropdown.Outer.MouseEnter:Connect(function()
            Library:RefreshToggleHover(self)
        end)

        return Dropdown
    end

    BaseAddons.__index = Funcs
end

local BaseGroupbox = {}

do
    local Funcs = {}

    function Funcs:AddBlank(Size)
        local Container = self.Container

        Library:Create("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Size),
            ZIndex = 1,
            Parent = Container
        })
    end

    function Funcs:AddLabel(Text, DoesWrap, ToolTip)
        local Label, Container = {}, self.Container

        local TextLabel = Library:CreateLabel({
            Size = UDim2.new(1, -4, 0, 15),
            TextSize = 14,
            Text = Text,
            TextWrapped = DoesWrap or false,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 5,
            Parent = Container
        })

        if DoesWrap then
            TextLabel.Size = UDim2.new(1, -4, 0, select(2, Library:GetTextBounds(Text, Library.Font, 14, Vector2.new(TextLabel.AbsoluteSize.X, math.huge))))
        else
            Library:Create('UIListLayout', {
                Padding = UDim.new(0, 4),
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = TextLabel
            })
        end

        Label.TextLabel = TextLabel
        Label.Container = Container

        if (not DoesWrap) then
            setmetatable(Label, BaseAddons)
        end

        self:AddBlank(5)
        self:Resize()

        if type(ToolTip) == "string" then
            Library:AddToolTip(ToolTip, TextLabel)
        end

        return Label
    end

    function Funcs:AddButton(...)
        local Button = {}
        local function ProcessButtonParams(Obj, ...)
            local Props = select(1, ...)
            if type(Props) == 'table' then
                Obj.Text = Props.Text
                Obj.Func = Props.Func
                Obj.Tooltip = Props.Tooltip
            else
                Obj.Text = select(1, ...)
                Obj.Func = select(2, ...)
            end
            assert(type(Obj.Func) == 'function', 'AddButton: `Func` callback is missing.')
        end

        ProcessButtonParams(Button, ...)
        local Container = self.Container

        local function CreateBaseButton(Button)
            local Outer = Library:Create("TextButton", {
                AutoButtonColor = false,
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(1, -4, 0, 20),
                Text = "",
                ZIndex = 5
            })

            local Inner = Library:Create("Frame", {
                BackgroundColor3 = Library.MainColor,
                BorderColor3 = Library.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 6,
                Parent = Outer
            })

            local Label = Library:CreateLabel({
                Size = UDim2.new(1, 0, 1, 0),
                TextSize = 14,
                Text = Button.Text,
                ZIndex = 6,
                Parent = Inner
            })

            Library:Create("UIGradient", {
                Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 212, 212))
                }),
                Rotation = 90,
                Parent = Inner
            })

            Library:OnHighlight(Outer, Outer, {BorderColor3 = "AccentColor"}, {BorderColor3 = "Black"})
            return Outer, Inner, Label
        end

        local function InitEvents(Button)
            OnClick(Button.Outer, function(Input)
                if Library:MouseIsOverOpenedFrame(Button.Outer, nil, Input.Position) then
                    return
                end

                Library:SafeCallback(Button.Func)
            end)
        end

        Button.Outer, Button.Inner, Button.Label = CreateBaseButton(Button)
        Button.Outer.Parent = Container

        InitEvents(Button)

        function Button:AddTooltip(tooltip)
            if type(tooltip) == "string" then
                Library:AddToolTip(tooltip, self.Outer)
            end
            return self
        end

        function Button:AddButton(...)
            local SubButton = {}
            ProcessButtonParams(SubButton, ...)

            self.Outer.Size = UDim2.new(0.5, -2, 0, 20)
            SubButton.Outer, SubButton.Inner, SubButton.Label = CreateBaseButton(SubButton)
            SubButton.Outer.Position = UDim2.new(1, 3, 0, 0)
            SubButton.Outer.Size = UDim2.fromOffset(self.Outer.AbsoluteSize.X - 2, self.Outer.AbsoluteSize.Y)
            SubButton.Outer.Parent = self.Outer

            function SubButton:AddTooltip(tooltip)
                if type(tooltip) == "string" then
                    Library:AddToolTip(tooltip, self.Outer)
                end
                return SubButton
            end

            if type(SubButton.Tooltip) == "string" then
                SubButton:AddTooltip(SubButton.Tooltip)
            end

            InitEvents(SubButton)
            return SubButton
        end

        if type(Button.Tooltip) == "string" then
            Button:AddTooltip(Button.Tooltip)
        end

        self:AddBlank(5)
        self:Resize()

        return Button
    end

    function Funcs:AddDivider()
        local Container = self.Container
        self:AddBlank(2)

        local DividerOuter = Library:Create("Frame", {
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(1, -4, 0, 5),
            ZIndex = 5,
            Parent = Container
        })

        Library:Create("Frame", {
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 6,
            Parent = DividerOuter
        })

        self:AddBlank(9)
        self:Resize()
    end

    function Funcs:AddToggle(Index, Info)
        assert(Info.Text, 'AddToggle: Missing `Text` string.')

        local Toggle = {
            Value = Info.Default or false,
            Type = "Toggle",

            Callback = Info.Callback or function(Value) end,
            Addons = {},
            Risky = Info.Risky
        }

        local Container = self.Container

        local ToggleOuter = Library:Create("Frame", {
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(0, 13, 0, 13),
            ZIndex = 5,
            Parent = Container
        })

        local ToggleInner = Library:Create("Frame", {
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 6,
            Parent = ToggleOuter
        })

        local ToggleLabel = Library:CreateLabel({
            Size = UDim2.new(0, 216, 1, 0),
            Position = UDim2.new(1, 6, 0, 0),
            TextSize = 14,
            Text = Info.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
            Parent = ToggleInner
        })

        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 4),
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ToggleLabel
        })

        local ToggleRegion = Library:Create("TextButton", {
            Active = true,
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(0, 170, 1, 0),
            Text = "",
            ZIndex = 8,
            Parent = ToggleOuter
        })

        Library:OnHighlight(ToggleRegion, ToggleOuter,
            {BorderColor3 = "AccentColor"},
            {BorderColor3 = "Black"}
        )

        if type(Info.Tooltip) == "string" then
            Library:AddToolTip(Info.Tooltip, ToggleRegion)
        end

        function Toggle:Display()
            TweenGUIProperty(ToggleInner, "BackgroundColor3", Toggle.Value and Library.AccentColor or Library.MainColor, ToggleTweenInfo)
            TweenGUIProperty(ToggleInner, "BorderColor3", Toggle.Value and Library.AccentColorDark or Library.OutlineColor, ToggleTweenInfo)

            for _,Addon in next, Toggle.Addons do
                if Addon.Type == 'KeyPicker' and Addon.Update then
                    if Addon.SyncToggleState then
                        Addon.Toggled = Toggle.Value
                    end
                    Addon:Update()
                end
            end
        end

        function Toggle:SetValue(Bool, Silent)
            Bool = (not not Bool)

            local Changed = Toggle.Value ~= Bool
            Toggle.Value = Bool
            Toggle:Display()

            if not Silent and Changed then
                Library:SafeCallback(Toggle.Callback, Toggle.Value)
            end
            Library:UpdateDependencyBoxes()
        end

        OnClick(ToggleRegion, function(Input)
            if Library:MouseIsOverOpenedFrame(ToggleRegion, ToggleOuter, Input.Position) then
                return
            end

            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                Library.ToggleInput = Input
            end
            Toggle:SetValue(not Toggle.Value)
        end)

        if Toggle.Risky then
            ToggleLabel.TextColor3 = Library.RiskColor
        end

        Toggle:Display()
        self:AddBlank(Info.BlankSize or 5)
        self:Resize()

        Toggle.TextLabel = ToggleLabel
        Toggle.Container = Container
        Toggle.HoverRegion = ToggleRegion
        Toggle.HoverOuter = ToggleOuter
        setmetatable(Toggle, BaseAddons)

        Toggles[Index] = Toggle
        Library:UpdateDependencyBoxes()
        return Toggle
    end

    function Funcs:AddSlider(Index, Info)
        assert(Info.Default, 'AddSlider: Missing default value.')
        assert(Info.Text, 'AddSlider: Missing slider Text.')
        assert(Info.Min, 'AddSlider: Missing minimum value.')
        assert(Info.Max, 'AddSlider: Missing maximum value.')
        assert(Info.Rounding, 'AddSlider: Missing rounding value.')

        local Slider = {
            Value = Info.Default,
            Min = Info.Min,
            Max = Info.Max,
            Rounding = Info.Rounding,
            MaxSize = 232,
            Type = 'Slider',
            Callback = Info.Callback or function(Value) end
        }

        local Container = self.Container

        if not Info.Compact then
            Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 10),
                TextSize = 14,
                Text = Info.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Bottom,
                ZIndex = 5,
                Parent = Container
            })
            self:AddBlank(3)
        end

        local SliderOuter = Library:Create("Frame", {
            Active = true,
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(1, -4, 0, 13),
            ZIndex = 5,
            Parent = Container
        })

        local SliderInner = Library:Create("Frame", {
            Active = true,
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 6,
            Parent = SliderOuter
        })

        local Fill = Library:Create("Frame", {
            BackgroundColor3 = Library.AccentColor,
            BorderColor3 = Library.AccentColorDark,
            Size = UDim2.new(0, 0, 1, 0),
            ZIndex = 7,
            Parent = SliderInner
        })

        local HideBorderRight = Library:Create("Frame", {
            BackgroundColor3 = Library.AccentColor,
            BorderSizePixel = 0,
            Position = UDim2.new(1, 0, 0, 0),
            Size = UDim2.new(0, 1, 1, 0),
            ZIndex = 8,
            Parent = Fill
        })

        local DisplayLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 1, 0),
            TextSize = 14,
            Text = 'Infinite',
            ZIndex = 9,
            Parent = SliderInner
        })

        Library:OnHighlight(SliderOuter, SliderOuter, {BorderColor3 = "AccentColor"}, {BorderColor3 = "Black"})

        if type(Info.Tooltip) == "string" then
            Library:AddToolTip(Info.Tooltip, SliderOuter)
        end

        function Slider:Display()
            local BarWidth = SliderInner.AbsoluteSize.X
            if BarWidth > 0 then
                Slider.MaxSize = BarWidth
            end

            local Prefix, Suffix = Info.Prefix or '', Info.Suffix or ''

            if Info.Compact then
                DisplayLabel.Text = Info.Text .. ': ' .. Prefix .. Slider.Value .. Suffix
            elseif Info.HideMax then
                DisplayLabel.Text = Prefix .. Slider.Value .. Suffix
            else
                DisplayLabel.Text = string.format('%s/%s', Prefix .. Slider.Value .. Suffix, Prefix .. Slider.Max .. Suffix)
            end

            local X = math.ceil(Library:MapValue(Slider.Value, Slider.Min, Slider.Max, 0, Slider.MaxSize))
            if Slider.FillTween then
                Slider.FillTween:Cancel()
            end
            Slider.FillTween = TweenService:Create(Fill, TweenInfo.new(0.02, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, X, 1, 0)})
            Slider.FillTween:Play()

            HideBorderRight.Visible = not (X == Slider.MaxSize or X == 0)
        end

        function Slider:GetValueFromXOffset(X)
            local Value = Library:MapValue(X, 0, Slider.MaxSize, Slider.Min, Slider.Max)
            if Slider.Rounding == 0 then
                return math.floor(Value)
            end
            return tonumber(string.format('%.' .. Slider.Rounding .. 'f', Value))
        end

        function Slider:SetValue(String, Silent)
            local Number = tonumber(String)
            if not Number then
                return
            end

            Number = math.clamp(Number, Slider.Min, Slider.Max)

            local Changed = Slider.Value ~= Number
            Slider.Value = Number
            Slider:Display()

            if not Silent and Changed then
                Library:SafeCallback(Slider.Callback, Slider.Value)
            end
        end

        SliderInner.InputBegan:Connect(function(Input)
            if not IsPressInput(Input) or Library:MouseIsOverOpenedFrame(SliderInner, nil, Input.Position) then
                return
            end

            local ScrollParent = SliderInner:FindFirstAncestorOfClass("ScrollingFrame")
            local WasScrollEnabled = ScrollParent and ScrollParent.ScrollingEnabled
            local IsTouch = Input.UserInputType == Enum.UserInputType.Touch
            local function UpdateFromPosition(Position)
                if not Library.Toggled or not Library:IsInputActive(SliderInner) then
                    return
                end
                Slider.MaxSize = SliderInner.AbsoluteSize.X
                local StartX = Fill.AbsolutePosition.X
                local Value = Slider:GetValueFromXOffset(math.clamp(Position.X - StartX, 0, Slider.MaxSize))
                if Value ~= Slider.Value then
                    Slider.Value = Value
                    Slider:Display()
                    Library:SafeCallback(Slider.Callback, Slider.Value)
                end
            end

            if ScrollParent and IsTouch then
                ScrollParent.ScrollingEnabled = false
            end

            UpdateFromPosition(Input.Position)

            local Changed, Ended
            Changed = UserInputService.InputChanged:Connect(function(Next)
                if (IsTouch and Next ~= Input) or (not IsTouch and Next.UserInputType ~= Enum.UserInputType.MouseMovement) then
                    return
                end
                UpdateFromPosition(Next.Position)
            end)
            Ended = UserInputService.InputEnded:Connect(function(Next)
                if (IsTouch and Next ~= Input) or (not IsTouch and Next.UserInputType ~= Enum.UserInputType.MouseButton1) then
                    return
                end
                Changed:Disconnect()
                Ended:Disconnect()
                UpdateFromPosition(Next.Position)
                if ScrollParent and IsTouch then
                    ScrollParent.ScrollingEnabled = WasScrollEnabled
                end
            end)
        end)

        Slider:Display()
        self:AddBlank(Info.BlankSize or 5)
        self:Resize()

        Options[Index] = Slider
        return Slider
    end

    function Funcs:AddDropdown(Index, Info)
        assert(Info.Values, 'AddDropdown: Missing dropdown value list.')
        assert(Info.AllowNull or Info.Default, 'AddDropdown: Missing default value. Pass `AllowNull` as true if this was intentional.')

        if (not Info.Text) then
            Info.Compact = true
        end

        local Dropdown = {
            Values = Info.Values,
            Value = Info.Multi and {},
            Multi = Info.Multi,
            Type = 'Dropdown',
            Callback = Info.Callback or function(Value) end
        }

        local ListMinWidth = 0
        for _,Value in next, Info.Values do
            ListMinWidth = math.max(ListMinWidth, select(1, Library:GetTextBounds(Value, Library.Font, 14)) + 16)
        end

        local Container = self.Container

        if not Info.Compact then
            Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 10),
                TextSize = 14,
                Text = Info.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Bottom,
                ZIndex = 5,
                Parent = Container
            })

            self:AddBlank(3)
        end

        local DropdownOuter = Library:Create("TextButton", {
            Active = true,
            AutoButtonColor = false,
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderColor3 = Color3.new(0, 0, 0),
            Size = Info.Width and UDim2.new(0, Info.Width, 0, Info.Height or 20) or UDim2.new(1, -4, 0, 20),
            Text = "",
            ZIndex = 5,
            Parent = Info.Parent or Container
        })

        local DropdownInner = Library:Create("Frame", {
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 6,
            Parent = DropdownOuter
        })

        Library:Create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 212, 212))
            }),
            Rotation = 90,
            Parent = DropdownInner
        })

        local DropdownArrow = Library:Create("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -16, 0.5, Info.ArrowShift or 0),
            Size = UDim2.new(0, 12, 0, 12),
            Image = 'http://www.roblox.com/asset/?id=6282522798',
            ZIndex = 8,
            Parent = DropdownInner
        })

        local ItemList = Library:CreateLabel({
            Position = UDim2.new(0, 5, 0, 0),
            Size = UDim2.new(1, -5, 1, 0),
            TextSize = 14,
            Text = '--',
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            ZIndex = 7,
            Parent = DropdownInner
        })

        Library:OnHighlight(DropdownOuter, DropdownOuter, {BorderColor3 = "AccentColor"}, {BorderColor3 = "Black"})

        if type(Info.Tooltip) == "string" then
            Library:AddToolTip(Info.Tooltip, DropdownOuter)
        end

        local MAX_DROPDOWN_ITEMS = 8

        local ListOuter = Library:Create("Frame", {
            Active = true,
            ClipsDescendants = true,
            Name = 'Dropdown',
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderColor3 = Color3.new(0, 0, 0),
            ZIndex = 5000,
            Visible = false,
            Parent = ScreenGui
        })

        local ListItemCount = 0
        local DropdownTween
        local DropdownAnimationVersion = 0
        local IsDropdownOpen = false

        local function GetListViewportSize()
            local ViewportSize = ScreenGui.AbsoluteSize
            if ViewportSize.X <= 0 or ViewportSize.Y <= 0 then
                ViewportSize = Camera.ViewportSize
            end
            return ViewportSize
        end

        local function RecalculateListSize()
            local ViewportSize = GetListViewportSize()
            local Width = math.min(math.max(DropdownOuter.AbsoluteSize.X, ListMinWidth), ViewportSize.X)
            local Height = math.min(math.min(ListItemCount * 20 + 1, MAX_DROPDOWN_ITEMS * 20 + 1), ViewportSize.Y)
            ListOuter.Size = UDim2.fromOffset(Width, Height)
        end

        local function RecalculateListPosition(Force)
            if not ListOuter.Visible and not Force then
                return
            end
            local ViewportSize = GetListViewportSize()
            local AnchorPosition = DropdownOuter.AbsolutePosition
            local AnchorSize = DropdownOuter.AbsoluteSize
            local ListSize = ListOuter.AbsoluteSize
            local X = math.clamp(AnchorPosition.X, 0, math.max(0, ViewportSize.X - ListSize.X))
            local BelowY = AnchorPosition.Y + AnchorSize.Y + 1
            local AboveY = AnchorPosition.Y - ListSize.Y - 1
            local Y

            if BelowY + ListSize.Y <= ViewportSize.Y then
                Y = BelowY
            elseif AboveY >= 0 then
                Y = AboveY
            else
                Y = math.clamp(BelowY, 0, math.max(0, ViewportSize.Y - ListSize.Y))
            end

            ListOuter.Position = UDim2.fromOffset(X, Y)
        end

        RecalculateListSize()
        RecalculateListPosition()

        DropdownOuter:GetPropertyChangedSignal("AbsolutePosition"):Connect(RecalculateListPosition)
        DropdownOuter:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            RecalculateListSize()
            RecalculateListPosition()
        end)

        ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            RecalculateListSize()
            RecalculateListPosition()
        end)

        local ListInner = Library:Create("Frame", {
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 5001,
            Parent = ListOuter
        })

        local Scrolling = Library:Create("ScrollingFrame", {
            Active = true,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 5002,
            Parent = ListInner,
            TopImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png',
            BottomImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png',
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Library.AccentColor,
            ScrollBarImageTransparency = 1
        })

        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 0),
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Scrolling
        })

        function Dropdown:Display()
            local Values = Dropdown.Values
            local Str = ''

            if Info.Multi then
                for _,Value in next, Values do
                    if Dropdown.Value[Value] then
                        Str = Str .. Value .. ', '
                    end
                end

                Str = string.sub(Str, 1, #Str - 2)
            else
                Str = Dropdown.Value or ''
            end

            ItemList.Text = (Str == '' and '--' or Str)
        end

        local Buttons = {}
        function Dropdown:BuildDropdownList()
            local Values = Dropdown.Values
            table.clear(Buttons)

            for _,Element in next, Scrolling:QueryDescendants(">GuiObject") do
                Element:Destroy()
            end

            local Count = 0

            for Index, Value in next, Values do
                local Table = {}
                Count += 1

                local Button = Library:Create("TextButton", {
                    AutoButtonColor = false,
                    BackgroundColor3 = Library.MainColor,
                    BorderColor3 = Library.OutlineColor,
                    BorderMode = Enum.BorderMode.Middle,
                    Size = UDim2.new(1, -1, 0, 20),
                    Text = "",
                    ZIndex = 5003,
                    Active = true,
                    Parent = Scrolling
                })

                local ButtonLabel = Library:CreateLabel({
                    Active = false,
                    Size = UDim2.new(1, -6, 1, 0),
                    Position = UDim2.new(0, 6, 0, 0),
                    TextSize = 14,
                    Text = Value,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 5004,
                    Parent = Button
                })

                Library:OnHighlight(Button, Button, {BorderColor3 = "AccentColor", ZIndex = 5004}, {BorderColor3 = "OutlineColor", ZIndex = 5003})

                local Selected
                function Table:UpdateButton()
                    if Info.Multi then
                        Selected = Dropdown.Value[Value]
                    else
                        Selected = Dropdown.Value == Value
                    end
                    ButtonLabel.TextColor3 = Selected and Library.AccentColor or Library.FontColor
                end

                Button.Activated:Connect(function()
                    local Try = not Selected

                    if Info.Multi or Try or Info.AllowNull then
                        if Info.Multi then
                            Selected = Try
                            if Selected then
                                Dropdown.Value[Value] = true
                            else
                                Dropdown.Value[Value] = nil
                            end
                        else
                            Selected = Try
                            if Selected then
                                Dropdown.Value = Value
                            else
                                Dropdown.Value = nil
                            end

                            for _,OtherButton in next, Buttons do
                                OtherButton:UpdateButton()
                            end
                        end

                        Table:UpdateButton()
                        Dropdown:Display()

                        Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
                        Library:UpdateDependencyBoxes()
                    elseif Info.CallbackOnSameValue then
                        Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
                    end
                end)

                Table:UpdateButton()
                Buttons[Button] = Table
            end

            Dropdown:Display()
            ListItemCount = Count
            Scrolling.CanvasSize = UDim2.fromOffset(0, (Count * 20) + 1)
            RecalculateListSize()
            RecalculateListPosition()
        end

        function Dropdown:OpenDropdown()
            if IsDropdownOpen then
                return
            end

            RecalculateListSize()
            RecalculateListPosition(true)
            local TargetSize = ListOuter.Size
            local TargetPosition = ListOuter.Position
            local TargetX, TargetY = TargetPosition.X.Offset, TargetPosition.Y.Offset

            DropdownAnimationVersion += 1
            if DropdownTween then
                DropdownTween:Cancel()
            end

            Scrolling.ScrollBarImageTransparency = 1
            ListOuter.Size = UDim2.fromOffset(TargetSize.X.Offset, 0)
            ListOuter.Position = UDim2.fromOffset(TargetX, (TargetY < DropdownOuter.AbsolutePosition.Y) and TargetY + TargetSize.Y.Offset or TargetY)
            ListOuter.Visible = true
            Library.OpenedFrames[ListOuter] = DropdownOuter
            IsDropdownOpen = true
            DropdownTween = TweenService:Create(ListOuter, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = TargetSize,
                Position = TargetPosition
            })

            local Version = DropdownAnimationVersion
            DropdownTween.Completed:Connect(function(PlaybackState)
                if Version == DropdownAnimationVersion and PlaybackState == Enum.PlaybackState.Completed then
                    Scrolling.ScrollBarImageTransparency = ListItemCount * 20 + 1 > TargetSize.Y.Offset and 0 or 1
                end
            end)
            DropdownTween:Play()
            TweenGUIProperty(DropdownArrow, "Rotation", 180)
        end

        function Dropdown:CloseDropdown()
            if not IsDropdownOpen then
                return
            end

            IsDropdownOpen = false
            DropdownAnimationVersion += 1
            local Version = DropdownAnimationVersion
            if DropdownTween then
                DropdownTween:Cancel()
            end
            Scrolling.ScrollBarImageTransparency = 1

            local CurrentY = ListOuter.Position.Y.Offset
            DropdownTween = TweenService:Create(ListOuter, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Size = UDim2.fromOffset(ListOuter.Size.X.Offset, 0),
                Position = UDim2.fromOffset(ListOuter.Position.X.Offset, (CurrentY < DropdownOuter.AbsolutePosition.Y) and CurrentY + ListOuter.Size.Y.Offset or CurrentY)
            })
            DropdownTween.Completed:Connect(function(PlaybackState)
                if Version == DropdownAnimationVersion and PlaybackState == Enum.PlaybackState.Completed then
                    ListOuter.Visible = false
                    Library.OpenedFrames[ListOuter] = nil
                    ListOuter.Size = UDim2.fromOffset(ListOuter.Size.X.Offset, 0)
                end
            end)
            DropdownTween:Play()
            TweenGUIProperty(DropdownArrow, "Rotation", 0)
        end

        ListOuter:GetPropertyChangedSignal('Visible'):Connect(function()
            if not ListOuter.Visible and IsDropdownOpen then
                IsDropdownOpen = false
                DropdownAnimationVersion += 1
                if DropdownTween then
                    DropdownTween:Cancel()
                end
                Library.OpenedFrames[ListOuter] = nil
                Scrolling.ScrollBarImageTransparency = 1
                TweenGUIProperty(DropdownArrow, "Rotation", 0)
            end
        end)

        function Dropdown:SetValue(Value, Silent)
            local Changed = false
            if Dropdown.Multi then
                local nTable = {}

                for Index, Selected in next, Value do
                    if Selected and table.find(Dropdown.Values, Index) then
                        nTable[Index] = true
                    end
                end

                local Old = Dropdown.Value or {}
                for _Index in next, nTable do
                    if not Old[_Index] then
                        Changed = true
                        break
                    end
                end

                if not Changed then
                    for _Index in next, Old do
                        if not nTable[_Index] then
                            Changed = true
                            break
                        end
                    end
                end
                Dropdown.Value = nTable
            else
                local NewValue
                if Value and table.find(Dropdown.Values, Value) then
                    NewValue = Value
                elseif Value then
                    NewValue = Dropdown.Value
                end
                Changed = NewValue ~= Dropdown.Value
                Dropdown.Value = NewValue
            end

            for _,Button in next, Buttons do
                Button:UpdateButton()
            end
            Dropdown:Display()

            if not Silent and (Changed or Info.CallbackOnSameValue) then
                Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
            end

            Library:UpdateDependencyBoxes()
        end

        OnClick(DropdownOuter, function(Input)
            if Library:MouseIsOverOpenedFrame(DropdownOuter, nil, Input.Position) then
                return
            end

            if IsDropdownOpen then
                Dropdown:CloseDropdown()
            else
                Dropdown:OpenDropdown()
            end
        end)

        UserInputService.InputBegan:Connect(function(Input)
            if not IsPressInput(Input) or not ListOuter.Visible or not Library:IsInputActive(DropdownOuter) then
                return
            end

            local Position = Input.Position
            local function IsInside(Frame)
                local FramePosition, FrameSize = Frame.AbsolutePosition, Frame.AbsoluteSize
                return Position.X >= FramePosition.X and Position.X <= FramePosition.X + FrameSize.X  and Position.Y >= FramePosition.Y and Position.Y <= FramePosition.Y + FrameSize.Y
            end

            if not IsInside(DropdownOuter) and not IsInside(ListOuter) then
                Dropdown:CloseDropdown()
            end
        end)

        local Default = Info.Default
        if type(Default) == "number" then
            Default = Dropdown.Values[Default]
        end

        if Info.Multi and type(Default) ~= "table" then
            Default = Default and {[Default] = true} or {}
        end

        Dropdown:BuildDropdownList()
        Dropdown:SetValue(Default, true)
        self:AddBlank(Info.BlankSize or 5)
        self:Resize()

        Library:UpdateDependencyBoxes()
        Options[Index] = Dropdown
        Dropdown.Outer = DropdownOuter
        return Dropdown
    end

    function Funcs:AddDependencyBox()
        local Depbox = {Dependencies = {}}
        local Owner = self
        local Holder = Library:Create("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            Visible = false,
            Parent = self.Container
        })

        local Frame = Library:Create("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Visible = true,
            Parent = Holder
        })

        local Layout = Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Frame
        })

        function Depbox:Resize()
            Holder.Size = UDim2.new(1, 0, 0, Layout.AbsoluteContentSize.Y)
            Owner:Resize()
        end

        Layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
            Depbox:Resize()
        end)

        Holder:GetPropertyChangedSignal('Visible'):Connect(function()
            if not Holder.Visible then
                Library:ClosePopups(Holder)
            end
            Depbox:Resize()
        end)

        function Depbox:Update()
            for _,Dependency in next, Depbox.Dependencies do
                local Elem = Dependency[1]
                local Value = Dependency[2]
                local Match = false

                if type(Value) == "table" then
                    Match = table.find(Value, Elem.Value)
                else
                    Match = (Elem.Value == Value)
                end

                if not Match then
                    Holder.Visible = false
                    return
                end
            end

            Holder.Visible = true
        end

        function Depbox:SetupDependencies(Dependencies)
            for _,Dependency in next, Dependencies do
                assert(type(Dependency) == 'table', 'SetupDependencies: Dependency is not of type `table`.')
                assert(Dependency[1], 'SetupDependencies: Dependency is missing element argument.')
                assert(Dependency[2] ~= nil, 'SetupDependencies: Dependency is missing value argument.')
            end

            Depbox.Dependencies = Dependencies
            Depbox:Update()
            return self
        end

        Depbox.Container = Frame
        setmetatable(Depbox, BaseGroupbox)
        table.insert(Library.DependencyBoxes, Depbox)
        return Depbox
    end

    BaseGroupbox.__index = Funcs

    Library.BaseGroupbox = BaseGroupbox
end

do
    Library.NotificationArea = Library:Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0, 40),
        Size = UDim2.new(0, 300, 0, 200),
        ZIndex = 100,
        Parent = ScreenGui
    })

    Library:Create('UIListLayout', {
        Padding = UDim.new(0, 4),
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Library.NotificationArea
    })

    local WatermarkOuter = Library:Create("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        BorderColor3 = Color3.new(0, 0, 0),
        Position = UDim2.new(1, -18, 0, 18),
        Size = UDim2.new(0, 213, 0, 20),
        ZIndex = 400,
        Visible = false,
        Parent = ScreenGui
    })

    local WatermarkInner = Library:Create("Frame", {
        BackgroundColor3 = Library.MainColor,
        BorderColor3 = Library.AccentColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 401,
        Parent = WatermarkOuter
    })

    local InnerFrame = Library:Create("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Position = UDim2.new(0, 1, 0, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = 402,
        Parent = WatermarkInner
    })

    Library:Create("UIGradient", {
        Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Library:GetDarkerColor(Library.MainColor)), ColorSequenceKeypoint.new(1, Library.MainColor)}),
        Rotation = -90,
        Parent = InnerFrame
    })

    local WatermarkLabel = Library:CreateLabel({
        Position = UDim2.new(0, 5, 0, 0),
        Size = UDim2.new(1, -4, 1, 0),
        TextSize = 14,
        Text = "PhantomWare",
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 403,
        Parent = InnerFrame,
    })

    Library.Watermark = WatermarkOuter
    Library.WatermarkText = WatermarkLabel
    Library:MakeDraggable(Library.Watermark)

    local KeybindOuter = Library:Create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        BorderColor3 = Color3.new(0, 0, 0),
        Position = UDim2.new(0, 10, 0.5, 0),
        Size = UDim2.new(0, 210, 0, 20),
        Visible = true,
        ZIndex = 100,
        Parent = ScreenGui,
    })

    local KeybindInner = Library:Create("Frame", {
        BackgroundColor3 = Library.MainColor,
        BorderColor3 = Library.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 101,
        Parent = KeybindOuter,
    })

    Library:Create("Frame", {
        BackgroundColor3 = Library.AccentColor,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 2),
        ZIndex = 102,
        Parent = KeybindInner
    })

    Library:CreateLabel({
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.fromOffset(5, 2),
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "Active Keybind List",
        ZIndex = 104,
        Parent = KeybindInner
    })

    local ActiveKeybindContainer = Library:Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, -20),
        Position = UDim2.new(0, 0, 0, 20),
        ZIndex = 1,
        Parent = KeybindInner
    })

    Library:Create('UIListLayout', {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = ActiveKeybindContainer
    })

    Library:Create('UIPadding', {PaddingLeft = UDim.new(0, 5),  Parent = ActiveKeybindContainer})
    Library.ActiveKeybindFrame = KeybindOuter
    Library.ActiveKeybindContainer = ActiveKeybindContainer
    Library:MakeDraggable(KeybindOuter)
end

function Library:SetWatermark(Text)
    local X, Y = Library:GetTextBounds(Text, Library.Font, 14)
    Library.Watermark.Size = UDim2.new(0, X + 15, 0, (Y * 1.5) + 3)
    Library.Watermark.Visible = true
    Library.WatermarkText.Text = Text
end

Library.WatermarkOptions = {Enabled = false, Color = Color3.fromRGB(255, 255, 255)}
Library.WatermarkState = {Frames = 0, LastUpdate = 0}

function Library:GetPing()
    return math.floor(DataPing:GetValue())
end

function Library:UpdateWatermark()
    local WatermarkOptions = Library.WatermarkOptions
    if not WatermarkOptions.Enabled then
        return
    end

    Library.WatermarkState.Frames += 1
    local Now = os.clock()
    if Now - Library.WatermarkState.LastUpdate >= 0.3 then
        local WatermarkState, FPS = Library.WatermarkState, math.floor(Library.WatermarkState.Frames / (Now - Library.WatermarkState.LastUpdate))
        WatermarkState.Frames, WatermarkState.LastUpdate = 0, Now
        Library.WatermarkText.TextColor3 = WatermarkOptions.Color
        Library:SetWatermark("PhantomWare | " .. FPS .. " fps | " .. Library:GetPing() .. " ms")
    end
end

function Library:Notify(Text, Time)
    local XSize, YSize = Library:GetTextBounds(Text, Library.Font, 14)
    YSize += 7

    local NotifyOuter = Library:Create("Frame", {
        BorderColor3 = Color3.new(0, 0, 0),
        Position = UDim2.new(0, 100, 0, 10),
        Size = UDim2.new(0, 0, 0, YSize),
        ClipsDescendants = true,
        ZIndex = 100,
        Parent = Library.NotificationArea
    })

    local NotifyInner = Library:Create("Frame", {
        BackgroundColor3 = Library.MainColor,
        BorderColor3 = Library.OutlineColor,
        BorderMode = Enum.BorderMode.Inset,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 101,
        Parent = NotifyOuter
    })

    local InnerFrame = Library:Create("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Position = UDim2.new(0, 1, 0, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = 102,
        Parent = NotifyInner
    })

    Library:Create("UIGradient", {
        Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Library:GetDarkerColor(Library.MainColor)), ColorSequenceKeypoint.new(1, Library.MainColor)}),
        Rotation = -90,
        Parent = InnerFrame
    })

    Library:CreateLabel({
        Position = UDim2.new(0, 4, 0, 0),
        Size = UDim2.new(1, -4, 1, 0),
        Text = Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextSize = 14,
        ZIndex = 103,
        Parent = InnerFrame
    })

    Library:Create("Frame", {
        BackgroundColor3 = Library.AccentColor,
        BorderSizePixel = 0,
        Position = UDim2.new(0, -1, 0, -1),
        Size = UDim2.new(0, 3, 1, 2),
        ZIndex = 104,
        Parent = NotifyOuter
    })

    pcall(NotifyOuter.TweenSize, NotifyOuter, UDim2.new(0, XSize + 8 + 4, 0, YSize), 'Out', 'Quad', 0.4, true)
    task.spawn(function()
        task.wait(Time or 5)
        pcall(NotifyOuter.TweenSize, NotifyOuter, UDim2.new(0, 0, 0, YSize), 'Out', 'Quad', 0.4, true)
        task.wait(0.4)
        NotifyOuter:Destroy()
    end)
end

local ConfigKeys = {None = true, MB1 = true, MB2 = true}
for _,Key in ipairs(Enum.KeyCode:GetEnumItems()) do
    ConfigKeys[Key.Name] = true
end

local function ValidateConfig(Data)
    if type(Data) ~= "table" then
        return false, "Invalid configuration data."
    end

    for Flag, Saved in next, Data do
        if type(Flag) ~= "string" or type(Saved) ~= "table" or type(Saved.Type) ~= "string" or Saved.Value == nil then
            return false, "Invalid config entry: " .. tostring(Flag)
        end

        local Option = Toggles[Flag] or Options[Flag]
        if not Option then
            continue
        end

        local Type, Value = Saved.Type, Saved.Value
        local Valid = Type == Option.Type
        if Valid then
            if Type == "Toggle" then
                Valid = type(Value) == "boolean"
            elseif Type == "Slider" then
                Valid = type(Value) == "number" and math.abs(Value) < math.huge
            elseif Type == "Dropdown" then
                if Option.Multi then
                    Valid = type(Value) == "table"
                    if Valid then
                        for Name, Selected in next, Value do
                            if type(Selected) ~= "boolean" or not table.find(Option.Values, Name) then
                                Valid = false
                                break
                            end
                        end
                    end
                else
                    Valid = table.find(Option.Values, Value)
                end
            elseif Type == "KeyPicker" then
                Valid = type(Value) == "string" and ConfigKeys[Value] and (Saved.Mode == nil or table.find(Option.Modes, Saved.Mode))
            elseif Type == "ColorPicker" then
                Valid = type(Value) == "string" and string.match(Value, "^%x%x%x%x%x%x$") and (Saved.Transparency == nil or (type(Saved.Transparency) == "number" and Saved.Transparency >= 0 and Saved.Transparency <= 1))
            else
                Valid = false
            end
        end

        if not Valid then
            return false, "Invalid config value: " .. Flag
        end
    end

    return true
end

function Library:ApplyConfiguration(Data)
    local Valid, Error = ValidateConfig(Data)
    if not Valid then
        return Library:Notify(Error, 3)
    end

    for Flag, Saved in next, Data do
        local Option = Toggles[Flag] or Options[Flag]
        if not Option then
            continue
        end

        if Saved.Type == "ColorPicker" then
            Option:SetValueRGB(Color3.fromHex(Saved.Value), Saved.Transparency)
        elseif Saved.Type == "KeyPicker" then
            Option:SetValue({Saved.Value, Saved.Mode or Option.Mode})
        else
            Option:SetValue(Saved.Value)
        end
    end

    for _,Option in next, Options do
        if Option.Type == "KeyPicker" and Option.SyncToggleState and Option.Mode ~= "Toggle" then
            Option:DoClick()
        end
    end

    return true
end

local function WriteLocalConfig(Name, Data)
    local Success, Encoded = pcall(HttpService.JSONEncode, HttpService, Data)
    if not Success then
        return Library:Notify("Failed to serialize configuration.", 3)
    end

    writefile("NikoletoScripts/PhantomWare/SniperArena/Configs/" .. Name .. ".ns", Encoded)
    return true
end

local function GetAutoload()
    if isfile("NikoletoScripts/PhantomWare/SniperArena/Autoload.ns") then
        local Name = readfile("NikoletoScripts/PhantomWare/SniperArena/Autoload.ns")
        if #Name > 0 then
            return Name
        end
    end
end

local function LoadLocalConfig(Name)
    local Path = "NikoletoScripts/PhantomWare/SniperArena/Configs/" .. Name .. ".ns"
    local Content = isfile(Path) and readfile(Path)
    if not Content then
        return Library:Notify("Config no longer exists.", 3)
    end

    local Success, Data = pcall(HttpService.JSONDecode, HttpService, Content)
    if not Success or type(Data) ~= "table" then
        return Library:Notify("Invalid Configuration Profile: " .. Name, 3)
    end

    if not Library:ApplyConfiguration(Data) then
        return
    end

    Library:Notify("Loaded Configuration Profile: " .. Name, 3)
    return true
end

function Library:BuildUI(UIState, GameData, ExecutorName)
	if CoreGui:FindFirstChild("ns__PhantomWare__Loader") then
		CoreGui.ns__PhantomWare__Loader.LoadedScript:Destroy()
	end

    local AimingTab, VisualsTab, MiscellaneousTab, SettingsTab, ConfigsTab = (function()
        local ActiveTab
        local Outer = Library:Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(550, 600),
            Visible = false,
            ZIndex = 1,
            Parent = ScreenGui
        })

        Library:Create("UICorner", {
            CornerRadius = UDim.new(0, 3),
            Parent = Outer,
        })

        Library:MakeDraggable(Outer, 25)

        local WindowScale = Library:Create("UIScale", {Scale = 1, Parent = Outer})
        local WindowHeight = 600
        local function UpdateWindowSize()
            local Viewport = GetViewportSize()
            local Scale = math.clamp(math.min((Viewport.X - 16) / 550, 1), 0.25, 1)
            WindowScale.Scale = Scale
            WindowHeight = math.clamp((Viewport.Y - 16) / Scale, 180, 600)
            local Tweens = UIPropertyTweens[Outer]
            if Tweens and Tweens.Size then
                Tweens.Size.Tween:Cancel()
                Tweens.Size = nil
            end
            Outer.Size = UDim2.fromOffset(ActiveTab and ActiveTab.Width or 550, WindowHeight)
        end
        ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateWindowSize)
        Camera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateWindowSize)

        local Inner = Library:Create("Frame", {
            BackgroundColor3 = Library.MainColor,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 1, 0, 1),
            Size = UDim2.new(1, -2, 1, -2),
            ZIndex = 1,
            Parent = Outer
        })

        Library:Create("UIStroke", {
            Color = Library.AccentColor,
            Thickness = 1,
            Parent = Inner,
        })

        Library:CreateLabel({
            Position = UDim2.new(0, 7, 0, 0),
            Size = UDim2.new(0, 0, 0, 25),
            Text = "PhantomWare | discord.gg/DsGCKtxxEN" .. (ExecutorName and (" | " .. ExecutorName) or ""),
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 1,
            Parent = Inner
        })

        local MainSectionOuter = Library:Create("Frame", {
            BackgroundColor3 = Library.BackgroundColor,
            BorderColor3 = Library.OutlineColor,
            Position = UDim2.new(0, 8, 0, 25),
            Size = UDim2.new(1, -16, 1, -33),
            ZIndex = 1,
            Parent = Inner
        })

        local MainSectionInner = Library:Create("Frame", {
            BackgroundColor3 = Library.BackgroundColor,
            BorderColor3 = Color3.new(0, 0, 0),
            BorderMode = Enum.BorderMode.Inset,
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 1,
            Parent = MainSectionOuter
        })

        local TabArea = Library:Create("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 8, 0, 8),
            Size = UDim2.new(1, -16, 0, 21),
            ZIndex = 1,
            Parent = MainSectionInner
        })

        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = TabArea
        })

        local TabContainer = Library:Create("Frame", {
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            Position = UDim2.new(0, 8, 0, 30),
            Size = UDim2.new(1, -16, 1, -38),
            ZIndex = 2,
            Parent = MainSectionInner
        })

        local function AddTab(Name, Width)
            local Tab = {}
            Tab.Width = Width or 550
            local TabButtonWidth = Library:GetTextBounds(Name, Library.Font, 16)

            local TabButton = Library:Create("Frame", {
                Active = true,
                BackgroundColor3 = Library.BackgroundColor,
                BorderColor3 = Library.OutlineColor,
                Size = UDim2.new(0, TabButtonWidth + 8, 1, 0),
                ZIndex = 1,
                Parent = TabArea
            })

            Library:CreateLabel({
                Position = UDim2.new(0, 0, 0, 0),
                Size = UDim2.new(1, 0, 1, -1),
                Text = Name,
                ZIndex = 1,
                Parent = TabButton
            })

            local Blocker = Library:Create("Frame", {
                BackgroundColor3 = Library.MainColor,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 0, 1, 0),
                Size = UDim2.new(1, 0, 0, 1),
                Visible = false,
                ZIndex = 3,
                Parent = TabButton
            })

            local TabFrame = Library:Create("Frame", {
                Name = 'TabFrame',
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 0, 0, 0),
                Size = UDim2.new(1, 0, 1, 0),
                Visible = false,
                ZIndex = 2,
                Parent = TabContainer
            })

            local LeftSide = Library:Create("ScrollingFrame", {
                Active = true,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 8 - 1, 0, 8 - 1),
                Size = UDim2.new(0.5, -12 + 2, 1, -18),
                CanvasSize = UDim2.new(0, 0, 0, 0),
                ScrollingDirection = Enum.ScrollingDirection.Y,
                BottomImage = '',
                TopImage = '',
                ScrollBarThickness = 0,
                ZIndex = 2,
                Parent = TabFrame
            })

            local RightSide = Library:Create("ScrollingFrame", {
                Active = true,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Position = UDim2.new(0.5, 4 + 1, 0, 8 - 1),
                Size = UDim2.new(0.5, -12 + 2, 1, -18),
                CanvasSize = UDim2.new(0, 0, 0, 0),
                ScrollingDirection = Enum.ScrollingDirection.Y,
                BottomImage = '',
                TopImage = '',
                ScrollBarThickness = 0,
                ZIndex = 2,
                Parent = TabFrame
            })

            for _,Side in next, {LeftSide, RightSide} do
                local Layout = Library:Create('UIListLayout', {
                    Padding = UDim.new(0, 8),
                    FillDirection = Enum.FillDirection.Vertical,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    Parent = Side
                })
                Layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
                    Side.CanvasSize = UDim2.fromOffset(0, Layout.AbsoluteContentSize.Y)
                end)
            end

            function Tab:ShowTab()
                for Frame in next, Library.OpenedFrames do
                    Frame.Visible = false
                    Library.OpenedFrames[Frame] = nil
                end

                Library.ConfigOverlay.Visible = false

                if ActiveTab then
                    ActiveTab:HideTab()
                end
                ActiveTab = Tab

                TweenGUIProperty(Outer, "Size", UDim2.fromOffset(Tab.Width, WindowHeight))
                Blocker.Visible = true
                TabButton.BackgroundColor3 = Library.MainColor
                TabFrame.Visible = true
                if Tab.OnShow then
                    Tab.OnShow()
                end
            end

            function Tab:HideTab()
                Blocker.Visible = false
                TabButton.BackgroundColor3 = Library.BackgroundColor
                TabFrame.Visible = false
            end

            function Tab:AddGroupbox(Name, Parent)
                local Groupbox = {}

                local BoxOuter = Library:Create("Frame", {
                    BackgroundColor3 = Library.BackgroundColor,
                    BorderColor3 = Library.OutlineColor,
                    BorderMode = Enum.BorderMode.Inset,
                    Size = UDim2.new(1, 0, 0, 507 + 2),
                    ZIndex = 2,
                    Parent = Parent
                })

                local BoxInner = Library:Create("Frame", {
                    BackgroundColor3 = Library.BackgroundColor,
                    BorderColor3 = Color3.new(0, 0, 0),
                    Size = UDim2.new(1, -2, 1, -2),
                    Position = UDim2.new(0, 1, 0, 1),
                    ZIndex = 4,
                    Parent = BoxOuter
                })

                Library:Create("Frame", {
                    BackgroundColor3 = Library.AccentColor,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 2),
                    ZIndex = 5,
                    Parent = BoxInner
                })

                Library:CreateLabel({
                    Size = UDim2.new(1, 0, 0, 18),
                    Position = UDim2.new(0, 4, 0, 2),
                    TextSize = 14,
                    Text = Name,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 5,
                    Parent = BoxInner
                })

                local Container = Library:Create("Frame", {
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 4, 0, 20),
                    Size = UDim2.new(1, -4, 1, -20),
                    ZIndex = 1,
                    Parent = BoxInner
                })

                Library:Create('UIListLayout', {
                    FillDirection = Enum.FillDirection.Vertical,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = Container
                })

                function Groupbox:Resize()
                    local Size = 0

                    for _,Element in next, Groupbox.Container:QueryDescendants(">GuiObject[Visible = true]") do
                        Size = Size + Element.Size.Y.Offset
                    end

                    BoxOuter.Size = UDim2.new(1, 0, 0, 20 + Size + 2 + 2)
                end

                Groupbox.Container = Container
                setmetatable(Groupbox, BaseGroupbox)

                Groupbox:AddBlank(3)
                Groupbox:Resize()

                return Groupbox
            end

            function Tab:AddLeftGroupbox(Name)
                return Tab:AddGroupbox(Name, LeftSide)
            end

            function Tab:AddRightGroupbox(Name)
                return Tab:AddGroupbox(Name, RightSide)
            end

            function Tab:AddTabbox(Parent)
                local Tabbox = {Tabs = {}}

                local BoxOuter = Library:Create("Frame", {
                    BackgroundColor3 = Library.BackgroundColor,
                    BorderColor3 = Library.OutlineColor,
                    BorderMode = Enum.BorderMode.Inset,
                    Size = UDim2.new(1, 0, 0, 0),
                    ZIndex = 2,
                    Parent = Parent
                })

                local BoxInner = Library:Create("Frame", {
                    BackgroundColor3 = Library.BackgroundColor,
                    BorderColor3 = Color3.new(0, 0, 0),
                    Size = UDim2.new(1, -2, 1, -2),
                    Position = UDim2.new(0, 1, 0, 1),
                    ZIndex = 4,
                    Parent = BoxOuter
                })

                Library:Create("Frame", {
                    BackgroundColor3 = Library.AccentColor,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 2),
                    ZIndex = 10,
                    Parent = BoxInner
                })

                local TabboxButtons = Library:Create("Frame", {
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 0, 0, 1),
                    Size = UDim2.new(1, 0, 0, 18),
                    ZIndex = 5,
                    Parent = BoxInner
                })

                Library:Create('UIListLayout', {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Left,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = TabboxButtons
                })

                function Tabbox:AddTab(Name)
                    local Tab = {}

                    local Button = Library:Create("TextButton", {
                        Active = true,
                        AutoButtonColor = false,
                        BackgroundColor3 = Library.MainColor,
                        BorderColor3 = Color3.new(0, 0, 0),
                        Size = UDim2.new(0.5, 0, 1, 0),
                        Text = "",
                        ZIndex = 6,
                        Parent = TabboxButtons
                    })

                    Library:CreateLabel({
                        Size = UDim2.new(1, 0, 1, 0),
                        TextSize = 14,
                        Text = Name,
                        TextXAlignment = Enum.TextXAlignment.Center,
                        ZIndex = 7,
                        Parent = Button
                    })

                    local Block = Library:Create("Frame", {
                        BackgroundColor3 = Library.BackgroundColor,
                        BorderSizePixel = 0,
                        Position = UDim2.new(0, 0, 1, 0),
                        Size = UDim2.new(1, 0, 0, 1),
                        Visible = false,
                        ZIndex = 9,
                        Parent = Button
                    })

                    local Container = Library:Create("Frame", {
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0, 4, 0, 20),
                        Size = UDim2.new(1, -4, 1, -20),
                        ZIndex = 1,
                        Visible = false,
                        Parent = BoxInner
                    })

                    Library:Create('UIListLayout', {
                        FillDirection = Enum.FillDirection.Vertical,
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Parent = Container
                    })

                    function Tab:Show()
                        for _,Tab in next, Tabbox.Tabs do
                            Tab:Hide()
                        end

                        Container.Visible = true
                        Block.Visible = true

                        Button.BackgroundColor3 = Library.BackgroundColor

                        Tab:Resize()
                    end

                    function Tab:Hide()
                        Container.Visible = false
                        Block.Visible = false

                        Button.BackgroundColor3 = Library.MainColor
                    end

                    function Tab:Resize()
                        local TabCount = #Tabbox.Tabs

                        for _,Button in next, TabboxButtons:QueryDescendants(">GuiObject") do
                            Button.Size = UDim2.new(1 / TabCount, 0, 1, 0)
                        end

                        if (not Container.Visible) then
                            return
                        end

                        local Size = 0

                        for _,Element in next, Tab.Container:QueryDescendants(">GuiObject[Visible = true]") do
                            Size = Size + Element.Size.Y.Offset
                        end

                        BoxOuter.Size = UDim2.new(1, 0, 0, 20 + Size + 2 + 2)
                    end

                    OnClick(Button, function(Input)
                        if not Library:MouseIsOverOpenedFrame(Button, nil, Input.Position) then
                            Tab:Show()
                        end
                    end)

                    Tab.Container = Container
                    Tabbox.Tabs[#Tabbox.Tabs + 1] = Tab

                    setmetatable(Tab, BaseGroupbox)

                    Tab:AddBlank(3)
                    Tab:Resize()

                    if #Tabbox.Tabs == 1 then
                        Tab:Show()
                    end

                    return Tab
                end

                return Tabbox
            end

            function Tab:AddLeftTabbox()
                return Tab:AddTabbox(LeftSide)
            end

            OnClick(TabButton, function()
                Tab:ShowTab()
            end)

            if not ActiveTab then
                Tab:ShowTab()
            end

            Tab.Frame = TabFrame
            return Tab
        end

        local ModalElement = Library:Create('TextButton', {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 0, 0, 0),
            Visible = true,
            Text = "",
            Modal = false,
            Parent = ScreenGui
        })

        Library.ConfigOverlay = Library:Create('Frame', {
            Active = true,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 1000,
            Visible = false,
            InputSink = Enum.InputSink.All,
            Parent = ScreenGui
        })

        local TransparencyCache = {}
        local FadeProperties = {
            ImageLabel = {"ImageTransparency", "BackgroundTransparency"},
            TextLabel = {"TextTransparency", "BackgroundTransparency"},
            TextBox = {"TextTransparency", "BackgroundTransparency"},
            TextButton = {"TextTransparency", "BackgroundTransparency"},
            Frame = {"BackgroundTransparency"},
            ScrollingFrame = {"BackgroundTransparency"},
            UIStroke = {"Transparency"},
            ViewportFrame = {"ImageTransparency", "BackgroundTransparency"}
        }
        Outer.DescendantRemoving:Connect(function(Descendant)
            TransparencyCache[Descendant] = nil
        end)
        local Toggled, Fading, CursorTask, FadeInfo = false, false, nil, TweenInfo.new(0.2, Enum.EasingStyle.Linear)
        function Library:Toggle()
            if Fading then
                return
            end

            Fading = true
            Toggled = not Toggled
            ModalElement.Modal = Toggled
            Library.Toggled = Toggled
            if Library.MobileToggleButton then
                Library.MobileToggleButton.Text = Toggled and "Close" or "Menu"
            end
            TweenService:Create(Outer, FadeInfo, {BackgroundTransparency = Toggled and 0 or 1}):Play()

            if Toggled then
                ScreenGui.Enabled = true
                Outer.Visible = true
                UpdateWindowSize()
                if not CursorTask and UserInputService.MouseEnabled and not UserInputService.TouchEnabled then
                    CursorTask = task.spawn(function()
                        local Triangle = Drawing.new("Triangle")
                        Triangle.Thickness = 1
                        Triangle.Filled = true
                        Triangle.Visible = true

                        local Triangle2 = Drawing.new("Triangle")
                        Triangle2.Thickness = 1
                        Triangle2.Filled = false
                        Triangle2.Color = Color3.new(0, 0, 0)
                        Triangle2.Visible = true

                        while Toggled and ScreenGui.Parent do
                            UserInputService.MouseIconEnabled = false

                            local MouseLocation = UserInputService:GetMouseLocation()
                            local X, Y = MouseLocation.X, MouseLocation.Y

                            Triangle.Color = Library.AccentColor

                            Triangle.PointA = MouseLocation
                            Triangle.PointB = Vector2.new(X + 16, Y + 6)
                            Triangle.PointC = Vector2.new(X + 6, Y + 16)

                            Triangle2.PointA = Triangle.PointA
                            Triangle2.PointB = Triangle.PointB
                            Triangle2.PointC = Triangle.PointC

                            PreRender:Wait()
                        end

                        UserInputService.MouseIconEnabled = true
                        CursorTask = nil
                        Triangle:Remove()
                        Triangle2:Remove()
                    end)
                end
            end

            for _,Descendant in Outer:QueryDescendants("ImageLabel, TextLabel, TextBox, TextButton, Frame, ScrollingFrame, UIStroke, ViewportFrame") do
                local Cache = TransparencyCache[Descendant] or {}
                TransparencyCache[Descendant] = Cache

                for _,Property in ipairs(FadeProperties[Descendant.ClassName]) do
                    local Transparency = Property == "BackgroundTransparency" and Descendant:GetAttribute("FadeTransparency")
                    if Transparency then
                        Cache[Property] = Transparency
                    elseif not Cache[Property] or not Toggled then
                        Cache[Property] = Descendant[Property]
                    end

                    local Original = Cache[Property]
                    if Original == 1 then
                        continue
                    end

                    if Toggled then
                        Descendant[Property] = 1
                    end

                    TweenGUIProperty(Descendant, Property, Toggled and Original or 1, FadeInfo)
                end
            end

            task.wait(0.2)
            Outer.Visible = Toggled
            if not Toggled then
                for Frame in next, Library.OpenedFrames do
                    Frame.Visible = false
                    Library.OpenedFrames[Frame] = nil
                end
                Library.ConfigOverlay.Visible = false
            end
            Fading = false
        end

        local AimingTab = AddTab("Aiming")
        local VisualsTab = AddTab("Visuals")
        local MiscellaneousTab = AddTab("Miscellaneous")
        local SettingsTab = AddTab("Settings")
        local ConfigsTab = AddTab("Configs")
        UpdateWindowSize()
        return AimingTab, VisualsTab, MiscellaneousTab, SettingsTab, ConfigsTab
    end)()

    if UserInputService.TouchEnabled then
        ScreenGui.Enabled = true
        local MenuButton = Library:Create("TextButton", {
            Active = true,
            AutoButtonColor = false,
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.AccentColor,
            BorderMode = Enum.BorderMode.Inset,
            Position = UDim2.fromOffset(12, 12),
            Size = UDim2.fromOffset(76, 40),
            Text = "Menu",
            TextColor3 = Library.FontColor,
            TextSize = 16,
            Font = Library.Font,
            ZIndex = 20000,
            Parent = ScreenGui
        })
        Library:ApplyTextStroke(MenuButton)
        MenuButton.Activated:Connect(function()
            Library:Toggle()
        end)
        Library.MobileToggleButton = MenuButton
    end

    local function GetElementFunctions(State)
        local function Toggle(Parent, Flag, Text, Info)
            Info = Info or {}
            Info.Text = Text
            if Info.Default == nil then
                Info.Default = State[Flag]
            end

            local Callback = Info.Callback
            Info.Callback = function(Value)
                State[Flag] = Value
                if Callback then
                    Callback(Value)
                end
            end

            return Parent:AddToggle(Flag, Info)
        end

        local function Slider(Parent, Flag, Text, Min, Max, Rounding, Info)
            Info = Info or {}
            Info.Text = Text
            Info.Min = Min
            Info.Max = Max
            Info.Rounding = Rounding or 0
            if Info.Default == nil then
                Info.Default = State[Flag]
            end

            local Callback = Info.Callback
            Info.Callback = function(Value)
                State[Flag] = Value
                if Callback then
                    Callback(Value)
                end
            end

            return Parent:AddSlider(Flag, Info)
        end

        local function Dropdown(Parent, Flag, Text, Values, Multi, Info)
            Info = Info or {}
            Info.Text = Text
            Info.Values = Values
            Info.Multi = Multi
            if Info.Default == nil then
                Info.Default = State[Flag]
            end

            local Callback = Info.Callback
            Info.Callback = function(Value)
                State[Flag] = Value
                if Callback then
                    Callback(Value)
                end
            end

            return Parent:AddDropdown(Flag, Info)
        end

        local function Color(Parent, Flag, TransparencyFlag, Info)
            Info = Info or {}
            if Info.Default == nil then
                Info.Default = State[Flag]
            end
            if TransparencyFlag then
                Info.Transparency = State[TransparencyFlag]
            end

            local Callback = Info.Callback
            Info.Callback = function(Value, Transparency)
                State[Flag] = Value
                if TransparencyFlag then
                    State[TransparencyFlag] = Transparency
                end
                if Callback then
                    Callback(Value, Transparency)
                end
            end

            return Parent:AddColorPicker(Flag, Info)
        end

        return Toggle, Slider, Dropdown, Color
    end

    local function Build_AimingTab()
        local Aiming_RageBot = AimingTab:AddRightGroupbox("RageBot")
        local Aiming_KnifeAura = AimingTab:AddRightGroupbox("Knife Aura")
        local Aiming_Aimbot = AimingTab:AddLeftGroupbox("Aimbot")
        local Aiming_TriggerBot = AimingTab:AddLeftGroupbox("TriggerBot")
        local State = UIState[1]
        local Toggle, Slider, Dropdown, Color = GetElementFunctions(State)

        local AimbotEnabledToggle = Toggle(Aiming_Aimbot, "Aimbot_Enabled", "Enabled")
        Dropdown(AimbotEnabledToggle, "Aimbot_Type", nil, {"None", "Camera", "Silent"})
        AimbotEnabledToggle:AddKeyPicker("Aimbot_Keybind", {Default = "None", Mode = "Toggle", Text = "Aimbot", SyncToggleState = true})
        Toggle(Aiming_TriggerBot, "Aimbot_TriggerBot", "TriggerBot"):AddKeyPicker("Aimbot_TriggerBotKeybind", {Default = "None", Mode = "Toggle", Text = "Enabled", SyncToggleState = true})
        local TriggerBotDependency = Aiming_TriggerBot:AddDependencyBox():SetupDependencies({{Toggles.Aimbot_TriggerBot, true}})
        Dropdown(TriggerBotDependency, "Aimbot_TriggerBotParts", "Parts", {"Head", "Torso", "Arms", "Legs"}, true)
        Slider(TriggerBotDependency, "Aimbot_TriggerBotReactionDelay", "Reaction Delay", 0, 500, 0, {Suffix = "ms"})
        Slider(TriggerBotDependency, "Aimbot_TriggerBotShotDelay", "Shot Delay", 0, 500, 0, {Suffix = "ms"})

        local AimbotDependencyBox = Aiming_Aimbot:AddDependencyBox():SetupDependencies({{Toggles.Aimbot_Enabled, true}})

        Dropdown(AimbotDependencyBox, "Aimbot_Part", "Part", {"Head", "Torso", "Closest", "Best"})

        AimbotDependencyBox:AddDivider()

        Slider(AimbotDependencyBox:AddDependencyBox():SetupDependencies({{Options.Aimbot_Type, "Camera"}}), "Aimbot_Smoothness", "Smoothness", 1, 10, 1)
        Slider(AimbotDependencyBox:AddDependencyBox():SetupDependencies({{Options.Aimbot_Type, "Silent"}}), "Aimbot_HitChance", "Hit Chance", 0, 100, 0, {Suffix = "%"})

        local AimbotHitScanMenu = Toggle(AimbotDependencyBox, "Aimbot_HitScanning", "Hit Scanning"):AddSettingsMenu("Hit Scanning Settings")
        Dropdown(AimbotHitScanMenu, "Aimbot_HitScanningMode", "Scan Mode", {"Cardinal", "Sphere"})
        Slider(AimbotHitScanMenu, "Aimbot_HitScanningRadius", "Scan Radius", 0.5, 3, 1)

        AimbotDependencyBox:AddDivider()

        Toggle(AimbotDependencyBox, "Aimbot_ForceFieldCheck", "ForceField Check")
        Dropdown(Toggle(AimbotDependencyBox, "Aimbot_WallCheck", "Wall Check"):AddSettingsMenu("Wall Check Settings"), "Aimbot_WallCheckAction", "Action", {"Ignore Target", "Pause Aimbot"})

        AimbotDependencyBox:AddDivider()

        local FOVMenu = Toggle(AimbotDependencyBox, "Aimbot_FOVCircle", "FOV Circle"):AddSettingsMenu("FOV Circle Settings")
        Color(FOVMenu, "Aimbot_FOVCircleColor", nil, {
            Transparency = 1 - State.Aimbot_FOVCircleOpacity,
            Callback = function()
                State.Aimbot_FOVCircleOpacity = 1 - Options.Aimbot_FOVCircleColor.Transparency
            end
        })

        local FilledDependencyBox = FOVMenu:AddDependencyBox()
        Toggle(FilledDependencyBox, "Aimbot_FOVCircleFilled", "Filled", {Callback = function(Value)
            if Value and Toggles.Aimbot_FOVCircleDotted and Toggles.Aimbot_FOVCircleDotted.Value then
                Toggles.Aimbot_FOVCircleDotted:SetValue(false)
            end
        end})

        local OutlineDependencyBox = FOVMenu:AddDependencyBox():SetupDependencies({{Toggles.Aimbot_FOVCircleFilled, false}})
        Toggle(OutlineDependencyBox, "Aimbot_FOVCircleDotted", "Dotted", {Callback = function(Value)
            if Value and Toggles.Aimbot_FOVCircleFilled.Value then
                Toggles.Aimbot_FOVCircleFilled:SetValue(false)
            end
        end})

        FilledDependencyBox:SetupDependencies({{Toggles.Aimbot_FOVCircleDotted, false}})

        Slider(OutlineDependencyBox, "Aimbot_FOVCircleThickness", "Thickness", 1, 5, 1)
        Slider(FOVMenu, "Aimbot_FOVCircleRadius", "Radius", 15, 800, 0)
        local FireMenu = Toggle(FOVMenu, "Aimbot_FOVCircleFireExpansion", "Fire Expansion"):AddSettingsMenu("Fire Expansion Settings")
        Slider(FireMenu, "Aimbot_FOVCircleFireAmount", "Amount", 15, 100, 0)
        Slider(FireMenu, "Aimbot_FOVCircleFireDuration", "Return Duration", 0.05, 1, 2)
        Toggle(FOVMenu, "Aimbot_FOVCircleFollowTarget", "Follow Target")

        Color(Toggle(AimbotDependencyBox, "Aimbot_TargetTracer", "Target Tracer"), "Aimbot_TargetTracerColor", nil, {
            Transparency = 1 - State.Aimbot_TargetTracerOpacity, Callback = function()
                State.Aimbot_TargetTracerOpacity = 1 - Options.Aimbot_TargetTracerColor.Transparency
            end
        })

        Toggle(Aiming_RageBot, "RageBot_Enabled", "Enabled"):AddKeyPicker("RageBot_Keybind", {Default = "None", Mode = "Toggle", Text = "RageBot", SyncToggleState = true})

        local RageBotDependencyBox = Aiming_RageBot:AddDependencyBox():SetupDependencies({{Toggles.RageBot_Enabled, true}})
        Dropdown(RageBotDependencyBox, "RageBot_Part", "Part", {"Head", "Torso", "Best"})

        RageBotDependencyBox:AddDivider()

        local HitScanMenu = Toggle(RageBotDependencyBox, "RageBot_HitScanning", "Hit Scanning"):AddSettingsMenu("Hit Scanning Settings")
        Dropdown(HitScanMenu, "RageBot_HitScanningMode", "Scan Mode", {"Cardinal", "Sphere"})
        Slider(HitScanMenu, "RageBot_HitScanningRadius", "Scan Radius", 0.1, 3, 1)
        Slider(Toggle(HitScanMenu, "RageBot_HitScanningLimit", "Scan Limit"):AddSettingsMenu("Scan Limit Settings"), "RageBot_HitScanningLimitAmount", "Amount", 16, 1024, 0)

        RageBotDependencyBox:AddDivider()
        Toggle(RageBotDependencyBox, "RageBot_BlockShooting", "Block Shooting")
        Toggle(RageBotDependencyBox, "RageBot_SpoofScope", "Spoof Scope")

        local KnifeToggle, KnifeSlider, KnifeDropdown = GetElementFunctions(UIState[3])
        KnifeToggle(Aiming_KnifeAura, "KnifeAura_Enabled", "Knife Aura"):AddKeyPicker("KnifeAura_Keybind", {Default = "None", Mode = "Toggle", Text = "Knife Aura", SyncToggleState = true})
        local KnifeAuraDependency = Aiming_KnifeAura:AddDependencyBox():SetupDependencies({{Toggles.KnifeAura_Enabled, true}})
        KnifeDropdown(KnifeAuraDependency, "KnifeAura_Part", "Part", {"Best", "Head", "Torso"}, nil, {Default = "Best"})
        KnifeSlider(KnifeAuraDependency, "KnifeAura_Range", "Range", 1, 4.5, 1, {Default = 4.5})
        KnifeToggle(KnifeAuraDependency, "KnifeAura_LookAtTarget", "Look At Target")
        KnifeToggle(KnifeAuraDependency, "KnifeAura_Wallbang", "Wallbang")
    end

    local function Build_VisualsTab(State)
        local ESPVisuals = VisualsTab:AddLeftGroupbox("ESP Visuals")
        local Combat = VisualsTab:AddRightGroupbox("Combat")
        local VisualTabs = VisualsTab:AddLeftTabbox()
        local WorldTab = VisualTabs:AddTab("World")
        local ViewModelTab = VisualTabs:AddTab("ViewModel")
        local Toggle, Slider, Dropdown, Color = GetElementFunctions(State)

        local MasterMenu = Toggle(ESPVisuals, "ESPVisuals_MasterSwitch", "Master Switch"):AddSettingsMenu("Master Switch Settings")
        Toggle(MasterMenu, "ESPVisuals_PerformanceMode", "Performance Mode")
        Slider(MasterMenu, "ESPVisuals_MultiPointScale", "Multi Point Raycasting Scale", 2, 10, 0, {Callback = GameData[1]})
        local MasterSwitchDependency = ESPVisuals:AddDivider() or ESPVisuals:AddDependencyBox():SetupDependencies({{Toggles.ESPVisuals_MasterSwitch, true}})

        local Cham = Toggle(MasterSwitchDependency, "ESPVisuals_HighlightChams", "Highlight Chams"):AddSettingsMenu("Cham Settings")
        Color(Cham, "ESPVisuals_HighlightChamColor")
        Dropdown(Cham, "ESPVisuals_HighlightChamRendering", "Rendering", {"Fill", "Outline"}, true)
        Dropdown(Cham, "ESPVisuals_HighlightChamStyle", "Style", {"Solid", "Visible"})
        Color(Cham:AddDependencyBox():SetupDependencies({{Options.ESPVisuals_HighlightChamStyle, "Visible"}}):AddLabel("Visible Color"), "ESPVisuals_HighlightChamVisibleColor")
        Toggle(Cham, "ESPVisuals_HighlightChamOccluded", "Occluded")
        Slider(Cham, "ESPVisuals_HighlightChamTransparency", "Transparency", 0, 1, 2)

        local Boxes = Toggle(MasterSwitchDependency, "ESPVisuals_Boxes", "Boxes"):AddSettingsMenu("Box Settings")
        Color(Boxes, "ESPVisuals_BoxColor", "ESPVisuals_BoxTransparency")
        Dropdown(Boxes, "ESPVisuals_BoxStyle", "Style", {"Full", "Corners"})
        Slider(Boxes, "ESPVisuals_BoxThickness", "Thickness", 1, 2.5, 1)

        local Skeleton = Toggle(MasterSwitchDependency, "ESPVisuals_Skeletons", "Skeletons"):AddSettingsMenu("Skeleton Settings")
        Color(Skeleton, "ESPVisuals_SkeletonColor", "ESPVisuals_SkeletonTransparency")
        Slider(Skeleton, "ESPVisuals_SkeletonThickness", "Thickness", 1, 3.5, 1)
        Toggle(Skeleton, "ESPVisuals_SkeletonHeadDot", "Head Dot")

        local Tags = Toggle(MasterSwitchDependency, "ESPVisuals_ElementTags", "Element Tags"):AddSettingsMenu("Element Tag Settings")
        Color(Tags, "ESPVisuals_ElementTagColor", "ESPVisuals_ElementTagTransparency")
        Dropdown(Tags, "ESPVisuals_ElementTagElements", "Elements", {"Name", "Health", "Distance", "Weapon"}, true)
        Dropdown(Tags, "ESPVisuals_ElementTagPosition", "Position", {"Top", "Bottom", "Left", "Right"})
        Slider(Tags, "ESPVisuals_ElementTagSize", "Size", 8, 20)

        local Health = Toggle(MasterSwitchDependency, "ESPVisuals_Healthbars", "Healthbars"):AddSettingsMenu("Healthbar Settings")
        Dropdown(Health, "ESPVisuals_HealthbarStyle", "Style", {"Solid", "Health"})
        Color(Health, "ESPVisuals_HealthbarColor", "ESPVisuals_HealthbarTransparency")
        Dropdown(Health, "ESPVisuals_HealthbarPosition", "Position", {"Top", "Bottom", "Left", "Right"})
        Slider(Health, "ESPVisuals_HealthbarWidth", "Width", 3, 5, 1)

        local Tracer = Toggle(MasterSwitchDependency, "ESPVisuals_Tracers", "Tracers"):AddSettingsMenu("Tracer Settings")
        Color(Tracer, "ESPVisuals_TracerColor", "ESPVisuals_TracerTransparency")
        Dropdown(Tracer, "ESPVisuals_TracerOrigin", "Origin", {"Top", "Center", "Bottom"})
        Dropdown(Tracer, "ESPVisuals_TracerPart", "Part", {"Head", "Neck", "Torso"})
        Slider(Tracer, "ESPVisuals_TracerThickness", "Thickness", 1, 3, 1)

        local Arrow = Toggle(MasterSwitchDependency, "ESPVisuals_OffscreenArrows", "Offscreen Arrows"):AddSettingsMenu("Offscreen Arrow Settings")
        Color(Arrow, "ESPVisuals_OffscreenArrowColor", "ESPVisuals_OffscreenArrowTransparency")
        Slider(Arrow, "ESPVisuals_OffscreenArrowSize", "Size", 5, 30)
        Slider(Arrow, "ESPVisuals_OffscreenArrowDistance", "Distance", 50, 400)
        Toggle(Arrow, "ESPVisuals_OffscreenArrowFilled", "Filled")

        local LocalBulletTracers_Menu = Toggle(Combat, "Combat_LocalBulletTracers", "Local Bullet Tracers"):AddSettingsMenu("Local Bullet Tracer Settings")
        Color(LocalBulletTracers_Menu, "Combat_LocalBulletTracerColor")
        Dropdown(LocalBulletTracers_Menu, "Combat_LocalBulletTracerType", "Tracer Type", {"Beam", "Wavy Beam"})
        Dropdown(LocalBulletTracers_Menu, "Combat_LocalBulletTracerFadeMode", "Fade Mode", {"Width", "Transparency"})
        Slider(LocalBulletTracers_Menu, "Combat_LocalBulletTracerThickness", "Thickness", 1, 5, 1)
        Slider(LocalBulletTracers_Menu, "Combat_LocalBulletTracerDuration", "Duration", 0.1, 10, 1)

        local EnemyBulletTracers_Menu = Toggle(Combat, "Combat_EnemyBulletTracers", "Enemy Bullet Tracers"):AddSettingsMenu("Enemy Bullet Tracer Settings")
        Color(EnemyBulletTracers_Menu, "Combat_EnemyBulletTracerColor")
        Dropdown(EnemyBulletTracers_Menu, "Combat_EnemyBulletTracerType", "Tracer Type", {"Beam", "Wavy Beam"})
        Dropdown(EnemyBulletTracers_Menu, "Combat_EnemyBulletTracerFadeMode", "Fade Mode", {"Width", "Transparency"})
        Slider(EnemyBulletTracers_Menu, "Combat_EnemyBulletTracerThickness", "Thickness", 1, 5, 1)
        Slider(EnemyBulletTracers_Menu, "Combat_EnemyBulletTracerDuration", "Duration", 0.1, 10, 1)

        local TeamBulletTracers_Menu = Toggle(Combat, "Combat_TeamBulletTracers", "Team Bullet Tracers"):AddSettingsMenu("Team Bullet Tracer Settings")
        Color(TeamBulletTracers_Menu, "Combat_TeamBulletTracerColor")
        Dropdown(TeamBulletTracers_Menu, "Combat_TeamBulletTracerType", "Tracer Type", {"Beam", "Wavy Beam"})
        Dropdown(TeamBulletTracers_Menu, "Combat_TeamBulletTracerFadeMode", "Fade Mode", {"Width", "Transparency"})
        Slider(TeamBulletTracers_Menu, "Combat_TeamBulletTracerThickness", "Thickness", 1, 5, 1)
        Slider(TeamBulletTracers_Menu, "Combat_TeamBulletTracerDuration", "Duration", 0.1, 10, 1)

        Combat:AddDivider()

        local HitParticlesMenu = Toggle(Combat, "Combat_HitParticles", "Hit Particles"):AddSettingsMenu("Hit Particle Settings")
        Dropdown(HitParticlesMenu, "Combat_HitParticleEffect", "Effect", {"Snow", "Sparks", "Embers"})
        Slider(HitParticlesMenu, "Combat_HitParticleAmount", "Amount", 5, 50, 0)
        Slider(HitParticlesMenu, "Combat_HitParticleLifetime", "Lifetime", 0.1, 3, 1, {Suffix = "x"})
        Slider(HitParticlesMenu, "Combat_HitParticleSize", "Size", 0.5, 3, 1, {Suffix = "x"})

        local HitMarkersMenu = Toggle(Combat, "Combat_HitMarkers", "Hit Markers"):AddSettingsMenu("Hit Marker Settings")
        Color(HitMarkersMenu, "Combat_HitMarkerColor")
        Slider(HitMarkersMenu, "Combat_HitMarkerSize", "Size", 4, 30, 0)
        Slider(HitMarkersMenu, "Combat_HitMarkerGap", "Gap", 0, 15, 0)
        Slider(HitMarkersMenu, "Combat_HitMarkerThickness", "Thickness", 1, 5, 1)
        Slider(HitMarkersMenu, "Combat_HitMarkerDuration", "Duration", 0.1, 5, 1)
        Toggle(HitMarkersMenu, "Combat_HitMarkerFadeInOutAnimation", "Fade In/Out Animation")
        Toggle(HitMarkersMenu, "Combat_HitMarkerSpin", "Spin")
        Slider(HitMarkersMenu:AddDependencyBox():SetupDependencies({{Toggles.Combat_HitMarkerSpin, true}}), "Combat_HitMarkerSpinSpeed", "Speed", 1, 5, 0)

        local HitLogsMenu = Toggle(Combat, "HitLogs_Enabled", "Hit Logs"):AddSettingsMenu("Hit Log Settings")
        Toggle(HitLogsMenu, "HitLogs_ShowDamage", "Show Damage")
        Toggle(HitLogsMenu, "HitLogs_ShowDistance", "Show Distance")
        Toggle(HitLogsMenu, "HitLogs_ShowPart", "Show Part")

        local ThirdPersonViewMenu = Toggle(WorldTab, "World_ThirdPersonView", "Third Person View"):AddSettingsMenu("Third Person View Settings")
        ThirdPersonViewMenu:AddKeyPicker("World_ThirdPersonViewKeybind", {Default = "None", Mode = "Toggle", Text = "Third Person View", SyncToggleState = true})
        Slider(ThirdPersonViewMenu, "World_ThirdPersonViewDistance", "Distance", 3, 25, 1)

        local Custom = Toggle(WorldTab, "Lighting_Custom", "Custom Lighting"):AddSettingsMenu("Custom Lighting Settings")
        Color(Custom:AddLabel("Ambient"), "Lighting_Ambient")
        Color(Custom:AddLabel("Outdoor Ambient"), "Lighting_OutdoorAmbient")
        Slider(Custom, "Lighting_ExposureCompensation", "Exposure Compensation", -5, 5, 1)
        Slider(Custom, "Lighting_EnvironmentDiffuseScale", "Diffuse Scale", 0, 1, 1)
        Slider(Custom, "Lighting_EnvironmentSpecularScale", "Specular Scale", 0, 1, 1)
        Slider(Custom, "Lighting_ShadowSoftness", "Shadow Softness", 0, 1, 1)

        local Bloom = Toggle(WorldTab, "Lighting_Bloom", "Bloom Effect"):AddSettingsMenu("Bloom Effect Settings")
        Slider(Bloom, "Lighting_BloomIntensity", "Intensity", 0, 2, 2)
        Slider(Bloom, "Lighting_BloomSize", "Size", 1, 56)
        Slider(Bloom, "Lighting_BloomThreshold", "Threshold", 0, 2, 2)

        local Flashlight = Toggle(WorldTab, "Lighting_Flashlight", "Flashlight"):AddSettingsMenu("Flashlight Settings")
        Color(Flashlight, "Lighting_FlashlightColor")
        Slider(Flashlight, "Lighting_FlashlightBrightness", "Brightness", 0, 10, 1)
        Slider(Flashlight, "Lighting_FlashlightRange", "Range", 0, 60)
        Slider(Flashlight, "Lighting_FlashlightAngle", "Angle", 0, 180)

        for _,Weapon in ipairs({"Weapon", "Glove", "Arm"}) do
            local Prefix = "ViewModel_" .. Weapon .. "Chams"
            local Menu = Toggle(ViewModelTab, Prefix, Weapon .. " Chams"):AddSettingsMenu(Weapon .. " Cham Settings")
            Color(Menu, Prefix .. "Color")
            Dropdown(Menu, Prefix .. "Material", "Material", {"SmoothPlastic", "ForceField", "Glass", "Neon"})
            Slider(Menu:AddDependencyBox():SetupDependencies({{Options[Prefix .. "Material"], {"SmoothPlastic", "Glass", "Neon"}}}), Prefix .. "Transparency", "Transparency", 0, 1, 2)
        end

        ViewModelTab:AddDivider()

        local CustomOffsetMenu = Toggle(ViewModelTab, "ViewModel_CustomOffset", "Custom Offset"):AddSettingsMenu("Offset Settings")
        for _,Axis in ipairs({"X", "Y", "Z"}) do
            Slider(CustomOffsetMenu, "ViewModel_Offset" .. Axis, Axis, -5, 5, 1)
        end

        for _,Axis in ipairs({"Pitch", "Yaw", "Roll"}) do
            Slider(Toggle(ViewModelTab, "ViewModel_Custom" .. Axis, "Custom " .. Axis):AddSettingsMenu(Axis .. " Settings"), "ViewModel_" .. Axis, "Amount", -180, 180)
        end

        Slider(Toggle(ViewModelTab, "ViewModel_WeaponSpin", "Weapon Spin"):AddSettingsMenu("Weapon Spin Settings"), "ViewModel_SpinSpeed", "Speed", 1, 360)
    end

    local function Build_MiscellaneousTab(State)
        local WeaponMods = MiscellaneousTab:AddLeftGroupbox("Weapon Mods")
        local Toggle, Slider, Dropdown, Color = GetElementFunctions(State)
        Toggle(WeaponMods, "WeaponMods_NoWeaponSway", "No Weapon Sway")
        Toggle(WeaponMods, "WeaponMods_NoWalkSway", "No Walk Sway")
        Toggle(WeaponMods, "WeaponMods_InstantAim", "Instant Aim")

        WeaponMods:AddDivider()

        local Muzzle = Toggle(WeaponMods, "WeaponMods_CustomMuzzleFlash", "Custom Muzzle Flash"):AddSettingsMenu("Muzzle Flash Settings")
        Color(Muzzle, "WeaponMods_MuzzleFlashColor")
        Slider(Muzzle, "WeaponMods_MuzzleFlashSize", "Size", 0, 5, 1, {Suffix = "x"})

        local SoundOverride_Groupbox = MiscellaneousTab:AddLeftGroupbox("Sound Override")
        for _,Name in {"Shoot", "Hit"} do
            local Flag = "SoundOverride_" .. Name
            local SoundMenu = Toggle(SoundOverride_Groupbox, Flag, Name):AddSettingsMenu(Name .. " Sound Settings")
            Dropdown(SoundMenu, Flag .. "Sound", "Sound", {"Osu", "MLG", "Bonk", "Rust", "Metal", "Skeet", "Quack", "Katana", "Neverlose", "Undertale", "Jet Set Radio", "TF2 Critical", "TF2 Frying Pan", "TF2 Alternative"}, nil, {CallbackOnSameValue = true, Callback = function()
                GameData[2](Flag)
            end})
            Slider(SoundMenu, Flag .. "Volume", "Volume", 1, 10, 1, {Suffix = "x"})
        end

        local Combat = MiscellaneousTab:AddRightGroupbox("Combat")
        local AntiAimMenu = Toggle(Combat, "Movement_AntiAim", "Anti Aim"):AddSettingsMenu("Anti Aim Settings")
        AntiAimMenu:AddKeyPicker("Movement_AntiAim_Keybind", {Default = "None", Mode = "Toggle", Text = "Anti Aim", SyncToggleState = true})

        local YawMenu = Toggle(AntiAimMenu, "Movement_AntiAim_Yaw", "Yaw"):AddSettingsMenu("Yaw Settings")
        Dropdown(YawMenu, "Movement_AntiAim_YawMode", "Mode", {"Custom - Relative", "Custom - Absolute", "Backwards", "Random"})
        Slider(YawMenu:AddDependencyBox():SetupDependencies({{Options.Movement_AntiAim_YawMode, {"Custom - Relative", "Custom - Absolute"}}}), "Movement_AntiAim_YawAmount", "Amount", -180, 360, 0)

        local PitchMenu = Toggle(AntiAimMenu, "Movement_AntiAim_Pitch", "Pitch"):AddSettingsMenu("Pitch Settings")
        Dropdown(PitchMenu, "Movement_AntiAim_PitchMode", "Mode", {"Custom - Relative", "Custom - Absolute", "Rotate", "Random"})
        Slider(PitchMenu:AddDependencyBox():SetupDependencies({{Options.Movement_AntiAim_PitchMode, {"Custom - Relative", "Custom - Absolute"}}}), "Movement_AntiAim_PitchAmount", "Amount", -180, 180, 0)
        Slider(PitchMenu:AddDependencyBox():SetupDependencies({{Options.Movement_AntiAim_PitchMode, "Rotate"}}), "Movement_AntiAim_PitchSpeed", "Speed", 0, 50, 0)

        Slider(Toggle(AntiAimMenu, "Movement_AntiAim_Jitter", "Jitter"):AddSettingsMenu("Jitter Settings"), "Movement_AntiAim_JitterAmount", "Amount", 0, 360, 0)

        local SpinBotMenu = Toggle(AntiAimMenu, "Movement_AntiAim_Spin", "Spin"):AddSettingsMenu("Spin Settings")
        Dropdown(SpinBotMenu, "Movement_AntiAim_SpinDirection", "Direction", {"Left", "Right"})
        Slider(SpinBotMenu, "Movement_AntiAim_SpinSpeed", "Speed", 1, 1000, 0)

        if hookmetamethod or hook_meta_method then
            local SpeedMenu = Toggle(Combat, "Movement_Speed", "Speed"):AddSettingsMenu("Speed Settings")
            SpeedMenu:AddKeyPicker("Movement_SpeedKeybind", {Default = "None", Mode = "Toggle", Text = "Speed", SyncToggleState = true})
            Slider(SpeedMenu, "Movement_SpeedAmount", "Amount", 0, 50, 0)
        end
    end

    local function Build_SettingsTab()
        local Settings_UserInterface = SettingsTab:AddLeftGroupbox("User Interface")
        Settings_UserInterface:AddToggle("Watermark_Enabled", {Text = "Watermark", Default = false, Callback = function(Value)
            self.WatermarkState.Frames, self.WatermarkState.LastUpdate = 0, os.clock()
            self.WatermarkOptions.Enabled, self.Watermark.Visible = Value, Value
        end}):AddColorPicker("Watermark_Color", {Default = Color3.fromRGB(255, 255, 255), Callback = function(Value)
            self.WatermarkOptions.Color = Value
        end})

        Settings_UserInterface:AddToggle("OptimizedDragging", {Text = "Optimized Dragging", Default = self.OptimizedDragging, Callback = function(Value)
            self.OptimizedDragging = Value
        end})

        Settings_UserInterface:AddToggle("ActiveKeybindList", {Text = "Active Keybind List", Default = true, Callback = function(Value)
            self.ActiveKeybindFrame.Visible = Value
        end})

        Settings_UserInterface:AddLabel("Menu Toggle Keybind"):AddKeyPicker("Inactive4", {Default = "RightShift", Mode = "Toggle", Modes = {"Toggle"}, Text = "Menu Toggle Keybind", NoUI = true, Callback = function(Value)
            if type(Value) == "boolean" then
                self:Toggle()
            end
        end})

        local TeleportService = game:GetService("TeleportService")
        local function Teleport(Function, ...)
            for Index = 1, 5 do
                local Success, Error = pcall(Function, TeleportService, game.PlaceId, ...)
                if Success then
                    return
                end

                if Index == 5 then
                    self:Notify("Teleport failed: " .. tostring(Error), 5)
                end

                task.wait(0.5)
            end
        end

        SettingsTab:AddRightGroupbox("Others"):AddButton({Text = "Server Hop", Func = function()
            Teleport(TeleportService.Teleport, LocalPlayer)
        end}):AddButton({Text = "Rejoin", Func = function()
            Teleport(TeleportService.TeleportToPlaceInstance, game.JobId, LocalPlayer)
        end})
    end

    local function Build_ConfigsTab()
        local Holder = Library:Create("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 8, 0, 8),
            Size = UDim2.new(1, -16, 1, -16),
            ClipsDescendants = true,
            ZIndex = 2,
            Parent = ConfigsTab.Frame
        })

        local RefreshLocalRows

        local function MakeButton(Parent, Text, Position, Size, Callback)
            local Outer = Library:Create("TextButton", {
                AutoButtonColor = false,
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderColor3 = Color3.new(0, 0, 0),
                Position = Position,
                Size = Size,
                Text = "",
                ZIndex = 5,
                Parent = Parent
            })

            local Inner = Library:Create("Frame", {
                BackgroundColor3 = Library.MainColor,
                BorderColor3 = Library.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 6,
                Parent = Outer
            })

            local Label = Library:CreateLabel({
                Size = UDim2.new(1, 0, 1, 0),
                TextSize = 14,
                Text = Text,
                ZIndex = 6,
                Parent = Inner
            })

            Library:OnHighlight(Outer, Outer, {BorderColor3 = "AccentColor"}, {BorderColor3 = "Black"})
            OnClick(Outer, function(Input)
                if Library:MouseIsOverOpenedFrame(Outer, nil, Input.Position) then
                    return
                end
                Callback()
            end)

            return Outer, Label
        end

        local LocalPanel = Library:Create("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 0, 0, 2),
            Size = UDim2.new(1, -4, 1, -10),
            ZIndex = 2,
            Parent = Holder
        })

        local ImportPopup = Library:CreateLocalTextPopup("Import Config - Text may be visually cut off, don't worry it will still import the full config.", "Paste config JSON", "Import", true, function(Text)
            local Success, Data = pcall(HttpService.JSONDecode, HttpService, Text)
            if not Success or string.match(Text, "^%s*(.)") ~= "{" or type(Data) ~= "table" then
                return Library:Notify("Please paste a valid config JSON object.", 3)
            end

            local Valid, Error = ValidateConfig(Data)
            if not Valid then
                return Library:Notify(Error, 3)
            end

            local Number = 1
            while isfile("NikoletoScripts/PhantomWare/SniperArena/Configs/ImportedConfig_" .. Number .. ".ns") do
                Number += 1
            end

            local Name = "ImportedConfig_" .. Number
            if WriteLocalConfig(Name, Data) then
                RefreshLocalRows()
                Library:Notify("Imported Config: " .. Name, 3)
                return true
            end
        end)

        local ImportButton = MakeButton(LocalPanel, "Import", UDim2.new(1, -132, 0, 0), UDim2.new(0, 62, 0, 20), function()
            ImportPopup:Show()
        end)

        local LoadedProfile
        local SelectedLocalName
        local ConfigRows = {}
        local SaveCurrentConfig
        local IsSaveLayoutAnimating = false
        local IsSettingConfigName = false

        local NameBox = Library:Create("TextBox", {
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            Position = UDim2.new(0, 2, 0, 0),
            Size = UDim2.new(1, -252, 0, 20),
            Text = "",
            PlaceholderText = "Config Name",
            ClearTextOnFocus = false,
            TextColor3 = Color3.new(1, 1, 1),
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 5,
            Parent = LocalPanel
        })

        local AutoloadButton, AutoloadToggleLabel = MakeButton(LocalPanel, "Set as autoload", UDim2.new(1, -246, 0, 0), UDim2.new(0, 110, 0, 20), function()
            if not SelectedLocalName then
                return Library:Notify("Select a config first.", 3)
            end

            if GetAutoload() == SelectedLocalName then
                delfile("NikoletoScripts/PhantomWare/SniperArena/Autoload.ns")
                Library:Notify("Removed Configuration Profile from Autoload.", 3)
            else
                writefile("NikoletoScripts/PhantomWare/SniperArena/Autoload.ns", SelectedLocalName)
                Library:Notify("Set " .. SelectedLocalName .. " as Autoload.", 3)
            end

            RefreshLocalRows()
        end)

        local SaveButton, SaveButtonLabel = MakeButton(LocalPanel, "Save", UDim2.new(1, -66, 0, 0), UDim2.new(0, 62, 0, 20), function()
            if not IsSaveLayoutAnimating then
                SaveCurrentConfig()
            end
        end)

        local function PaintAutoloadToggle()
            AutoloadToggleLabel.Text = SelectedLocalName and GetAutoload() == SelectedLocalName and "Remove autoload" or "Set as autoload"
        end

        local function SelectConfig(Name)
            local Previous = ConfigRows[SelectedLocalName]
            if Previous then
                Previous.BorderColor3 = Library.OutlineColor
            end
            SelectedLocalName = Name

            local Row = ConfigRows[Name]
            if Row then
                Row.BorderColor3 = Library.AccentColor
            end

            PaintAutoloadToggle()
        end

        local SaveLayoutTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local SaveButtonTween, NameBoxTween, AutoloadButtonTween, ImportButtonTween
        local IsOverwriteMode = false
        local SaveModeVersion = 0

        local function ResolveOverwriteName()
            local Name = string.gsub(NameBox.Text, "^%s*(.-)%s*$", "%1")
            if #Name <= 0 then
                return
            end

            local ConfigPath = "NikoletoScripts/PhantomWare/SniperArena/Configs/" .. Name .. ".ns"
            if isfile(ConfigPath) then
                local LowerName = string.lower(Name)
                for ExistingName in next, ConfigRows do
                    if string.lower(ExistingName) == LowerName then
                        return ExistingName
                    end
                end
                return Name
            end
        end

        local function UpdateSaveButtonState()
            local ShouldOverwrite = not not ResolveOverwriteName()
            if ShouldOverwrite == IsOverwriteMode then
                return
            end

            IsOverwriteMode = ShouldOverwrite
            SaveModeVersion += 1

            local Version = SaveModeVersion
            IsSaveLayoutAnimating = true

            if SaveButtonTween then
                SaveButtonTween:Cancel()
            end

            if NameBoxTween then
                NameBoxTween:Cancel()
            end

            if AutoloadButtonTween then
                AutoloadButtonTween:Cancel()
            end

            if ImportButtonTween then
                ImportButtonTween:Cancel()
            end

            SaveButtonLabel.Text = ShouldOverwrite and "Overwrite" or "Save"

            SaveButtonTween = TweenService:Create(SaveButton, SaveLayoutTweenInfo, {
                Position = UDim2.new(1, ShouldOverwrite and -90 or -66, 0, 0),
                Size = UDim2.new(0, ShouldOverwrite and 86 or 62, 0, 20)
            })
            NameBoxTween = TweenService:Create(NameBox, SaveLayoutTweenInfo, {
                Size = UDim2.new(1, ShouldOverwrite and -276 or -252, 0, 20)
            })
            AutoloadButtonTween = TweenService:Create(AutoloadButton, SaveLayoutTweenInfo, {
                Position = UDim2.new(1, ShouldOverwrite and -270 or -246, 0, 0)
            })
            ImportButtonTween = TweenService:Create(ImportButton, SaveLayoutTweenInfo, {
                Position = UDim2.new(1, ShouldOverwrite and -156 or -132, 0, 0)
            })
            SaveButtonTween.Completed:Connect(function(PlaybackState)
                if PlaybackState == Enum.PlaybackState.Completed and Version == SaveModeVersion then
                    IsSaveLayoutAnimating = false
                end
            end)
            SaveButtonTween:Play()
            NameBoxTween:Play()
            AutoloadButtonTween:Play()
            ImportButtonTween:Play()
        end

        local function SetConfigName(Name)
            IsSettingConfigName = true
            NameBox.Text = Name
            IsSettingConfigName = false
            UpdateSaveButtonState()
        end

        NameBox:GetPropertyChangedSignal("Text"):Connect(function()
            if IsSettingConfigName then
                return
            end

            local Name = ResolveOverwriteName()
            if SelectedLocalName ~= Name then
                SelectConfig(Name)
            end

            UpdateSaveButtonState()
        end)

        SaveCurrentConfig = function()
            local ExistingName = ResolveOverwriteName()
            local Name = ExistingName or string.gsub(NameBox.Text, "^%s*(.-)%s*$", "%1")
            if #Name <= 0 then
                return Library:Notify("Please enter a config name.", 3)
            end

            if string.match(Name, "[/\\:*?\"<>|%c]") then
                return Library:Notify("Config name contains invalid characters.", 3)
            end

            local Data = {}

            for Flag, Toggle in next, Toggles do
                if type(Toggle) == "table" and Toggle.Value ~= nil and not string.find(string.lower(Flag), "inactive") then
                    Data[Flag] = {Type = "Toggle", Value = Toggle.Value}
                end
            end

            for Flag, Option in next, Options do
                if type(Option) ~= "table" or string.find(string.lower(Flag), "inactive") then
                    continue
                end

                local Type = Option.Type
                if type(Type) ~= "string" then
                    continue
                end

                if Type == "ColorPicker" then
                    if typeof(Option.Value) == "Color3" then
                        Data[Flag] = {Type = Type, Value = Option.Value:ToHex(), Transparency = Option.Transparency}
                    end
                elseif Type == "KeyPicker" then
                    if Option.Value then
                        Data[Flag] = {Type = Type, Value = Option.Value, Mode = Option.Mode}
                    end
                elseif (Type == "Dropdown" or Type == "Slider") and Option.Value ~= nil then
                    Data[Flag] = {Type = Type, Value = Option.Value}
                end
            end

            if WriteLocalConfig(Name, Data) then
                SetConfigName(Name)
                Library:Notify((ExistingName and "Overwrote" or "Saved") .. " Configuration Profile: " .. Name, 3)
                RefreshLocalRows()
            end
        end

        local LocalListBox = Library:Create("Frame", {
            BackgroundColor3 = Library.BackgroundColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Position = UDim2.new(0, 0, 0, 26),
            Size = UDim2.new(1, 0, 1, -34),
            ZIndex = 2,
            Parent = LocalPanel
        })

        local LocalRows = Library:Create("ScrollingFrame", {
            Active = true,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 8, 0, 8),
            Size = UDim2.new(1, -16, 1, -16),
            CanvasSize = UDim2.new(0, 0, 0, 0),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            BottomImage = "",
            TopImage = "",
            ScrollBarThickness = 5,
            ZIndex = 2,
            Parent = LocalListBox
        })

        local LocalRowsLayout = Library:Create("UIListLayout", {
            Padding = UDim.new(0, 4),
            Parent = LocalRows
        })
        LocalRowsLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            LocalRows.CanvasSize = UDim2.fromOffset(0, LocalRowsLayout.AbsoluteContentSize.Y)
        end)

        local RenameSourceName
        local RenamePopup = Library:CreateLocalTextPopup("Rename Config", "New config name", "Rename", false, function(Text)
            local NewName = string.gsub(Text, "^%s*(.-)%s*$", "%1")
            if #NewName <= 0 then
                return Library:Notify("Name must contain at least one character.", 3)
            end

            if NewName == RenameSourceName then
                return true
            end

            if string.match(NewName, "[/\\:*?\"<>|%c]") then
                return Library:Notify("Name contains invalid characters.", 3)
            end

            local OldPath = "NikoletoScripts/PhantomWare/SniperArena/Configs/" .. RenameSourceName .. ".ns"
            local NewPath = "NikoletoScripts/PhantomWare/SniperArena/Configs/" .. NewName .. ".ns"
            if isfile(NewPath) then
                return Library:Notify("A config with that name already exists.", 3)
            end

            if not isfile(OldPath) then
                Library:Notify("Config no longer exists.", 3)
                RefreshLocalRows()
                return true
            end

            writefile(NewPath, readfile(OldPath))
            delfile(OldPath)
            if GetAutoload() == RenameSourceName then
                writefile("NikoletoScripts/PhantomWare/SniperArena/Autoload.ns", NewName)
            end

            if LoadedProfile == RenameSourceName then
                LoadedProfile = NewName
            end

            if SelectedLocalName == RenameSourceName then
                SelectedLocalName = NewName
                SetConfigName(NewName)
            end

            Library:Notify("Renamed config to " .. NewName .. ".", 3)
            UpdateSaveButtonState()
            RefreshLocalRows()
            return true
        end)

        RefreshLocalRows = function()
            for _,Child in next, LocalRows:QueryDescendants(">GuiObject") do
                Child:Destroy()
            end
            table.clear(ConfigRows)

            local Names = {}
            if isfolder("NikoletoScripts/PhantomWare/SniperArena/Configs") then
                for _,FilePath in next, listfiles("NikoletoScripts/PhantomWare/SniperArena/Configs") do
                    local Name = string.match(FilePath, "([^/\\]*)%.ns$")
                    if Name then
                        Names[#Names + 1] = Name
                    end
                end
                table.sort(Names)
            end

            for _,Name in next, Names do
                local Row = Library:Create("TextButton", {
                    Active = true,
                    AutoButtonColor = false,
                    BackgroundColor3 = Library.BackgroundColor,
                    BorderColor3 = Library.OutlineColor,
                    BorderMode = Enum.BorderMode.Inset,
                    Size = UDim2.new(1, -4, 0, 22),
                    Text = "",
                    ZIndex = 3,
                    Parent = LocalRows
                })
                ConfigRows[Name] = Row

                if SelectedLocalName == Name then
                    Row.BorderColor3 = Library.AccentColor
                end

                OnClick(Row, function(Input)
                    if Input.Position.X >= Row.AbsolutePosition.X + Row.AbsoluteSize.X - (setclipboard and 256 or 192) or Library:MouseIsOverOpenedFrame(Row, nil, Input.Position) then
                        return
                    end
                    SelectConfig(SelectedLocalName ~= Name and Name or nil)
                    SetConfigName(SelectedLocalName or "")
                end)

                local NameLabel = Library:CreateLabel({
                    Position = UDim2.new(0, 6, 0, 0),
                    Size = UDim2.new(1, setclipboard and -262 or -198, 1, 0),
                    TextSize = 13,
                    Text = Name,
                    TextWrapped = false,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 4,
                    Parent = Row
                })

                if LoadedProfile == Name then
                    NameLabel.TextColor3 = Library.AccentColor
                end

                MakeButton(Row, "Rename", UDim2.new(1, setclipboard and -256 or -192, 0, 1), UDim2.new(0, 60, 0, 18), function()
                    RenameSourceName = Name
                    RenamePopup.Title.Text = "Rename " .. Name
                    RenamePopup:Show(Name)
                end)

                if setclipboard then
                    MakeButton(Row, "Copy", UDim2.new(1, -192, 0, 1), UDim2.new(0, 60, 0, 18), function()
                        local Path = "NikoletoScripts/PhantomWare/SniperArena/Configs/" .. Name .. ".ns"
                        if isfile(Path) then
                            setclipboard(readfile(Path))
                            Library:Notify("Copied Config: " .. Name, 3)
                        else
                            Library:Notify("Config no longer exists.", 3)
                            RefreshLocalRows()
                        end
                    end)
                end

                MakeButton(Row, "Load", UDim2.new(1, -128, 0, 1), UDim2.new(0, 60, 0, 18), function()
                    if LoadLocalConfig(Name) then
                        LoadedProfile = Name
                        RefreshLocalRows()
                    end
                end)

                MakeButton(Row, "Delete", UDim2.new(1, -64, 0, 1), UDim2.new(0, 60, 0, 18), function()
                    local Path = "NikoletoScripts/PhantomWare/SniperArena/Configs/" .. Name .. ".ns"
                    if isfile(Path) then
                        delfile(Path)
                    end

                    if GetAutoload() == Name then
                        delfile("NikoletoScripts/PhantomWare/SniperArena/Autoload.ns")
                    end

                    if LoadedProfile == Name then
                        LoadedProfile = nil
                    end

                    if SelectedLocalName == Name then
                        SelectedLocalName = nil
                    end

                    Library:Notify("Deleted Config: " .. Name, 3)
                    UpdateSaveButtonState()
                    RefreshLocalRows()
                end)
            end
            PaintAutoloadToggle()
        end

        RefreshLocalRows()

        task.defer(function()
            local Autoload = GetAutoload()
            if Autoload and LoadLocalConfig(Autoload) then
                LoadedProfile = Autoload
                RefreshLocalRows()
            end
        end)
    end

    return Build_AimingTab(), Build_VisualsTab(UIState[2]), Build_MiscellaneousTab(UIState[3]), Build_SettingsTab(), Build_ConfigsTab(), Library:Toggle()
end

return Library
