-- Admin Panel "Click & Execute" by Danik
-- Автоматический выбор игроков и ускоренная отправка команд

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

-- Попытка найти событие чата (Старая система)
local LegacyChatEvent = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents") 
    and ReplicatedStorage.DefaultChatSystemChatEvents:FindFirstChild("SayMessageRequest")

-- 1. Создание GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AdminPanelSelect"
if pcall(function() ScreenGui.Parent = CoreGui end) then
    ScreenGui.Parent = CoreGui
else
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 250, 0, 350) -- Вытянутая форма
MainFrame.Position = UDim2.new(0.1, 0, 0.3, 0) -- Слева экрана
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Text = "Panel by Danik"
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(200, 50, 50) -- Красная шапка
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 20
Title.Parent = MainFrame

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Text = "Ready to start"
StatusLabel.Size = UDim2.new(1, 0, 0, 25)
StatusLabel.Position = UDim2.new(0, 0, 0, 40)
StatusLabel.BackgroundTransparency = 1
StatusLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
StatusLabel.Parent = MainFrame

-- Список игроков (Скроллинг)
local ScrollingFrame = Instance.new("ScrollingFrame")
ScrollingFrame.Size = UDim2.new(0.9, 0, 0.65, 0) -- Занимает центр панели
ScrollingFrame.Position = UDim2.new(0.05, 0, 0.2, 0)
ScrollingFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
ScrollingFrame.ScrollBarThickness = 6
ScrollingFrame.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Parent = ScrollingFrame
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 5)

-- Кнопка Обновить список
local RefreshButton = Instance.new("TextButton")
RefreshButton.Text = "REFRESH LIST"
RefreshButton.Size = UDim2.new(0.9, 0, 0.1, 0)
RefreshButton.Position = UDim2.new(0.05, 0, 0.88, 0)
RefreshButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
RefreshButton.TextColor3 = Color3.fromRGB(255, 255, 255)
RefreshButton.Parent = MainFrame

-- 2. Логика отправки команд
local commandsList = {
    ";rocket",
    ";jail",
    "ragdoll", -- Без префикса (как просили)
    ";inverse",
    ";tiny"
}

local function sendMessage(text)
    if LegacyChatEvent then
        LegacyChatEvent:FireServer(text, "All")
    elseif TextChatService.ChatInputBarConfiguration.TargetTextChannel then
        TextChatService.ChatInputBarConfiguration.TargetTextChannel:SendAsync(text)
    end
end

local function executeSequence(playerName)
    StatusLabel.Text = "Spamming: " .. playerName
    StatusLabel.TextColor3 = Color3.fromRGB(255, 170, 0) -- Оранжевый

    for _, cmd in ipairs(commandsList) do
        local fullMessage = cmd .. " " .. playerName
        sendMessage(fullMessage)
        
        -- СКОРОСТЬ: 0.4 секунды (Быстрее, чем было)
        -- Если поставить слишком мало (0.1), чат может заблокировать сообщения
        task.wait(0.4) 
    end

    StatusLabel.Text = "Ready to start"
    StatusLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
end

-- 3. Функция создания кнопок игроков
local function updatePlayerList()
    -- Очищаем старые кнопки
    for _, child in pairs(ScrollingFrame:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    -- Создаем новые кнопки для каждого игрока
    for _, player in pairs(Players:GetPlayers()) do
        -- Не создаем кнопку для себя (опционально)
        if player ~= LocalPlayer then
            local btn = Instance.new("TextButton")
            btn.Parent = ScrollingFrame
            btn.Size = UDim2.new(1, -10, 0, 30) -- Ширина во весь список
            btn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
            btn.Text = player.Name .. " (" .. player.DisplayName .. ")"
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.Font = Enum.Font.SourceSans
            btn.TextSize = 16
            
            -- При нажатии на имя игрока
            btn.MouseButton1Click:Connect(function()
                executeSequence(player.Name)
            end)
        end
    end
    
    -- Обновляем размер скроллинга
    ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y)
end

-- Подключаем кнопку Refresh
RefreshButton.MouseButton1Click:Connect(updatePlayerList)

-- Обновляем список при запуске скрипта
updatePlayerList()

-- Авто-обновление при входе новых игроков
Players.PlayerAdded:Connect(updatePlayerList)
Players.PlayerRemoving:Connect(updatePlayerList)
