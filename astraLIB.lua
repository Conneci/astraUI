
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Storage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local SAHUR_ID = "112342985897325"
local ANIME_ID = "129689040592589"

for _, name in ipairs({
    "AstraHook",
    "AstraHookV3",
    "AstraHookMini"
}) do
    local old = PlayerGui:FindFirstChild(name)

    if old then
        old:Destroy()
    end
end

--==================================================
-- COLORS
--==================================================

local RGB = Color3.fromRGB
local U = UDim2.fromOffset

local C = {
    Background = RGB(7, 7, 7),
    Panel = RGB(12, 12, 12),
    Element = RGB(19, 19, 19),
    Border = RGB(35, 35, 35),
    Dark = RGB(5, 5, 5),

    Text = RGB(218, 218, 218),
    Muted = RGB(125, 125, 125),

    Accent = RGB(210, 22, 28)
}

--==================================================
-- SETTINGS
--==================================================

local S = {
    Menu = true,
    Preview = true,

    Box = true,
    Skeleton = false,
    HealthBar = true,
    Names = true,
    Gradient = true,

    Chams = false,
    CustomColors = false,

    Target = true,
    Armor = true,
    ArmorValues = true,
    Damage = true,

    Watermark = true,
    Keybinds = true,

    Animations = true,
    Lock = false,

    Rig = "R15",
    BoxType = "full",
    Pattern = "plasma",

    Rotation = 0,
    Thickness = 1,
    PreviewHP = 85,

    Speed = 40,
    Intensity = 85,

    Scale = 100,
    HUDScale = 100,
    HUDWidth = 210,

    AnimationSpeed = 16,

    Accent = C.Accent,

    BoxColor = RGB(225, 225, 225),
    SkeletonColor = RGB(240, 240, 240),
    NameColor = RGB(225, 225, 225),

    HPColor = RGB(100, 215, 135),
    HPEnd = RGB(225, 60, 65),

    ArmorColor = RGB(130, 165, 220),

    ColorA = RGB(135, 85, 255),
    ColorB = RGB(90, 195, 255)
}

--==================================================
-- KEYBINDS
--==================================================

local FeatureNames = {
    Menu = "menu",
    Preview = "esp preview",

    Box = "box",
    Skeleton = "skeleton",
    HealthBar = "healthbar",
    Names = "names",
    Gradient = "gradient",

    Chams = "chams",
    CustomColors = "custom colors",

    Target = "target hud",
    Armor = "armor viewer",
    ArmorValues = "armor values",
    Damage = "damage effect",

    Watermark = "watermark",
    Keybinds = "keybind list",

    Lock = "lock position",
    Animations = "animations"
}

local FeatureOrder = {
    "Menu",
    "Preview",
    "Box",
    "Skeleton",
    "HealthBar",
    "Names",
    "Gradient",
    "Chams",
    "CustomColors",
    "Target",
    "Armor",
    "ArmorValues",
    "Damage",
    "Watermark",
    "Keybinds",
    "Lock",
    "Animations"
}

local Binds = {}

for _, key in ipairs(FeatureOrder) do
    Binds[key] = {
        Key = nil,
        Mode = "toggle"
    }
end

Binds.Menu.Key = Enum.KeyCode.RightShift
Binds.Target.Key = Enum.KeyCode.T
Binds.Preview.Key = Enum.KeyCode.P
Binds.Keybinds.Key = Enum.KeyCode.K
Binds.Watermark.Key = Enum.KeyCode.U

local Listening = nil
local Held = {}

--==================================================
-- GUI
--==================================================

local GUI = Instance.new("ScreenGui")

GUI.Name = "AstraHook"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = false
GUI.DisplayOrder = 50
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = PlayerGui

local Connections = {}
local Updates = {}

local Refresh
local OpenPicker
local OpenBindMenu
local SetRig
local UpdateBindList
local ResetPositions

local Picker
local BindMenu

local Alive = true

--==================================================
-- HELPERS
--==================================================

local function New(class, props, parent)
    local obj = Instance.new(class)

    for property, value in pairs(props or {}) do
        obj[property] = value
    end

    obj.Parent = parent

    return obj
end

local function Connect(signal, callback)
    local con = signal:Connect(callback)

    table.insert(Connections, con)

    return con
end

GUI.Destroying:Connect(function()
    Alive = false

    for _, con in ipairs(Connections) do
        con:Disconnect()
    end

    table.clear(Connections)
end)

local function Register(callback)
    table.insert(Updates, callback)
    callback()
end

local function Tween(obj, props, duration)
    if not obj or not obj.Parent then
        return
    end

    if not S.Animations then
        for k, v in pairs(props) do
            obj[k] = v
        end

        return
    end

    local speed = S.AnimationSpeed / 16

    TweenService:Create(
        obj,
        TweenInfo.new(
            (duration or 0.14) / speed,
            Enum.EasingStyle.Quad,
            Enum.EasingDirection.Out
        ),
        props
    ):Play()
end

local function Frame(parent, size, pos, color)
    return New("Frame", {
        Size = size,
        Position = pos,
        BackgroundColor3 = color or C.Panel,
        BorderSizePixel = 0
    }, parent)
end

local function Clear(parent, size, pos)
    local obj = Frame(parent, size, pos)

    obj.BackgroundTransparency = 1

    return obj
end

