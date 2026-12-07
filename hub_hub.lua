--// Hub Hub | ESP + Aimbot
--// Painel transparente, bolinha e painel arrastáveis

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--// Limpa execução anterior
local env = (getgenv and getgenv()) or _G
if env.HubHubCleanup then pcall(env.HubHubCleanup) end

local parentGui = (gethui and gethui()) or CoreGui
local connections = {}
local running = true

local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(connections, c)
    return c
end

--// ================= CONFIGURAÇÕES =================
local S = {
    -- ESP
    ESP = false, Linha = false, Esqueleto = false, Caixa = false, Vida = false,
    EspCor = Color3.fromRGB(255, 255, 255),
    -- Aimbot
    Aimbot = false, MostrarFov = true, FovTam = 150,
    FovCor = Color3.fromRGB(255, 255, 255),
    Forca = 35, Parte = "Cabeça", Time = true, Parede = true,
}

local SWATCHES = {
    Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 70, 70),
    Color3.fromRGB(255, 150, 50), Color3.fromRGB(255, 230, 60),
    Color3.fromRGB(70, 220, 100), Color3.fromRGB(60, 220, 230),
    Color3.fromRGB(70, 130, 255), Color3.fromRGB(160, 90, 255),
    Color3.fromRGB(255, 100, 200),
}

--// ================= HELPERS DE UI =================
local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function corner(o, r)
    return new("UICorner", {CornerRadius = UDim.new(0, r)}, o)
end

local function stroke(o, color, thick, transp)
    return new("UIStroke", {Color = color, Thickness = thick or 1, Transparency = transp or 0.5}, o)
end

local ACCENT = Color3.fromRGB(125, 110, 255)
local ACCENT2 = Color3.fromRGB(70, 160, 255)

local gui = new("ScreenGui", {
    Name = "HubHub", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999,
}, parentGui)

local function makeDraggable(handle, target, onTap)
    local dragging, moved, startPos, basePos = false, false, nil, nil
    connect(handle.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging, moved = true, false
            startPos, basePos = input.Position, target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if not moved and onTap then onTap() end
                end
            end)
        end
    end)
    connect(UIS.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - startPos
            if d.Magnitude > 6 then moved = true end
            if moved then
                target.Position = UDim2.new(basePos.X.Scale, basePos.X.Offset + d.X,
                    basePos.Y.Scale, basePos.Y.Offset + d.Y)
            end
        end
    end)
end

--// ================= JANELA =================
local vs = Camera.ViewportSize
local W = math.min(540, vs.X - 30)
local H = math.min(310, vs.Y - 30)

local panel = new("Frame", {
    Name = "Painel", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H),
    BackgroundColor3 = Color3.fromRGB(12, 12, 20), BackgroundTransparency = 0.3,
    BorderSizePixel = 0,
}, gui)
corner(panel, 16)
local panelStroke = stroke(panel, Color3.new(1, 1, 1), 1.5, 0.3)
new("UIGradient", {
    Color = ColorSequence.new(ACCENT, ACCENT2), Rotation = 45,
}, panelStroke)
new("UIGradient", {
    Color = ColorSequence.new(Color3.fromRGB(30, 25, 55), Color3.fromRGB(10, 12, 22)),
    Rotation = 90,
}, panel)

--// Sidebar
local SIDE = 140
local sidebar = new("Frame", {
    Size = UDim2.new(0, SIDE, 1, 0), BackgroundColor3 = Color3.fromRGB(8, 8, 14),
    BackgroundTransparency = 0.55, BorderSizePixel = 0,
}, panel)
corner(sidebar, 16)

local logo = new("TextLabel", {
    Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(12, 12),
    BackgroundColor3 = ACCENT, Text = "H", TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBlack, TextSize = 20,
}, sidebar)
corner(logo, 10)
new("UIGradient", {Color = ColorSequence.new(ACCENT, ACCENT2), Rotation = 45}, logo)

new("TextLabel", {
    Size = UDim2.new(1, -56, 0, 18), Position = UDim2.fromOffset(52, 12),
    BackgroundTransparency = 1, Text = "Hub Hub", TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
}, sidebar)
new("TextLabel", {
    Size = UDim2.new(1, -56, 0, 14), Position = UDim2.fromOffset(52, 30),
    BackgroundTransparency = 1, Text = "v1.0 • " .. LP.DisplayName,
    TextColor3 = Color3.fromRGB(170, 170, 190), Font = Enum.Font.Gotham, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
}, sidebar)

