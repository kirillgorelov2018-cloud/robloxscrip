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
statusFrame.Size = UDim2.new(0, 320, 0, 72)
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
label.TextSize = 13
label.Font = Enum.Font.GothamBold
label.Text = "Трейд: не активен\n" .. DB_STATUS
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextYAlignment = Enum.TextYAlignment.Center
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
			return TextService:GetTextSize(line, label.TextSize, label.Font, Vector2.new(1600, 140))
		end)
		local w = (ok and bounds and bounds.X) or (#line * 8)
		if w > maxLineWidth then
			maxLineWidth = w
		end
	end

	local height = math.max(44, lineCount * 18 + 14)
	statusFrame.Size = UDim2.new(0, math.min(math.ceil(maxLineWidth) + 28, 920), 0, height)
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

local function getNegotiationFrame()
	local tradeApp = PlayerGui:FindFirstChild("TradeApp")
	if not tradeApp then
		return nil
	end

	local frame = tradeApp:FindFirstChild("Frame")
	if not frame or not frame:IsA("GuiObject") or not isGuiVisible(frame) then
		return nil
	end

	local neg = frame:FindFirstChild("NegotiationFrame", true)
	if neg and neg:IsA("GuiObject") and isGuiVisible(neg) then
		return neg
	end

	return frame
end

local function isPlayerName(txt, partnerName)
	local lower = string.lower(trim(txt))
	if lower == "" then
		return false
	end
	if lower == string.lower(LocalPlayer.Name) or lower == string.lower(LocalPlayer.DisplayName) then
		return true
	end
	if partnerName and lower == string.lower(partnerName) then
		return true
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if lower == string.lower(plr.Name) or lower == string.lower(plr.DisplayName) then
			return true
		end
	end
	return false
end

local function isSystemOrUiLabel(txt, partnerName)
	local t = trim(txt)
	local lower = string.lower(t)
	if t == "" or t == "+" or t == "..." or t == "…" or string.match(t, "^%d+$") then
		return true
	end
	if lower == "trade" or lower == "decline" or string.find(lower, "accept", 1, true) then
		return true
	end
	if string.find(lower, "added ", 1, true) or string.find(lower, "removed ", 1, true) then
		return true
	end
	if isPlayerName(t, partnerName) then
		return true
	end
	return false
end

local function extractNameFromObject(obj, partnerName)
	for _, attr in ipairs({ "ItemName", "PetName", "Name", "Kind", "Id" }) do
		local val = obj:GetAttribute(attr)
		if typeof(val) == "string" and trim(val) ~= "" then
			local cleaned = trim(val)
			if not isPlayerName(cleaned, partnerName) and VALUES[string.lower(cleaned)] then
				return cleaned
			end
		end
	end

	for _, desc in ipairs(obj:GetDescendants()) do
		if isGuiVisible(desc) and (desc:IsA("TextLabel") or desc:IsA("TextButton")) then
			local cleaned = trim(desc.Text)
			if not isSystemOrUiLabel(cleaned, partnerName) and VALUES[string.lower(cleaned)] then
				return cleaned
			end
		end
	end

	for _, desc in ipairs(obj:GetDescendants()) do
		if isGuiVisible(desc) and (desc:IsA("TextLabel") or desc:IsA("TextButton")) then
			local cleaned = trim(desc.Text)
			local upper = string.upper(cleaned)
			if not isSystemOrUiLabel(cleaned, partnerName) and #cleaned > 1
				and upper ~= "M" and upper ~= "N" and upper ~= "F" and upper ~= "R"
				and upper ~= "MEGA" and upper ~= "NEON" and upper ~= "FLY" and upper ~= "RIDE"
			then
				return cleaned
			end
		end
	end

	return nil
end

local function getItemPrice(rawName, scope)
	if not rawName or rawName == "" then
		return 0, false
	end

	local clean = string.lower(trim(rawName))
	local base = VALUES[clean]
	if not base then
		return 0, false
	end

	local mult = 1
	local bonus = 0
	if scope then
		for _, desc in ipairs(scope:GetDescendants()) do
			if isGuiVisible(desc) and (desc:IsA("TextLabel") or desc:IsA("TextButton")) then
				local tag = string.upper(trim(desc.Text))
				if tag == "M" or tag == "MEGA" then
					mult = math.max(mult, 14)
				elseif tag == "N" or tag == "NEON" then
					mult = math.max(mult, 3.8)
				elseif tag == "F" or tag == "FLY" then
					bonus = math.max(bonus, 1.5)
				elseif tag == "R" or tag == "RIDE" then
					bonus = math.max(bonus, 1.0)
				end
			end
		end
	end

	return base * mult + bonus, true
end

local function detectPartnerName(tradeRoot)
	for _, desc in ipairs(tradeRoot:GetDescendants()) do
		if isGuiVisible(desc) and (desc:IsA("TextLabel") or desc:IsA("TextButton")) then
			local txt = trim(desc.Text)
			local actor = string.match(txt, "^(.-)%s+added%s+.+%.$")
			if actor and string.lower(trim(actor)) ~= string.lower(LocalPlayer.Name) then
				return trim(actor)
			end
		end
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			for _, desc in ipairs(tradeRoot:GetDescendants()) do
				if isGuiVisible(desc) and (desc:IsA("TextLabel") or desc:IsA("TextButton")) then
					local lower = string.lower(trim(desc.Text))
					if lower == string.lower(plr.Name) or lower == string.lower(plr.DisplayName) then
						return plr.Name
					end
				end
			end
		end
	end

	return nil
end

local function collectSideItems(negFrame, isRightSide, partnerName)
	local centerX = negFrame.AbsolutePosition.X + negFrame.AbsoluteSize.X * 0.5
	local items = {}
	local seen = {}

	for _, desc in ipairs(negFrame:GetDescendants()) do
		if desc ~= statusFrame and desc ~= label and desc:IsA("GuiObject") and isGuiVisible(desc) then
			local n = string.lower(desc.Name)
			if n ~= "tradeicon" and n ~= "body" and n ~= "negotiationframe" and n ~= "uilistlayout" and n ~= "uigridlayout" then
				local midX = desc.AbsolutePosition.X + desc.AbsoluteSize.X * 0.5
				local onRight = midX >= centerX
				if onRight == isRightSide then
					local foundName = extractNameFromObject(desc, partnerName)
					if foundName then
						local key = string.lower(foundName) .. "@" .. tostring(math.floor(desc.AbsolutePosition.X)) .. ":" .. tostring(math.floor(desc.AbsolutePosition.Y))
						if not seen[key] then
							seen[key] = true
							local price, known = getItemPrice(foundName, desc)
							table.insert(items, {
								name = foundName,
								price = price,
								known = known,
							})
						end
					end
				end
			end
		end
	end

	return items
end

local function collectChatItems(tradeRoot, partnerName)
	local myItems = {}
	local theirItems = {}

	for _, desc in ipairs(tradeRoot:GetDescendants()) do
		if isGuiVisible(desc) and (desc:IsA("TextLabel") or desc:IsA("TextButton")) then
			local txt = trim(desc.Text)
			local actor, itemName = string.match(txt, "^(.-)%s+added%s+(.+)%.$")
			if actor and itemName then
				local cleanActor = string.lower(trim(actor))
				local cleanItem = trim(itemName)
				local price, known = getItemPrice(cleanItem, tradeRoot)
				local entry = { name = cleanItem, price = price, known = known }

				if cleanActor == string.lower(LocalPlayer.Name) or cleanActor == string.lower(LocalPlayer.DisplayName) then
					table.insert(myItems, entry)
				elseif partnerName and cleanActor == string.lower(partnerName) then
					table.insert(theirItems, entry)
				else
					table.insert(theirItems, entry)
				end
			end
		end
	end

	return myItems, theirItems
end

local function sumSide(items)
	local total = 0
	local unknown = {}
	for _, it in ipairs(items) do
		if it.known then
			total += it.price
		else
			table.insert(unknown, it.name)
		end
	end
	return total, unknown
end

local function checkTrade()
	local negFrame = getNegotiationFrame()
	if not negFrame then
		return "Трейд: не активен\n" .. DB_STATUS, Color3.fromRGB(130, 130, 130)
	end

	local tradeRoot = negFrame.Parent or negFrame
	local partnerName = detectPartnerName(tradeRoot)

	local myItems = collectSideItems(negFrame, false, partnerName)
	local theirItems = collectSideItems(negFrame, true, partnerName)

	if #myItems == 0 and #theirItems == 0 then
		local chatMy, chatTheir = collectChatItems(tradeRoot, partnerName)
		if #chatMy > 0 or #chatTheir > 0 then
			myItems = chatMy
			theirItems = chatTheir
		end
	end

	local totalCount = #myItems + #theirItems
	local seenLine = string.format("Предметов: Ты %d | Он %d (%s)", #myItems, #theirItems, DB_STATUS)

	if totalCount == 0 then
		return "Трейд открыт (ожидание петов...)\n" .. seenLine, Color3.fromRGB(255, 200, 60)
	end

	local myVal, myUnknown = sumSide(myItems)
	local theirVal, theirUnknown = sumSide(theirItems)
	local unknownCount = #myUnknown + #theirUnknown
	local infoLine = string.format("Ты: %s | Он: %s", formatNum(myVal), formatNum(theirVal))

	if unknownCount > 0 then
		local firstUnknown = myUnknown[1] or theirUnknown[1] or "?"
		return string.format(
			"⚠️ Нет в базе (%d шт.): %s\n%s\n%s",
			unknownCount,
			firstUnknown,
			infoLine,
			seenLine
		), Color3.fromRGB(255, 165, 0)
	end

	local diff = theirVal - myVal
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