local function Stroke(parent, color)
    return New("UIStroke", {
        Color = color or C.Border,
        Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, parent)
end

local function Panel(parent, size, pos)
    local obj = Frame(parent, size, pos, C.Background)

    Stroke(obj)

    return obj
end

local function Text(parent, value, size, pos, color, fontSize)
    return New("TextLabel", {
        Text = value,

        Size = size,
        Position = pos,

        Font = Enum.Font.Code,
        TextSize = fontSize or 12,

        TextColor3 = color or C.Text,
        TextXAlignment = Enum.TextXAlignment.Left,

        BackgroundTransparency = 1,
        BorderSizePixel = 0,

        TextTruncate = Enum.TextTruncate.AtEnd
    }, parent)
end

local function Center(parent, value, size, pos, color, fontSize)
    local label = Text(
        parent,
        value,
        size,
        pos,
        color,
        fontSize
    )

    label.TextXAlignment = Enum.TextXAlignment.Center

    return label
end

local function Button(parent, value, size, pos)
    return New("TextButton", {
        Size = size,
        Position = pos,

        Text = value,

        TextColor3 = C.Text,
        Font = Enum.Font.Code,
        TextSize = 12,

        BackgroundTransparency = 1,
        BorderSizePixel = 0,

        AutoButtonColor = false
    }, parent)
end

local function Line(parent, y)
    return Frame(
        parent,
        UDim2.new(1, 0, 0, 1),
        U(0, y),
        C.Border
    )
end

local Root = Clear(
    GUI,
    UDim2.fromScale(1, 1),
    U(0, 0)
)

--==================================================
-- DRAG SYSTEM
--==================================================

local ActiveDrag = nil

local function StartDrag(callback)
    ActiveDrag = callback
end

Connect(UIS.InputChanged, function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        if ActiveDrag then
            ActiveDrag(input.Position)
        end
    end
end)

Connect(UIS.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        ActiveDrag = nil
    end
end)

local function Drag(window, handle)
    handle.Active = true

    handle.InputBegan:Connect(function(input)
        if S.Lock then
            return
        end

        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
            return
        end

        local start = input.Position
        local original = window.AbsolutePosition

        StartDrag(function(mouse)
            if S.Lock then
                return
            end

            local delta = mouse - start

            local x = original.X + delta.X
            local y = original.Y + delta.Y

            local screen = Root.AbsoluteSize
            local size = window.AbsoluteSize

            x = math.clamp(
                x,
                0,
                math.max(0, screen.X - size.X)
            )

            y = math.clamp(
                y,
                0,
                math.max(0, screen.Y - size.Y)
            )

            window.Position = U(
                x + size.X * window.AnchorPoint.X,
                y + size.Y * window.AnchorPoint.Y
            )
        end)
    end)
end

--==================================================
-- NOTIFICATIONS
--==================================================

local Notice = Panel(
    Root,
    U(245, 27),
    UDim2.new(0, 12, 1, -45)
)

Notice.Visible = false
Notice.ZIndex = 90

local NoticeAccent = Frame(
    Notice,
    U(2, 27),
    U(0, 0),
    S.Accent
)

local NoticeText = Text(
    Notice,
    "",
    U(230, 27),
    U(9, 0)
)

local NoticeRevision = 0

local function Notify(message)
    NoticeRevision += 1

    local revision = NoticeRevision

    NoticeText.Text = message
    NoticeAccent.BackgroundColor3 = S.Accent

    Notice.Visible = true

    task.delay(2.5, function()
        if Alive and revision == NoticeRevision then
            Notice.Visible = false
        end
    end)
end

--==================================================
-- KEYBIND HELPERS
--==================================================

local function KeyName(key)
    if not key then
        return "None"
    end

    local special = {
        RightShift = "RShift",
        LeftShift = "LShift",

        RightControl = "RCtrl",
        LeftControl = "LCtrl",

        RightAlt = "RAlt",
        LeftAlt = "LAlt",

        MouseButton3 = "MB3",

        Space = "Space"
    }

    return special[key.Name] or key.Name
end

local function ReadKey(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode ~= Enum.KeyCode.Unknown then
            return input.KeyCode
        end
    end

    if input.UserInputType == Enum.UserInputType.MouseButton3 then
        return Enum.UserInputType.MouseButton3
    end

    return nil
end

local function SetFeature(key, value)
    local bind = Binds[key]

    if bind and bind.Mode == "always" then
        S[key] = true
    else
        S[key] = value
    end

    if Refresh then
        Refresh()
    end
end

local function BindButton(parent, key, pos, width)
    local b = Button(
        parent,
        "",
        U(width or 60, 18),
        pos
    )

    b.TextXAlignment = Enum.TextXAlignment.Right
    b.TextSize = 11

    Register(function()
        local bind = Binds[key]

        if Listening == key then
            b.Text = "[...]"
            b.TextColor3 = S.Accent
        else
            b.Text = "[" .. KeyName(bind.Key) .. "]"

            b.TextColor3 = bind.Key
                and C.Text
                or C.Muted
        end
    end)

    b.MouseButton1Click:Connect(function()
        if BindMenu then
            BindMenu.Visible = false
        end

        Listening = key

        if Refresh then
            Refresh()
        end
    end)

    b.MouseButton2Click:Connect(function()
        Listening = nil

        OpenBindMenu(key, b)
    end)

    return b
end

--==================================================
-- MAIN WINDOW
--==================================================

local Holder = Panel(
    Root,
    U(490, 420),
    UDim2.new(0.5, -100, 0.5, 0)
)

Holder.AnchorPoint = Vector2.new(0.5, 0.5)

local MainScale = New("UIScale", {
    Scale = 1
}, Holder)

local Header = Frame(
    Holder,
    U(490, 23),
    U(0, 0),
    C.Background
)

local Title = Text(
    Header,
    "AstraHook",
    U(200, 23),
    U(8, 0),
    C.Text,
    13
)

Drag(Holder, Header)

Line(Holder, 23)

local Tabs = Frame(
    Holder,
    U(490, 29),
    U(0, 24),
    C.Panel
)

Line(Holder, 53)

local Indicator = Frame(
    Tabs,
    U(122, 1),
    U(0, 28),
    S.Accent
)

Indicator.ZIndex = 3

local Pages = {}
local TabButtons = {}

local CurrentTab = "visuals"

local TabNames = {
    "combat",
    "visuals",
    "local",
    "ui"
}

local function SelectTab(name)
    CurrentTab = name

    if Picker then
        Picker.Visible = false
    end

    if BindMenu then
        BindMenu.Visible = false
    end

    Listening = nil

    for i, tabName in ipairs(TabNames) do
        local active = name == tabName

        Pages[tabName].Visible = active

        Tween(TabButtons[tabName], {
            TextColor3 = active and C.Text or C.Muted
        })

        if active then
            Tween(Indicator, {
                Position = U(
                    math.floor((i - 1) * 122.5),
                    28
                ),

                BackgroundColor3 = S.Accent
            })

            local page = Pages[tabName]

            page.Position = U(10, 69)

            Tween(page, {
                Position = U(10, 64)
            }, 0.16)
        end
    end

    if Refresh then
        Refresh()
    end
end

for i, name in ipairs(TabNames) do
    local x = math.floor((i - 1) * 122.5)
    local nextX = math.floor(i * 122.5)

    local b = Button(
        Tabs,
        name,
        U(nextX - x, 28),
        U(x, 0)
    )

    TabButtons[name] = b

    Pages[name] = Clear(
        Holder,
        U(470, 345),
        U(10, 64)
    )

    Pages[name].Visible = false

    if i > 1 then
        Frame(
            Tabs,
            U(1, 29),
            U(x, 0),
            C.Border
        )
    end

    b.MouseButton1Click:Connect(function()
        SelectTab(name)
    end)
end

--==================================================
-- GROUPBOX
--==================================================

local function Group(page, name, right)
    local group = Frame(
        page,
        U(229, 344),
        U(right and 240 or 1, 0),
        C.Panel
    )

    Stroke(group)

    local label = Text(
        group,
        " " .. name .. " ",
        U(#name * 7 + 15, 15),
        U(7, -8),
        C.Text,
        12
    )

    label.BackgroundTransparency = 0
    label.BackgroundColor3 = C.Panel

    return group
end

--==================================================
-- TOGGLE
--==================================================

local function Toggle(parent, title, key, y)
    local row = Clear(
        parent,
        U(207, 19),
        U(11, y)
    )

    local box = Frame(
        row,
        U(11, 11),
        U(0, 4),
        RGB(31, 31, 31)
    )

    local fill = Frame(
        box,
        U(0, 0),
        UDim2.fromScale(0.5, 0.5),
        S.Accent
    )

    fill.AnchorPoint = Vector2.new(0.5, 0.5)

    local label = Text(
        row,
        title,
        U(132, 19),
        U(18, 0)
    )

    local click = Button(
        row,
        "",
        U(148, 19),
        U(0, 0)
    )

    BindButton(
        row,
        key,
        U(148, 0),
        59
    )

    click.MouseButton1Click:Connect(function()
        local bind = Binds[key]

        if bind.Mode == "always" then
            bind.Mode = "toggle"
        elseif bind.Mode == "hold" then
            bind.Mode = "toggle"
        end

        Held[key] = nil

        SetFeature(key, not S[key])
    end)

    click.MouseEnter:Connect(function()
        Tween(label, {
            TextColor3 = RGB(255, 255, 255)
        })
    end)

    click.MouseLeave:Connect(function()
        Tween(label, {
            TextColor3 = S[key] and C.Text or C.Muted
        })
    end)

    Register(function()
        Tween(fill, {
            Size = S[key] and U(11, 11) or U(0, 0),
            BackgroundColor3 = S.Accent
        })

        Tween(label, {
            TextColor3 = S[key] and C.Text or C.Muted
        })
    end)

    return row
end

--==================================================
-- ACTION BUTTON
--==================================================

local function Action(parent, title, y, callback)
    local b = Button(
        parent,
        title,
        U(207, 21),
        U(11, y)
    )

    b.BackgroundTransparency = 0
    b.BackgroundColor3 = C.Element

    local border = Stroke(b)

    b.MouseEnter:Connect(function()
        Tween(border, {
            Color = S.Accent
        })
    end)

    b.MouseLeave:Connect(function()
        Tween(border, {
            Color = C.Border
        })
    end)

    b.MouseButton1Click:Connect(callback)

    return b
end

--==================================================
-- SELECTOR
-- FIXED LEFT / RIGHT BUTTONS
--==================================================

local function Selector(parent, title, key, options, y, callback)
    Text(
        parent,
        title,
        U(207, 16),
        U(11, y),
        C.Text
    )

    local bar = Frame(
        parent,
        U(207, 19),
        U(11, y + 17),
        C.Element
    )

    local left = Button(
        bar,
        "<",
        U(28, 19),
        U(0, 0)
    )

    local right = Button(
        bar,
        ">",
        U(28, 19),
        U(179, 0)
    )

    local value = Button(
        bar,
        "",
        U(151, 19),
        U(28, 0)
    )

    local function Cycle(direction)
        local index = table.find(
            options,
            S[key]
        ) or 1

        index = ((index - 1 + direction) % #options) + 1

        S[key] = options[index]

        value.Text = tostring(S[key])

        if callback then
            callback(S[key])
        end

        if Refresh then
            Refresh()
        end
    end

    left.MouseButton1Click:Connect(function()
        Cycle(-1)
    end)

    right.MouseButton1Click:Connect(function()
        Cycle(1)
    end)

    value.MouseButton1Click:Connect(function()
        Cycle(1)
    end)

    value.MouseButton2Click:Connect(function()
        Cycle(-1)
    end)

    for _, arrow in ipairs({left, right}) do
        arrow.MouseEnter:Connect(function()
            Tween(arrow, {
                TextColor3 = S.Accent
            })
        end)

        arrow.MouseLeave:Connect(function()
            Tween(arrow, {
                TextColor3 = C.Text
            })
        end)
    end

    Register(function()
        value.Text = tostring(S[key])
    end)

    return bar
end

--==================================================
-- SLIDER
--==================================================

local function Slider(
    parent,
    title,
    key,
    minimum,
    maximum,
    y,
    suffix,
    callback,
    width
)
    width = width or 207

    Text(
        parent,
        title,
        U(width, 15),
        U(11, y)
    )

    local bar = Frame(
        parent,
        U(width, 15),
        U(11, y + 17),
        C.Element
    )

    local fill = Frame(
        bar,
        U(0, 15),
        U(0, 0),
        S.Accent
    )

    local value = Center(
        bar,
        "",
        U(width, 15),
        U(0, 0),
        RGB(245, 245, 245),
        11
    )

    value.TextStrokeTransparency = 0.55
    value.TextStrokeColor3 = RGB(0, 0, 0)

    local click = Button(
        bar,
        "",
        U(width, 15),
        U(0, 0)
    )

    local function Draw(animated)
        local percent = math.clamp(
            (S[key] - minimum) / (maximum - minimum),
            0,
            1
        )

        local size = UDim2.new(percent, 0, 1, 0)

        if animated then
            Tween(fill, {
                Size = size,
                BackgroundColor3 = S.Accent
            }, 0.1)
        else
            fill.Size = size
            fill.BackgroundColor3 = S.Accent
        end

        value.Text = tostring(math.round(S[key]))
            .. (suffix or "")
    end

    local function Change(x)
        local percent = math.clamp(
            (x - bar.AbsolutePosition.X)
                / math.max(1, bar.AbsoluteSize.X),
            0,
            1
        )

        S[key] = math.round(
            minimum + (maximum - minimum) * percent
        )

        Draw(false)

        if callback then
            callback(S[key])
        end
    end

    click.MouseButton1Down:Connect(function(x)
        Change(x)

        StartDrag(function(mouse)
            Change(mouse.X)
        end)
    end)

    Register(function()
        Draw(true)
    end)

    return Draw
end

--==================================================
-- COLOR PICKER BUTTON
--==================================================

local function ColorOption(parent, title, key, y)
    Text(
        parent,
        title,
        U(165, 18),
        U(11, y)
    )

    local color = Frame(
        parent,
        U(23, 11),
        U(195, y + 4),
        S[key]
    )

    local click = Button(
        parent,
        "",
        U(207, 18),
        U(11, y)
    )

    click.MouseButton1Click:Connect(function()
        OpenPicker(key, title, click)
    end)

    Register(function()
        color.BackgroundColor3 = S[key]
    end)
end

--==================================================
-- HSV COLOR PICKER
--==================================================

Picker = Panel(
    Root,
    U(203, 220),
    U(0, 0)
)

Picker.Visible = false
Picker.ZIndex = 60

local PickerTitle = Text(
    Picker,
    "color",
    U(165, 23),
    U(8, 0)
)

local PickerClose = Button(
    Picker,
    "x",
    U(22, 22),
    U(179, 0)
)

PickerClose.MouseButton1Click:Connect(function()
    Picker.Visible = false
end)

Line(Picker, 23)

local SV = Frame(
    Picker,
    U(158, 139),
    U(8, 32),
    RGB(255, 0, 0)
)

local White = Frame(
    SV,
    UDim2.fromScale(1, 1),
    U(0, 0),
    RGB(255, 255, 255)
)

New("UIGradient", {
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(1, 1)
    })
}, White)

local Black = Frame(
    SV,
    UDim2.fromScale(1, 1),
    U(0, 0),
    RGB(0, 0, 0)
)

New("UIGradient", {
    Rotation = 90,

    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(1, 0)
    })
}, Black)

