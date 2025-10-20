local P = game.Players.LocalPlayer
local RS = game:GetService("RunService")
local WS = game:GetService("Workspace")
local D = false
local C_GUI = Instance.new("ScreenGui")
C_GUI.Parent = P:WaitForChild("PlayerGui")
local PLATFORM_H = 1 -- Высота платформы (1 ед.)

local T = Instance.new("TextButton")
T.Name = "Desync"
T.Size = UDim2.new(0, 150, 0, 50)
T.Position = UDim2.new(0.8, -75, 0.9, -25) 
T.TextColor3 = Color3.fromRGB(255, 255, 255)
T.Text = "Desync Start" 
T.Font = Enum.Font.SourceSansBold
T.TextSize = 20
T.Parent = C_GUI

-- Функция для постоянного лечения (Anti-Die)
local function anti_die_loop()
 while D do
 local char = P.Character
 if char and char:FindFirstChild("Humanoid") then
  local humanoid = char.Humanoid
  if humanoid.Health < 100 and humanoid.MaxHealth > 0 then
  humanoid.Health = humanoid.MaxHealth
  end
 end
 wait(0.1) -- Проверяем каждые 0.1 секунды
 end
end

local function R(dt)
 local h = (os.clock() % 1)
 T.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
end

RS:BindToRenderStep("RStep", Enum.RenderPriority.Camera.Value + 1, R)

local function cleanup(platform)
 if platform and platform.Parent then
 platform:Destroy()
 end
 D = false
 T.Text = "Desync Start"
end

local function start_desync(char)
 if D then return end
 D = true
 T.Text = "Wait 2s: Spawning Platform"

 -- Запускаем Anti-Die в отдельном потоке
 coroutine.resume(coroutine.create(anti_die_loop))

 local HRP = char:WaitForChild("HumanoidRootPart", 5)
 if not HRP then cleanup(nil); return end

 local start_pos = HRP.Position
 local platform = nil

 -- 1. Создание платформы (2 секунды)
 wait(2) 

 platform = Instance.new("Part")
 platform.Size = Vector3.new(2, PLATFORM_H, 2)
 platform.CFrame = CFrame.new(start_pos) * CFrame.new(0, -1, 0) 
 platform.Transparency = 1 
 platform.CanCollide = true
 platform.Anchored = true
 platform.Parent = WS
 platform.Name = "D_Platform"

 T.Text = "Wait 2s: Teleporting to Platform"

 -- 2. Телепорт на платформу (2 секунды)
 wait(2)

 local new_cframe = CFrame.new(platform.Position + Vector3.new(0, HRP.Size.Y / 2 + platform.Size.Y / 2, 0))
 HRP.CFrame = new_cframe

 T.Text = "Activating Cloner..."

 -- 3. Активация клонера (автоматическая попытка)
 local cloner_name = "Quantum Cloner" -- <--- ИЗМЕНИТЕ ЭТО, ЕСЛИ ИМЯ КЛОНЕРА ДРУГОЕ
 local cloner = P.Backpack:FindFirstChild(cloner_name) or P.Character:FindFirstChild(cloner_name)

 if cloner and cloner:IsA("Tool") then
 char.Humanoid:EquipTool(cloner) -- Экипируем
 wait(0.1)
 cloner.Activated:Fire() -- Пытаемся активировать
 end

 -- В этом месте вы должны убедиться, что клонер сработал и произошел обмен позициями.

 T.Text = "Swapped. Teleporting Under Map."

 -- 4. Финальный телепорт под карту (1 секунда)
 wait(1)

 local under_map_cframe = HRP.CFrame + Vector3.new(0, -500, 0) -- Отправляем под карту
 HRP.CFrame = under_map_cframe

 T.Text = "FINISH"

 cleanup(platform)
end

T.MouseButton1Click:Connect(function()
 ifnot D then
 start_desync(P.Character or P.CharacterAdded:Wait())
 end
end)

P.CharacterAdded:Connect(function(char)
 if D then
 -- Если персонаж респавнится, прекращаем старый цикл.
 cleanup(nil) 
 end
end)
