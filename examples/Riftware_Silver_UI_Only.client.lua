-- Riftware V2-inspired silver UI mockup for Roblox Studio.
-- Place this LocalScript in StarterPlayer > StarterPlayerScripts.
-- IMPORTANT: This is a visual-only sample. Toggles and the slider only change their
-- displayed state; they are not connected to Roblox gameplay, remotes, or targeting.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local previous = PlayerGui:FindFirstChild("RiftwareSilverUIOnly")
if previous then previous:Destroy() end

local COLORS = {
	black = Color3.fromRGB(8, 8, 8),
	panel = Color3.fromRGB(21, 21, 21),
	card = Color3.fromRGB(25, 25, 25),
	cardHover = Color3.fromRGB(31, 31, 32),
	border = Color3.fromRGB(72, 75, 80),
	borderSoft = Color3.fromRGB(49, 51, 54),
	platinum = Color3.fromRGB(224, 226, 230),
	silver = Color3.fromRGB(191, 195, 201),
	steel = Color3.fromRGB(146, 153, 162),	darkSilver = Color3.fromRGB(101, 107, 115),
	muted = Color3.fromRGB(146, 146, 146),
	track = Color3.fromRGB(57, 58, 60),
	knobOff = Color3.fromRGB(135, 138, 142),
	deep = Color3.fromRGB(15, 15, 16),
}

local function make(className: string, props: {[string]: any}, parent: Instance?): Instance
	local object = Instance.new(className)
	for key, value in pairs(props) do
		(object :: any)[key] = value
	end
	if parent then object.Parent = parent end
	return object
end

local function corner(parent: Instance, radius: number)
	make("UICorner", {CornerRadius = UDim.new(0, radius)}, parent)
end

local function stroke(parent: Instance, color: Color3, transparency: number?, thickness: number?)
	return make("UIStroke", {
		Color = color,
		Transparency = transparency or 0,
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function label(parent: Instance, text: string, size: UDim2, position: UDim2, font: Enum.Font, textSize: number, color: Color3, align: Enum.TextXAlignment?)
	return make("TextLabel", {
		BackgroundTransparency = 1,
		Text = text,
		Size = size,
		Position = position,
		Font = font,
		TextSize = textSize,
		TextColor3 = color,
		TextXAlignment = align or Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Active = false,
	}, parent)
end

local screen = make("ScreenGui", {
	Name = "RiftwareSilverUIOnly",
	IgnoreGuiInset = true,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 20,
}, PlayerGui) :: ScreenGui

-- A light scrim keeps the game visible while making the compact window readable.
local scrim = make("Frame", {
	Name = "Scrim",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	BackgroundTransparency = 0.48,
	BorderSizePixel = 0,
}, screen)

local openButton = make("TextButton", {
	Name = "OpenButton",
	Visible = false,
	Size = UDim2.fromOffset(50, 50),
	Position = UDim2.new(0, 18, 0.5, -25),
	BackgroundColor3 = COLORS.panel,
	Text = "RW",
	TextColor3 = COLORS.silver,
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	AutoButtonColor = false,
}, screen) :: TextButton
corner(openButton, 25)
stroke(openButton, COLORS.border, 0.18, 1)

local window = make("Frame", {
	Name = "Window",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(940, 470),
	BackgroundColor3 = COLORS.black,
	BackgroundTransparency = 0.04,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, screen) :: Frame
corner(window, 18)
stroke(window, COLORS.border, 0.12, 1.2)
make("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 18, 19)),
		ColorSequenceKeypoint.new(0.55, COLORS.black),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 12, 13)),
	}),	
	Transparency = NumberSequence.new(0.08),
}, window)