local SVMarker = Frame(
    SV,
    U(5, 5),
    U(0, 0),
    RGB(255, 255, 255)
)

SVMarker.AnchorPoint = Vector2.new(0.5, 0.5)

Stroke(SVMarker, RGB(0, 0, 0))

local SVButton = Button(
    SV,
    "",
    UDim2.fromScale(1, 1),
    U(0, 0)
)

local Hue = Frame(
    Picker,
    U(17, 139),
    U(176, 32),
    RGB(255, 255, 255)
)

local hueKeys = {}

for i = 0, 6 do
    table.insert(
        hueKeys,
        ColorSequenceKeypoint.new(
            i / 6,
            Color3.fromHSV(i / 6, 1, 1)
        )
    )
end

New("UIGradient", {
    Rotation = 90,
    Color = ColorSequence.new(hueKeys)
}, Hue)

local HueMarker = Frame(
    Hue,
    U(21, 2),
    U(-2, 0),
    RGB(255, 255, 255)
)

local HueButton = Button(
    Hue,
    "",
    UDim2.fromScale(1, 1),
    U(0, 0)
)

local Hex = New("TextBox", {
    Size = U(110, 24),
    Position = U(8, 183),

    BackgroundColor3 = C.Element,
    BorderSizePixel = 0,

    Font = Enum.Font.Code,
    TextSize = 12,

    TextColor3 = C.Text,
    Text = "#FFFFFF",

    ClearTextOnFocus = false
}, Picker)

local Apply = Button(
    Picker,
    "apply",
    U(67, 24),
    U(126, 183)
)

Apply.BackgroundTransparency = 0
Apply.BackgroundColor3 = C.Element

local ActiveColorKey = nil
local H, Sat, V = 0, 1, 1

local function DrawPicker()
    SV.BackgroundColor3 = Color3.fromHSV(H, 1, 1)

    SVMarker.Position = UDim2.fromScale(
        Sat,
        1 - V
    )

    HueMarker.Position = UDim2.new(
        0, -2,
        H, -1
    )

    local color = Color3.fromHSV(H, Sat, V)

    Hex.Text = "#" .. color:ToHex():upper()
    Apply.TextColor3 = color
end

local function PlacePopup(popup, source)
    local p = source.AbsolutePosition
    local size = Root.AbsoluteSize
    local popupSize = popup.AbsoluteSize

    popup.Position = U(
        math.clamp(
            p.X + source.AbsoluteSize.X,
            0,
            math.max(0, size.X - popupSize.X - 5)
        ),

        math.clamp(
            p.Y,
            0,
            math.max(0, size.Y - popupSize.Y - 5)
        )
    )
end

OpenPicker = function(key, title, source)
    Listening = nil

    if BindMenu then
        BindMenu.Visible = false
    end

    ActiveColorKey = key

    H, Sat, V = S[key]:ToHSV()

    PickerTitle.Text = title
    Picker.Visible = true

    PlacePopup(Picker, source)

    DrawPicker()
end

local function UpdateSV(x, y)
    Sat = math.clamp(
        (x - SV.AbsolutePosition.X) / SV.AbsoluteSize.X,
        0,
        1
    )

    V = 1 - math.clamp(
        (y - SV.AbsolutePosition.Y) / SV.AbsoluteSize.Y,
        0,
        1
    )

    DrawPicker()
end

SVButton.MouseButton1Down:Connect(function(x, y)
    UpdateSV(x, y)

    StartDrag(function(mouse)
        UpdateSV(mouse.X, mouse.Y)
    end)
end)

local function UpdateHue(y)
    H = math.clamp(
        (y - Hue.AbsolutePosition.Y) / Hue.AbsoluteSize.Y,
        0,
        1
    )

    DrawPicker()
end

HueButton.MouseButton1Down:Connect(function(_, y)
    UpdateHue(y)

    StartDrag(function(mouse)
        UpdateHue(mouse.Y)
    end)
end)

local function ReadHex()
    local str = Hex.Text:gsub("#", "")

    if str:match("^%x%x%x%x%x%x$") then
        local success, color = pcall(function()
            return Color3.fromHex(str)
        end)

        if success then
            H, Sat, V = color:ToHSV()
        end
    end

    DrawPicker()
end

Hex.FocusLost:Connect(ReadHex)

Apply.MouseButton1Click:Connect(function()
    if not ActiveColorKey then
        return
    end

    ReadHex()

    S[ActiveColorKey] = Color3.fromHSV(H, Sat, V)

    Picker.Visible = false

    Refresh()
end)

--==================================================
-- BIND MODE POPUP
--==================================================

BindMenu = Panel(
    Root,
    U(120, 96),
    U(0, 0)
)

BindMenu.Visible = false
BindMenu.ZIndex = 65

local ActiveBind = nil

local BindTitle = Text(
    BindMenu,
    "keybind",
    U(94, 21),
    U(7, 0)
)

local BindClose = Button(
    BindMenu,
    "x",
    U(20, 20),
    U(99, 0)
)

BindClose.MouseButton1Click:Connect(function()
    BindMenu.Visible = false
end)

Line(BindMenu, 21)

local ModeButtons = {}

