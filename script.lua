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

local function trim(s)
	if type(s) ~= "string" then
		return ""
	end
	return string.gsub(s, "^%s*(.-)%s*$", "%1")
end

local function normalizeText(s)
	if type(s) ~= "string" then
		return ""
	end
	local noTags = string.gsub(s, "<[^>]->", "")
	noTags = string.gsub(noTags, "\194\160", " ")
	noTags = string.gsub(noTags, "\r", "\n")
	return noTags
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
			for petName, price in pairs(parsed) do
				if type(petName) == "string" and type(price) == "number" then
					VALUES[string.lower(trim(petName))] = price
				end
			end
			return true
		end
	end

	return false
end

loadAllValues()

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

local shadowFrame = Instance.new("Frame")
shadowFrame.Name = "ShadowFrame"
shadowFrame.AnchorPoint = Vector2.new(0.5, 0)
shadowFrame.Size = UDim2.new(0, 320, 0, 64)
shadowFrame.Position = UDim2.new(0.5, 0, 0, 20)
shadowFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
shadowFrame.BackgroundTransparency = 0.55
shadowFrame.BorderSizePixel = 0
shadowFrame.Parent = screenGui

local shadowCorner = Instance.new("UICorner")
shadowCorner.CornerRadius = UDim.new(0, 14)
shadowCorner.Parent = shadowFrame

local statusFrame = Instance.new("Frame")
statusFrame.Name = "StatusFrame"
statusFrame.AnchorPoint = Vector2.new(0.5, 0)
statusFrame.Size = UDim2.new(0, 320, 0, 64)
statusFrame.Position = UDim2.new(0.5, 0, 0, 18)
statusFrame.BackgroundColor3 = Color3.fromRGB(16, 19, 26)
statusFrame.BackgroundTransparency = 0.05
statusFrame.BorderSizePixel = 0
statusFrame.Active = true
statusFrame.Parent = screenGui

local frameGradient = Instance.new("UIGradient")
frameGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 35, 48)),
	ColorSequenceKeypoint.new(0.55, Color3.fromRGB(20, 24, 34)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 17, 24)),
})
frameGradient.Rotation = 125
frameGradient.Parent = statusFrame

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 13)
corner.Parent = statusFrame

local border = Instance.new("UIStroke")
border.Color = Color3.fromRGB(110, 122, 150)
border.Thickness = 1.6
border.Transparency = 0.15
border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
border.Parent = statusFrame

local accentBar = Instance.new("Frame")
accentBar.Name = "AccentBar"
accentBar.Size = UDim2.new(0, 4, 1, -20)
accentBar.Position = UDim2.new(0, 12, 0, 10)
accentBar.BackgroundColor3 = Color3.fromRGB(148, 163, 184)
accentBar.BorderSizePixel = 0
accentBar.Parent = statusFrame

local accentBarCorner = Instance.new("UICorner")
accentBarCorner.CornerRadius = UDim.new(1, 0)
accentBarCorner.Parent = accentBar

local label = Instance.new("TextLabel")
label.Name = "StatusLabel"
label.Size = UDim2.new(1, -38, 1, -14)
label.Position = UDim2.new(0, 25, 0, 7)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.fromRGB(248, 250, 252)
label.TextSize = 14
label.Font = Enum.Font.GothamMedium
label.LineHeight = 1.22
label.Text = "Ожидание трейда"
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextYAlignment = Enum.TextYAlignment.Center
label.RichText = true
label.Parent = statusFrame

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
			local newPos = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
			statusFrame.Position = newPos
			shadowFrame.Position = UDim2.new(
				newPos.X.Scale,
				newPos.X.Offset,
				newPos.Y.Scale,
				newPos.Y.Offset + 2
			)
		end
	end)
end

local lastText = ""
local lastColor = nil

local function stripRichText(s)
	return string.gsub(s or "", "<[^>]->", "")
end

