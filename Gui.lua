-- Основной скрипт с Rayfield UI
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "Ultimate Hub",
   LoadingTitle = "Загрузка...",
   LoadingSubtitle = "by Script",
   ConfigurationSaving = {
      Enabled = true,
      FolderName = "UltimateHub",
      FileName = "Settings"
   }
})

local MainTab = Window:CreateTab("Основное", 4483362458)
local CombatTab = Window:CreateTab("Бой", 4483362458)

-- ============================================================
-- ПЕРЕМЕННЫЕ
-- ============================================================
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

local flyEnabled = false
local flySpeed = 50
local flyConnection = nil
local bodyVelocity = nil
local bodyGyro = nil

local noclipEnabled = false
local noclipConnection = nil

local godmodeEnabled = false
local godmodeConnection = nil

local espEnabled = false
local espObjects = {}

local flingEnabled = false
local flingTarget = nil
local flingConnection = nil

-- ============================================================
-- ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ
-- ============================================================
local function getCharacter()
    character = player.Character or player.CharacterAdded:Wait()
    humanoid = character:WaitForChild("Humanoid")
    rootPart = character:WaitForChild("HumanoidRootPart")
    return character, humanoid, rootPart
end

-- ============================================================
-- GODMODE (бессмертие)
-- ============================================================
local function toggleGodmode(state)
    godmodeEnabled = state
    if state then
        getCharacter()
        humanoid.MaxHealth = math.huge
        humanoid.Health = math.huge
        godmodeConnection = humanoid:GetPropertyChangedSignal("Health"):Connect(function()
            if humanoid.Health <= 0 then
                humanoid.Health = humanoid.MaxHealth
            end
        end)
        player.CharacterAdded:Connect(function(newChar)
            character = newChar
            humanoid = character:WaitForChild("Humanoid")
            rootPart = character:WaitForChild("HumanoidRootPart")
            humanoid.MaxHealth = math.huge
            humanoid.Health = math.huge
        end)
    else
        if godmodeConnection then godmodeConnection:Disconnect() godmodeConnection = nil end
        humanoid.MaxHealth = 100
        humanoid.Health = 100
    end
end

-- ============================================================
-- FLY (полёт)
-- ============================================================
local function startFly()
    getCharacter()
    flyEnabled = true
    
    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(40000, 40000, 40000)
    bodyVelocity.Parent = rootPart
    
    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(40000, 40000, 40000)
    bodyGyro.Parent = rootPart
    
    flyConnection = game:GetService("RunService").Heartbeat:Connect(function()
        if not flyEnabled or not character or not rootPart then return end
        local moveDirection = Vector3.new()
        local camera = workspace.CurrentCamera
        
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.W) then
            moveDirection = moveDirection + camera.CFrame.LookVector
        end
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.S) then
            moveDirection = moveDirection - camera.CFrame.LookVector
        end
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.A) then
            moveDirection = moveDirection - camera.CFrame.RightVector
        end
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.D) then
            moveDirection = moveDirection + camera.CFrame.RightVector
        end
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.Space) then
            moveDirection = moveDirection + Vector3.new(0, 1, 0)
        end
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.LeftShift) then
            moveDirection = moveDirection - Vector3.new(0, 1, 0)
        end
        
        if moveDirection.Magnitude > 0 then
            bodyVelocity.Velocity = moveDirection.Unit * flySpeed
        else
            bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        end
        
        bodyGyro.CFrame = camera.CFrame
    end)
end

local function stopFly()
    flyEnabled = false
    if flyConnection then flyConnection:Disconnect() flyConnection = nil end
    if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
    if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
end

local function toggleFly(state)
    if state then
        startFly()
    else
        stopFly()
    end
end