for i, mode in ipairs({
    "toggle",
    "hold",
    "always"
}) do
    local b = Button(
        BindMenu,
        mode,
        U(108, 21),
        U(6, 24 + (i - 1) * 23)
    )

    b.TextXAlignment = Enum.TextXAlignment.Left

    ModeButtons[mode] = b

    b.MouseButton1Click:Connect(function()
        if not ActiveBind then
            return
        end

        if ActiveBind == "Menu" and mode ~= "toggle" then
            Notify("Menu requires toggle mode")
            return
        end

        local bind = Binds[ActiveBind]

        bind.Mode = mode

        Held[ActiveBind] = nil

        if mode == "always" then
            S[ActiveBind] = true
        elseif mode == "hold" then
            S[ActiveBind] = false
        end

        BindMenu.Visible = false

        Refresh()
    end)
end

OpenBindMenu = function(key, source)
    Picker.Visible = false

    ActiveBind = key

    BindTitle.Text = FeatureNames[key]

    for mode, b in pairs(ModeButtons) do
        local selected = Binds[key].Mode == mode

        b.Text = (selected and "  + " or "    ") .. mode

        b.TextColor3 = selected
            and S.Accent
            or C.Text
    end

    BindMenu.Visible = true

    PlacePopup(BindMenu, source)
end

--==================================================
-- WATERMARK
--==================================================

local Watermark = Panel(
    Root,
    U(226, 23),
    U(12, 12)
)

local WatermarkAccent = Frame(
    Watermark,
    UDim2.new(1, 0, 0, 1),
    U(0, 0),
    S.Accent
)

local WatermarkText = Center(
    Watermark,
    "AstraHook | 0 FPS | 0 PING",
    U(226, 23),
    U(0, 0),
    C.Text,
    11
)

Drag(Watermark, Watermark)

local FrameCount = 0
local FrameTime = 0

Connect(RunService.RenderStepped, function(dt)
    FrameCount += 1
    FrameTime += dt

    if FrameTime >= 0.5 then
        local fps = math.round(FrameCount / FrameTime)

        local ping = "--"

        local success, result = pcall(function()
            return Player:GetNetworkPing() * 1000
        end)

        if success then
            ping = tostring(math.round(result))
        end

        WatermarkText.Text = string.format(
            "AstraHook | %d FPS | %s PING",
            fps,
            ping
        )

        FrameCount = 0
        FrameTime = 0
    end
end)

--==================================================
-- DYNAMIC KEYBIND LIST
--==================================================

local KeyWindow = Panel(
    Root,
    U(195, 27),
    UDim2.new(0, 12, 0.38, 0)
)

local KeyHeader = Frame(
    KeyWindow,
    U(195, 23),
    U(0, 0),
    C.Background
)

Text(
    KeyHeader,
    "keybinds",
    U(170, 23),
    U(8, 0)
)

local KeyAccent = Frame(
    KeyWindow,
    UDim2.new(1, 0, 0, 1),
    U(0, 23),
    S.Accent
)

Drag(KeyWindow, KeyHeader)

local KeyRows = {}

for _, key in ipairs(FeatureOrder) do
    local row = Clear(
        KeyWindow,
        U(181, 19),
        U(7, 27)
    )

    row.Visible = false

    local label = Text(
        row,
        FeatureNames[key],
        U(97, 19),
        U(0, 0),
        C.Text,
        11
    )

    local value = Text(
        row,
        "",
        U(84, 19),
        U(97, 0),
        C.Muted,
        11
    )

    value.TextXAlignment = Enum.TextXAlignment.Right

    local click = Button(
        row,
        "",
        U(181, 19),
        U(0, 0)
    )

    click.MouseButton1Click:Connect(function()
        if Binds[key].Mode == "toggle" then
            SetFeature(key, not S[key])
        end
    end)

    KeyRows[key] = {
        Row = row,
        Label = label,
        Value = value
    }
end

UpdateBindList = function()
    local count = 0

    KeyWindow.Visible = S.Keybinds
    KeyAccent.BackgroundColor3 = S.Accent

    for _, key in ipairs(FeatureOrder) do
        local objects = KeyRows[key]
        local bind = Binds[key]

        local visible = key ~= "Menu"
            and key ~= "Keybinds"
            and S[key]
            and (bind.Key ~= nil or bind.Mode == "always")

        if visible then
            local justShown = not objects.Row.Visible

            objects.Row.Visible = true

            objects.Value.Text =
                bind.Mode == "always"
                and "always"
                or "[" .. KeyName(bind.Key) .. "] " .. bind.Mode

            if justShown then
                objects.Label.TextTransparency = 1
                objects.Value.TextTransparency = 1
            end

            Tween(objects.Row, {
                Position = U(7, 27 + count * 19)
            })

            Tween(objects.Label, {
                TextTransparency = 0
            })

            Tween(objects.Value, {
                TextTransparency = 0
            })

            count += 1
        else
            objects.Row.Visible = false
        end
    end

    Tween(KeyWindow, {
        Size = U(195, 30 + count * 19)
    })
end

--==================================================
-- TARGET HUD + ARMOR VIEWER
--==================================================

local TargetHUD = Panel(
    Root,
    U(210, 60),
    UDim2.new(0.5, 0, 1, -80)
)

TargetHUD.AnchorPoint = Vector2.new(0.5, 0.5)

local TargetScale = New("UIScale", {
    Scale = 1
}, TargetHUD)

local TargetName = Text(
    TargetHUD,
    Player.DisplayName,
    UDim2.new(1, -80, 0, 22),
    U(7, 0),
    C.Text,
    12
)

local TargetHealth = Text(
    TargetHUD,
    "100 hp",
    U(67, 22),
    UDim2.new(1, -74, 0, 0),
    C.Text,
    11
)

TargetHealth.TextXAlignment = Enum.TextXAlignment.Right

local HealthBG = Frame(
    TargetHUD,
    UDim2.new(1, -14, 0, 4),
    U(7, 23),
    C.Element
)

local DamageBar = Frame(
    HealthBG,
    UDim2.fromScale(1, 1),
    U(0, 0),
    RGB(200, 200, 200)
)

local HealthFill = Frame(
    HealthBG,
    UDim2.fromScale(1, 1),
    U(0, 0),
    RGB(255, 255, 255)
)

local HealthGradient = New("UIGradient", {
    Color = ColorSequence.new(
        S.HPEnd,
        S.HPColor
    )
}, HealthFill)

local ArmorBG = Frame(
    TargetHUD,
    UDim2.new(1, -14, 0, 3),
    U(7, 32),
    C.Element
)

local ArmorFill = Frame(
    ArmorBG,
    UDim2.fromScale(0, 1),
    U(0, 0),
    S.ArmorColor
)

local ArmorText = Center(
    TargetHUD,
    "--     --     --     --",
    UDim2.new(1, -12, 0, 18),
    U(6, 38),
    C.Muted,
    11
)

Drag(TargetHUD, TargetHUD)

local ArmorAttributes = {
    "HelmetArmor",
    "ChestArmor",
    "LegArmor",
    "BootsArmor"
}

local LastHealth = -1
local LastArmor = -1
local DamageRevision = 0

local function UpdateHUD()
    TargetHUD.Visible = S.Target

    TargetScale.Scale = S.HUDScale / 100

    local height = 34

    if S.Armor then
        height = S.ArmorValues and 60 or 42
    end

    TargetHUD.Size = U(S.HUDWidth, height)

    ArmorBG.Visible = S.Armor
    ArmorText.Visible = S.Armor and S.ArmorValues

    ArmorFill.BackgroundColor3 = S.ArmorColor

    HealthGradient.Enabled = S.Gradient

    HealthGradient.Color = ColorSequence.new(
        S.HPEnd,
        S.HPColor
    )

    HealthFill.BackgroundColor3 = S.Gradient
        and RGB(255, 255, 255)
        or S.HPColor

    DamageBar.Visible = S.Damage

    local char = Player.Character

    local hum = char
        and char:FindFirstChildOfClass("Humanoid")

    local hp = hum and hum.Health or 0
    local maxHP = hum and hum.MaxHealth or 100

    local percent = math.clamp(
        hp / math.max(maxHP, 1),
        0,
        1
    )

    TargetName.Text = Player.DisplayName
    TargetHealth.Text = tostring(math.floor(hp)) .. " hp"

    if LastHealth ~= percent then
        DamageRevision += 1

        local revision = DamageRevision

        Tween(HealthFill, {
            Size = UDim2.fromScale(percent, 1)
        }, 0.16)

        if percent < LastHealth and S.Damage then
            task.delay(0.35, function()
                if Alive and revision == DamageRevision then
                    Tween(DamageBar, {
                        Size = UDim2.fromScale(percent, 1)
                    }, 0.3)
                end
            end)
        else
            DamageBar.Size = UDim2.fromScale(percent, 1)
        end

        LastHealth = percent
    end

    local total = 0
    local values = {}

    for _, name in ipairs(ArmorAttributes) do
        local amount = char and char:GetAttribute(name)

        if amount == nil then
            amount = Player:GetAttribute(name)
        end

        if typeof(amount) == "number" then
            amount = math.clamp(amount, 0, 100)

            total += amount

            table.insert(
                values,
                tostring(math.floor(amount)) .. "%"
            )
        else
            table.insert(values, "--")
        end
    end

    ArmorText.Text = table.concat(values, "    ")

    if LastArmor ~= total then
        LastArmor = total

        Tween(ArmorFill, {
            Size = UDim2.fromScale(total / 400, 1)
        })
    end
