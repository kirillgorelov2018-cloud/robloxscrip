local Players = game:GetService("Players")
local TextService = game:GetService("TextService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Расширенная база ценностей (ориентир: Frost Dragon = 100)
-- Добавляй новых петов строго в нижнем регистре: ["имя пета"] = число
local VALUES = {
	-- Топ-тир / Легендарные / Высокий спрос
	["bat dragon"] = 298,
	["shadow dragon"] = 217,
	["giraffe"] = 148,
	["frost dragon"] = 100,
	["owl"] = 78,
	["giant panda"] = 70,
	["blazing lion"] = 64,
	["parrot"] = 62,
	["cryptid"] = 55,
	["balloon unicorn"] = 54,
	["crow"] = 56,
	["african wild dog"] = 50,
	["haetae"] = 48,
	["orchid butterfly"] = 39,
	["undead jousting horse"] = 37,
	["mermicorn"] = 9.1,
	["fairy bat dragon"] = 8.7,
	["turtle"] = 8.4,
	["strawberry tortle"] = 8.0,
	["tortoiseshell guinea pig"] = 8.0,
	["royal mistletroll"] = 8.0,
	["siamese cat"] = 7.6,
	["bush elephant"] = 7.3,
	["alpaca"] = 7.3,
	["flamingo"] = 6.9,
	["candyfloss chick"] = 6.9,
	["tio de nadal"] = 6.5,
	["caterpillar"] = 6.5,
	["kangaroo"] = 6.5,
	["mechapup"] = 6.2,
	["frost unicorn"] = 6.2,
	["black-chested pheasant"] = 5.8,
	["strawberry shortcake bat dragon"] = 5.5,
	["chocolate chip bat dragon"] = 5.0,
	["arctic reindeer"] = 18.0,
	["cow"] = 10.5,
	["crocodile"] = 7.5,
	["lion"] = 7.0,
	["sugar glider"] = 4.5,
	["blue dog"] = 6.0,
	["ring tailed lemur"] = 3.2,
	["fallow deer"] = 1.6,
	["dragonfruit fox"] = 2.2,
	["groundhog"] = 2.8,
	["t-rex"] = 1.4,
	["winged horse"] = 1.3,
	["axolotl"] = 1.2,
	["pirate hermit crab"] = 1.5,

	-- Классические и популярные петы
	["unicorn"] = 1.5,
	["dragon"] = 0.8,
	["ancient dragon"] = 0.9,
	["cerberus"] = 1.0,
	["griffin"] = 0.6,
	["king bee"] = 1.1,
	["queen bee"] = 2.5,
	["golden penguin"] = 1.0,
	["diamond dragon"] = 1.5,
	["diamond unicorn"] = 2.2,
	["goldhorn"] = 1.1,
	["phoenix"] = 1.8,
	["lavadragon"] = 2.4,
	["dancing dragon"] = 2.1,
	["chameleon"] = 1.9,
	["squid"] = 1.7,
	["ssbd"] = 5.5,
	["ccbd"] = 5.0,
	["fbd"] = 8.7,
	["frog"] = 0.7,
	["koala"] = 0.8,
	["bee"] = 0.5,
	["penguin"] = 0.5,
	["panda"] = 0.7,
	["sloth"] = 0.6,
	["shiba inu"] = 0.4,
	["red panda"] = 0.4,
	["emu"] = 0.4,
	["kelpie"] = 0.4,
	["bunny"] = 0.3,
	["rabbit"] = 0.3,
	["ox"] = 0.3,
	["lunar ox"] = 0.4,
	["metal ox"] = 0.6,
	["tiger"] = 0.3,
	["cat"] = 0.1,
	["dog"] = 0.1,
	["mouse"] = 0.1,
	["ant"] = 0.1,
	["poodle"] = 0.15,
	["donkey"] = 0.15,

	-- Зелья и популярные айтемы
	["ride potion"] = 1.2,
	["fly potion"] = 1.9,
	["pet certificate"] = 3.5,
	["age up potion"] = 0.4,
}

-- Удаляем старый GUI при повторном запуске
local existingGui = PlayerGui:FindFirstChild("AdoptMe_TradeValueCheck")
if existingGui then
	existingGui:Destroy()
end

-- Инициализация GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AdoptMe_TradeValueCheck"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = PlayerGui

local statusFrame = Instance.new("Frame")
statusFrame.Name = "StatusFrame"
statusFrame.AnchorPoint = Vector2.new(1, 0)
statusFrame.Size = UDim2.new(0, 240, 0, 56)
statusFrame.Position = UDim2.new(1, -20, 0, 20)
statusFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
statusFrame.BorderSizePixel = 0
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
label.Text = "Трейд: не активен"
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextYAlignment = Enum.TextYAlignment.Center
label.Parent = statusFrame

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
			return TextService:GetTextSize(line, label.TextSize, label.Font, Vector2.new(1000, 100))
		end)
		local w = (ok and bounds and bounds.X) or (#line * 8)
		if w > maxLineWidth then
			maxLineWidth = w
		end
	end

	local height = math.max(38, lineCount * 18 + 14)
	statusFrame.Size = UDim2.new(0, math.ceil(maxLineWidth) + 28, 0, height)
	border.Color = borderColor
end

local function getActiveTradeFrame()
	local tradeApp = PlayerGui:FindFirstChild("TradeApp")
	if not tradeApp then
		return nil
	end

	local frame = tradeApp:FindFirstChild("Frame")
	if frame and frame:IsA("GuiObject") and frame.Visible then
		return frame
	end

	return nil
end

local function getItemValue(rawName, container)
	local cleanName = string.lower(rawName)
	cleanName = string.gsub(cleanName, "^%s+", "")
	cleanName = string.gsub(cleanName, "%s+$", "")

	local baseValue = VALUES[cleanName]
	if not baseValue then
		return 0
	end

	local multiplier = 1
	local bonus = 0
	for _, desc in ipairs(container:GetDescendants()) do
		if desc:IsA("TextLabel") and desc.Visible then
			local tag = string.upper(desc.Text)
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

	return baseValue * multiplier + bonus
end

local function calculateSideValue(sideContainer)
	if not sideContainer then
		return 0
	end

	local total = 0
	for _, slot in ipairs(sideContainer:GetChildren()) do
		if slot:IsA("GuiObject") and slot.Visible then
			local itemName = slot.Name
			local attrName = slot:GetAttribute("ItemName") or slot:GetAttribute("PetName")
			if typeof(attrName) == "string" and attrName ~= "" then
				itemName = attrName
			else
				for _, child in ipairs(slot:GetDescendants()) do
					if child:IsA("TextLabel") and child.Visible and #child.Text > 1 then
						if VALUES[string.lower(child.Text)] then
							itemName = child.Text
							break
						end
					end
				end
			end

			total += getItemValue(itemName, slot)
		end
	end

	return math.floor(total * 10 + 0.5) / 10
end

local function findOfferContainers(tradeFrame)
	local myOffer, theirOffer

	for _, desc in ipairs(tradeFrame:GetDescendants()) do
		if desc:IsA("GuiObject") and desc.Visible then
			local n = string.lower(desc.Name)
			if not myOffer and (string.find(n, "myoffer") or string.find(n, "sender") or string.find(n, "player1")) then
				myOffer = desc
			elseif not theirOffer and (string.find(n, "partneroffer") or string.find(n, "recipient") or string.find(n, "player2") or string.find(n, "theiroffer")) then
				theirOffer = desc
			end
		end
	end

	return myOffer, theirOffer
end

local function checkTrade()
	local tradeFrame = getActiveTradeFrame()
	if not tradeFrame then
		return "Трейд: не активен", Color3.fromRGB(130, 130, 130)
	end

	local myOffer, theirOffer = findOfferContainers(tradeFrame)
	local myVal = calculateSideValue(myOffer)
	local theirVal = calculateSideValue(theirOffer)

	if myVal == 0 and theirVal == 0 then
		return "Трейд открыт (ожидание петов...)", Color3.fromRGB(255, 200, 60)
	end

	local diff = math.floor((theirVal - myVal) * 10 + 0.5) / 10
	local infoLine = string.format("Ты: %.1f | Он: %.1f", myVal, theirVal)

	if theirVal > myVal then
		return string.format("Трейд: В ОКУПЕ (+%.1f)\n%s", diff, infoLine), Color3.fromRGB(0, 255, 127)
	elseif theirVal == myVal then
		return string.format("Трейд: В НОЛЬ (0.0)\n%s", infoLine), Color3.fromRGB(255, 215, 0)
	else
		return string.format("Трейд: НЕ в окупе (%.1f)\n%s", diff, infoLine), Color3.fromRGB(255, 85, 85)
	end
end

task.spawn(function()
	while screenGui and screenGui.Parent do
		local ok, text, color = pcall(checkTrade)
		if ok then
			updateUI(text, color)
		else
			updateUI("Ошибка чтения трейда", Color3.fromRGB(255, 85, 85))
		end
		task.wait(0.5)
	end
end)
