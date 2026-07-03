-- ╔══════════════════════════════════════════════════════════════╗
-- ║              ⚡ NEON CYBER HUB v3.5 ⚡                      ║
-- ║         Cyberpunk Neural Interface System                   ║
-- ╚══════════════════════════════════════════════════════════════╝

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- ═══════════════════════════════════════════════════════════════
-- CORES CYBERPUNK
-- ═══════════════════════════════════════════════════════════════
local Colors = {
    NeonCyan = Color3.fromRGB(0, 255, 255),
    NeonMagenta = Color3.fromRGB(255, 0, 255),
    NeonPink = Color3.fromRGB(255, 20, 147),
    NeonPurple = Color3.fromRGB(147, 0, 255),
    NeonBlue = Color3.fromRGB(0, 150, 255),
    NeonGreen = Color3.fromRGB(0, 255, 100),
    NeonOrange = Color3.fromRGB(255, 140, 0),
    NeonRed = Color3.fromRGB(255, 50, 50),
    DarkBG = Color3.fromRGB(8, 8, 20),
    DarkPanel = Color3.fromRGB(12, 12, 30),
    DarkAccent = Color3.fromRGB(20, 20, 40),
    White = Color3.fromRGB(255, 255, 255),
    Black = Color3.fromRGB(0, 0, 0)
}

-- ═══════════════════════════════════════════════════════════════
-- CONFIGURAÇÕES
-- ═══════════════════════════════════════════════════════════════
local folder = workspace:WaitForChild("SpawnedBrainrots")
local farmSpawnLocation = workspace.Map.RaritySpawnArea["10"].Spawn -- Local do spawn
local farmItemLocation = Vector3.new(-32.238, 14.152, -234.854) -- Local do item
local baseLocation = nil -- Será definido quando o player spawnar

local targets = {
    ["Swag Soda"] = true,
    ["Lerulerulerule"] = true,
    ["Espresso Signora"] = true,
    ["67"] = true,
    ["Meowl"] = true,
    ["Triplito Tralaleritos"] = true
}

-- Estados dos sistemas
local espEnabled = false
local autoTakeEnabled = false
local autoFarmEnabled = false
local autoUpEnabled = false
local autoRebirthEnabled = false
local autoTrainEnabled = false

-- ═══════════════════════════════════════════════════════════════
-- CRIAÇÃO DA INTERFACE PRINCIPAL
-- ═══════════════════════════════════════════════════════════════
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NeonCyberHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = player:WaitForChild("PlayerGui")

-- Container Principal
local MainContainer = Instance.new("Frame")
MainContainer.Name = "MainContainer"
MainContainer.Size = UDim2.new(0, 380, 0, 600)
MainContainer.Position = UDim2.new(0.5, -190, 0.5, -300)
MainContainer.BackgroundColor3 = Colors.DarkBG
MainContainer.BackgroundTransparency = 0.15
MainContainer.BorderSizePixel = 0
MainContainer.ClipsDescendants = true
MainContainer.Active = true -- Importante para touch
MainContainer.Parent = ScreenGui

-- Bordas com gradiente
local BorderGlow = Instance.new("Frame")
BorderGlow.Size = UDim2.new(1, 4, 1, 4)
BorderGlow.Position = UDim2.new(0, -2, 0, -2)
BorderGlow.BackgroundColor3 = Colors.NeonCyan
BorderGlow.BackgroundTransparency = 0.85
BorderGlow.BorderSizePixel = 0
BorderGlow.ZIndex = 0
BorderGlow.Parent = MainContainer

local BorderGlow2 = Instance.new("Frame")
BorderGlow2.Size = UDim2.new(1, 8, 1, 8)
BorderGlow2.Position = UDim2.new(0, -4, 0, -4)
BorderGlow2.BackgroundColor3 = Colors.NeonMagenta
BorderGlow2.BackgroundTransparency = 0.9
BorderGlow2.BorderSizePixel = 0
BorderGlow2.ZIndex = 0
BorderGlow2.Parent = MainContainer

-- Grid de fundo
local GridLines = Instance.new("Frame")
GridLines.Size = UDim2.new(1, 0, 1, 0)
GridLines.BackgroundTransparency = 1
GridLines.ZIndex = 0
GridLines.Parent = MainContainer

for i = 1, 20 do
    local hLine = Instance.new("Frame")
    hLine.Size = UDim2.new(1, 0, 0, 1)
    hLine.Position = UDim2.new(0, 0, 0, i * 30)
    hLine.BackgroundColor3 = Colors.NeonCyan
    hLine.BackgroundTransparency = 0.95
    hLine.BorderSizePixel = 0
    hLine.Parent = GridLines
end

-- ═══════════════════════════════════════════════════════════════
-- BARRA SUPERIOR (ÁREA DE ARRASTO)
-- ═══════════════════════════════════════════════════════════════
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 45)
TopBar.BackgroundColor3 = Colors.DarkPanel
TopBar.BackgroundTransparency = 0.3
TopBar.BorderSizePixel = 0
TopBar.Active = true -- IMPORTANTE: Permite input touch
TopBar.ZIndex = 10
TopBar.Parent = MainContainer

local TopBarGradient = Instance.new("UIGradient")
TopBarGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 0, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 255))
})
TopBarGradient.Rotation = 90
TopBarGradient.Parent = TopBar