local function updateUI(statusText, accentColor)
	if statusText == lastText and accentColor == lastColor then
		return
	end

	lastText = statusText
	lastColor = accentColor
	label.Text = statusText
	accentBar.BackgroundColor3 = accentColor

	local plain = stripRichText(statusText)
	local maxLineWidth = 0
	local lineCount = 0
	for line in string.gmatch(plain .. "\n", "(.-)\n") do
		lineCount += 1
		local ok, bounds = pcall(function()
			return TextService:GetTextSize(line, label.TextSize, label.Font, Vector2.new(1800, 180))
		end)
		local w = (ok and bounds and bounds.X) or (#line * 8)
		if w > maxLineWidth then
			maxLineWidth = w
		end
	end

	local height = (lineCount >= 2) and 64 or 44
	local width = math.min(math.ceil(maxLineWidth) + 46, 1100)
	statusFrame.Size = UDim2.new(0, width, 0, height)
	shadowFrame.Size = UDim2.new(0, width, 0, height)
	shadowFrame.Position = UDim2.new(
		statusFrame.Position.X.Scale,
		statusFrame.Position.X.Offset,
		statusFrame.Position.Y.Scale,
		statusFrame.Position.Y.Offset + 2
	)
	border.Color = accentColor
end

local function formatNum(n)
	local rounded = math.floor(n * 1000 + 0.5) / 1000
	local s = string.format("%.3f", rounded)
	s = string.gsub(s, "0+$", "")
	s = string.gsub(s, "%.$", ".0")
	return s
end

local function isTradeWindowVisible()
	local tradeApp = PlayerGui:FindFirstChild("TradeApp")
	local f = tradeApp and tradeApp:FindFirstChild("Frame")
	return f ~= nil and f:IsA("GuiObject") and f.Visible
end

local myItems = {}
local theirItems = {}
local prevLogLines = {}
local wasOpen = false

local function resetSession()
	myItems = {}
	theirItems = {}
	prevLogLines = {}
end

local function isMe(actor)
	local low = string.lower(trim(actor))
	return low == string.lower(LocalPlayer.Name) or low == string.lower(LocalPlayer.DisplayName)
end

local function extractEventFromLine(rawLine)
	local clean = trim(string.gsub(rawLine, "%s+", " "))
	if clean == "" or string.sub(clean, 1, 1) == "*" then
		return nil
	end

	local beforeAdded, itemAdded = string.match(clean, "^(.-)%s+added%s+([^%.]+)%.?$")
	if beforeAdded and itemAdded then
		local actor = string.match(trim(beforeAdded), "([%w_%.%-]+)$") or trim(beforeAdded)
		return trim(actor), "added", trim(itemAdded)
	end

	local beforeRemoved, itemRemoved = string.match(clean, "^(.-)%s+removed%s+([^%.]+)%.?$")
	if beforeRemoved and itemRemoved then
		local actor = string.match(trim(beforeRemoved), "([%w_%.%-]+)$") or trim(beforeRemoved)
		return trim(actor), "removed", trim(itemRemoved)
	end

	return nil
end

local function applyEvent(actor, action, item)
	local target = isMe(actor) and myItems or theirItems
	if action == "added" then
		table.insert(target, item)
	elseif action == "removed" then
		for i = #target, 1, -1 do
			if string.lower(target[i]) == string.lower(item) then
				table.remove(target, i)
				break
			end
		end
	end
end

local function collectCurrentLogLines()
	local lines = {}
	for _, desc in ipairs(PlayerGui:GetDescendants()) do
		if desc ~= statusFrame and desc ~= label and (desc:IsA("TextLabel") or desc:IsA("TextButton")) then
			local raw = desc.Text
			if type(raw) == "string" and raw ~= "" then
				local norm = normalizeText(raw)
				for part in string.gmatch(norm .. "\n", "(.-)\n") do
					local actor, action, item = extractEventFromLine(part)
					if actor then
						table.insert(lines, actor .. "|" .. action .. "|" .. item)
					end
				end
			end
		end
	end
	return lines
end

local function logsMatchPrefix(currentLines, oldLines)
	if #currentLines < #oldLines then
		return false
	end
	for i = 1, #oldLines do
		if currentLines[i] ~= oldLines[i] then
			return false
		end
	end
	return true
end

local function scanEvents()
	local currentLines = collectCurrentLogLines()

	if logsMatchPrefix(currentLines, prevLogLines) then
		for i = #prevLogLines + 1, #currentLines do
			local actor, action, item = string.match(currentLines[i], "^(.-)|(.-)|(.+)$")
			if actor and action and item then
				applyEvent(actor, action, item)
			end
		end
	else
		myItems = {}
		theirItems = {}
		for i = 1, #currentLines do
			local actor, action, item = string.match(currentLines[i], "^(.-)|(.-)|(.+)$")
			if actor and action and item then
				applyEvent(actor, action, item)
			end
		end
	end

	prevLogLines = currentLines
end

local function lookupPrice(rawName)
	local base = string.lower(trim(rawName))
	if base == "" then
		return 0, false
	end

	local noParens = trim(string.gsub(base, "%b()", ""))
	local tries = {
		base,
		noParens,
		"mega neon " .. base,
		"neon " .. base,
	}
	if noParens ~= "" and noParens ~= base then
		table.insert(tries, "mega neon " .. noParens)
		table.insert(tries, "neon " .. noParens)
	end

	for _, t in ipairs(tries) do
		local norm = trim(string.gsub(t, "%s+", " "))
		if norm ~= "" and VALUES[norm] then
			return VALUES[norm], true
		end
	end

	return 0, false
end

local function sumItems(list)
	local total = 0
	local unknown = {}
	for _, name in ipairs(list) do
		local price, known = lookupPrice(name)
		if known then
			total += price
		else
			table.insert(unknown, name)
		end
	end
	return total, unknown
end

local function checkTrade()
	if not isTradeWindowVisible() then
		if wasOpen then
			wasOpen = false
			resetSession()
		end
		return "<font color='#94A3B8'><b>Трейд не активен</b></font>", Color3.fromRGB(100, 116, 139)
	end

	wasOpen = true
	scanEvents()

	if (#myItems + #theirItems) == 0 then
		return "<font color='#FDE68A'><b>Трейд открыт</b></font>\n<font color='#CBD5E1'>Ожидание предметов...</font>", Color3.fromRGB(245, 158, 11)
	end

	local myVal, myUnknown = sumItems(myItems)
	local theirVal, theirUnknown = sumItems(theirItems)
	local unknownCount = #myUnknown + #theirUnknown
	local totalsLine = string.format(
		"<font color='#93C5FD'>Ты:</font> <font color='#F8FAFC'><b>%s</b></font> <font color='#64748B'>(%d)</font>   <font color='#475569'>|</font>   <font color='#C4B5FD'>Он:</font> <font color='#F8FAFC'><b>%s</b></font> <font color='#64748B'>(%d)</font>",
		formatNum(myVal),
		#myItems,
		formatNum(theirVal),
		#theirItems
	)

	local unknownNote = ""
	if unknownCount > 0 then
		local firstUnknown = myUnknown[1] or theirUnknown[1] or "?"
		if unknownCount == 1 then
			unknownNote = string.format("  <font color='#FBBF24'>(нет в базе: %s)</font>", firstUnknown)
		else
			unknownNote = string.format("  <font color='#FBBF24'>(нет в базе: %s +%d)</font>", firstUnknown, unknownCount - 1)
		end
	end

	local diff = theirVal - myVal
	local topLine
	local accent

	if theirVal > myVal then
		topLine = string.format("<font color='#34D399'><b>В ОКУПЕ   +%s</b></font>%s", formatNum(diff), unknownNote)
		accent = (unknownCount > 0) and Color3.fromRGB(245, 158, 11) or Color3.fromRGB(16, 185, 129)
	elseif math.abs(diff) < 0.0001 then
		topLine = string.format("<font color='#FACC15'><b>В НОЛЬ   0.0</b></font>%s", unknownNote)
		accent = (unknownCount > 0) and Color3.fromRGB(245, 158, 11) or Color3.fromRGB(234, 179, 8)
	else
		topLine = string.format("<font color='#F87171'><b>НЕ В ОКУПЕ   %s</b></font>%s", formatNum(diff), unknownNote)
		accent = (unknownCount > 0) and Color3.fromRGB(245, 158, 11) or Color3.fromRGB(239, 68, 68)
	end

	return topLine .. "\n" .. totalsLine, accent
end

task.spawn(function()
	while screenGui and screenGui.Parent do
		local ok, text, color = pcall(checkTrade)
		if ok then
			updateUI(text, color)
		else
			updateUI("<font color='#F87171'><b>Ошибка обновления</b></font>", Color3.fromRGB(239, 68, 68))
		end
		task.wait(0.5)
	end
end)
