-- language: Lua
-- Substitua o botão "Auto Gen [Prompt]" por este:

local wireBtn, set_wire_visual = create_button(content, "Auto Gen [Touch]", C.green, function()
    SRhub.wire_enabled = not SRhub.wire_enabled
    if SRhub.wire_enabled then
        task.spawn(function()
            local playerChar = LocalPlayer.Character
            local hrp = playerChar and playerChar:FindFirstChild("HumanoidRootPart")
            
            while SRhub.wire_enabled do
                if not hrp or not hrp.Parent then break end
                
                local gens = {}
                for _, h in ipairs(SRhub.gen_highlights) do
                    if h.Parent and h.Adornee then table.insert(gens, h.Adornee) end
                end
                
                if #gens > 0 then
                    for _, gen in ipairs(gens) do
                        if not SRhub.wire_enabled then break end
                        
                        -- Pega a posição do gerador
                        local genPos = gen:GetPivot().Position
                        
                        -- Teleporta o jogador para dentro do gerador (força o toque)
                        pcall(function()
                            hrp.CFrame = CFrame.new(genPos)
                        end)
                        
                        task.wait(0.5) -- Tempo para o servidor registrar a colisão
                        
                        -- Dispara todos os prompts e click detectors do gerador
                        for _, d in ipairs(gen:GetDescendants()) do
                            if d:IsA("ProximityPrompt") then
                                pcall(function()
                                    d:InputHoldBegin()
                                    task.wait(d.HoldDuration + 0.5)
                                    d:InputHoldEnd()
                                end)
                            elseif d:IsA("ClickDetector") then
                                pcall(function()
                                    fireclickdetector(d)
                                end)
                            end
                        end
                        task.wait(0.5)
                    end
                end
                task.wait(1)
            end
        end)
    end
    return SRhub.wire_enabled
end)