-- Texto "DRAG ME" na barra
local DragHint = Instance.new("TextLabel")
DragHint.Size = UDim2.new(0, 100, 0, 14)
DragHint.Position = UDim2.new(1, -160, 0, 30)
DragHint.Text = "↕ DRAG ME ↕"
DragHint.TextColor3 = Colors.NeonCyan
DragHint.TextTransparency = 0.5
DragHint.BackgroundTransparency = 1
DragHint.Font = Enum.Font.SciFi
DragHint.TextSize = 8
DragHint.TextXAlignment = Enum.TextXAlignment.Right
DragHint.ZIndex = 11
DragHint.Parent = TopBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0, 280, 0, 30)
Title.Position = UDim2.new(0, 15, 0, 8)
Title.Text = "⚡ NEON CYBER HUB"
Title.TextColor3 = Colors.White
Title.TextStrokeColor3 = Colors.NeonCyan
Title.TextStrokeTransparency = 0.5
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.SciFi
Title.TextSize = 20
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 11
Title.Parent = TopBar

-- Botões da barra
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 28, 0, 28)
MinimizeBtn.Position = UDim2.new(1, -65, 0, 8)
MinimizeBtn.Text = "─"
MinimizeBtn.TextColor3 = Colors.NeonCyan
MinimizeBtn.BackgroundColor3 = Colors.DarkAccent
MinimizeBtn.BackgroundTransparency = 0.3
MinimizeBtn.BorderSizePixel = 1
MinimizeBtn.BorderColor3 = Colors.NeonCyan
MinimizeBtn.Font = Enum.Font.SciFi
MinimizeBtn.TextSize = 16
MinimizeBtn.ZIndex = 12
MinimizeBtn.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -33, 0, 8)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Colors.NeonPink
CloseBtn.BackgroundColor3 = Colors.DarkAccent
CloseBtn.BackgroundTransparency = 0.3
CloseBtn.BorderSizePixel = 1
CloseBtn.BorderColor3 = Colors.NeonPink
CloseBtn.Font = Enum.Font.SciFi
CloseBtn.TextSize = 16
CloseBtn.ZIndex = 12
CloseBtn.Parent = TopBar

-- ═══════════════════════════════════════════════════════════════
-- SCROLLING FRAME
-- ═══════════════════════════════════════════════════════════════
local ContentFrame = Instance.new("ScrollingFrame")
ContentFrame.Size = UDim2.new(1, -10, 1, -55)
ContentFrame.Position = UDim2.new(0, 5, 0, 48)
ContentFrame.BackgroundTransparency = 1
ContentFrame.BorderSizePixel = 0
ContentFrame.ScrollBarThickness = 4
ContentFrame.ScrollBarImageColor3 = Colors.NeonCyan
ContentFrame.CanvasSize = UDim2.new(0, 0, 0, 780)
ContentFrame.ZIndex = 5
ContentFrame.Parent = MainContainer

-- ═══════════════════════════════════════════════════════════════
-- SISTEMA DE ARRASTO (DRAG TOUCH/MOUSE) - CORRIGIDO
-- ═══════════════════════════════════════════════════════════════
local isDragging = false
local dragStartPos = nil
local frameStartPos = nil

-- Função para iniciar o arrasto
local function onDragStart(input)
    -- Verifica se o input é na barra superior
    if input.UserInputType == Enum.UserInputType.MouseButton1 or 
       input.UserInputType == Enum.UserInputType.Touch then
        
        isDragging = true
        dragStartPos = input.Position
        frameStartPos = MainContainer.Position
        
        -- Feedback visual
        TweenService:Create(TopBar, TweenInfo.new(0.1), {
            BackgroundTransparency = 0.1
        }):Play()
        
        -- Muda o cursor
        DragHint.Text = "🔽 DRAGGING... 🔽"
        DragHint.TextColor3 = Colors.NeonMagenta
    end
end

-- Função para atualizar o arrasto
local function onDragUpdate(input)
    if not isDragging then return end
    
    local delta = input.Position - dragStartPos
    
    -- Calcula nova posição
    local newX = frameStartPos.X.Offset + delta.X
    local newY = frameStartPos.Y.Offset + delta.Y
    
    -- Limites da tela
    local screenSize = workspace.CurrentCamera.ViewportSize
    local frameSize = MainContainer.AbsoluteSize
    
    -- Margem de segurança
    local margin = 20
    
    newX = math.clamp(newX, -frameSize.X + margin, screenSize.X - margin)
    newY = math.clamp(newY, 0, screenSize.Y - 45) -- 45 = altura da barra
    
    MainContainer.Position = UDim2.new(0, newX, 0, newY)
end

-- Função para finalizar o arrasto
local function onDragEnd(input)
    if not isDragging then return end
    
    isDragging = false
    
    -- Restaura feedback visual
    TweenService:Create(TopBar, TweenInfo.new(0.1), {
        BackgroundTransparency = 0.3
    }):Play()
    
    DragHint.Text = "↕ DRAG ME ↕"
    DragHint.TextColor3 = Colors.NeonCyan
end

-- Conectar eventos de MOUSE
TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        onDragStart(input)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement and isDragging then
        onDragUpdate(input)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        onDragEnd(input)
    end
end)

-- Conectar eventos de TOUCH
TopBar.TouchTap:Connect(function(input)
    -- Touch tap não ativa drag, apenas cliques
end)

UserInputService.TouchStarted:Connect(function(input, gameProcessed)
    if not gameProcessed then
        -- Verifica se o toque foi na barra superior
        local touchPos = input.Position
        local barPos = TopBar.AbsolutePosition
        local barSize = TopBar.AbsoluteSize
        
        if touchPos.X >= barPos.X and touchPos.X <= barPos.X + barSize.X and
           touchPos.Y >= barPos.Y and touchPos.Y <= barPos.Y + barSize.Y then
            onDragStart({
                UserInputType = Enum.UserInputType.Touch,
                Position = touchPos
            })
        end
    end
end)