end

local HUDTime = 0

Connect(RunService.Heartbeat, function(dt)
    HUDTime += dt

    if HUDTime >= 0.1 then
        HUDTime = 0

        UpdateHUD()
    end
end)

--==================================================
-- ESP PREVIEW WINDOW
--==================================================

local Preview = Panel(
    Root,
    U(185, 354),
    UDim2.new(0.5, 165, 0.5, -177)
)

local PreviewHeader = Frame(
    Preview,
    U(185, 23),
    U(0, 0),
    C.Background
)

Text(
    PreviewHeader,
    "esp preview",
    U(150, 23),
    U(8, 0)
)

local PreviewClose = Button(
    PreviewHeader,
    "x",
    U(22, 22),
    U(162, 0)
)

PreviewClose.MouseButton1Click:Connect(function()
    Binds.Preview.Mode = "toggle"

    SetFeature("Preview", false)
end)

Drag(Preview, PreviewHeader)

Line(Preview, 23)

local PreviewName = Center(
    Preview,
    "username",
    U(175, 18),
    U(5, 29),
    S.NameColor,
    11
)

local View = New("ViewportFrame", {
    Size = U(161, 190),
    Position = U(12, 49),

    BackgroundTransparency = 1,
    BorderSizePixel = 0,

    Ambient = RGB(180, 180, 180),
    LightColor = RGB(255, 255, 255),

    LightDirection = Vector3.new(-1, -1, -1)
}, Preview)

local Camera = New("Camera", {
    FieldOfView = 35
}, View)

View.CurrentCamera = Camera

local World = New("WorldModel", {}, View)

local ModelStatus = Center(
    Preview,
    "loading...",
    U(171, 20),
    U(7, 133),
    C.Muted,
    11
)

--==================================================
-- PREVIEW BOX
--==================================================

local BoxRoot = Clear(
    Preview,
    U(105, 184),
    U(40, 51)
)

local FullBox = Stroke(BoxRoot, S.BoxColor)

local Corners = {}

for i = 1, 8 do
    Corners[i] = Frame(
        BoxRoot,
        U(1, 1),
        U(0, 0),
        S.BoxColor
    )
end

local function UpdateBox()
    local width = 105
    local height = 184

    local t = S.Thickness

    local xLength = 23
    local yLength = 28

    BoxRoot.Visible = S.Box

    FullBox.Enabled = S.BoxType == "full"
    FullBox.Color = S.BoxColor
    FullBox.Thickness = t

    local positions = {
        {0, 0, xLength, t},
        {0, 0, t, yLength},

        {width - xLength, 0, xLength, t},
        {width - t, 0, t, yLength},

        {0, height - t, xLength, t},
        {0, height - yLength, t, yLength},

        {width - xLength, height - t, xLength, t},
        {width - t, height - yLength, t, yLength}
    }

    for i, data in ipairs(positions) do
        local part = Corners[i]

        part.Visible = S.BoxType == "corner"

        part.Position = U(data[1], data[2])
        part.Size = U(data[3], data[4])

        part.BackgroundColor3 = S.BoxColor
    end
end

--==================================================
-- PREVIEW HEALTHBAR
--==================================================

local PreviewHealthBG = Frame(
    Preview,
    U(3, 184),
    U(33, 51),
    RGB(25, 25, 25)
)

local PreviewHealth = Frame(
    PreviewHealthBG,
    UDim2.fromScale(1, 0.85),
    UDim2.fromScale(0, 1),
    RGB(255, 255, 255)
)

PreviewHealth.AnchorPoint = Vector2.new(0, 1)

local PreviewGradient = New("UIGradient", {
    Rotation = 90,

    Color = ColorSequence.new(
        S.HPColor,
        S.HPEnd
    )
}, PreviewHealth)

local function UpdatePreviewHealth()
    PreviewHealthBG.Visible = S.HealthBar

    PreviewGradient.Enabled = S.Gradient

    PreviewGradient.Color = ColorSequence.new(
        S.HPColor,
        S.HPEnd
    )

    PreviewHealth.BackgroundColor3 = S.Gradient
        and RGB(255, 255, 255)
        or S.HPColor

    PreviewHealth.Size = UDim2.fromScale(
        1,
        S.PreviewHP / 100
    )
end

--==================================================
-- PREVIEW SKELETON
--==================================================

local SkeletonRoot = Clear(
    Preview,
    U(185, 240),
    U(0, 0)
)

local Bones = {
    {"Head", "UpperTorso"},
    {"UpperTorso", "LowerTorso"},

    {"UpperTorso", "LeftUpperArm"},
    {"LeftUpperArm", "LeftLowerArm"},
    {"LeftLowerArm", "LeftHand"},

    {"UpperTorso", "RightUpperArm"},
    {"RightUpperArm", "RightLowerArm"},
    {"RightLowerArm", "RightHand"},

    {"LowerTorso", "LeftUpperLeg"},
    {"LeftUpperLeg", "LeftLowerLeg"},
    {"LeftLowerLeg", "LeftFoot"},

    {"LowerTorso", "RightUpperLeg"},
    {"RightUpperLeg", "RightLowerLeg"},
    {"RightLowerLeg", "RightFoot"}
}

local BoneLines = {}

for i = 1, #Bones do
    local bone = Frame(
        SkeletonRoot,
        U(1, 1),
        U(0, 0),
        S.SkeletonColor
    )

    bone.AnchorPoint = Vector2.new(0.5, 0.5)
    bone.Visible = false

    BoneLines[i] = bone
end

local function Project(point)
    local localPoint = Camera.CFrame:PointToObjectSpace(point)

    if localPoint.Z >= -0.01 then
        return nil
    end

    local focal = 190 / (
        2 * math.tan(math.rad(Camera.FieldOfView / 2))
    )

    local x = 92.5 + localPoint.X * focal / -localPoint.Z
    local y = 144 - localPoint.Y * focal / -localPoint.Z

    return Vector2.new(x, y)
end

local function DrawBone(line, a, b)
    local diff = b - a
    local center = (a + b) / 2

    line.Visible = true

    line.Position = U(center.X, center.Y)

    line.Size = U(
        diff.Magnitude,
        math.max(1, S.Thickness)
    )

    line.Rotation = math.deg(
        math.atan2(diff.Y, diff.X)
    )

    line.BackgroundColor3 = S.SkeletonColor
end

--==================================================
-- PREVIEW MODEL SYSTEM
--==================================================

local CurrentModel = nil
local ModelOffset = CFrame.identity

local Parts = {}
local NamedParts = {}

local RigRevision = 0

local function ClearModel()
    if CurrentModel then
        CurrentModel:Destroy()
        CurrentModel = nil
    end

    table.clear(Parts)
    table.clear(NamedParts)

    for _, line in ipairs(BoneLines) do
        line.Visible = false
    end
end

local function FindAsset(name, id)
    local folder = Storage:FindFirstChild("AstraRigs")

    if folder then
        return folder:FindFirstChild(name)
            or folder:FindFirstChild(id)
    end

    return Storage:FindFirstChild(name)
        or Storage:FindFirstChild(id)
end

local function BuildSahur()
    local source = FindAsset("Sahur", SAHUR_ID)

    if not source then
        return nil, "Sahur not imported"
    end

    local handle

    if source:IsA("BasePart") then
        handle = source
    else
        handle = source:FindFirstChild("Handle", true)
            or source:FindFirstChildWhichIsA("MeshPart", true)
            or source:FindFirstChildWhichIsA("BasePart", true)
    end

    if not handle or not handle:IsA("BasePart") then
        return nil, "Sahur handle missing"
    end

    local model = Instance.new("Model")
    model.Name = "Sahur"

    local clone = handle:Clone()

    clone.Name = "Handle"
    clone.Transparency = 0
    clone.Anchored = true
    clone.CanCollide = false

    clone.Parent = model

    model.PrimaryPart = clone

    return model
end

local function BuildAnime()
    local source = FindAsset("Anime", ANIME_ID)

    if not source then
        return nil, "Anime not imported"
    end

    local model

    if source:IsA("Model") then
        model = source:Clone()
    else
        model = Instance.new("Model")

        source:Clone().Parent = model
    end

    model.Name = "Anime"

    if not model:FindFirstChildWhichIsA("BasePart", true) then
        model:Destroy()

        return nil, "Anime has no parts"
    end

    return model
end

