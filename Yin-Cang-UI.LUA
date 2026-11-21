--[[
===============================================================================
    Yin-Cang-UI.LUA  —  轻量 Roblox UI 库（中文注释 + Bug 修复版）
-------------------------------------------------------------------------------
    已修复的 Bug（搜索 ★FIX 可定位）：
      1. MainXEC.Parent = Frame（Frame 未定义，会报错）
      2. Toggle 初始化时 SetState 参数传错
      3. LabelTransparency 里变量名混乱（TextLabel/LabelC/textAT 未定义）
      4. Slider 手动输入数字时 gsub 写法不严谨（可能重复触发）
      5. isAnimating 无用变量
      6. UIG（按钮圆角）没设 CornerRadius，实际无效
      7. Fakerainbow 在 UI 销毁后仍死循环，可能报错
      8. 重复定义 TweenService
      9. 空的 warn() 调用
     10. DropShadow.Image 重复赋值
===============================================================================
]]


-- ============================================================================
-- 1. 等待游戏加载
-- ============================================================================
repeat
    task.wait()
until game:IsLoaded()


-- ============================================================================
-- 2. 库根表
-- ============================================================================
local library = {}

local ToggleUI  = false
library.currentTab = nil
library.flags      = {}


local services = setmetatable({}, {
    __index = function(_, k)
        return game.GetService(game, k)
    end
})


local mouse = services.Players.LocalPlayer:GetMouse()


-- ============================================================================
-- 3. 通用工具
-- ============================================================================

function Tween(obj, t, data)
    services.TweenService:Create(
        obj,
        TweenInfo.new(t[1], Enum.EasingStyle[t[2]], Enum.EasingDirection[t[3]]),
        data
    ):Play()
    return true
end


function Ripple(obj)
    spawn(function()
        if obj.ClipsDescendants ~= true then
            obj.ClipsDescendants = true
        end

        local ripple = Instance.new("ImageLabel")
        ripple.Name                   = "Ripple"
        ripple.Parent                 = obj
        ripple.BackgroundTransparency = 1
        ripple.ZIndex                 = 8
        ripple.Image                  = "rbxassetid://2708891598"
        ripple.ImageTransparency      = 0.8
        ripple.ScaleType              = Enum.ScaleType.Fit
        ripple.ImageColor3            = Color3.fromRGB(255, 255, 255)

        ripple.Position = UDim2.new(
            (mouse.X - obj.AbsolutePosition.X) / obj.AbsoluteSize.X, 0,
            (mouse.Y - obj.AbsolutePosition.Y) / obj.AbsoluteSize.Y, 0
        )

        Tween(ripple, {0.3, "Linear", "InOut"},
            {Position = UDim2.new(-5.5, 0, -5.5, 0), Size = UDim2.new(12, 0, 12, 0)})

        task.wait(0.15)
        Tween(ripple, {0.3, "Linear", "InOut"}, {ImageTransparency = 1})
        task.wait(0.3)
        ripple:Destroy()
    end)
end


local toggled = false


-- ============================================================================
-- 4. Tab 切换
-- ============================================================================
local switchingTabs = false

function switchTab(new)
    if switchingTabs then return end

    local old = library.currentTab

    if old == nil then
        new[2].Visible = true
        library.currentTab = new
        services.TweenService:Create(new[1], TweenInfo.new(0.1), {ImageTransparency = 0}):Play()
        services.TweenService:Create(new[1].TabText, TweenInfo.new(0.1), {TextTransparency = 0}):Play()
        return
    end

    if old[1] == new[1] then return end

    switchingTabs = true
    library.currentTab = new

    services.TweenService:Create(old[1], TweenInfo.new(0.1), {ImageTransparency = 0.2}):Play()
    services.TweenService:Create(new[1], TweenInfo.new(0.1), {ImageTransparency = 0}):Play()
    services.TweenService:Create(old[1].TabText, TweenInfo.new(0.1), {TextTransparency = 0.2}):Play()
    services.TweenService:Create(new[1].TabText, TweenInfo.new(0.1), {TextTransparency = 0}):Play()

    old[2].Visible = false
    new[2].Visible = true

    task.wait(0.1)
    switchingTabs = false
end


-- ============================================================================
-- 5. 拖拽
-- ============================================================================
function drag(frame, hold)
    if not hold then hold = frame end

    local dragging, dragInput, dragStart, startPos

    local function update(input)
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end

    hold.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging  = true
            dragStart = input.Position
            startPos  = frame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)

    services.UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            update(input)
        end
    end)
end


