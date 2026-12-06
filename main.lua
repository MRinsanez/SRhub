-- language: Lua, file: main.lua, target: Roblox (Bite By Night)
-- SRhub | Painel Completo + ESP + Auto Gen [Touch] + ESP de Itens
-- END = Esconder/Mostrar | DELETE = Parar tudo

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

local C = {
    bg=Color3.fromRGB(12,8,20), surface=Color3.fromRGB(22,14,36), surface2=Color3.fromRGB(30,18,50),
    purple=Color3.fromRGB(148,60,255), purple_hi=Color3.fromRGB(190,120,255), purple_lo=Color3.fromRGB(60,20,110),
    text=Color3.fromRGB(238,230,255), text_dim=Color3.fromRGB(145,125,180), green=Color3.fromRGB(90,230,150),
    red=Color3.fromRGB(255,90,110), white=Color3.fromRGB(255,255,255), cyan=Color3.fromRGB(0, 255, 255),
}

SRhub = SRhub or {}
SRhub.esp_enabled = false; SRhub.gen_enabled = false; SRhub.light_enabled = false; SRhub.wire_enabled = false
SRhub.items_enabled = false -- Novo estado
SRhub.is_visible = true; SRhub.player_data = {}; SRhub.gen_highlights = {}; SRhub.item_highlights = {}; SRhub._esp_conn = nil