UserInputService.TouchMoved:Connect(function(input, gameProcessed)
    if isDragging then
        onDragUpdate({
            Position = input.Position
        })
    end
end)

UserInputService.TouchEnded:Connect(function(input, gameProcessed)
    if isDragging then
        onDragEnd(input)
    end
end)

-- ═══════════════════════════════════════════════════════════════
-- FUNÇÕES DE CRIAÇÃO DE ELEMENTOS UI
-- ═══════════════════════════════════════════════════════════════

local function CreateSection(title, yPos)
    local SectionContainer = Instance.new("Frame")
    SectionContainer.Size = UDim2.new(1, -20, 0, 28)
    SectionContainer.Position = UDim2.new(0, 10, 0, yPos)
    SectionContainer.BackgroundTransparency = 1
    SectionContainer.Parent = ContentFrame
    
    local LeftLine = Instance.new("Frame")
    LeftLine.Size = UDim2.new(0, 3, 0, 20)
    LeftLine.Position = UDim2.new(0, 0, 0, 4)
    LeftLine.BackgroundColor3 = Colors.NeonMagenta
    LeftLine.BorderSizePixel = 0
    LeftLine.Parent = SectionContainer
    
    local SectionTitle = Instance.new("TextLabel")
    SectionTitle.Size = UDim2.new(0, 200, 0, 20)
    SectionTitle.Position = UDim2.new(0, 12, 0, 4)
    SectionTitle.Text = "【 " .. title .. " 】"
    SectionTitle.TextColor3 = Colors.NeonMagenta
    SectionTitle.TextXAlignment = Enum.TextXAlignment.Left
    SectionTitle.BackgroundTransparency = 1
    SectionTitle.Font = Enum.Font.SciFi
    SectionTitle.TextSize = 12
    SectionTitle.Parent = SectionContainer
    
    local RightLine = Instance.new("Frame")
    RightLine.Size = UDim2.new(1, -220, 0, 1)
    RightLine.Position = UDim2.new(0, 210, 0, 14)
    RightLine.BackgroundColor3 = Colors.NeonMagenta
    RightLine.BackgroundTransparency = 0.5
    RightLine.BorderSizePixel = 0
    RightLine.Parent = SectionContainer
    
    return SectionContainer
end

local function CreateToggle(name, description, yPos, default, callback)
    local ToggleContainer = Instance.new("Frame")
    ToggleContainer.Size = UDim2.new(1, -20, 0, 50)
    ToggleContainer.Position = UDim2.new(0, 10, 0, yPos)
    ToggleContainer.BackgroundColor3 = Colors.DarkPanel
    ToggleContainer.BackgroundTransparency = 0.4
    ToggleContainer.BorderSizePixel = 1
    ToggleContainer.BorderColor3 = Colors.NeonCyan
    ToggleContainer.BorderMode = Enum.BorderMode.Inset
    ToggleContainer.Parent = ContentFrame
    
    ToggleContainer.MouseEnter:Connect(function()
        TweenService:Create(ToggleContainer, TweenInfo.new(0.2), {
            BackgroundTransparency = 0.2,
            BorderColor3 = Colors.NeonMagenta
        }):Play()
    end)
    ToggleContainer.MouseLeave:Connect(function()
        TweenService:Create(ToggleContainer, TweenInfo.new(0.2), {
            BackgroundTransparency = 0.4,
            BorderColor3 = Colors.NeonCyan
        }):Play()
    end)
    
    local Icon = Instance.new("TextLabel")
    Icon.Size = UDim2.new(0, 30, 0, 30)
    Icon.Position = UDim2.new(0, 10, 0, 10)
    Icon.Text = "⬡"
    Icon.TextColor3 = Colors.NeonCyan
    Icon.BackgroundTransparency = 1
    Icon.Font = Enum.Font.SciFi
    Icon.TextSize = 20
    Icon.Parent = ToggleContainer
    
    local ToggleName = Instance.new("TextLabel")
    ToggleName.Size = UDim2.new(0, 160, 0, 18)
    ToggleName.Position = UDim2.new(0, 45, 0, 6)
    ToggleName.Text = name
    ToggleName.TextColor3 = Colors.White
    ToggleName.TextXAlignment = Enum.TextXAlignment.Left
    ToggleName.BackgroundTransparency = 1
    ToggleName.Font = Enum.Font.SciFi
    ToggleName.TextSize = 13
    ToggleName.Parent = ToggleContainer
    
    local ToggleDesc = Instance.new("TextLabel")
    ToggleDesc.Size = UDim2.new(0, 160, 0, 14)
    ToggleDesc.Position = UDim2.new(0, 45, 0, 26)
    ToggleDesc.Text = description
    ToggleDesc.TextColor3 = Colors.NeonCyan
    ToggleDesc.TextXAlignment = Enum.TextXAlignment.Left
    ToggleDesc.BackgroundTransparency = 1
    ToggleDesc.Font = Enum.Font.SciFi
    ToggleDesc.TextSize = 8
    ToggleDesc.TextTransparency = 0.3
    ToggleDesc.Parent = ToggleContainer
    
    local Switch = Instance.new("TextButton")
    Switch.Size = UDim2.new(0, 50, 0, 24)
    Switch.Position = UDim2.new(1, -65, 0, 13)
    Switch.Text = ""
    Switch.BackgroundColor3 = default and Colors.NeonGreen or Color3.fromRGB(60, 0, 30)
    Switch.BorderSizePixel = 1
    Switch.BorderColor3 = default and Colors.NeonGreen or Colors.NeonPink
    Switch.Parent = ToggleContainer
    
    local SwitchDot = Instance.new("Frame")
    SwitchDot.Size = UDim2.new(0, 18, 0, 18)
    SwitchDot.Position = default and UDim2.new(0, 28, 0, 3) or UDim2.new(0, 3, 0, 3)
    SwitchDot.BackgroundColor3 = Colors.White
    SwitchDot.BorderSizePixel = 0
    SwitchDot.Parent = Switch
    
    local state = default
    
    Switch.MouseButton1Click:Connect(function()
        state = not state
        local targetColor = state and Colors.NeonGreen or Color3.fromRGB(60, 0, 30)
        local targetBorder = state and Colors.NeonGreen or Colors.NeonPink
        local targetPos = state and UDim2.new(0, 28, 0, 3) or UDim2.new(0, 3, 0, 3)
        
        TweenService:Create(Switch, TweenInfo.new(0.2), {
            BackgroundColor3 = targetColor,
            BorderColor3 = targetBorder
        }):Play()
        
        TweenService:Create(SwitchDot, TweenInfo.new(0.2), {
            Position = targetPos
        }):Play()
        
        callback(state)
    end)
    
    return ToggleContainer
