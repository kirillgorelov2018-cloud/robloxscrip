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
statusFrame.Size = UDim2.new(0, 340, 0, 80)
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
	statusFrame.Size = UDim2.new(0, math.min(math.ceil(maxLineWidth) + 28, 960), 0, height)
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

local function getTradeFrame()
	local tradeApp = PlayerGui:FindFirstChild("TradeApp")
	if not tradeApp then
		return nil
	end
	local frame = tradeApp:FindFirstChild("Frame")
	if frame and frame:IsA("GuiObject") and isGuiVisible(frame) then
		return frame
	end
	return nil
end

local UI_DECOR_IMAGES = {
	["rbxassetid://2577067554"] = true, -- Foreground
	["rbxassetid://17580133978"] = true, -- ProfileIcon
	["rbxassetid://2577318741"] = true, -- MyOffer
	["rbxassetid://2577263921"] = true, -- Glow
}

local function isUiChromeName(name)
	local n = string.lower(name)
	return string.find(n, "profile", 1, true) ~= nil
		or string.find(n, "foreground", 1, true) ~= nil
		or string.find(n, "background", 1, true) ~= nil
		or string.find(n, "glow", 1, true) ~= nil
		or string.find(n, "lock", 1, true) ~= nil
		or string.find(n, "plus", 1, true) ~= nil
		or string.find(n, "add", 1, true) ~= nil
		or string.find(n, "bell", 1, true) ~= nil
		or string.find(n, "eye", 1, true) ~= nil
		or string.find(n, "arrow", 1, true) ~= nil
		or string.find(n, "tradeicon", 1, true) ~= nil
end

local function countPetIconsBySide(tradeFrame)
	local neg = tradeFrame:FindFirstChild("NegotiationFrame", true) or tradeFrame
	local centerX = neg.AbsolutePosition.X + neg.AbsoluteSize.X * 0.5
	local myCount = 0
	local theirCount = 0
	local seenPositions = {}

	for _, desc in ipairs(neg:GetDescendants()) do
		if desc ~= statusFrame and desc ~= label and isGuiVisible(desc) then
			if (desc:IsA("ImageLabel") or desc:IsA("ImageButton")) and desc.Image ~= "" then
				if not UI_DECOR_IMAGES[desc.Image] and not isUiChromeName(desc.Name) then
					local size = desc.AbsoluteSize
					if size.X >= 24 and size.Y >= 24 then
						local px = math.floor((desc.AbsolutePosition.X + size.X * 0.5) / 10)
						local py = math.floor((desc.AbsolutePosition.Y + size.Y * 0.5) / 10)
						local key = tostring(px) .. ":" .. tostring(py)
						if not seenPositions[key] then
							seenPositions[key] = true
							local midX = desc.AbsolutePosition.X + size.X * 0.5
							if midX < centerX then
								myCount += 1
							else
								theirCount += 1
							end
						end
					end
				end
			end
		end
	end

	return myCount, theirCount
end

local function lookupPrice(rawName)
	local cleaned = string.lower(trim(rawName))
	if cleaned == "" then
		return 0, false
	end
	if VALUES[cleaned] then
		return VALUES[cleaned], true
	end
	if VALUES["mega neon " .. cleaned] then
		return VALUES["mega neon " .. cleaned], true
	end
	if VALUES["neon " .. cleaned] then
		return VALUES["neon " .. cleaned], true
	end
	return 0, false
end

local function collectAddedEvents(tradeFrame)
	local events = {}
	for _, desc in ipairs(tradeFrame:GetDescendants()) do
		if desc ~= statusFrame and desc ~= label and isGuiVisible(desc) and (desc:IsA("TextLabel") or desc:IsA("TextButton")) then
			local txt = trim(desc.Text)
			local actor, item = string.match(txt, "^(.-)%s+added%s+(.+)%.?$")
			if actor and item then
				table.insert(events, {
					actor = string.lower(trim(actor)),
					item = trim(item),
				})
			end
		end
	end
	return events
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
	local frame = getTradeFrame()
	if not frame then
		return "Трейд: не активен\n" .. DB_STATUS, Color3.fromRGB(130, 130, 130)
	end

	local mySlots, theirSlots = countPetIconsBySide(frame)
	local events = collectAddedEvents(frame)

	local myItems = {}
	local theirItems = {}
	local myLower = string.lower(LocalPlayer.Name)
	local myDispLower = string.lower(LocalPlayer.DisplayName)

	for _, ev in ipairs(events) do
		if ev.actor == myLower or ev.actor == myDispLower then
			table.insert(myItems, ev.item)
		else
			table.insert(theirItems, ev.item)
		end
	end

	local totalSlots = mySlots + theirSlots
	local totalNamed = #myItems + #theirItems
	local countLine = string.format("Слотов: Ты %d | Он %d | Имен: %d (%s)", mySlots, theirSlots, totalNamed, DB_STATUS)

	if totalSlots == 0 and totalNamed == 0 then
		return "Трейд открыт (ожидание петов...)\n" .. countLine, Color3.fromRGB(255, 200, 60)
	end

	if totalNamed == 0 then
		return "Слоты видны, ждём названия/логи\n" .. countLine, Color3.fromRGB(255, 200, 60)
	end

	local myVal, myUnknown = sumItems(myItems)
	local theirVal, theirUnknown = sumItems(theirItems)
	local unknownCount = #myUnknown + #theirUnknown
	local infoLine = string.format("Ты: %s | Он: %s", formatNum(myVal), formatNum(theirVal))

	if unknownCount > 0 then
		local firstUnknown = myUnknown[1] or theirUnknown[1] or "?"
		return string.format(
			"⚠️ Нет в базе (%d шт.): %s\n%s\n%s",
			unknownCount,
			firstUnknown,
			infoLine,
			countLine
		), Color3.fromRGB(255, 165, 0)
	end

	local diff = theirVal - myVal
	if theirVal > myVal then
		return string.format("Трейд: В ОКУПЕ (+%s)\n%s\n%s", formatNum(diff), infoLine, countLine), Color3.fromRGB(0, 255, 127)
	elseif math.abs(diff) < 0.0001 then
		return string.format("Трейд: В НОЛЬ (0.0)\n%s\n%s", infoLine, countLine), Color3.fromRGB(255, 215, 0)
	else
		return string.format("Трейд: НЕ в окупе (%s)\n%s\n%s", formatNum(diff), infoLine, countLine), Color3.fromRGB(255, 85, 85)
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