local function BuildR15()
    local saved = FindAsset("R15", "R15")

    if saved and saved:IsA("Model") then
        return saved:Clone()
    end

    local description = Instance.new("HumanoidDescription")

    local success, model = pcall(function()
        return Players:CreateHumanoidModelFromDescriptionAsync(
            description,
            Enum.HumanoidRigType.R15
        )
    end)

    description:Destroy()

    if success and model then
        return model
    end

    -- Fallback R15-style mannequin

    local dummy = Instance.new("Model")

    dummy.Name = "R15"

    local function Body(name, position, size)
        local part = Instance.new("Part")

        part.Name = name
        part.Size = size
        part.Position = position

        part.Color = RGB(155, 155, 155)
        part.Material = Enum.Material.SmoothPlastic

        part.Anchored = true
        part.CanCollide = false

        part.Parent = dummy
    end

    Body(
        "Head",
        Vector3.new(0, 2.55, 0),
        Vector3.new(1, 1, 1)
    )

    Body(
        "UpperTorso",
        Vector3.new(0, 1.55, 0),
        Vector3.new(1.7, 1, 0.85)
    )

    Body(
        "LowerTorso",
        Vector3.new(0, 0.65, 0),
        Vector3.new(1.5, 0.8, 0.8)
    )

    for _, side in ipairs({"Left", "Right"}) do
        local direction = side == "Left" and -1 or 1

        local armX = direction * 1.18
        local legX = direction * 0.41

        Body(
            side .. "UpperArm",
            Vector3.new(armX, 1.57, 0),
            Vector3.new(0.58, 0.95, 0.65)
        )

        Body(
            side .. "LowerArm",
            Vector3.new(armX, 0.68, 0),
            Vector3.new(0.55, 0.78, 0.6)
        )

        Body(
            side .. "Hand",
            Vector3.new(armX, 0.05, 0),
            Vector3.new(0.55, 0.46, 0.6)
        )

        Body(
            side .. "UpperLeg",
            Vector3.new(legX, -0.34, 0),
            Vector3.new(0.75, 1.13, 0.75)
        )

        Body(
            side .. "LowerLeg",
            Vector3.new(legX, -1.4, 0),
            Vector3.new(0.7, 0.95, 0.7)
        )

        Body(
            side .. "Foot",
            Vector3.new(legX, -2.12, -0.12),
            Vector3.new(0.72, 0.45, 1)
        )
    end

    return dummy
end

local function RotateModel()
    if not CurrentModel then
        return
    end

    local rotation = CFrame.Angles(
        0,
        math.rad(180 + S.Rotation),
        0
    )

    CurrentModel:PivotTo(rotation * ModelOffset)
end

local function PrepareModel(model)
    for _, obj in ipairs(model:GetDescendants()) do
        if obj:IsA("LuaSourceContainer") then
            obj:Destroy()

        elseif obj:IsA("BasePart") then
            obj.Anchored = true
            obj.CanCollide = false
            obj.CanQuery = false
            obj.CanTouch = false

            obj.CastShadow = false

            NamedParts[obj.Name] = obj

            if obj.Transparency < 1 then
                table.insert(Parts, {
                    Part = obj,
                    Color = obj.Color,
                    Material = obj.Material
                })
            end

        elseif obj:IsA("Highlight")
            or obj:IsA("BillboardGui")
            or obj:IsA("SurfaceGui")
        then
            obj:Destroy()
        end
    end

    local hum = model:FindFirstChildOfClass("Humanoid")

    if hum then
        hum.DisplayDistanceType =
            Enum.HumanoidDisplayDistanceType.None
    end

    model.Parent = World

    local center, size = model:GetBoundingBox()

    ModelOffset = center:ToObjectSpace(model:GetPivot())

    local vertical = math.rad(Camera.FieldOfView / 2)
    local aspect = 161 / 190

    local requiredHeight =
        size.Y / (2 * math.tan(vertical))

    local requiredWidth =
        math.max(size.X, size.Z)
        / (2 * math.tan(vertical) * aspect)

    local distance = math.max(
        requiredHeight,
        requiredWidth,
        0.5
    ) * 1.1 + size.Z * 0.5

    Camera.CFrame = CFrame.lookAt(
        Vector3.new(0, 0, distance),
        Vector3.zero
    )

    CurrentModel = model

    RotateModel()
end

SetRig = function(name)
    S.Rig = name

    RigRevision += 1

    local revision = RigRevision

    ClearModel()

    ModelStatus.Visible = true
    ModelStatus.Text = "loading..."

    task.spawn(function()
        local success, model, reason = pcall(function()
            if name == "Sahur" then
                return BuildSahur()

            elseif name == "Anime" then
                return BuildAnime()

            else
                return BuildR15()
            end
        end)

        if revision ~= RigRevision or not Alive then
            if success and model then
                model:Destroy()
            end

            return
        end

        if not success or not model then
            local message = success
                and (reason or "Model unavailable")
                or "Model loading failed"

            ModelStatus.Text = message
            ModelStatus.Visible = true

            Notify(message)

            if not success then
                warn("[AstraHook]", model)
            end

            return
        end

        local prepared, err = pcall(function()
            PrepareModel(model)
        end)

        if not prepared then
            model:Destroy()

            ClearModel()

            ModelStatus.Text = "Invalid model"
            ModelStatus.Visible = true

            warn("[AstraHook]", err)

            return
        end

        ModelStatus.Visible = false
    end)
end

--==================================================
-- RIG TYPE SELECTOR
--==================================================

Text(
    Preview,
    "type",
    U(160, 16),
    U(11, 247)
)

local RigBar = Frame(
    Preview,
    U(163, 20),
    U(11, 265),
    C.Element
)

local RigBack = Button(
    RigBar,
    "<",
    U(27, 20),
    U(0, 0)
)

local RigForward = Button(
    RigBar,
    ">",
    U(27, 20),
    U(136, 0)
)

local RigValue = Button(
    RigBar,
    "R15",
    U(109, 20),
    U(27, 0)
)

local RigOptions = {
    "R15",
    "Sahur",
    "Anime"
}