end

local function CreateButton(name, description, yPos, callback, accentColor)
    local BtnContainer = Instance.new("Frame")
    BtnContainer.Size = UDim2.new(1, -20, 0, 45)
    BtnContainer.Position = UDim2.new(0, 10, 0, yPos)
    BtnContainer.BackgroundColor3 = Colors.DarkPanel
    BtnContainer.BackgroundTransparency = 0.4
    BtnContainer.BorderSizePixel = 1
    BtnContainer.BorderColor3 = accentColor or Colors.NeonPurple
    BtnContainer.BorderMode = Enum.BorderMode.Inset
    BtnContainer.Parent = ContentFrame
    
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 1, 0)
    Btn.BackgroundTransparency = 1
    Btn.Text = ""
    Btn.Parent = BtnContainer
    
    local Icon = Instance.new("TextLabel")
    Icon.Size = UDim2.new(0, 25, 0, 25)
    Icon.Position = UDim2.new(0, 10, 0, 10)
    Icon.Text = "▶"
    Icon.TextColor3 = accentColor or Colors.NeonPurple
    Icon.BackgroundTransparency = 1
    Icon.Font = Enum.Font.SciFi
    Icon.TextSize = 18
    Icon.Parent = BtnContainer
    
    local BtnName = Instance.new("TextLabel")
    BtnName.Size = UDim2.new(0, 180, 0, 18)
    BtnName.Position = UDim2.new(0, 40, 0, 5)
    BtnName.Text = name
    BtnName.TextColor3 = Colors.White
    BtnName.TextXAlignment = Enum.TextXAlignment.Left
    BtnName.BackgroundTransparency = 1
    BtnName.Font = Enum.Font.SciFi
    BtnName.TextSize = 13
    BtnName.Parent = BtnContainer
    
    local BtnDesc = Instance.new("TextLabel")
    BtnDesc.Size = UDim2.new(0, 180, 0, 14)
    BtnDesc.Position = UDim2.new(0, 40, 0, 24)
    BtnDesc.Text = description
    BtnDesc.TextColor3 = accentColor or Colors.NeonPurple
    BtnDesc.TextXAlignment = Enum.TextXAlignment.Left
    BtnDesc.BackgroundTransparency = 1
    BtnDesc.Font = Enum.Font.SciFi
    BtnDesc.TextSize = 8
    BtnDesc.TextTransparency = 0.3
    BtnDesc.Parent = BtnContainer
    
    local Arrow = Instance.new("TextLabel")
    Arrow.Size = UDim2.new(0, 20, 0, 20)
    Arrow.Position = UDim2.new(1, -30, 0, 13)
    Arrow.Text = "→"
    Arrow.TextColor3 = accentColor or Colors.NeonPurple
    Arrow.BackgroundTransparency = 1
    Arrow.Font = Enum.Font.SciFi
    Arrow.TextSize = 16
    Arrow.Parent = BtnContainer
    
    Btn.MouseEnter:Connect(function()
        TweenService:Create(BtnContainer, TweenInfo.new(0.2), {
            BackgroundTransparency = 0.1,
            BorderColor3 = Colors.White
        }):Play()
        TweenService:Create(Arrow, TweenInfo.new(0.2), {
            Position = UDim2.new(1, -25, 0, 13)
        }):Play()
    end)
    Btn.MouseLeave:Connect(function()
        TweenService:Create(BtnContainer, TweenInfo.new(0.2), {
            BackgroundTransparency = 0.4,
            BorderColor3 = accentColor or Colors.NeonPurple
        }):Play()
        TweenService:Create(Arrow, TweenInfo.new(0.2), {
            Position = UDim2.new(1, -30, 0, 13)
        }):Play()
    end)
    
    Btn.MouseButton1Click:Connect(function()
        TweenService:Create(BtnContainer, TweenInfo.new(0.1), {
            BackgroundTransparency = 0
        }):Play()
        task.wait(0.1)
        TweenService:Create(BtnContainer, TweenInfo.new(0.1), {
            BackgroundTransparency = 0.4
        }):Play()
        callback()
    end)
    
    return BtnContainer
end

-- ═══════════════════════════════════════════════════════════════
-- FUNÇÕES UTILITÁRIAS
-- ═══════════════════════════════════════════════════════════════
local function getRoot()
    local char = player.Character or player.CharacterAdded:Wait()
    local root = char:WaitForChild("HumanoidRootPart")
    -- Salva posição base
    if not baseLocation or (root.Position - baseLocation).Magnitude > 50 then
        baseLocation = root.Position
    end
    return root
end

local function getPart(obj)
    if obj:IsA("Model") then
        return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
    elseif obj:IsA("BasePart") then
        return obj
    end
