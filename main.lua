-- language: Lua
-- (Mantenha todo o código anterior do ESP, Fullbright e interface, e substitua APENAS a função do último botão por esta):

local wireBtn, set_wire_visual = create_button(content, "Auto Gen [Prompt]", C.green, function()
    SRhub.wire_enabled = not SRhub.wire_enabled
    if SRhub.wire_enabled then
        task.spawn(function()
            while SRhub.wire_enabled do
                local gens = {}
                -- Pega os geradores que o ESP já mapeou
                for _, h in ipairs(SRhub.gen_highlights) do
                    if h.Parent and h.Adornee then table.insert(gens, h.Adornee) end
                end
                
                -- Se não achou pelo ESP, varre o mapa
                if #gens == 0 then
                    for _, v in ipairs(workspace:GetDescendants()) do
                        if v:IsA("Model") and v.Name:lower():find("generator") then
                            table.insert(gens, v)
                        end
                    end
                end

                if #gens > 0 then
                    for _, gen in ipairs(gens) do
                        if not SRhub.wire_enabled then break end
                        
                        -- Procura o ProximityPrompt do gerador
                        for _, d in ipairs(gen:GetDescendants()) do
                            if d:IsA("ProximityPrompt") then
                                pcall(function()
                                    -- Força a interação completa, como se você segurasse E
                                    d:InputHoldBegin()
                                    task.wait(d.HoldDuration + 0.5)
                                    d:InputHoldEnd()
                                end)
                            end
                        end
                    end
                end
                task.wait(2)
            end
        end)
    end
    return SRhub.wire_enabled
end)