local tabList = new("Frame", {
    Size = UDim2.new(1, -16, 1, -70), Position = UDim2.fromOffset(8, 62),
    BackgroundTransparency = 1,
}, sidebar)
new("UIListLayout", {Padding = UDim.new(0, 6)}, tabList)

--// Conteúdo
local content = new("Frame", {
    Size = UDim2.new(1, -SIDE, 1, 0), Position = UDim2.fromOffset(SIDE, 0),
    BackgroundTransparency = 1,
}, panel)

local header = new("Frame", {
    Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1,
}, content)

local pageTitle = new("TextLabel", {
    Size = UDim2.new(1, -100, 1, 0), Position = UDim2.fromOffset(16, 0),
    BackgroundTransparency = 1, Text = "ESP", TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local function headerBtn(text, xOff)
    local b = new("TextButton", {
        Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, xOff, 0.5, -14),
        BackgroundColor3 = Color3.fromRGB(40, 40, 60), BackgroundTransparency = 0.45,
        Text = text, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold,
        TextSize = 15, AutoButtonColor = false,
    }, header)
    corner(b, 8)
    return b
end
local minBtn = headerBtn("–", -72)
local closeBtn = headerBtn("×", -38)

-- arrastar pelo cabeçalho e pela sidebar
makeDraggable(header, panel)
makeDraggable(sidebar, panel)

--// Páginas e abas
local pages, tabBtns = {}, {}

local function newPage(name)
    local p = new("ScrollingFrame", {
        Size = UDim2.new(1, -20, 1, -52), Position = UDim2.fromOffset(10, 44),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = ACCENT, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
    }, content)
    new("UIListLayout", {Padding = UDim.new(0, 6)}, p)
    new("UIPadding", {PaddingBottom = UDim.new(0, 6)}, p)
    pages[name] = p
    return p
end

local function selectTab(name)
    for n, p in pairs(pages) do
        local on = (n == name)
        p.Visible = on
        TweenService:Create(tabBtns[n], TweenInfo.new(0.15), {
            BackgroundTransparency = on and 0.35 or 0.85,
            BackgroundColor3 = on and ACCENT or Color3.new(1, 1, 1),
        }):Play()
    end
    pageTitle.Text = name
end

local function newTab(name, icon)
    local b = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.85, Text = "", AutoButtonColor = false,
    }, tabList)
    corner(b, 10)
    new("TextLabel", {
        Size = UDim2.fromOffset(24, 36), Position = UDim2.fromOffset(8, 0),
        BackgroundTransparency = 1, Text = icon, TextSize = 15, Font = Enum.Font.GothamBold,
        TextColor3 = Color3.new(1, 1, 1),
    }, b)
    new("TextLabel", {
        Size = UDim2.new(1, -40, 1, 0), Position = UDim2.fromOffset(36, 0),
        BackgroundTransparency = 1, Text = name, TextSize = 14, Font = Enum.Font.GothamMedium,
        TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left,
    }, b)
    tabBtns[name] = b
    connect(b.MouseButton1Click, function() selectTab(name) end)
end

--// ================= COMPONENTES =================
local function card(page, title, desc)
    local f = new("Frame", {
        Size = UDim2.new(1, -6, 0, 54), BackgroundColor3 = Color3.fromRGB(30, 30, 46),
        BackgroundTransparency = 0.45, BorderSizePixel = 0,
    }, page)
    corner(f, 10)
    stroke(f, Color3.new(1, 1, 1), 1, 0.88)
    new("TextLabel", {
        Size = UDim2.new(0.5, -12, 0, 18), Position = UDim2.fromOffset(12, 9),
        BackgroundTransparency = 1, Text = title, TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
    }, f)
    new("TextLabel", {
        Size = UDim2.new(0.5, -12, 0, 16), Position = UDim2.fromOffset(12, 28),
        BackgroundTransparency = 1, Text = desc or "", TextColor3 = Color3.fromRGB(165, 165, 185),
        Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, f)
    return f
end

local function addToggle(page, title, desc, key)
    local f = card(page, title, desc)
    local sw = new("TextButton", {
        Size = UDim2.fromOffset(42, 22), Position = UDim2.new(1, -54, 0.5, -11),
        Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(70, 70, 90),
    }, f)
    corner(sw, 11)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(2, 2),
        BackgroundColor3 = Color3.new(1, 1, 1),
    }, sw)
    corner(knob, 9)
    local function refresh()
        local on = S[key]
        TweenService:Create(sw, TweenInfo.new(0.15), {
            BackgroundColor3 = on and ACCENT or Color3.fromRGB(70, 70, 90)}):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = on and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)}):Play()
    end
    refresh()
    connect(sw.MouseButton1Click, function()
        S[key] = not S[key]
        refresh()
    end)