-- ============================================================
-- ESP
-- ============================================================
local function createESP(player)
    if player == game.Players.LocalPlayer then return end
    local char = player.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end
    
    local billboard = Instance.new("BillboardGui")
    billboard.Adornee = head
    billboard.Size = UDim2.new(0, 200, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.Parent = head
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 14
    label.Font = Enum.Font.SourceSansBold
    label.Text = player.Name
    label.Parent = billboard
    
    table.insert(espObjects, billboard)
    
    local humanoid = char:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.HealthChanged:Connect(function()
            label.Text = player.Name .. " | " .. math.floor(humanoid.Health) .. "❤️"
        end)
    end
end

local function toggleESP(state)
    espEnabled = state
    if state then
        for _, plr in ipairs(game.Players:GetPlayers()) do
            createESP(plr)
        end
        game.Players.PlayerAdded:Connect(createESP)
    else
        for _, obj in ipairs(espObjects) do
            obj:Destroy()
        end
        espObjects = {}
    end
end

-- ============================================================
-- FLING (кидание игроков)
-- ============================================================
local function startFling(target)
    if not target or not target.Character then return end
    flingTarget = target
    flingEnabled = true
    
    flingConnection = game:GetService("RunService").Heartbeat:Connect(function()
        if not flingEnabled or not flingTarget or not flingTarget.Character then return end
        local targetRoot = flingTarget.Character:FindFirstChild("HumanoidRootPart")
        if targetRoot then
            targetRoot.Velocity = Vector3.new(
                math.random(-500, 500),
                math.random(300, 800),
                math.random(-500, 500)
            )
        end
    end)
end

local function stopFling()
    flingEnabled = false
    flingTarget = nil
    if flingConnection then flingConnection:Disconnect() flingConnection = nil end
end

-- ============================================================
-- АНТИ-FLING (защита от кидания)
-- ============================================================
local function toggleAntiFling(state)
    if state then
        getCharacter()
        local lastTouch = nil
        local touchCount = 0
        
        rootPart.Touched:Connect(function(part)
            lastTouch = part
            touchCount = touchCount + 1
            task.delay(2, function()
                touchCount = 0
                lastTouch = nil
            end)
        end)
        
        rootPart:GetPropertyChangedSignal("Velocity"):Connect(function()
            if lastTouch and touchCount > 5 and rootPart.Velocity.Magnitude > 3000 then
                local exploiter = game.Players:GetPlayerFromCharacter(lastTouch.Parent)
                if exploiter then
                    exploiter:Kick("Anti-Fling activated")
                end
            end
        end)
    end
end

-- ============================================================
-- GUI: ОСНОВНАЯ ВКЛАДКА
-- ============================================================
local MainSection = MainTab:CreateSection("Основные функции")

MainTab:CreateToggle({
    Name = "🛡️ Godmode",
    CurrentValue = false,
    Callback = function(Value)
        toggleGodmode(Value)
    end
})

MainTab:CreateToggle({
    Name = "✈️ Fly (WASD + Space/Shift)",
    CurrentValue = false,
    Callback = function(Value)
        toggleFly(Value)
    end
})

MainTab:CreateSlider({
    Name = "🚀 Скорость полёта",
    Min = 10,
    Max = 200,
    Increment = 5,
    CurrentValue = 50,
    Callback = function(Value)
        flySpeed = Value
    end
})

MainTab:CreateToggle({
    Name = "🔮 Noclip",
    CurrentValue = false,
    Callback = function(Value)
        noclipEnabled = Value
        if Value then
            noclipConnection = game:GetService("RunService").Stepped:Connect(function()
                if character and rootPart then
                    rootPart.CanCollide = false
                end
            end)
        else
            if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
            if rootPart then rootPart.CanCollide = true end
        end
    end
})

MainTab:CreateToggle({
    Name = "🛡️ Anti-Fling",
    CurrentValue = false,
    Callback = function(Value)
        toggleAntiFling(Value)
    end
})

-- ============================================================
-- GUI: ВКЛАДКА БОЙ
-- ============================================================
local CombatSection = CombatTab:CreateSection("Боевые функции")

CombatTab:CreateToggle({
    Name = "👁️ ESP (игроки)",
    CurrentValue = false,
    Callback = function(Value)
        toggleESP(Value)
    end
})

CombatTab:CreateButton({
    Name = "🎯 Выбрать цель для Fling",
    Callback = function()
        local plrs = {}
        for i, plr in ipairs(game.Players:GetPlayers()) do
            if plr ~= player then
                table.insert(plrs, plr.Name)
            end
        end
        if #plrs == 0 then
            Rayfield:Notify({Title = "Ошибка", Content = "Нет игроков для выбора", Duration = 3})
            return
        end
        -- Простой выбор через уведомление (для демонстрации)
        Rayfield:Notify({Title = "Выбор цели", Content = "Используйте /fling [имя] в консоли", Duration = 3})
    end
})

CombatTab:CreateToggle({
    Name = "💥 Fling (активен)",
    CurrentValue = false,
    Callback = function(Value)
        if Value then
            -- Берём первого попавшегося игрока
            local target = nil
            for _, plr in ipairs(game.Players:GetPlayers()) do
                if plr ~= player then
                    target = plr
                    break
                end
            end
            if target then
                startFling(target)
                Rayfield:Notify({Title = "Fling", Content = "Цель: " .. target.Name, Duration = 3})
            else
                Rayfield:Notify({Title = "Ошибка", Content = "Нет игроков для флинга", Duration = 3})
            end
        else
            stopFling()
            Rayfield:Notify({Title = "Fling", Content = "Остановлен", Duration = 2})
        end
    end
})

-- ============================================================
-- КОНСОЛЬНЫЕ КОМАНДЫ
-- ============================================================
local function consoleCommands()
    -- /fling [имя] - выбрать цель для флинга
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Команды",
        Text = "/fling [имя] - выбрать цель\n/fly - полёт\n/godmode - бессмертие",
        Duration = 5
    })
end

-- Обработчик команд в чате
game:GetService("Players").LocalPlayer.Chatted:Connect(function(msg)
    if msg:sub(1, 7) == "/fling " then
        local name = msg:sub(8)
        for _, plr in ipairs(game.Players:GetPlayers()) do
            if plr.Name:lower():find(name:lower()) then
                startFling(plr)
                Rayfield:Notify({Title = "Fling", Content = "Цель: " .. plr.Name, Duration = 3})
                break
            end
        end
    end
end)

-- ============================================================
-- ЗАПУСК
-- ============================================================
consoleCommands()
Rayfield:Notify({Title = "✅ Загружено", Content = "Ultimate Hub активирован!", Duration = 3})
