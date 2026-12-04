local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	repeat
		task.wait(0.1)
		LocalPlayer = Players.LocalPlayer
	until LocalPlayer
end

local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
if not PlayerGui then
	return
end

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
	["strawberry shortcake bat dragon"] = 40,
	["chocolate chip bat dragon"] = 5.0,
	["unicorn"] = 1.5,
	["dragon"] = 0.14,
	["ride potion"] = 1.2,
	["fly potion"] = 1.9,
}

local VALUES_URL = "https://raw.githubusercontent.com/kirillgorelov2018-cloud/robloxscrip/refs/heads/main/values.json"

local EMPTY_SLOT_IMAGE_IDS = {
	["2601369711"] = true,
}

-- Короткое окно (сек) для допрорисовки бейджей при изменении состава
local BADGE_GRACE_TIME = 0.35

local function trim(s)
	if type(s) ~= "string" then
		return ""
	end
	return (string.gsub(s, "^%s*(.-)%s*$", "%1"))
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

local function mergeTableValues(tbl)
	if type(tbl) ~= "table" then
		return
	end
	for petName, price in pairs(tbl) do
		if type(petName) == "string" then
			local key = string.lower(trim(string.gsub(petName, "%s+", " ")))
			if key ~= "" and type(price) == "number" then
				VALUES[key] = price
			end
		end
	end
end

pcall(function()
	local old = PlayerGui:FindFirstChild("AdoptMe_TradeValueCheck")
	if old then
		old:Destroy()
	end
end)

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AdoptMe_TradeValueCheck"
screenGui.ResetOnSpawn = false
pcall(function()
	screenGui.IgnoreGuiInset = true
end)
pcall(function()
	screenGui.DisplayOrder = 999
end)
screenGui.Parent = PlayerGui

local shadowFrame = Instance.new("Frame")
shadowFrame.Name = "ShadowFrame"
shadowFrame.AnchorPoint = Vector2.new(0.5, 0)
shadowFrame.Size = UDim2.new(0, 280, 0, 56)
shadowFrame.Position = UDim2.new(0.5, 0, 0, 20)
shadowFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
shadowFrame.BackgroundTransparency = 0.55
shadowFrame.BorderSizePixel = 0
shadowFrame.Parent = screenGui

local statusFrame = Instance.new("Frame")
statusFrame.Name = "StatusFrame"
statusFrame.AnchorPoint = Vector2.new(0.5, 0)
statusFrame.Size = UDim2.new(0, 280, 0, 56)
statusFrame.Position = UDim2.new(0.5, 0, 0, 18)
statusFrame.BackgroundColor3 = Color3.fromRGB(16, 19, 26)
statusFrame.BackgroundTransparency = 0.05
statusFrame.BorderSizePixel = 0
statusFrame.Active = true
statusFrame.Parent = screenGui

pcall(function()
	local c1 = Instance.new("UICorner")
	c1.CornerRadius = UDim.new(0, 14)
	c1.Parent = shadowFrame

	local c2 = Instance.new("UICorner")
	c2.CornerRadius = UDim.new(0, 13)
	c2.Parent = statusFrame
end)

local accentBar = Instance.new("Frame")
accentBar.Name = "AccentBar"
accentBar.Size = UDim2.new(0, 4, 1, -16)
accentBar.Position = UDim2.new(0, 12, 0, 8)
accentBar.BackgroundColor3 = Color3.fromRGB(148, 163, 184)
accentBar.BorderSizePixel = 0
accentBar.Parent = statusFrame

local label = Instance.new("TextLabel")
label.Name = "StatusLabel"
label.Size = UDim2.new(1, -32, 1, -10)
label.Position = UDim2.new(0, 24, 0, 5)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.fromRGB(248, 250, 252)
label.TextSize = 13
label.Font = Enum.Font.GothamMedium
label.Text = "Загрузка базы..."
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextYAlignment = Enum.TextYAlignment.Center
label.RichText = true
label.Parent = statusFrame

pcall(function()
	local dragging = false
	local dragStart = nil
	local startPos = nil

	statusFrame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = statusFrame.Position
		end
	end)

	statusFrame.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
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
end)

local function loadRemoteValues()
	local url = VALUES_URL .. "?v=" .. tostring(os.time())
	local ok, raw = pcall(function()
		return game:HttpGet(url)
	end)
	if not ok or type(raw) ~= "string" or raw == "" then
		ok, raw = pcall(function()
			return HttpService:GetAsync(url)
		end)
	end
	if ok and type(raw) == "string" and raw ~= "" then
		local decOk, parsed = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if decOk and type(parsed) == "table" then
			mergeTableValues(parsed)
			return true
		end
	end
	return false
end