end

local function addSlider(page, title, desc, key, min, max, step)
    local f = card(page, title, desc)
    local holder = new("Frame", {
        Size = UDim2.fromOffset(190, 24), Position = UDim2.new(1, -202, 0.5, -12),
        BackgroundTransparency = 1,
    }, f)
    local val = new("TextLabel", {
        Size = UDim2.fromOffset(40, 24), BackgroundTransparency = 1,
        TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamMedium, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, holder)
    local bar = new("Frame", {
        Size = UDim2.fromOffset(140, 5), Position = UDim2.fromOffset(46, 9),
        BackgroundColor3 = Color3.fromRGB(70, 70, 95), BorderSizePixel = 0,
    }, holder)
    corner(bar, 3)
    local fill = new("Frame", {BackgroundColor3 = ACCENT, BorderSizePixel = 0,
        Size = UDim2.fromScale(0, 1)}, bar)
    corner(fill, 3)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = Color3.new(1, 1, 1),
    }, bar)
    corner(knob, 7)
    local hit = new("TextButton", {
        Size = UDim2.new(1, 16, 0, 24), Position = UDim2.fromOffset(-8, -9),
        BackgroundTransparency = 1, Text = "",
    }, bar)

    local function set(v)
        v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
        S[key] = v
        local a = (v - min) / (max - min)
        fill.Size = UDim2.fromScale(a, 1)
        knob.Position = UDim2.fromScale(a, 0.5)
        val.Text = (step < 1) and string.format("%.2f", v) or tostring(math.floor(v))
    end
    set(S[key])

    local sliding = false
    local function fromInput(input)
        local a = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        set(min + (max - min) * a)
    end
    connect(hit.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            page.ScrollingEnabled = false
            fromInput(input)
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    sliding = false
                    page.ScrollingEnabled = true
                end
            end)
        end
    end)
    connect(UIS.InputChanged, function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            fromInput(input)
        end
    end)
end

local function addColors(page, title, desc, key)
    local f = card(page, title, desc)
    local row = new("Frame", {
        Size = UDim2.fromOffset(9 * 20, 18), Position = UDim2.new(1, -9 * 20 - 10, 0.5, -9),
        BackgroundTransparency = 1,
    }, f)
    new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 2)}, row)
    local strokes = {}
    for i, c in ipairs(SWATCHES) do
        local b = new("TextButton", {
            Size = UDim2.fromOffset(18, 18), BackgroundColor3 = c, Text = "",
            AutoButtonColor = false,
        }, row)
        corner(b, 9)
        strokes[i] = stroke(b, Color3.new(1, 1, 1), 2, 1)
        connect(b.MouseButton1Click, function()
            S[key] = c
            for j, s in ipairs(strokes) do s.Transparency = (j == i) and 0 or 1 end
        end)
        if S[key] == c then strokes[i].Transparency = 0 end
    end
end

