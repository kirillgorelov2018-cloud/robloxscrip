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
		and not string.match(lowerSlotName, "^pet%d*$")
		and lowerSlotName ~= "slots"
		and lowerSlotName ~= "frame"
		and lowerSlotName ~= "imagebutton"
		and lowerSlotName ~= "imagelabel"
		and lowerSlotName ~= "textlabel"
	then
		return trim(slot.Name)
	end

	-- 3. Иначе берём первый осмысленный TextLabel (не "+", не "..." и не метку M/N/F/R)
	for _, child in ipairs(slot:GetDescendants()) do
		if child:IsA("TextLabel") and child.Visible then
			local cleaned = trim(child.Text)
			local upper = string.upper(cleaned)
			if not isPlaceholderText(cleaned) and #cleaned > 1
				and upper ~= "M" and upper ~= "N" and upper ~= "F" and upper ~= "R"
				and upper ~= "MEGA" and upper ~= "NEON" and upper ~= "FLY" and upper ~= "RIDE"
			then
				return cleaned
			end
		end
	end

	return nil
end

local function getItemValue(rawName, container)
	if not rawName or rawName == "" then
		return 0, false
	end

	local cleanName = string.lower(trim(rawName))
	local baseValue = VALUES[cleanName]
	if not baseValue then
		return 0, false
	end

	local multiplier = 1
	local bonus = 0
	for _, desc in ipairs(container:GetDescendants()) do
		if desc:IsA("TextLabel") and desc.Visible then
			local tag = string.upper(trim(desc.Text))
			if tag == "M" or tag == "MEGA" then
				multiplier = math.max(multiplier, 14)
			elseif tag == "N" or tag == "NEON" then
				multiplier = math.max(multiplier, 3.8)
			elseif tag == "F" or tag == "FLY" then
				bonus = math.max(bonus, 1.5)
			elseif tag == "R" or tag == "RIDE" then
				bonus = math.max(bonus, 1.0)
			end
		end
	end

	return baseValue * multiplier + bonus, true
end

local function collectCandidateSlots(sideContainer)
	if not sideContainer then
		return {}
	end

	local slotsParent = sideContainer:FindFirstChild("Slots", true) or sideContainer
	local candidates = {}

	for _, child in ipairs(slotsParent:GetChildren()) do
		if child:IsA("GuiObject") and child.Visible then
			local n = string.lower(child.Name)
			if n ~= "uilistlayout" and n ~= "uigridlayout" and n ~= "uipadding" and n ~= "uicorner" and n ~= "uistroke" then
				table.insert(candidates, child)
			end
		end
	end

	return candidates
end

local function calculateSideValue(sideContainer)
	if not sideContainer then
		return 0, 0, 0, {}
	end

	local candidates = collectCandidateSlots(sideContainer)
	local total = 0
	local knownCount = 0
	local detectedCount = 0
	local unknownItems = {}

	for _, slot in ipairs(candidates) do
		if isSlotOccupied(slot) then
			detectedCount += 1
			local itemName = extractSlotItemName(slot)
			if itemName then
				local val, isKnown = getItemValue(itemName, slot)
				if isKnown then
					total += val
					knownCount += 1
				else
					table.insert(unknownItems, itemName)
				end
			else
				table.insert(unknownItems, slot.Name)
			end
		end
	end

	return total, knownCount, detectedCount, unknownItems
end

local function findOfferContainers(tradeFrame)
	local myOffer, theirOffer
	local centerX = tradeFrame.AbsolutePosition.X + tradeFrame.AbsoluteSize.X * 0.5

	for _, desc in ipairs(tradeFrame:GetDescendants()) do
		if desc:IsA("GuiObject") and desc.Visible then
			local n = string.lower(desc.Name)
			if not myOffer and (string.find(n, "myoffer") or string.find(n, "sender") or string.find(n, "player1") or string.find(n, "youroffer")) then
				myOffer = desc
			elseif not theirOffer and (string.find(n, "partneroffer") or string.find(n, "recipient") or string.find(n, "player2") or string.find(n, "theiroffer")) then
				theirOffer = desc
			end
		end
	end

	-- Запасной вариант: два контейнера "Slots" слева и справа от центра окна трейда
	if not myOffer or not theirOffer then
		for _, desc in ipairs(tradeFrame:GetDescendants()) do
			if desc:IsA("GuiObject") and desc.Visible and string.lower(desc.Name) == "slots" then
				local midX = desc.AbsolutePosition.X + desc.AbsoluteSize.X * 0.5
				if midX < centerX and not myOffer then
					myOffer = desc.Parent
				elseif midX >= centerX and not theirOffer then
					theirOffer = desc.Parent
				end
			end
		end
	end

	return myOffer, theirOffer
end

local function checkTrade()
	local tradeFrame = getActiveTradeFrame()
	if not tradeFrame then
		return "Трейд: не активен\n" .. DB_STATUS, Color3.fromRGB(130, 130, 130)
	end

	local myOffer, theirOffer = findOfferContainers(tradeFrame)
	local myVal, myKnown, myDetected, myUnknown = calculateSideValue(myOffer)
	local theirVal, theirKnown, theirDetected, theirUnknown = calculateSideValue(theirOffer)

	local totalDetected = myDetected + theirDetected
	local totalUnknown = #myUnknown + #theirUnknown
	local seenLine = string.format("Предметов: Ты %d | Он %d (%s)", myDetected, theirDetected, DB_STATUS)

	if totalDetected == 0 then
		return "Трейд открыт (ожидание петов...)\n" .. seenLine, Color3.fromRGB(255, 200, 60)
	end

	local diff = theirVal - myVal
	local infoLine = string.format("Ты: %s | Он: %s", formatNum(myVal), formatNum(theirVal))

	if totalUnknown > 0 then
		local firstUnknown = myUnknown[1] or theirUnknown[1] or "?"
		return string.format(
			"⚠️ Нет в базе (%d шт.): %s\n%s\n%s",
			totalUnknown,
			firstUnknown,
			infoLine,
			seenLine
		), Color3.fromRGB(255, 165, 0)
	end

	if theirVal > myVal then
		return string.format("Трейд: В ОКУПЕ (+%s)\n%s\n%s", formatNum(diff), infoLine, seenLine), Color3.fromRGB(0, 255, 127)
	elseif math.abs(diff) < 0.0001 then
		return string.format("Трейд: В НОЛЬ (0.0)\n%s\n%s", infoLine, seenLine), Color3.fromRGB(255, 215, 0)
	else
		return string.format("Трейд: НЕ в окупе (%s)\n%s\n%s", formatNum(diff), infoLine, seenLine), Color3.fromRGB(255, 85, 85)
	end
end

task.spawn(function()
	while screenGui and screenGui.Parent do
		local ok, text, color = pcall(checkTrade)
		if ok then
			updateUI(text, color)
		else
			updateUI("Ошибка чтения трейда\n" .. DB_STATUS, Color3.fromRGB(255, 85, 85))
		end
		task.wait(0.5)
	end
end)
