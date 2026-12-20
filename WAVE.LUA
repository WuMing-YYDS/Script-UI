repeat task.wait() until game:IsLoaded()
local library = {}
local ToggleUI = false
library.currentTab = nil
library.flags = {}

local services = setmetatable({}, {
  __index = function(t, k)
    return game.GetService(game, k)
  end
})

local mouse = services.Players.LocalPlayer:GetMouse()

function Tween(obj, t, data)
	services.TweenService:Create(obj, TweenInfo.new(t[1], Enum.EasingStyle[t[2]], Enum.EasingDirection[t[3]]), data):Play()
	return true
end

function Ripple(obj)
	spawn(function()
		if obj.ClipsDescendants ~= true then
			obj.ClipsDescendants = true
		end
		local Ripple = Instance.new("ImageLabel")
		Ripple.Name = "Ripple"
		Ripple.Parent = obj
		Ripple.BackgroundColor3 = Color3.fromRGB(139, 0, 255)
		Ripple.BackgroundTransparency = 1.000
		Ripple.ZIndex = 8
		Ripple.Image = "rbxassetid://135248895905422"
		Ripple.ImageTransparency = 0.800
		Ripple.ScaleType = Enum.ScaleType.Fit
		Ripple.ImageColor3 = Color3.fromRGB(139, 0, 255)
		Ripple.Position = UDim2.new((mouse.X - Ripple.AbsolutePosition.X) / obj.AbsoluteSize.X, 0, (mouse.Y - Ripple.AbsolutePosition.Y) / obj.AbsoluteSize.Y, 0)
		Tween(Ripple, {.3, 'Linear', 'InOut'}, {Position = UDim2.new(-5.5, 0, -5.5, 0), Size = UDim2.new(12, 0, 12, 0)})
		wait(0.15)
		Tween(Ripple, {.3, 'Linear', 'InOut'}, {ImageTransparency = 1})
		wait(.3)
		Ripple:Destroy()
	end)
end

local toggled = false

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

function drag(frame, hold)
	if not hold then hold = frame end
	local dragging, dragInput, dragStart, startPos

	local function update(input)
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end

	hold.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			if input.Target and (input.Target:IsA("TextButton") or input.Target:IsA("ImageButton")) then return end
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)

	frame.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
	end)

	services.UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then update(input) end
	end)
end

function library.new(library, name, theme)
    for _, v in next, services.CoreGui:GetChildren() do
        if v.Name == "frosty" then v:Destroy() end
    end

