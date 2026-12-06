-- language: Lua, file: ui.lua
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local C = {
    bg=Color3.fromRGB(12,8,20), surface=Color3.fromRGB(22,14,36), surface2=Color3.fromRGB(30,18,50),
    purple=Color3.fromRGB(148,60,255), purple_hi=Color3.fromRGB(190,120,255), purple_lo=Color3.fromRGB(60,20,110),
    text=Color3.fromRGB(238,230,255), text_dim=Color3.fromRGB(145,125,180), green=Color3.fromRGB(90,230,150),
    red=Color3.fromRGB(255,90,110), white=Color3.fromRGB(255,255,255), cyan=Color3.fromRGB(0, 255, 255),
}

local gui = Instance.new("ScreenGui"); gui.Name = "SRhub_Panel"; gui.ResetOnSpawn = false; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.DisplayOrder = 999; gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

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
closeBtn.MouseButton1Click:Connect(function() gui.Enabled = false end)

local content = Instance.new("Frame"); content.Size = UDim2.new(1, -28, 1, -118); content.Position = UDim2.new(0, 14, 0, 104); content.BackgroundTransparency = 1; content.ZIndex = 2; content.Parent = main
local layout = Instance.new("UIListLayout"); layout.Padding = UDim.new(0, 8); layout.SortOrder = Enum.SortOrder.LayoutOrder; layout.Parent = content

local function create_button(parent, label_text, accent_color, on_toggle)
    local btn = Instance.new("TextButton"); btn.Size = UDim2.new(1, 0, 0, 45); btn.BackgroundColor3 = C.surface; btn.BackgroundTransparency = 0.1; btn.Text = ""; btn.AutoButtonColor = false; btn.BorderSizePixel = 0; btn.ZIndex = 3; btn.Parent = parent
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
        TweenService:Create(btn, TweenInfo.new(0.08), { Size = UDim2.new(0.97, 0, 0, 42) }):Play(); task.wait(0.08)
        TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Back), { Size = UDim2.new(1, 0, 0, 45) }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.08), { Transparency = 0, Thickness = 2.5 }):Play(); task.wait(0.12)
        TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.6, Thickness = 1 }):Play()
        set_visual_state(on_toggle())
    end)
    return btn, set_visual_state
end

local espBtn, set_esp_visual = create_button(content, "Player ESP (Killer)", C.purple_hi, function()
    _G.SRhub_ESP_Player = not _G.SRhub_ESP_Player
    return _G.SRhub_ESP_Player
end)

local genBtn, set_gen_visual = create_button(content, "Generator ESP", Color3.fromRGB(255, 255, 0), function()
    _G.SRhub_ESP_Gen = not _G.SRhub_ESP_Gen
    return _G.SRhub_ESP_Gen
end)

local itemBtn, set_item_visual = create_button(content, "Items ESP", C.cyan, function()
    _G.SRhub_ESP_Item = not _G.SRhub_ESP_Item
    return _G.SRhub_ESP_Item
end)

local lightBtn, set_light_visual = create_button(content, "Fullbright", C.white, function()
    _G.SRhub_Fullbright = not _G.SRhub_Fullbright
    return _G.SRhub_Fullbright
end)

local wireBtn, set_wire_visual = create_button(content, "Auto Gen [Touch]", C.green, function()
    _G.SRhub_AutoGen = not _G.SRhub_AutoGen
    return _G.SRhub_AutoGen
end)

local collectBtn, set_collect_visual = create_button(content, "Auto Coletar Itens", C.cyan, function()
    _G.SRhub_AutoCollect = not _G.SRhub_AutoCollect
    return _G.SRhub_AutoCollect
end)

local speedBtn, set_speed_visual = create_button(content, "Speed (Stealth)", C.green, function()
    _G.SRhub_Speed_Enabled = not _G.SRhub_Speed_Enabled
    return _G.SRhub_Speed_Enabled
end)