end

local function teleportTo(position)
    local root = getRoot()
    if root and position then
        root.CFrame = CFrame.new(position)
        return true
    end
    return false
end

-- ═══════════════════════════════════════════════════════════════
-- SISTEMA ESP
-- ═══════════════════════════════════════════════════════════════
local espObjects = {}

local function createESP(obj)
    if espObjects[obj] then return end
    
    local part = getPart(obj)
    if not part then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_Highlight"
    highlight.FillColor = Colors.NeonMagenta
    highlight.OutlineColor = Colors.NeonCyan
    highlight.FillTransparency = 0.5
    highlight.OutlineTransparency = 0.1
    highlight.Adornee = obj
    highlight.Parent = obj
    
    local bill = Instance.new("BillboardGui")
    bill.Name = "ESP_Billboard"
    bill.Size = UDim2.new(0, 250, 0, 60)
    bill.AlwaysOnTop = true
    bill.Adornee = part
    bill.Parent = obj
    bill.MaxDistance = 500
    
    local billFrame = Instance.new("Frame")
    billFrame.Size = UDim2.new(1, 0, 1, 0)
    billFrame.BackgroundColor3 = Colors.DarkBG
    billFrame.BackgroundTransparency = 0.6
    billFrame.BorderSizePixel = 1
    billFrame.BorderColor3 = Colors.NeonCyan
    billFrame.Parent = bill
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0, 25)
    nameLabel.Position = UDim2.new(0, 5, 0, 5)
    nameLabel.Text = "⚡ " .. obj.Name
    nameLabel.TextColor3 = Colors.NeonCyan
    nameLabel.TextStrokeColor3 = Colors.NeonMagenta
    nameLabel.TextStrokeTransparency = 0.3
    nameLabel.BackgroundTransparency = 1
    nameLabel.Font = Enum.Font.SciFi
    nameLabel.TextSize = 14
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.Parent = billFrame
    
    local distLabel = Instance.new("TextLabel")
    distLabel.Size = UDim2.new(1, 0, 0, 20)
    distLabel.Position = UDim2.new(0, 5, 0, 32)
    distLabel.Text = "📡 Calculating..."
    distLabel.TextColor3 = Colors.NeonMagenta
    distLabel.TextStrokeTransparency = 0.5
    distLabel.BackgroundTransparency = 1
    distLabel.Font = Enum.Font.SciFi
    distLabel.TextSize = 11
    distLabel.TextXAlignment = Enum.TextXAlignment.Left
    distLabel.Parent = billFrame
    
    local distBar = Instance.new("Frame")
    distBar.Size = UDim2.new(0, 0, 0, 3)
    distBar.Position = UDim2.new(0, 5, 0, 52)
    distBar.BackgroundColor3 = Colors.NeonGreen
    distBar.BorderSizePixel = 0
    distBar.Parent = billFrame
    
    espObjects[obj] = {
        bill = bill,
        highlight = highlight,
        part = part,
        distBar = distBar,
        distLabel = distLabel
    }
end

-- ═══════════════════════════════════════════════════════════════
-- SISTEMA AUTO TAKE
-- ═══════════════════════════════════════════════════════════════
local collectedItems = {}
local COLLECT_COOLDOWN = 0.5

local function collectItem(obj)
    if not obj or not obj.Parent then return false end
    if collectedItems[obj] and tick() - collectedItems[obj] < COLLECT_COOLDOWN then return false end
    
    local part = getPart(obj)
    if not part then return false end
    
    collectedItems[obj] = tick()
    
    -- Método 1: ProximityPrompt
    local prompts = obj:GetDescendants()
    for _, descendant in ipairs(prompts) do
        if descendant:IsA("ProximityPrompt") then
            pcall(function()
                fireproximityprompt(descendant)
            end)
            return true
        end
    end
    
    -- Método 2: ClickDetector
    for _, descendant in ipairs(prompts) do
        if descendant:IsA("ClickDetector") then
            pcall(function()
                fireclickdetector(descendant)
            end)
            return true
        end
    end
    
    -- Método 3: Touch Interest
    local root = getRoot()
    if root and firetouchinterest then
        pcall(function()
            firetouchinterest(root, part, 0)
            task.wait(0.05)
            firetouchinterest(root, part, 1)
        end)
        return true
    end
    
    return false
end

-- ═══════════════════════════════════════════════════════════════
-- SISTEMA AUTO FARM (VAI AO SPAWN → ITEM → VOLTA)
-- ═══════════════════════════════════════════════════════════════
local farmLoopRunning = false
local farmState = "IDLE" -- IDLE, GOING_TO_SPAWN, GOING_TO_ITEM, COLLECTING, RETURNING
local currentTarget = nil

local function getClosestItem()
    local root = getRoot()
    if not root then return nil, nil end
    
    local closestObj = nil
    local closestDist = math.huge
    
    for name, _ in pairs(targets) do
        local obj = folder:FindFirstChild(name)
        if obj and obj.Parent then
            local part = getPart(obj)
            if part then
                local dist = (root.Position - part.Position).Magnitude
                if dist < closestDist then
                    closestDist = dist
                    closestObj = obj
                end
            end
        end
    end
    
    return closestObj, closestDist
end