local scale = make("UIScale", {Scale = 1}, window) :: UIScale
local scaleFactor = 1
local windowAnimating = false
local function updateScale()
	local camera = workspace.CurrentCamera
	if not camera then return end
	local viewport = camera.ViewportSize
	-- Keep the panel compact instead of letting the 940×470 design canvas fill a small
	-- logical viewport (common with Roblox's mobile / high-DPI scaling).
	local widthBudget = viewport.X * 0.62
	local heightBudget = viewport.Y * 0.64
	local factor = math.min(widthBudget / 940, heightBudget / 470, 1)
	scaleFactor = math.clamp(factor, 0.28, 1)
	if not windowAnimating then scale.Scale = scaleFactor end
end
updateScale()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

local HEADER_H = 54
local SIDE_W = 142
local header = make("Frame", {
	Name = "Header",
	Size = UDim2.new(1, 0, 0, HEADER_H),
	BackgroundColor3 = Color3.fromRGB(12, 12, 13),
	BackgroundTransparency = 0.1,
	BorderSizePixel = 0,
	ZIndex = 2,
}, window) :: Frame
make("UIGradient", {
	Rotation = 0,
	Color = ColorSequence.new(Color3.fromRGB(27, 27, 28), Color3.fromRGB(13, 13, 14)),
	Transparency = NumberSequence.new(0.18),
}, header)
local headerRule = make("Frame", {
	Size = UDim2.new(1, -28, 0, 1),
	Position = UDim2.new(0, 14, 1, -1),
	BackgroundColor3 = COLORS.borderSoft,
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	ZIndex = 3,
}, header)

local logo = make("Frame", {
	Size = UDim2.fromOffset(30, 30),
	Position = UDim2.new(0, 15, 0.5, -15),
	BackgroundColor3 = Color3.fromRGB(34, 35, 37),
	BorderSizePixel = 0,
	ZIndex = 4,
}, header)
corner(logo, 15)
stroke(logo, COLORS.border, 0.38, 1)
label(logo, "RW", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), Enum.Font.GothamBold, 10, COLORS.platinum, Enum.TextXAlignment.Center)

label(header, "Riftware", UDim2.fromOffset(96, 20), UDim2.new(0, 53, 0, 8), Enum.Font.GothamSemibold, 14, COLORS.platinum)
label(header, "NEVERLOSE", UDim2.fromOffset(92, 14), UDim2.new(0, 54, 0, 27), Enum.Font.GothamMedium, 8, COLORS.muted)

local function chip(text: string, x: number, width: number)
	local button = make("TextButton", {
		Size = UDim2.fromOffset(width, 21),
		Position = UDim2.new(0, x, 0.5, -10),
		BackgroundColor3 = Color3.fromRGB(35, 36, 38),
		Text = text,
		TextColor3 = COLORS.steel,
		Font = Enum.Font.GothamMedium,
		TextSize = 8,
		AutoButtonColor = false,
		ZIndex = 4,
	}, header) :: TextButton
	corner(button, 6)
	stroke(button, COLORS.borderSoft, 0.5, 1)
	button.Activated:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.12), {BackgroundColor3 = COLORS.cardHover}):Play()
		task.delay(0.16, function()
			if button.Parent then
				TweenService:Create(button, TweenInfo.new(0.16), {BackgroundColor3 = Color3.fromRGB(35, 36, 38)}):Play()
			end
		end)
	end)
end
chip("discord.gg/riftware", 220, 112)
chip("@riftwaretwf", 339, 92)
chip("v2 · Mobile & PC", 438, 104)

-- Drag from the free part of the header; chips and window buttons stay clickable.
local dragHandle = make("TextButton", {
	Name = "WindowDragHandle",
	Size = UDim2.new(0, 280, 1, 0),
	Position = UDim2.new(0, 545, 0, 0),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	ZIndex = 4,
}, header) :: TextButton
local draggingWindow = false
local dragInputPosition = Vector2.zero
local dragWindowPosition = window.Position
dragHandle.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingWindow = true
		dragInputPosition = input.Position
		dragWindowPosition = window.Position
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if not draggingWindow then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		local delta = input.Position - dragInputPosition
		window.Position = UDim2.new(dragWindowPosition.X.Scale, dragWindowPosition.X.Offset + delta.X,
			dragWindowPosition.Y.Scale, dragWindowPosition.Y.Offset + delta.Y)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingWindow = false
	end
end)

local windowControls = make("Frame", {
	Size = UDim2.fromOffset(90, 28),
	Position = UDim2.new(1, -103, 0.5, -14),
	BackgroundTransparency = 1,
	ZIndex = 5,
}, header)
local controlLayout = make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 4),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, windowControls)