ALTransparency = 0.6
ALcolor = Color3.fromRGB(0,255,127)

    MainColor = Color3.fromRGB(25, 25, 25)
    Background = Color3.fromRGB(25, 25, 25)
    zyColor = Color3.fromRGB(25, 25, 25)
    beijingColor = Color3.fromRGB(25, 25, 25)

      local dogent = Instance.new("ScreenGui")
      local Main = Instance.new("Frame")
      local TabMain = Instance.new("Frame")
      local SB = Instance.new("Frame")
      local Side = Instance.new("Frame")
      local SideG = Instance.new("UIGradient")
      local TabBtns = Instance.new("ScrollingFrame")
      local TabBtnsL = Instance.new("UIListLayout")
      local ScriptTitle = Instance.new("TextLabel")
      local SBG = Instance.new("UIGradient") 
      local Open = Instance.new("ImageButton")
      local UIG = Instance.new("UIGradient")
      local DropShadowHolder = Instance.new("Frame")
      local DropShadow = Instance.new("ImageLabel")
      local UICornerMain = Instance.new("UICorner")
      local UIGradient = Instance.new("UIGradient")
      local UIGradientTitle = Instance.new("UIGradient")
      local Frame = Instance.new("Frame")
      local UICorner = Instance.new("UICorner")
      local UICorner_2 = Instance.new("UICorner")
      
      if syn and syn.protect_gui then syn.protect_gui(dogent) end
    
      dogent.Name = "frosty"
      dogent.Parent = services.CoreGui
      
      function UiDestroy() dogent:Destroy() end
      
      function ToggleUILib()
        if not ToggleUI then dogent.Enabled = false; ToggleUI = true
        else ToggleUI = false; dogent.Enabled = true end
      end

      -- ===== 主窗口：半透明 + 方正 + 彩虹边 =====
      Main.Name = "Main"
      Main.Parent = dogent
      Main.AnchorPoint = Vector2.new(0.5, 0.5)
      Main.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
      Main.BackgroundTransparency = 0.35   -- ★ 半透明背景
      Main.BorderSizePixel = 0
      Main.Position = UDim2.new(0.5, 0, 0.5, 0)
      Main.Size = UDim2.new(0, 424, 0, 254)
      Main.ZIndex = 1
      Main.Active = true
      Main.ClipsDescendants = false
      drag(Main)
      
      UICornerMain.Parent = Main
      UICornerMain.CornerRadius = UDim.new(0, 0)  -- ★ 方正

      -- ★ 动态彩虹边框
      local RainbowStroke = Instance.new("UIStroke")
      RainbowStroke.Name = "RainbowStroke"
      RainbowStroke.Thickness = 3
      RainbowStroke.Color = Color3.fromRGB(255, 255, 255)
      RainbowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
      RainbowStroke.Parent = Main

      local RainbowGradient = Instance.new("UIGradient")
      RainbowGradient.Color = ColorSequence.new{
          ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
          ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 127, 0)),
          ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 255, 0)),
          ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 0)),
          ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 255, 255)),
          ColorSequenceKeypoint.new(0.83, Color3.fromRGB(0, 0, 255)),
          ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0))
      }
      RainbowGradient.Parent = RainbowStroke

      local TweenService = game:GetService("TweenService")
      local rainbowTween = TweenService:Create(RainbowGradient, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), {Rotation = 360})
      rainbowTween:Play()

      -- ===== 顶部栏 + 左上角三个方正按钮 =====
      local TopBar = Instance.new("Frame")
      TopBar.Name = "TopBar"
      TopBar.Parent = Main
      TopBar.Size = UDim2.new(1, 0, 0, 28)
      TopBar.Position = UDim2.new(0, 0, 0, 0)
      TopBar.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
      TopBar.BackgroundTransparency = 0.25
      TopBar.BorderSizePixel = 0
      TopBar.ZIndex = 10

      local TopCorner = Instance.new("UICorner")
      TopCorner.CornerRadius = UDim.new(0, 0)
      TopCorner.Parent = TopBar

      local function makeTopBtn(text, posX, bgColor, callback)
          local btn = Instance.new("TextButton")
          btn.Name = "TopBtn_" .. text
          btn.Parent = TopBar
          btn.Size = UDim2.new(0, 22, 0, 22)
          btn.Position = UDim2.new(0, posX, 0, 3)
          btn.BackgroundColor3 = bgColor
          btn.BorderSizePixel = 0
          btn.Text = text
          btn.TextColor3 = Color3.fromRGB(255, 255, 255)
          btn.Font = Enum.Font.GothamBold
          btn.TextSize = 14
          btn.AutoButtonColor = false
          btn.ZIndex = 20
          local c = Instance.new("UICorner")
          c.CornerRadius = UDim.new(0, 0)
          c.Parent = btn
          btn.MouseButton1Click:Connect(callback)
          return btn
      end

      local isMaximized = false
      local isMinimized = false
      local defaultSize = UDim2.new(0, 424, 0, 254)
      local defaultPos = UDim2.new(0.5, 0, 0.5, 0)

      -- × 删除
      makeTopBtn("×", 3, Color3.fromRGB(210, 45, 45), function()
          dogent:Destroy()
      end)

      -- □ 扩大
      makeTopBtn("□", 27, Color3.fromRGB(75, 75, 75), function()
          if isMaximized then
              Tween(Main, {0.2, 'Sine', 'InOut'}, {Size = defaultSize, Position = defaultPos})
              isMaximized = false
          else
              Tween(Main, {0.2, 'Sine', 'InOut'}, {Size = UDim2.new(0, 560, 0, 340), Position = defaultPos})
              isMaximized = true
          end
      end)

      -- − 缩小
      makeTopBtn("−", 51, Color3.fromRGB(75, 75, 75), function()
          if isMinimized then
              Main.Visible = true
              Frame.Visible = false
              isMinimized = false
          else
              Main.Visible = false
              Frame.Visible = true
              isMinimized = true
          end
      end)

      -- 标题放到顶栏按钮右侧
      ScriptTitle.Name = "ScriptTitle"
      ScriptTitle.Parent = TopBar
      ScriptTitle.BackgroundTransparency = 1.000
      ScriptTitle.Position = UDim2.new(0, 80, 0, 0)
      ScriptTitle.Size = UDim2.new(1, -80, 0, 28)
      ScriptTitle.Font = Enum.Font.GothamSemibold
      ScriptTitle.Text = name
      ScriptTitle.TextColor3 = Color3.fromRGB(139, 0, 255)
      ScriptTitle.TextSize = 14.000
      ScriptTitle.TextScaled = true
      ScriptTitle.TextXAlignment = Enum.TextXAlignment.Left
      ScriptTitle.ZIndex = 15

      UIGradientTitle.Parent = ScriptTitle
      local function NPLHKB_fake_script() 
        local script = Instance.new('LocalScript', ScriptTitle)
        local button = script.Parent
        local gradient = button.UIGradient
        local ts = game:GetService("TweenService")
        local ti = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
        local offset = {Offset = Vector2.new(1, 0)}
        local create = ts:Create(gradient, ti, offset)
        local startingPos = Vector2.new(-1, 0)
        local list = {} 
        local s, kpt = ColorSequence.new, ColorSequenceKeypoint.new
        local counter = 0
        local status = "down" 
        gradient.Offset = startingPos
        local function rainbowColors()
            local sat, val = 255, 255 
            for i = 1, 10 do 
                local hue = i * 17 
                table.insert(list, Color3.fromHSV(hue / 255, sat / 255, val / 255))
            end
        end
        rainbowColors()
        gradient.Color = s({
            kpt(0, list[#list]),
            kpt(0.5, list[#list - 1]),
            kpt(1, list[#list - 2])
        })
        counter = #list
        local function animate()
            create:Play()
            create.Completed:Wait() 
            gradient.Offset = startingPos 
            gradient.Rotation = 180
            if counter == #list - 1 and status == "down" then
                gradient.Color = s({
                    kpt(0, gradient.Color.Keypoints[1].Value),
                    kpt(0.5, list[#list]), 
                    kpt(1, list[1]) 
                })
                counter = 1; status = "up" 
            elseif counter == #list and status == "down" then 
                gradient.Color = s({
                    kpt(0, gradient.Color.Keypoints[1].Value),
                    kpt(0.5, list[1]),
                    kpt(1, list[2])
                })
                counter = 2; status = "up"
            elseif counter <= #list - 2 and status == "down" then 
                gradient.Color = s({
                    kpt(0, gradient.Color.Keypoints[1].Value),
                    kpt(0.5, list[counter + 1]), 
                    kpt(1, list[counter + 2])
                })
                counter = counter + 2; status = "up"
            end
            create:Play()
            create.Completed:Wait()
            gradient.Offset = startingPos
            gradient.Rotation = 0 
            if counter == #list - 1 and status == "up" then
                gradient.Color = s({ 
                    kpt(0, list[1]), 
                    kpt(0.5, list[#list]), 
                    kpt(1, gradient.Color.Keypoints[3].Value)
                })
                counter = 1; status = "down"
            elseif counter == #list and status == "up" then
                gradient.Color = s({
                    kpt(0, list[2]),
                    kpt(0.5, list[1]), 
                    kpt(1, gradient.Color.Keypoints[3].Value)
                })
                counter = 2; status = "down"
            elseif counter <= #list - 2 and status == "up" then
                gradient.Color = s({
                    kpt(0, list[counter + 2]), 
                    kpt(0.5, list[counter + 1]), 
                    kpt(1, gradient.Color.Keypoints[3].Value) 	
                })
                counter = counter + 2; status = "down"
            end
            animate()
        end
        animate()
    end
    coroutine.wrap(NPLHKB_fake_script)()

      DropShadowHolder.Name = "DropShadowHolder"
      DropShadowHolder.Parent = Main
      DropShadowHolder.BackgroundTransparency = 1.000
      DropShadowHolder.BorderSizePixel = 0
      DropShadowHolder.Size = UDim2.new(1, 0, 1, 0)
      DropShadowHolder.ZIndex = 0

      DropShadow.Name = "DropShadow"
      DropShadow.Parent = DropShadowHolder
      DropShadow.AnchorPoint = Vector2.new(0.5, 0.5)
      DropShadow.BackgroundTransparency = 1.000
      DropShadow.Position = UDim2.new(0.5, 0, 0.5, 0)
      DropShadow.Size = UDim2.new(1, 10, 1, 10)
      DropShadow.Image = "rbxassetid://135248895905422"
      DropShadow.ImageColor3 = Color3.fromRGB(255,255,255)
      DropShadow.SliceCenter = Rect.new(49, 49, 450, 450)

      UIGradient.Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)), ColorSequenceKeypoint.new(0.10, Color3.fromRGB(255, 127, 0)), ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 255, 0)), ColorSequenceKeypoint.new(0.30, Color3.fromRGB(0, 255, 0)), ColorSequenceKeypoint.new(0.40, Color3.fromRGB(0, 255, 255)), ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 0, 255)), ColorSequenceKeypoint.new(0.60, Color3.fromRGB(139, 0, 255)), ColorSequenceKeypoint.new(0.70, Color3.fromRGB(255, 0, 0)), ColorSequenceKeypoint.new(0.80, Color3.fromRGB(255, 127, 0)), ColorSequenceKeypoint.new(0.90, Color3.fromRGB(255, 255, 0)), ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 255, 0))}

      local tweeninfo = TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1)
      local tween = TweenService:Create(UIGradient, tweeninfo, {Rotation = 360})
      tween:Play()

      function toggleui()
        toggled = not toggled
        spawn(function() if toggled then wait(0.3) end end)
        Tween(Main, {0.3, 'Sine', 'InOut'}, {
            Size = UDim2.new(0, 424, 0, (toggled and 350 or 254))
        })
      end
      
      -- ===== 右侧内容区 =====
      TabMain.Name = "TabMain"
      TabMain.Parent = Main
      TabMain.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
      TabMain.BackgroundTransparency = 0.65
      TabMain.BorderSizePixel = 0
      TabMain.Position = UDim2.new(0, 118, 0, 28)
      TabMain.Size = UDim2.new(1, -118, 1, -28)
      
      -- ===== 左侧条 + 侧边栏 =====
      SB.Name = "SB"
      SB.Parent = Main
      SB.BackgroundColor3 = Color3.fromRGB(139, 0, 255)
      SB.BackgroundTransparency = 0.25
      SB.BorderSizePixel = 0
      SB.Position = UDim2.new(0, 0, 0, 28)
      SB.Size = UDim2.new(0, 8, 1, -28)
      
      local SBC = Instance.new("UICorner")
      SBC.CornerRadius = UDim.new(0, 0)
      SBC.Parent = SB
      
      Side.Name = "Side"
      Side.Parent = SB
      Side.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
      Side.BackgroundTransparency = 0.3   -- ★ 半透明侧栏
      Side.BorderSizePixel = 0
      Side.ClipsDescendants = true
      Side.Position = UDim2.new(1, 0, 0, 0)
      Side.Size = UDim2.new(0, 110, 1, 0)
      
      SideG.Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, zyColor), ColorSequenceKeypoint.new(1.00, zyColor)}
      SideG.Rotation = 90
      SideG.Parent = Side
      
      TabBtns.Name = "TabBtns"
      TabBtns.Parent = Side
      TabBtns.Active = true
      TabBtns.BackgroundTransparency = 1.000
      TabBtns.BorderSizePixel = 0
      TabBtns.Position = UDim2.new(0, 0, 0, 0)
      TabBtns.Size = UDim2.new(0, 110, 1, 0)
      TabBtns.CanvasSize = UDim2.new(0, 0, 1, 0)
      TabBtns.ScrollBarThickness = 0
      
      TabBtnsL.Name = "TabBtnsL"
      TabBtnsL.Parent = TabBtns
      TabBtnsL.SortOrder = Enum.SortOrder.LayoutOrder
      TabBtnsL.Padding = UDim.new(0, 10)

      TabBtnsL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        TabBtns.CanvasSize = UDim2.new(0, 0, 0, TabBtnsL.AbsoluteContentSize.Y + 18)
      end)

      -- ===== 悬浮开关按钮 =====
      Frame.Parent = dogent
      Frame.BackgroundTransparency = 1.000
      Frame.Position = UDim2.new(0.008, 0, 0.311, 0)
      Frame.Size = UDim2.new(0, 50, 0, 50)
      UICorner.CornerRadius = UDim.new(0, 0)
      UICorner.Parent = Frame

      Open.Parent = Frame
      Open.BackgroundTransparency = 1
      Open.Size = UDim2.new(0, 50, 0, 50)
      Open.Active = true
      Open.Image = "rbxassetid://105163234296672"
      Open.MouseButton1Click:Connect(function()
        Main.Visible = not Main.Visible
      end)
      UICorner_2.CornerRadius = UDim.new(0, 0)
      UICorner_2.Parent = Open
      UIG.Parent = Open
      
      local window = {}
      function window.Tab(window, name, icon)
        local Tab = Instance.new("ScrollingFrame")
        local TabIco = Instance.new("ImageLabel")
        local TabText = Instance.new("TextLabel")
        local TabBtn = Instance.new("TextButton")
        local TabL = Instance.new("UIListLayout")
    
        Tab.Name = "Tab"
        Tab.Parent = TabMain
        Tab.Active = true
        Tab.BackgroundTransparency = 1.000
        Tab.BorderSizePixel = 0
        Tab.Size = UDim2.new(1, 0, 1, 0)
        Tab.ScrollBarThickness = 2
        Tab.Visible = false
        
        TabIco.Name = "TabIco"
        TabIco.Parent = TabBtns
        TabIco.BackgroundTransparency = 1.000
        TabIco.BorderSizePixel = 0
        TabIco.Size = UDim2.new(0, 24, 0, 24)
        TabIco.Image = "rbxassetid://16060333448" or icon and "rbxassetid://"..icon
        TabIco.ImageTransparency = 0.2
        
        TabText.Name = "TabText"
        TabText.Parent = TabIco
        TabText.BackgroundTransparency = 1.000
        TabText.Position = UDim2.new(1.41666663, 0, 0, 0)
        TabText.Size = UDim2.new(0, 76, 0, 24)
        TabText.Font = Enum.Font.GothamSemibold
        TabText.Text = name
        TabText.TextColor3 = ALcolor
        TabText.TextSize = 14.000
        TabText.TextXAlignment = Enum.TextXAlignment.Left
        TabText.TextTransparency = 0.2
        
        TabBtn.Name = "TabBtn"
        TabBtn.Parent = TabIco
        TabBtn.BackgroundTransparency = 1.000
        TabBtn.BorderSizePixel = 0
        TabBtn.Size = UDim2.new(0, 110, 0, 24)
        TabBtn.AutoButtonColor = false
        TabBtn.Text = ""
        
        TabL.Name = "TabL"
        TabL.Parent = Tab
        TabL.SortOrder = Enum.SortOrder.LayoutOrder
        TabL.Padding = UDim.new(0, 4)  
    
        TabBtn.MouseButton1Click:Connect(function()
            spawn(function() Ripple(TabBtn) end)
            switchTab({TabIco, Tab})
        end)
    
        if library.currentTab == nil then switchTab({TabIco, Tab}) end
    
        TabL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
          Tab.CanvasSize = UDim2.new(0, 0, 0, TabL.AbsoluteContentSize.Y + 8)
        end)

        local tab = {}
        function tab.section(tab, name, TabVal)
          local Section = Instance.new("Frame")
          local SectionText = Instance.new("TextLabel")
          local SectionOpen = Instance.new("ImageLabel")
          local SectionOpened = Instance.new("ImageLabel")
          local SectionToggle = Instance.new("ImageButton")
          local Objs = Instance.new("Frame")
          local ObjsL = Instance.new("UIListLayout")
    
          Section.Name = "Section"
          Section.Parent = Tab
          Section.BackgroundTransparency = 1.000
          Section.BorderSizePixel = 0
          Section.ClipsDescendants = true
          Section.Size = UDim2.new(1, -8, 0, 32)
          
          SectionText.Name = "SectionText"
          SectionText.Parent = Section
          SectionText.BackgroundTransparency = 1.000
          SectionText.Position = UDim2.new(0, 34, 0, 0)
          SectionText.Size = UDim2.new(1, -40, 0, 32)
          SectionText.Font = Enum.Font.GothamSemibold
          SectionText.Text = name
          SectionText.TextColor3 = ALcolor
          SectionText.TextSize = 14.000
          SectionText.TextXAlignment = Enum.TextXAlignment.Left
          
          SectionOpen.Name = "SectionOpen"
          SectionOpen.Parent = SectionText
          SectionOpen.BackgroundTransparency = 1
          SectionOpen.BorderSizePixel = 0
          SectionOpen.Position = UDim2.new(0, -28, 0, 3)
          SectionOpen.Size = UDim2.new(0, 26, 0, 26)
          SectionOpen.Image = "rbxassetid://16060333448"
          
          SectionOpened.Name = "SectionOpened"
          SectionOpened.Parent = SectionOpen
          SectionOpened.BackgroundTransparency = 1.000
          SectionOpened.BorderSizePixel = 0
          SectionOpened.Size = UDim2.new(0, 26, 0, 26)
          SectionOpened.Image = "rbxassetid://16060333448"
          SectionOpened.ImageTransparency = 1.000
    
          SectionToggle.Name = "SectionToggle"
          SectionToggle.Parent = SectionOpen
          SectionToggle.BackgroundTransparency = 1
          SectionToggle.BorderSizePixel = 0
          SectionToggle.Size = UDim2.new(0, 26, 0, 26)
          
          Objs.Name = "Objs"
          Objs.Parent = Section
          Objs.BackgroundTransparency = 1
          Objs.BorderSizePixel = 0
          Objs.Position = UDim2.new(0, 6, 0, 32)
          Objs.Size = UDim2.new(1, -12, 0, 0)
    
          ObjsL.Name = "ObjsL"
          ObjsL.Parent = Objs
          ObjsL.SortOrder = Enum.SortOrder.LayoutOrder
          ObjsL.Padding = UDim.new(0, 6) 
          
          local open = TabVal
          if TabVal ~= false then
            Section.Size = UDim2.new(1, -8, 0, open and 32 + ObjsL.AbsoluteContentSize.Y + 8 or 32)
            SectionOpened.ImageTransparency = (open and 0 or 1)
            SectionOpen.ImageTransparency = (open and 1 or 0)
          end
          
          SectionToggle.MouseButton1Click:Connect(function()
            open = not open
            Section.Size = UDim2.new(1, -8, 0, open and 32 + ObjsL.AbsoluteContentSize.Y + 8 or 32)
            SectionOpened.ImageTransparency = (open and 0 or 1)
            SectionOpen.ImageTransparency = (open and 1 or 0)
          end)
    
          ObjsL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if not open then return end
            Section.Size = UDim2.new(1, -8, 0, 32 + ObjsL.AbsoluteContentSize.Y + 8)
          end)
    
          local section = {}
          function section.Button(section, text, callback)
            local callback = callback or function() end
            local BtnModule = Instance.new("Frame")
            local Btn = Instance.new("TextButton")
            local BtnC = Instance.new("UICorner")    
            
            BtnModule.Name = "BtnModule"
            BtnModule.Parent = Objs
            BtnModule.BackgroundTransparency = 1.000
            BtnModule.Size = UDim2.new(1, 0, 0, 32)
            
            Btn.Name = "Btn"
            Btn.Parent = BtnModule
            Btn.BackgroundColor3 = zyColor
            Btn.BorderSizePixel = 0
            Btn.Size = UDim2.new(1, 0, 0, 32)
            Btn.AutoButtonColor = false
            Btn.Font = Enum.Font.GothamSemibold
            Btn.Text = "   " .. text
            Btn.TextColor3 = ALcolor
            Btn.TextSize = 13.000
            Btn.TextXAlignment = Enum.TextXAlignment.Left
            Btn.BackgroundTransparency = ALTransparency
            
            BtnC.CornerRadius = UDim.new(0, 0)
            BtnC.Parent = Btn
    
            Btn.MouseButton1Click:Connect(function()
                spawn(function() Ripple(Btn) end)
                spawn(callback)
            end)
          end
    
          function section:Label(text)
            local LabelModule = Instance.new("Frame")
            local TextLabel = Instance.new("TextLabel")
            LabelModule.Parent = Objs
            LabelModule.BackgroundTransparency = 1.000
            LabelModule.Size = UDim2.new(1, 0, 0, 20)
            TextLabel.Parent = LabelModule
            TextLabel.BackgroundColor3 = zyColor
            TextLabel.Size = UDim2.new(1, 0, 0, 20)
            TextLabel.Font = Enum.Font.GothamSemibold
            TextLabel.Text = text
            TextLabel.TextColor3 = ALcolor
            TextLabel.BackgroundTransparency = ALTransparency
            TextLabel.TextSize = 12.000
            return TextLabel
          end
    
          function section.Toggle(section, text, flag, enabled, callback)
            local callback = callback or function() end
            local enabled = enabled or false
            library.flags[flag] = enabled
    
            local ToggleModule = Instance.new("Frame")
            local ToggleBtn = Instance.new("TextButton")
            local ToggleBtnC = Instance.new("UICorner")
            local ToggleDisable = Instance.new("Frame")
            local ToggleSwitch = Instance.new("Frame")
            local ToggleSwitchC = Instance.new("UICorner")
            local ToggleDisableC = Instance.new("UICorner")
            
            ToggleModule.Parent = Objs
            ToggleModule.BackgroundTransparency = 1.000
            ToggleModule.Size = UDim2.new(1, 0, 0, 32)
            
            ToggleBtn.Parent = ToggleModule
            ToggleBtn.BackgroundColor3 = zyColor
            ToggleBtn.BackgroundTransparency = ALTransparency
            ToggleBtn.BorderSizePixel = 0
            ToggleBtn.Size = UDim2.new(1, 0, 0, 32)
            ToggleBtn.AutoButtonColor = false
            ToggleBtn.Font = Enum.Font.GothamSemibold
            ToggleBtn.Text = "   " .. text
            ToggleBtn.TextColor3 = ALcolor
            ToggleBtn.TextSize = 13.000
            ToggleBtn.TextXAlignment = Enum.TextXAlignment.Left
            ToggleBtnC.CornerRadius = UDim.new(0, 0)
            ToggleBtnC.Parent = ToggleBtn
            
            ToggleDisable.Parent = ToggleBtn
            ToggleDisable.BackgroundColor3 = Background
            ToggleDisable.BackgroundTransparency = 0.5
            ToggleDisable.BorderSizePixel = 0
            ToggleDisable.AnchorPoint = Vector2.new(1, 0.5)
            ToggleDisable.Position = UDim2.new(1, -6, 0.5, 0)
            ToggleDisable.Size = UDim2.new(0, 34, 0, 18)
            
            ToggleSwitch.Parent = ToggleDisable
            ToggleSwitch.BackgroundColor3 = beijingColor
            ToggleSwitch.Size = UDim2.new(0, 20, 0, 18)
            ToggleSwitchC.CornerRadius = UDim.new(0, 0)
            ToggleSwitchC.Parent = ToggleSwitch
            ToggleDisableC.CornerRadius = UDim.new(0, 0)
            ToggleDisableC.Parent = ToggleDisable        
    
            local funcs = {
              SetState = function(self, state)
                if state == nil then state = not library.flags[flag] end
                if library.flags[flag] == state then return end
                TweenService:Create(ToggleSwitch, TweenInfo.new(0.2), {Position = UDim2.new(0, (state and ToggleSwitch.Size.X.Offset / 2 or 0), 0, 0), BackgroundColor3 = (state and Color3.fromRGB(139, 0, 255) or beijingColor)}):Play()
                library.flags[flag] = state
                callback(state)
              end,
              Module = ToggleModule
            }
            if enabled == true then funcs:SetState(true) end
            ToggleBtn.MouseButton1Click:Connect(function() funcs:SetState() end)
            return funcs
          end
    
          function section.Textbox(section, text, flag, default, callback)
            local callback = callback or function() end
            library.flags[flag] = default
            local TextboxModule = Instance.new("Frame")
            local TextboxBack = Instance.new("TextButton")
            local BoxBG = Instance.new("TextButton")
            local TextBox = Instance.new("TextBox")
    
            TextboxModule.Parent = Objs
            TextboxModule.BackgroundTransparency = 1.000
            TextboxModule.Size = UDim2.new(1, 0, 0, 32)
            
            TextboxBack.Parent = TextboxModule
            TextboxBack.BackgroundColor3 = zyColor
            TextboxBack.BackgroundTransparency = ALTransparency
            TextboxBack.BorderSizePixel = 0
            TextboxBack.Size = UDim2.new(1, 0, 0, 32)
            TextboxBack.AutoButtonColor = false
            TextboxBack.Font = Enum.Font.GothamSemibold
            TextboxBack.Text = "   " .. text
            TextboxBack.TextColor3 = ALcolor
            TextboxBack.TextSize = 13.000
            TextboxBack.TextXAlignment = Enum.TextXAlignment.Left
            
            BoxBG.Parent = TextboxBack
            BoxBG.BackgroundColor3 = Background
            BoxBG.BorderSizePixel = 0
            BoxBG.AnchorPoint = Vector2.new(1, 0.5)
            BoxBG.Position = UDim2.new(1, -6, 0.5, 0)
            BoxBG.Size = UDim2.new(0, 72, 0, 22)
            BoxBG.AutoButtonColor = false
            
            TextBox.Parent = BoxBG
            TextBox.BackgroundTransparency = 1.000
            TextBox.BorderSizePixel = 0
            TextBox.Size = UDim2.new(1, 0, 1, 0)
            TextBox.Font = Enum.Font.Gotham
            TextBox.Text = default
            TextBox.TextColor3 = Color3.fromRGB(139, 0, 255)
            TextBox.TextSize = 12.000
    
            TextBox.FocusLost:Connect(function()
              if TextBox.Text == "" then TextBox.Text = default end
              library.flags[flag] = TextBox.Text
              callback(TextBox.Text)
            end)
          end
    
          function section.Slider(section, text, flag, default, min, max, precise, callback)
            local callback = callback or function() end
            min = min or 1; max = max or 10; default = default or min
            library.flags[flag] = default
            local SliderModule = Instance.new("Frame")
            local SliderBack = Instance.new("TextButton")
            local SliderBar = Instance.new("Frame")
            local SliderPart = Instance.new("Frame")
            local SliderValBG = Instance.new("TextButton")
            local SliderValue = Instance.new("TextBox")
            local MinSlider = Instance.new("TextButton")
            local AddSlider = Instance.new("TextButton")   
            
            SliderModule.Parent = Objs
            SliderModule.BackgroundTransparency = 1.000
            SliderModule.Size = UDim2.new(1, 0, 0, 32)
            
            SliderBack.Parent = SliderModule
            SliderBack.BackgroundColor3 = zyColor
            SliderBack.BackgroundTransparency = ALTransparency
            SliderBack.BorderSizePixel = 0
            SliderBack.Size = UDim2.new(1, 0, 0, 32)
            SliderBack.AutoButtonColor = false
            SliderBack.Font = Enum.Font.GothamSemibold
            SliderBack.Text = "   " .. text
            SliderBack.TextColor3 = ALcolor
            SliderBack.TextSize = 13.000
            SliderBack.TextXAlignment = Enum.TextXAlignment.Left
            
            SliderBar.Parent = SliderBack
            SliderBar.AnchorPoint = Vector2.new(0, 0.5)
            SliderBar.BackgroundColor3 = Background
            SliderBar.BackgroundTransparency = ALTransparency
            SliderBar.BorderSizePixel = 0
            SliderBar.Position = UDim2.new(0, 96, 0.5, 0)
            SliderBar.Size = UDim2.new(1, -158, 0, 9)
            
            SliderPart.Parent = SliderBar
            SliderPart.BackgroundColor3 = Color3.fromRGB(139, 0, 255)
            SliderPart.BorderSizePixel = 0
            SliderPart.Size = UDim2.new(0.5, 0, 1, 0)
            
            SliderValBG.Parent = SliderBack
            SliderValBG.BackgroundColor3 = Background
            SliderValBG.BackgroundTransparency = ALTransparency
            SliderValBG.BorderSizePixel = 0
            SliderValBG.AnchorPoint = Vector2.new(1, 0.5)
            SliderValBG.Position = UDim2.new(1, -5, 0.5, 0)
            SliderValBG.Size = UDim2.new(0, 40, 0, 22)
            SliderValBG.AutoButtonColor = false
            
            SliderValue.Parent = SliderValBG
            SliderValue.BackgroundTransparency = 1.000
            SliderValue.BorderSizePixel = 0
            SliderValue.Size = UDim2.new(1, 0, 1, 0)
            SliderValue.Font = Enum.Font.Gotham
            SliderValue.Text = tostring(default)
            SliderValue.TextColor3 = Color3.fromRGB(139, 0, 255)
            SliderValue.TextSize = 12.000
            
            MinSlider.Parent = SliderModule
            MinSlider.BackgroundTransparency = 1.000
            MinSlider.BorderSizePixel = 0
            MinSlider.Position = UDim2.new(0, 72, 0.5, 0)
            MinSlider.AnchorPoint = Vector2.new(0, 0.5)
            MinSlider.Size = UDim2.new(0, 16, 0, 22)
            MinSlider.Font = Enum.Font.Gotham
            MinSlider.Text = "-"
            MinSlider.TextColor3 = ALcolor
            MinSlider.TextSize = 18.000
            
            AddSlider.Parent = SliderModule
            AddSlider.AnchorPoint = Vector2.new(1, 0.5)
            AddSlider.BackgroundTransparency = 1.000
            AddSlider.BorderSizePixel = 0
            AddSlider.Position = UDim2.new(1, -48, 0.5, 0)
            AddSlider.Size = UDim2.new(0, 16, 0, 22)
            AddSlider.Font = Enum.Font.Gotham
            AddSlider.Text = "+"
            AddSlider.TextColor3 = ALcolor
            AddSlider.TextSize = 18.000
            
            local funcs = {
              SetValue = function(self, value)
                local percent = (mouse.X - SliderBar.AbsolutePosition.X) / SliderBar.AbsoluteSize.X
                if value then percent = (value - min) / (max - min) end
                percent = math.clamp(percent, 0, 1)
                if precise then
                  value = value or tonumber(string.format("%.1f", tostring(min + (max - min) * percent)))
                else
                  value = value or math.floor(min + (max - min) * percent)
                end
                library.flags[flag] = tonumber(value)
                SliderValue.Text = tostring(value)
                SliderPart.Size = UDim2.new(percent, 0, 1, 0)
                callback(tonumber(value))
              end
            }
    
            MinSlider.MouseButton1Click:Connect(function()
              funcs:SetValue(math.clamp(library.flags[flag] - 1, min, max))
            end)
            AddSlider.MouseButton1Click:Connect(function()
              funcs:SetValue(math.clamp(library.flags[flag] + 1, min, max))
            end)
            funcs:SetValue(default)
    
            local dragging = false
            SliderBar.InputBegan:Connect(function(input)
              if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                funcs:SetValue(); dragging = true
              end
            end)
            services.UserInputService.InputEnded:Connect(function(input)
              if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                dragging = false
              end
            end)
            services.UserInputService.InputChanged:Connect(function(input)
              if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                funcs:SetValue()
              end
            end)
            return funcs
          end

          function section.Dropdown(section, text, flag, options, callback)
            local callback = callback or function() end
            options = options or {}
            library.flags[flag] = nil
            local DropdownModule = Instance.new("Frame")
            local DropdownTop = Instance.new("TextButton")
            local DropdownOpen = Instance.new("TextButton")
            local DropdownText = Instance.new("TextBox")
            local DropdownModuleL = Instance.new("UIListLayout")
    
            DropdownModule.Parent = Objs
            DropdownModule.BackgroundTransparency = 1.000
            DropdownModule.ClipsDescendants = true
            DropdownModule.Size = UDim2.new(1, 0, 0, 32)
            
            DropdownTop.Parent = DropdownModule
            DropdownTop.BackgroundColor3 = zyColor
            DropdownTop.BackgroundTransparency = ALTransparency
            DropdownTop.BorderSizePixel = 0
            DropdownTop.Size = UDim2.new(1, 0, 0, 32)
            DropdownTop.AutoButtonColor = false
            DropdownTop.Text = ""
            
            DropdownOpen.Parent = DropdownTop
            DropdownOpen.AnchorPoint = Vector2.new(1, 0.5)
            DropdownOpen.BackgroundTransparency = 1.000
            DropdownOpen.BorderSizePixel = 0
            DropdownOpen.Position = UDim2.new(1, -5, 0.5, 0)
            DropdownOpen.Size = UDim2.new(0, 18, 0, 18)
            DropdownOpen.Font = Enum.Font.Gotham
            DropdownOpen.Text = "+"
            DropdownOpen.TextColor3 = ALcolor
            DropdownOpen.TextSize = 20.000
            
            DropdownText.Parent = DropdownTop
            DropdownText.BackgroundTransparency = 1.000
            DropdownText.BorderSizePixel = 0
            DropdownText.Position = UDim2.new(0, 8, 0, 0)
            DropdownText.Size = UDim2.new(1, -32, 0, 32)
            DropdownText.Font = Enum.Font.GothamSemibold
            DropdownText.PlaceholderColor3 = Color3.fromRGB(139, 0, 255)
            DropdownText.PlaceholderText = text
            DropdownText.Text = ""
            DropdownText.TextColor3 = Color3.fromRGB(139, 0, 255)
            DropdownText.TextSize = 13.000
            DropdownText.TextXAlignment = Enum.TextXAlignment.Left
            
            DropdownModuleL.Parent = DropdownModule
            DropdownModuleL.SortOrder = Enum.SortOrder.LayoutOrder
            DropdownModuleL.Padding = UDim.new(0, 3)
    
            local open = false
            local function ToggleDropVis()
              open = not open
              DropdownOpen.Text = (open and "-" or "+")
              DropdownModule.Size = UDim2.new(1, 0, 0, (open and DropdownModuleL.AbsoluteContentSize.Y + 4 or 32))
            end
            DropdownOpen.MouseButton1Click:Connect(ToggleDropVis)
            
            local funcs = {}
            funcs.AddOption = function(self, option)
              local Option = Instance.new("TextButton")
              Option.Name = "Option_" .. option
              Option.Parent = DropdownModule
              Option.BackgroundColor3 = zyColor
              Option.BackgroundTransparency = ALTransparency
              Option.BorderSizePixel = 0
              Option.Size = UDim2.new(1, 0, 0, 22)
              Option.AutoButtonColor = false
              Option.Font = Enum.Font.Gotham
              Option.Text = option
              Option.TextColor3 = ALcolor
              Option.TextSize = 12.000
              Option.MouseButton1Click:Connect(function()
                ToggleDropVis()
                callback(Option.Text)
                DropdownText.Text = Option.Text
                library.flags[flag] = Option.Text
              end)
            end
            funcs.SetOptions = function(self, opts)
              for _, v in next, DropdownModule:GetChildren() do
                if v.Name:match("Option_") then v:Destroy() end
              end
              for _, v in next, opts do funcs:AddOption(v) end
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