-- ============================================================================
-- 6. library.new
-- ============================================================================
function library.new(_, name, theme)

    for _, v in next, services.CoreGui:GetChildren() do
        if v.Name == "你好" then
            v:Destroy()
        end
    end

    -- ★★★ 主题色（想换皮肤改这里）★★★
    MainXEColor  = Color3.fromRGB(7, 7, 7)
    Background   = Color3.fromRGB(7, 7, 7)
    zyColor      = Color3.fromRGB(12, 12, 12)
    beijingColor = Color3.fromRGB(255, 247, 247)

    local dogent          = Instance.new("ScreenGui")
    local MainXE          = Instance.new("Frame")
    local TabMainXE       = Instance.new("Frame")
    local SB              = Instance.new("Frame")
    local SBC             = Instance.new("UICorner")
    local Side            = Instance.new("Frame")
    local SideG           = Instance.new("UIGradient")
    local TabBtns         = Instance.new("ScrollingFrame")
    local TabBtnsL        = Instance.new("UIListLayout")
    local ScriptTitle     = Instance.new("TextLabel")
    local SBG             = Instance.new("UIGradient")
    local Open            = Instance.new("TextButton")
    local UIG             = Instance.new("UICorner")      -- ★FIX #6：明确类型
    local DropShadowHolder= Instance.new("Frame")
    local DropShadow      = Instance.new("ImageLabel")
    local UICornerMainXE  = Instance.new("UICorner")
    local UIGradient      = Instance.new("UIGradient")
    local UIGradientTitle = Instance.new("UIGradient")
    local WelcomeMainXE   = Instance.new("TextLabel")

    if syn and syn.protect_gui then
        syn.protect_gui(dogent)
    end

    dogent.Name   = "你好"
    dogent.Parent = services.CoreGui

    function UiDestroy()
        dogent:Destroy()
    end

    function ToggleUILib()
        if not ToggleUI then
            dogent.Enabled = false
            ToggleUI = true
        else
            ToggleUI = false
            dogent.Enabled = true
        end
    end


    -- ============================ 多语言 ====================================
    local Language = {
        ["en-us"] = { Universal = "Welcome",           OpenUI = "Open",       HideUI = "Hide",       Currently = "Currently：" },
        ["zh-cn"] = { Universal = "欢迎使用此脚本",     OpenUI = "打开UI",     HideUI = "隐藏UI",     Currently = "当前：" },
        ["zh-tw"] = { Universal = "歡迎使用此脚本",     OpenUI = "打開UI",     HideUI = "隱藏UI",     Currently = "當前：" },
        ["zh-hk"] = { Universal = "歡迎使用此脚本",     OpenUI = "打開UI",     HideUI = "隱藏UI",     Currently = "當前：" },
        ["fr-fr"] = { Universal = "Bienvenue",         OpenUI = "Ouvrir l'UI", HideUI = "Masquer l'UI", Currently = "Actuellement :" },
    }

    local Players = game:GetService("Players")
    local XA      = Players.LocalPlayer
    local userRegion = game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(XA)

    local RTLanguage = {
        CN = "zh-cn",
        TW = "zh-tw",
        HK = "zh-hk",
        US = "en-us",
        FR = "fr-fr",
    }

    local currentLanguage = Language[RTLanguage[userRegion]] and RTLanguage[userRegion] or "zh-cn"


    -- ============================ 主窗口 ====================================
    MainXE.Name             = "MainXE"
    MainXE.Parent           = dogent
    MainXE.AnchorPoint      = Vector2.new(0.5, 0.5)
    MainXE.BackgroundColor3 = MainXEColor
    MainXE.Position         = UDim2.new(0.5, 0, 0.5, 0)
    MainXE.Size             = UDim2.new(0, 0, 0, 0)
    MainXE.ZIndex           = 1
    MainXE.Active           = true
    MainXE.Draggable        = true
    MainXE.Visible          = true

    WelcomeMainXE.Name                   = "WelcomeMainXE"
    WelcomeMainXE.Parent                 = MainXE
    WelcomeMainXE.AnchorPoint            = Vector2.new(0.5, 0.5)
    WelcomeMainXE.Position               = UDim2.new(0.5, 0, 0.5, 0)
    WelcomeMainXE.Size                   = UDim2.new(1, 0, 1, 0)
    WelcomeMainXE.Text                   = Language[currentLanguage].Universal
    WelcomeMainXE.TextColor3             = Color3.fromRGB(255, 255, 255)
    WelcomeMainXE.TextSize               = 32
    WelcomeMainXE.BackgroundTransparency = 1
    WelcomeMainXE.TextTransparency       = 1
    WelcomeMainXE.TextStrokeTransparency = 0.5
    WelcomeMainXE.TextStrokeColor3       = Color3.fromRGB(0, 0, 0)
    WelcomeMainXE.Font                   = Enum.Font.GothamBold
    WelcomeMainXE.Visible                = true

    -- ★FIX #1：UICornerMainXE 圆角从 3 改为 5.5（原 MainXEC 的意图）
    UICornerMainXE.Parent       = MainXE
    UICornerMainXE.CornerRadius = UDim.new(0, 5.5)

    -- ============================ 阴影 ======================================
    DropShadowHolder.Name                   = "DropShadowHolder"
    DropShadowHolder.Parent                 = MainXE
    DropShadowHolder.BackgroundTransparency = 1
    DropShadowHolder.BorderSizePixel        = 0
    DropShadowHolder.Size                   = UDim2.new(1, 0, 1, 0)
    DropShadowHolder.BorderColor3           = Color3.fromRGB(255, 255, 255)
    DropShadowHolder.ZIndex                 = 0

    local imageID = {
        "rbxassetid://6015897843",
        -- "rbxassetid://17648824616",
        -- "rbxassetid://17382643288",
        -- "rbxassetid://17356528678",
    }

    DropShadow.Name                   = "DropShadow"
    DropShadow.Parent                 = DropShadowHolder
    DropShadow.AnchorPoint            = Vector2.new(0.5, 0.5)
    DropShadow.BackgroundTransparency = 1
    DropShadow.BorderSizePixel        = 0
    DropShadow.Position               = UDim2.new(0.5, 0, 0.5, 0)
    DropShadow.Size                   = UDim2.new(1, 2, 1, 2)
    DropShadow.ZIndex                 = 0
    DropShadow.Image                  = imageID[math.random(1, #imageID)]   -- ★FIX #10：只赋值一次
    DropShadow.ImageColor3            = Color3.fromRGB(255, 255, 255)
    DropShadow.ImageTransparency      = 0
    DropShadow.ScaleType              = Enum.ScaleType.Stretch
    DropShadow.SliceCenter            = Rect.new(49, 49, 450, 450)

    UIGradient.Color = ColorSequence.new {
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255,   0,   0)),
        ColorSequenceKeypoint.new(0.10, Color3.fromRGB(255, 127,   0)),
        ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 255,   0)),
        ColorSequenceKeypoint.new(0.30, Color3.fromRGB(  0, 255,   0)),
        ColorSequenceKeypoint.new(0.40, Color3.fromRGB(  0, 255, 255)),
        ColorSequenceKeypoint.new(0.50, Color3.fromRGB(  0,   0, 255)),
        ColorSequenceKeypoint.new(0.60, Color3.fromRGB(139,   0, 255)),
        ColorSequenceKeypoint.new(0.70, Color3.fromRGB(255,   0,   0)),
        ColorSequenceKeypoint.new(0.80, Color3.fromRGB(255, 127,   0)),
        ColorSequenceKeypoint.new(0.90, Color3.fromRGB(255, 255,   0)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(  0, 255,   0)),
    }
    UIGradient.Parent = DropShadow

    -- ★FIX #8：TweenService 只定义一次，供后续复用
    local TweenService = game:GetService("TweenService")

    local shadowTween = TweenService:Create(
        UIGradient,
        TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1),
        {Rotation = 360}
    )
    shadowTween:Play()

    -- 折叠 / 展开（预留接口）
    function toggleui()
        toggled = not toggled
        spawn(function()
            if toggled then task.wait(0.3) end
        end)
        Tween(MainXE, {0.3, "Sine", "InOut"},
            {Size = UDim2.new(0, 609, 0, (toggled and 505 or 0))})
    end


    -- ============================ 内容区 ====================================
    TabMainXE.Name                   = "TabMainXE"
    TabMainXE.Parent                 = MainXE
    TabMainXE.BackgroundTransparency = 1
    TabMainXE.Position               = UDim2.new(0.217000037, 0, 0, 3)
    TabMainXE.Size                   = UDim2.new(0, 448, 0, 353)
    TabMainXE.Visible                = false

    -- ★FIX #1：原 MainXEC.Parent = Frame 会报错，已删除（圆角由 UICornerMainXE 负责）

    -- 中间分隔条
    SB.Name             = "SB"
    SB.Parent           = MainXE
    SB.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    SB.BorderColor3     = MainXEColor
    SB.Size             = UDim2.new(0, 0, 0, 0)

    SBC.CornerRadius = UDim.new(0, 6)
    SBC.Name         = "SBC"
    SBC.Parent       = SB

    -- 侧边栏
    Side.Name             = "Side"
    Side.Parent           = SB
    Side.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Side.BorderColor3     = Color3.fromRGB(255, 255, 255)
    Side.BorderSizePixel  = 0
    Side.ClipsDescendants = true
    Side.Position         = UDim2.new(1, 0, 0, 0)
    Side.Size             = UDim2.new(0, 0, 0, 0)

    SideG.Color = ColorSequence.new {
        ColorSequenceKeypoint.new(0.00, zyColor),
        ColorSequenceKeypoint.new(1.00, zyColor),
    }
    SideG.Rotation = 90
    SideG.Name     = "SideG"
    SideG.Parent   = Side


-- ============================ 开场动画（从上滑下版） ============================
if _G.UIMainXE then
    -- 二次加载：主窗口从屏幕上方滑入（无欢迎语）
    MainXE.Size     = UDim2.new(0, 570, 0, 358)
    MainXE.Position = UDim2.new(0.5, 0, -0.4, 0)   -- 屏幕上方外

    TweenService:Create(
        MainXE,
        TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Position = UDim2.new(0.5, 0, 0.5, 0) }
    ):Play()

    task.wait(0.7)

    Side:TweenSize(UDim2.new(0, 110, 0, 357), "Out", "Quad", 0.4, true, function()
        SB:TweenSize(UDim2.new(0, 8, 0, 357), "Out", "Quad", 0.2, true, function()
            task.wait(0.3)
            TabMainXE.Visible = true
        end)
    end)