local body = make("Frame", {
	Name = "Body",
	Position = UDim2.new(0, 0, 0, HEADER_H),
	Size = UDim2.new(1, 0, 1, -HEADER_H),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
}, window) :: Frame

local sidebar = make("Frame", {
	Name = "Sidebar",
	Size = UDim2.new(0, SIDE_W, 1, 0),
	BackgroundColor3 = Color3.fromRGB(13, 13, 14),
	BackgroundTransparency = 0.18,
	BorderSizePixel = 0,
}, body)
local sidePadding = make("UIPadding", {
	PaddingTop = UDim.new(0, 11),
	PaddingLeft = UDim.new(0, 9),
	PaddingRight = UDim.new(0, 9),
}, sidebar)
local navList = make("Frame", {
	Name = "Navigation",
	Size = UDim2.new(1, 0, 1, -4),
	BackgroundTransparency = 1,
}, sidebar)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Vertical,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Top,
	Padding = UDim.new(0, 3),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, navList)
make("Frame", {
	Size = UDim2.new(0, 1, 1, -20),
	Position = UDim2.new(1, -1, 0, 10),
	BackgroundColor3 = COLORS.border,
	BackgroundTransparency = 0.72,
	BorderSizePixel = 0,
}, sidebar)

local content = make("Frame", {
	Name = "Content",
	Position = UDim2.new(0, SIDE_W, 0, 0),
	Size = UDim2.new(1, -SIDE_W, 1, 0),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
}, body)

local pageTitle = label(content, "Gun", UDim2.new(1, -40, 0, 24), UDim2.new(0, 18, 0, 11), Enum.Font.GothamBold, 17, COLORS.platinum)
local targetGlyph = label(content, "◎", UDim2.fromOffset(18, 22), UDim2.new(0, 0, 0, 11), Enum.Font.GothamBold, 17, COLORS.silver, Enum.TextXAlignment.Center)
local gunPage = make("ScrollingFrame", {
	Name = "GunPage",
	Position = UDim2.new(0, 0, 0, 0),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(0, 0, 0, 416),
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ScrollBarThickness = 2,
	ScrollBarImageColor3 = COLORS.steel,
	ScrollBarImageTransparency = 0.6,
}, content) :: ScrollingFrame
local placeholder = make("Frame", {
	Name = "PlaceholderPage",
	Position = UDim2.new(0, 0, 0, 0),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Visible = false,
}, content)
label(placeholder, "VISUAL-ONLY SAMPLE", UDim2.new(1, -40, 0, 18), UDim2.new(0, 20, 0, 56), Enum.Font.GothamBold, 10, COLORS.steel)
label(placeholder, "This category is a navigation preview.\nNo gameplay actions are attached to this interface.", UDim2.new(1, -40, 0, 46), UDim2.new(0, 20, 0, 81), Enum.Font.Gotham, 11, COLORS.muted)

local function sectionTag(text: string, y: number)
	local tag = label(gunPage, text, UDim2.new(1, -36, 0, 13), UDim2.new(0, 18, 0, y), Enum.Font.GothamBold, 8, COLORS.muted)
	tag.TextXAlignment = Enum.TextXAlignment.Left
	return tag
end

local function featureCard(name: string, title: string, description: string, y: number, order: number)
	local card = make("Frame", {
		Name = name,
		Size = UDim2.new(1, -36, 0, 48),
		Position = UDim2.new(0, 18, 0, y),
		BackgroundColor3 = COLORS.card,
		BorderSizePixel = 0,
		LayoutOrder = order,
	}, gunPage)
	corner(card, 12)
	local cardStroke = stroke(card, COLORS.borderSoft, 0.45, 1) :: UIStroke
	card.MouseEnter:Connect(function()
		TweenService:Create(card, TweenInfo.new(0.14), {BackgroundColor3 = COLORS.cardHover}):Play()
		TweenService:Create(cardStroke, TweenInfo.new(0.14), {Transparency = 0.22}):Play()
	end)
	card.MouseLeave:Connect(function()
		TweenService:Create(card, TweenInfo.new(0.16), {BackgroundColor3 = COLORS.card}):Play()
		TweenService:Create(cardStroke, TweenInfo.new(0.16), {Transparency = 0.45}):Play()
	end)
	local titleLabel = label(card, title, UDim2.new(1, -78, 0, 16), UDim2.new(0, 12, 0, 7), Enum.Font.GothamSemibold, 11, COLORS.platinum)
	local descriptionLabel = label(card, description, UDim2.new(1, -80, 0, 14), UDim2.new(0, 12, 0, 24), Enum.Font.Gotham, 9, COLORS.muted)
	titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	descriptionLabel.TextTruncate = Enum.TextTruncate.AtEnd
	return card