local orig_light = { Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd, GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient }
local orig_fx = {}
for _, v in ipairs(Lighting:GetChildren()) do
    if v:IsA("Atmosphere") then orig_fx[v] = v.Density
    elseif v:IsA("BlurEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("BloomEffect") or v:IsA("SunRaysEffect") then orig_fx[v] = v.Enabled end
end

-- ============================================================
-- LÓGICA DO ESP (KILLER & PLAYER)
-- ============================================================
local function char_height(char)
    local minY, maxY
    for _, p in ipairs(char:GetChildren()) do
        if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
            local top = p.Position.Y + p.Size.Y / 2; local bot = p.Position.Y - p.Size.Y / 2
            if not maxY or top > maxY then maxY = top end; if not minY or bot < minY then minY = bot end
        end
    end
    if not maxY then return nil end
    return maxY - minY
end

local function median(t)
    table.sort(t); local n = #t
    if n == 0 then return nil end
    if n % 2 == 1 then return t[(n + 1) / 2] end
    return (t[n / 2] + t[n / 2 + 1]) / 2
end

local function is_killer_by_team(plr)
    local t = plr.Team and plr.Team.Name:lower() or ""
    return (t:find("killer") or t:find("katil")) and true or false
end

local function apply_esp(plr)
    if plr == LocalPlayer then return end
    local function attach(char)
        local old = char:FindFirstChild("SRhub_ESP"); if old then old:Destroy() end
        local h = Instance.new("Highlight"); h.Name = "SRhub_ESP"; h.Adornee = char; h.FillTransparency = 0.4; h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; h.Parent = char
        SRhub.player_data[plr] = { h = h, killer = is_killer_by_team(plr) }
        local c = SRhub.player_data[plr].killer and C.red or C.green
        h.FillColor = c; h.OutlineColor = c; h.Enabled = SRhub.esp_enabled
    end
    if plr.Character then task.spawn(attach, plr.Character) end
    plr.CharacterAdded:Connect(attach)
end

task.spawn(function()
    while true do
        task.wait(0.2); if not SRhub.esp_enabled then continue end
        local heights, list = {}, {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then local h = char_height(p.Character); if h then table.insert(heights, h); list[p] = h end end
        end
        local med = median(heights)
        if med and #heights >= 2 then
            for p, h in pairs(list) do
                if p ~= LocalPlayer and SRhub.player_data[p] then
                    local is_k = is_killer_by_team(p) or h > (med * 1.8)
                    if SRhub.player_data[p].killer ~= is_k then
                        SRhub.player_data[p].killer = is_k; local c = is_k and C.red or C.green
                        if SRhub.player_data[p].h then SRhub.player_data[p].h.FillColor = c; SRhub.player_data[p].h.OutlineColor = c end
                    end
                end
            end
        end
    end
end)

-- ============================================================
-- GERADORES, ITENS E LUZ
-- ============================================================
local function check_gen(v)
    if not v:IsA("Model") then return end
    if v:FindFirstAncestor("Server") then return end
    local n = v.Name:lower()
    if n:find("generator") and not (v.Parent:IsA("Model") and v.Parent.Name:lower():find("generator")) then
        local h = Instance.new("Highlight"); h.Name = "SRhub_GenESP"; h.Adornee = v
        h.FillColor = Color3.fromRGB(255, 255, 0); h.OutlineColor = Color3.fromRGB(255, 255, 0); h.FillTransparency = 0.5; h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; h.Enabled = SRhub.gen_enabled; h.Parent = v
        table.insert(SRhub.gen_highlights, h)
    end
end

local function check_items(v)
    if not v:IsA("Model") and not v:IsA("Part") then return end
    if v:FindFirstAncestor("Server") then return end
    local n = v.Name:lower()
    -- Procura por fusíveis, disjuntores, chaves (inglês e português)
    if n:find("fuse") or n:find("fusivel") or n:find("fusível") or n:find("breaker") or n:find("disjuntor") then
        local h = Instance.new("Highlight"); h.Name = "SRhub_ItemESP"; h.Adornee = v
        h.FillColor = C.cyan; h.OutlineColor = C.cyan; h.FillTransparency = 0.3; h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; h.Enabled = SRhub.items_enabled; h.Parent = v
        table.insert(SRhub.item_highlights, h)
    end
end

for _, v in ipairs(workspace:GetDescendants()) do 
    check_gen(v) 
    check_items(v)
end
workspace.DescendantAdded:Connect(function(v) 
    task.wait(0.2) 
    check_gen(v) 
    check_items(v)
end)

local function toggle_gens(on) for _, h in ipairs(SRhub.gen_highlights) do if h.Parent then h.Enabled = on end end end
local function toggle_items(on) for _, h in ipairs(SRhub.item_highlights) do if h.Parent then h.Enabled = on end end end

local function apply_light()
    if not SRhub.light_enabled then return end
    Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.FogEnd = 100000; Lighting.GlobalShadows = false
    Lighting.Ambient = Color3.fromRGB(178, 178, 178); Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
    for v in pairs(orig_fx) do if v.Parent then if v:IsA("Atmosphere") then v.Density = 0 else v.Enabled = false end end end
end
local function restore_light()
    for k, val in pairs(orig_light) do Lighting[k] = val end
    for v, val in pairs(orig_fx) do if v.Parent then if v:IsA("Atmosphere") then v.Density = val else v.Enabled = val end end end
end

-- ============================================================
-- INTERFACE SRHUB
-- ============================================================
local gui = Instance.new("ScreenGui"); gui.Name = "SRhub_Panel"; gui.ResetOnSpawn = false; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.DisplayOrder = 999
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local main = Instance.new("Frame"); main.Size = UDim2.new(0, 340, 0, 600); main.Position = UDim2.new(0.5, -170, 0.5, -300); main.BackgroundColor3 = C.bg; main.BackgroundTransparency = 0.03; main.BorderSizePixel = 0; main.Active = true; main.Draggable = true; main.Parent = gui
local mainCorner = Instance.new("UICorner"); mainCorner.CornerRadius = UDim.new(0, 16); mainCorner.Parent = main
local mainStroke = Instance.new("UIStroke"); mainStroke.Color = C.purple; mainStroke.Thickness = 1.2; mainStroke.Transparency = 0.45; mainStroke.Parent = main

local header = Instance.new("Frame"); header.Size = UDim2.new(1, 0, 0, 92); header.BackgroundColor3 = C.surface; header.BackgroundTransparency = 0.2; header.BorderSizePixel = 0; header.ZIndex = 2; header.Parent = main
local headerCorner = Instance.new("UICorner"); headerCorner.CornerRadius = UDim.new(0, 16); headerCorner.Parent = header
local headerMask = Instance.new("Frame"); headerMask.Size = UDim2.new(1, 0, 0, 18); headerMask.Position = UDim2.new(0, 0, 1, -18); headerMask.BackgroundColor3 = C.surface; headerMask.BackgroundTransparency = 0.2; headerMask.BorderSizePixel = 0; headerMask.ZIndex = 2; headerMask.Parent = header
local headerGrad = Instance.new("UIGradient"); headerGrad.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C.purple_lo),ColorSequenceKeypoint.new(0.5, C.surface),ColorSequenceKeypoint.new(1, C.surface)}); headerGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.7),NumberSequenceKeypoint.new(1, 0.2)}); headerGrad.Rotation = 25; headerGrad.Parent = header

local title = Instance.new("TextLabel"); title.Size = UDim2.new(1, 0, 0, 46); title.Position = UDim2.new(0, 0, 0, 10); title.BackgroundTransparency = 1; title.Text = "SRhub"; title.TextColor3 = C.purple_hi; title.Font = Enum.Font.GothamBlack; title.TextSize = 38; title.ZIndex = 3; title.Parent = header
task.spawn(function()
    while title.Parent do
        local t1 = TweenService:Create(title, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { TextColor3 = C.white }); t1:Play(); t1.Completed:Wait()
        local t2 = TweenService:Create(title, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { TextColor3 = C.purple_hi }); t2:Play(); t2.Completed:Wait()
    end
end)
local subtitle = Instance.new("TextLabel"); subtitle.Size = UDim2.new(1, 0, 0, 22); subtitle.Position = UDim2.new(0, 0, 0, 56); subtitle.BackgroundTransparency = 1; subtitle.Text = "bite by night"; subtitle.TextColor3 = C.text_dim; subtitle.Font = Enum.Font.GothamMedium; subtitle.TextSize = 13; subtitle.ZIndex = 3; subtitle.Parent = header