local function addCycle(page, title, desc, key, options)
    local f = card(page, title, desc)
    local b = new("TextButton", {
        Size = UDim2.fromOffset(110, 26), Position = UDim2.new(1, -122, 0.5, -13),
        BackgroundColor3 = Color3.fromRGB(50, 50, 75), BackgroundTransparency = 0.3,
        Text = S[key] .. "  ⇅", TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamMedium, TextSize = 12, AutoButtonColor = false,
    }, f)
    corner(b, 8)
    stroke(b, Color3.new(1, 1, 1), 1, 0.8)
    connect(b.MouseButton1Click, function()
        local idx = table.find(options, S[key]) or 1
        S[key] = options[idx % #options + 1]
        b.Text = S[key] .. "  ⇅"
    end)
end

--// ================= MONTA AS ABAS =================
newTab("ESP", "👁")
newTab("Aimbot", "🎯")

local espPage = newPage("ESP")
addToggle(espPage, "ESP", "Liga ou desliga todo o ESP", "ESP")
addToggle(espPage, "Linha", "Linha da tela até o jogador", "Linha")
addToggle(espPage, "Esqueleto", "Mostra os ossos do jogador", "Esqueleto")
addToggle(espPage, "Caixa", "Caixa em volta do jogador", "Caixa")
addToggle(espPage, "Vida", "Barra e número de vida", "Vida")
addColors(espPage, "Cor do ESP", "Cor das linhas e caixas", "EspCor")

local aimPage = newPage("Aimbot")
addToggle(aimPage, "Aimbot", "Puxa a mira para o alvo no FOV", "Aimbot")
addToggle(aimPage, "Mostrar FOV", "Desligue para deixar invisível", "MostrarFov")
addSlider(aimPage, "Tamanho do FOV", "Raio do círculo em pixels", "FovTam", 30, 450, 1)
addColors(aimPage, "Cor do FOV", "Cor do círculo", "FovCor")
addSlider(aimPage, "Força da puxada", "Quanto a mira gruda (100 = trava)", "Forca", 1, 100, 1)
addCycle(aimPage, "Parte do alvo", "Onde a mira vai puxar", "Parte", {"Cabeça", "Corpo"})
addToggle(aimPage, "Checar time", "Ignora jogadores do seu time", "Time")
addToggle(aimPage, "Checar parede", "Só mira em quem está visível", "Parede")

selectTab("ESP")

--// Círculo do FOV (GUI)
local fovCircle = new("Frame", {
    Name = "FOV", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    BackgroundTransparency = 1, Visible = false, Active = false,
}, gui)
corner(fovCircle, 9999)
local fovStroke = stroke(fovCircle, Color3.new(1, 1, 1), 2, 0.15)

--// Bolinha arrastável
local ball = new("TextButton", {
    Name = "Bolinha", Size = UDim2.fromOffset(48, 48), Position = UDim2.new(0, 18, 0.5, -24),
    BackgroundColor3 = ACCENT, BackgroundTransparency = 0.2, Text = "H",
    TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBlack, TextSize = 22,
    AutoButtonColor = false,
}, gui)
corner(ball, 24)
local ballStroke = stroke(ball, Color3.new(1, 1, 1), 2, 0.2)
new("UIGradient", {Color = ColorSequence.new(ACCENT, ACCENT2), Rotation = 45}, ball)

local function togglePanel()
    panel.Visible = not panel.Visible
end
makeDraggable(ball, ball, togglePanel)
connect(minBtn.MouseButton1Click, function() panel.Visible = false end)

--// ================= ESP =================
local R15 = {
    {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
}
local R6 = {
    {"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"},
    {"Torso", "Left Leg"}, {"Torso", "Right Leg"},
}

local Objects = {}

local function draw(class, props)
    local d = Drawing.new(class)
    for k, v in pairs(props) do d[k] = v end
    d.Visible = false
    return d
end

local function createESP(plr)
    if plr == LP or Objects[plr] then return end
    local o = {
        Box = draw("Square", {Thickness = 1.5, Filled = false}),
        Line = draw("Line", {Thickness = 1.2}),
        HealthBack = draw("Square", {Filled = true, Color = Color3.new(0, 0, 0), Transparency = 0.5}),
        HealthBar = draw("Square", {Filled = true}),
        HealthText = draw("Text", {Size = 12, Center = true, Outline = true, Color = Color3.new(1, 1, 1)}),
        Bones = {},
    }
    for i = 1, 14 do o.Bones[i] = draw("Line", {Thickness = 1.2}) end
    Objects[plr] = o
end

local function hideESP(o)
    o.Box.Visible, o.Line.Visible = false, false
    o.HealthBack.Visible, o.HealthBar.Visible, o.HealthText.Visible = false, false, false
    for _, b in ipairs(o.Bones) do b.Visible = false end
end

local function removeESP(plr)
    local o = Objects[plr]
    if not o then return end
    pcall(function()
        o.Box:Remove(); o.Line:Remove()
        o.HealthBack:Remove(); o.HealthBar:Remove(); o.HealthText:Remove()
        for _, b in ipairs(o.Bones) do b:Remove() end
    end)
    Objects[plr] = nil
end

for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
connect(Players.PlayerAdded, createESP)
connect(Players.PlayerRemoving, removeESP)

local function toScreen(part)
    local v, on = Camera:WorldToViewportPoint(part.Position)
    return Vector2.new(v.X, v.Y), on
end

connect(RunService.RenderStepped, function()
    if not running then return end
    Camera = workspace.CurrentCamera
    local size = Camera.ViewportSize

    for plr, o in pairs(Objects) do
        local char = plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local head = char and char:FindFirstChild("Head")

        if not (S.ESP and hum and root and head and hum.Health > 0) then
            hideESP(o)
        else
            local _, onScreen = toScreen(root)
            if not onScreen then
                hideESP(o)
            else
                local top = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.7, 0))
                local bottom = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3.2, 0))
                local height = math.abs(bottom.Y - top.Y)
                local width = height / 1.8
                local cx = (top.X + bottom.X) / 2
                local x, y = cx - width / 2, top.Y

                o.Box.Visible = S.Caixa
                if S.Caixa then
                    o.Box.Size = Vector2.new(width, height)
                    o.Box.Position = Vector2.new(x, y)
                    o.Box.Color = S.EspCor
                end

                o.Line.Visible = S.Linha
                if S.Linha then
                    o.Line.From = Vector2.new(size.X / 2, size.Y)
                    o.Line.To = Vector2.new(cx, bottom.Y)
                    o.Line.Color = S.EspCor
                end

                local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                o.HealthBack.Visible, o.HealthBar.Visible, o.HealthText.Visible =
                    S.Vida, S.Vida, S.Vida
                if S.Vida then
                    o.HealthBack.Size = Vector2.new(4, height)
                    o.HealthBack.Position = Vector2.new(x - 7, y)
                    o.HealthBar.Size = Vector2.new(2, height * pct)
                    o.HealthBar.Position = Vector2.new(x - 6, y + height * (1 - pct))
                    o.HealthBar.Color = Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 0), pct)
                    o.HealthText.Text = math.floor(hum.Health) .. " HP"
                    o.HealthText.Position = Vector2.new(cx, bottom.Y + 2)
                end

                local map = (hum.RigType == Enum.HumanoidRigType.R15) and R15 or R6
                for i, bone in ipairs(o.Bones) do
                    local pair = map[i]
                    local shown = false
                    if S.Esqueleto and pair then
                        local a, b = char:FindFirstChild(pair[1]), char:FindFirstChild(pair[2])
                        if a and b then
                            local pa, ona = toScreen(a)
                            local pb, onb = toScreen(b)
                            if ona and onb then
                                bone.From, bone.To, bone.Color = pa, pb, S.EspCor
                                shown = true
                            end
                        end
                    end
                    bone.Visible = shown
                end
            end
        end
    end
