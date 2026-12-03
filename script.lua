local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Резервная база (сработает, если values.json недоступен)
local VALUES = {
	["bat dragon"] = 298,
	["shadow dragon"] = 217,
	["giraffe"] = 148,
	["frost dragon"] = 100,
	["owl"] = 78,
	["parrot"] = 62,
	["crow"] = 56,
	["arctic reindeer"] = 18.0,
	["cow"] = 10.5,
	["turtle"] = 8.4,
	["kangaroo"] = 6.5,
	["strawberry shortcake bat dragon"] = 5.5,
	["chocolate chip bat dragon"] = 5.0,
	["unicorn"] = 1.5,
	["dragon"] = 0.8,
	["ride potion"] = 1.2,
	["fly potion"] = 1.9,
}

local VALUES_URL = "https://raw.githubusercontent.com/kirillgorelov2018-cloud/robloxscrip/refs/heads/main/values.json?v=" .. tostring(os.time())
local DB_STATUS = "База: резерв (17)"

local function trim(s)
	if type(s) ~= "string" then
		return ""
	end
	return string.gsub(s, "^%s*(.-)%s*$", "%1")
end

local function loadAllValues()
	local ok, rawData = pcall(function()
		return game:HttpGet(VALUES_URL)
	end)

	if ok and type(rawData) == "string" and rawData ~= "" then
		local decodeOk, parsed = pcall(function()
			return HttpService:JSONDecode(rawData)
		end)

		if decodeOk and type(parsed) == "table" then
			local count = 0
			for petName, price in pairs(parsed) do
				if type(petName) == "string" and type(price) == "number" then
					VALUES[string.lower(trim(petName))] = price
					count += 1
				end
			end
			DB_STATUS = "База: OK (" .. tostring(count) .. ")"
			return true
		end
	end

	DB_STATUS = "База: ОШИБКА JSON (резерв)"
	return false
end

loadAllValues()

-- Удаляем старый GUI при повторном запуске
local existingGui = PlayerGui:FindFirstChild("AdoptMe_TradeValueCheck")
if existingGui then
	existingGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AdoptMe_TradeValueCheck"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = PlayerGui

local statusFrame = Instance.new("Frame")
statusFrame.Name = "StatusFrame"
statusFrame.AnchorPoint = Vector2.new(0.5, 0)
statusFrame.Size = UDim2.new(0, 280, 0, 64)
statusFrame.Position = UDim2.new(0.5, 0, 0, 16)
statusFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
statusFrame.BorderSizePixel = 0
statusFrame.Active = true
statusFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = statusFrame

local border = Instance.new("UIStroke")
border.Color = Color3.fromRGB(120, 120, 120)
border.Thickness = 2
border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
border.Parent = statusFrame

local padding = Instance.new("UIPadding")
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.PaddingTop = UDim.new(0, 6)
padding.PaddingBottom = UDim.new(0, 6)
padding.Parent = statusFrame

local label = Instance.new("TextLabel")
label.Name = "StatusLabel"
label.Size = UDim2.new(1, 0, 1, 0)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextSize = 14
label.Font = Enum.Font.GothamBold
label.Text = "Трейд: не активен\n" .. DB_STATUS
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextYAlignment = Enum.TextYAlignment.Center
label.Parent = statusFrame

-- Перетаскивание плашки
do
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	statusFrame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = statusFrame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	statusFrame.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			statusFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

local lastText = ""
local lastColor = nil