local closeBtn = Instance.new("TextButton"); closeBtn.Size = UDim2.new(0, 30, 0, 30); closeBtn.Position = UDim2.new(1, -40, 0, 12); closeBtn.BackgroundColor3 = C.surface2; closeBtn.BackgroundTransparency = 0.4; closeBtn.Text = "×"; closeBtn.TextColor3 = C.text_dim; closeBtn.Font = Enum.Font.GothamBold; closeBtn.TextSize = 22; closeBtn.BorderSizePixel = 0; closeBtn.ZIndex = 4; closeBtn.Parent = header
local closeCorner = Instance.new("UICorner"); closeCorner.CornerRadius = UDim.new(1, 0); closeCorner.Parent = closeBtn
closeBtn.MouseEnter:Connect(function() TweenService:Create(closeBtn, TweenInfo.new(0.15), { BackgroundColor3 = C.red, BackgroundTransparency = 0.1, TextColor3 = C.white }):Play() end)
closeBtn.MouseLeave:Connect(function() TweenService:Create(closeBtn, TweenInfo.new(0.2), { BackgroundColor3 = C.surface2, BackgroundTransparency = 0.4, TextColor3 = C.text_dim }):Play() end)
closeBtn.MouseButton1Click:Connect(function() SRhub.is_visible = false; gui.Enabled = false end)

local content = Instance.new("Frame"); content.Size = UDim2.new(1, -28, 1, -118); content.Position = UDim2.new(0, 14, 0, 104); content.BackgroundTransparency = 1; content.ZIndex = 2; content.Parent = main
local layout = Instance.new("UIListLayout"); layout.Padding = UDim.new(0, 10); layout.SortOrder = Enum.SortOrder.LayoutOrder; layout.Parent = content

local function create_button(parent, label_text, accent_color, on_toggle)
    local btn = Instance.new("TextButton"); btn.Size = UDim2.new(1, 0, 0, 50); btn.BackgroundColor3 = C.surface; btn.BackgroundTransparency = 0.1; btn.Text = ""; btn.AutoButtonColor = false; btn.BorderSizePixel = 0; btn.ZIndex = 3; btn.Parent = parent
    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 12); corner.Parent = btn
    local stroke = Instance.new("UIStroke"); stroke.Color = accent_color; stroke.Thickness = 1; stroke.Transparency = 0.6; stroke.Parent = btn
    local grad = Instance.new("UIGradient"); grad.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C.surface2),ColorSequenceKeypoint.new(1, C.surface)}); grad.Rotation = 90; grad.Parent = btn
    local label = Instance.new("TextLabel"); label.Size = UDim2.new(1, -80, 1, 0); label.Position = UDim2.new(0, 18, 0, 0); label.BackgroundTransparency = 1; label.Text = label_text; label.TextColor3 = C.text; label.Font = Enum.Font.GothamBold; label.TextSize = 14; label.TextXAlignment = Enum.TextXAlignment.Left; label.ZIndex = 4; label.Parent = btn
    local status = Instance.new("TextLabel"); status.Size = UDim2.new(0, 56, 1, 0); status.Position = UDim2.new(1, -70, 0, 0); status.BackgroundTransparency = 1; status.Text = "OFF"; status.TextColor3 = C.text_dim; status.Font = Enum.Font.GothamBold; status.TextSize = 12; status.TextXAlignment = Enum.TextXAlignment.Right; status.ZIndex = 4; status.Parent = btn
    local dot = Instance.new("Frame"); dot.Size = UDim2.new(0, 9, 0, 9); dot.Position = UDim2.new(1, -18, 0.5, -4.5); dot.BackgroundColor3 = C.text_dim; dot.BorderSizePixel = 0; dot.ZIndex = 4; dot.Parent = btn
    local dotCorner = Instance.new("UICorner"); dotCorner.CornerRadius = UDim.new(1, 0); dotCorner.Parent = dot
    btn.MouseEnter:Connect(function() TweenService:Create(btn, TweenInfo.new(0.2), { BackgroundTransparency = 0.0 }):Play(); TweenService:Create(stroke, TweenInfo.new(0.2), { Transparency = 0.15, Thickness = 1.8 }):Play(); TweenService:Create(label, TweenInfo.new(0.2), { TextColor3 = C.purple_hi }):Play() end)
    btn.MouseLeave:Connect(function() TweenService:Create(btn, TweenInfo.new(0.25), { BackgroundTransparency = 0.1 }):Play(); TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.6, Thickness = 1 }):Play(); if not btn:GetAttribute("Active") then TweenService:Create(label, TweenInfo.new(0.25), { TextColor3 = C.text }):Play() end end)
    local function set_visual_state(active)
        btn:SetAttribute("Active", active)
        TweenService:Create(btn, TweenInfo.new(0.3), { BackgroundTransparency = active and -0.05 or 0.1 }):Play()
        TweenService:Create(dot, TweenInfo.new(0.3), { BackgroundColor3 = active and C.green or C.text_dim }):Play()
        TweenService:Create(status, TweenInfo.new(0.3), { Text = active and "ON" or "OFF", TextColor3 = active and C.green or C.text_dim }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.3), { Color = active and C.green or accent_color, Transparency = active and 0.2 or 0.6 }):Play()
        if active then TweenService:Create(label, TweenInfo.new(0.3), { TextColor3 = C.purple_hi }):Play() end
    end
    btn.MouseButton1Click:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.08), { Size = UDim2.new(0.97, 0, 0, 47) }):Play(); task.wait(0.08)
        TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Back), { Size = UDim2.new(1, 0, 0, 50) }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.08), { Transparency = 0, Thickness = 2.5 }):Play(); task.wait(0.12)
        TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.6, Thickness = 1 }):Play()
        set_visual_state(on_toggle())
    end)
    return btn, set_visual_state
