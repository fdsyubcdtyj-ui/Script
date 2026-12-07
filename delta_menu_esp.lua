--// Menu Delta | Conta + ESP (Linha, Esqueleto, Caixa, Vida)
--// Bolinha e painel arrastáveis, fundo transparente

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Camera = workspace.CurrentCamera
local LP = Players.LocalPlayer

--// Limpa execução anterior
local parentGui = (gethui and gethui()) or CoreGui
pcall(function()
    local old = parentGui:FindFirstChild("DeltaMenuESP")
    if old then old:Destroy() end
end)

local Settings = {
    ESP = false,
    Linha = false,
    Esqueleto = false,
    Caixa = false,
    Vida = false,
}

--// ================= UI =================
local gui = Instance.new("ScreenGui")
gui.Name = "DeltaMenuESP"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = parentGui

local function corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = obj
end

local function stroke(obj, color, t)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = t or 1
    s.Transparency = 0.3
    s.Parent = obj
end

--// Função de arrastar (retorna se foi toque simples)
local function makeDraggable(handle, target, onTap)
    local dragging, moved, startPos, startInput = false, false, nil, nil
    local basePos

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            startPos = input.Position
            basePos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if not moved and onTap then onTap() end
                end
            end)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - startPos
            if d.Magnitude > 6 then moved = true end
            if moved then
                target.Position = UDim2.new(
                    basePos.X.Scale, basePos.X.Offset + d.X,
                    basePos.Y.Scale, basePos.Y.Offset + d.Y
                )
            end
        end
    end)
end

--// Painel
local panel = Instance.new("Frame")
panel.Name = "Painel"
panel.Size = UDim2.fromOffset(260, 300)
panel.Position = UDim2.new(0.5, -130, 0.5, -150)
panel.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
panel.BackgroundTransparency = 0.45
panel.BorderSizePixel = 0
panel.Visible = true
panel.Parent = gui
corner(panel, 12)
stroke(panel, Color3.fromRGB(120, 120, 255), 1.5)

--// Barra de título (arrastar painel)
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 34)
titleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
titleBar.BackgroundTransparency = 0.5
titleBar.BorderSizePixel = 0
titleBar.Parent = panel
corner(titleBar, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -10, 1, 0)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "Delta Menu"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titleBar

makeDraggable(titleBar, panel)

--// Abas
local tabsHolder = Instance.new("Frame")
tabsHolder.Size = UDim2.new(1, -16, 0, 30)
tabsHolder.Position = UDim2.fromOffset(8, 40)
tabsHolder.BackgroundTransparency = 1
tabsHolder.Parent = panel

local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.Padding = UDim.new(0, 6)
layout.Parent = tabsHolder

local pages = {}
local tabButtons = {}

local function newPage(name)
    local f = Instance.new("Frame")
    f.Name = name
    f.Size = UDim2.new(1, -16, 1, -84)
    f.Position = UDim2.fromOffset(8, 76)
    f.BackgroundTransparency = 1
    f.Visible = false
    f.Parent = panel
    pages[name] = f
    return f
end

local function selectTab(name)
    for n, p in pairs(pages) do
        p.Visible = (n == name)
        tabButtons[n].BackgroundColor3 = (n == name)
            and Color3.fromRGB(90, 90, 230) or Color3.fromRGB(40, 40, 55)
    end
end

local function newTab(name)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 80, 1, 0)
    b.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    b.BackgroundTransparency = 0.35
    b.Text = name
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.AutoButtonColor = false
    b.Parent = tabsHolder
    corner(b, 8)
    tabButtons[name] = b
    b.MouseButton1Click:Connect(function() selectTab(name) end)
end

newTab("Conta")
newTab("ESP")

--// ===== Aba Conta =====
local contaPage = newPage("Conta")

local avatar = Instance.new("ImageLabel")
avatar.Size = UDim2.fromOffset(80, 80)
avatar.Position = UDim2.new(0.5, -40, 0, 4)
avatar.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
avatar.BackgroundTransparency = 0.4
avatar.Parent = contaPage
corner(avatar, 40)

task.spawn(function()
    local ok, img = pcall(function()
        return Players:GetUserThumbnailAsync(
            LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
    end)
    if ok then avatar.Image = img end
end)

local function infoLabel(text, y, size, bold)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 20)
    l.Position = UDim2.fromOffset(0, y)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.new(1, 1, 1)
    l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    l.TextSize = size
    l.Parent = contaPage
    return l
end

infoLabel(LP.DisplayName, 90, 16, true)
infoLabel("@" .. LP.Name, 112, 13, false)
infoLabel("ID: " .. LP.UserId, 134, 13, false)
infoLabel("Idade da conta: " .. LP.AccountAge .. " dias", 154, 13, false)

--// ===== Aba ESP =====
local espPage = newPage("ESP")

