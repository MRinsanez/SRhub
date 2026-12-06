-- language: Lua, file: srhub_wire.lua
-- Rode esse script separado apenas quando for usar o gerador.
print("[SRhub] Auto Wire carregado. Aguardando o gerador...")

local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = game:GetService("Players").LocalPlayer

-- Ative isso apertando a tecla 'W' 
local ativo = false

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.KeyCode == Enum.KeyCode.W then
        ativo = not ativo
        print("[SRhub] Auto Wire: " .. (ativo and "LIGADO" or "DESLIGADO"))
    end
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        if ativo then
            local vp = workspace.CurrentCamera.ViewportSize
            local scaleX, scaleY = vp.X / 1920, vp.Y / 1080
            local ys = { 252 * scaleY, 405 * scaleY, 560 * scaleY, 715 * scaleY }
            local left_x, right_x = 665 * scaleX, 1165 * scaleX
            
            -- Tentativa de conectar cada fio esquerdo com todos os direitos
            for i = 1, 4 do
                for j = 1, 4 do
                    if not ativo then break end
                    pcall(function()
                        VirtualUser:CaptureController()
                        VirtualUser:ClickButton1(Vector2.new(left_x, ys[i]))
                        task.wait(0.2)
                        VirtualUser:CaptureController()
                        VirtualUser:ClickButton1(Vector2.new(right_x, ys[j]))
                    end)
                    task.wait(0.8) -- Pausa para registrar
                end
            end
            task.wait(2) -- Pausa antes de recomeçar
        end
    end
end)