local function CycleRig(direction)
    local index = table.find(
        RigOptions,
        S.Rig
    ) or 1

    index = ((index - 1 + direction) % #RigOptions) + 1

    local newRig = RigOptions[index]

    RigValue.Text = newRig

    SetRig(newRig)

    Refresh()
end

RigBack.MouseButton1Click:Connect(function()
    CycleRig(-1)
end)

RigForward.MouseButton1Click:Connect(function()
    CycleRig(1)
end)

RigValue.MouseButton1Click:Connect(function()
    CycleRig(1)
end)

RigValue.MouseButton2Click:Connect(function()
    CycleRig(-1)
end)

--==================================================
-- MANUAL ROTATION
--==================================================

local DrawRotation = Slider(
    Preview,
    "rotation",
    "Rotation",
    0,
    360,
    294,
    "°",
    RotateModel,
    163
)

local RotateArea = Button(
    Preview,
    "",
    U(161, 190),
    U(12, 49)
)

RotateArea.MouseButton1Down:Connect(function(x)
    local startX = x
    local startRotation = S.Rotation

    StartDrag(function(mouse)
        local delta = mouse.X - startX

        S.Rotation = math.round(
            (startRotation + delta * 1.6) % 360
        )

        RotateModel()
        DrawRotation(false)
    end)
end)

local ResetRotation = Button(
    Preview,
    "reset rotation",
    U(163, 17),
    U(11, 331)
)

ResetRotation.TextColor3 = C.Muted
ResetRotation.TextSize = 11

ResetRotation.MouseButton1Click:Connect(function()
    S.Rotation = 0

    RotateModel()
    DrawRotation(true)
end)

--==================================================
-- PREVIEW CHAMS
--==================================================

local Patterns = {
    "flow",
    "galaxy",
    "plasma",
    "aurora",
    "lava",
    "matrix",
    "grid",
    "vapor"
}

local Palettes = {
    flow = {
        RGB(35, 85, 255),
        RGB(140, 225, 255)
    },

    galaxy = {
        RGB(75, 35, 185),
        RGB(225, 75, 235)
    },

    plasma = {
        RGB(140, 70, 255),
        RGB(80, 185, 255)
    },

    aurora = {
        RGB(40, 255, 165),
        RGB(125, 90, 255)
    },

    lava = {
        RGB(200, 25, 0),
        RGB(255, 145, 20)
    },

    matrix = {
        RGB(0, 55, 15),
        RGB(30, 255, 85)
    },

    grid = {
        RGB(55, 75, 165),
        RGB(90, 225, 255)
    },

    vapor = {
        RGB(255, 105, 195),
        RGB(70, 225, 255)
    }
}

local ChamsTime = 0
local ChamsAccumulator = 0

local function PatternValue(pattern, x, y, z, t)
    local result

    if pattern == "flow" then
        result = math.sin(y * 2 + x + t)

    elseif pattern == "galaxy" then
        result = math.sin(
            math.sqrt(x * x + y * y) * 4 - t
        )

    elseif pattern == "plasma" then
        result = (
            math.sin(x * 3 + t)
            + math.sin(y * 3 - t)
            + math.cos(z * 2 + t)
        ) / 3

    elseif pattern == "aurora" then
        result = math.sin(
            y * 2 + math.sin(x * 3 + t) * 2 + t
        )

    elseif pattern == "lava" then
        result = math.noise(
            x * 0.8,
            y * 0.7 - t * 0.35,
            z + t * 0.1
        ) * 2

    elseif pattern == "matrix" then
        result = math.sin(
            y * 5 - t * 3
            + math.floor(x * 3) * 2
        )

    elseif pattern == "grid" then
        result = math.cos(x * 5 + t)
            * math.sin(y * 5 + t)

    elseif pattern == "vapor" then
        result = math.sin(
            y * 1.5 + x * 1.5 + t
        )

    else
        result = 0
    end

    return math.clamp(
        result * 0.5 + 0.5,
        0,
        1
    )
end

local function UpdateChams()
    local palette = Palettes[S.Pattern]
        or Palettes.plasma

    local a = S.CustomColors
        and S.ColorA
        or palette[1]

    local b = S.CustomColors
        and S.ColorB
        or palette[2]

    for _, info in ipairs(Parts) do
        local part = info.Part

        if not part.Parent then
            continue
        end

        if S.Chams then
            local p = part.Position

            local amount = PatternValue(
                S.Pattern,
                p.X,
                p.Y,
                p.Z,
                ChamsTime
            )

            local color = a:Lerp(b, amount)

            part.Color = info.Color:Lerp(
                color,
                S.Intensity / 100
            )

            part.Material = Enum.Material.SmoothPlastic
        else
            part.Color = info.Color
            part.Material = info.Material
        end
    end
end

local function UpdateSkeleton()
    SkeletonRoot.Visible = S.Skeleton

    if not S.Skeleton then
        return
    end

    for i, pair in ipairs(Bones) do
        local startPart = NamedParts[pair[1]]
        local endPart = NamedParts[pair[2]]

        local line = BoneLines[i]

        line.Visible = false

        if startPart and endPart then
            local a = Project(startPart.Position)
            local b = Project(endPart.Position)

            if a and b then
                DrawBone(line, a, b)
            end
        end
    end
end

Connect(RunService.RenderStepped, function(dt)
    if not Preview.Visible or not CurrentModel then
        return
    end

    ChamsAccumulator += dt

    if ChamsAccumulator >= 1 / 30 then
        ChamsTime += ChamsAccumulator * S.Speed / 20

        ChamsAccumulator = 0

        UpdateChams()
        UpdateSkeleton()
    end
end)

--==================================================
-- COMBAT PAGE
--==================================================

local CombatLeft = Group(
    Pages.combat,
    "target hud",
    false
)

local CombatRight = Group(
    Pages.combat,
    "armor viewer",
    true
)

Toggle(
    CombatLeft,
    "enabled",
    "Target",
    14
)

Toggle(
    CombatLeft,
    "gradient",
    "Gradient",
    37
)

Toggle(
    CombatLeft,
    "damage effect",
    "Damage",
    60
)

Slider(
    CombatLeft,
    "width",
    "HUDWidth",
    150,
    300,
    88,
    "px",
    UpdateHUD
)

Slider(
    CombatLeft,
    "scale",
    "HUDScale",
    70,
    140,
    130,
    "%",
    UpdateHUD
)

ColorOption(
    CombatLeft,
    "health color",
    "HPColor",
    177
)

ColorOption(
    CombatLeft,
    "low health color",
    "HPEnd",
    202
)

Action(
    CombatLeft,
    "reset hud position",
    246,
    function()
        TargetHUD.Position = UDim2.new(
            0.5, 0,
            1, -80
        )
    end
)

Action(
    CombatLeft,
    "reset hud size",
    277,
    function()
        S.HUDWidth = 210
        S.HUDScale = 100

        Refresh()
    end
)

Toggle(
    CombatRight,
    "enabled",
    "Armor",
    14
)

Toggle(
    CombatRight,
    "durability values",
    "ArmorValues",
    37
)

ColorOption(
    CombatRight,
    "armor color",
    "ArmorColor",
    66
)

Line(CombatRight, 98)

Text(
    CombatRight,
    "armor information",
    U(207, 18),
    U(11, 108),
    C.Muted
)

local ArmorDetails = {}

for i, name in ipairs({
    "helmet",
    "chest",
    "legs",
    "boots"
}) do
    local y = 133 + (i - 1) * 24

    Text(
        CombatRight,
        name,
        U(130, 18),
        U(11, y),
        C.Text
    )

    local amount = Text(
        CombatRight,
        "--",
        U(65, 18),
        U(153, y),
        C.Muted
    )

    amount.TextXAlignment = Enum.TextXAlignment.Right

    ArmorDetails[i] = amount
end

local ArmorInfoTime = 0

Connect(RunService.Heartbeat, function(dt)
    ArmorInfoTime += dt

    if ArmorInfoTime < 0.25 then
        return
    end

    ArmorInfoTime = 0

    if not S.Menu or CurrentTab ~= "combat" then
        return
    end

    local character = Player.Character

    for i, attribute in ipairs(ArmorAttributes) do
        local value = character
            and character:GetAttribute(attribute)

        if value == nil then
            value = Player:GetAttribute(attribute)
        end

        ArmorDetails[i].Text =
            typeof(value) == "number"
            and tostring(math.floor(value)) .. "%"
            or "--"

        ArmorDetails[i].TextColor3 = S.ArmorColor
    end
end)

--==================================================
-- VISUALS PAGE
--==================================================

local VisualLeft = Group(
    Pages.visuals,
    "esp",
    false
)

local VisualRight = Group(
    Pages.visuals,
    "chams",
    true
)

Toggle(
    VisualLeft,
    "box",
    "Box",
    14
)

Toggle(
    VisualLeft,
    "skeleton",
    "Skeleton",
    36
)

Toggle(
    VisualLeft,
    "healthbar",
    "HealthBar",
    58
)

Toggle(
    VisualLeft,
    "names",
    "Names",
    80
)

Toggle(
    VisualLeft,
    "gradient",
    "Gradient",
    102
)

Selector(
    VisualLeft,
    "box type",
    "BoxType",
    {
        "full",
        "corner"
    },
    127,
    UpdateBox
)

Slider(
    VisualLeft,
    "thickness",
    "Thickness",
    1,
    4,
    171,
    "px",
    UpdateBox
)

Slider(
    VisualLeft,
    "preview health",
    "PreviewHP",
    0,
    100,
    212,
    "%",
    UpdatePreviewHealth
)

Toggle(
    VisualLeft,
    "esp preview",
    "Preview",
    258
)

Action(
    VisualLeft,
    "reload model",
    292,
    function()
        SetRig(S.Rig)
    end
)

Toggle(
    VisualRight,
    "enabled",
    "Chams",
    14
)

Selector(
    VisualRight,
    "pattern",
    "Pattern",
    Patterns,
    40,
    UpdateChams
)

Slider(
    VisualRight,
    "speed",
    "Speed",
    0,
    100,
    85,
    "%"
)

Slider(
    VisualRight,
    "intensity",
    "Intensity",
    0,
    100,
    126,
    "%",
    UpdateChams
)

Toggle(
    VisualRight,
    "custom colors",
    "CustomColors",
    170
)

ColorOption(
    VisualRight,
    "primary color",
    "ColorA",
    194
)

ColorOption(
    VisualRight,
    "secondary color",
    "ColorB",
    216
)

Line(VisualRight, 241)

ColorOption(
    VisualRight,
    "box color",
    "BoxColor",
    250
)

ColorOption(
    VisualRight,
    "skeleton color",
    "SkeletonColor",
    274
)

ColorOption(
    VisualRight,
    "name color",
    "NameColor",
    298
)

--==================================================
-- LOCAL PAGE
--==================================================

local LocalLeft = Group(
    Pages["local"],
    "overlays",
    false
)

local LocalRight = Group(
    Pages["local"],
    "keybinds",
    true
)

Toggle(
    LocalLeft,
    "target hud",
    "Target",
    14
)

Toggle(
    LocalLeft,
    "armor viewer",
    "Armor",
    37
)

Toggle(
    LocalLeft,
    "watermark",
    "Watermark",
    60
)

Toggle(
    LocalLeft,
    "keybind list",
    "Keybinds",
    83
)

Toggle(
    LocalLeft,
    "esp preview",
    "Preview",
    106
)

Toggle(
    LocalLeft,
    "lock position",
    "Lock",
    129
)

Action(
    LocalLeft,
    "show overlays",
    166,
    function()
        for _, key in ipairs({
            "Target",
            "Armor",
            "Watermark",
            "Keybinds",
            "Preview"
        }) do
            Binds[key].Mode = "toggle"
            S[key] = true
        end

        Refresh()
    end
)

Action(
    LocalLeft,
    "hide overlays",
    196,
    function()
        for _, key in ipairs({
            "Target",
            "Armor",
            "Watermark",
            "Keybinds",
            "Preview"
        }) do
            Binds[key].Mode = "toggle"
            S[key] = false
        end

        Refresh()
    end
)

Action(
    LocalLeft,
    "reset positions",
    226,
    function()
        ResetPositions()
    end
)

local MainBinds = {
    "Menu",
    "Preview",
    "Target",
    "Armor",
    "Watermark",
    "Keybinds",
    "Box",
    "Skeleton",
    "Chams"
}

for i, key in ipairs(MainBinds) do
    local y = 13 + (i - 1) * 23

    Text(
        LocalRight,
        FeatureNames[key],
        U(135, 18),
        U(11, y)
    )

    BindButton(
        LocalRight,
        key,
        U(143, y),
        75
    )
end

Line(LocalRight, 224)

Text(
    LocalRight,
    "left click: set key",
    U(207, 16),
    U(11, 231),
    C.Muted,
    11
)

Text(
    LocalRight,
    "right click: mode",
    U(207, 16),
    U(11, 248),
    C.Muted,
    11
)

Text(
    LocalRight,
    "backspace: clear",
    U(207, 16),
    U(11, 265),
    C.Muted,
    11
)

Action(
    LocalRight,
    "reset keybinds",
    299,
    function()
        Listening = nil

        table.clear(Held)

        for _, key in ipairs(FeatureOrder) do
            Binds[key].Key = nil
            Binds[key].Mode = "toggle"
        end

        Binds.Menu.Key = Enum.KeyCode.RightShift
        Binds.Target.Key = Enum.KeyCode.T
        Binds.Preview.Key = Enum.KeyCode.P
        Binds.Keybinds.Key = Enum.KeyCode.K
        Binds.Watermark.Key = Enum.KeyCode.U

        Refresh()

        Notify("Keybinds reset")
    end
)

--==================================================
-- UI PAGE
-- NO THEMES
--==================================================

local UILeft = Group(
    Pages.ui,
    "interface",
    false
)

local UIRight = Group(
    Pages.ui,
    "settings",
    true
)

ColorOption(
    UILeft,
    "accent color",
    "Accent",
    15
)

Toggle(
    UILeft,
    "animations",
    "Animations",
    41
)

Slider(
    UILeft,
    "menu scale",
    "Scale",
    75,
    125,
    70,
    "%",
    function(value)
        MainScale.Scale = value / 100
    end
)

Slider(
    UILeft,
    "animation speed",
    "AnimationSpeed",
    5,
    35,
    114,
    ""
)

Action(
    UILeft,
    "reset accent",
    164,
    function()
        S.Accent = RGB(210, 22, 28)

        Refresh()
    end
)

Action(
    UILeft,
    "reset scale",
    195,
    function()
        S.Scale = 100

        Refresh()
    end
)

Action(
    UILeft,
    "reset colors",
    226,
    function()
        S.Accent = RGB(210, 22, 28)

        S.BoxColor = RGB(225, 225, 225)
        S.SkeletonColor = RGB(240, 240, 240)
        S.NameColor = RGB(225, 225, 225)

        S.HPColor = RGB(100, 215, 135)
        S.HPEnd = RGB(225, 60, 65)

        S.ArmorColor = RGB(130, 165, 220)

        S.ColorA = RGB(135, 85, 255)
        S.ColorB = RGB(90, 195, 255)

        Refresh()
    end
)

Toggle(
    UIRight,
    "lock position",
    "Lock",
    14
)

Toggle(
    UIRight,
    "watermark",
    "Watermark",
    37
)

Toggle(
    UIRight,
    "keybind list",
    "Keybinds",
    60
)

Toggle(
    UIRight,
    "esp preview",
    "Preview",
    83
)

Text(
    UIRight,
    "menu key",
    U(125, 18),
    U(11, 114)
)

BindButton(
    UIRight,
    "Menu",
    U(143, 114),
    75
)

Action(
    UIRight,
    "reset positions",
    151,
    function()
        ResetPositions()
    end
)

Action(
    UIRight,
    "reload preview",
    182,
    function()
        SetRig(S.Rig)
    end
)

Action(
    UIRight,
    "close menu",
    213,
    function()
        SetFeature("Menu", false)
    end
)

--==================================================
-- RESET POSITIONS
--==================================================

ResetPositions = function()
    Holder.Position = UDim2.new(
        0.5, -100,
        0.5, 0
    )

    Preview.Position = UDim2.new(
        0.5, 165,
        0.5, -177
    )

    TargetHUD.Position = UDim2.new(
        0.5, 0,
        1, -80
    )

    Watermark.Position = U(12, 12)

    KeyWindow.Position = UDim2.new(
        0, 12,
        0.38, 0
    )

    Notify("Positions reset")
end

--==================================================
-- REFRESH
--==================================================

Refresh = function()
    if not Alive then
        return
    end

    for key, bind in pairs(Binds) do
        if bind.Mode == "always" then
            S[key] = true
        end
    end

    Holder.Visible = S.Menu

    Preview.Visible = S.Menu and S.Preview

    Watermark.Visible = S.Watermark
    KeyWindow.Visible = S.Keybinds

    MainScale.Scale = S.Scale / 100

    Indicator.BackgroundColor3 = S.Accent
    WatermarkAccent.BackgroundColor3 = S.Accent

    PreviewName.Visible = S.Names
    PreviewName.TextColor3 = S.NameColor

    RigValue.Text = S.Rig

    if not S.Menu then
        Picker.Visible = false
        BindMenu.Visible = false

        Listening = nil
        ActiveDrag = nil
    end

    for _, callback in ipairs(Updates) do
        callback()
    end

    UpdateBox()
    UpdatePreviewHealth()
    UpdateSkeleton()
    UpdateChams()

    UpdateHUD()
    UpdateBindList()
end

--==================================================
-- KEYBIND INPUT
--==================================================

Connect(UIS.InputBegan, function(input, processed)
    if not Alive then
        return
    end

    if UIS:GetFocusedTextBox() then
        return
    end

    if Listening then
        if input.KeyCode == Enum.KeyCode.Escape then
            Listening = nil

            Refresh()

            return
        end

        if input.KeyCode == Enum.KeyCode.Backspace
            or input.KeyCode == Enum.KeyCode.Delete
        then
            if Listening == "Menu" then
                Notify("Menu key cannot be removed")
                return
            end

            local key = Listening

            Binds[key].Key = nil
            Binds[key].Mode = "toggle"

            Held[key] = nil

            Listening = nil

            Refresh()

            Notify("Keybind removed")

            return
        end

        local newKey = ReadKey(input)

        if not newKey then
            return
        end

        for feature, bind in pairs(Binds) do
            if feature ~= Listening and bind.Key == newKey then
                Notify(
                    "Already used: " .. FeatureNames[feature]
                )

                return
            end
        end

        local feature = Listening

        Binds[feature].Key = newKey

        Held[feature] = nil

        Listening = nil

        Refresh()

        Notify(
            FeatureNames[feature]
                .. " [" .. KeyName(newKey) .. "]"
        )

        return
    end

    if input.KeyCode == Enum.KeyCode.Escape then
        Picker.Visible = false
        BindMenu.Visible = false

        return
    end

    if processed then
        return
    end

    local key = ReadKey(input)

    if not key then
        return
    end

    for feature, bind in pairs(Binds) do
        if bind.Key ~= key then
            continue
        end

        if bind.Mode == "toggle" then
            SetFeature(
                feature,
                not S[feature]
            )

        elseif bind.Mode == "hold" then
            Held[feature] = key

            SetFeature(feature, true)

        elseif bind.Mode == "always" then
            SetFeature(feature, true)
        end
    end
end)

Connect(UIS.InputEnded, function(input)
    local key = ReadKey(input)

    if not key then
        return
    end

    local changed = false

    for feature, heldKey in pairs(Held) do
        if heldKey == key then
            Held[feature] = nil

            if Binds[feature].Mode == "hold" then
                S[feature] = false

                changed = true
            end
        end
    end

    if changed then
        Refresh()
    end
end)

Connect(UIS.WindowFocusReleased, function()
    ActiveDrag = nil

    for feature in pairs(Held) do
        if Binds[feature].Mode == "hold" then
            S[feature] = false
        end
    end

    table.clear(Held)

    Refresh()
end)

--==================================================
-- INITIALIZATION
--==================================================

SelectTab("visuals")

SetRig("R15")

Refresh()

print("[AstraHook] Interface loaded")