local dbLoaded = loadRemoteValues()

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
		local w = #line * 7.5
		pcall(function()
			local b = TextService:GetTextSize(line, label.TextSize, label.Font, Vector2.new(1200, 120))
			if b and b.X > 0 then
				w = b.X
			end
		end)
		if w > maxLineWidth then
			maxLineWidth = w
		end
	end

	local height = (lineCount >= 2) and 56 or 40
	local width = math.min(math.max(math.ceil(maxLineWidth) + 42, 210), 520)
	statusFrame.Size = UDim2.new(0, width, 0, height)
	shadowFrame.Size = UDim2.new(0, width, 0, height)
	shadowFrame.Position = UDim2.new(
		statusFrame.Position.X.Scale,
		statusFrame.Position.X.Offset,
		statusFrame.Position.Y.Scale,
		statusFrame.Position.Y.Offset + 2
	)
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
local lastListSig = ""
local lastListChangeTime = 0

local function resetSession()
	myItems = {}
	theirItems = {}
	prevLogLines = {}
	lastListSig = ""
	lastListChangeTime = 0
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
	local cleanItem = trim(item)
	if cleanItem == "" then
		return
	end

	if action == "added" then
		table.insert(target, cleanItem)
	elseif action == "removed" then
		for i = #target, 1, -1 do
			if string.lower(target[i]) == string.lower(cleanItem) then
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

local function detectSlotModifiers(slot)
	local hasMega = false
	local hasNeon = false
	local hasFly = false
	local hasRide = false

	local slotPos = slot.AbsolutePosition
	local slotSize = slot.AbsoluteSize

	for _, d in ipairs(slot:GetDescendants()) do
		if d:IsA("GuiObject") and d.Visible then
			local sz = d.AbsoluteSize
			local pos = d.AbsolutePosition
			local relY = pos.Y - slotPos.Y
			local relX = pos.X - slotPos.X

			local isLowerBadgeArea = (relY >= slotSize.Y * 0.45) and (relX >= slotSize.X * 0.2)
			if sz.X >= 4 and sz.X <= 32 and sz.Y >= 4 and sz.Y <= 32 and isLowerBadgeArea then
				local n = string.lower(d.Name)
				if n == "mega" or n == "m" or n == "m_badge" or n == "megabadge" then
					hasMega = true
				elseif n == "neon" or n == "n" or n == "n_badge" or n == "neonbadge" then
					hasNeon = true
				elseif n == "fly" or n == "flyable" or n == "f" or n == "f_badge" or n == "flybadge" then
					hasFly = true
				elseif n == "ride" or n == "rideable" or n == "r" or n == "r_badge" or n == "ridebadge" then
					hasRide = true
				end

				if d:IsA("TextLabel") or d:IsA("TextButton") then
					local t = string.lower(trim(normalizeText(d.Text)))
					if t == "m" or t == "mega" then
						hasMega = true
					elseif t == "n" or t == "neon" then
						hasNeon = true
					elseif t == "f" or t == "fly" then
						hasFly = true
					elseif t == "r" or t == "ride" then
						hasRide = true
					end
				end
			end
		end
	end

	local prefix = ""
	if hasMega then
		prefix = "mega neon "
	elseif hasNeon then
		prefix = "neon "
	end

	if hasFly and hasRide then
		prefix = prefix .. "fly ride "
	elseif hasFly then
		prefix = prefix .. "fly "
	elseif hasRide then
		prefix = prefix .. "ride "
	end

	return trim(prefix)
end

local function scanTradeGridSlots(isMySide)
	local tradeApp = PlayerGui:FindFirstChild("TradeApp")
	local frame = tradeApp and tradeApp:FindFirstChild("Frame")
	if not frame then
		return {}
	end

	local midX = frame.AbsolutePosition.X + (frame.AbsoluteSize.X * 0.5)
	local slots = {}

	for _, desc in ipairs(frame:GetDescendants()) do
		if desc:IsA("GuiObject") and desc.Visible then
			local sz = desc.AbsoluteSize
			if sz.X >= 48 and sz.X <= 145 and sz.Y >= 48 and sz.Y <= 145 and math.abs(sz.X - sz.Y) <= 15 then
				local centerX = desc.AbsolutePosition.X + (sz.X * 0.5)
				local relY = desc.AbsolutePosition.Y - frame.AbsolutePosition.Y
				if relY > 35 and (centerX < midX) == isMySide then
					local hasRealItem = false

					for _, child in ipairs(desc:GetDescendants()) do
						if child:IsA("GuiObject") and child.Visible then
							if child:IsA("ViewportFrame") then
								hasRealItem = true
							elseif child:IsA("ImageLabel") or child:IsA("ImageButton") then
								local imgStr = tostring(child.Image)
								local imgId = string.match(imgStr, "(%d+)") or ""
								local csz = child.AbsoluteSize

								if imgStr ~= "" and not EMPTY_SLOT_IMAGE_IDS[imgId] and (csz.X >= 28 or csz.Y >= 28) then
									hasRealItem = true
								end
							end
						end
					end

					if hasRealItem then
						table.insert(slots, {
							x = desc.AbsolutePosition.X,
							y = desc.AbsolutePosition.Y,
							prefix = detectSlotModifiers(desc),
						})
					end
				end
			end
		end
	end

	table.sort(slots, function(a, b)
		if math.abs(a.y - b.y) > 15 then
			return a.y < b.y
		end
		return a.x < b.x
	end)

	local uniqueSlots = {}
	for _, s in ipairs(slots) do
		local dup = false
		for _, u in ipairs(uniqueSlots) do
			if math.abs(s.x - u.x) < 12 and math.abs(s.y - u.y) < 12 then
				if s.prefix ~= "" and u.prefix == "" then
					u.prefix = s.prefix
				end
				dup = true
				break
			end
		end
		if not dup then
			table.insert(uniqueSlots, s)
		end
	end

	local prefixes = {}
	for _, u in ipairs(uniqueSlots) do
		table.insert(prefixes, u.prefix)
	end

	return prefixes