end

sectionTag("SILENT AIM", 39)
local silentCard = featureCard("SilentAimCard", "Silent Aim (Gun)", "Shots resolve on the murderer. Camera never moves.", 57, 1)
sectionTag("GUN", 111)
local triggerCard = featureCard("TriggerbotCard", "Triggerbot", "Shoots when the murderer is inside the FOV circle.", 129, 2)

-- Visual-only state store: controls below never call gameplay code.
local uiState = {
	SilentAim = true,
	Triggerbot = true,
	AutoShoot = true,
	AutoGrab = false,
	TriggerFov = 120,
}

local function makeToggle(parent: Instance, key: string, initial: boolean, order: number)
	uiState[key] = initial
	local track = make("Frame", {
		Name = key .. "VisualTrack",
		Size = UDim2.fromOffset(36, 20),
		Position = UDim2.new(1, -52, 0.5, -10),
		BackgroundColor3 = initial and COLORS.silver or COLORS.track,
		BorderSizePixel = 0,
		LayoutOrder = order,
	}, parent)
	corner(track, 10)
	stroke(track, initial and COLORS.silver or COLORS.border, 0.45, 1)
	local knob = make("Frame", {
		Name = "VisualKnob",
		Size = UDim2.fromOffset(14, 14),
		Position = initial and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
		BackgroundColor3 = initial and COLORS.deep or COLORS.knobOff,
		BorderSizePixel = 0,
		ZIndex = track.ZIndex + 1,
	}, track)
	corner(knob, 7)
	local hit = make("TextButton", {
		Name = "ToggleVisualOnly",
		Size = UDim2.new(1, 12, 1, 12),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = knob.ZIndex + 1,
	}, track) :: TextButton
	hit.Activated:Connect(function()
		local nextState = not uiState[key]
		uiState[key] = nextState
		TweenService:Create(track, TweenInfo.new(0.17, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			BackgroundColor3 = nextState and COLORS.silver or COLORS.track,
		}):Play()
		TweenService:Create(knob, TweenInfo.new(0.17, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = nextState and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
			BackgroundColor3 = nextState and COLORS.deep or COLORS.knobOff,
		}):Play()
	end)
	return track
end

makeToggle(silentCard, "SilentAim", true, 1)
makeToggle(triggerCard, "Triggerbot", true, 2)

