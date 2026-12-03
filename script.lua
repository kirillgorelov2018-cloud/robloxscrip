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

local VALUES_URL = "https://raw.githubusercontent.com/kirillgorelov2018-cloud/robloxscrip/refs/heads/main/values.json?v=" .. tostring(os.time())
local DB_STATUS = "База: не загружена"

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
					count += 1
				end
			end
			DB_STATUS = "База: OK (" .. tostring(count) .. ")"
			return true
		end
	end

	DB_STATUS = "База: ОШИБКА JSON"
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
statusFrame.Size = UDim2.new(0, 400, 0, 86)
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
label.Text = "Проверка...\n" .. DB_STATUS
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

local function runCheck()
	local totalLabels = 0
	local addedHits = 0
	local sample = ""

	for _, desc in ipairs(PlayerGui:GetDescendants()) do
		if desc ~= statusFrame and desc ~= label and (desc:IsA("TextLabel") or desc:IsA("TextButton")) then
			totalLabels += 1
			local raw = desc.Text
			if type(raw) == "string" and raw ~= "" then
				local clean = trim(string.gsub(raw, "<[^>]->", ""))
				local low = string.lower(clean)
				if string.find(low, " added ", 1, true) or string.find(low, " removed ", 1, true) then
					addedHits += 1
					if sample == "" then
						sample = clean
					end
				end
			end
		end
	end

	local l1 = string.format("Лейблов: %d | Совпадений added/removed: %d", totalLabels, addedHits)
	local l2 = "Пример: " .. (sample ~= "" and sample or "нет")
	return l1 .. "\n" .. l2 .. "\n" .. DB_STATUS, Color3.fromRGB(255, 200, 60)
end

task.spawn(function()
	while screenGui and screenGui.Parent do
		local ok, text, color = pcall(runCheck)
		if ok then
			updateUI(text, color)
		else
			updateUI("Ошибка\n" .. DB_STATUS, Color3.fromRGB(255, 85, 85))
		end
		task.wait(0.5)
	end
end)