end

local espBtn, set_esp_visual = create_button(content, "Player ESP (Killer)", C.purple_hi, function()
    SRhub.esp_enabled = not SRhub.esp_enabled
    if SRhub.esp_enabled then
        for _, plr in ipairs(Players:GetPlayers()) do apply_esp(plr) end
        if not SRhub._esp_conn then SRhub._esp_conn = Players.PlayerAdded:Connect(function(p) if SRhub.esp_enabled then apply_esp(p) end end) end
    else
        for _, d in pairs(SRhub.player_data) do if d.h then d.h.Enabled = false end end
    end
    return SRhub.esp_enabled
end)

local genBtn, set_gen_visual = create_button(content, "Generator ESP", Color3.fromRGB(255, 255, 0), function()
    SRhub.gen_enabled = not SRhub.gen_enabled; toggle_gens(SRhub.gen_enabled); return SRhub.gen_enabled
end)

-- NOVO BOTÃO: ESP DE FUSÍVEIS E DISJUNTORES
local itemBtn, set_item_visual = create_button(content, "Items ESP (Fuse/Breaker)", C.cyan, function()
    SRhub.items_enabled = not SRhub.items_enabled; toggle_items(SRhub.items_enabled); return SRhub.items_enabled
end)

local lightBtn, set_light_visual = create_button(content, "Fullbright", C.white, function()
    SRhub.light_enabled = not SRhub.light_enabled
    if SRhub.light_enabled then apply_light() else restore_light() end; return SRhub.light_enabled
end)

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
                        
                        local genPos = gen:GetPivot().Position
                        pcall(function() hrp.CFrame = CFrame.new(genPos) end)
                        
                        task.wait(0.5)
                        
                        for _, d in ipairs(gen:GetDescendants()) do
                            if d:IsA("ProximityPrompt") then
                                pcall(function()
                                    d:InputHoldBegin()
                                    task.wait(d.HoldDuration + 0.5)
                                    d:InputHoldEnd()
                                end)
                            elseif d:IsA("ClickDetector") then
                                pcall(function() fireclickdetector(d) end)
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

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.KeyCode == Enum.KeyCode.End then SRhub.is_visible = not SRhub.is_visible; gui.Enabled = SRhub.is_visible
    elseif input.KeyCode == Enum.KeyCode.Delete then
        SRhub.esp_enabled = false; SRhub.gen_enabled = false; SRhub.light_enabled = false; SRhub.wire_enabled = false; SRhub.items_enabled = false
        for _, d in pairs(SRhub.player_data) do if d.h then d.h:Destroy() end end
        for _, h in ipairs(SRhub.gen_highlights) do if h then h:Destroy() end end
        for _, h in ipairs(SRhub.item_highlights) do if h then h:Destroy() end end
        restore_light(); if SRhub._esp_conn then SRhub._esp_conn:Disconnect(); SRhub._esp_conn = nil end
        gui:Destroy(); print("[SRhub] PÂNICO ATIVADO.")
    end
end)

print("[SRhub] Script carregado com sucesso.")
