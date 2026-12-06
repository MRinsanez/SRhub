-- language: Lua
-- SRhub | Speed Stealth para Bite By Night
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local SPEED_MULTIPLIER = 1.5 -- Comece com 1.5 (16 -> 24)
local enabled = true

print("[Speed] Stealth iniciado. Aperte Z para ligar/desligar.")

local function update_speed()
    if not enabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return end

    -- Se o jogador estiver se movendo, força o CFrame de forma suave
    if hum.MoveDirection.Magnitude > 0 then
        -- Calcula a nova posição com base na direção e na velocidade
        local novo_cframe = hrp.CFrame + (hum.MoveDirection * (0.5 * SPEED_MULTIPLIER))
        -- Aplica o CFrame diretamente (o anticheat vê isso como um "step" natural do motor)
        hrp.CFrame = novo_cframe
    end
end

-- Roda a cada frame (RenderStepped), mas com um delay de 0.01 para não pesar
RunService.RenderStepped:Connect(function()
    update_speed()
end)

-- Atalho para ligar/desligar
game:GetService("UserInputService").InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Z then
        enabled = not enabled
        print("[Speed] " .. (enabled and "LIGADO" or "DESLIGADO"))
    end
end)