local function startAutoFarm()
    if farmLoopRunning then return end
    farmLoopRunning = true
    farmState = "IDLE"
    baseLocation = getRoot().Position -- Salva posição inicial
    
    task.spawn(function()
        while autoFarmEnabled and farmLoopRunning do
            local root = getRoot()
            if not root then 
                task.wait(0.5)
                continue 
            end
            
            if farmState == "IDLE" then
                -- Primeiro vai para o spawn area
                farmState = "GOING_TO_SPAWN"
                ShowNotification("🚀 Going to spawn area...", Colors.NeonBlue, 1)
                
            elseif farmState == "GOING_TO_SPAWN" then
                -- Teleporta para o spawn
                if farmSpawnLocation then
                    local spawnPos
                    if typeof(farmSpawnLocation) == "Vector3" then
                        spawnPos = farmSpawnLocation
                    elseif farmSpawnLocation:IsA("BasePart") then
                        spawnPos = farmSpawnLocation.Position
                    else
                        spawnPos = farmSpawnLocation.Position
                    end
                    teleportTo(spawnPos)
                end
                task.wait(0.5)
                farmState = "GOING_TO_ITEM"
                ShowNotification("🎯 Looking for items...", Colors.NeonOrange, 1)
                
            elseif farmState == "GOING_TO_ITEM" then
                -- Vai para o local do item
                teleportTo(farmItemLocation)
                task.wait(0.3)
                
                -- Procura item próximo
                local closestObj, dist = getClosestItem()
                if closestObj and dist < 50 then
                    currentTarget = closestObj
                    farmState = "COLLECTING"
                    ShowNotification("📦 Item found! Collecting...", Colors.NeonGreen, 1)
                else
                    farmState = "RETURNING"
                    ShowNotification("❌ No items nearby", Colors.NeonRed, 1)
                end
                
            elseif farmState == "COLLECTING" then
                if currentTarget and currentTarget.Parent then
                    local part = getPart(currentTarget)
                    if part then
                        -- Vai exatamente para o item
                        teleportTo(part.Position)
                        task.wait(0.1)
                        
                        -- Tenta coletar várias vezes
                        local collected = false
                        for i = 1, 5 do
                            collected = collectItem(currentTarget)
                            if collected then
                                ShowNotification("✅ Item collected!", Colors.NeonGreen, 1)
                                task.wait(0.2)
                                break
                            end
                            task.wait(0.3)
                        end
                    end
                end
                
                -- Limpa referência
                if currentTarget and not currentTarget.Parent then
                    collectedItems[currentTarget] = nil
                end
                
                farmState = "RETURNING"
                
            elseif farmState == "RETURNING" then
                -- Volta para o spawn
                if farmSpawnLocation then
                    local spawnPos
                    if typeof(farmSpawnLocation) == "Vector3" then
                        spawnPos = farmSpawnLocation
                    elseif farmSpawnLocation:IsA("BasePart") then
                        spawnPos = farmSpawnLocation.Position
                    else
                        spawnPos = farmSpawnLocation.Position
                    end
                    teleportTo(spawnPos)
                end
                task.wait(0.5)
                farmState = "IDLE"
                ShowNotification("🔄 Restarting farm cycle...", Colors.NeonCyan, 1)
                
            end
            
            task.wait(0.3)
        end
        
        farmLoopRunning = false
        farmState = "IDLE"
        currentTarget = nil
    end)
end

local function stopAutoFarm()
    autoFarmEnabled = false
    farmLoopRunning = false
    farmState = "IDLE"
    currentTarget = nil
end

-- ═══════════════════════════════════════════════════════════════
-- SISTEMA AUTO TP TRAIN (CONTÍNUO)
-- ═══════════════════════════════════════════════════════════════
local trainLoopRunning = false

local lugares = {
    [0] = Vector3.new(22.594, 8.619, -235.723),
    [2] = Vector3.new(34.620, 8.635, -234.237),
    [6] = Vector3.new(48.545, 8.635, -237.418),
    [15] = Vector3.new(62.325, 8.531, -239.359)
}

local function startAutoTrain()
    if trainLoopRunning then return end
    trainLoopRunning = true
    
    task.spawn(function()
        while autoTrainEnabled and trainLoopRunning do
            pcall(function()
                local rebirths = player:WaitForChild("leaderstats"):WaitForChild("Rebirths")
                local r = rebirths.Value
                
                local targetPos
                if r >= 15 then
                    targetPos = lugares[15]
                elseif r >= 6 then
                    targetPos = lugares[6]
                elseif r >= 2 then
                    targetPos = lugares[2]
                else
                    targetPos = lugares[0]
                end
                
                if targetPos then
                    teleportTo(targetPos)
                end
            end)
            
            task.wait(0.3) -- Teleporta continuamente
        end
        
        trainLoopRunning = false
    end)
end

local function stopAutoTrain()
    autoTrainEnabled = false
    trainLoopRunning = false
end

-- ═══════════════════════════════════════════════════════════════
-- NOTIFICAÇÕES
-- ═══════════════════════════════════════════════════════════════
local function ShowNotification(text, color, duration)
    local notif = Instance.new("Frame")
    notif.Size = UDim2.new(0, 280, 0, 35)
    notif.Position = UDim2.new(0.5, -140, 0, -40)
    notif.BackgroundColor3 = Colors.DarkBG
    notif.BackgroundTransparency = 0.2
    notif.BorderSizePixel = 1
    notif.BorderColor3 = color or Colors.NeonCyan
    notif.ZIndex = 100
    notif.Parent = ScreenGui
    
    local notifText = Instance.new("TextLabel")
    notifText.Size = UDim2.new(1, -10, 1, 0)
    notifText.Position = UDim2.new(0, 5, 0, 0)
    notifText.Text = text
    notifText.TextColor3 = color or Colors.NeonCyan
    notifText.BackgroundTransparency = 1
    notifText.Font = Enum.Font.SciFi
    notifText.TextSize = 12
    notifText.Parent = notif
    
    TweenService:Create(notif, TweenInfo.new(0.3), {
        Position = UDim2.new(0.5, -140, 0, 10)
    }):Play()
    
    task.wait(duration or 2)
    
    TweenService:Create(notif, TweenInfo.new(0.3), {
        Position = UDim2.new(0.5, -140, 0, -40),
        BackgroundTransparency = 1
    }):Play()
    
    task.wait(0.3)
    notif:Destroy()