local function newToggle(text, key, y)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.Position = UDim2.fromOffset(0, y)
    row.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    row.BackgroundTransparency = 0.5
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = espPage
    corner(row, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.fromOffset(10, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 14
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local sw = Instance.new("Frame")
    sw.Size = UDim2.fromOffset(40, 20)
    sw.Position = UDim2.new(1, -48, 0.5, -10)
    sw.BackgroundColor3 = Color3.fromRGB(90, 40, 40)
    sw.Parent = row
    corner(sw, 10)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(16, 16)
    knob.Position = UDim2.fromOffset(2, 2)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.Parent = sw
    corner(knob, 8)

    local function refresh()
        local on = Settings[key]
        sw.BackgroundColor3 = on and Color3.fromRGB(50, 190, 90) or Color3.fromRGB(90, 40, 40)
        knob.Position = on and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)
    end
    refresh()

    row.MouseButton1Click:Connect(function()
        Settings[key] = not Settings[key]
        refresh()
    end)
end

newToggle("ESP (ligar tudo)", "ESP", 0)
newToggle("Linha", "Linha", 38)
newToggle("Esqueleto", "Esqueleto", 76)
newToggle("Caixa", "Caixa", 114)
newToggle("Vida", "Vida", 152)

selectTab("Conta")

--// Bolinha arrastável (toque = abre/fecha o painel)
local ball = Instance.new("TextButton")
ball.Name = "Bolinha"
ball.Size = UDim2.fromOffset(48, 48)
ball.Position = UDim2.new(0, 20, 0.5, -24)
ball.BackgroundColor3 = Color3.fromRGB(90, 90, 230)
ball.BackgroundTransparency = 0.25
ball.Text = "Δ"
ball.TextColor3 = Color3.new(1, 1, 1)
ball.Font = Enum.Font.GothamBold
ball.TextSize = 24
ball.AutoButtonColor = false
ball.Parent = gui
corner(ball, 24)
stroke(ball, Color3.new(1, 1, 1), 1.5)

makeDraggable(ball, ball, function()
    panel.Visible = not panel.Visible
end)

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

local function newDraw(class, props)
    local d = Drawing.new(class)
    for k, v in pairs(props) do d[k] = v end
    d.Visible = false
    return d
end

local function createESP(plr)
    if plr == LP or Objects[plr] then return end
    local o = {
        Box = newDraw("Square", {Thickness = 1.5, Filled = false, Color = Color3.fromRGB(255, 255, 255)}),
        Line = newDraw("Line", {Thickness = 1.2, Color = Color3.fromRGB(255, 255, 255)}),
        HealthBack = newDraw("Square", {Filled = true, Color = Color3.new(0, 0, 0), Transparency = 0.5}),
        HealthBar = newDraw("Square", {Filled = true, Color = Color3.fromRGB(0, 255, 0)}),
        HealthText = newDraw("Text", {Size = 12, Center = true, Outline = true, Color = Color3.new(1, 1, 1)}),
        Bones = {},
    }
    for i = 1, 14 do
        o.Bones[i] = newDraw("Line", {Thickness = 1.2, Color = Color3.fromRGB(255, 255, 255)})
    end
    Objects[plr] = o
end

local function hideESP(o)
    o.Box.Visible = false
    o.Line.Visible = false
    o.HealthBack.Visible = false
    o.HealthBar.Visible = false
    o.HealthText.Visible = false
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
Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(removeESP)

local function toScreen(part)
    local v, on = Camera:WorldToViewportPoint(part.Position)
    return Vector2.new(v.X, v.Y), on, v.Z
end

RunService.RenderStepped:Connect(function()
    Camera = workspace.CurrentCamera
    local vs = Camera.ViewportSize

    for plr, o in pairs(Objects) do
        local char = plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local head = char and char:FindFirstChild("Head")

        if not (Settings.ESP and hum and root and head and hum.Health > 0) then
            hideESP(o)
        else
            local _, onScreen, depth = toScreen(root)
            if not onScreen or depth <= 0 then
                hideESP(o)
            else
                local top = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.7, 0))
                local bottom = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3.2, 0))
                local height = math.abs(bottom.Y - top.Y)
                local width = height / 1.8
                local cx = (top.X + bottom.X) / 2
                local x, y = cx - width / 2, top.Y

                -- Caixa
                o.Box.Visible = Settings.Caixa
                if Settings.Caixa then
                    o.Box.Size = Vector2.new(width, height)
                    o.Box.Position = Vector2.new(x, y)
                end

                -- Linha (da parte de baixo da tela até os pés)
                o.Line.Visible = Settings.Linha
                if Settings.Linha then
                    o.Line.From = Vector2.new(vs.X / 2, vs.Y)
                    o.Line.To = Vector2.new(cx, bottom.Y)
                end

                -- Vida
                local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                o.HealthBack.Visible = Settings.Vida
                o.HealthBar.Visible = Settings.Vida
                o.HealthText.Visible = Settings.Vida
                if Settings.Vida then
                    o.HealthBack.Size = Vector2.new(4, height)
                    o.HealthBack.Position = Vector2.new(x - 7, y)
                    o.HealthBar.Size = Vector2.new(2, height * pct)
                    o.HealthBar.Position = Vector2.new(x - 6, y + height * (1 - pct))
                    o.HealthBar.Color = Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 0), pct)
                    o.HealthText.Text = math.floor(hum.Health) .. " HP"
                    o.HealthText.Position = Vector2.new(cx, bottom.Y + 2)
                end

                -- Esqueleto
                local map = (hum.RigType == Enum.HumanoidRigType.R15) and R15 or R6
                for i, bone in ipairs(o.Bones) do
                    local pair = map[i]
                    if Settings.Esqueleto and pair then
                        local a = char:FindFirstChild(pair[1])
                        local b = char:FindFirstChild(pair[2])
                        if a and b then
                            local pa, ona = toScreen(a)
                            local pb, onb = toScreen(b)
                            if ona and onb then
                                bone.From = pa
                                bone.To = pb
                                bone.Visible = true
                            else
                                bone.Visible = false
                            end
                        else
                            bone.Visible = false
                        end
                    else
                        bone.Visible = false
                    end
                end
            end
        end
    end
end)