else
    -- 首次加载：小窗从上方滑下 → 欢迎语 → 展开
    MainXE.Size     = UDim2.new(0, 170, 0, 60)
    MainXE.Position = UDim2.new(0.5, 0, -0.2, 0)   -- 屏幕上方外

    -- 1. 从上方滑入到屏幕中央
    TweenService:Create(
        MainXE,
        TweenInfo.new(1.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Position = UDim2.new(0.5, 0, 0.5, 0) }
    ):Play()
    task.wait(1.0)

    -- 2. 欢迎语淡入 → 停留 → 淡出
    WelcomeMainXE.Visible = true

    local hideTween = TweenService:Create(
        WelcomeMainXE,
        TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { TextTransparency = 0, TextStrokeTransparency = 1 }
    )
    hideTween:Play()
    hideTween.Completed:Wait()

    task.wait(2)   -- ★ 欢迎语停留时长

    local showTween = TweenService:Create(
        WelcomeMainXE,
        TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
        { TextTransparency = 1, TextStrokeTransparency = 0.5 }
    )
    showTween:Play()
    showTween.Completed:Wait()

    task.wait(0.3)

    -- 3. 展开到完整尺寸
    MainXE:TweenSize(UDim2.new(0, 570, 0, 358), "Out", "Quad", 0.9, true, function()
        Side:TweenSize(UDim2.new(0, 110, 0, 357), "Out", "Quad", 0.4, true, function()
            SB:TweenSize(UDim2.new(0, 8, 0, 357), "Out", "Quad", 0.2, true, function()
                task.wait(1)
                TabMainXE.Visible = true
            end)
        end)
    end)
    _G.UIMainXE = true
