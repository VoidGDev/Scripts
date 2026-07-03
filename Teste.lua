--[[
    AxiomX Library v2.1 - Melhorada
    Interface moderna e otimizada para Roblox com novas funcionalidades.
    by AxiomX (Melhorias por Manus AI)
]]

--!strict

-- ============================================================================
-- SERVIÇOS
-- ============================================================================
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService") -- Adicionado para futuras funcionalidades, se necessário
local MarketplaceService = game:GetService("MarketplaceService") -- Adicionado para futuras funcionalidades, se necessário

local Player = Players.LocalPlayer

-- ============================================================================
-- CONFIGURAÇÃO GLOBAL DA BIBLIOTECA
-- ============================================================================
local AxiomX = {
    -- Definições de temas com cores mais consistentes e modernas
    Themes = {
        Default = {
            Primary = Color3.fromRGB(45, 85, 255),       -- Azul vibrante
            Secondary = Color3.fromRGB(30, 30, 40),     -- Cinza escuro para elementos secundários
            Background = Color3.fromRGB(20, 20, 25),    -- Fundo principal muito escuro
            Surface = Color3.fromRGB(25, 25, 30),       -- Superfícies de elementos (cards, painéis)
            Text = Color3.fromRGB(240, 240, 240),       -- Texto principal claro
            TextMuted = Color3.fromRGB(160, 160, 170),  -- Texto secundário/desativado
            Border = Color3.fromRGB(50, 50, 60),        -- Bordas sutis
            Success = Color3.fromRGB(50, 205, 50),      -- Verde para sucesso
            Error = Color3.fromRGB(255, 80, 80),        -- Vermelho para erro
            Warning = Color3.fromRGB(255, 165, 0),      -- Laranja para aviso
            Accent = Color3.fromRGB(100, 100, 255)      -- Cor de destaque geral
        },
        Dark = {
            Primary = Color3.fromRGB(100, 100, 255),
            Secondary = Color3.fromRGB(40, 40, 45),
            Background = Color3.fromRGB(10, 10, 15),
            Surface = Color3.fromRGB(20, 20, 25),
            Text = Color3.fromRGB(255, 255, 255),
            TextMuted = Color3.fromRGB(180, 180, 190),
            Border = Color3.fromRGB(60, 60, 70),
            Success = Color3.fromRGB(0, 255, 100),
            Error = Color3.fromRGB(255, 70, 70),
            Warning = Color3.fromRGB(255, 180, 0),
            Accent = Color3.fromRGB(150, 100, 255)
        },
        Light = {
            Primary = Color3.fromRGB(45, 85, 255),
            Secondary = Color3.fromRGB(240, 240, 245),
            Background = Color3.fromRGB(255, 255, 255),
            Surface = Color3.fromRGB(250, 250, 255),
            Text = Color3.fromRGB(20, 20, 25),
            TextMuted = Color3.fromRGB(100, 100, 110),
            Border = Color3.fromRGB(200, 200, 210),
            Success = Color3.fromRGB(0, 150, 0),
            Error = Color3.fromRGB(200, 0, 0),
            Warning = Color3.fromRGB(200, 100, 0),
            Accent = Color3.fromRGB(100, 50, 200)
        },

    -- Configurações padrão da interface
    Settings = {
        WindowSize = Vector2.new(600, 400), -- Usando Vector2 para clareza
        TabWidth = 160, -- Renomeado para clareza
        Theme = "Default",
        Animations = true,
        Transparency = 0.05,
        Scale = 1,
        CornerRadius = 8, -- Raio de canto padrão para elementos
        StrokeThickness = 1 -- Espessura de borda padrão
    },

    -- Armazenamento de estados e referências
    Flags = {}, -- Para armazenar estados de toggles, sliders, etc.
    Connections = {}, -- Para gerenciar conexões de eventos e evitar vazamentos de memória
    Windows = {}, -- Referências a janelas criadas
    Tabs = {}, -- Referências a abas criadas
    Notifications = {}, -- Para o novo sistema de notificações
    Icons = { -- Mapeamento de nomes de ícones para Asset IDs do Roblox
        -- Ícones padrão (FontAwesome ou similar)
        home = "rbxassetid://10709768226",
        settings = "rbxassetid://10709768226", -- Exemplo, usar um ícone de engrenagem real
        minus = "rbxassetid://10709768226", -- Exemplo, usar um ícone de menos real
        plus = "rbxassetid://10709768226", -- Exemplo, usar um ícone de mais real
        x = "rbxassetid://10709768226", -- Exemplo, usar um ícone de X real
        bell = "rbxassetid://10709768226", -- Exemplo, usar um ícone de sino real
        check = "rbxassetid://10709768226", -- Exemplo, usar um ícone de check real
        warning = "rbxassetid://10709768226", -- Exemplo, usar um ícone de aviso real
        arrow_right = "rbxassetid://10709768226", -- Exemplo, usar um ícone de seta para a direita real
        arrow_down = "rbxassetid://10709768226", -- Exemplo, usar um ícone de seta para baixo real
        circle = "rbxassetid://10709768226", -- Exemplo, usar um ícone de círculo real
        search = "rbxassetid://10709768226", -- Ícone de busca
        theme = "rbxassetid://10709768226", -- Ícone de tema
        info = "rbxassetid://10709768226" -- Ícone de informação
    }
}

-- ============================================================================
-- UTILITÁRIOS GERAIS
-- ============================================================================

-- Retorna o tema atual selecionado
local function GetTheme(): table
    return AxiomX.Themes[AxiomX.Settings.Theme] or AxiomX.Themes.Default
end

-- Função auxiliar para criar instâncias de UI de forma mais concisa
local function Create<T extends Instance>(className: string, parent: Instance?, properties: {[string]: any}?): T
    local instance = Instance.new(className)
    if properties then
        for prop, value in pairs(properties) do
            instance[prop] = value
        end
    end
    if parent then
        instance.Parent = parent
    end
    return instance :: T
end

-- Cria um Tween para animações de UI
local function CreateTween(instance: Instance, property: string, goal: any, duration: number?, easingStyle: Enum.EasingStyle?, easingDirection: Enum.EasingDirection?): Tween
    local tweenInfo = TweenInfo.new(
        duration or 0.3,
        easingStyle or Enum.EasingStyle.Quad,
        easingDirection or Enum.EasingDirection.Out
    )
    local tween = TweenService:Create(instance, tweenInfo, {[property]: goal})
    tween:Play()
    return tween
end

-- Adiciona um UICorner a uma instância
function AxiomX:AddCorner(instance: GuiObject, radius: number?): UICorner
    return Create("UICorner", instance, {
        CornerRadius = UDim.new(0, radius or AxiomX.Settings.CornerRadius)
    })
end

-- Adiciona um UIStroke a uma instância
function AxiomX:AddStroke(instance: GuiObject, color: Color3?, thickness: number?): UIStroke
    return Create("UIStroke", instance, {
        Color = color or GetTheme().Border,
        Thickness = thickness or AxiomX.Settings.StrokeThickness,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    })
end

-- Adiciona um UIGradient a uma instância
function AxiomX:AddGradient(instance: GuiObject, colors: ColorSequence?, rotation: number?): UIGradient
    return Create("UIGradient", instance, {
        Color = colors or ColorSequence.new({
            ColorSequenceKeypoint.new(0, GetTheme().Surface),
            ColorSequenceKeypoint.new(1, GetTheme().Background)
        }),
        Rotation = rotation or 90
    })
end

-- Retorna o asset ID de um ícone
function AxiomX:GetIcon(name: string): string
    return AxiomX.Icons[name:lower()] or "rbxassetid://10709768226" -- Ícone padrão (home)
end

-- ============================================================================
-- FUNÇÕES DE GERENCIAMENTO DE CONEXÕES
-- ============================================================================

-- Conecta um evento e armazena a conexão para limpeza posterior
function AxiomX:Connect(event: RBXScriptSignal, handler: (...any) -> any)
    local connection = event:Connect(handler)
    table.insert(self.Connections, connection)
    return connection
end

-- Desconecta todas as conexões armazenadas
function AxiomX:DisconnectAll()
    for _, connection in ipairs(self.Connections) do
        connection:Disconnect()
    end
    self.Connections = {}
end

-- ============================================================================
-- SISTEMA DE NOTIFICAÇÕES (NOVO)
-- ============================================================================

-- Cria e exibe uma notificação temporária
function AxiomX:Notify(config: {Title: string, Message: string, Type: "Success" | "Error" | "Warning" | "Info"})
    local notificationFrame = Create("Frame", ScreenGui, {
        Size = UDim2.new(0, 300, 0, 70),
        Position = UDim2.new(1, -310, 1, -80), -- Posição inicial (canto inferior direito)
        BackgroundColor3 = GetTheme().Surface,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        ZIndex = 999
    })
    self:AddCorner(notificationFrame, 8)
    self:AddStroke(notificationFrame, GetTheme().Border)

    local iconColor = GetTheme().Primary
    local iconImage = self:GetIcon("bell")

    if config.Type == "Success" then
        iconColor = GetTheme().Success
        iconImage = self:GetIcon("check")
    elseif config.Type == "Error" then
        iconColor = GetTheme().Error
        iconImage = self:GetIcon("x")
    elseif config.Type == "Warning" then
        iconColor = GetTheme().Warning
        iconImage = self:GetIcon("warning") -- Assumindo que você terá um ícone de warning
    end

    local icon = Create("ImageLabel", notificationFrame, {
        Size = UDim2.new(0, 30, 0, 30),
        Position = UDim2.new(0, 15, 0.5, -15),
        BackgroundTransparency = 1,
        Image = iconImage,
        ImageColor3 = iconColor
    })

    local titleLabel = Create("TextLabel", notificationFrame, {
        Size = UDim2.new(1, -70, 0, 20),
        Position = UDim2.new(0, 60, 0, 10),
        BackgroundTransparency = 1,
        Text = config.Title,
        TextColor3 = GetTheme().Text,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    local messageLabel = Create("TextLabel", notificationFrame, {
        Size = UDim2.new(1, -70, 0, 30),
        Position = UDim2.new(0, 60, 0, 30),
        BackgroundTransparency = 1,
        Text = config.Message,
        TextColor3 = GetTheme().TextMuted,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    -- Animação de entrada
    CreateTween(notificationFrame, "Position", UDim2.new(1, -310, 1, -80), 0.5, Enum.EasingStyle.OutBack)

    -- Animação de saída e destruição após 5 segundos
    task.delay(5, function()
        CreateTween(notificationFrame, "Position", UDim2.new(1, 10, 1, -80), 0.5, Enum.EasingStyle.InBack)
        task.delay(0.6, function()
            notificationFrame:Destroy()
        end)
    end)

    table.insert(self.Notifications, notificationFrame)
    -- Gerenciar múltiplas notificações para empilhamento (ex: empilhar na tela)
    -- Por simplicidade, esta versão apenas adiciona, mas não gerencia o empilhamento visual.
    -- Uma implementação mais robusta envolveria ajustar a posição de notificações existentes.

end

-- ============================================================================
-- COMPONENTES DA INTERFACE (Refatorados e Melhorados)
-- ============================================================================

-- Função para tornar um Frame arrastável
local function MakeDraggable(frame: GuiObject): {Disconnect: () -> ()}
    local dragging = false
    local dragInput: InputObject?
    local dragStart: Vector2
    local startPos: UDim2

    local function onInputBegan(input: InputObject)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end

    local function onInputChanged(input: InputObject)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end

    local function onInputEnded(input: InputObject)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end

    AxiomX:Connect(frame.InputBegan, onInputBegan)
    AxiomX:Connect(frame.InputChanged, onInputChanged)
    AxiomX:Connect(frame.InputEnded, onInputEnded)

    local connection = AxiomX:Connect(RunService.Heartbeat, function()
        if dragging and dragInput then
            local delta = dragInput.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    return {
        Disconnect = function()
            connection:Disconnect()
        end
    }
end

-- Cria o ScreenGui principal
local ScreenGui = Create("ScreenGui", CoreGui, {
    Name = "AxiomX",
    DisplayOrder = 10,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})

-- Container para Notificações
local NotificationContainer = Create("Frame", ScreenGui, {
    Size = UDim2.new(0, 250, 0, 0), -- Largura fixa, altura ajustável
    Position = UDim2.new(1, -260, 0, 10), -- Canto superior direito
    BackgroundTransparency = 1,
    LayoutOrder = 1,
    ZIndex = 5,
    AutomaticSize = Enum.AutomaticSize.Y,
    Layout = Create("UIListLayout", nil, {
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        Padding = UDim.new(0, 10)
    })
})

-- Função para adicionar notificações
function AxiomX:AddNotification(notificationType: string, title: string, message: string, duration: number?)
    duration = duration or 5 -- Duração padrão de 5 segundos

    local iconName = "info"
    local bgColor = currentTheme.Info
    local textColor = Color3.fromRGB(255, 255, 255)

    if notificationType == "success" then
        iconName = "check"
        bgColor = currentTheme.Success
    elseif notificationType == "error" then
        iconName = "x"
        bgColor = currentTheme.Error
    elseif notificationType == "warning" then
        iconName = "warning"
        bgColor = currentTheme.Warning
    end

    local NotificationFrame = Create("Frame", NotificationContainer, {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = bgColor,
        BackgroundTransparency = 0.1,
        LayoutOrder = 1,
        ZIndex = 5,
        Layout = Create("UIListLayout", nil, {
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Top,
            Padding = UDim.new(0, 5)
        }),
        Padding = Create("UIPadding", nil, {
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 10),
            PaddingTop = UDim.new(0, 10),
            PaddingBottom = UDim.new(0, 10)
        })
    })
    self:AddCorner(NotificationFrame, AxiomX.Settings.CornerRadius)
    self:AddStroke(NotificationFrame, bgColor, AxiomX.Settings.StrokeThickness)

    local HeaderFrame = Create("Frame", NotificationFrame, {
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        Layout = Create("UIListLayout", nil, {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 5)
        })
    })

    Create("ImageLabel", HeaderFrame, {
        Size = UDim2.new(0, 20, 0, 20),
        BackgroundTransparency = 1,
        Image = self:GetIcon(iconName),
        ImageColor3 = textColor
    })

    Create("TextLabel", HeaderFrame, {
        Size = UDim2.new(1, -25, 1, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = textColor,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    })

    Create("TextLabel", NotificationFrame, {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = message,
        TextColor3 = textColor,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top
    })

    -- Animação de desaparecimento
    TweenService:Create(NotificationFrame, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, duration), {BackgroundTransparency = 1, ["UIStroke.Transparency"] = 1}):Play()
    task.delay(duration + 0.5, function()
        NotificationFrame:Destroy()
    end)

    return NotificationFrame
end

-- ============================================================================
-- JANELA PRINCIPAL
-- ============================================================================

function AxiomX:CreateWindow(config: {Title: string?, Subtitle: string?, Size: Vector2?, Theme: string?}): table
    config = config or {}
    local title = config.Title or "AxiomX"
    local subtitle = config.Subtitle or "Library"
    local themeName = config.Theme or AxiomX.Settings.Theme

    -- Aplica o tema selecionado
    AxiomX.Settings.Theme = themeName
    local currentTheme = GetTheme()

    local windowSize = config.Size or AxiomX.Settings.WindowSize
    local width, height = windowSize.X, windowSize.Y

    local MainFrame = Create("ImageButton", ScreenGui, {
        Size = UDim2.fromOffset(width, height),
        Position = UDim2.new(0.5, -width/2, 0.5, -height/2),
        BackgroundColor3 = currentTheme.Background,
        AutoButtonColor = false,
        Active = true,
        Name = "MainWindow",
        -- Adicionando um BackgroundTransparency para um efeito mais moderno
        BackgroundTransparency = AxiomX.Settings.Transparency
    })
    self:AddCorner(MainFrame)
    self:AddStroke(MainFrame, currentTheme.Border, AxiomX.Settings.StrokeThickness)
    -- self:AddGradient(MainFrame) -- Removido para um visual mais limpo, pode ser adicionado de volta se desejado

    local dragHandler = MakeDraggable(MainFrame)

    local TopBar = Create("Frame", MainFrame, {
        Size = UDim2.new(1, 0, 0, 35),
        BackgroundColor3 = currentTheme.Surface,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0
    })
    self:AddCorner(TopBar, AxiomX.Settings.CornerRadius - 2) -- Cantos ligeiramente menores para o TopBar

    local TitleLabel = Create("TextLabel", TopBar, {
        Size = UDim2.new(0.5, 0, 1, 0),
        Position = UDim2.new(0, 15, 0, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = currentTheme.Text,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    local SubtitleLabel = Create("TextLabel", TopBar, {
        Size = UDim2.new(0.5, 0, 1, 0),
        Position = UDim2.new(0.5, 5, 0, 0),
        BackgroundTransparency = 1,
        Text = subtitle,
        TextColor3 = currentTheme.TextMuted,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    local ButtonHolder = Create("Frame", TopBar, {
        Size = UDim2.new(0, 70, 1, 0),
        Position = UDim2.new(1, -75, 0, 0),
        BackgroundTransparency = 1
    })

    local MinimizeBtn = Create("ImageButton", ButtonHolder, {
        Size = UDim2.new(0, 20, 0, 20),
        Position = UDim2.new(0, 0, 0.5, -10),
        BackgroundTransparency = 1,
        Image = self:GetIcon("minus"),
        ImageColor3 = currentTheme.Text
    })

    local CloseBtn = Create("ImageButton", ButtonHolder, {
        Size = UDim2.new(0, 20, 0, 20),
        Position = UDim2.new(1, -20, 0.5, -10),
        BackgroundTransparency = 1,
        Image = self:GetIcon("x"),
        ImageColor3 = currentTheme.Error
    })

    local TabBar = Create("ScrollingFrame", MainFrame, {
        Size = UDim2.new(0, AxiomX.Settings.TabWidth, 1, -35),
        Position = UDim2.new(0, 0, 0, 35),
        BackgroundColor3 = currentTheme.Surface,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = currentTheme.Primary,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y
    })
    local TabPadding = Create("UIPadding", TabBar, {
        PaddingTop = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 5),
        PaddingRight = UDim.new(0, 5)
    })
    local TabListLayout = Create("UIListLayout", TabBar, {
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder
    })

    local ContentContainer = Create("Frame", MainFrame, {
        Size = UDim2.new(1, -AxiomX.Settings.TabWidth, 1, -40), -- Ajustado para TabWidth
        Position = UDim2.new(0, AxiomX.Settings.TabWidth, 0, 37), -- Ajustado para TabWidth
        BackgroundTransparency = 1,
        ClipsDescendants = true
    })

    local currentTab: table?
    local minimized = false
    local originalSize: UDim2 = MainFrame.Size

    local Window = {
        _MainFrame = MainFrame,
        _TopBar = TopBar,
        _TitleLabel = TitleLabel,
        _SubtitleLabel = SubtitleLabel,
        _MinimizeBtn = MinimizeBtn,
        _CloseBtn = CloseBtn,
        _TabBar = TabBar
    }
    local allTabs: {table} = {}
    Window._allTabs = allTabs

    function Window:Minimize()
        minimized = not minimized
        if minimized then
            originalSize = MainFrame.Size
            CreateTween(MainFrame, "Size", UDim2.fromOffset(width, 35), 0.3)
            MinimizeBtn.Image = self:GetIcon("plus")
        else
            CreateTween(MainFrame, "Size", originalSize, 0.3)
            MinimizeBtn.Image = self:GetIcon("minus")
        end
    end

    function Window:Close()
        self:Dialog({
            Title = "Fechar Interface",
            Message = "Tem certeza que deseja fechar a interface AxiomX?",
            Buttons = {
                {Text = "Sim", Callback = function() ScreenGui:Destroy() end, Style = "Error"},
                {Text = "Não", Style = "Primary"}
            }
        })
    end

    function Window:SetTitle(newTitle: string?, newSubtitle: string?)
        if newTitle then TitleLabel.Text = newTitle end
        if newSubtitle then SubtitleLabel.Text = newSubtitle end
    end

    function Window:RefreshTheme()
        local newTheme = GetTheme()

        -- Atualiza cores da janela principal
        Window._MainFrame.BackgroundColor3 = newTheme.Background
        local stroke = Window._MainFrame:FindFirstChildOfClass("UIStroke")
        if stroke then stroke:Destroy() end
        AxiomX:AddStroke(Window._MainFrame, newTheme.Border, AxiomX.Settings.StrokeThickness)

        -- Atualiza cores da barra superior
        Window._TopBar.BackgroundColor3 = newTheme.Surface
        Window._TitleLabel.TextColor3 = newTheme.Text
        Window._SubtitleLabel.TextColor3 = newTheme.TextMuted
        Window._MinimizeBtn.ImageColor3 = newTheme.Text
        Window._CloseBtn.ImageColor3 = newTheme.Error

        -- Atualiza cores da barra de abas
        Window._TabBar.BackgroundColor3 = newTheme.Surface
        Window._TabBar.ScrollBarImageColor3 = newTheme.Primary

        -- Atualiza cores do container de notificações
        for _, notification in ipairs(NotificationContainer:GetChildren()) do
            if notification:IsA("Frame") then
                local header = notification:FindFirstChild("HeaderFrame")
                if header then
                    local icon = header:FindFirstChildOfClass("ImageLabel")
                    if icon then icon.ImageColor3 = newTheme.Text end
                    local titleLabel = header:FindFirstChildOfClass("TextLabel")
                    if titleLabel then titleLabel.TextColor3 = newTheme.Text end
                end
                local messageLabel = notification:FindFirstChildOfClass("TextLabel")
                if messageLabel then messageLabel.TextColor3 = newTheme.Text end
                local stroke = notification:FindFirstChildOfClass("UIStroke")
                if stroke then stroke.Color = newTheme.Border end
            end
        end



        -- Atualiza cores das abas existentes
        for _, tab in ipairs(Window._allTabs) do
            local tabButton = tab.Button
            local tabLabel = tabButton:FindFirstChildOfClass("TextLabel")
            local tabIcon = tabButton:FindFirstChildOfClass("ImageLabel")

            if tab == currentTab then
                tabButton.BackgroundColor3 = newTheme.Primary
                if tabLabel then tabLabel.TextColor3 = Color3.fromRGB(255, 255, 255) end
                if tabIcon then tabIcon.ImageColor3 = Color3.fromRGB(255, 255, 255) end
            else
                tabButton.BackgroundColor3 = newTheme.Surface
                if tabLabel then tabLabel.TextColor3 = newTheme.Text end
                if tabIcon then tabIcon.ImageColor3 = newTheme.Text end
            end

            -- Atualiza cores dos componentes dentro de cada aba
            for _, child in ipairs(tab.Content:GetChildren()) do
                if child:IsA("Frame") or child:IsA("ImageButton") or child:IsA("TextButton") then
                    if child.Name == "SectionFrame" then
                        local label = child:FindFirstChildOfClass("TextLabel")
                        if label then label.TextColor3 = newTheme.Primary end
                        local cStroke = child:FindFirstChildOfClass("UIStroke")
                        if cStroke then cStroke.Color = newTheme.Primary end
                    elseif child.Name == "ToggleFrame" then
                        local indicator = child:FindFirstChild("ToggleIndicator")
                        if indicator then
                            -- Precisa verificar o estado atual do toggle para aplicar a cor correta
                            local flag = child:GetAttribute("Flag") -- Assumindo que o flag é armazenado como um atributo
                            if flag and AxiomX.Flags[flag] ~= nil then
                                indicator.BackgroundColor3 = AxiomX.Flags[flag] and newTheme.Success or newTheme.Border
                            else
                                -- Fallback se o flag não for encontrado ou estado não definido
                                indicator.BackgroundColor3 = newTheme.Border
                            end -- Fecha o 'if flag and AxiomX.Flags[flag] ~= nil then'
                        end -- Fecha o 'if indicator then'
                        local label = child:FindFirstChildOfClass("TextLabel")
                        if label then label.TextColor3 = newTheme.Text end
                    elseif child.Name == "SliderFrame" then
                        local label = child:FindFirstChildOfClass("TextLabel")
                        if label then label.TextColor3 = newTheme.Text end
                        local valLabel = child:FindFirstChild("ValueLabel")
                        if valLabel then valLabel.TextColor3 = newTheme.Primary end
                        local bar = child:FindFirstChild("SliderBar")
                        if bar then
                            bar.BackgroundColor3 = newTheme.Border
                            local fill = bar:FindFirstChild("SliderFill")
                            if fill then fill.BackgroundColor3 = newTheme.Primary end
                            local knob = child:FindFirstChild("SliderKnob")
                            if knob then knob.ImageColor3 = newTheme.Text end
                        end -- Fecha o 'if bar then'
                        elseif child.Name == "DropdownButton" then
                            local label = child:FindFirstChildOfClass("TextLabel")
                            if label then label.TextColor3 = newTheme.Text end
                            local selLabel = child:FindFirstChild("SelectedLabel")
                            if selLabel then selLabel.TextColor3 = newTheme.TextMuted end
                            local arrow = child:FindFirstChild("Arrow")
                            if arrow then arrow.ImageColor3 = newTheme.TextMuted end
                            local dropdownFrame = child:FindFirstChild("DropdownFrame")
                            if dropdownFrame then
                                dropdownFrame.BackgroundColor3 = newTheme.Surface
                                local dStroke = dropdownFrame:FindFirstChildOfClass("UIStroke")
                                if dStroke then dStroke.Color = newTheme.Border end
                                for _, item in ipairs(dropdownFrame:GetChildren()) do
                                    if item:IsA("TextButton") then
                                        item.BackgroundColor3 = newTheme.Surface
                                        item.TextColor3 = newTheme.Text
                                    end
                                end
                            end -- Fecha o 'for _, item in ipairs'
                        end -- Fecha o 'if dropdownFrame then'
                        elseif child.Name == "TextBoxFrame" then
                            local label = child:FindFirstChildOfClass("TextLabel")
                            if label then label.TextColor3 = newTheme.Text end
                            local inputBox = child:FindFirstChild("InputBox")
                            if inputBox then
                                inputBox.BackgroundColor3 = newTheme.Background
                                local iStroke = inputBox:FindFirstChildOfClass("UIStroke")
                                if iStroke then iStroke.Color = newTheme.Border end
                                inputBox.PlaceholderColor3 = newTheme.TextMuted
                                inputBox.TextColor3 = newTheme.Text
                            end -- Fecha o 'if inputBox then'
                            -- Atualiza a cor do botão de busca, se existir
                            local searchIcon = child:FindFirstChild("SearchIcon")
                            if searchIcon then searchIcon.ImageColor3 = newTheme.TextMuted end
                        end -- Fecha o 'if child.Name == "TextBoxFrame" then'
                        elseif child.Name == "SearchFrame" then -- Adicionado para a barra de busca
                            local searchBox = child:FindFirstChildOfClass("TextBox")
                            if searchBox then
                                searchBox.BackgroundColor3 = newTheme.Surface
                                local sStroke = searchBox:FindFirstChildOfClass("UIStroke")
                                if sStroke then sStroke.Color = newTheme.Border end
                                searchBox.PlaceholderColor3 = newTheme.TextMuted
                                searchBox.TextColor3 = newTheme.Text
                            end
                            local searchIcon = child:FindFirstChild("SearchIcon")
                            if searchIcon then searchIcon.ImageColor3 = newTheme.TextMuted end
                        end -- Fecha o 'if child.Name == "SearchFrame" then'
                    elseif child.Name == "Button" then
                        local label = child:FindFirstChildOfClass("TextLabel")
                        if label then label.TextColor3 = newTheme.Text end
                        local arrow = child:FindFirstChild("Arrow")
                        if arrow then arrow.ImageColor3 = newTheme.TextMuted end
                    end
                end
            end
        end
    end

    function Window:SetTheme(themeName: string)
        if AxiomX.Themes[themeName] then
            AxiomX.Settings.Theme = themeName
            self:RefreshTheme()
            AxiomX:Notify({Title = "Tema Alterado", Message = "O tema da interface foi atualizado para " .. themeName .. ".", Type = "Info"})
        else
            AxiomX:Notify({Title = "Erro de Tema", Message = "O tema \"" .. themeName .. "\" não existe.", Type = "Error"})
        end
    end

    function Window:Destroy()
        dragHandler.Disconnect()
        self:DisconnectAll() -- Desconecta todos os eventos associados a esta janela
        MainFrame:Destroy()
        table.remove(AxiomX.Windows, table.find(AxiomX.Windows, Window))
    end

    AxiomX:Connect(MinimizeBtn.MouseButton1Click, function() Window:Minimize() end)
    AxiomX:Connect(CloseBtn.MouseButton1Click, function() Window:Close() end)

    -- ============================================================================
    -- ABAS (TABS)
    -- ============================================================================

    function Window:CreateTab(config: {Name: string, Icon: string?, Default: boolean?}): table
        config = config or {}
        local tabName = config.Name or "Nova Aba"
        local tabIcon = config.Icon or "home"
        local isDefault = config.Default or false

        local TabButton = Create("ImageButton", TabBar, {
            Size = UDim2.new(1, -10, 0, 35),
            BackgroundColor3 = currentTheme.Surface,
            BackgroundTransparency = 0.5,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            LayoutOrder = TabListLayout:GetNextOrder(),
            Name = tabName .. "TabButton"
        })
        self:AddCorner(TabButton, 6)

        local Icon = Create("ImageLabel", TabButton, {
            Size = UDim2.new(0, 20, 0, 20),
            Position = UDim2.new(0, 10, 0.5, -10),
            BackgroundTransparency = 1,
            Image = self:GetIcon(tabIcon),
            ImageColor3 = currentTheme.Text
        })

        local Label = Create("TextLabel", TabButton, {
            Size = UDim2.new(1, -40, 1, 0),
            Position = UDim2.new(0, 35, 0, 0),
            BackgroundTransparency = 1,
            Text = tabName,
            TextColor3 = currentTheme.Text,
            TextSize = 14,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left
        })

        local TabContent = Create("ScrollingFrame", ContentContainer, {
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.new(0, 0, 0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = currentTheme.Primary,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            Name = tabName .. "TabContent"
        })
        local ContentPadding = Create("UIPadding", TabContent, {
            PaddingTop = UDim.new(0, 10),
            PaddingBottom = UDim.new(0, 10),
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 10)
        })
        local ContentLayout = Create("UIListLayout", TabContent, {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder
        })

        local Tab = {
            Content = TabContent,
            Button = TabButton,
            Name = tabName,
            _layoutOrder = 0 -- Propriedade interna para LayoutOrder
        }
        table.insert(allTabs, Tab)
        table.insert(AxiomX.Tabs, Tab)

        -- Função auxiliar para obter o próximo LayoutOrder
        function ContentLayout:GetNextOrder(): number
            self._layoutOrder = (self._layoutOrder or 0) + 1
            return self._layoutOrder
        end

        local function SelectTab()
            if currentTab then
                currentTab.Content.Visible = false
                CreateTween(currentTab.Button, "BackgroundColor3", currentTheme.Surface, 0.2)
                CreateTween(currentTab.Button.Icon, "ImageColor3", currentTheme.Text, 0.2)
                CreateTween(currentTab.Button.Label, "TextColor3", currentTheme.Text, 0.2)
            end
            TabContent.Visible = true
            CreateTween(TabButton, "BackgroundColor3", currentTheme.Primary, 0.2)
            CreateTween(Icon, "ImageColor3", Color3.fromRGB(255, 255, 255), 0.2)
            CreateTween(Label, "TextColor3", Color3.fromRGB(255, 255, 255), 0.2)
            currentTab = Tab
        end

        AxiomX:Connect(TabButton.MouseButton1Click, SelectTab)

        if isDefault then
            SelectTab()
        end

        -- ============================================================================
        -- COMPONENTES DA ABA (Refatorados e Melhorados)
        -- ============================================================================

        function Tab:AddSection(config: {Name: string}): table
            config = config or {}
            local sectionName = config.Name or "Seção"

            local SectionFrame = Create("Frame", TabContent, {
                Size = UDim2.new(1, 0, 0, 25),
                BackgroundTransparency = 1,
                LayoutOrder = ContentLayout:GetNextOrder()
            })
            local SectionLabel = Create("TextLabel", SectionFrame, {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Text = sectionName:upper(),
                TextColor3 = currentTheme.Primary,
                TextSize = 14,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left
            })
            self:AddStroke(SectionLabel, currentTheme.Primary, 0.5) -- Adiciona um stroke sutil

            local SectionObj = {}
            function SectionObj:SetName(newName: string)
                SectionLabel.Text = newName:upper()
            end
            return SectionObj
        end

        function Tab:AddSearchBar(config: {Placeholder: string, Callback: (searchText: string) -> ()}): TextBox
            config = config or {}
            local placeholder = config.Placeholder or "Buscar..."
            local callback = config.Callback or function() end

            local SearchFrame = Create("Frame", TabContent, {
                Size = UDim2.new(1, 0, 0, 30),
                BackgroundTransparency = 1,
                LayoutOrder = ContentLayout:GetNextOrder(),
                Name = "SearchFrame"
            })

            local SearchBox = Create("TextBox", SearchFrame, {
                Size = UDim2.new(1, -30, 1, 0),
                Position = UDim2.new(0, 0, 0, 0),
                BackgroundColor3 = currentTheme.Surface,
                BackgroundTransparency = 0.1,
                BorderSizePixel = 0,
                PlaceholderText = placeholder,
                PlaceholderColor3 = currentTheme.TextMuted,
                Text = "",
                TextColor3 = currentTheme.Text,
                TextSize = 14,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                ClearTextOnFocus = false
            })
            AxiomX:AddCorner(SearchBox, AxiomX.Settings.CornerRadius)
            AxiomX:AddStroke(SearchBox, currentTheme.Border, AxiomX.Settings.StrokeThickness)

            local SearchIcon = Create("ImageLabel", SearchFrame, {
                Size = UDim2.new(0, 20, 0, 20),
                Position = UDim2.new(1, -25, 0.5, -10),
                BackgroundTransparency = 1,
                Image = AxiomX:GetIcon("search"),
                ImageColor3 = currentTheme.TextMuted
            })

            SearchBox.Changed:Connect(function(property)
                if property == "Text" then
                    callback(SearchBox.Text)
                end
            end)

            return SearchBox
        end

        function Tab:AddButton(config: {Name: string, Callback: (() -> ())?, Style: "Primary" | "Success" | "Error" | "Warning"?}): table
            config = config or {}
            local btnName = config.Name or "Botão"
            local callback = config.Callback or function() end
            local style = config.Style or "Primary"

            local Button = Create("ImageButton", TabContent, {
                Size = UDim2.new(1, 0, 0, 35),
                BackgroundColor3 = currentTheme.Surface,
                AutoButtonColor = false,
                BorderSizePixel = 0,
                LayoutOrder = ContentLayout:GetNextOrder()
            })
            self:AddCorner(Button, 6)

            local Label = Create("TextLabel", Button, {
                Size = UDim2.new(1, -45, 1, 0),
                Position = UDim2.new(0, 10, 0, 0),
                BackgroundTransparency = 1,
                Text = btnName,
                TextColor3 = currentTheme.Text,
                TextSize = 13,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left
            })

            local Arrow = Create("ImageLabel", Button, {
                Size = UDim2.new(0, 16, 0, 16),
                Position = UDim2.new(1, -25, 0.5, -8),
                BackgroundTransparency = 1,
                Image = self:GetIcon("arrow_right"), -- Assumindo um ícone de seta para a direita
                ImageColor3 = currentTheme.TextMuted
            })

            -- Cores baseadas no estilo
            local baseColor = currentTheme.Surface
            local hoverColor = currentTheme.Primary
            local textColor = currentTheme.Text

            if style == "Success" then
                hoverColor = currentTheme.Success
            elseif style == "Error" then
                hoverColor = currentTheme.Error
            elseif style == "Warning" then
                hoverColor = currentTheme.Warning
            end

            AxiomX:Connect(Button.MouseEnter, function()
                CreateTween(Button, "BackgroundColor3", hoverColor, 0.2)
                CreateTween(Label, "TextColor3", Color3.fromRGB(255, 255, 255), 0.2)
                CreateTween(Arrow, "ImageColor3", Color3.fromRGB(255, 255, 255), 0.2)
            end)
            AxiomX:Connect(Button.MouseLeave, function()
                CreateTween(Button, "BackgroundColor3", baseColor, 0.2)
                CreateTween(Label, "TextColor3", textColor, 0.2)
                CreateTween(Arrow, "ImageColor3", currentTheme.TextMuted, 0.2)
            end)
            AxiomX:Connect(Button.MouseButton1Click, callback)

            local ButtonObj = {}
            function ButtonObj:SetText(newText: string)
                Label.Text = newText
            end
            return ButtonObj
        end

        function Tab:AddToggle(config: {Name: string, Default: boolean?, Callback: ((boolean) -> ())?, Flag: string?}): table
            config = config or {}
            local toggleName = config.Name or "Opção"
            local defaultValue = config.Default or false
            local callback = config.Callback or function() end
            local flag = config.Flag

            local ToggleFrame = Create("ImageButton", TabContent, {
                Size = UDim2.new(1, 0, 0, 35),
                BackgroundColor3 = currentTheme.Surface,
                AutoButtonColor = false,
                BorderSizePixel = 0,
                LayoutOrder = ContentLayout:GetNextOrder()
            })
            if flag then ToggleFrame:SetAttribute("Flag", flag) end
            self:AddCorner(ToggleFrame, 6)

            local Label = Create("TextLabel", ToggleFrame, {
                Size = UDim2.new(1, -60, 1, 0),
                Position = UDim2.new(0, 10, 0, 0),
                BackgroundTransparency = 1,
                Text = toggleName,
                TextColor3 = currentTheme.Text,
                TextSize = 13,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left
            })

            local ToggleIndicator = Create("Frame", ToggleFrame, {
                Size = UDim2.new(0, 40, 0, 20),
                Position = UDim2.new(1, -50, 0.5, -10),
                BackgroundColor3 = defaultValue and currentTheme.Success or currentTheme.Border,
                BackgroundTransparency = 0.3
            })
            self:AddCorner(ToggleIndicator, 10)

            local ToggleKnob = Create("Frame", ToggleIndicator, {
                Size = UDim2.new(0, 16, 0, 16),
                Position = defaultValue and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
                BackgroundColor3 = currentTheme.Text
            })
            self:AddCorner(ToggleKnob, 8)

            local state = defaultValue

            local function SetState(newState: boolean)
                state = newState
                CreateTween(ToggleIndicator, "BackgroundColor3", state and currentTheme.Success or currentTheme.Border, 0.2)
                CreateTween(ToggleKnob, "Position", state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8), 0.2)
                callback(state)
                if flag then
                    AxiomX.Flags[flag] = state
                end
            end

            AxiomX:Connect(ToggleFrame.MouseButton1Click, function()
                SetState(not state)
            end)

            if flag and AxiomX.Flags[flag] ~= nil then
                SetState(AxiomX.Flags[flag])
            end

            local ToggleObj = {}
            function ToggleObj:Set(newState: boolean)
                SetState(newState)
            end
            function ToggleObj:Get(): boolean
                return state
            end
            return ToggleObj
        end

        function Tab:AddSlider(config: {Name: string, Min: number?, Max: number?, Default: number?, Callback: ((number) -> ())?, Flag: string?, Suffix: string?}): table
            config = config or {}
            local sliderName = config.Name or "Controle Deslizante"
            local min = config.Min or 0
            local max = config.Max or 100
            local defaultValue = config.Default or 50
            local callback = config.Callback or function() end
            local flag = config.Flag
            local suffix = config.Suffix or ""

            local SliderFrame = Create("Frame", TabContent, {
                Size = UDim2.new(1, 0, 0, 50),
                BackgroundColor3 = currentTheme.Surface,
                BorderSizePixel = 0,
                LayoutOrder = ContentLayout:GetNextOrder()
            })
            self:AddCorner(SliderFrame, 6)

            local Label = Create("TextLabel", SliderFrame, {
                Size = UDim2.new(1, -20, 0, 20),
                Position = UDim2.new(0, 10, 0, 5),
                BackgroundTransparency = 1,
                Text = sliderName,
                TextColor3 = currentTheme.Text,
                TextSize = 13,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left
            })

            local ValueLabel = Create("TextLabel", SliderFrame, {
                Size = UDim2.new(0, 50, 0, 20),
                Position = UDim2.new(1, -60, 0, 5),
                BackgroundTransparency = 1,
                Text = tostring(defaultValue) .. suffix,
                TextColor3 = currentTheme.Primary,
                TextSize = 13,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Right
            })

            local SliderBar = Create("Frame", SliderFrame, {
                Size = UDim2.new(1, -30, 0, 4),
                Position = UDim2.new(0, 15, 0, 35),
                BackgroundColor3 = currentTheme.Border,
                BackgroundTransparency = 0.3
            })
            self:AddCorner(SliderBar, 2)

            local SliderFill = Create("Frame", SliderBar, {
                Size = UDim2.new((defaultValue - min) / (max - min), 0, 1, 0),
                BackgroundColor3 = currentTheme.Primary
            })
            self:AddCorner(SliderFill, 2)

            local SliderKnob = Create("ImageButton", SliderFrame, {
                Size = UDim2.new(0, 12, 0, 12),
                Position = UDim2.new(0, 15 + ((defaultValue - min) / (max - min) * (SliderBar.AbsoluteSize.X - 12)), 0, 31), -- Posição inicial correta
                BackgroundTransparency = 1,
                Image = self:GetIcon("circle"), -- Usando um ícone de círculo para o knob
                ImageColor3 = currentTheme.Text
            })

            local value = defaultValue
            local dragging = false

            local function UpdateSlider(input: InputObject)
                local pos = input.Position.X - SliderBar.AbsolutePosition.X
                local percent = math.clamp(pos / SliderBar.AbsoluteSize.X, 0, 1)
                local newValue = min + (percent * (max - min))
                newValue = math.floor(newValue * 100) / 100 -- Arredonda para 2 casas decimais

                value = newValue
                SliderFill.Size = UDim2.new(percent, 0, 1, 0)
                SliderKnob.Position = UDim2.new(0, 15 + (percent * (SliderBar.AbsoluteSize.X - 12)), 0, 31)
                ValueLabel.Text = tostring(value) .. suffix
                callback(value)
                if flag then
                    AxiomX.Flags[flag] = value
                end
            end

            AxiomX:Connect(SliderKnob.MouseButton1Down, function(input)
                dragging = true
                UserInputService.InputChanged:Connect(function(inputChanged)
                    if dragging and inputChanged.UserInputType == Enum.UserInputType.MouseMovement then
                        UpdateSlider(inputChanged)
                    end
                end)
            end)

            AxiomX:Connect(UserInputService.InputEnded, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = false
                end
            end)

            AxiomX:Connect(SliderBar.InputBegan, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    UpdateSlider(input)
                end
            end)

            if flag and AxiomX.Flags[flag] then
                local initValue = AxiomX.Flags[flag]
                local percent = (initValue - min) / (max - min)
                SliderFill.Size = UDim2.new(percent, 0, 1, 0)
                SliderKnob.Position = UDim2.new(0, 15 + (percent * (SliderBar.AbsoluteSize.X - 12)), 0, 31)
                ValueLabel.Text = tostring(initValue) .. suffix
                value = initValue
            end

            local SliderObj = {}
            function SliderObj:Set(newValue: number)
                newValue = math.clamp(newValue, min, max)
                local percent = (newValue - min) / (max - min)
                SliderFill.Size = UDim2.new(percent, 0, 1, 0)
                SliderKnob.Position = UDim2.new(0, 15 + (percent * (SliderBar.AbsoluteSize.X - 12)), 0, 31)
                ValueLabel.Text = tostring(newValue) .. suffix
                value = newValue
                callback(newValue)
                if flag then
                    AxiomX.Flags[flag] = newValue
                end
            end
            function SliderObj:Get(): number
                return value
            end
            return SliderObj
        end

        function Tab:AddDropdown(config: {Name: string, Options: {string}, Default: string?, Callback: ((string | {string}) -> ())?, Flag: string?, MultiSelect: boolean?}): table
            config = config or {}
            local dropdownName = config.Name or "Seleção"
            local options = config.Options or {}
            local default = config.Default or ""
            local callback = config.Callback or function() end
            local flag = config.Flag
            local multi = config.MultiSelect or false

            local DropdownButton = Create("ImageButton", TabContent, {
                Size = UDim2.new(1, 0, 0, 35),
                BackgroundColor3 = currentTheme.Surface,
                AutoButtonColor = false,
                BorderSizePixel = 0,
                LayoutOrder = ContentLayout:GetNextOrder()
            })
            self:AddCorner(DropdownButton, 6)

            local Label = Create("TextLabel", DropdownButton, {
                Size = UDim2.new(1, -60, 1, 0),
                Position = UDim2.new(0, 10, 0, 0),
                BackgroundTransparency = 1,
                Text = dropdownName,
                TextColor3 = currentTheme.Text,
                TextSize = 13,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left
            })

            local SelectedLabel = Create("TextLabel", DropdownButton, {
                Size = UDim2.new(0, 100, 1, 0),
                Position = UDim2.new(1, -110, 0, 0),
                BackgroundTransparency = 1,
                Text = default or (multi and "Nenhum selecionado" or "Selecionar..."),
                TextColor3 = currentTheme.TextMuted,
                TextSize = 12,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Right
            })

            local Arrow = Create("ImageLabel", DropdownButton, {
                Size = UDim2.new(0, 16, 0, 16),
                Position = UDim2.new(1, -25, 0.5, -8),
                BackgroundTransparency = 1,
                Image = self:GetIcon("arrow_down"), -- Ícone de seta para baixo
                ImageColor3 = currentTheme.TextMuted
            })

            local DropdownList = Create("ScrollingFrame", ScreenGui, {
                Size = UDim2.new(0, 200, 0, math.min(#options * 25 + 10, 150)), -- Altura dinâmica, máx 150
                Position = UDim2.new(0, 0, 0, 0), -- Posição temporária
                BackgroundColor3 = currentTheme.Surface,
                Visible = false,
                ScrollBarThickness = 4,
                ScrollBarImageColor3 = currentTheme.Primary,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ZIndex = 100,
                ClipsDescendants = true
            })
            self:AddCorner(DropdownList, 6)
            self:AddStroke(DropdownList, currentTheme.Border)

            local ListLayout = Create("UIListLayout", DropdownList, {
                Padding = UDim.new(0, 2),
                SortOrder = Enum.SortOrder.LayoutOrder
            })

            local selectedValue: string | {string} = multi and {} or default

            local function UpdateSelectedLabel()
                if multi then
                    if #selectedValue > 0 then
                        SelectedLabel.Text = table.concat(selectedValue, ", ")
                    else
                        SelectedLabel.Text = "Nenhum selecionado"
                    end
                else
                    SelectedLabel.Text = selectedValue == "" and "Selecionar..." or selectedValue
                end
            end
            UpdateSelectedLabel()

            local function UpdatePosition()
                local pos = DropdownButton.AbsolutePosition
                local size = DropdownButton.AbsoluteSize
                DropdownList.Position = UDim2.fromOffset(pos.X, pos.Y + size.Y + 5)
            end

            local function CreateOption(opt: string): ImageButton
                local OptionButton = Create("ImageButton", DropdownList, {
                    Size = UDim2.new(1, 0, 0, 25),
                    BackgroundColor3 = currentTheme.Background,
                    BackgroundTransparency = 0.5,
                    AutoButtonColor = false,
                    BorderSizePixel = 0,
                    LayoutOrder = ListLayout:GetNextOrder()
                })

                local OptLabel = Create("TextLabel", OptionButton, {
                    Size = UDim2.new(1, -30, 1, 0),
                    Position = UDim2.new(0, 10, 0, 0),
                    BackgroundTransparency = 1,
                    Text = opt,
                    TextColor3 = currentTheme.Text,
                    TextSize = 13,
                    Font = Enum.Font.Gotham,
                    TextXAlignment = Enum.TextXAlignment.Left
                })

                local CheckIcon: ImageLabel?
                if multi then
                    CheckIcon = Create("ImageLabel", OptionButton, {
                        Size = UDim2.new(0, 16, 0, 16),
                        Position = UDim2.new(1, -25, 0.5, -8),
                        BackgroundTransparency = 1,
                        Image = self:GetIcon("check"),
                        ImageColor3 = currentTheme.Success,
                        Visible = table.find(selectedValue, opt) ~= nil
                    })
                end

                AxiomX:Connect(OptionButton.MouseEnter, function()
                    CreateTween(OptionButton, "BackgroundColor3", currentTheme.Surface, 0.1)
                end)
                AxiomX:Connect(OptionButton.MouseLeave, function()
                    CreateTween(OptionButton, "BackgroundColor3", currentTheme.Background, 0.1)
                end)
                AxiomX:Connect(OptionButton.MouseButton1Click, function()
                    if multi then
                        local index = table.find(selectedValue, opt)
                        if index then
                            table.remove(selectedValue, index)
                            if CheckIcon then CheckIcon.Visible = false end
                        else
                            table.insert(selectedValue, opt)
                            if CheckIcon then CheckIcon.Visible = true end
                        end
                    else
                        selectedValue = opt
                        DropdownList.Visible = false
                    end
                    UpdateSelectedLabel()
                    callback(selectedValue)
                    if flag then
                        AxiomX.Flags[flag] = selectedValue
                    end
                end)
                return OptionButton
            end

            for _, opt in ipairs(options) do
                CreateOption(opt)
            end

            AxiomX:Connect(DropdownButton.MouseButton1Click, function()
                DropdownList.Visible = not DropdownList.Visible
                if DropdownList.Visible then
                    UpdatePosition()
                end
            end)

            -- Fechar dropdown ao clicar fora
            AxiomX:Connect(UserInputService.InputBegan, function(input, gameProcessedEvent)
                if not gameProcessedEvent and DropdownList.Visible and
                   not input.Target:IsDescendantOf(DropdownList) and
                   not input.Target:IsDescendantOf(DropdownButton) then
                    DropdownList.Visible = false
                end
            end)

            if flag and AxiomX.Flags[flag] then
                selectedValue = AxiomX.Flags[flag]
                UpdateSelectedLabel()
            end

            local DropdownObj = {}
            function DropdownObj:Set(newValue: string | {string})
                selectedValue = newValue
                UpdateSelectedLabel()
                callback(newValue)
                if flag then
                    AxiomX.Flags[flag] = newValue
                end
            end
            function DropdownObj:Get(): string | {string}
                return selectedValue
            end
            return DropdownObj
        end

        function Tab:AddTextBox(config: {Name: string, Default: string?, Placeholder: string?, Callback: ((string) -> ())?, Flag: string?, Numeric: boolean?}): table
            config = config or {}
            local textBoxName = config.Name or "Campo de Texto"
            local defaultValue = config.Default or ""
            local placeholder = config.Placeholder or "Digite aqui..."
            local callback = config.Callback or function() end
            local flag = config.Flag
            local numeric = config.Numeric or false

            local TextBoxFrame = Create("Frame", TabContent, {
                Size = UDim2.new(1, 0, 0, 60),
                BackgroundColor3 = currentTheme.Surface,
                BorderSizePixel = 0,
                LayoutOrder = ContentLayout:GetNextOrder()
            })
            self:AddCorner(TextBoxFrame, 6)

            local Label = Create("TextLabel", TextBoxFrame, {
                Size = UDim2.new(1, -20, 0, 20),
                Position = UDim2.new(0, 10, 0, 5),
                BackgroundTransparency = 1,
                Text = textBoxName,
                TextColor3 = currentTheme.Text,
                TextSize = 13,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left
            })

            local InputBox = Create("TextBox", TextBoxFrame, {
                Size = UDim2.new(1, -20, 0, 25),
                Position = UDim2.new(0, 10, 0, 30),
                BackgroundColor3 = currentTheme.Background,
                BackgroundTransparency = 0.5,
                BorderSizePixel = 0,
                Text = defaultValue,
                PlaceholderText = placeholder,
                PlaceholderColor3 = currentTheme.TextMuted,
                TextColor3 = currentTheme.Text,
                TextSize = 14,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = false
            })
            self:AddCorner(InputBox, 4)
            self:AddStroke(InputBox, currentTheme.Border)

            if numeric then
                AxiomX:Connect(InputBox.Changed, function(property)
                    if property == "Text" then
                        InputBox.Text = InputBox.Text:gsub("[^0-9%.]", "") -- Permite apenas números e ponto
                    end
                end)
            end

            AxiomX:Connect(InputBox.FocusLost, function(enterPressed)
                local value = InputBox.Text
                if numeric then
                    value = tonumber(value) or defaultValue
                    InputBox.Text = tostring(value)
                end
                callback(value)
                if flag then
                    AxiomX.Flags[flag] = value
                end
            end)

            if flag and AxiomX.Flags[flag] then
                InputBox.Text = tostring(AxiomX.Flags[flag])
            end

            local TextBoxObj = {}
            function TextBoxObj:Set(newValue: string | number)
                InputBox.Text = tostring(newValue)
                callback(newValue)
                if flag then
                    AxiomX.Flags[flag] = newValue
                end
            end
            function TextBoxObj:Get(): string | number
                return numeric and (tonumber(InputBox.Text) or defaultValue) or InputBox.Text
            end
            return TextBoxObj
        end

        return Tab
    end

    -- ============================================================================
    -- SISTEMA DE BUSCA (NOVO)
    -- ============================================================================

    function Window:AddSearchBar(config: {Placeholder: string?, Callback: ((string) -> ())?}): table
        config = config or {}
        local placeholder = config.Placeholder or "Buscar..."
        local callback = config.Callback or function() end

        local SearchFrame = Create("Frame", ContentContainer, {
            Size = UDim2.new(1, 0, 0, 35),
            BackgroundTransparency = 1,
            LayoutOrder = -1 -- Garante que a barra de busca fique no topo
        })

        local SearchBox = Create("TextBox", SearchFrame, {
            Size = UDim2.new(1, -40, 1, 0),
            Position = UDim2.new(0, 0, 0, 0),
            BackgroundColor3 = GetTheme().Surface,
            BackgroundTransparency = 0.5,
            BorderSizePixel = 0,
            PlaceholderText = placeholder,
            PlaceholderColor3 = GetTheme().TextMuted,
            TextColor3 = GetTheme().Text,
            TextSize = 14,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false
        })
        self:AddCorner(SearchBox, 6)
        self:AddStroke(SearchBox, GetTheme().Border)

        local SearchIcon = Create("ImageLabel", SearchFrame, {
            Size = UDim2.new(0, 20, 0, 20),
            Position = UDim2.new(1, -30, 0.5, -10),
            BackgroundTransparency = 1,
            Image = AxiomX:GetIcon("search"),
            ImageColor3 = GetTheme().TextMuted
        })

        AxiomX:Connect(SearchBox.Changed, function(property)
            if property == "Text" then
                callback(SearchBox.Text)
            end
        end)

        local SearchObj = {}
        function SearchObj:GetText(): string
            return SearchBox.Text
        end
        function SearchObj:SetText(text: string)
            SearchBox.Text = text
        end
        return SearchObj
    end

    -- ============================================================================
    -- SISTEMA DE BUSCA (NOVO)
    -- ============================================================================

    function Window:AddSearchBar(config: {Placeholder: string?, Callback: ((string) -> ())?}): table
        config = config or {}
        local placeholder = config.Placeholder or "Buscar..."
        local callback = config.Callback or function() end

        local SearchFrame = Create("Frame", ContentContainer, {
            Size = UDim2.new(1, 0, 0, 35),
            BackgroundTransparency = 1,
            LayoutOrder = -1 -- Garante que a barra de busca fique no topo
        })

        local SearchBox = Create("TextBox", SearchFrame, {
            Size = UDim2.new(1, -40, 1, 0),
            Position = UDim2.new(0, 0, 0, 0),
            BackgroundColor3 = GetTheme().Surface,
            BackgroundTransparency = 0.5,
            BorderSizePixel = 0,
            PlaceholderText = placeholder,
            PlaceholderColor3 = GetTheme().TextMuted,
            TextColor3 = GetTheme().Text,
            TextSize = 14,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false
        })
        self:AddCorner(SearchBox, 6)
        self:AddStroke(SearchBox, GetTheme().Border)

        local SearchIcon = Create("ImageLabel", SearchFrame, {
            Size = UDim2.new(0, 20, 0, 20),
            Position = UDim2.new(1, -30, 0.5, -10),
            BackgroundTransparency = 1,
            Image = AxiomX:GetIcon("search"),
            ImageColor3 = GetTheme().TextMuted
        })

        AxiomX:Connect(SearchBox.Changed, function(property)
            if property == "Text" then
                callback(SearchBox.Text)
            end
        end)

        local SearchObj = {}
        function SearchObj:GetText(): string
            return SearchBox.Text
        end
        function SearchObj:SetText(text: string)
            SearchBox.Text = text
        end
        return SearchObj
    end

    table.insert(AxiomX.Windows, Window)
    return Window
end

-- ============================================================================
-- DIÁLOGOS (NOVO)
-- ============================================================================

function AxiomX:Dialog(config: {Title: string, Message: string, Buttons: {{Text: string, Callback: (() -> ())?, Style: "Primary" | "Success" | "Error" | "Warning"?}}})
    local dialogFrame = Create("Frame", ScreenGui, {
        Size = UDim2.new(0, 350, 0, 150), -- Tamanho padrão para diálogo
        Position = UDim2.new(0.5, -175, 0.5, -75),
        BackgroundColor3 = GetTheme().Background,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        ZIndex = 9999,
        Visible = false
    })
    self:AddCorner(dialogFrame, 10)
    self:AddStroke(dialogFrame, GetTheme().Border)

    local titleLabel = Create("TextLabel", dialogFrame, {
        Size = UDim2.new(1, -40, 0, 25),
        Position = UDim2.new(0, 20, 0, 15),
        BackgroundTransparency = 1,
        Text = config.Title,
        TextColor3 = GetTheme().Text,
        TextSize = 18,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    local messageLabel = Create("TextLabel", dialogFrame, {
        Size = UDim2.new(1, -40, 0, 60),
        Position = UDim2.new(0, 20, 0, 45),
        BackgroundTransparency = 1,
        Text = config.Message,
        TextColor3 = GetTheme().TextMuted,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left
    })

    local buttonContainer = Create("Frame", dialogFrame, {
        Size = UDim2.new(1, -40, 0, 35),
        Position = UDim2.new(0, 20, 1, -50),
        BackgroundTransparency = 1,
        BorderSizePixel = 0
    })
    local buttonLayout = Create("UIListLayout", buttonContainer, {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 10)
    })

    for _, btnConfig in ipairs(config.Buttons) do
        local btn = Create("TextButton", buttonContainer, {
            Size = UDim2.new(0, 80, 1, 0),
            BackgroundColor3 = GetTheme().Surface,
            BackgroundTransparency = 0.1,
            BorderSizePixel = 0,
            Text = btnConfig.Text,
            TextColor3 = GetTheme().Text,
            TextSize = 14,
            Font = Enum.Font.GothamBold
        })
        self:AddCorner(btn, 6)

        local baseColor = GetTheme().Surface
        local hoverColor = GetTheme().Primary
        local textColor = GetTheme().Text

        if btnConfig.Style == "Success" then
            hoverColor = GetTheme().Success
        elseif btnConfig.Style == "Error" then
            hoverColor = GetTheme().Error
        elseif btnConfig.Style == "Warning" then
            hoverColor = GetTheme().Warning
        end

        AxiomX:Connect(btn.MouseEnter, function()
            CreateTween(btn, "BackgroundColor3", hoverColor, 0.1)
            CreateTween(btn, "TextColor3", Color3.fromRGB(255, 255, 255), 0.1)
        end)
        AxiomX:Connect(btn.MouseLeave, function()
            CreateTween(btn, "BackgroundColor3", baseColor, 0.1)
            CreateTween(btn, "TextColor3", textColor, 0.1)
        end)
        AxiomX:Connect(btn.MouseButton1Click, function()
            if btnConfig.Callback then
                btnConfig.Callback()
            end
            dialogFrame:Destroy()
        end)
    end

    dialogFrame.Visible = true
    CreateTween(dialogFrame, "BackgroundTransparency", 0, 0.3) -- Animação de fade-in
end

-- ============================================================================
-- EXEMPLO DE USO (para demonstração)
-- ============================================================================

-- Aguarda o carregamento completo da UI para evitar erros
Player.PlayerGui.ChildAdded:Wait()

local myWindow = AxiomX:CreateWindow({
    Title = "AxiomX Demo",
    Subtitle = "v2.1",
    Size = Vector2.new(700, 500),
    Theme = "Dark"
})

local searchTab = myWindow:CreateTab({
    Name = "Buscar",
    Icon = "search"
})

local searchBar = searchTab:AddTextBox({
    Name = "Pesquisar Componentes",
    Placeholder = "Digite para filtrar...",
    Callback = function(searchText)
        for _, tab in ipairs(myWindow._allTabs) do
            if tab.Content ~= searchTab.Content then -- Não filtra a própria aba de busca
                for _, child in ipairs(tab.Content:GetChildren()) do
                    if child:IsA("Frame") or child:IsA("ImageButton") or child:IsA("TextButton") then
                        local textComponent = child:FindFirstChildOfClass("TextLabel")
                        if textComponent and textComponent.Text:lower():find(searchText:lower()) then
                            child.Visible = true
                        else
                            child.Visible = false
                        end
                    end
                end
            end
        end
    end
})

local mainTab = myWindow:CreateTab({
    Name = "Principal",
    Icon = "home",
    Default = true
})

mainTab:AddSection({Name = "Controles Básicos"})

local myToggle = mainTab:AddToggle({
    Name = "Ativar Recurso X",
    Default = false,
    Flag = "featureXEnabled",
    Callback = function(state)
        AxiomX:Notify({Title = "Recurso X", Message = "Recurso X " .. (state and "ativado" or "desativado") .. ".", Type = (state and "Success" or "Error")})
    end
})

local mySlider = mainTab:AddSlider({
    Name = "Volume",
    Min = 0,
    Max = 100,
    Default = 75,
    Suffix = " %",
    Flag = "volumeSetting",
    Callback = function(value)
        print("Volume definido para: " .. value)
    end
})

local myDropdown = mainTab:AddDropdown({
    Name = "Qualidade Gráfica",
    Options = {"Baixa", "Média", "Alta", "Ultra"},
    Default = "Alta",
    Flag = "graphicQuality",
    Callback = function(value)
        AxiomX:Notify({Title = "Qualidade Gráfica", Message = "Qualidade definida para: " .. value .. ".", Type = "Info"})
    end
})

local myTextBox = mainTab:AddTextBox({
    Name = "Nome do Jogador",
    Placeholder = "Insira seu nome...",
    Default = Player.Name,
    Flag = "playerName",
    Callback = function(text)
        AxiomX:Notify({Title = "Nome Atualizado", Message = "Nome do jogador: " .. text .. ".", Type = "Info"})
    end
})

local actionButton = mainTab:AddButton({
    Name = "Executar Ação",
    Style = "Primary",
    Callback = function()
        AxiomX:Notify({Title = "Ação Executada", Message = "Ação de demonstração concluída!", Type = "Success"})
    end
})

local settingsTab = myWindow:CreateTab({
    Name = "Configurações",
    Icon = "settings"
})

settingsTab:AddSection({Name = "Aparência"})

settingsTab:AddDropdown({
    Name = "Tema da Interface",
    Options = {"Default", "Dark", "Light"},
    Default = AxiomX.Settings.Theme,
    Callback = function(themeName)
        myWindow:SetTheme(themeName)
    end
})

settingsTab:AddToggle({
    Name = "Animações",
    Default = AxiomX.Settings.Animations,
    Flag = "animationsEnabled",
    Callback = function(state)
        AxiomX.Settings.Animations = state
        AxiomX:Notify({Title = "Animações", Message = "Animações " .. (state and "ativadas" or "desativadas") .. ".", Type = "Info"})
    end
})

settingsTab:AddButton({
    Name = "Mostrar Notificação de Erro",
    Style = "Error",
    Callback = function()
        AxiomX:Notify({Title = "Erro", Message = "Ocorreu um erro inesperado!", Type = "Error"})
    end
})

settingsTab:AddButton({
    Name = "Mostrar Notificação de Aviso",
    Style = "Warning",
    Callback = function()
        AxiomX:Notify({Title = "Aviso", Message = "Esta é uma mensagem de aviso importante.", Type = "Warning"})
    end
})

-- Exemplo de uso do diálogo
settingsTab:AddButton({
    Name = "Abrir Diálogo de Confirmação",
    Style = "Primary",
    Callback = function()
        AxiomX:Dialog({
            Title = "Confirmação Necessária",
            Message = "Você tem certeza que deseja prosseguir com esta ação irreversível?",
            Buttons = {
                {Text = "Confirmar", Callback = function() AxiomX:Notify({Title = "Ação Confirmada", Message = "Você confirmou a ação!", Type = "Success"}) end, Style = "Success"},
                {Text = "Cancelar", Style = "Error"}
            }
        })
    end
})

-- ============================================================================
-- FUNÇÕES DE LIMPEZA (PARA QUANDO A INTERFACE FOR DESTRUÍDA)
-- ============================================================================

ScreenGui.AncestryChanged:Connect(function()
    if not ScreenGui.Parent then
        AxiomX:DisconnectAll()
        for _, win in ipairs(AxiomX.Windows) do
            win:Destroy() -- Garante que todas as janelas e suas conexões sejam limpas
        end
        AxiomX.Windows = {}
        AxiomX.Tabs = {}
        AxiomX.Notifications = {}
        print("AxiomX Library: Limpeza completa realizada.")
    end
end)

print("AxiomX Library v2.1 carregada com sucesso!")

