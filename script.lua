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
	statusFrame.Size = UDim2.new(0, math.min(math.ceil(maxLineWidth) + 28, 900), 0, height)
	border.Color = borderColor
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

local function shortPath(obj)
	if not obj then
		return "nil"
	end
	local parts = {}
	local cur = obj
	while cur and cur ~= PlayerGui do
		table.insert(parts, 1, cur.Name)
		cur = cur.Parent
	end
	return table.concat(parts, ".")
end

local function findTradeWindow()
	-- Ищем видимый контейнер трейда по характерным словам или крупному окну в PlayerGui
	local bestCandidate = nil
	local bestScore = 0

	for _, desc in ipairs(PlayerGui:GetDescendants()) do
		if desc ~= statusFrame and desc ~= label and desc:IsA("GuiObject") and isGuiVisible(desc) then
			local n = string.lower(desc.Name)
			local score = 0
			if string.find(n, "trade") then
				score += 4
			end
			if string.find(n, "offer") then
				score += 3
			end
			if desc.AbsoluteSize.X > 320 and desc.AbsoluteSize.Y > 180 then
				score += 2
			end
			if score > bestScore then
				bestScore = score
				bestCandidate = desc
			end
		end
	end

	if bestScore >= 4 then
		return bestCandidate
	end

	return nil
end

local function scanTradeDebug()
	local win = findTradeWindow()
	if not win then
		return "Трейд: не активен\n" .. DB_STATUS, Color3.fromRGB(130, 130, 130)
	end

	local foundTexts = {}
	local foundImages = 0
	local slotsNamed = {}

	for _, desc in ipairs(win:GetDescendants()) do
		if isGuiVisible(desc) then
			local lowerName = string.lower(desc.Name)
			if string.find(lowerName, "slot") or string.find(lowerName, "item") or string.find(lowerName, "pet") then
				if #slotsNamed < 3 and lowerName ~= "slots" then
					table.insert(slotsNamed, desc.Name)
				end
			end

			if desc:IsA("TextLabel") or desc:IsA("TextButton") then
				local t = trim(desc.Text)
				if t ~= "" and t ~= "+" and t ~= "..." and t ~= "…" and t ~= "TRADE" and t ~= "Decline" and not string.find(t, "Accept") and not string.match(t, "^%d+$") then
					if #foundTexts < 3 then
						table.insert(foundTexts, t)
					end
				end
			elseif (desc:IsA("ImageLabel") or desc:IsA("ImageButton")) and desc.Image ~= "" then
				if not string.find(lowerName, "bg") and not string.find(lowerName, "background") and not string.find(lowerName, "plus") then
					foundImages += 1
				end
			end
		end
	end

	local pathLine = "Окно: " .. shortPath(win)
	local itemsLine = string.format(
		"Картинок: %d | Тексты: %s | Слоты: %s",
		foundImages,
		(#foundTexts > 0 and table.concat(foundTexts, ", ")) or "нет",
		(#slotsNamed > 0 and table.concat(slotsNamed, ", ")) or "нет"
	)

	return string.format("%s\n%s\n%s", pathLine, itemsLine, DB_STATUS), Color3.fromRGB(255, 200, 60)
end

task.spawn(function()
	while screenGui and screenGui.Parent do
		local ok, text, color = pcall(scanTradeDebug)
		if ok then
			updateUI(text, color)
		else
			updateUI("Ошибка сканера\n" .. DB_STATUS, Color3.fromRGB(255, 85, 85))
		end
		task.wait(0.5)
	end
end)