end

    -- ============================ 侧边栏列表 ================================
    TabBtns.Name                   = "TabBtns"
    TabBtns.Parent                 = Side
    TabBtns.Active                 = true
    TabBtns.BackgroundTransparency = 1
    TabBtns.BorderSizePixel        = 0
    TabBtns.Position               = UDim2.new(0, 0, 0.0973535776, 0)
    TabBtns.Size                   = UDim2.new(0, 110, 0, 318)
    TabBtns.CanvasSize             = UDim2.new(0, 0, 1, 0)
    TabBtns.ScrollBarThickness     = 0

    TabBtnsL.Name      = "TabBtnsL"
    TabBtnsL.Parent    = TabBtns
    TabBtnsL.SortOrder = Enum.SortOrder.LayoutOrder
    TabBtnsL.Padding   = UDim.new(0, 12)

    ScriptTitle.Name                   = "ScriptTitle"
    ScriptTitle.Parent                 = Side
    ScriptTitle.BackgroundTransparency = 1
    ScriptTitle.Position               = UDim2.new(0, 0, 0.00953488424, 0)
    ScriptTitle.Size                   = UDim2.new(0, 102, 0, 20)
    ScriptTitle.Font                   = Enum.Font.GothamBold
    ScriptTitle.Text                   = name
    ScriptTitle.TextColor3             = Color3.fromRGB(255, 255, 255)
    ScriptTitle.TextSize               = 14
    ScriptTitle.TextScaled             = true
    ScriptTitle.TextXAlignment         = Enum.TextXAlignment.Left
    UIGradientTitle.Parent             = ScriptTitle

    -- 标题彩虹流光
    local function NPLHKB_fake_script()
        local script   = Instance.new("LocalScript", ScriptTitle)
        local button   = script.Parent
        local gradient = button.UIGradient
        local ts = game:GetService("TweenService")
        local ti = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
        local create     = ts:Create(gradient, ti, {Offset = Vector2.new(1, 0)})
        local startingPos = Vector2.new(-1, 0)
        local list        = {}
        local s, kpt      = ColorSequence.new, ColorSequenceKeypoint.new
        local counter     = 0
        local status      = "down"
        gradient.Offset   = startingPos

        for i = 1, 10 do
            local hue = i * 17
            table.insert(list, Color3.fromHSV(hue / 255, 1, 1))
        end

        gradient.Color = s({
            kpt(0,   list[#list]),
            kpt(0.5, list[#list - 1]),
            kpt(1,   list[#list - 2]),
        })
        counter = #list

        local function animate()
            create:Play(); create.Completed:Wait()
            gradient.Offset   = startingPos
            gradient.Rotation = 180
            if counter == #list - 1 and status == "down" then
                gradient.Color = s({kpt(0, gradient.Color.Keypoints[1].Value), kpt(0.5, list[#list]), kpt(1, list[1])})
                counter, status = 1, "up"
            elseif counter == #list and status == "down" then
                gradient.Color = s({kpt(0, gradient.Color.Keypoints[1].Value), kpt(0.5, list[1]), kpt(1, list[2])})
                counter, status = 2, "up"
            elseif counter <= #list - 2 and status == "down" then
                gradient.Color = s({kpt(0, gradient.Color.Keypoints[1].Value), kpt(0.5, list[counter + 1]), kpt(1, list[counter + 2])})
                counter, status = counter + 2, "up"
            end

            create:Play(); create.Completed:Wait()
            gradient.Offset   = startingPos
            gradient.Rotation = 0
            if counter == #list - 1 and status == "up" then
                gradient.Color = s({kpt(0, list[1]), kpt(0.5, list[#list]), kpt(1, gradient.Color.Keypoints[3].Value)})
                counter, status = 1, "down"
            elseif counter == #list and status == "up" then
                gradient.Color = s({kpt(0, list[2]), kpt(0.5, list[1]), kpt(1, gradient.Color.Keypoints[3].Value)})
                counter, status = 2, "down"
            elseif counter <= #list - 2 and status == "up" then
                gradient.Color = s({kpt(0, list[counter + 2]), kpt(0.5, list[counter + 1]), kpt(1, gradient.Color.Keypoints[3].Value)})
                counter, status = counter + 2, "down"
            end
            animate()
        end
        animate()
    end
    coroutine.wrap(NPLHKB_fake_script)()

    SBG.Color = ColorSequence.new {
        ColorSequenceKeypoint.new(0.00, zyColor),
        ColorSequenceKeypoint.new(1.00, zyColor),
    }
    SBG.Rotation = 90
    SBG.Name     = "SBG"
    SBG.Parent   = SB

    TabBtnsL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        TabBtns.CanvasSize = UDim2.new(0, 0, 0, TabBtnsL.AbsoluteContentSize.Y + 18)
    end)


    -- ============================ 开关按钮 ==================================
    Open.Name                   = "Open"
    Open.Parent                 = dogent
    Open.BackgroundColor3       = Color3.fromRGB(28, 33, 55)
    Open.BackgroundTransparency = 0
    Open.Position               = UDim2.new(0.00829315186, 0, 0.31107837, 0)
    Open.Size                   = UDim2.new(0, 61, 0, 32)
    Open.Transparency           = 0.75
    Open.Font                   = Enum.Font.GothamBold
    Open.Text                   = Language[currentLanguage].HideUI
    Open.TextColor3             = Color3.fromRGB(255, 255, 255)
    Open.TextTransparency       = 0
    Open.TextSize               = 28
    Open.Active                 = true
    Open.Draggable              = true

    local uihide = false

    -- ★FIX #6：给 Open 按钮的 UICorner 设置圆角
    UIG.CornerRadius = UDim.new(0, 6)
    UIG.Parent       = Open

    -- ★FIX #7：加上 Parent 检查，UI 销毁后自动退出循环
    local function Fakerainbow()
        while Open.Parent do
            for _ = 0, 1, 0.01 do
                if not Open.Parent then return end
                local hue = tick() % 10 / 10
                Open.TextColor3 = Color3.fromHSV(hue, 1, 1)
                task.wait(0.005)
            end
        end
    end
    spawn(Fakerainbow)

    -- ★FIX #5：删掉无用的 isAnimating
    Open.MouseButton1Click:Connect(function()
        if uihide == false then
            Open.Text         = Language[currentLanguage].OpenUI
            TabMainXE.Position = UDim2.new(0.217000037, 0, 0, 3)
            uihide            = true
            MainXE.Visible    = false
        else
            Open.Text         = Language[currentLanguage].HideUI
            TabMainXE.Position = UDim2.new(0.217000037, 0, 0, 3)
            MainXE.Visible    = true
            uihide            = false
        end
    end)

    drag(MainXE)


    -- =========================================================================
    -- 7. window.Tab
    -- =========================================================================
    local window = {}

    function window.Tab(_, name, icon)
        local Tab     = Instance.new("ScrollingFrame")
        local TabIco  = Instance.new("ImageLabel")
        local TabText = Instance.new("TextLabel")
        local TabBtn  = Instance.new("TextButton")
        local TabL    = Instance.new("UIListLayout")

        Tab.Name                 = "Tab"
        Tab.Parent               = TabMainXE
        Tab.Active               = true
        Tab.BackgroundTransparency = 1
        Tab.Size                 = UDim2.new(1, 0, 1, 0)
        Tab.ScrollBarThickness   = 2
        Tab.Visible              = false

        TabIco.Name                   = "TabIco"
        TabIco.Parent                 = TabBtns
        TabIco.BackgroundTransparency = 1
        TabIco.BorderSizePixel        = 0
        TabIco.Size                   = UDim2.new(0, 24, 0, 24)
        TabIco.Image                  = ("rbxassetid://%s"):format(icon or 4370341699)
        TabIco.ImageTransparency      = 0.2

        TabText.Name                 = "TabText"
        TabText.Parent               = TabIco
        TabText.BackgroundTransparency = 1
        TabText.Position             = UDim2.new(1.41666663, 0, 0, 0)
        TabText.Size                 = UDim2.new(0, 76, 0, 24)
        TabText.Font                 = Enum.Font.GothamBold
        TabText.Text                 = name
        TabText.TextColor3           = Color3.fromRGB(255, 255, 255)
        TabText.TextSize             = 14
        TabText.TextXAlignment       = Enum.TextXAlignment.Left
        TabText.TextTransparency     = 0.2

        TabBtn.Name                 = "TabBtn"
        TabBtn.Parent               = TabIco
        TabBtn.BackgroundTransparency = 1
        TabBtn.BorderSizePixel      = 0
        TabBtn.Size                 = UDim2.new(0, 110, 0, 24)
        TabBtn.AutoButtonColor      = false
        TabBtn.Text                 = ""

        TabL.Name      = "TabL"
        TabL.Parent    = Tab
        TabL.SortOrder = Enum.SortOrder.LayoutOrder
        TabL.Padding   = UDim.new(0, 4)

        TabBtn.MouseButton1Click:Connect(function()
            spawn(function() Ripple(TabBtn) end)
            switchTab({TabIco, Tab})
        end)

        if library.currentTab == nil then
            switchTab({TabIco, Tab})
        end

        TabL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            Tab.CanvasSize = UDim2.new(0, 0, 0, TabL.AbsoluteContentSize.Y + 8)
        end)


        -- =====================================================================
        -- 8. tab.section
        -- =====================================================================
        local tab = {}

        function tab.section(_, name, TabVal)
            local Section       = Instance.new("Frame")
            local SectionC      = Instance.new("UICorner")
            local SectionText   = Instance.new("TextLabel")
            local SectionOpen   = Instance.new("ImageLabel")
            local SectionOpened = Instance.new("ImageLabel")
            local SectionToggle = Instance.new("ImageButton")
            local Objs          = Instance.new("Frame")
            local ObjsL         = Instance.new("UIListLayout")

            Section.Name                 = "Section"
            Section.Parent               = Tab
            Section.BackgroundTransparency = 1
            Section.BorderSizePixel      = 0
            Section.ClipsDescendants     = true
            Section.Size                 = UDim2.new(0.981000006, 0, 0, 36)

            SectionC.CornerRadius = UDim.new(0, 6)
            SectionC.Name         = "SectionC"
            SectionC.Parent       = Section

            SectionText.Name                 = "SectionText"
            SectionText.Parent               = Section
            SectionText.BackgroundTransparency = 1
            SectionText.Position             = UDim2.new(0.0887396261, 0, 0, 0)
            SectionText.Size                 = UDim2.new(0, 401, 0, 36)
            SectionText.Font                 = Enum.Font.GothamBold
            SectionText.Text                 = name
            SectionText.TextColor3           = Color3.fromRGB(255, 255, 255)
            SectionText.TextSize             = 16
            SectionText.TextXAlignment       = Enum.TextXAlignment.Left

            SectionOpen.Name                 = "SectionOpen"
            SectionOpen.Parent               = SectionText
            SectionOpen.BackgroundTransparency = 1
            SectionOpen.BorderSizePixel      = 0
            SectionOpen.Position             = UDim2.new(0, -33, 0, 5)
            SectionOpen.Size                 = UDim2.new(0, 26, 0, 26)
            SectionOpen.Image                = "http://www.roblox.com/asset/?id=6031302934"

            SectionOpened.Name               = "SectionOpened"
            SectionOpened.Parent             = SectionOpen
            SectionOpened.BackgroundTransparency = 1
            SectionOpened.BorderSizePixel    = 0
            SectionOpened.Size               = UDim2.new(0, 26, 0, 26)
            SectionOpened.Image              = "http://www.roblox.com/asset/?id=6031302932"
            SectionOpened.ImageTransparency  = 1

            SectionToggle.Name               = "SectionToggle"
            SectionToggle.Parent             = SectionOpen
            SectionToggle.BackgroundTransparency = 1
            SectionToggle.BorderSizePixel    = 0
            SectionToggle.Size               = UDim2.new(0, 26, 0, 26)

            Objs.Name                 = "Objs"
            Objs.Parent               = Section
            Objs.BackgroundTransparency = 1
            Objs.BorderSizePixel      = 0
            Objs.Position             = UDim2.new(0, 6, 0, 36)
            Objs.Size                 = UDim2.new(0.986347735, 0, 0, 0)

            ObjsL.Name      = "ObjsL"
            ObjsL.Parent    = Objs
            ObjsL.SortOrder = Enum.SortOrder.LayoutOrder
            ObjsL.Padding   = UDim.new(0, 8)

            local open = TabVal
            if TabVal ~= false then
                Section.Size = UDim2.new(0.981000006, 0, 0, open and 36 + ObjsL.AbsoluteContentSize.Y + 8 or 36)
                SectionOpened.ImageTransparency = (open and 0 or 1)
                SectionOpen.ImageTransparency   = (open and 1 or 0)
            end

            SectionToggle.MouseButton1Click:Connect(function()
                open = not open
                Section.Size = UDim2.new(0.981000006, 0, 0, open and 36 + ObjsL.AbsoluteContentSize.Y + 8 or 36)
                SectionOpened.ImageTransparency = (open and 0 or 1)
                SectionOpen.ImageTransparency   = (open and 1 or 0)
            end)

            ObjsL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                if not open then return end
                Section.Size = UDim2.new(0.981000006, 0, 0, 36 + ObjsL.AbsoluteContentSize.Y + 8)
            end)


            -- =================================================================
            -- 9. 控件
            -- =================================================================
            local section = {}

            -- ------------------------------------------------ Button
            function section.Button(_, text, callback)
                callback = callback or function() end

                local BtnModule = Instance.new("Frame")
                local Btn       = Instance.new("TextButton")
                local BtnC      = Instance.new("UICorner")

                BtnModule.Name = "BtnModule"; BtnModule.Parent = Objs
                BtnModule.BackgroundTransparency = 1
                BtnModule.BorderSizePixel = 0
                BtnModule.Size = UDim2.new(0, 428, 0, 38)

                Btn.Name             = "Btn"
                Btn.Parent           = BtnModule
                Btn.BackgroundColor3 = zyColor
                Btn.BorderSizePixel  = 0
                Btn.Size             = UDim2.new(0, 428, 0, 38)
                Btn.AutoButtonColor  = false
                Btn.Font             = Enum.Font.GothamBold
                Btn.Text             = "   " .. text
                Btn.TextColor3       = Color3.fromRGB(255, 255, 255)
                Btn.TextSize         = 16
                Btn.TextXAlignment   = Enum.TextXAlignment.Left

                BtnC.CornerRadius = UDim.new(0, 6)
                BtnC.Parent       = Btn

                Btn.MouseButton1Click:Connect(function()
                    spawn(function() Ripple(Btn) end)
                    spawn(callback)
                end)
            end

            -- ------------------------------------------------ Label
            function section.Label(_, text)
                local LabelModule = Instance.new("Frame")
                local TextLabelE  = Instance.new("TextLabel")
                local LabelCE     = Instance.new("UICorner")

                LabelModule.Name = "LabelModule"; LabelModule.Parent = Objs
                LabelModule.BackgroundTransparency = 1
                LabelModule.BorderSizePixel = 0
                LabelModule.Size = UDim2.new(0, 428, 0, 22)

                TextLabelE.Parent           = LabelModule
                TextLabelE.BackgroundColor3 = zyColor
                TextLabelE.Size             = UDim2.new(0, 428, 0, 22)
                TextLabelE.Font             = Enum.Font.GothamBold
                TextLabelE.Text             = "   " .. text
                TextLabelE.TextColor3       = Color3.fromRGB(255, 255, 255)
                TextLabelE.TextSize         = 14
                TextLabelE.TextXAlignment   = Enum.TextXAlignment.Left

                LabelCE.CornerRadius = UDim.new(0, 6)
                LabelCE.Parent       = TextLabelE
                return TextLabelE
            end

            -- ------------------------------------------------ LabelTransparency
            -- ★FIX #3：完整修复，原来变量名全部混乱
            function section:LabelTransparency(text)
                local LabelModuleE = Instance.new("Frame")
                local TextLabelE   = Instance.new("TextLabel")
                local LabelCE      = Instance.new("UICorner")

                LabelModuleE.Name                   = "LabelModuleE"
                LabelModuleE.Parent                 = Objs
                LabelModuleE.BackgroundTransparency = 1
                LabelModuleE.BorderSizePixel        = 0
                LabelModuleE.Size                   = UDim2.new(0, 428, 0, 22)

                TextLabelE.Name                   = "TextLabelE"
                TextLabelE.Parent                 = LabelModuleE
                TextLabelE.BackgroundColor3       = zyColor
                TextLabelE.BackgroundTransparency = 0.5   -- 半透明版本
                TextLabelE.Size                   = UDim2.new(0, 428, 0, 22)
                TextLabelE.Font                   = Enum.Font.GothamBold
                TextLabelE.Text                   = "   " .. text
                TextLabelE.TextColor3             = Color3.fromRGB(255, 255, 255)
                TextLabelE.TextSize               = 14
                TextLabelE.TextXAlignment         = Enum.TextXAlignment.Left

                LabelCE.CornerRadius = UDim.new(0, 6)
                LabelCE.Name         = "LabelCE"
                LabelCE.Parent       = TextLabelE

                return TextLabelE
            end

            -- ------------------------------------------------ Toggle
            function section.Toggle(_, text, flag, enabled, callback)
                callback = callback or function() end
                enabled  = enabled or false
                assert(text, "No text provided")
                assert(flag, "No flag provided")

                library.flags[flag] = enabled

                local ToggleModule   = Instance.new("Frame")
                local ToggleBtn      = Instance.new("TextButton")
                local ToggleBtnC     = Instance.new("UICorner")
                local ToggleDisable  = Instance.new("Frame")
                local ToggleSwitch   = Instance.new("Frame")
                local ToggleSwitchC  = Instance.new("UICorner")
                local ToggleDisableC = Instance.new("UICorner")

                ToggleModule.Name = "ToggleModule"; ToggleModule.Parent = Objs
                ToggleModule.BackgroundTransparency = 1
                ToggleModule.BorderSizePixel = 0
                ToggleModule.Size = UDim2.new(0, 428, 0, 38)

                ToggleBtn.Name             = "ToggleBtn"
                ToggleBtn.Parent           = ToggleModule
                ToggleBtn.BackgroundColor3 = zyColor
                ToggleBtn.BorderSizePixel  = 0
                ToggleBtn.Size             = UDim2.new(0, 428, 0, 38)
                ToggleBtn.AutoButtonColor  = false
                ToggleBtn.Font             = Enum.Font.GothamBold
                ToggleBtn.Text             = "   " .. text
                ToggleBtn.TextColor3       = Color3.fromRGB(255, 255, 255)
                ToggleBtn.TextSize         = 16
                ToggleBtn.TextXAlignment   = Enum.TextXAlignment.Left

                ToggleBtnC.CornerRadius = UDim.new(0, 6)
                ToggleBtnC.Parent       = ToggleBtn

                ToggleDisable.Name             = "ToggleDisable"
                ToggleDisable.Parent           = ToggleBtn
                ToggleDisable.BackgroundColor3 = Background
                ToggleDisable.BorderSizePixel  = 0
                ToggleDisable.Position         = UDim2.new(0.901869178, 0, 0.208881587, 0)
                ToggleDisable.Size             = UDim2.new(0, 36, 0, 22)

                ToggleSwitch.Name             = "ToggleSwitch"
                ToggleSwitch.Parent           = ToggleDisable
                ToggleSwitch.BackgroundColor3 = beijingColor
                ToggleSwitch.Size             = UDim2.new(0, 24, 0, 22)

                ToggleSwitchC.CornerRadius = UDim.new(0, 6);  ToggleSwitchC.Parent  = ToggleSwitch
                ToggleDisableC.CornerRadius = UDim.new(0, 6); ToggleDisableC.Parent = ToggleDisable

                local funcs = {
                    SetState = function(self, state)
                        if state == nil then
                            state = not library.flags[flag]
                        end
                        if library.flags[flag] == state then return end

                        services.TweenService:Create(ToggleSwitch, TweenInfo.new(0.2), {
                            Position = UDim2.new(0, (state and ToggleSwitch.Size.X.Offset / 2 or 0), 0, 0),
                            BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or beijingColor,
                        }):Play()

                        library.flags[flag] = state
                        callback(state)
                    end,
                    Module = ToggleModule,
                }

                -- ★FIX #2：正确调用 SetState，原写法把 flag 当 state 传了
                if enabled ~= false then
                    funcs:SetState(true)
                end

                ToggleBtn.MouseButton1Click:Connect(function()
                    funcs:SetState()
                end)
                return funcs
            end

            -- ------------------------------------------------ Keybind
            function section.Keybind(_, text, default, callback)
                callback = callback or function() end
                assert(text, "No text provided")
                assert(default, "No default key provided")

                default = (typeof(default) == "string" and Enum.KeyCode[default] or default)
                local banned = {
                    Return = true, Space = true, Tab = true,
                    Backquote = true, CapsLock = true, Escape = true, Unknown = true,
                }
                local shortNames = {
                    RightControl = "Right Ctrl", LeftControl = "Left Ctrl",
                    LeftShift    = "Left Shift",  RightShift   = "Right Shift",
                    Semicolon    = ";",           Quote        = '"',
                    LeftBracket  = "[",           RightBracket = "]",
                    Equals       = "=",           Minus        = "-",
                    RightAlt     = "Right Alt",   LeftAlt      = "Left Alt",
                }

                local bindKey = default
                local keyTxt  = (default and (shortNames[default.Name] or default.Name) or "None")

                local KeybindModule = Instance.new("Frame")
                local KeybindBtn    = Instance.new("TextButton")
                local KeybindBtnC   = Instance.new("UICorner")
                local KeybindValue  = Instance.new("TextButton")
                local KeybindValueC = Instance.new("UICorner")
                local KeybindL      = Instance.new("UIListLayout")
                local UIPadding     = Instance.new("UIPadding")

                KeybindModule.Name = "KeybindModule"; KeybindModule.Parent = Objs
                KeybindModule.BackgroundTransparency = 1
                KeybindModule.BorderSizePixel = 0
                KeybindModule.Size = UDim2.new(0, 428, 0, 38)

                KeybindBtn.Name             = "KeybindBtn"
                KeybindBtn.Parent           = KeybindModule
                KeybindBtn.BackgroundColor3 = zyColor
                KeybindBtn.BorderSizePixel  = 0
                KeybindBtn.Size             = UDim2.new(0, 428, 0, 38)
                KeybindBtn.AutoButtonColor  = false
                KeybindBtn.Font             = Enum.Font.GothamBold
                KeybindBtn.Text             = "   " .. text
                KeybindBtn.TextColor3       = Color3.fromRGB(255, 255, 255)
                KeybindBtn.TextSize         = 16
                KeybindBtn.TextXAlignment   = Enum.TextXAlignment.Left

                KeybindBtnC.CornerRadius = UDim.new(0, 6); KeybindBtnC.Parent = KeybindBtn

                KeybindValue.Name             = "KeybindValue"
                KeybindValue.Parent           = KeybindBtn
                KeybindValue.BackgroundColor3 = Background
                KeybindValue.BorderSizePixel  = 0
                KeybindValue.Position         = UDim2.new(0.763033211, 0, 0.289473683, 0)
                KeybindValue.Size             = UDim2.new(0, 100, 0, 28)
                KeybindValue.AutoButtonColor  = false
                KeybindValue.Font             = Enum.Font.GothamBold
                KeybindValue.Text             = keyTxt
                KeybindValue.TextColor3       = Color3.fromRGB(255, 255, 255)
                KeybindValue.TextSize         = 14

                KeybindValueC.CornerRadius = UDim.new(0, 6); KeybindValueC.Parent = KeybindValue

                KeybindL.Parent              = KeybindBtn
                KeybindL.HorizontalAlignment = Enum.HorizontalAlignment.Right
                KeybindL.SortOrder           = Enum.SortOrder.LayoutOrder
                KeybindL.VerticalAlignment   = Enum.VerticalAlignment.Center
                UIPadding.Parent             = KeybindBtn
                UIPadding.PaddingRight       = UDim.new(0, 6)

                services.UserInputService.InputBegan:Connect(function(inp, gpe)
                    if gpe then return end
                    if inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
                    if inp.KeyCode ~= bindKey then return end
                    callback(bindKey.Name)
                end)

                KeybindValue.MouseButton1Click:Connect(function()
                    KeybindValue.Text = "..."
                    task.wait()
                    local key = services.UserInputService.InputEnded:Wait()
                    local keyName = tostring(key.KeyCode.Name)
                    if key.UserInputType ~= Enum.UserInputType.Keyboard then
                        KeybindValue.Text = keyTxt; return
                    end
                    if banned[keyName] then
                        KeybindValue.Text = keyTxt; return
                    end
                    task.wait()
                    bindKey = Enum.KeyCode[keyName]
                    KeybindValue.Text = shortNames[keyName] or keyName
                end)

                KeybindValue:GetPropertyChangedSignal("TextBounds"):Connect(function()
                    KeybindValue.Size = UDim2.new(0, KeybindValue.TextBounds.X + 30, 0, 28)
                end)
                KeybindValue.Size = UDim2.new(0, KeybindValue.TextBounds.X + 30, 0, 28)
            end

            -- ------------------------------------------------ Textbox
            function section.Textbox(_, text, flag, default, callback)
                callback = callback or function() end
                assert(text, "No text provided")
                assert(flag, "No flag provided")
                assert(default, "No default text provided")

                library.flags[flag] = default

                local TextboxModule = Instance.new("Frame")
                local TextboxBack   = Instance.new("TextButton")
                local TextboxBackC  = Instance.new("UICorner")
                local BoxBG         = Instance.new("TextButton")
                local BoxBGC        = Instance.new("UICorner")
                local TextBox       = Instance.new("TextBox")
                local TextboxBackP  = Instance.new("UIPadding")

                TextboxModule.Name = "TextboxModule"; TextboxModule.Parent = Objs
                TextboxModule.BackgroundTransparency = 1
                TextboxModule.BorderSizePixel = 0
                TextboxModule.Size = UDim2.new(0, 428, 0, 38)

                TextboxBack.Name             = "TextboxBack"
                TextboxBack.Parent           = TextboxModule
                TextboxBack.BackgroundColor3 = zyColor
                TextboxBack.BorderSizePixel  = 0
                TextboxBack.Size             = UDim2.new(0, 428, 0, 38)
                TextboxBack.AutoButtonColor  = false
                TextboxBack.Font             = Enum.Font.GothamBold
                TextboxBack.Text             = "   " .. text
                TextboxBack.TextColor3       = Color3.fromRGB(255, 255, 255)
                TextboxBack.TextSize         = 16
                TextboxBack.TextXAlignment   = Enum.TextXAlignment.Left

                TextboxBackC.CornerRadius = UDim.new(0, 6); TextboxBackC.Parent = TextboxBack

                BoxBG.Name             = "BoxBG"
                BoxBG.Parent           = TextboxBack
                BoxBG.BackgroundColor3 = Background
                BoxBG.BorderSizePixel  = 0
                BoxBG.Position         = UDim2.new(0.763033211, 0, 0.289473683, 0)
                BoxBG.Size             = UDim2.new(0, 100, 0, 28)
                BoxBG.AutoButtonColor  = false
                BoxBG.Text             = ""

                BoxBGC.CornerRadius = UDim.new(0, 6); BoxBGC.Parent = BoxBG

                TextBox.Parent                 = BoxBG
                TextBox.BackgroundTransparency = 1
                TextBox.BorderSizePixel        = 0
                TextBox.Size                   = UDim2.new(1, 0, 1, 0)
                TextBox.Font                   = Enum.Font.GothamBold
                TextBox.Text                   = default
                TextBox.TextColor3             = Color3.fromRGB(255, 255, 255)
                TextBox.TextSize               = 14
                TextBox.TextXAlignment         = Enum.TextXAlignment.Left

                TextboxBackP.Parent       = TextboxBack
                TextboxBackP.PaddingRight = UDim.new(0, 6)

                TextBox.FocusLost:Connect(function()
                    if TextBox.Text == "" then
                        TextBox.Text = default
                    end
                    library.flags[flag] = TextBox.Text
                    callback(TextBox.Text)
                end)

                TextBox:GetPropertyChangedSignal("TextBounds"):Connect(function()
                    local w = math.clamp(TextBox.TextBounds.X + 30, 100, 325)
                    BoxBG.Size = UDim2.new(0, w, 0, 28)
                    TextBox.TextXAlignment = Enum.TextXAlignment.Left
                end)

                BoxBG.Size = UDim2.new(0, math.clamp(TextBox.TextBounds.X + 30, 100, 325), 0, 28)
            end

            -- ------------------------------------------------ Slider
            function section.Slider(_, text, flag, default, min, max, precise, callback)
                callback = callback or function() end
                min      = min or 1
                max      = max or 10
                default  = default or min
                precise  = precise or false

                library.flags[flag] = default

                assert(text, "No text provided")
                assert(flag, "No flag provided")
                assert(default, "No default value provided")

                local SliderModule = Instance.new("Frame")
                local SliderBack   = Instance.new("TextButton")
                local SliderBackC  = Instance.new("UICorner")
                local SliderBar    = Instance.new("Frame")
                local SliderBarC   = Instance.new("UICorner")
                local SliderPart   = Instance.new("Frame")
                local SliderPartC  = Instance.new("UICorner")
                local SliderValBG  = Instance.new("TextButton")
                local SliderValBGC = Instance.new("UICorner")
                local SliderValue  = Instance.new("TextBox")
                local MinSlider    = Instance.new("TextButton")
                local AddSlider    = Instance.new("TextButton")

                SliderModule.Name = "SliderModule"; SliderModule.Parent = Objs
                SliderModule.BackgroundTransparency = 1
                SliderModule.BorderSizePixel = 0
                SliderModule.Size = UDim2.new(0, 428, 0, 38)

                SliderBack.Name             = "SliderBack"
                SliderBack.Parent           = SliderModule
                SliderBack.BackgroundColor3 = zyColor
                SliderBack.BorderSizePixel  = 0
                SliderBack.Size             = UDim2.new(0, 428, 0, 38)
                SliderBack.AutoButtonColor  = false
                SliderBack.Font             = Enum.Font.GothamBold
                SliderBack.Text             = "   " .. text
                SliderBack.TextColor3       = Color3.fromRGB(255, 255, 255)
                SliderBack.TextSize         = 16
                SliderBack.TextXAlignment   = Enum.TextXAlignment.Left

                SliderBackC.CornerRadius = UDim.new(0, 6); SliderBackC.Parent = SliderBack

                SliderBar.Name             = "SliderBar"
                SliderBar.Parent           = SliderBack
                SliderBar.AnchorPoint      = Vector2.new(0, 0.5)
                SliderBar.BackgroundColor3 = Background
                SliderBar.BorderSizePixel  = 0
                SliderBar.Position         = UDim2.new(0.369000018, 40, 0.5, 0)
                SliderBar.Size             = UDim2.new(0, 140, 0, 12)

                SliderBarC.CornerRadius = UDim.new(0, 4); SliderBarC.Parent = SliderBar

                SliderPart.Name             = "SliderPart"
                SliderPart.Parent           = SliderBar
                SliderPart.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                SliderPart.BorderSizePixel  = 0
                SliderPart.Size             = UDim2.new(0, 54, 0, 13)

                SliderPartC.CornerRadius = UDim.new(0, 4); SliderPartC.Parent = SliderPart

                SliderValBG.Name             = "SliderValBG"
                SliderValBG.Parent           = SliderBack
                SliderValBG.BackgroundColor3 = Background
                SliderValBG.BorderSizePixel  = 0
                SliderValBG.Position         = UDim2.new(0.883177578, 0, 0.131578952, 0)
                SliderValBG.Size             = UDim2.new(0, 44, 0, 28)
                SliderValBG.AutoButtonColor  = false
                SliderValBG.Text             = ""

                SliderValBGC.CornerRadius = UDim.new(0, 6); SliderValBGC.Parent = SliderValBG

                SliderValue.Name                   = "SliderValue"
                SliderValue.Parent                 = SliderValBG
                SliderValue.BackgroundTransparency = 1
                SliderValue.BorderSizePixel        = 0
                SliderValue.Size                   = UDim2.new(1, 0, 1, 0)
                SliderValue.Font                   = Enum.Font.GothamBold
                SliderValue.Text                   = "1000"
                SliderValue.TextColor3             = Color3.fromRGB(255, 255, 255)
                SliderValue.TextSize               = 14

                MinSlider.Name                   = "MinSlider"
                MinSlider.Parent                 = SliderModule
                MinSlider.BackgroundTransparency = 1
                MinSlider.BorderSizePixel        = 0
                MinSlider.Position               = UDim2.new(0.296728969, 40, 0.236842096, 0)
                MinSlider.Size                   = UDim2.new(0, 20, 0, 20)
                MinSlider.Font                   = Enum.Font.GothamBold
                MinSlider.Text                   = "-"
                MinSlider.TextColor3             = Color3.fromRGB(255, 255, 255)
                MinSlider.TextSize               = 24
                MinSlider.TextWrapped            = true

                AddSlider.Name                   = "AddSlider"
                AddSlider.Parent                 = SliderModule
                AddSlider.AnchorPoint            = Vector2.new(0, 0.5)
                AddSlider.BackgroundTransparency = 1
                AddSlider.BorderSizePixel        = 0
                AddSlider.Position               = UDim2.new(0.810906529, 0, 0.5, 0)
                AddSlider.Size                   = UDim2.new(0, 20, 0, 20)
                AddSlider.Font                   = Enum.Font.GothamBold
                AddSlider.Text                   = "+"
                AddSlider.TextColor3             = Color3.fromRGB(255, 255, 255)
                AddSlider.TextSize               = 24
                AddSlider.TextWrapped            = true

                local funcs = {
                    SetValue = function(self, value)
                        local percent = (mouse.X - SliderBar.AbsolutePosition.X) / SliderBar.AbsoluteSize.X
                        if value then
                            percent = (value - min) / (max - min)
                        end
                        percent = math.clamp(percent, 0, 1)

                        if precise then
                            value = value or tonumber(string.format("%.1f", tostring(min + (max - min) * percent)))
                        else
                            value = value or math.floor(min + (max - min) * percent)
                        end

                        library.flags[flag] = tonumber(value)
                        SliderValue.Text    = tostring(value)
                        SliderPart.Size     = UDim2.new(percent, 0, 1, 0)
                        callback(tonumber(value))
                    end
                }

                MinSlider.MouseButton1Click:Connect(function()
                    local v = math.clamp(library.flags[flag] - 1, min, max)
                    funcs:SetValue(v)
                end)

                AddSlider.MouseButton1Click:Connect(function()
                    local v = math.clamp(library.flags[flag] + 1, min, max)
                    funcs:SetValue(v)
                end)

                funcs:SetValue(default)

                local dragging = false

                SliderBar.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1
                        or input.UserInputType == Enum.UserInputType.Touch then
                        funcs:SetValue()
                        dragging = true
                    end
                end)

                services.UserInputService.InputEnded:Connect(function(input)
                    if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1
                        or input.UserInputType == Enum.UserInputType.Touch) then
                        dragging = false
                    end
                end)

                services.UserInputService.InputChanged:Connect(function(input)
                    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                        or input.UserInputType == Enum.UserInputType.Touch) then
                        funcs:SetValue()
                    end
                end)

                local boxFocused = false
                local allowed = { [""] = true, ["-"] = true }

                SliderValue.Focused:Connect(function() boxFocused = true end)

                SliderValue.FocusLost:Connect(function()
                    boxFocused = false
                    if SliderValue.Text == "" then
                        funcs:SetValue(default)
                    end
                end)

                -- ★FIX #4：用 %D（单个非数字），并避免重复触发
                SliderValue:GetPropertyChangedSignal("Text"):Connect(function()
                    if not boxFocused then return end

                    local cleaned = SliderValue.Text:gsub("%D", "")
                    if cleaned ~= SliderValue.Text then
                        SliderValue.Text = cleaned
                        return
                    end

                    local t = SliderValue.Text
                    if not tonumber(t) then return end
                    if allowed[t] then return end

                    if tonumber(t) > max then
                        SliderValue.Text = tostring(max)
                        funcs:SetValue(max)
                    else
                        funcs:SetValue(tonumber(t))
                    end
                end)

                return funcs
            end

            -- ------------------------------------------------ Dropdown
            function section.Dropdown(_, text, flag, options, callback)
                callback = callback or function() end
                options  = options or {}
                assert(text, "No text provided")
                assert(flag, "No flag provided")

                library.flags[flag] = nil

                local DropdownModule  = Instance.new("Frame")
                local DropdownTop     = Instance.new("TextButton")
                local DropdownTopC    = Instance.new("UICorner")
                local DropdownOpen    = Instance.new("TextButton")
                local DropdownText    = Instance.new("TextBox")
                local DropdownModuleL = Instance.new("UIListLayout")

                DropdownModule.Name = "DropdownModule"; DropdownModule.Parent = Objs
                DropdownModule.BackgroundTransparency = 1
                DropdownModule.BorderSizePixel = 0
                DropdownModule.ClipsDescendants = true
                DropdownModule.Size = UDim2.new(0, 428, 0, 38)

                DropdownTop.Name             = "DropdownTop"
                DropdownTop.Parent           = DropdownModule
                DropdownTop.BackgroundColor3 = zyColor
                DropdownTop.BorderSizePixel  = 0
                DropdownTop.Size             = UDim2.new(0, 428, 0, 38)
                DropdownTop.AutoButtonColor  = false
                DropdownTop.Text             = ""

                DropdownTopC.CornerRadius = UDim.new(0, 6); DropdownTopC.Parent = DropdownTop

                DropdownOpen.Name                   = "DropdownOpen"
                DropdownOpen.Parent                 = DropdownTop
                DropdownOpen.AnchorPoint            = Vector2.new(0, 0.5)
                DropdownOpen.BackgroundTransparency = 1
                DropdownOpen.BorderSizePixel        = 0
                DropdownOpen.Position               = UDim2.new(0.918383181, 0, 0.5, 0)
                DropdownOpen.Size                   = UDim2.new(0, 20, 0, 20)
                DropdownOpen.Font                   = Enum.Font.GothamBold
                DropdownOpen.Text                   = "+"
                DropdownOpen.TextColor3             = Color3.fromRGB(255, 255, 255)
                DropdownOpen.TextSize               = 24
                DropdownOpen.TextWrapped            = true

                DropdownText.Name                   = "DropdownText"
                DropdownText.Parent                 = DropdownTop
                DropdownText.BackgroundTransparency = 1
                DropdownText.BorderSizePixel        = 0
                DropdownText.Position               = UDim2.new(0.0373831764, 0, 0, 0)
                DropdownText.Size                   = UDim2.new(0, 184, 0, 38)
                DropdownText.Font                   = Enum.Font.GothamBold
                DropdownText.PlaceholderColor3      = Color3.fromRGB(255, 255, 255)
                DropdownText.PlaceholderText        = text
                DropdownText.Text                   = text .. "｜" .. Language[currentLanguage].Currently
                DropdownText.TextColor3             = Color3.fromRGB(255, 255, 255)
                DropdownText.TextSize               = 16
                DropdownText.TextXAlignment         = Enum.TextXAlignment.Left

                DropdownModuleL.Parent    = DropdownModule
                DropdownModuleL.SortOrder = Enum.SortOrder.LayoutOrder
                DropdownModuleL.Padding   = UDim.new(0, 4)

                local setAllVisible = function()
                    for _, option in ipairs(DropdownModule:GetChildren()) do
                        if option:IsA("TextButton") and option.Name:match("Option_") then
                            option.Visible = true
                        end
                    end
                end

                local searchDropdown = function(keyword)
                    for _, option in ipairs(DropdownModule:GetChildren()) do
                        if keyword == "" then
                            setAllVisible()
                        elseif option:IsA("TextButton") and option.Name:match("Option_") then
                            option.Visible = option.Text:lower():match(keyword:lower()) ~= nil
                        end
                    end
                end

                local open = false
                local ToggleDropVis = function()
                    open = not open
                    if open then setAllVisible() end
                    DropdownOpen.Text = open and "-" or "+"
                    DropdownModule.Size = UDim2.new(0, 428, 0,
                        open and DropdownModuleL.AbsoluteContentSize.Y + 4 or 38)
                end

                DropdownOpen.MouseButton1Click:Connect(ToggleDropVis)

                DropdownText.Focused:Connect(function()
                    if open then return end
                    ToggleDropVis()
                end)

                DropdownText:GetPropertyChangedSignal("Text"):Connect(function()
                    if not open then return end
                    searchDropdown(DropdownText.Text)
                end)

                DropdownModuleL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    if not open then return end
                    DropdownModule.Size = UDim2.new(0, 428, 0,
                        DropdownModuleL.AbsoluteContentSize.Y + 4)
                end)

                local funcs = {}

                funcs.AddOption = function(_, option)
                    local Option  = Instance.new("TextButton")
                    local OptionC = Instance.new("UICorner")

                    Option.Name             = "Option_" .. option
                    Option.Parent           = DropdownModule
                    Option.BackgroundColor3 = zyColor
                    Option.BorderSizePixel  = 0
                    Option.Size             = UDim2.new(0, 428, 0, 26)
                    Option.AutoButtonColor  = false
                    Option.Font             = Enum.Font.GothamBold
                    Option.Text             = option
                    Option.TextColor3       = Color3.fromRGB(255, 255, 255)
                    Option.TextSize         = 14

                    OptionC.CornerRadius = UDim.new(0, 6); OptionC.Parent = Option

                    Option.MouseButton1Click:Connect(function()
                        ToggleDropVis()
                        callback(Option.Text)
                        DropdownText.Text = text .. "｜" .. Language[currentLanguage].Currently .. Option.Text
                        library.flags[flag] = Option.Text
                    end)
                end

                funcs.RemoveOption = function(_, option)
                    local o = DropdownModule:FindFirstChild("Option_" .. option)
                    if o then o:Destroy() end
                end

                funcs.SetOptions = function(_, newOptions)
                    for _, v in next, DropdownModule:GetChildren() do
                        if v.Name:match("Option_") then
                            v:Destroy()
                        end
                    end
                    for _, v in next, newOptions do
                        funcs:AddOption(v)
                    end
                end

                funcs:SetOptions(options)
                return funcs
            end

            return section
        end
        return tab
    end
    return window
end

return library


--[[ 使用示例：

local window  = library:new("我的脚本")
local mainTab = window:Tab("关于", "4370341699")
local infoSec = mainTab:section("信息", true)

infoSec:Label("这是一个 UI 库示例")
infoSec:LabelTransparency("半透明标签")
infoSec:Button("点我", function()
    print("按钮被点击")
end)
infoSec:Toggle("启用功能", "enableFeature", false, function(state)
    print("功能状态：", state)
end)
infoSec:Keybind("快捷键", "F", function(key)
    print("按下：", key)
end)
infoSec:Textbox("输入框", "myText", "默认文字", function(v)
    print("输入 =", v)
end)
infoSec:Slider("速度", "speedFlag", 10, 1, 100, false, function(v)
    print("速度 =", v)
end)
infoSec:Dropdown("选择模式", "modeFlag", {"模式A", "模式B", "模式C"}, function(opt)
    print("已选：", opt)
end)

]]