local function updateUI(statusText, borderColor)
	if statusText == lastText and borderColor == lastColor then
		return
	end

	lastText = statusText
	lastColor = borderColor
	label.Text = statusText

	local maxLineWidth = 0
	local lineCount = 0
	for line in string.gmatch(statusText .. "\n", "(.-)\n") do
		lineCount += 1
		local ok, bounds = pcall(function()
			return TextService:GetTextSize(line, label.TextSize, label.Font, Vector2.new(1200, 120))
		end)
		local w = (ok and bounds and bounds.X) or (#line * 8)
		if w > maxLineWidth then
			maxLineWidth = w
		end
	end

	local height = math.max(42, lineCount * 19 + 14)
	statusFrame.Size = UDim2.new(0, math.ceil(maxLineWidth) + 28, 0, height)
	border.Color = borderColor
end

local function formatNum(n)
	local rounded = math.floor(n * 1000 + 0.5) / 1000
	local s = string.format("%.3f", rounded)
	s = string.gsub(s, "0+$", "")
	s = string.gsub(s, "%.$", ".0")
	return s
end

local function isGuiVisible(obj)
	local cur = obj
	while cur and cur ~= PlayerGui do
		if cur:IsA("GuiObject") and not cur.Visible then
			return false
		end
		cur = cur.Parent
	end
	return true
end

local function getActiveTradeFrame()
	local tradeApp = PlayerGui:FindFirstChild("TradeApp")
	if not tradeApp then
		return nil
	end

	local frame = tradeApp:FindFirstChild("Frame")
	if frame and frame:IsA("GuiObject") and isGuiVisible(frame) then
		return frame
	end

	for _, desc in ipairs(tradeApp:GetDescendants()) do
		if desc:IsA("GuiObject") and isGuiVisible(desc) then
			local n = string.lower(desc.Name)
			if n == "frame" or n == "tradeframe" or string.find(n, "trade") then
				if desc.AbsoluteSize.X > 250 and desc.AbsoluteSize.Y > 150 then
					return desc
				end
			end
		end
	end

	return nil
end

local function isPlaceholderText(txt)
	local t = trim(txt)
	return t == "" or t == "+" or t == "..." or t == "…" or string.match(t, "^%d+$") ~= nil
end

local function isIgnoredImageName(name)
	local n = string.lower(name)
	return string.find(n, "plus") ~= nil
		or string.find(n, "add") ~= nil
		or string.find(n, "background") ~= nil
		or string.find(n, "bg") ~= nil
		or string.find(n, "slot") ~= nil
		or string.find(n, "border") ~= nil
		or string.find(n, "lock") ~= nil
end

local function isSlotOccupied(slot)
	local attrName = slot:GetAttribute("ItemName") or slot:GetAttribute("PetName")
	if typeof(attrName) == "string" and trim(attrName) ~= "" then
		return true
	end

	for _, desc in ipairs(slot:GetDescendants()) do
		if desc:IsA("TextLabel") and desc.Visible and not isPlaceholderText(desc.Text) then
			local upper = string.upper(trim(desc.Text))
			if upper ~= "M" and upper ~= "N" and upper ~= "F" and upper ~= "R" and upper ~= "MEGA" and upper ~= "NEON" and upper ~= "FLY" and upper ~= "RIDE" then
				return true
			end
		elseif (desc:IsA("ImageLabel") or desc:IsA("ImageButton")) and desc.Visible and desc.Image ~= "" then
			if not isIgnoredImageName(desc.Name) then
				return true
			end
		end
	end

	if (slot:IsA("ImageLabel") or slot:IsA("ImageButton")) and slot.Image ~= "" and not isIgnoredImageName(slot.Name) then
		return true
	end

	return false
end

local function extractSlotItemName(slot)
	local attrName = slot:GetAttribute("ItemName") or slot:GetAttribute("PetName")
	if typeof(attrName) == "string" and trim(attrName) ~= "" then
		return trim(attrName)
	end

	-- 1. Сначала ищем видимый TextLabel, чьё имя в нижнем регистре есть в базе VALUES
	for _, child in ipairs(slot:GetDescendants()) do
		if child:IsA("TextLabel") and child.Visible then
			local cleaned = trim(child.Text)
			if not isPlaceholderText(cleaned) then
				if VALUES[string.lower(cleaned)] then
					return cleaned
				end
			end
		end
	end

	-- 2. Если прямого совпадения нет, пробуем имя самого слота (если оно не техническое)
	local lowerSlotName = string.lower(trim(slot.Name))
	if lowerSlotName ~= ""
		and not string.match(lowerSlotName, "^item%d*$")
		and not string.match(lowerSlotName, "^slot%d*$")
		and not string.match(lowerSlotName, "^