end)

--// ================= AIMBOT =================
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function isVisible(part, char)
    rayParams.FilterDescendantsInstances = {LP.Character, char}
    local origin = Camera.CFrame.Position
    return workspace:Raycast(origin, part.Position - origin, rayParams) == nil
end

local function getTarget()
    local center = Camera.ViewportSize / 2
    local best, bestDist = nil, S.FovTam
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local part = char and ((S.Parte == "Cabeça") and char:FindFirstChild("Head")
                or char:FindFirstChild("HumanoidRootPart"))
            if hum and part and hum.Health > 0 then
                local sameTeam = S.Time and plr.Team ~= nil and plr.Team == LP.Team
                if not sameTeam then
                    local sp, on = Camera:WorldToViewportPoint(part.Position)
                    if on then
                        local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if d < bestDist and (not S.Parede or isVisible(part, char)) then
                            best, bestDist = part, d
                        end
                    end
                end
            end
        end
    end
    return best
end

local BIND = "HubHubAimbot"
RunService:BindToRenderStep(BIND, Enum.RenderPriority.Camera.Value + 1, function()
    if not running then return end
    Camera = workspace.CurrentCamera

    -- círculo do FOV (invisível quando MostrarFov desligado)
    fovCircle.Visible = S.Aimbot and S.MostrarFov
    fovCircle.Size = UDim2.fromOffset(S.FovTam * 2, S.FovTam * 2)
    fovStroke.Color = S.FovCor

    if not S.Aimbot then return end
    local target = getTarget()
    if target then
        local cf = Camera.CFrame
        local goal = CFrame.new(cf.Position, target.Position)
        Camera.CFrame = cf:Lerp(goal, math.clamp(S.Forca / 100, 0.01, 1))
    end
end)

--// ================= FECHAR / LIMPAR =================
local function cleanup()
    running = false
    pcall(function() RunService:UnbindFromRenderStep(BIND) end)
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    for plr in pairs(Objects) do removeESP(plr) end
    pcall(function() gui:Destroy() end)
end
env.HubHubCleanup = cleanup
connect(closeBtn.MouseButton1Click, cleanup)
