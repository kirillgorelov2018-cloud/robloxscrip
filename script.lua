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
local DB_STATUS = "База: резерв (17)"
local VER = "v10"

local function trim(s)
	if type(s) ~= "string" then
		return ""
	end
	return string.gsub(s, "^%s*(.-)%s*$", "%1")
end

local function stripRichText(s)
	if type(s) ~= "string" then
		return ""
	end
	local clean = string.gsub(s, "<[^>]->", "")
	clean = string.gsub(clean, "%s+", " ")
	return trim(clean)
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
statusFrame.Size = UDim2.new(0, 360, 0, 84)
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
label.Text = "[" .. VER .. "] Трейд: не активен\n" .. DB_STATUS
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
			return TextService:GetTextSize(line, label.TextSize, label.Font, Vector2.new(1800, 180))
		end)
		local w = (ok and bounds and bounds.X) or (#line * 8)
		if w > maxLineWidth then
			maxLineWidth = w
		end
	end

	local height = math.max(46, lineCount * 18 + 14)
	statusFrame.Size = UDim2.new(0, math.min(math.ceil(maxLineWidth) + 28, 1100), 0, height)
	border.Color = borderColor
end

local function formatNum(n)
	local rounded = math.floor(n * 1000 + 0.5) / 1000
	local s = string.format("%.3f", rounded)
	s = string.gsub(s, "0+$", "")
	s = string.gsub(s, "%.$", ".0")
	return s
end

local function isTradeActive()
	local tradeApp = PlayerGui:FindFirstChild("TradeApp")
	if not tradeApp or not tradeApp.Enabled then
		return false
	end
	local frame = tradeApp:FindFirstChild("Frame")
	if not frame or not frame:IsA("GuiObject") or not frame.Visible then
		return false
	end
	local neg = frame:FindFirstChild("NegotiationFrame", true)
	if neg and neg:IsA("GuiObject") then
		return neg.Visible
	end
	return true
end

local myItems = {}
local theirItems = {}
local seenLines = {}
local wasActive = false

local function resetSession()
	myItems = {}
	theirItems = {}
	seenLines = {}
end

local function isMe(actor)
	local low = string.lower(trim(actor))
	return low == string.lower(LocalPlayer.Name) or low == string.lower(LocalPlayer.DisplayName)
end

local function processLine(lineText)
	local clean = stripRichText(lineText)
	if clean == "" or string.sub(clean, 1, 1) == "*" then
		return
	end

	local actor, action, item = string.match(clean, "^(%S+)%s+(added|removed)%s+(.+)%.?$")
	if actor and action and item then
		local cleanActor = trim(actor)
		local cleanItem = trim(item)
		local key = string.lower(cleanActor) .. "|" .. action .. "|" .. string.lower(cleanItem)
		if not seenLines[key] then
			seenLines[key] = true
			local list = isMe(cleanActor) and myItems or theirItems
			if action == "added" then
				table.insert(list, cleanItem)
			elseif action == "removed" then
				for i = #list, 1, -1 do
					if string.lower(list[i]) == string.lower(cleanItem) then
						table.remove(list, i)
						break
					end
				end
			end
		end
	end
end

local function scanChatEvents()
	for _, desc in ipairs(PlayerGui:GetDescendants()) do
		if desc ~= statusFrame and desc ~= label and (desc:IsA("TextLabel") or desc:IsA("TextButton")) then
			local raw = desc.Text
			if type(raw) == "string" and raw ~= "" then
				local cleaned = stripRichText(raw)
				if string.find(string.lower(cleaned), " added ", 1, true) or string.find(string.lower(cleaned), " removed ", 1, true) then
					for part in string.gmatch(cleaned .. "\n", "(.-)\n") do
						processLine(part)
					end
				end
			end
		end
	end
end

local function lookupPrice(rawName)
	local base = string.lower(trim(rawName))
	if base == "" then
		return 0, false
	end

	local noParens = trim(string.gsub(base, "%b()", ""))
	local candidates = {
		base,
		noParens,
		"mega neon " .. base,
		"neon " .. base,
	}
	if noParens ~= "" and noParens ~= base then
		table.insert(candidates, "mega neon " .. noParens)
		table.insert(candidates, "neon " .. noParens)
	end

	for _, cand in ipairs(candidates) do
		local c = trim(string.gsub(cand, "%s+", " "))
		if c ~= "" and VALUES[c] then
			return VALUES[c], true
		end
	end

	return 0, false
end

local function sumSide(items)
	local total = 0
	local unknown = {}
	for _, name in ipairs(items) do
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
	if not isTradeActive() then
		if wasActive then
			wasActive = false
			resetSession()
		end
		return "[" .. VER .. "] Трейд: не активен\n" .. DB_STATUS, Color3.fromRGB(130, 130, 130)
	end

	wasActive = true
	scanChatEvents()

	local countLine = string.format("Чат: Ты %d | Он %d (%s)", #myItems, #theirItems, DB_STATUS)
	if (#myItems + #theirItems) == 0 then
		return "[" .. VER .. "] Трейд открыт (ожидание...)\n" .. countLine, Color3.fromRGB(255, 200, 60)
	end

	local myVal, myUnknown = sumSide(myItems)
	local theirVal, theirUnknown = sumSide(theirItems)
	local unknownCount = #myUnknown + #theirUnknown
	local infoLine = string.format("Ты: %s | Он: %s", formatNum(myVal), formatNum(theirVal))

	if unknownCount > 0 then
		local firstUnknown = myUnknown[1] or theirUnknown[1] or "?"
		return string.format(
			"[%s] ⚠️ Нет в базе (%d шт.): %s\n%s\n%s",
			VER,
			unknownCount,
			firstUnknown,
			infoLine,
			countLine
		), Color3.fromRGB(255, 165, 0)
	end

	local diff = theirVal - myVal
	if theirVal > myVal then
		return string.format("[%s] Трейд: В ОКУПЕ (+%s)\n%s\n%s", VER, formatNum(diff), infoLine, countLine), Color3.fromRGB(0, 255, 127)
	elseif math.abs(diff) < 0.0001 then
		return string.format("[%s] Трейд: В НОЛЬ (0.0)\n%s\n%s", VER, infoLine, countLine), Color3.fromRGB(255, 215, 0)
	else
		return string.format("[%s] Трейд: НЕ в окупе (%s)\n%s\n%s", VER, formatNum(diff), infoLine, countLine), Color3.fromRGB(255, 85, 85)
	end
end

task.spawn(function()
	while screenGui and screenGui.Parent do
		local ok, text, color = pcall(checkTrade)
		if ok then
			updateUI(text, color)
		else
			updateUI("[" .. VER .. "] Ошибка\n" .. DB_STATUS, Color3.fromRGB(255, 85, 85))
		end
		task.wait(0.5)
	end
end)