end

local function expandShorthand(s)
	local out = trim(string.gsub(s, "%s+", " "))
	out = string.gsub(out, "^mfr%s+", "mega neon fly ride ")
	out = string.gsub(out, "^nfr%s+", "neon fly ride ")
	out = string.gsub(out, "^fr%s+", "fly ride ")
	out = string.gsub(out, "^mr%s+", "mega neon ride ")
	out = string.gsub(out, "^mf%s+", "mega neon fly ")
	out = string.gsub(out, "^nr%s+", "neon ride ")
	out = string.gsub(out, "^nf%s+", "neon fly ")
	out = string.gsub(out, "^r%s+", "ride ")
	out = string.gsub(out, "^f%s+", "fly ")
	return trim(string.gsub(out, "%s+", " "))
end

local function enrichSideItems(list, isMySide)
	local slotPrefixes = scanTradeGridSlots(isMySide)
	local out = {}
	local slotCountMatches = (#slotPrefixes >= #list)
	local anyPrefix = false

	for idx, rawName in ipairs(list) do
		local clean = trim(string.gsub(string.lower(trim(rawName)), "%s+", " "))
		clean = trim(string.gsub(clean, "%b()", ""))
		clean = expandShorthand(clean)

		local pref = slotPrefixes[idx] or ""
		if pref ~= "" then
			anyPrefix = true
		end

		local chosen = clean
		if pref ~= "" then
			local cand = trim(pref .. " " .. clean)
			if type(VALUES[cand]) == "number" then
				chosen = cand
			end
		end

		table.insert(out, chosen)
	end

	return out, slotCountMatches, anyPrefix
end

local function lookupPrice(rawName)
	local key = trim(string.gsub(string.lower(trim(rawName)), "%s+", " "))
	if key == "" then
		return 0, false
	end
	if type(VALUES[key]) == "number" then
		return VALUES[key], true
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
	local dbTag = dbLoaded and "" or " <font color='#FBBF24'>[офлайн-база]</font>"

	if not isTradeWindowVisible() then
		if wasOpen then
			wasOpen = false
			resetSession()
		end
		return "<font color='#94A3B8'><b>Трейд не активен</b></font>" .. dbTag, Color3.fromRGB(100, 116, 139)
	end

	wasOpen = true
	scanEvents()

	if (#myItems + #theirItems) == 0 then
		lastListSig = ""
		return "<font color='#FDE68A'><b>Трейд открыт</b></font>" .. dbTag .. "\n<font color='#CBD5E1'>Ожидание предметов...</font>", Color3.fromRGB(245, 158, 11)
	end

	local listParts = {}
	for _, x in ipairs(myItems) do table.insert(listParts, "M:" .. string.lower(x)) end
	for _, x in ipairs(theirItems) do table.insert(listParts, "T:" .. string.lower(x)) end
	local listSig = table.concat(listParts, ";")

	local now = os.clock()
	if listSig ~= lastListSig then
		lastListSig = listSig
		lastListChangeTime = now
	end

	local enrichedMy, mySlotsReady, myAnyPrefix = enrichSideItems(myItems, true)
	local enrichedTheir, theirSlotsReady, theirAnyPrefix = enrichSideItems(theirItems, false)

	local slotsReady = mySlotsReady and theirSlotsReady
	local hasAnyPrefix = myAnyPrefix or theirAnyPrefix

	-- Если список предметов только что изменился и слоты/бейджи ещё не успели прорисоваться,
	-- ждём короткое окно BADGE_GRACE_TIME, но выходим сразу, как только слоты/бейджи готовы
	if (not slotsReady or (not hasAnyPrefix and (now - lastListChangeTime) < BADGE_GRACE_TIME)) and (now - lastListChangeTime) < BADGE_GRACE_TIME then
		return "<font color='#FDE68A'><b>Трейд открыт</b></font>" .. dbTag .. "\n<font color='#CBD5E1'>Проверка слотов...</font>", Color3.fromRGB(245, 158, 11)
	end

	local myVal, myUnknown = sumItems(enrichedMy)
	local theirVal, theirUnknown = sumItems(enrichedTheir)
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
		task.wait(0.12)
	end
end)