end

-- ═══════════════════════════════════════════════════════════════
-- CONSTRUÇÃO DA UI
-- ═══════════════════════════════════════════════════════════════

-- ESP Section
CreateSection("⚡ ESP SYSTEM", 10)
CreateToggle("Item ESP", "Highlight & track target items", 40, false, function(state)
    espEnabled = state
    if state then
        folder.ChildAdded:Connect(function(obj)
            if targets[obj.Name] and espEnabled then
                task.wait(0.1)
                createESP(obj)
            end
        end)
        
        for _, obj in pairs(folder:GetChildren()) do
            if targets[obj.Name] then
                createESP(obj)
            end
        end
        
        -- Atualizador ESP
        task.spawn(function()
            while espEnabled do
                local root = getRoot()
                if root then
                    for obj, data in pairs(espObjects) do
                        if not obj.Parent or not data.part.Parent then
                            if data.bill then data.bill:Destroy() end
                            if data.highlight then data.highlight:Destroy() end
                            espObjects[obj] = nil
                            continue
                        end
                        
                        local dist = (root.Position - data.part.Position).Magnitude
                        data.distLabel.Text = "📡 " .. math.floor(dist) .. "m"
                        
                        local maxDist = 100
                        local fillPercent = math.clamp(1 - (dist / maxDist), 0, 1)
                        data.distBar.Size = UDim2.new(fillPercent, 0, 0, 3)
                        
                        if dist < 10 then
                            data.distBar.BackgroundColor3 = Colors.NeonGreen
                            data.highlight.FillColor = Colors.NeonGreen
                        elseif dist < 30 then
                            data.distBar.BackgroundColor3 = Colors.NeonOrange
                            data.highlight.FillColor = Colors.NeonOrange
                        else
                            data.distBar.BackgroundColor3 = Colors.NeonRed
                            data.highlight.FillColor = Colors.NeonRed
                        end
                    end
                end
                task.wait(0.1)
            end
        end)
    end
end)

-- Auto Take Section
CreateSection("🎯 AUTO COLLECT", 100)
CreateToggle("Auto Take Items", "Collect nearby items (10 studs)", 130, false, function(state)
    autoTakeEnabled = state
    if state then
        task.spawn(function()
            while autoTakeEnabled do
                local root = getRoot()
                if root then
                    for name, _ in pairs(targets) do
                        local obj = folder:FindFirstChild(name)
                        if obj and obj.Parent then
                            local part = getPart(obj)
                            if part then
                                local dist = (root.Position - part.Position).Magnitude
                                if dist <= 10 then
                                    collectItem(obj)
                                end
                            end
                        end
                    end
                end
                task.wait(0.1)
            end
        end)
    end
end)

-- Auto Farm Section
CreateSection("🤖 AUTO FARM", 190)
CreateToggle("Auto Farm Loop", "Spawn → Item → Collect → Return", 220, false, function(state)
    autoFarmEnabled = state
    if state then
        startAutoFarm()
    else
        stopAutoFarm()
    end
end)

-- Teleport Section
CreateSection("🌀 TELEPORT", 280)
CreateButton("TP to Spawn Area", "Map.RaritySpawnArea['10'].Spawn", 310, function()
    if farmSpawnLocation then
        local spawnPos
        if typeof(farmSpawnLocation) == "Vector3" then
            spawnPos = farmSpawnLocation
        elseif farmSpawnLocation:IsA("BasePart") then
            spawnPos = farmSpawnLocation.Position
        else
            spawnPos = farmSpawnLocation.Position
        end
        teleportTo(spawnPos)
    end
end, Colors.NeonBlue)

CreateButton("TP to Item Location", "Vector3.new(-32.238, 14.152, -234.854)", 365, function()
    teleportTo(farmItemLocation)
end, Colors.NeonOrange)

-- Auto TP Train Section
CreateSection("🚂 AUTO TP TRAIN", 420)
CreateToggle("Auto TP to Train", "Continuously teleport to upgrade train", 450, false, function(state)
    autoTrainEnabled = state
    if state then
        startAutoTrain()
    else
        stopAutoTrain()
    end
end)

-- Auto Upgrades Section
CreateSection("📈 AUTO UPGRADES", 510)
CreateButton("Buy All Speed Upgrades", "Step5, Step75, Step500", 540, function()
    pcall(function()
        local remotes = game:GetService("ReplicatedStorage"):WaitForChild("Remotes")
        local buyUpgrade = remotes:WaitForChild("BuySpeedStepUpgrade")
        buyUpgrade:FireServer("Step5")
        task.wait(0.1)
        buyUpgrade:FireServer("Step75")
        task.wait(0.1)
        buyUpgrade:FireServer("Step500")
    end)
end, Colors.NeonGreen)

CreateToggle("Auto Speed Upgrades", "Loop buy all speed upgrades", 595, false, function(state)
    autoUpEnabled = state
    if state then
        task.spawn(function()
            while autoUpEnabled do
                pcall(function()
                    local remotes = game:GetService("ReplicatedStorage"):WaitForChild("Remotes")
                    local buyUpgrade = remotes:WaitForChild("BuySpeedStepUpgrade")
                    buyUpgrade:FireServer("Step5")
                    task.wait(0.1)
                    buyUpgrade:FireServer("Step75")
                    task.wait(0.1)
                    buyUpgrade:FireServer("Step500")
                end)
                task.wait(2)
            end
        end)
    end
end)

