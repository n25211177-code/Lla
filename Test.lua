-- СУПЕР КОЛЛИЗИИ v7 | УЛЕТАЮТ ДАЛЕКО БЕЗ СМЕРТИ

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local UIS = game:GetService("UserInputService")

-- НАСТРОЙКИ
local RADIUS = 25
local FORCE = 5000  -- Уменьшаем чтобы не убивать, но далеко улетали
local ENABLED = false

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "FlungGui"
gui.ResetOnSpawn = false
gui.Parent = game.CoreGui

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 200, 0, 50)
btn.Position = UDim2.new(0.5, -100, 0.8, -25)
btn.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Text = "КОЛЛИЗИИ: ВЫКЛ"
btn.TextSize = 18
btn.Font = Enum.Font.GothamBold
btn.BorderSizePixel = 0
btn.BackgroundTransparency = 0.2
btn.Parent = gui
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

-- Перетаскивание
local drag = false
local startMouse = nil
local startBtn = nil

btn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        drag = true
        startMouse = UIS:GetMouseLocation()
        startBtn = btn.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if drag and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = UIS:GetMouseLocation() - startMouse
        btn.Position = UDim2.new(
            startBtn.X.Scale, startBtn.X.Offset + delta.X,
            startBtn.Y.Scale, startBtn.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        drag = false
    end
end)

btn.MouseButton1Click:Connect(function()
    if not drag then
        ENABLED = not ENABLED
        if ENABLED then
            btn.Text = "КОЛЛИЗИИ: ВКЛ"
            btn.BackgroundColor3 = Color3.fromRGB(30, 200, 30)
        else
            btn.Text = "КОЛЛИЗИИ: ВЫКЛ"
            btn.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
        end
    end
end)

-- ФУНКЦИЯ МЯГКОГО НО ДАЛЁКОГО ФЛИНГА
local function yeetPlayer(targetPlayer)
    local char = targetPlayer.Character
    if not char then return end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    -- Проверяем что игрок живой
    if hum.Health <= 0 then return end

    local myChar = LocalPlayer.Character
    if not myChar then return end
    local myHRP = myChar:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end

    -- Направление ОТ меня + ВВЕРХ (чтобы летел по дуге, а не в стену)
    local dir = (hrp.Position - myHRP.Position)
    if dir.Magnitude < 0.1 then
        dir = Vector3.new(math.random(-100,100)/100, 1, math.random(-100,100)/100)
    end
    dir = dir.Unit
    dir = Vector3.new(dir.X, 1.5, dir.Z).Unit  -- Больше вертикали, меньше горизонтали

    local velocity = dir * FORCE

    -- Плавно поднимаем вверх
    hrp.CFrame = hrp.CFrame + Vector3.new(0, 15, 0)

    -- Даём скорость
    hrp.Velocity = velocity
    hrp.AssemblyLinearVelocity = velocity

    -- BodyVelocity на 3 секунды (потом сам полетит по инерции)
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1, 1, 1) * 99999
    bv.Velocity = velocity
    bv.Parent = hrp

    -- НЕ используем PlatformStand чтобы не умирал от падения
    -- НЕ трогаем WalkSpeed
    
    -- Убираем BodyVelocity через 3 секунды
    task.delay(3, function()
        pcall(function()
            if bv then bv:Destroy() end
        end)
    end)

    print(targetPlayer.Name .. " улетел!")
end

-- СПИСОК УЖЕ ОТПРАВЛЕННЫХ
local alreadySent = {}

-- ОСНОВНОЙ ЦИКЛ
RunService.Heartbeat:Connect(function()
    if not ENABLED then
        alreadySent = {}
        return
    end

    pcall(function()
        local myChar = LocalPlayer.Character
        if not myChar then return end
        local myHRP = myChar:FindFirstChild("HumanoidRootPart")
        if not myHRP then return end
        local myPos = myHRP.Position

        for _, player in pairs(Players:GetPlayers()) do
            if player == LocalPlayer then continue end
            if alreadySent[player.UserId] then continue end

            local theirChar = player.Character
            if not theirChar then 
                -- Если персонажа нет (умер) — убираем из списка
                alreadySent[player.UserId] = nil
                continue 
            end
            
            local theirHRP = theirChar:FindFirstChild("HumanoidRootPart")
            if not theirHRP then continue end

            local dist = (theirHRP.Position - myPos).Magnitude
            if dist <= RADIUS then
                alreadySent[player.UserId] = true
                yeetPlayer(player)
            end
        end

        -- Очистка списка для респавнившихся
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                if hrp and hrp.Velocity.Magnitude < 10 and alreadySent[player.UserId] then
                    -- Игрок вернулся/респавнился — можно флингать снова
                    alreadySent[player.UserId] = nil
                end
            end
        end
    end)
end)

print("СКРИПТ v7 | Мягкий флинг без убийства | Сила: " .. FORCE)
