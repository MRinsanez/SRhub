-- language: Lua
-- Substitua o bloco antigo do Speed por este:

local speedFrame = Instance.new("Frame")
speedFrame.Size = UDim2.new(1, 0, 0, 40)
speedFrame.BackgroundColor3 = C.surface
speedFrame.BackgroundTransparency = 0.1
speedFrame.BorderSizePixel = 0
speedFrame.ZIndex = 3
speedFrame.Parent = content
Instance.new("UICorner", speedFrame).CornerRadius = UDim.new(0, 12)

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0, 80, 1, 0)
speedLabel.Position = UDim2.new(0, 10, 0, 0)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Speed:"
speedLabel.TextColor3 = C.text
speedLabel.Font = Enum.Font.GothamBold
speedLabel.TextSize = 14
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.ZIndex = 4
speedLabel.Parent = speedFrame

local function setSpeed(val)
    local char = LocalPlayer.Character
    if char then 
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = val end 
    end
end

-- Cria 4 botões de velocidade
local speedValues = {16, 50, 100, 150}
for i, val in ipairs(speedValues) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 50, 1, -10)
    b.Position = UDim2.new(0, 90 + (i-1)*55, 0, 5)
    b.BackgroundColor3 = C.surface2
    b.Text = tostring(val)
    b.TextColor3 = C.text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.BorderSizePixel = 0
    b.Parent = speedFrame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    
    b.MouseButton1Click:Connect(function()
        setSpeed(val)
        b.BackgroundColor3 = C.green
        task.wait(0.3)
        b.BackgroundColor3 = C.surface2
    end)
end