-- Auto Rebirth Section
CreateSection("🔄 AUTO REBIRTH", 660)
CreateButton("Rebirth Now", "Request immediate rebirth", 690, function()
    pcall(function()
        game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("RequestRebirth"):FireServer()
    end)
end, Colors.NeonPink)

CreateToggle("Auto Rebirth Loop", "Automatically rebirth every 5s", 745, false, function(state)
    autoRebirthEnabled = state
    if state then
        task.spawn(function()
            while autoRebirthEnabled do
                pcall(function()
                    game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("RequestRebirth"):FireServer()
                end)
                task.wait(5)
            end
        end)
    end
end)

-- ═══════════════════════════════════════════════════════════════
-- STATUS BAR
-- ═══════════════════════════════════════════════════════════════
local StatusBar = Instance.new("Frame")
StatusBar.Size = UDim2.new(1, 0, 0, 35)
StatusBar.Position = UDim2.new(0, 0, 1, -35)
StatusBar.BackgroundColor3 = Colors.DarkPanel
StatusBar.BackgroundTransparency = 0.4
StatusBar.BorderSizePixel = 0
StatusBar.ZIndex = 10
StatusBar.Parent = MainContainer

local StatusText = Instance.new("TextLabel")
StatusText.Size = UDim2.new(1, -20, 1, 0)
StatusText.Position = UDim2.new(0, 10, 0, 0)
StatusText.Text = "⚡ SYSTEM ONLINE ⚡"
StatusText.TextColor3 = Colors.NeonCyan
StatusText.BackgroundTransparency = 1
StatusText.Font = Enum.Font.SciFi
StatusText.TextSize = 10
StatusText.TextXAlignment = Enum.TextXAlignment.Left
StatusText.Parent = StatusBar

-- Farm State Display
local FarmStateText = Instance.new("TextLabel")
FarmStateText.Size = UDim2.new(0, 120, 1, 0)
FarmStateText.Position = UDim2.new(1, -130, 0, 0)
FarmStateText.Text = ""
FarmStateText.TextColor3 = Colors.NeonGreen
FarmStateText.BackgroundTransparency = 1
FarmStateText.Font = Enum.Font.SciFi
FarmStateText.TextSize = 8
FarmStateText.TextXAlignment = Enum.TextXAlignment.Right
FarmStateText.Parent = StatusBar

-- Atualiza status
task.spawn(function()
    while ScreenGui.Parent do
        local status = ""
        if espEnabled then status = status .. "🟢ESP " end
        if autoTakeEnabled then status = status .. "🟢TAKE " end
        if autoFarmEnabled then status = status .. "🟢FARM " end
        if autoTrainEnabled then status = status .. "🟢TRAIN " end
        if autoUpEnabled then status = status .. "🟢UP " end
        if autoRebirthEnabled then status = status .. "🟢RB " end
        
        if status == "" then
            status = "⚡ SYSTEM IDLE ⚡"
        end
        
        StatusText.Text = status
        
        -- Mostra estado do farm
        if autoFarmEnabled then
            FarmStateText.Text = "🚜 " .. farmState
        else
            FarmStateText.Text = ""
        end
        
        task.wait(0.5)
    end
end)

-- ═══════════════════════════════════════════════════════════════
-- ANIMAÇÕES E EFEITOS
-- ═══════════════════════════════════════════════════════════════

-- Scanline
task.spawn(function()
    local scanLine = Instance.new("Frame")
    scanLine.Size = UDim2.new(1, 0, 0, 2)
    scanLine.BackgroundColor3 = Colors.NeonCyan
    scanLine.BackgroundTransparency = 0.85
    scanLine.BorderSizePixel = 0
    scanLine.ZIndex = 20
    scanLine.Parent = MainContainer
    
    while ScreenGui.Parent do
        for i = 0, 1, 0.015 do
            scanLine.Position = UDim2.new(0, 0, i, 0)
            task.wait(0.03)
        end
    end
end)

-- Minimizar/Maximizar
local minimized = false
MinimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        ContentFrame.Visible = false
        StatusBar.Visible = false
        MainContainer.Size = UDim2.new(0, 380, 0, 50)
        MinimizeBtn.Text = "□"
    else
        ContentFrame.Visible = true
        StatusBar.Visible = true
        MainContainer.Size = UDim2.new(0, 380, 0, 600)
        MinimizeBtn.Text = "─"
    end
end)

-- Fechar
CloseBtn.MouseButton1Click:Connect(function()
    espEnabled = false
    autoTakeEnabled = false
    stopAutoFarm()
    stopAutoTrain()
    autoUpEnabled = false
    autoRebirthEnabled = false
    ScreenGui:Destroy()
end)

-- ═══════════════════════════════════════════════════════════════
-- INICIALIZAÇÃO
-- ═══════════════════════════════════════════════════════════════
ShowNotification("⚡ NEON CYBER HUB v3.5 ONLINE ⚡", Colors.NeonCyan, 3)
ShowNotification("🖱️ DRAG THE TOP BAR TO MOVE 🖱️", Colors.NeonMagenta, 2)
ShowNotification("📱 TOUCH & MOUSE SUPPORT 📱", Colors.NeonBlue, 2)

print("╔══════════════════════════════════════════════════════╗")
print("║     ⚡ NEON CYBER HUB v3.5 LOADED ⚡                ║")
print("║  Drag Touch: ✅ FIXED                               ║")
print("║  Farm: Spawn → Item → Collect → Return              ║")
print("║  ESP Enhanced with distance bars                    ║")
print("║  Auto Train Continuous TP                           ║")
print("╚══════════════════════════════════════════════════════╝")