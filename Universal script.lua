-- Создаем основу интерфейса (ScreenGui)
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local LeftPanel = Instance.new("Frame")
local RightPanel = Instance.new("Frame")
local UIListLayout = Instance.new("UIListLayout")

-- Навешиваем на CoreGui, чтобы меню не пропадало после смерти игрока
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

-- Главное окно
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.3, 0, 0.25, 0)
MainFrame.Size = UDim2.new(0, 500, 0, 350)
MainFrame.Active = true
MainFrame.Draggable = true -- Меню можно двигать по экрану

-- Левая панель (Меню категорий)
LeftPanel.Name = "LeftPanel"
LeftPanel.Parent = MainFrame
LeftPanel.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
LeftPanel.BorderSizePixel = 0
LeftPanel.Size = UDim2.new(0, 140, 1, 0)

UIListLayout.Parent = LeftPanel
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 5)

-- Правая панель (Контент)
RightPanel.Name = "RightPanel"
RightPanel.Parent = MainFrame
RightPanel.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
RightPanel.BorderSizePixel = 0
RightPanel.Position = UDim2.new(0, 140, 0, 0)
RightPanel.Size = UDim2.new(1, -140, 1, 0)

-- Хранилище для страниц
local Pages = {}

-- Функция для создания страниц в правой панели
local function CreatePage(name)
    local Page = Instance.new("Frame")
    Page.Name = name .. "Page"
    Page.Parent = RightPanel
    Page.BackgroundTransparency = 1
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.Visible = false
    
    local PageList = Instance.new("UIListLayout")
    PageList.Parent = Page
    PageList.SortOrder = Enum.SortOrder.LayoutOrder
    PageList.Padding = UDim.new(0, 10)
    
    local Padding = Instance.new("UIPadding")
    Padding.Parent = Page
    Padding.PaddingTop = UDim.new(0, 15)
    Padding.PaddingLeft = UDim.new(0, 15)
    
    Pages[name] = Page
    return Page
end

-- Функция для создания кнопок переключения вкладок слева
local function CreateTab(name, displayName, order)
    local TabButton = Instance.new("TextButton")
    TabButton.Name = name .. "Tab"
    TabButton.Parent = LeftPanel
    TabButton.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
    TabButton.BorderSizePixel = 0
    TabButton.Size = UDim2.new(1, 0, 0, 40)
    TabButton.Font = Enum.Font.SourceSansBold
    TabButton.Text = displayName
    TabButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    TabButton.TextSize = 16
    TabButton.LayoutOrder = order

    TabButton.MouseButton1Click:Connect(function()
        for _, page in pairs(Pages) do
            page.Visible = false
        end
        for _, btn in pairs(LeftPanel:GetChildren()) do
            if btn:IsA("TextButton") then
                btn.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
                btn.TextColor3 = Color3.fromRGB(200, 200, 200)
            end
        end
        Pages[name].Visible = true
        TabButton.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
        TabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    end)
end

-- Создаем страницы и вкладки
local HumanPage = CreatePage("Human")
local SpeedPage = CreatePage("Speed")
local SettingsPage = CreatePage("Settings")

CreateTab("Human", "👤 Человек", 1)
CreateTab("Speed", "⚡ Speed", 2)
CreateTab("Settings", "⚙️ Настройки", 3)

-- По умолчанию открываем первую вкладку
Pages["Human"].Visible = true

------------------------------------------------------------------------
-- 1. ВКЛАДКА "ЧЕЛОВЕК" (Функция ESP)
------------------------------------------------------------------------
local EspButton = Instance.new("TextButton")
EspButton.Parent = HumanPage
EspButton.Size = UDim2.new(0, 180, 0, 35)
EspButton.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
EspButton.Text = "Включить ESP игроков"
EspButton.TextColor3 = Color3.fromRGB(255, 255, 255)
EspButton.Font = Enum.Font.SourceSans

local espEnabled = false
local function doESP()
    for _, player in pairs(game:GetService("Players"):GetPlayers()) do
        if player ~= game:GetService("Players").LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            if not player.Character.HumanoidRootPart:FindFirstChild("EspBox") then
                local Box = Instance.new("BoxHandleAdornment")
                Box.Name = "EspBox"
                Box.Size = Vector3.new(4, 6, 0)
                Box.AlwaysOnTop = true
                Box.ZIndex = 5
                Box.Color3 = Color3.fromRGB(255, 0, 0)
                Box.Transparency = 0.5
                Box.Adornee = player.Character.HumanoidRootPart
                Box.Parent = player.Character.HumanoidRootPart
            end
        end
    end
end

EspButton.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    if espEnabled then
        EspButton.Text = "Выключить ESP"
        EspButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        -- Простой цикл для обновления ESP
        spawn(function()
            while espEnabled do
                doESP()
                task.wait(2)
            end
        end)
    else
        EspButton.Text = "Включить ESP игроков"
        EspButton.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
        for _, player in pairs(game:GetService("Players"):GetPlayers()) do
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart:FindFirstChild("EspBox") then
                player.Character.HumanoidRootPart.EspBox:Destroy()
            end
        end
    end
end)

------------------------------------------------------------------------
-- 2. ВКЛАДКА "SPEED" (Скорость и Прыжок)
------------------------------------------------------------------------
-- Поля ввода для скорости и прыжка (простая и надежная реализация)
local function CreateInput(parent, placeholder, callback)
    local Input = Instance.new("TextBox")
    Input.Parent = parent
    Input.Size = UDim2.new(0, 200, 0, 35)
    Input.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
    Input.PlaceholderText = placeholder
    Input.Text = ""
    Input.TextColor3 = Color3.fromRGB(255, 255, 255)
    Input.Font = Enum.Font.SourceSans
    Input.TextSize = 16
    
    Input.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            local value = tonumber(Input.Text)
            if value then
                callback(value)
            end
        end
    end)
end

CreateInput(SpeedPage, "Введите скорость (Стандарт: 16)", function(value)
    local player = game:GetService("Players").LocalPlayer
    if player.Character and player.Character:FindFirstChildOfClass("Humanoid") then
        player.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = value
    end
end)

CreateInput(SpeedPage, "Введите силу прыжка (Стандарт: 50)", function(value)
    local player = game:GetService("Players").LocalPlayer
    if player.Character and player.Character:FindFirstChildOfClass("Humanoid") then
        local hum = player.Character:FindFirstChildOfClass("Humanoid")
        hum.JumpPower = value
        hum.UseJumpPower = true -- На случай, если в игре используются настройки JumpHeight
    end
end)

------------------------------------------------------------------------
-- 3. ВКЛАДКА "НАСТРОЙКИ"
------------------------------------------------------------------------
-- Кнопка закрытия/скрытия меню в настройках
local CloseButton = Instance.new("TextButton")
CloseButton.Parent = SettingsPage
CloseButton.Size = UDim2.new(0, 180, 0, 35)
CloseButton.BackgroundColor3 = Color3.fromRGB(80, 30, 30)
CloseButton.Text = "Закрыть меню (Полностью)"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.Font = Enum.Font.SourceSans

CloseButton.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Инструкция
local InfoLabel = Instance.new("TextLabel")
InfoLabel.Parent = SettingsPage
InfoLabel.Size = UDim2.new(0, 300, 0, 50)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Text = "Чтобы применить скорость/прыжок,\nвведите число и нажмите Enter."
InfoLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
InfoLabel.Font = Enum.Font.SourceSansItalic
InfoLabel.TextSize = 14
InfoLabel.TextXAlignment = Enum.TextXAlignment.Left