local sliderCard = make("Frame", {
	Name = "TriggerFovCard",
	Size = UDim2.new(1, -36, 0, 56),
	Position = UDim2.new(0, 18, 0, 185),
	BackgroundColor3 = COLORS.card,
	BorderSizePixel = 0,
	LayoutOrder = 3,
}, gunPage)
corner(sliderCard, 12)
stroke(sliderCard, COLORS.borderSoft, 0.45, 1)
label(sliderCard, "Trigger FOV (px)", UDim2.new(1, -80, 0, 17), UDim2.new(0, 12, 0, 6), Enum.Font.GothamSemibold, 11, COLORS.platinum)
local valueLabel = label(sliderCard, "120", UDim2.fromOffset(42, 16), UDim2.new(1, -54, 0, 6), Enum.Font.GothamMedium, 10, COLORS.steel, Enum.TextXAlignment.Right)
local sliderTrack = make("Frame", {
	Name = "SliderTrack",
	Size = UDim2.new(1, -24, 0, 4),
	Position = UDim2.new(0, 12, 1, -14),
	BackgroundColor3 = COLORS.track,
	BorderSizePixel = 0,
}, sliderCard) :: Frame
corner(sliderTrack, 2)
local sliderFill = make("Frame", {
	Name = "SliderActiveSilver",
	Size = UDim2.new(0.5, 0, 1, 0),
	BackgroundColor3 = COLORS.silver,
	BorderSizePixel = 0,
}, sliderTrack)
corner(sliderFill, 2)
local sliderKnob = make("Frame", {
	Name = "SliderKnob",
	Size = UDim2.fromOffset(12, 12),
	Position = UDim2.new(0.5, -6, 0.5, -6),
	BackgroundColor3 = COLORS.platinum,
	BorderSizePixel = 0,
	ZIndex = 5,
}, sliderTrack)
corner(sliderKnob, 6)
stroke(sliderKnob, COLORS.steel, 0.18, 1)
local sliderInput = make("TextButton", {
	Name = "SliderInputVisualOnly",
	Size = UDim2.new(1, 0, 0, 26),
	Position = UDim2.new(0, 0, 0.5, -13),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	ZIndex = 6,
}, sliderTrack) :: TextButton
local draggingSlider = false
local function setSliderFromX(x: number)
	local startX = sliderTrack.AbsolutePosition.X
	local width = math.max(1, sliderTrack.AbsoluteSize.X)
	local fraction = math.clamp((x - startX) / width, 0, 1)
	local value = math.floor(fraction * 240 + 0.5)
	uiState.TriggerFov = value
	valueLabel.Text = tostring(value)
	local exact = value / 240
	sliderFill.Size = UDim2.new(exact, 0, 1, 0)
	sliderKnob.Position = UDim2.new(exact, -6, 0.5, -6)
end
sliderInput.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingSlider = true
		setSliderFromX(input.Position.X)
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if not draggingSlider then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		setSliderFromX(input.Position.X)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingSlider = false
	end
end)

local autoShootCard = featureCard("AutoShootCard", "Auto Shoot Murderer", "Pulls the trigger on a timer, aimed by silent aim.", 251, 4)
local autoGrabCard = featureCard("AutoGrabCard", "Auto Grab Dropped Gun", "Teleports onto the gun when the sheriff drops it.", 307, 5)
makeToggle(autoShootCard, "AutoShoot", true, 4)
makeToggle(autoGrabCard, "AutoGrab", false, 5)

local CATEGORIES = {
	{title = "Combat", icon = "⊕"},
	{title = "Halloween", icon = "♢"},
	{title = "Knife", icon = "╱"},
	{title = "Gun", icon = "◎"},
	{title = "ESP", icon = "◉"},
	{title = "Fling", icon = "↗"},
	{title = "Auto Farm", icon = "⌕"},
	{title = "Character", icon = "♙"},
	{title = "Spawner", icon = "✣"},
	{title = "Crosshair", icon = "+"},
	{title = "Config", icon = "⚙"},
}

local navButtons: {[string]: TextButton} = {}
local selectedCategory = "Gun"
local function paintNavButton(button: TextButton, selected: boolean)
	local backing = button:FindFirstChild("Backing") :: Frame
	local icon = button:FindFirstChild("Icon") :: TextLabel
	local name = button:FindFirstChild("CategoryName") :: TextLabel
	local line = backing:FindFirstChildOfClass("UIStroke")
	TweenService:Create(backing, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		BackgroundColor3 = selected and Color3.fromRGB(37, 38, 40) or COLORS.deep,
		BackgroundTransparency = selected and 0.05 or 1,
	}):Play()
	if line then
		TweenService:Create(line, TweenInfo.new(0.16), {
			Transparency = selected and 0.22 or 1,
			Color = COLORS.silver,
		}):Play()
	end
	icon.TextColor3 = selected and COLORS.platinum or COLORS.muted
	name.TextColor3 = selected and COLORS.platinum or COLORS.muted
end

local function selectCategory(name: string)
	selectedCategory = name
	pageTitle.Text = name
	targetGlyph.Visible = name == "Gun"
	gunPage.Visible = name == "Gun"
	placeholder.Visible = name ~= "Gun"
	for category, button in pairs(navButtons) do
		paintNavButton(button, category == selectedCategory)
	end
