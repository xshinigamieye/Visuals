-- DEMON // CYBER SYSTEM : visual-only loading screen
-- Put this as a LocalScript in: StarterPlayer > StarterPlayerScripts
-- (or StarterGui). It loads up to 98% and then stays there.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ========= SETTINGS =========
local TITLE        = "DEMON // CYBER SYSTEM"
local SUBTITLE     = "INITIALIZING VISUAL MODULE"
local BOTTOM_TEXT  = "INITIALIZING VISUAL MODULE"
local TARGET       = 98      -- stops here
local DURATION     = 9       -- roughly how many seconds to reach the target

local COLOR_BG       = Color3.fromRGB(3, 8, 18)
local COLOR_PANEL    = Color3.fromRGB(4, 16, 38)
local COLOR_BORDER   = Color3.fromRGB(30, 125, 255)
local COLOR_TITLE    = Color3.fromRGB(0, 180, 255)
local COLOR_SUB      = Color3.fromRGB(170, 200, 255)
local COLOR_PERCENT  = Color3.fromRGB(0, 212, 255)
local COLOR_BAR      = Color3.fromRGB(0, 170, 255)
local COLOR_BAR_BG   = Color3.fromRGB(18, 38, 70)
local COLOR_BOTTOM   = Color3.fromRGB(95, 184, 255)
-- ============================

local FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)

-- Remove old copy if the script runs twice
local old = playerGui:FindFirstChild("CyberLoadingScreen")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "CyberLoadingScreen"
gui.IgnoreGuiInset = true          -- covers the whole screen
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- Full-screen background
local bg = Instance.new("Frame")
bg.Name = "Background"
bg.Size = UDim2.fromScale(1, 1)
bg.BackgroundColor3 = COLOR_BG
bg.BorderSizePixel = 0
bg.Active = true -- blocks clicks behind it
bg.Parent = gui

-- Centered panel
local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromScale(0.8, 0.726)
panel.BackgroundColor3 = COLOR_PANEL
panel.BorderSizePixel = 0
panel.Parent = bg

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 36)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = COLOR_BORDER
panelStroke.Thickness = 3
panelStroke.Parent = panel

-- Helper to make text labels
local function makeLabel(name, text, color, yCenter, height, maxSize)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, yCenter)
	label.Size = UDim2.fromScale(0.9, height)
	label.BackgroundTransparency = 1
	label.FontFace = FONT
	label.Text = text
	label.TextColor3 = color
	label.TextScaled = true
	label.Parent = panel

	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = maxSize
	limit.Parent = label

	return label
end

makeLabel("Title",    TITLE,    COLOR_TITLE,   0.156, 0.14, 64)
makeLabel("Subtitle", SUBTITLE, COLOR_SUB,     0.328, 0.09, 40)
local percentLabel = makeLabel("Percent", "0%", COLOR_PERCENT, 0.51, 0.17, 90)
local bottomLabel  = makeLabel("Status", BOTTOM_TEXT .. "...", COLOR_BOTTOM, 0.806, 0.09, 40)

-- Progress bar background
local barBg = Instance.new("Frame")
barBg.Name = "BarBackground"
barBg.AnchorPoint = Vector2.new(0.5, 0.5)
barBg.Position = UDim2.fromScale(0.5, 0.685)
barBg.Size = UDim2.fromScale(0.835, 0.056)
barBg.BackgroundColor3 = COLOR_BAR_BG
barBg.BorderSizePixel = 0
barBg.Parent = panel

local barBgCorner = Instance.new("UICorner")
barBgCorner.CornerRadius = UDim.new(1, 0)
barBgCorner.Parent = barBg

-- Progress bar fill
local barFill = Instance.new("Frame")
barFill.Name = "BarFill"
barFill.Size = UDim2.fromScale(0, 1)
barFill.BackgroundColor3 = COLOR_BAR
barFill.BorderSizePixel = 0
barFill.Parent = barBg

local barFillCorner = Instance.new("UICorner")
barFillCorner.CornerRadius = UDim.new(1, 0)
barFillCorner.Parent = barFill

-- Animated dots on the bottom text
task.spawn(function()
	local step = 0
	while gui.Parent do
		step = (step % 3) + 1
		bottomLabel.Text = BOTTOM_TEXT .. string.rep(".", step)
		task.wait(0.4)
	end
end)

-- Loading logic (random speed, stops at TARGET)
task.spawn(function()
	local current = 0
	local rng = Random.new()
	local averageStep = TARGET / (DURATION / 0.1)

	while current < TARGET do
		current = math.min(TARGET, current + rng:NextNumber(averageStep * 0.3, averageStep * 1.7))
		local shown = math.floor(current)

		percentLabel.Text = shown .. "%"
		TweenService:Create(
			barFill,
			TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = UDim2.fromScale(shown / 100, 1) }
		):Play()

		-- occasional short pauses to feel more "real"
		if rng:NextInteger(1, 12) == 1 then
			task.wait(rng:NextNumber(0.2, 0.5))
		else
			task.wait(0.1)
		end
	end

	-- Final state: stays at 98%
	percentLabel.Text = TARGET .. "%"
	barFill.Size = UDim2.fromScale(TARGET / 100, 1)
end)
