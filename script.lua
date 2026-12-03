local Players = game:GetService("Players")
local TextService = game:GetService("TextService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Удаляем старый GUI при повторном запуске, чтобы не плодить дубликаты
local existingGui = PlayerGui:FindFirstChild("AdoptMe_OccupantCheck")
if existingGui then
	existingGui:Destroy()
end

-- Инициализация GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AdoptMe_OccupantCheck"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = PlayerGui

local statusFrame = Instance.new("Frame")
statusFrame.Name = "StatusFrame"
statusFrame.AnchorPoint = Vector2.new(1, 0)
statusFrame.Size = UDim2.new(0, 180, 0, 36)
statusFrame.Position = UDim2.new(1, -20, 0, 20) -- Правый верхний угол
statusFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
statusFrame.BorderSizePixel = 0
statusFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = statusFrame

local border = Instance.new("UIStroke")
border.Color = Color3.fromRGB(0, 255, 127)
border.Thickness = 2
border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
border.Parent = statusFrame

local padding = Instance.new("UIPadding")
padding.PaddingLeft = UDim.new(0, 10)
padding.PaddingRight = UDim.new(0, 10)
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
label.Text = "Ожидание данных..."
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextYAlignment = Enum.TextYAlignment.Center
label.Parent = statusFrame

local lastText = ""
local lastActiveState = nil

-- Функция обновления интерфейса только при изменении состояния
local function updateUI(statusText, isActive)
	if statusText == lastText and isActive == lastActiveState then
		return
	end

	lastText = statusText
	lastActiveState = isActive
	label.Text = statusText

	local textBounds = TextService:GetTextSize(
		statusText,
		label.TextSize,
		label.Font,
		Vector2.new(math.huge, 100)
	)

	-- Ширина рамки с учётом горизонтальных отступов (10 + 10) и небольшого запаса
	local totalWidth = math.ceil(textBounds.X) + 28
	statusFrame.Size = UDim2.new(0, totalWidth, 0, 36)

	if isActive then
		border.Color = Color3.fromRGB(0, 255, 127) -- Зелёный при активном статусе
	else
		border.Color = Color3.fromRGB(255, 95, 95) -- Мягко-красный при неактивном
	end
end

-- Проверка статуса (подставь сюда точные объекты/атрибуты игры при необходимости)
local function checkStatus()
	-- 1. Проверка leaderstats
	local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
	if leaderstats and leaderstats:FindFirstChild("Occupant") then
		return true, "Трейд: В ОККУПЕ (Да)"
	end

	-- 2. Проверка атрибутов или значений на игроке
	if LocalPlayer:GetAttribute("InTrade") == true or LocalPlayer:GetAttribute("Occupant") == true then
		return true, "Трейд: В ОККУПЕ (Да)"
	end

	if LocalPlayer:FindFirstChild("Trading") or LocalPlayer:FindFirstChild("InTrade") then
		return true, "Трейд: В ОККУПЕ (Да)"
	end

	-- 3. Проверка GUI трейда в PlayerGui (пример: если у игры есть окно трейда)
	local tradeGui = PlayerGui:FindFirstChild("TradeApp")
	if tradeGui and tradeGui:IsA("ScreenGui") and tradeGui.Enabled then
		return true, "Трейд: В ОККУПЕ (Да)"
	end

	return false, "Трейд: НЕ в Оккупе"
end

-- Запуск при старте
updateUI("Скрипт активен...", false)

-- Цикл проверки раз в 0.5 сек
task.spawn(function()
	while screenGui.Parent do
		local ok, resultOrErr = pcall(checkStatus)
		if ok then
			local isActive, statusText = checkStatus()
			updateUI(statusText, isActive)
		else
			updateUI("Ошибка проверки", false)
			warn("[OccupantCheck] Ошибка:", resultOrErr)
		end
		task.wait(0.5)
	end
end)

print("[OccupantCheck] Скрипт запущен.")