end

for index, entry in ipairs(CATEGORIES) do
	local button = make("TextButton", {
		Name = entry.title .. "Navigation",
		Size = UDim2.new(1, 0, 0, 27),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = index,
	}, navList) :: TextButton
	local backing = make("Frame", {
		Name = "Backing",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = COLORS.deep,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
	}, button) :: Frame
	corner(backing, 8)
	stroke(backing, COLORS.silver, 1, 1)
	local icon = label(button, entry.icon, UDim2.fromOffset(20, 24), UDim2.new(0, 7, 0.5, -12), Enum.Font.GothamMedium, 13, COLORS.muted, Enum.TextXAlignment.Center)
	icon.Name = "Icon"
	local name = label(button, entry.title, UDim2.new(1, -36, 1, 0), UDim2.new(0, 33, 0, 0), Enum.Font.GothamMedium, 10, COLORS.muted)
	name.Name = "CategoryName"
	button.Activated:Connect(function() selectCategory(entry.title) end)
	button.MouseEnter:Connect(function()
		if selectedCategory ~= entry.title then
			TweenService:Create(backing, TweenInfo.new(0.12), {BackgroundTransparency = 0.62}):Play()
		end
	end)
	button.MouseLeave:Connect(function()
		if selectedCategory ~= entry.title then
			TweenService:Create(backing, TweenInfo.new(0.14), {BackgroundTransparency = 1}):Play()
		end
	end)
	navButtons[entry.title] = button
end
selectCategory("Gun")

local function controlButton(symbol: string, order: number, action: () -> ())
	local button = make("TextButton", {
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = COLORS.deep,
		BackgroundTransparency = 1,
		Text = symbol,
		TextColor3 = COLORS.muted,
		Font = Enum.Font.GothamMedium,
		TextSize = symbol == "×" and 18 or 13,
		AutoButtonColor = false,
		LayoutOrder = order,
		ZIndex = 6,
	}, windowControls) :: TextButton
	button.Activated:Connect(action)
	button.MouseEnter:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.12), {TextColor3 = COLORS.platinum}):Play()
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.14), {TextColor3 = COLORS.muted}):Play()
	end)
	return button
end

local minimized = false
local maximized = false
local function setMinimized(value: boolean)
	minimized = value
	local targetWidth = maximized and 1080 or 940
	local targetHeight = value and HEADER_H or (maximized and 580 or 470)
	if value then
		body.Visible = false
	else
		window.Size = UDim2.fromOffset(targetWidth, HEADER_H)
		body.Visible = true
	end
	TweenService:Create(window, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(targetWidth, targetHeight),
	}):Play()
end

controlButton("−", 1, function()
	setMinimized(not minimized)
end)
controlButton("□", 2, function()
	maximized = not maximized
	setMinimized(minimized)
end)
controlButton("×", 3, function()
	if windowAnimating then return end
	windowAnimating = true
	TweenService:Create(scale, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
		Scale = scaleFactor * 0.95,
	}):Play()
	TweenService:Create(scrim, TweenInfo.new(0.16), {BackgroundTransparency = 1}):Play()
	task.delay(0.17, function()
		window.Visible = false
		scrim.Visible = false
		openButton.Visible = true
		scrim.BackgroundTransparency = 0.48
		scale.Scale = scaleFactor
		windowAnimating = false
	end)
end)
openButton.Activated:Connect(function()
	window.Visible = true
	scrim.Visible = true
	openButton.Visible = false
	minimized = false
	body.Visible = true
	window.Size = UDim2.fromOffset(maximized and 1080 or 940, maximized and 580 or 470)
	windowAnimating = true
	scale.Scale = scaleFactor * 0.95
	scrim.BackgroundTransparency = 1
	TweenService:Create(scale, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Scale = scaleFactor,
	}):Play()
	TweenService:Create(scrim, TweenInfo.new(0.2), {BackgroundTransparency = 0.48}):Play()
	task.delay(0.21, function() windowAnimating = false end)
end)