local speedFrame = Instance.new("Frame"); speedFrame.Size = UDim2.new(1, 0, 0, 50); speedFrame.BackgroundColor3 = C.surface; speedFrame.BackgroundTransparency = 0.1; speedFrame.BorderSizePixel = 0; speedFrame.ZIndex = 3; speedFrame.Parent = content
Instance.new("UICorner", speedFrame).CornerRadius = UDim.new(0, 12)
local speedLabel = Instance.new("TextLabel"); speedLabel.Size = UDim2.new(1, -100, 1, 0); speedLabel.Position = UDim2.new(0, 18, 0, 0); speedLabel.BackgroundTransparency = 1; speedLabel.Text = "Velocidade (0.1 - 1.0):"; speedLabel.TextColor3 = C.text; speedLabel.Font = Enum.Font.GothamBold; speedLabel.TextSize = 14; speedLabel.TextXAlignment = Enum.TextXAlignment.Left; speedLabel.ZIndex = 4; speedLabel.Parent = speedFrame
local speedValLabel = Instance.new("TextLabel"); speedValLabel.Size = UDim2.new(0, 40, 1, 0); speedValLabel.Position = UDim2.new(1, -50, 0, 0); speedValLabel.BackgroundTransparency = 1; speedValLabel.Text = "0.15"; speedValLabel.TextColor3 = C.green; speedValLabel.Font = Enum.Font.GothamBold; speedValLabel.TextSize = 14; speedValLabel.TextXAlignment = Enum.TextXAlignment.Right; speedValLabel.ZIndex = 4; speedValLabel.Parent = speedFrame

local sliderBg = Instance.new("Frame"); sliderBg.Size = UDim2.new(1, -36, 0, 6); sliderBg.Position = UDim2.new(0, 18, 1, -12); sliderBg.BackgroundColor3 = C.surface2; sliderBg.BorderSizePixel = 0; sliderBg.ZIndex = 4; sliderBg.Parent = speedFrame
Instance.new("UICorner", sliderBg).CornerRadius = UDim.new(1, 0)
local sliderFill = Instance.new("Frame"); sliderFill.Size = UDim2.new(0.15, 0, 1, 0); sliderFill.BackgroundColor3 = C.purple_hi; sliderFill.BorderSizePixel = 0; sliderFill.ZIndex = 4; sliderFill.Parent = sliderBg
Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(1, 0)
local sliderDot = Instance.new("Frame"); sliderDot.Size = UDim2.new(0, 14, 0, 14); sliderDot.Position = UDim2.new(0.15, -7, 0.5, -7); sliderDot.BackgroundColor3 = C.white; sliderDot.BorderSizePixel = 0; sliderDot.ZIndex = 5; sliderDot.Parent = sliderBg
Instance.new("UICorner", sliderDot).CornerRadius = UDim.new(1, 0)

local isDragging = false
local function updateSpeed(value)
    value = math.clamp(value, 0.1, 1.0)
    local ratio = (value - 0.1) / (1.0 - 0.1)
    sliderFill.Size = UDim2.new(ratio, 0, 1, 0)
    sliderDot.Position = UDim2.new(ratio, -7, 0.5, -7)
    speedValLabel.Text = string.format("%.2f", value)
    _G.SRhub_Speed_Mult = value
end

sliderBg.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isDragging = true
        local mouseX = input.Position.X
        local startX = sliderBg.AbsolutePosition.X
        local width = sliderBg.AbsoluteSize.X
        local ratio = math.clamp((mouseX - startX) / width, 0, 1)
        updateSpeed(0.1 + (ratio * 0.9))
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local mouseX = input.Position.X
        local startX = sliderBg.AbsolutePosition.X
        local width = sliderBg.AbsoluteSize.X
        local ratio = math.clamp((mouseX - startX) / width, 0, 1)
        updateSpeed(0.1 + (ratio * 0.9))
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isDragging = false
    end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.End then gui.Enabled = not gui.Enabled
    elseif input.KeyCode == Enum.KeyCode.Delete then
        gui:Destroy()
        _G.SRhub_ESP_Player = false; _G.SRhub_ESP_Gen = false; _G.SRhub_ESP_Item = false; _G.SRhub_Fullbright = false; _G.SRhub_AutoGen = false; _G.SRhub_AutoCollect = false; _G.SRhub_Speed_Enabled = false
    end
end)

print("[SRhub] UI carregada.")
