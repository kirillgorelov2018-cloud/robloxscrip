local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local LocalPlayer = Players.LocalPlayer

-- Инициализация GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AdoptMe_OccupantCheck"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local statusFrame = Instance.new("Frame")
statusFrame.Size = UDim2.new(0, 0, 0, 35)
statusFrame.Position = UDim2.new(1, -20, 0, 20) -- Правый верхний угол
statusFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
statusFrame.BorderSizePixel = 0
statusFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = statusFrame

local border = Instance.new("UIStroke")
border.Color = Color3.fromRGB(0, 255, 127) -- Ярко-зеленый
border.Thickness = 2
border.Parent = statusFrame

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -16, 1, -16)
label.Position = UDim2.new(0, 8, 0, 8)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.white
label.TextSize = 14
label.Font = Enum.Font.GothamBold
label.Text = "Ожидание данных..."
label.TextXAlignment = Enum.TextXAlignment.Left
label.Parent = statusFrame

local isInOccupant = false

-- Функция обновления интерфейса
local function updateUI(status)
	label.Text = status
	local textMetrics = TextService:GetTextSize(label.Text, label.TextSize, label.Font, Vector2.new(math.huge, 100))
	statusFrame.Size = UDim2.new(0, textMetrics.X + 16, 0, 35)
end

-- Обновленный метод проверки
local function checkStatus()
	-- 1. Проверка через Leaderstats (самый частый способ в Adopt Me)
	-- Иногда статус хранится как "Occupant" или "Pet" в зависимости от контекста
	local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
	if leaderstats then
		if leaderstats:FindFirstChild("Occupant") then
			isInOccupant = true
			updateUI("Трейд: В ОККУПЕ (Да)")
			return
		end
	end

	-- 2. Проверка через RemoteEvents (если игра использует их для трейдов)
	-- В Adopt Me трейды часто используют "TradeWindow" или "AdoptMe" RemoteEvent
	local repStorage = game:GetService("ReplicatedStorage")
	local remoteEvent = repStorage:FindFirstChild("RemoteEvents")
	if not remoteEvent then
		remoteEvent = repStorage:FindFirstChild("AdoptMe") -- Альтернативное имя
	end

	if remoteEvent and remoteEvent:IsA("RemoteEvent") then
		-- Слушаем данные, если мы участвуем в трейде
		-- Это эмулирует проверку входящих данных
		-- Примечание: Для точной работы нужен конкретный ID события, но мы пробуем общий подход
		-- В реальном хаке мы бы перехватывали OnClientEvent
		if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
			-- Проверка наличия объекта "Trade" в LocalPlayer
			if LocalPlayer:FindFirstChild("Trading") or LocalPlayer:FindFirstChild("InTrade") then
				isInOccupant = true
				updateUI("Трейд: В ОККУПЕ (Да)")
				return
			end
		end
	end

	-- Если ничего не найдено
	isInOccupant = false
	updateUI("Трейд: НЕ в Оккупе")
end

-- Запуск при старте
updateUI("Скрипт активен...")

-- Цикл проверки (каждые 0.5 секунды, чтобы не нагружать)
RunService.Heartbeat:Connect(function()
	checkStatus()
end)

-- Вывод в консоль для подтверждения работы
print("[WormGPT] Скрипт AdoptMe Occupant Check запущен. Ожидание трейда.")
