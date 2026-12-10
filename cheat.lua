print("[SQL] start")
--==================================================================
-- SQL Panel — build 17
--==================================================================
local Players            = game:GetService("Players")
local RunService         = game:GetService("RunService")
local UIS                = game:GetService("UserInputService")
local TweenService       = game:GetService("TweenService")
local Lighting           = game:GetService("Lighting")
local Workspace          = game:GetService("Workspace")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")
local SoundService       = game:GetService("SoundService")
local CAS                = game:GetService("ContextActionService")
local VIM                = game:GetService("VirtualInputManager")
local LP                 = Players.LocalPlayer

local CONFIG = {
    StaffBaseCFrame = CFrame.new(0, 60, 0),
    StaffKeywords   = {"staff","modo","moderateur","moderator","admin","owner","gérant","gerant"},
    EspColor        = Color3.fromRGB(0, 255, 140),
    EspMaxDist      = 2500,
    XrayAlpha       = 0.72,
}

local mouseRel  = getgenv().mousemoverel or (type(mousemoverel) == "function" and mousemoverel) or nil
local m1click   = getgenv().mouse1click  or (type(mouse1click)  == "function" and mouse1click)  or nil
local m1press   = getgenv().mouse1press  or (type(mouse1press)  == "function" and mouse1press)  or nil
local m1release = getgenv().mouse1release or (type(mouse1release) == "function" and mouse1release) or nil
local isMobile  = UIS.TouchEnabled and not UIS.KeyboardEnabled

for _, k in ipairs({"SQLPanelGui","SQLPanelBtn","SQLAimGui"}) do
    if getgenv()[k] then pcall(function() getgenv()[k]:Destroy() end) end
end
if getgenv().SQLPanelConns then
    for _, c in ipairs(getgenv().SQLPanelConns) do pcall(function() c:Disconnect() end) end
end
getgenv().SQLPanelConns = {}
local function keep(c) table.insert(getgenv().SQLPanelConns, c) return c end
for _, a in ipairs({"SQLToggle","SQLSnap"}) do pcall(function() CAS:UnbindAction(a) end) end
for _, n in ipairs({"SQLAim","SQLInvis","SQLGod","SQLPost"}) do pcall(function() RunService:UnbindFromRenderStep(n) end) end

local C = {
    bg = Color3.fromRGB(13,14,18), side = Color3.fromRGB(19,21,26), card = Color3.fromRGB(24,26,32),
    card2 = Color3.fromRGB(33,36,44), stroke = Color3.fromRGB(44,48,58), txt = Color3.fromRGB(240,243,249),
    txtDim = Color3.fromRGB(136,143,158), accent = Color3.fromRGB(94,140,255),
    accent2 = Color3.fromRGB(164,92,255), green = Color3.fromRGB(52,211,153),
    red = Color3.fromRGB(255,86,74), gold = Color3.fromRGB(255,201,71),
}

local function grad(o, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 90
    g.Parent = o
    return g
end

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do if k ~= "Parent" then o[k] = v end end
    if parent then o.Parent = parent end
    return o
end
local function corner(o, r) return new("UICorner", {CornerRadius = UDim.new(0, r or 10)}, o) end
local function stroke(o, col, t, a) return new("UIStroke", {Color = col or C.stroke, Thickness = t or 1, Transparency = a or 0.35}, o) end
local function pad(o, l, r, t, b)
    return new("UIPadding", {PaddingLeft = UDim.new(0, l or 0), PaddingRight = UDim.new(0, r or 0),
        PaddingTop = UDim.new(0, t or 0), PaddingBottom = UDim.new(0, b or 0)}, o)
end

local gui
local function notify(text, isErr)
    if not gui then return end
    local box = new("Frame", {Size = UDim2.fromOffset(300,38), Position = UDim2.new(0.5,-150,1,-54),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 60}, gui)
    corner(box, 11); stroke(box, isErr and C.red or C.accent, 1.4, 0.1)
    local mark = new("Frame", {Size = UDim2.fromOffset(3,20), Position = UDim2.fromOffset(10,9),
        BackgroundColor3 = isErr and C.red or C.accent, BorderSizePixel = 0, ZIndex = 61}, box)
    corner(mark, 2)
    new("TextLabel", {Size = UDim2.new(1,-30,1,0), Position = UDim2.fromOffset(21,0), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.txt, Text = text, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 61}, box)
    TweenService:Create(box, TweenInfo.new(0.24, Enum.EasingStyle.Quint), {Position = UDim2.new(0.5,-150,1,-104)}):Play()
    task.delay(2.5, function()
        if box and box.Parent then
            local t = TweenService:Create(box, TweenInfo.new(0.2), {Position = UDim2.new(0.5,-150,1,-54)})
            t:Play(); t.Completed:Wait(); box:Destroy()
        end
    end)
end

local function makeGui(name)
    local g = Instance.new("ScreenGui")
    g.Name = name; g.ResetOnSpawn = false
    g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    g.IgnoreGuiInset = true
    local ok = pcall(function() g.Parent = game:GetService("CoreGui") end)
    if not ok or not g.Parent then pcall(function() g.Parent = LP:WaitForChild("PlayerGui", 5) end) end
    return g
end

gui = makeGui("SQLPanel"); getgenv().SQLPanelGui = gui
local guiBtn = makeGui("SQLPanelBtn"); getgenv().SQLPanelBtn = guiBtn; guiBtn.Enabled = false
local aimGui = makeGui("SQLAim"); getgenv().SQLAimGui = aimGui; aimGui.DisplayOrder = 20

--============================== SHELL ==============================
local shadow = new("Frame", {Size = UDim2.fromOffset(700,540), Position = UDim2.new(0.5,-350,0.5,-266),
    BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.55, BorderSizePixel = 0}, gui)
corner(shadow, 18)

local win = new("Frame", {Size = UDim2.fromOffset(700,540), Position = UDim2.new(0.5,-350,0.5,-270),
    BackgroundColor3 = C.bg, BorderSizePixel = 0}, gui)
corner(win, 18); stroke(win, C.stroke, 1, 0.45)

local menuOpen = true
local clickHide = 0
local clickHideTimer

local function setMenu(v)
    menuOpen = v
    gui.Enabled = v
    guiBtn.Enabled = not v
    shadow.Visible = v
    if not v then
        clickHide = 0
        if clickHideTimer then task.cancel(clickHideTimer); clickHideTimer = nil end
    end
end

local function hideForClick()
    if not menuOpen then return false end
    clickHide += 1
    gui.Enabled = false
    if clickHideTimer then task.cancel(clickHideTimer); clickHideTimer = nil end
    return true
end

local function showAfterClick(hidden)
    if not hidden then return end
    clickHide -= 1
    if clickHideTimer then task.cancel(clickHideTimer) end
    clickHideTimer = task.delay(0.28, function()
        clickHideTimer = nil
        if clickHide <= 0 and menuOpen then gui.Enabled = true end
    end)
end

local reopen = new("TextButton", {Size = UDim2.fromOffset(50,50), Position = UDim2.new(1,-72,0.5,0),
    AnchorPoint = Vector2.new(0,0.5), BackgroundColor3 = C.accent, BorderSizePixel = 0,
    Font = Enum.Font.GothamBlack, TextSize = 12, TextColor3 = Color3.new(1,1,1), Text = "F2"}, guiBtn)
corner(reopen, 25); stroke(reopen, C.accent2, 1.6, 0.1)
grad(reopen, C.accent, C.accent2, 135)
reopen.MouseButton1Click:Connect(function() setMenu(true) end)

--============================== HEADER =============================
local header = new("Frame", {Size = UDim2.new(1,0,0,62), BackgroundColor3 = C.side, BorderSizePixel = 0}, win)
corner(header, 18)
new("Frame", {Size = UDim2.new(1,0,0,24), Position = UDim2.new(0,0,0,38), BackgroundColor3 = C.side, BorderSizePixel = 0}, header)
local hLine = new("Frame", {Size = UDim2.new(1,0,0,2), Position = UDim2.new(0,0,1,-2), BorderSizePixel = 0}, header)
local hGrad = grad(hLine, C.accent, C.accent2, 0)
hGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.55, 0.6),
    NumberSequenceKeypoint.new(1, 1)})

local logo = new("Frame", {Size = UDim2.fromOffset(36,36), Position = UDim2.fromOffset(18,13),
    BackgroundColor3 = C.accent, BorderSizePixel = 0}, header)
corner(logo, 11); grad(logo, C.accent, C.accent2, 135)
new("TextLabel", {Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack,
    TextSize = 13, TextColor3 = Color3.new(1,1,1), Text = "SQL"}, logo)

local titleLbl = new("TextLabel", {Size = UDim2.fromOffset(240,18), Position = UDim2.fromOffset(62,14),
    BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.txt,
    Text = "Panel", TextXAlignment = Enum.TextXAlignment.Left}, header)
grad(titleLbl, C.txt, C.txtDim, 0)

new("TextLabel", {Size = UDim2.fromOffset(240,14), Position = UDim2.fromOffset(62,32), BackgroundTransparency = 1,
    Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.txtDim, Text = "build 17  ·  F2",
    TextXAlignment = Enum.TextXAlignment.Left}, header)

local function hBtn(text, x, cb)
    local b = new("TextButton", {Size = UDim2.fromOffset(30,30), Position = UDim2.new(1,x,0,16),
        BackgroundColor3 = C.card, BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 14,
        TextColor3 = C.txtDim, Text = text, AutoButtonColor = false}, header)
    corner(b, 15); stroke(b, C.stroke, 1, 0.4)
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), {BackgroundColor3 = C.card2, TextColor3 = C.txt}):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), {BackgroundColor3 = C.card, TextColor3 = C.txtDim}):Play()
    end)
    b.MouseButton1Click:Connect(function() pcall(cb) end)
    return b
end
hBtn("×", -40, function() setMenu(false) end)
local minBtn = hBtn("–", -76, function()
    local mini = win.Size.Y.Offset < 100
    win.Size = mini and UDim2.fromOffset(700,540) or UDim2.fromOffset(700,62)
    shadow.Size = win.Size
    minBtn.Text = mini and "–" or "+"
end)

do
    local dragging, start, origin
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; start = i.Position; origin = win.Position
        end
    end)
    keep(UIS.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            win.Position = UDim2.new(origin.X.Scale, origin.X.Offset + (i.Position.X - start.X),
                                     origin.Y.Scale, origin.Y.Offset + (i.Position.Y - start.Y))
            shadow.Position = win.Position + UDim2.fromOffset(0,4)
        end
    end))
    keep(UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end))
end

--============================== LAYOUT =============================
local sidebar = new("Frame", {Size = UDim2.new(0,158,1,-84), Position = UDim2.new(0,12,0,74),
    BackgroundTransparency = 1}, win)
new("UIListLayout", {Padding = UDim.new(0,4), SortOrder = Enum.SortOrder.LayoutOrder}, sidebar)

local content = new("Frame", {Size = UDim2.new(1,-196,1,-84), Position = UDim2.new(0,186,0,74),
    BackgroundTransparency = 1}, win)

--============================== WIDGETS ============================
local function makeButton(parent, text, cb, accent)
    local b = new("TextButton", {Size = UDim2.new(1,0,0,34), BackgroundColor3 = accent or C.card,
        BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.txt,
        Text = text, AutoButtonColor = false}, parent)
    corner(b, 10); stroke(b, C.stroke, 1, 0.35)
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.13), {BackgroundColor3 = C.card2, TextColor3 = Color3.new(1,1,1)}):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.13), {BackgroundColor3 = accent or C.card, TextColor3 = C.txt}):Play()
    end)
    b.MouseButton1Click:Connect(function() pcall(cb) end)
    return b
end

local function makeToggle(parent, text, default, cb)
    local st = default or false
    local holder = new("Frame", {Size = UDim2.new(1,0,0,38), BackgroundColor3 = C.card, BorderSizePixel = 0}, parent)
    corner(holder, 10); stroke(holder)
    new("TextLabel", {Size = UDim2.new(1,-66,1,0), Position = UDim2.fromOffset(13,0), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.txt, Text = text,
        TextXAlignment = Enum.TextXAlignment.Left}, holder)
    local pill = new("Frame", {Size = UDim2.fromOffset(40,20), Position = UDim2.new(1,-54,0.5,-10),
        BackgroundColor3 = C.card2, BorderSizePixel = 0}, holder)
    corner(pill, 10)
    local pillGrad = grad(pill, C.accent, C.accent2, 0)
    pillGrad.Enabled = false
    local knob = new("Frame", {Size = UDim2.fromOffset(16,16), Position = UDim2.new(0,2,0.5,-8),
        BackgroundColor3 = C.txtDim, BorderSizePixel = 0}, holder)
    corner(knob, 8)
    local btn = new("TextButton", {Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, Text = ""}, holder)
    local function set(v)
        st = v
        pillGrad.Enabled = v
        pill.BackgroundColor3 = v and C.accent or C.card2
        TweenService:Create(knob, TweenInfo.new(0.16),
            {Position = v and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8),
             BackgroundColor3 = v and Color3.new(1,1,1) or C.txtDim}):Play()
        pcall(cb, v)
    end
    btn.MouseButton1Click:Connect(function() set(not st) end)
    return set
end

local function makeSlider(parent, text, min, max, default, cb)
    local holder = new("Frame", {Size = UDim2.new(1,0,0,48), BackgroundColor3 = C.card, BorderSizePixel = 0}, parent)
    corner(holder, 10); stroke(holder)
    local lbl = new("TextLabel", {Size = UDim2.new(1,-26,0,18), Position = UDim2.fromOffset(13,7),
        BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.txt,
        Text = text .. "   " .. tostring(default), TextXAlignment = Enum.TextXAlignment.Left}, holder)
    local track = new("Frame", {Size = UDim2.new(1,-26,0,5), Position = UDim2.new(0,13,0,32),
        BackgroundColor3 = C.card2, BorderSizePixel = 0}, holder)
    corner(track, 3)
    local fill = new("Frame", {Size = UDim2.fromScale((default-min)/(max-min),1), BackgroundColor3 = C.accent,
        BorderSizePixel = 0}, track)
    corner(fill, 3); grad(fill, C.accent, C.accent2, 0)
    local knobDot = new("Frame", {Size = UDim2.fromOffset(9,9), Position = UDim2.new((default-min)/(max-min),-4.5,0.5,-4.5),
        BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0}, track)
    corner(knobDot, 5)
    local hit = new("TextButton", {Size = UDim2.new(1,0,0,20), Position = UDim2.new(0,0,0,24),
        BackgroundTransparency = 1, Text = ""}, holder)
    local sliding = false
    local function apply(x)
        local a = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local v = math.floor(min + (max-min) * a + 0.5)
        fill.Size = UDim2.fromScale(a,1)
        knobDot.Position = UDim2.new(a,-4.5,0.5,-4.5)
        lbl.Text = text .. "   " .. tostring(v)
        pcall(cb, v)
    end
    hit.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then sliding = true; apply(i.Position.X) end
    end)
    keep(UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end
    end))
    keep(UIS.InputChanged:Connect(function(i)
        if sliding and i.UserInputType == Enum.UserInputType.MouseMovement then apply(i.Position.X) end
    end))
    return apply
end

local function makeTextBox(parent, placeholder, default, cb)
    local box = new("TextBox", {Size = UDim2.new(1,0,0,34), BackgroundColor3 = C.card, BorderSizePixel = 0,
        Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.txt, PlaceholderText = placeholder,
        PlaceholderColor3 = C.txtDim, Text = default or "", ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left}, parent)
    corner(box, 10); stroke(box)
    pad(box, 12, 12, 0, 0)
    box.FocusLost:Connect(function() pcall(cb, box.Text) end)
    return box
end

local function makeLabel(parent, text)
    return new("TextLabel", {Size = UDim2.new(1,0,0,44), BackgroundTransparency = 1, Font = Enum.Font.Gotham,
        TextSize = 11, TextColor3 = C.txtDim, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        Text = text}, parent)
end

local function makeTitle(page, text)
    local row = new("Frame", {Size = UDim2.new(1,0,0,20), BackgroundTransparency = 1}, page)
    local bar = new("Frame", {Size = UDim2.fromOffset(3,11), Position = UDim2.fromOffset(0,5),
        BorderSizePixel = 0}, row)
    corner(bar, 2); grad(bar, C.accent, C.accent2, 90)
    new("TextLabel", {Size = UDim2.new(1,-12,1,0), Position = UDim2.fromOffset(11,0), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.txtDim, Text = text:upper(),
        TextXAlignment = Enum.TextXAlignment.Left}, row)
    return row
end

local pages, tabBtns, tabBars = {}, {}, {}
local function addTab(name, order)
    local btn = new("TextButton", {Size = UDim2.new(1,0,0,34), BackgroundColor3 = C.side, BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.txtDim, Text = name,
        TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, LayoutOrder = order}, sidebar)
    corner(btn, 10)
    pad(btn, 14, 0, 0, 0)
    local bar = new("Frame", {Size = UDim2.fromOffset(3,16), Position = UDim2.new(0,4,0.5,-8),
        BorderSizePixel = 0, Visible = false}, btn)
    corner(bar, 2); grad(bar, C.accent, C.accent2, 90)
    local page = new("ScrollingFrame", {Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, BorderSizePixel = 0,
        CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 3, ScrollBarImageColor3 = C.stroke, Visible = false}, content)
    new("UIListLayout", {Padding = UDim.new(0,6), SortOrder = Enum.SortOrder.LayoutOrder}, page)
    pad(page, 0, 10, 0, 12)
    local function upd() page.CanvasSize = UDim2.new(0,0,0, page.UIListLayout.AbsoluteContentSize.Y + 12) end
    page.ChildAdded:Connect(upd)
    page.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(upd)

    pages[name] = page; tabBtns[name] = btn; tabBars[name] = bar
    btn.MouseEnter:Connect(function()
        if not page.Visible then
            TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = C.card, TextColor3 = C.txt}):Play()
        end
    end)
    btn.MouseLeave:Connect(function()
        if not page.Visible then
            TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = C.side, TextColor3 = C.txtDim}):Play()
        end
    end)
    btn.MouseButton1Click:Connect(function()
        for n, p in pairs(pages) do
            local on = (n == name)
            p.Visible = on
            tabBtns[n].BackgroundColor3 = on and C.card or C.side
            tabBtns[n].TextColor3 = on and C.txt or C.txtDim
            tabBars[n].Visible = on
        end
    end)
    return page
end

--============================== ÉTAT ===============================
local flyBV, flyBG
local state = {
    noclip = false, fly = false, flySpeed = 60, invisible = false, esp = false, xray = false,
    god = false, killAura = false, killAuraRadius = 40, infJump = false, fullbright = false,
    hitbox = false, hitboxSize = 8, flingAura = false, flingAuraRadius = 25, spin = false,
    jitter = false, sitSpam = false, freeze = false, emoteSpam = false, chatSpam = false,
    flingFallback = true, localKill = true, returnAfter = true, roulette = false,
    pushKill = true, pushForce = 320, pusher = false, pusherRadius = 45,
    launchAll = false, pile = false, vacuum = false, jumpSpam = false, soundSpam = false,
    randomTp = false, orbit = false, orbitRadius = 12,
}
local aim = {
    on = false, mode = "Snap", part = "Auto", fovDeg = 180, smooth = 14, curve = 1,
    predict = 1, projSpeed = 500, gravity = 0, headOffset = 0, team = false, walls = true,
    ff = true, stateFilter = true, maxDist = 1500, stick = 0.6, switchDelay = 0.25,
    deadzone = 0.4, shootDelay = 0.12, clickHold = 25, shots = 2, shotGap = 0.06,
    holdMs = 220, autoshoot = true, lockMouse = true, keySnap = true, rightClick = false,
    showFov = true, hitChance = 100, humanize = 0, reaction = 0, priority = "Angle",
    holdMode = false, shotSnap = true, shotFov = 0, shotShots = 3, shotKill = true,
}
local DMG = 1e6

local function char() return LP.Character end
local function hrp() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end
local function allPlayers()
    local t = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then t[#t+1] = p end end
    return t
end
local function distTo(plr)
    local a, b = hrp(), plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    if a and b then return math.floor((a.Position - b.Position).Magnitude) end
    return -1
end
local function sameTeam(plr) return plr.Team ~= nil and LP.Team ~= nil and plr.Team == LP.Team end

local clickIndex = 0
local function clickNow()
    local hidden = hideForClick()
    if m1click then pcall(m1click) end
    if m1press and m1release then
        pcall(m1press)
        task.delay(aim.clickHold / 1000, function() pcall(m1release); showAfterClick(hidden) end)
        return
    end
    local c = char()
    local tool = c and c:FindFirstChildOfClass("Tool")
    if tool then pcall(function() tool:Activate() end) end
    clickIndex += 1
    local idx = clickIndex
    pcall(function()
        local vp = Workspace.CurrentCamera.ViewportSize
        VIM:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, true, game, idx)
        task.delay(aim.clickHold / 1000, function()
            pcall(function() VIM:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, false, game, idx) end)
            showAfterClick(hidden)
        end)
    end)
end

--======================== MOTEUR DE DÉGÂTS =========================
local function playerFromArg(a)
    if typeof(a) ~= "Instance" then return nil end
    if a:IsA("Player") then return a end
    if a:IsA("Model") then return Players:GetPlayerFromCharacter(a) end
    local anc = a:FindFirstAncestorOfClass("Model")
    if anc then
        local p = Players:GetPlayerFromCharacter(anc)
        if p then return p end
    end
    if a.Parent and a.Parent:IsA("Player") then return a.Parent end
    return nil
end

local function scanArgs(args)
    local victim, dmgIdx
    for i, a in ipairs(args) do
        local p = playerFromArg(a)
        if p and p ~= LP and not victim then victim = p end
    end
    if not victim then return nil end
    for i, a in ipairs(args) do
        if type(a) == "number" and a > 0 and a < 1e6 and typeof(args[i-1]) == "Instance" then dmgIdx = i break end
    end
    if not dmgIdx then
        for i, a in ipairs(args) do
            if type(a) == "number" and a > 0 and a < 1e6 then dmgIdx = i break end
        end
    end
    return {victim = victim, dmgIdx = dmgIdx}
end

local cap = {on = true, remote = nil, tpl = nil}

local function buildTemplate(args, victim, dmgIdx)
    local tpl = {}
    for i, a in ipairs(args) do
        if playerFromArg(a) == victim then tpl[i] = {k = "player"}
        elseif typeof(a) == "Instance" and a:IsA("BasePart") then
            local m = a:FindFirstAncestorOfClass("Model")
            if m and Players:GetPlayerFromCharacter(m) == victim then tpl[i] = {k = "part", name = a.Name}
            else tpl[i] = {k = "lit", v = a} end
        elseif i == dmgIdx then tpl[i] = {k = "dmg"}
        else tpl[i] = {k = "lit", v = a} end
    end
    return tpl
end

local function buildArgs(tpl, target)
    local out, c = {}, target.Character
    local fb = c and c:FindFirstChild("HumanoidRootPart")
    for i, e in ipairs(tpl) do
        if e.k == "player" then out[i] = target
        elseif e.k == "dmg" then out[i] = DMG
        elseif e.k == "part" then out[i] = (c and (c:FindFirstChild(e.name, true) or fb)) or fb
        else out[i] = e.v end
    end
    return out
end

local function fireRemote(rem, args)
    return pcall(function()
        if rem:IsA("RemoteFunction") then rem:InvokeServer(table.unpack(args))
        else rem:FireServer(table.unpack(args)) end
    end)
end

local hookOK = false
if hookmetamethod and getnamecallmethod then
    pcall(function()
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            if cap.on and (method == "FireServer" or method == "InvokeServer") and typeof(self) == "Instance"
                and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction")) then
                local args = {...}
                local info = scanArgs(args)
                if info and info.dmgIdx and not self.Name:lower():find("heal") then
                    cap.remote = self
                    cap.tpl = buildTemplate(args, info.victim, info.dmgIdx)
                    args[info.dmgIdx] = math.max(tonumber(args[info.dmgIdx]) or 1, 1) * DMG
                    return oldNamecall(self, table.unpack(args))
                end
            end
            return oldNamecall(self, ...)
        end)
        hookOK = true
    end)
end

local function fireLearned(target)
    if not (cap.remote and cap.tpl and cap.remote.Parent and target.Character) then return false end
    return fireRemote(cap.remote, buildArgs(cap.tpl, target))
end

local Kill = {list = nil, learned = nil, bad = {}, probing = false, stats = {}}

local function scoreName(n)
    n = n:lower()
    local s = 0
    if n:find("damage",1,true) or n:find("dmg",1,true) then s += 12 end
    if n:find("hit",1,true) or n:find("hurt",1,true) then s += 7 end
    if n:find("attack",1,true) or n:find("punch",1,true) or n:find("slash",1,true) then s += 5 end
    if n:find("stab",1,true) or n:find("swing",1,true) or n:find("shoot",1,true) then s += 4 end
    if n:find("kill",1,true) then s += 3 end
    if n:find("heal",1,true) then s -= 6 end
    if n:find("remote",1,true) or n:find("event",1,true) then s += 1 end
    return s
end

local function discover()
    if Kill.list then return Kill.list end
    local scored, seen = {}, {}
    for _, root in ipairs({ReplicatedStorage, Workspace}) do
        pcall(function()
            for _, d in ipairs(root:GetDescendants()) do
                if not seen[d] and (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) then
                    seen[d] = true
                    local s = scoreName(d.Name)
                    if s > 0 then scored[#scored+1] = {o = d, s = s} end
                end
            end
        end)
    end
    table.sort(scored, function(a, b) return a.s > b.s end)
    local out = {}
    for i = 1, math.min(#scored, 10) do out[i] = scored[i].o end
    Kill.list = out
    return out
end

local TEMPLATES = {
    function(p,c,h,r,hd,d) return {p, d} end,
    function(p,c,h,r,hd,d) return {c, d} end,
    function(p,c,h,r,hd,d) return {h, d} end,
    function(p,c,h,r,hd,d) return {r, d} end,
    function(p,c,h,r,hd,d) return {hd, d} end,
    function(p,c,h,r,hd,d) return {d, h} end,
    function(p,c,h,r,hd,d) return {d, p} end,
    function(p,c,h,r,hd,d) return {h, d, hd} end,
    function(p,c,h,r,hd,d) return {p, d, hd} end,
    function(p,c,h,r,hd,d) return {c, d, hd} end,
    function(p,c,h,r,hd,d) return {hd, h, d} end,
    function(p,c,h,r,hd,d) return {hd, p, d} end,
    function(p,c,h,r,hd,d) return {r, h, d} end,
    function(p,c,h,r,hd,d) return {h, hd, d} end,
    function(p,c,h,r,hd,d) return {c, hd, d} end,
    function(p,c,h,r,hd,d) return {d} end,
    function(p,c,h,r,hd,d) return {h, d, hd.Position} end,
    function(p,c,h,r,hd,d) return {h, d, r.Position} end,
    function(p,c,h,r,hd,d) return {p, h, d} end,
    function(p,c,h,r,hd,d) return {h, p, d} end,
    function(p,c,h,r,hd,d) return {p.Name, d} end,
    function(p,c,h,r,hd,d) return {c, d, r.Position} end,
}

local function waitHurt(h, before, t)
    local deadline = os.clock() + t
    while os.clock() < deadline do
        if h.Health < before or h.Health <= 0 then return true end
        task.wait()
    end
    return false
end

local function tpTo(pos)
    local r = hrp(); if not r then return false end
    if state.fly and flyBV then flyBV.Velocity = Vector3.zero end
    r.CFrame = CFrame.new(pos)
    return true
end

local function onTarget(plr)
    local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    if not r then return false end
    return tpTo(r.Position + Vector3.new(0, 2.2, 0))
end

local function equipAnyTool()
    local bp = LP:FindFirstChildOfClass("Backpack")
    local h = hum()
    if not (bp and h) then return false end
    local tool = bp:FindFirstChildOfClass("Tool")
    if not tool then return false end
    pcall(function() h:EquipTool(tool) end)
    task.wait(0.15)
    return true
end

local function probe(target)
    if Kill.learned or Kill.probing then return Kill.learned end
    local c = target.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if not h then return nil end
    Kill.probing = true
    onTarget(target)
    if equipAnyTool() then
        local before = h.Health
        local tool = char() and char():FindFirstChildOfClass("Tool")
        if tool then pcall(function() tool:Activate() end) end
        clickNow()
        if waitHurt(h, before, 0.25) and cap.remote and cap.tpl then
            Kill.learned = {remote = cap.remote, tpl = cap.tpl}
            Kill.probing = false
            return Kill.learned
        end
    end
    local deadline = os.clock() + 6
    for _, rem in ipairs(discover()) do
        if os.clock() > deadline then break end
        if not Kill.bad[rem] and rem.Parent then
            for ti, fn in ipairs(TEMPLATES) do
                if os.clock() > deadline then break end
                local before = h.Health
                local args = fn(target, c, h, c:FindFirstChild("HumanoidRootPart"), c:FindFirstChild("Head"), DMG)
                if fireRemote(rem, args) and waitHurt(h, before, 0.07) then
                    Kill.learned = {remote = rem, ti = ti}
                    cap.remote = rem
                    Kill.probing = false
                    notify("Remote : " .. rem.Name)
                    return Kill.learned
                end
                task.wait(0.015)
            end
            Kill.bad[rem] = true
        end
    end
    Kill.probing = false
    return nil
end

local function fireTemplate(target)
    local L = Kill.learned
    if not L or not L.remote.Parent then return false end
    local c = target.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if not h then return false end
    return fireRemote(L.remote, TEMPLATES[L.ti](target, c, h, c:FindFirstChild("HumanoidRootPart"), c:FindFirstChild("Head"), DMG))
end

local function localKill(plr, hold)
    local c = plr.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if not h then return false end
    local t0 = os.clock()
    task.spawn(function()
        while os.clock() - t0 < (hold or 0.6) do
            if not h.Parent then break end
            if h.Health > 0 then pcall(function() h.Health = 0 end) end
            task.wait()
        end
    end)
    return true
end

local function pushForce() return state.pushForce or 320 end

local function flingPlayer(plr)
    local mine, theirs = hrp(), plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    if not (mine and theirs) then return false end
    local dir = theirs.Position - mine.Position
    if dir.Magnitude < 0.1 then dir = Vector3.new(0,1,0) end
    mine.AssemblyAngularVelocity = Vector3.new(0, 45000, 0)
    mine.AssemblyLinearVelocity = dir.Unit * 260 + Vector3.new(0, 50, 0)
    task.delay(0.45, function()
        if mine and mine.Parent then mine.AssemblyAngularVelocity = Vector3.zero end
    end)
    return true
end

local function rushOnce(plr)
    local mine = hrp()
    local theirs = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    if not (mine and theirs) then return end
    mine.CanCollide = true
    mine.CFrame = CFrame.new(theirs.Position)
    local dir = Vector3.new(math.random(-100,100), 0, math.random(-100,100))
    if dir.Magnitude < 0.5 then dir = Vector3.new(1,0,0) end
    mine.AssemblyLinearVelocity = dir.Unit * pushForce() + Vector3.new(0, 120, 0)
    mine.AssemblyAngularVelocity = Vector3.new(0, 70000, 0)
end

local function pushedOff(theirs, startPos, h)
    if h.Health <= 0 or not theirs.Parent then return true end
    if (theirs.Position - startPos).Magnitude > 25 then return true end
    if theirs.AssemblyLinearVelocity.Magnitude > 75 then return true end
    return false
end

local function physicalKill(plr)
    local c = plr.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    local theirs = c and c:FindFirstChild("HumanoidRootPart")
    local mine = hrp()
    if not (theirs and mine and h) then return false end
    local saved = mine.CanCollide
    mine.CanCollide = true
    local flyForce = flyBV and flyBV.MaxForce
    if flyBV then flyBV.MaxForce = Vector3.zero end
    local startPos = theirs.Position
    local ok = false
    for i = 1, 6 do
        if not (theirs.Parent and mine.Parent) then break end
        if pushedOff(theirs, startPos, h) then ok = true; break end
        local dir = theirs.Position - mine.Position
        dir = Vector3.new(dir.X, 0, dir.Z)
        if dir.Magnitude < 0.5 then dir = Vector3.new(math.random(-100,100), 0, math.random(-100,100)) end
        if dir.Magnitude < 0.5 then dir = Vector3.new(1,0,0) end
        dir = dir.Unit
        if i % 3 == 0 then
            mine.CFrame = CFrame.new(theirs.Position + Vector3.new(0, 9, 0))
            task.wait()
            mine.AssemblyLinearVelocity = Vector3.new(0, -420, 0)
            mine.AssemblyAngularVelocity = Vector3.new(0, 60000, 0)
        else
            mine.CFrame = CFrame.new(theirs.Position)
            task.wait()
            mine.AssemblyLinearVelocity = dir * pushForce() + Vector3.new(0, 110, 0)
            mine.AssemblyAngularVelocity = Vector3.new(0, 70000, 0)
        end
        task.wait(0.11)
    end
    if pushedOff(theirs, startPos, h) then ok = true end
    mine.AssemblyAngularVelocity = Vector3.zero
    mine.CanCollide = saved
    if flyBV and flyForce then flyBV.MaxForce = flyForce end
    return ok
end

local function killPlayer(plr)
    local c = plr.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if not h or h.Health <= 0 then return "deja" end
    local back = hrp() and hrp().CFrame
    onTarget(plr)
    if fireLearned(plr) and waitHurt(h, h.Health, 0.18) then
        if state.returnAfter and back then tpTo(back.Position) end
        return "remote"
    end
    if not Kill.learned then
        probe(plr)
        if Kill.learned and fireTemplate(plr) and waitHurt(h, h.Health, 0.22) then
            if state.returnAfter and back then tpTo(back.Position) end
            return "remote"
        end
    elseif fireTemplate(plr) and waitHurt(h, h.Health, 0.18) then
        if state.returnAfter and back then tpTo(back.Position) end
        return "remote"
    end
    local before = h.Health
    for _ = 1, 3 do
        onTarget(plr)
        task.wait(0.09)
        if h.Health < before then
            if state.returnAfter and back then tpTo(back.Position) end
            return "toucher"
        end
    end
    if state.pushKill and physicalKill(plr) then
        if state.returnAfter and back then tpTo(back.Position) end
        return "physique"
    end
    if state.flingFallback then onTarget(plr); flingPlayer(plr); task.wait(0.32) end
    if state.returnAfter and back then tpTo(back.Position) end
    if h.Health <= 0 then return "fling" end
    if state.localKill then localKill(plr, 0.7); return "local" end
    return "echec"
end

--============== déclarations pour le handler de respawn ============
local stopFly, startFly, applyInvis, godApply, scriptableActive, setScriptable

--========================= CONSTRUCTION UI =========================
local okBuild, err = pcall(function()

--============================== ACCUEIL ============================
local pHome = addTab("Accueil", 0)

local heroBox = new("Frame", {Size = UDim2.new(1,0,0,54), BackgroundColor3 = C.card, BorderSizePixel = 0}, pHome)
corner(heroBox, 12); stroke(heroBox, C.accent, 1.2, 0.55)
grad(heroBox, C.card, C.card2, 25)
new("TextLabel", {Size = UDim2.new(1,-24,0,20), Position = UDim2.fromOffset(14,8), BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.txt, Text = "Tout est à un clic",
    TextXAlignment = Enum.TextXAlignment.Left}, heroBox)
new("TextLabel", {Size = UDim2.new(1,-24,0,18), Position = UDim2.fromOffset(14,28), BackgroundTransparency = 1,
    Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.txtDim, Text = "F2 ouvre et ferme le panel",
    TextXAlignment = Enum.TextXAlignment.Left}, heroBox)

local grid = new("Frame", {Size = UDim2.new(1,0,0,84), BackgroundTransparency = 1}, pHome)
new("UIGridLayout", {CellSize = UDim2.new(0.5,-4,0,38), CellPadding = UDim2.fromOffset(8,8)}, grid)

local function gridToggle(text, default, cb)
    local holder = new("Frame", {BackgroundColor3 = C.card, BorderSizePixel = 0}, grid)
    corner(holder, 10); stroke(holder)
    new("TextLabel", {Size = UDim2.new(1,-50,1,0), Position = UDim2.fromOffset(13,0),
        BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.txt,
        Text = text, TextXAlignment = Enum.TextXAlignment.Left}, holder)
    local pill = new("Frame", {Size = UDim2.fromOffset(38,20), Position = UDim2.new(1,-48,0.5,-10),
        BackgroundColor3 = C.card2, BorderSizePixel = 0}, holder)
    corner(pill, 10)
    local pg = grad(pill, C.accent, C.accent2, 0); pg.Enabled = false
    local knob = new("Frame", {Size = UDim2.fromOffset(16,16), Position = UDim2.new(0,2,0.5,-8),
        BackgroundColor3 = C.txtDim, BorderSizePixel = 0}, holder)
    corner(knob, 8)
    local btn = new("TextButton", {Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, Text = ""}, holder)
    local st = default or false
    local function set(v)
        st = v
        pg.Enabled = v
        pill.BackgroundColor3 = v and C.accent or C.card2
        TweenService:Create(knob, TweenInfo.new(0.16),
            {Position = v and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8),
             BackgroundColor3 = v and Color3.new(1,1,1) or C.txtDim}):Play()
        pcall(cb, v)
    end
    btn.MouseButton1Click:Connect(function() set(not st) end)
end

local invSaved = {}
local function hideNode(d)
    if invSaved[d] == nil then
        if d:IsA("BasePart") then invSaved[d] = {"P", d.Transparency}
        elseif d:IsA("BillboardGui") then invSaved[d] = {"B", d.Enabled}
        elseif d:IsA("ParticleEmitter") then invSaved[d] = {"E", d.Enabled}
        else invSaved[d] = {"T", d.Transparency} end
    end
    if d:IsA("BasePart") then d.Transparency = 1; d.LocalTransparencyModifier = 1
    elseif d:IsA("BillboardGui") then d.Enabled = false
    elseif d:IsA("ParticleEmitter") then d.Enabled = false
    else d.Transparency = 1 end
end
local function restoreNode(d)
    local o = invSaved[d]
    if not o then return end
    pcall(function()
        if o[1] == "P" then d.Transparency = o[2]; d.LocalTransparencyModifier = 0
        elseif o[1] == "B" then d.Enabled = o[2]
        elseif o[1] == "E" then d.Enabled = o[2]
        else d.Transparency = o[2] end
    end)
    invSaved[d] = nil
end
applyInvis = function()
    local c = char(); if not c then return end
    local h = c:FindFirstChildOfClass("Humanoid")
    if h then pcall(function()
        h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
    end) end
    for _, d in ipairs(c:GetDescendants()) do
        if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") or d:IsA("ParticleEmitter")
            or d:IsA("Trail") or d:IsA("Beam") or d:IsA("BillboardGui") then hideNode(d) end
    end
    local cam = Workspace.CurrentCamera
    if cam then
        for _, d in ipairs(cam:GetChildren()) do
            if d:IsA("BasePart") then hideNode(d)
            elseif d:IsA("Model") or d:IsA("Folder") then
                local n = d.Name:lower()
                if n:find("view") or n:find("arm") or n:find("weapon") or n:find("tool") or n:find("gun") then
                    for _, p in ipairs(d:GetDescendants()) do
                        if p:IsA("BasePart") or p:IsA("BillboardGui") then hideNode(p) end
                    end
                end
            end
        end
    end
end
local function clearInvis()
    for d in pairs(invSaved) do restoreNode(d) end
    invSaved = {}
    local h = hum()
    if h then pcall(function()
        h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
        h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOn
    end) end
end

local godHealth = 1e9
local godConn
godApply = function()
    local h = hum(); if not h then return end
    pcall(function()
        h.MaxHealth = godHealth; h.Health = godHealth; h.BreakJointsOnDeath = false
    end)
    if godConn then godConn:Disconnect() end
    godConn = h.HealthChanged:Connect(function(v)
        if state.god and v < h.MaxHealth then pcall(function() h.Health = h.MaxHealth end) end
    end)
end

RunService:BindToRenderStep("SQLInvis", Enum.RenderPriority.Camera.Value + 1, function()
    if state.invisible then pcall(applyInvis) end
end)
RunService:BindToRenderStep("SQLGod", Enum.RenderPriority.Camera.Value + 2, function()
    if not state.god then return end
    local h = hum(); if not h then return end
    if h.MaxHealth ~= godHealth then godApply(); return end
    if h.Health < h.MaxHealth then pcall(function() h.Health = h.MaxHealth end) end
end)

gridToggle("Invisible", false, function(v)
    state.invisible = v
    if v then applyInvis(); notify("Invisible ON") else clearInvis(); notify("Invisible OFF") end
end)
gridToggle("Godmode", false, function(v)
    state.god = v
    if v then godApply(); notify("Godmode ON") else
        if godConn then godConn:Disconnect(); godConn = nil end
        notify("Godmode OFF")
    end
end)

stopFly = function()
    state.fly = false
    if flyBV then flyBV:Destroy(); flyBV = nil end
    if flyBG then flyBG:Destroy(); flyBG = nil end
    local h = hum(); if h then h.PlatformStand = false end
end
startFly = function()
    local r = hrp(); if not r then notify("Pas de personnage", true) return end
    local h = hum(); if h then h.PlatformStand = true end
    state.fly = true
    flyBV = Instance.new("BodyVelocity", r)
    flyBV.MaxForce = Vector3.new(1e6,1e6,1e6); flyBV.Velocity = Vector3.zero
    flyBG = Instance.new("BodyGyro", r)
    flyBG.MaxTorque = Vector3.new(1e6,1e6,1e6); flyBG.P = 3000; flyBG.CFrame = r.CFrame
end
gridToggle("Fly", false, function(v) if v then startFly() else stopFly() end end)
gridToggle("Noclip", false, function(v) state.noclip = v end)

keep(RunService.Stepped:Connect(function()
    if not state.noclip then return end
    local c = char(); if not c then return end
    for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
end))
keep(RunService.RenderStepped:Connect(function()
    if not state.fly or not flyBV then return end
    local r = hrp(); if not r then return end
    local cam = Workspace.CurrentCamera
    local dir = Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.yAxis end
    flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * state.flySpeed or Vector3.zero
    if flyBG then flyBG.CFrame = CFrame.new(r.Position) * (cam.CFrame - cam.CFrame.Position) end
end))

local killStatus = makeLabel(pHome, "")
local killBtn = new("TextButton", {Size = UDim2.new(1,0,0,46), BackgroundColor3 = C.red, BorderSizePixel = 0,
    Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.new(1,1,1),
    Text = "KILL TOUT LE MONDE", AutoButtonColor = false}, pHome)
corner(killBtn, 12); stroke(killBtn, C.gold, 1.3, 0.35)
grad(killBtn, C.red, Color3.fromRGB(180,40,120), 20)
killBtn.MouseEnter:Connect(function()
    TweenService:Create(killBtn, TweenInfo.new(0.14), {Size = UDim2.new(1,0,0,48)}):Play()
end)
killBtn.MouseLeave:Connect(function()
    TweenService:Create(killBtn, TweenInfo.new(0.14), {Size = UDim2.new(1,0,0,46)}):Play()
end)

local optsRow = new("Frame", {Size = UDim2.new(1,0,0,36), BackgroundTransparency = 1}, pHome)
new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0,6)}, optsRow)
do
    local function opt(text, key, def)
        local b = new("TextButton", {Size = UDim2.fromOffset(120,32), BackgroundColor3 = C.card,
            BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.txtDim,
            Text = text, AutoButtonColor = false}, optsRow)
        corner(b, 9); stroke(b)
        local function paint()
            b.TextColor3 = state[key] and C.green or C.txtDim
            b.Text = (state[key] and "● " or "○ ") .. text
        end
        state[key] = def
        paint()
        b.MouseButton1Click:Connect(function() state[key] = not state[key]; paint() end)
    end
    opt("Pousser si échec", "pushKill", true)
    opt("Fling si échec", "flingFallback", true)
    opt("Kill visuel", "localKill", true)
    opt("Revenir", "returnAfter", true)
end

local killBusy = false
killBtn.MouseButton1Click:Connect(function()
    if killBusy then return end
    killBusy = true
    task.spawn(function()
        local list = allPlayers()
        if #list == 0 then killStatus.Text = "Personne"; killBusy = false; return end
        local back = hrp() and hrp().CFrame
        if not Kill.learned then
            killStatus.Text = "Recherche d'un remote..."
            probe(list[1])
        end
        local tally = {}
        for i, plr in ipairs(list) do
            killStatus.Text = string.format("%d/%d — %s", i, #list, plr.Name)
            local res = killPlayer(plr)
            tally[res] = (tally[res] or 0) + 1
        end
        if state.returnAfter and back then tpTo(back.Position) end
        local parts = {}
        for k, v in pairs(tally) do parts[#parts+1] = k .. ":" .. v end
        killStatus.Text = "Résultat — " .. table.concat(parts, "  ")
        Kill.stats = tally
        killBusy = false
    end)
end)

--============================= AIMBOT ==============================
local pAim = addTab("Combat", 1)
makeTitle(pAim, "Viseur")

local fovCircle = new("Frame", {Size = UDim2.fromOffset(600,600), Position = UDim2.new(0.5,0,0.5,0),
    AnchorPoint = Vector2.new(0.5,0.5), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false}, aimGui)
new("UICorner", {CornerRadius = UDim.new(1,0)}, fovCircle)
stroke(fovCircle, C.accent, 1.2, 0.3)

local hud = new("TextLabel", {Size = UDim2.fromOffset(620,18), Position = UDim2.new(0.5,0,0.5,320),
    AnchorPoint = Vector2.new(0.5,0), BackgroundTransparency = 1, Font = Enum.Font.Code, TextSize = 12,
    TextColor3 = C.gold, TextStrokeTransparency = 0.3, Text = "", Visible = false}, aimGui)

local dot = new("Frame", {Size = UDim2.fromOffset(4,4), Position = UDim2.new(0.5,0,0.5,0),
    AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = C.txt, BorderSizePixel = 0, Visible = false}, aimGui)
new("UICorner", {CornerRadius = UDim.new(1,0)}, dot)

local inj = nil
setScriptable = function(on)
    if scriptableActive == on then return end
    scriptableActive = on
    local cam = Workspace.CurrentCamera
    if cam then pcall(function()
        cam.CameraType = on and Enum.CameraType.Scriptable or Enum.CameraType.Custom
    end) end
end

local function injectDelta(dx, dy, pos)
    if mouseRel and not isMobile then
        pcall(mouseRel, dx, dy)
    elseif isMobile or not hookOK then
        setScriptable(true)
        aim._scriptUntil = os.clock() + 0.45
        if pos then
            local cam = Workspace.CurrentCamera
            pcall(function() cam.CFrame = CFrame.lookAt(cam.CFrame.Position, pos) end)
        end
    else
        inj = {dx, dy}
    end
end

if hookmetamethod and getnamecallmethod then
    pcall(function()
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", function(self, key)
            local val = oldIndex(self, key)
            if self == UIS and key == "GetMouseDelta" then
                return function(...)
                    local dx, dy, z = val(...)
                    if inj then
                        local d = inj; inj = nil
                        return d[1], d[2], z
                    end
                    return dx, dy, z
                end
            end
            return val
        end)
    end)
end

RunService:BindToRenderStep("SQLPost", Enum.RenderPriority.Camera.Value + 3, function()
    if not scriptableActive then return end
    local cam = Workspace.CurrentCamera
    local r = hrp()
    if cam and r then
        cam.CFrame = CFrame.new(r.Position + Vector3.new(0, 3.5, 0)) * (cam.CFrame - cam.CFrame.Position)
    end
end)

keep(task.spawn(function()
    while gui.Parent do
        task.wait(0.15)
        if scriptableActive and os.clock() > (aim._scriptUntil or 0) then setScriptable(false) end
    end
end))

local getTarget
local snapTarget, snapUntil = nil, 0
local syncFovVis = function() fovCircle.Visible = aim.on and aim.showFov end

local MODES = {"Snap", "Suivi"}
local modeBtn
local function setMode(m)
    aim.mode = m
    if modeBtn then modeBtn.Text = "Mode : " .. m end
    notify("Mode : " .. m)
end
modeBtn = makeButton(pAim, "Mode : Snap", function()
    local i = table.find(MODES, aim.mode) or 1
    setMode(MODES[(i % #MODES) + 1])
end)

local PARTS = {"Auto", "Tête", "Torse", "Le plus proche"}
local partBtn
partBtn = makeButton(pAim, "Zone visée : Auto", function()
    local i = table.find(PARTS, aim.part) or 1
    aim.part = PARTS[(i % #PARTS) + 1]
    partBtn.Text = "Zone visée : " .. aim.part
end)

local PRIOS = {"Angle", "Distance"}
local prioBtn
prioBtn = makeButton(pAim, "Priorité : Angle", function()
    local i = table.find(PRIOS, aim.priority) or 1
    aim.priority = PRIOS[(i % #PRIOS) + 1]
    prioBtn.Text = "Priorité : " .. aim.priority
end)

makeToggle(pAim, "Snap au tir (même sans viser)", true, function(v) aim.shotSnap = v end)
makeToggle(pAim, "Tuer si le tir échoue", true, function(v) aim.shotKill = v end)
makeSlider(pAim, "Tirs par clic", 1, 6, 3, function(v) aim.shotShots = v end)
makeSlider(pAim, "Cône de recherche (0 = partout)", 0, 180, 0, function(v) aim.shotFov = v end)

makeTitle(pAim, "Réglages")
makeToggle(pAim, "Aimbot", false, function(v)
    aim.on = v
    hud.Visible = v
    dot.Visible = v
    syncFovVis()
    if not v then hud.Text = ""; inj = nil; snapTarget = nil; snapUntil = 0; setScriptable(false) end
    notify(v and "Aimbot ON" or "Aimbot OFF")
end)
makeToggle(pAim, "Viser seulement en maintien", false, function(v) aim.holdMode = v end)
makeToggle(pAim, "Auto shoot", true, function(v) aim.autoshoot = v end)
makeToggle(pAim, "Verrouiller la souris", true, function(v) aim.lockMouse = v end)
makeToggle(pAim, "Snap touche Q", true, function(v) aim.keySnap = v end)
makeToggle(pAim, "Snap au clic droit", false, function(v) aim.rightClick = v end)
makeToggle(pAim, "Ignorer les coéquipiers", false, function(v) aim.team = v end)
makeToggle(pAim, "Exiger une ligne de vue", true, function(v) aim.walls = v end)
makeToggle(pAim, "Ignorer ForceField", true, function(v) aim.ff = v end)
makeToggle(pAim, "Ignorer les morts / à terre", true, function(v) aim.stateFilter = v end)
makeToggle(pAim, "Afficher le cercle", true, function(v) aim.showFov = v; syncFovVis() end)

makeSlider(pAim, "Champ de visée (deg)", 2, 180, 180, function(v) aim.fovDeg = v end)
makeSlider(pAim, "Écart entre les tirs (ms)", 10, 300, 60, function(v) aim.shotGap = v / 1000 end)
makeSlider(pAim, "Maintien (ms)", 0, 600, 220, function(v) aim.holdMs = v end)
makeSlider(pAim, "Prédiction", 0, 300, 100, function(v) aim.predict = v / 100 end)
makeSlider(pAim, "Vitesse projectile", 50, 3000, 500, function(v) aim.projSpeed = v end)
makeSlider(pAim, "Compensation gravité", 0, 300, 0, function(v) aim.gravity = v / 10 end)
makeSlider(pAim, "Décalage tête", 0, 40, 0, function(v) aim.headOffset = v / 20 end)
makeSlider(pAim, "Distance max", 100, 5000, 1500, function(v) aim.maxDist = v end)
makeSlider(pAim, "Maintien de la cible (s)", 0, 200, 60, function(v) aim.stick = v / 100 end)
makeSlider(pAim, "Délai de changement (ms)", 0, 800, 250, function(v) aim.switchDelay = v / 1000 end)
makeSlider(pAim, "Douceur du suivi", 0, 100, 14, function(v) aim.smooth = v end)
makeSlider(pAim, "Zone morte (px)", 0, 40, 4, function(v) aim.deadzone = v / 10 end)
makeSlider(pAim, "Taux de touche (%)", 40, 100, 100, function(v) aim.hitChance = v end)
makeSlider(pAim, "Humanisation (px)", 0, 40, 0, function(v) aim.humanize = v / 10 end)
makeSlider(pAim, "Temps de réaction (ms)", 0, 400, 0, function(v) aim.reaction = v / 1000 end)

makeButton(pAim, "Diagnostic", function()
    local parts = {}
    for k, v in pairs(Kill.stats) do parts[#parts+1] = k .. ":" .. v end
    notify(string.format("hook:%s remote:%s mobile:%s mmr:%s | %s",
        tostring(hookOK), tostring(cap.remote ~= nil), tostring(isMobile),
        tostring(mouseRel ~= nil), table.concat(parts, " ")))
end)
makeLabel(pAim, "Snap au tir : chaque clic recale le réticule sur le joueur le plus proche et le tue, même sans viser. Cône à 0 = partout sur la map.")

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function isVisible(part)
    local cam = Workspace.CurrentCamera
    local c = char()
    rayParams.FilterDescendantsInstances = {cam, c or cam}
    local origin = cam.CFrame.Position
    local hit = Workspace:Raycast(origin, part.Position - origin, rayParams)
    if not hit then return true end
    if (hit.Position - origin).Magnitude < 5 then return true end
    return hit.Instance:IsDescendantOf(part.Parent)
end

local CANDIDATES = {
    Auto = {"Head","UpperTorso","Torso","HumanoidRootPart"}, ["Tête"] = {"Head"},
    Torse = {"UpperTorso","Torso"}, ["Le plus proche"] = {"Head","UpperTorso","Torso","HumanoidRootPart"},
}
local function aimPoint(plr)
    local c = plr.Character
    if not c then return nil end
    local order = CANDIDATES[aim.part] or CANDIDATES.Auto
    local parts = {}
    for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then parts[d.Name] = d end end
    local found = {}
    for _, name in ipairs(order) do if parts[name] then found[#found+1] = parts[name] end end
    if #found == 0 then
        local h = c:FindFirstChildOfClass("Humanoid")
        if h and h.RootPart then found[1] = h.RootPart end
    end
    if #found == 0 then return nil end
    if aim.part == "Le plus proche" then
        local camPos = Workspace.CurrentCamera.CFrame.Position
        local best, bestD
        for _, p in ipairs(found) do
            local d = (p.Position - camPos).Magnitude
            if not bestD or d < bestD then best, bestD = p, d end
        end
        return best
    end
    for _, p in ipairs(found) do if not aim.walls or isVisible(p) then return p end end
    return found[1]
end

local function predictPos(part)
    local pos = part.Position + Vector3.new(0, aim.headOffset, 0)
    if aim.predict <= 0 and aim.gravity <= 0 then return pos end
    local dist = (pos - Workspace.CurrentCamera.CFrame.Position).Magnitude
    local ping = 0
    pcall(function() ping = LP:GetNetworkPing() end)
    local t = (dist / aim.projSpeed) * aim.predict + ping
    pos = pos + part.AssemblyLinearVelocity * t
    if aim.gravity > 0 then pos = pos + Vector3.new(0, 0.5 * aim.gravity * t * t, 0) end
    return pos
end

local function validTarget(plr)
    local c = plr.Character
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    if not h or h.Health <= 0 then return false end
    if aim.stateFilter then
        local st = h:GetState()
        if st == Enum.HumanoidStateType.Dead or st == Enum.HumanoidStateType.FallingDown then return false end
    end
    if aim.team and sameTeam(plr) then return false end
    if aim.ff and c:FindFirstChildOfClass("ForceField") then return false end
    local r = h.RootPart or c:FindFirstChild("HumanoidRootPart")
    if not r then return false end
    local mine = hrp()
    if mine and (r.Position - mine.Position).Magnitude > aim.maxDist then return false end
    return true
end

local function angleOf(pos)
    local cam = Workspace.CurrentCamera
    local dir = pos - cam.CFrame.Position
    if dir.Magnitude < 0.01 then return 0 end
    return math.deg(math.acos(math.clamp(cam.CFrame.LookVector:Dot(dir.Unit), -1, 1)))
end

local function fovRadiusPx(cam, vp)
    return math.clamp(math.tan(math.rad(aim.fovDeg)) / math.tan(math.rad(cam.FieldOfView / 2)) * (vp.Y / 2), 4, 6000)
end

local locked, lockedAt, switchAt, lostAt = nil, 0, 0, 0

function getTarget(ignoreFov)
    local now = os.clock()
    local cam = Workspace.CurrentCamera
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local radius = fovRadiusPx(cam, vp)
    local best, bestScore
    local function consider(plr)
        if not validTarget(plr) then return end
        local part = aimPoint(plr)
        if not part then return end
        local pos = predictPos(part)
        local dist = (pos - cam.CFrame.Position).Magnitude
        local ang = angleOf(pos)
        if not ignoreFov then
            local sp = cam:WorldToViewportPoint(pos)
            if (Vector2.new(sp.X, sp.Y) - center).Magnitude > radius then return end
        end
        local score
        if aim.priority == "Distance" then score = dist * 0.01 + ang * 0.05
        else score = ang + dist * 0.002 end
        if plr == locked then score = score * 0.45 end
        if not bestScore or score < bestScore then
            bestScore = score
            best = {plr = plr, part = part, pos = pos, ang = ang}
        end
    end
    if locked and locked.Parent and validTarget(locked) and (now - switchAt) < aim.stick then
        consider(locked)
        if best then lockedAt = now; return best end
    end
    if locked and (now - lostAt) < aim.switchDelay then return nil end
    for _, plr in ipairs(allPlayers()) do consider(plr) end
    if best then
        if locked ~= best.plr then switchAt = now end
        locked = best.plr; lockedAt = now
    elseif locked and (now - lockedAt) > 0.5 then
        lostAt = now; locked = nil
    end
    return best
end

local function applySnap(pos, alpha)
    local cam = Workspace.CurrentCamera
    local vp = cam.ViewportSize
    local sp = cam:WorldToViewportPoint(pos)
    local dx, dy = sp.X - vp.X / 2, sp.Y - vp.Y / 2
    if aim.deadzone > 0 and math.abs(dx) < aim.deadzone and math.abs(dy) < aim.deadzone then return end
    if alpha then dx, dy = dx * alpha, dy * alpha end
    if aim.humanize > 0 then
        dx += (math.random() - 0.5) * aim.humanize
        dy += (math.random() - 0.5) * aim.humanize
    end
    injectDelta(dx, dy, pos)
end

local lastShot = 0
local function shootTarget(plr, part)
    if aim.reaction > 0 then task.wait(aim.reaction) end
    if part and part.Parent then applySnap(predictPos(part)) end
    for _ = 1, math.max(aim.shots, 1) do
        if math.random(100) <= aim.hitChance then clickNow() end
        task.wait(aim.shotGap)
    end
end

local function snapTo(plr, part)
    snapTarget = {plr = plr, part = part}
    snapUntil = os.clock() + (aim.holdMs / 1000)
    task.spawn(function() shootTarget(plr, part) end)
end

local function snapClick()
    local t = getTarget()
    if not t then t = getTarget(true) end
    if t then snapTo(t.plr, t.part) end
end

local function pickShotTarget()
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local best, bestScore
    local function consider(plr, useFov)
        if not validTarget(plr) then return end
        local part = aimPoint(plr)
        if not part then return end
        local pos = predictPos(part)
        local sp = cam:WorldToViewportPoint(pos)
        if sp.Z <= 0 then return end
        local px = (Vector2.new(sp.X, sp.Y) - center).Magnitude
        if useFov and aim.shotFov > 0 then
            local radius = math.tan(math.rad(aim.shotFov)) / math.tan(math.rad(cam.FieldOfView / 2)) * (vp.Y / 2)
            if px > radius then return end
        end
        local score = px + (pos - cam.CFrame.Position).Magnitude * 0.05
        if not bestScore or score < bestScore then
            bestScore = score
            best = {plr = plr, part = part, pos = pos}
        end
    end
    if aim.shotFov > 0 then
        for _, plr in ipairs(allPlayers()) do consider(plr, true) end
    end
    if not best then
        for _, plr in ipairs(allPlayers()) do consider(plr, false) end
    end
    return best
end

local function killByRemote(plr, shots)
    local c = plr.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if not h then return false end
    local before = h.Health
    for _ = 1, math.max(shots or 1, 1) do
        if not fireLearned(plr) then fireTemplate(plr) end
        task.wait(0.04)
    end
    return waitHurt(h, before, 0.14)
end

local lastShotAt = 0
local function shotAt()
    local now = os.clock()
    if now - lastShotAt < 0.12 then return end
    lastShotAt = now
    local t = pickShotTarget()
    if not t then return end
    local cam = Workspace.CurrentCamera
    local vp = cam.ViewportSize
    local sp = cam:WorldToViewportPoint(t.pos)
    injectDelta(sp.X - vp.X / 2, sp.Y - vp.Y / 2, t.pos)
    local plr = t.plr
    task.spawn(function()
        local dead = killByRemote(plr, aim.shotShots)
        clickNow()
        if not dead and aim.shotKill then
            task.wait(0.05)
            if not killByRemote(plr, aim.shotShots) then
                if state.pushKill then physicalKill(plr) end
            end
        end
    end)
end

local holding = false
keep(UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        if aim.shotSnap then shotAt()
        elseif aim.on and not aim.holdMode then snapClick() end
    elseif input.UserInputType == Enum.UserInputType.MouseButton2 and aim.rightClick then
        if aim.shotSnap then shotAt() else snapClick() end
    end
end))
keep(CAS:BindAction("SQLSnap", function(_, st)
    if st == Enum.UserInputState.Begin then
        if aim.on and aim.keySnap then snapClick() end
        holding = true
    else
        holding = false
    end
    return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.Q))

local lockedByUs = false
RunService:BindToRenderStep("SQLAim", Enum.RenderPriority.Last.Value, function(dt)
    if not aim.on then
        if lockedByUs and UIS.MouseBehavior == Enum.MouseBehavior.LockCenter then
            UIS.MouseBehavior = Enum.MouseBehavior.Default; lockedByUs = false
        end
        return
    end
    local h = hum()
    if not h or h.Health <= 0 then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    if aim.lockMouse and not gui.Enabled and UIS.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
        pcall(function() UIS.MouseBehavior = Enum.MouseBehavior.LockCenter end)
        lockedByUs = true
    elseif (not aim.lockMouse or gui.Enabled) and lockedByUs then
        pcall(function() UIS.MouseBehavior = Enum.MouseBehavior.Default end)
        lockedByUs = false
    end
    local vp = cam.ViewportSize
    local now = os.clock()
    if aim.showFov then
        local rpx = fovRadiusPx(cam, vp)
        fovCircle.Size = UDim2.fromOffset(rpx * 2, rpx * 2)
        fovCircle.Visible = true
    else
        fovCircle.Visible = false
    end
    local active = (not aim.holdMode) or holding
    if aim.mode == "Suivi" then
        if not active then hud.Text = "—"; return end
        local t = getTarget()
        if not t then hud.Text = "—"; return end
        local alpha = 1 - math.exp(-dt * (110 / math.max(aim.smooth, 1)))
        alpha = math.clamp(alpha, 0.01, 1) ^ (1 / math.max(aim.curve, 0.01))
        applySnap(t.pos, alpha)
        if aim.autoshoot and now - lastShot >= aim.shootDelay then
            lastShot = now
            if math.random(100) <= aim.hitChance then clickNow() end
        end
        local hh = t.plr.Character and t.plr.Character:FindFirstChildOfClass("Humanoid")
        hud.Text = string.format("%s | %d st | %d hp", t.plr.Name, distTo(t.plr), hh and math.floor(hh.Health) or 0)
        return
    end
    if aim.autoshoot and snapUntil < now and active then
        local t = getTarget()
        if t then snapTo(t.plr, t.part) end
    end
    if snapUntil > now and snapTarget and snapTarget.part and snapTarget.part.Parent then
        applySnap(predictPos(snapTarget.part))
        hud.Text = string.format("SNAP %s | %d st", snapTarget.plr.Name, distTo(snapTarget.plr))
    else
        hud.Text = "—"
    end
end)

--============================== JOUEURS ============================
local pPlr = addTab("Joueurs", 2)
local plrScroll = new("ScrollingFrame", {Size = UDim2.new(1,0,0,360), BackgroundTransparency = 1,
    BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.stroke}, pPlr)
new("UIListLayout", {Padding = UDim.new(0,5), SortOrder = Enum.SortOrder.LayoutOrder}, plrScroll)
local rows = {}

local function buildRow(plr)
    local row = new("Frame", {Size = UDim2.new(1,-4,0,40), BackgroundColor3 = C.card, BorderSizePixel = 0}, plrScroll)
    corner(row, 10); stroke(row)
    new("TextLabel", {Size = UDim2.new(1,-226,0,16), Position = UDim2.fromOffset(11,5), BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.txt, Text = plr.DisplayName,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, row)
    local info = new("TextLabel", {Size = UDim2.new(1,-226,0,14), Position = UDim2.fromOffset(11,20),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.txtDim,
        Text = "@" .. plr.Name, TextXAlignment = Enum.TextXAlignment.Left}, row)
    local function mini(text, x, col, cb)
        local b = new("TextButton", {Size = UDim2.fromOffset(50,24), Position = UDim2.new(1,x,0.5,-12),
            BackgroundColor3 = col or C.card2, BorderSizePixel = 0, Font = Enum.Font.GothamMedium,
            TextSize = 10, TextColor3 = C.txt, Text = text, AutoButtonColor = false}, row)
        corner(b, 7)
        b.MouseButton1Click:Connect(function() pcall(cb) end)
        return b
    end
    local killB = mini("Kill", -216, C.red, function()
        if killB.Text == "..." then return end
        killB.Text = "..."
        task.spawn(function()
            local res = killPlayer(plr)
            local mark = ({remote="✔", toucher="✔", physique="⇩", fling="~", local="~", deja="·", echec="✘"})[res] or "?"
            killB.Text = mark
            killB.TextColor3 = (mark == "✔") and C.green or (mark == "✘") and C.red or C.gold
            task.delay(1.3, function()
                if killB.Parent then killB.Text = "Kill"; killB.TextColor3 = C.txt end
            end)
        end)
    end)
    mini("Fling", -162, C.gold, function() onTarget(plr); flingPlayer(plr); notify("Fling " .. plr.Name) end)
    mini("←TP", -108, C.card2, function()
        local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        local m = hrp(); if r and m then r.CFrame = m.CFrame + Vector3.new(3,0,0) end
    end)
    mini("TP→", -54, C.card2, function() onTarget(plr) end)
    rows[plr] = {row = row, info = info}
end

local function refreshRows()
    for _, o in pairs(rows) do if o.row then o.row:Destroy() end end
    rows = {}
    for _, plr in ipairs(allPlayers()) do buildRow(plr) end
    plrScroll.CanvasSize = UDim2.new(0,0,0, #allPlayers() * 45)
end
refreshRows()
keep(Players.PlayerAdded:Connect(function() task.wait(0.5) refreshRows() end))
keep(Players.PlayerRemoving:Connect(function(p) task.wait(0.5) rows[p] = nil; refreshRows() end))
keep(task.spawn(function()
    while gui.Parent do
        task.wait(1)
        for plr, o in pairs(rows) do
            if o.info and o.info.Parent and plr.Character then
                o.info.Text = "@" .. plr.Name .. "  ·  " .. distTo(plr) .. " st"
            end
        end
    end
end))

--============================== VISUEL =============================
local pVis = addTab("Visuel", 3)
local espObjs = {}
local function clearEsp()
    for plr, o in pairs(espObjs) do
        pcall(function() o.bb:Destroy() end)
        pcall(function() o.hl:Destroy() end)
        espObjs[plr] = nil
    end
end
local function addEsp(plr)
    local c = plr.Character
    local r = c and c:FindFirstChild("HumanoidRootPart")
    if not r then return end
    local col = CONFIG.EspColor
    if plr.Team then col = plr.Team.TeamColor.Color end
    local bb = new("BillboardGui", {Size = UDim2.fromOffset(180,52), StudsOffset = Vector3.new(0,3.6,0),
        AlwaysOnTop = true, MaxDistance = CONFIG.EspMaxDist}, r)
    new("TextLabel", {Size = UDim2.new(1,0,0,16), BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
        TextSize = 11, TextColor3 = col, TextStrokeTransparency = 0.4, Text = plr.Name}, bb)
    local info = new("TextLabel", {Size = UDim2.new(1,0,0,14), Position = UDim2.new(0,0,0,15),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.txt,
        TextStrokeTransparency = 0.5, Text = "..."}, bb)
    local barBg = new("Frame", {Size = UDim2.new(1,0,0,4), Position = UDim2.new(0,0,0,31),
        BackgroundColor3 = Color3.new(0,0,0), BorderSizePixel = 0}, bb)
    local bar = new("Frame", {Size = UDim2.fromScale(1,1), BackgroundColor3 = C.green, BorderSizePixel = 0}, barBg)
    local hl = new("Highlight", {FillColor = col, FillTransparency = 0.75, OutlineColor = col,
        OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop}, c)
    espObjs[plr] = {bb = bb, hl = hl, info = info, bar = bar}
end
makeToggle(pVis, "ESP", false, function(v)
    state.esp = v
    if not v then clearEsp(); return end
    for _, plr in ipairs(allPlayers()) do addEsp(plr) end
    task.spawn(function()
        while state.esp do
            task.wait(0.25)
            for _, plr in ipairs(allPlayers()) do
                local c = plr.Character
                local hh = c and c:FindFirstChildOfClass("Humanoid")
                if c and c:FindFirstChild("HumanoidRootPart") then
                    if not espObjs[plr] then addEsp(plr) end
                    local o = espObjs[plr]
                    if o then
                        local d = distTo(plr)
                        o.info.Text = (d >= 0 and (d .. " st") or "?") .. (hh and ("  " .. math.floor(hh.Health) .. "hp") or "")
                        if hh then o.bar.Size = UDim2.fromScale(math.clamp(hh.Health / math.max(hh.MaxHealth,1), 0, 1), 1) end
                        o.bb.Enabled = (d < CONFIG.EspMaxDist)
                    end
                end
            end
        end
    end)
end)

local xraySaved = {}
local function isCharPart(p)
    local m = p:FindFirstAncestorOfClass("Model")
    return m ~= nil and Players:GetPlayerFromCharacter(m) ~= nil
end
makeToggle(pVis, "X-Ray", false, function(v)
    state.xray = v
    if v then
        task.spawn(function()
            local n = 0
            for _, d in ipairs(Workspace:GetDescendants()) do
                if not state.xray then break end
                if d:IsA("BasePart") and d.Transparency < 1 and not isCharPart(d) then
                    xraySaved[d] = d.LocalTransparencyModifier
                    d.LocalTransparencyModifier = CONFIG.XrayAlpha
                    n += 1
                end
                if n % 400 == 0 then task.wait() end
            end
        end)
    else
        for part, val in pairs(xraySaved) do pcall(function() part.LocalTransparencyModifier = val end) end
        xraySaved = {}
    end
end)

local fbSaved
makeToggle(pVis, "Fullbright", false, function(v)
    state.fullbright = v
    if v then
        fbSaved = {Lighting.Brightness, Lighting.ClockTime, Lighting.GlobalShadows, Lighting.FogEnd, Lighting.OutdoorAmbient}
        Lighting.Brightness = 3; Lighting.ClockTime = 14; Lighting.GlobalShadows = false
        Lighting.FogEnd = 1e6; Lighting.OutdoorAmbient = Color3.fromRGB(160,160,160)
    elseif fbSaved then
        Lighting.Brightness = fbSaved[1]; Lighting.ClockTime = fbSaved[2]
        Lighting.GlobalShadows = fbSaved[3]; Lighting.FogEnd = fbSaved[4]; Lighting.OutdoorAmbient = fbSaved[5]
    end
end)

local hitboxSaved = {}
makeToggle(pVis, "Hitbox expander", false, function(v)
    state.hitbox = v
    if not v then
        for p, s in pairs(hitboxSaved) do pcall(function() p.Size = s end) end
        hitboxSaved = {}
    end
end)
makeSlider(pVis, "Taille hitbox", 4, 25, 8, function(v) state.hitboxSize = v end)
keep(task.spawn(function()
    while gui.Parent do
        task.wait(0.15)
        if state.hitbox then
            for _, plr in ipairs(allPlayers()) do
                local c = plr.Character
                if c then
                    for _, nm in ipairs({"Head","HumanoidRootPart","UpperTorso","Torso"}) do
                        local p = c:FindFirstChild(nm)
                        if p and p:IsA("BasePart") then
                            if not hitboxSaved[p] then hitboxSaved[p] = p.Size end
                            p.Size = Vector3.new(state.hitboxSize, state.hitboxSize, state.hitboxSize)
                        end
                    end
                end
            end
        end
    end
end))

--============================== TROLL ==============================
local pTroll = addTab("Troll", 4)
makeTitle(pTroll, "Rage")
makeButton(pTroll, "MODE RAGE (tout activer)", function()
    state.killAura = true; state.flingAura = true; state.spin = true
    state.emoteSpam = true; state.chatSpam = true; state.pusher = true
    state.jumpSpam = true; state.soundSpam = true
    local r = hrp(); if r then r.AssemblyAngularVelocity = Vector3.new(0, 30000, 0) end
    notify("RAGE MODE — ça va chauffer")
end, C.red)

makeTitle(pTroll, "Contact")
makeToggle(pTroll, "Kill aura", false, function(v) state.killAura = v end)
makeSlider(pTroll, "Rayon kill aura", 5, 200, 40, function(v) state.killAuraRadius = v end)
makeToggle(pTroll, "Fling aura", false, function(v)
    state.flingAura = v
    local r = hrp()
    if r then r.AssemblyAngularVelocity = v and Vector3.new(0, 30000, 0) or Vector3.zero end
end)
makeSlider(pTroll, "Rayon fling aura", 5, 120, 25, function(v) state.flingAuraRadius = v end)
makeToggle(pTroll, "Pousseur automatique", false, function(v)
    state.pusher = v
    if flyBV then flyBV.MaxForce = v and Vector3.zero or Vector3.new(1e6,1e6,1e6) end
end)
makeSlider(pTroll, "Rayon pousseur", 5, 200, 45, function(v) state.pusherRadius = v end)
makeSlider(pTroll, "Force de poussée", 120, 700, 320, function(v) state.pushForce = v end)
makeButton(pTroll, "POUSSER TOUT LE MONDE DANS LE VIDE", function()
    task.spawn(function()
        for _, plr in ipairs(allPlayers()) do physicalKill(plr); task.wait(0.1) end
    end)
    notify("Poussée générale")
end, C.red)
makeButton(pTroll, "FLING TOUT LE MONDE", function()
    task.spawn(function()
        for _, plr in ipairs(allPlayers()) do
            if onTarget(plr) then task.wait(0.06); flingPlayer(plr); task.wait(0.28) end
        end
    end)
    notify("Fling all lancé")
end, C.gold)

makeToggle(pTroll, "Aspirateur (aimant)", false, function(v) state.vacuum = v end)
makeToggle(pTroll, "Éjection vers le haut", false, function(v) state.launchAll = v end)
makeToggle(pTroll, "Pile humaine", false, function(v) state.pile = v end)
makeToggle(pTroll, "Orbite autour des joueurs", false, function(v) state.orbit = v end)
makeSlider(pTroll, "Rayon orbite", 4, 60, 12, function(v) state.orbitRadius = v end)

makeTitle(pTroll, "Déplacement")
makeToggle(pTroll, "TP roulette", false, function(v) state.roulette = v end)
makeSlider(pTroll, "Intervalle roulette (ms)", 300, 5000, 1200, function(v) state.rouletteDelay = v / 1000 end)
makeToggle(pTroll, "TP aléatoire de tous", false, function(v) state.randomTp = v end)
makeButton(pTroll, "TP tout le monde sur moi", function()
    local m = hrp(); if not m then return end
    local i = 0
    for _, plr in ipairs(allPlayers()) do
        local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        if r then
            i += 1
            r.CFrame = m.CFrame * CFrame.new(math.cos(i) * 4, 0, math.sin(i) * 4)
        end
    end
    notify(#allPlayers() .. " joueurs amenés")
end)

makeTitle(pTroll, "Chat")
local spamText = "SQL panel|avouez que vous êtes nuls|c'est trop facile|allez on se bouge|skill issue"
makeTextBox(pTroll, "Messages séparés par |", spamText, function(t) if t ~= "" then spamText = t end end)
makeSlider(pTroll, "Intervalle chat (ms)", 300, 4000, 700, function(v) state.chatDelay = v / 1000 end)
local function chatSend(msg)
    local ev = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
    local say = ev and ev:FindFirstChild("SayMessageRequest")
    if say then pcall(function() say:FireServer(msg, "All") end); return true end
    return false
end
makeToggle(pTroll, "Chat spam", false, function(v)
    state.chatSpam = v
    if v and not chatSend("test") then notify("Chat non standard ici", true) end
end)

makeTitle(pTroll, "Apparence")
makeToggle(pTroll, "Spin", false, function(v)
    state.spin = v
    local r = hrp()
    if not v and r then r.AssemblyAngularVelocity = Vector3.zero end
end)
makeToggle(pTroll, "Vibration", false, function(v) state.jitter = v end)
makeToggle(pTroll, "Spam animation", false, function(v) state.emoteSpam = v end)
makeToggle(pTroll, "Spam s'asseoir", false, function(v) state.sitSpam = v end)
makeToggle(pTroll, "Spam saut", false, function(v) state.jumpSpam = v end)
makeToggle(pTroll, "Spam son", false, function(v)
    state.soundSpam = v
    if not v then
        local s = SoundService:FindFirstChild("SQLSpam")
        if s then s:Destroy() end
    end
end)
makeToggle(pTroll, "Me figer (anchor)", false, function(v)
    state.freeze = v
    local r = hrp(); if r then r.Anchored = v end
end)

keep(task.spawn(function()
    while gui.Parent do
        task.wait(0.12)
        local mine = hrp()
        if mine then
            if state.killAura then
                for _, plr in ipairs(allPlayers()) do
                    local c = plr.Character
                    local r = c and c:FindFirstChild("HumanoidRootPart")
                    local hh = c and c:FindFirstChildOfClass("Humanoid")
                    if r and hh and hh.Health > 0 and (r.Position - mine.Position).Magnitude <= state.killAuraRadius then
                        if not (aim.team and sameTeam(plr)) and not fireLearned(plr) and state.pushKill then rushOnce(plr) end
                    end
                end
            end
            if state.flingAura then
                mine.AssemblyAngularVelocity = Vector3.new(0, 30000, 0)
                local best, bestD
                for _, plr in ipairs(allPlayers()) do
                    local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                    if r then
                        local d = (r.Position - mine.Position).Magnitude
                        if d <= state.flingAuraRadius and (not bestD or d < bestD) then best, bestD = r, d end
                    end
                end
                if best then mine.AssemblyLinearVelocity = (best.Position - mine.Position).Unit * 200 + Vector3.new(0, 40, 0) end
            end
            if state.pusher then
                local best, bestD
                for _, plr in ipairs(allPlayers()) do
                    local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                    if r then
                        local d = (r.Position - mine.Position).Magnitude
                        if d <= state.pusherRadius and (not bestD or d < bestD) then best, bestD = r, d end
                    end
                end
                if best then
                    mine.CanCollide = true
                    mine.CFrame = CFrame.new(best.Position)
                    local dir = Vector3.new(math.random(-100,100), 0, math.random(-100,100))
                    if dir.Magnitude < 0.5 then dir = Vector3.new(1,0,0) end
                    mine.AssemblyLinearVelocity = dir.Unit * pushForce() + Vector3.new(0, 120, 0)
                    mine.AssemblyAngularVelocity = Vector3.new(0, 70000, 0)
                end
            end
            if state.vacuum then
                local i = 0
                for _, plr in ipairs(allPlayers()) do
                    local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                    if r and (r.Position - mine.Position).Magnitude <= 60 then
                        i += 1
                        r.CFrame = mine.CFrame * CFrame.new(math.cos(i * 2) * 3, 0, math.sin(i * 2) * 3)
                    end
                end
            end
            if state.launchAll then
                for _, plr in ipairs(allPlayers()) do
                    local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                    if r and (r.Position - mine.Position).Magnitude <= 70 then
                        mine.CFrame = CFrame.new(r.Position)
                        mine.AssemblyLinearVelocity = Vector3.new(0, 500, 0)
                        mine.AssemblyAngularVelocity = Vector3.new(0, 50000, 0)
                    end
                end
            end
            if state.pile then
                local i = 0
                for _, plr in ipairs(allPlayers()) do
                    local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                    if r then i += 1; r.CFrame = mine.CFrame * CFrame.new(math.cos(i) * 1.4, i * 0.4, math.sin(i) * 1.4) end
                end
            end
            if state.orbit then
                local target = nil
                for _, plr in ipairs(allPlayers()) do
                    if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then target = plr; break end
                end
                local r = target and target.Character:FindFirstChild("HumanoidRootPart")
                if r then
                    local a = os.clock() * 4
                    mine.CFrame = CFrame.new(r.Position + Vector3.new(math.cos(a) * state.orbitRadius, 3, math.sin(a) * state.orbitRadius))
                    mine.AssemblyAngularVelocity = Vector3.new(0, 40000, 0)
                end
            end
        end
    end
end))

keep(task.spawn(function()
    local packs = {
        {616163682,616164209,616165030,616166028,616165531},
        {656118852,656117878,656121766,656114359,656115278},
        {616006778,616008087,616013216,616010382,616008936},
        {1083218792,1083173871,1083455352,1083219259,1083219508},
        {891621366,891633237,891627525,891617692,891640476},
    }
    local active = {}
    while gui.Parent do
        task.wait(0.3)
        local h = hum()
        if state.emoteSpam and h then
            local animator = h:FindFirstChildOfClass("Animator")
            if animator then
                for _, t in ipairs(active) do pcall(function() t:Stop(); t:Destroy() end) end
                active = {}
                local ids = packs[math.random(#packs)]
                for _, id in ipairs(ids) do
                    local a = Instance.new("Animation"); a.AnimationId = "rbxassetid://" .. id
                    local ok, t = pcall(function() return animator:LoadAnimation(a) end)
                    if ok and t then t.Looped = true; t:Play(); active[#active+1] = t end
                end
            end
        elseif not state.emoteSpam and #active > 0 then
            for _, t in ipairs(active) do pcall(function() t:Stop(); t:Destroy() end) end
            active = {}
        end
    end
end))

keep(task.spawn(function()
    while gui.Parent do
        task.wait(state.chatDelay or 0.7)
        if state.chatSpam then
            local pool = {}
            for m in string.gmatch(spamText, "[^|]+") do pool[#pool+1] = m end
            if #pool > 0 then chatSend(pool[math.random(#pool)]) end
        end
    end
end))

keep(task.spawn(function()
    while gui.Parent do
        task.wait(0.22)
        if state.sitSpam then
            local h = hum(); if h then h.Sit = not h.Sit end
        end
    end
end))

keep(task.spawn(function()
    while gui.Parent do
        task.wait(0.18)
        if state.jumpSpam then
            local h = hum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end
end))

keep(task.spawn(function()
    while gui.Parent do
        task.wait(state.rouletteDelay or 1.2)
        if state.roulette then
            local list = allPlayers()
            if #list > 0 then onTarget(list[math.random(#list)]) end
        end
        if state.randomTp then
            local m = hrp()
            if m then m.CFrame = m.CFrame * CFrame.new(math.random(-60,60), math.random(0,25), math.random(-60,60)) end
        end
    end
end))

keep(RunService.RenderStepped:Connect(function()
    if not state.jitter then return end
    local r = hrp(); if not r then return end
    r.CFrame = r.CFrame * CFrame.new((math.random()-0.5)*0.9, (math.random()-0.5)*0.5, (math.random()-0.5)*0.9)
end))

keep(task.spawn(function()
    while gui.Parent do
        task.wait(0.4)
        local s = SoundService:FindFirstChild("SQLSpam")
        if state.soundSpam then
            if not s then
                s = Instance.new("Sound", SoundService)
                s.Name = "SQLSpam"
                s.SoundId = "rbxassetid://9046863572"
                s.Looped = true
                s.Volume = 0.6
                pcall(function() s:Play() end)
            end
        elseif s then
            s:Destroy()
        end
    end
end))

--============================= RÉGLAGES ============================
local pSet = addTab("Réglages", 5)
makeTitle(pSet, "Personnage")
makeSlider(pSet, "Vitesse de marche", 1, 400, 16, function(v) local h = hum(); if h then h.WalkSpeed = v end end)
makeSlider(pSet, "Puissance de saut", 20, 400, 50, function(v)
    local h = hum(); if h then h.UseJumpPower = true; h.JumpPower = v end
end)
makeToggle(pSet, "Saut infini", false, function(v) state.infJump = v end)
keep(UIS.JumpRequest:Connect(function()
    if state.infJump then local h = hum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end
end))
makeSlider(pSet, "Vitesse de fly", 10, 500, 60, function(v) state.flySpeed = v end)
makeToggle(pSet, "Anti-AFK", true, function() end)
keep(LP.Idled:Connect(function()
    pcall(function()
        VIM:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
        VIM:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
    end)
end))

makeTitle(pSet, "Remote de dégâts")
makeToggle(pSet, "Hook de dégâts", true, function(v) cap.on = v end)
makeSlider(pSet, "Dégâts envoyés", 100, 10000000, 1000000, function(v) DMG = v end)
makeButton(pSet, "Rescanner les remotes", function()
    Kill.list = nil; Kill.bad = {}; Kill.learned = nil
    notify("Rescan : " .. #discover())
end)

makeTitle(pSet, "Animations")
local ANIM_PACKS = {
    {"Zombie", {616163682,616164209,616165030,616166028,616165531}},
    {"Ninja", {656118852,656117878,656121766,656114359,656115278}},
    {"Robot", {616006778,616008087,616013216,616010382,616008936}},
    {"Mage", {707742639,707743089,707743145,707743291,707743337}},
    {"Werewolf", {1083218792,1083173871,1083455352,1083219259,1083219508}},
    {"Levitation", {1092114403,1092114923,1092115259,1092115395,1092115545}},
    {"Astronaut", {891621366,891633237,891627525,891617692,891640476}},
    {"Pirate", {750781025,750782847,750783087,750782125,750781639}},
    {"Cartoony", {507766666,507777826,507767714,507765000,507767968}},
    {"Toy", {782841498,782845736,782842708,782843345,782844242}},
}
local currentAnims = {}
local function stopAnims()
    for _, t in ipairs(currentAnims) do pcall(function() t:Stop(); t:Destroy() end) end
    currentAnims = {}
end
local function playPack(name, ids)
    stopAnims()
    local h = hum(); if not h then return end
    local animator = h:FindFirstChildOfClass("Animator"); if not animator then return end
    for _, id in ipairs(ids) do
        local a = Instance.new("Animation"); a.AnimationId = "rbxassetid://" .. id
        local ok, t = pcall(function() return animator:LoadAnimation(a) end)
        if ok and t then t.Looped = true; t:Play(); currentAnims[#currentAnims+1] = t end
    end
    notify("Pack : " .. name)
end
local animGrid = new("Frame", {Size = UDim2.new(1,0,0,160), BackgroundTransparency = 1}, pSet)
new("UIGridLayout", {CellSize = UDim2.fromOffset(96,26), CellPadding = UDim2.fromOffset(5,5)}, animGrid)
for _, pack in ipairs(ANIM_PACKS) do makeButton(animGrid, pack[1], function() playPack(pack[1], pack[2]) end) end

makeTitle(pSet, "Divers")
makeButton(pSet, "Fix Voice Chat", function()
    local vcs = game:FindService("VoiceChatService")
    if vcs then pcall(function() vcs.EnableDefaultVoice = true end); pcall(function() vcs:JoinVoice() end) end
    notify("VoiceChat relancé")
end)
makeButton(pSet, "TP base staff", function()
    local r = hrp(); if r then r.CFrame = CONFIG.StaffBaseCFrame + Vector3.new(0,3,0) end
end)
makeButton(pSet, "Vérifier les modos", function()
    local found = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        local n = plr.Name:lower()
        for _, k in ipairs(CONFIG.StaffKeywords) do
            if n:find(k, 1, true) then found[#found+1] = plr.Name; break end
        end
    end
    notify(#found == 0 and "Aucun modérateur" or ("Modos : " .. table.concat(found, ", ")), #found == 0)
end)
makeButton(pSet, "Copier le JobId", function()
    pcall(function() setclipboard(tostring(game.JobId)) end); notify("JobId copié")
end)
makeButton(pSet, "Infinity Yield", function()
    local ok = pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))() end)
    notify(ok and "IY chargé" or "Échec IY", not ok)
end)

end)
--======================= FIN CONSTRUCTION UI =======================

if not okBuild then
    notify("Erreur de construction : " .. tostring(err), true)
    warn("[SQL] build error: " .. tostring(err))
end

--============================= STARTUP =============================
setMenu(true)
local firstTab = tabBtns["Accueil"]
if firstTab then
    firstTab.BackgroundColor3 = C.card
    firstTab.TextColor3 = C.txt
    tabBars["Accueil"].Visible = true
end
local firstPage = pages["Accueil"]
if firstPage then firstPage.Visible = true end

CAS:BindActionAtPriority("SQLToggle", function(_, st)
    if st == Enum.UserInputState.Begin then
        setMenu(not menuOpen)
        return Enum.ContextActionResult.Sink
    end
    return Enum.ContextActionResult.Pass
end, false, 3000, Enum.KeyCode.F2)

keep(task.spawn(function()
    while true do
        task.wait(1)
        if gui and not gui.Parent then
            pcall(function() gui.Parent = game:GetService("CoreGui") end)
            if not gui.Parent then pcall(function() gui.Parent = LP:WaitForChild("PlayerGui", 5) end) end
        end
    end
end))

LP.CharacterAdded:Connect(function(c)
    c:WaitForChild("Humanoid")
    task.wait(0.6)
    scriptableActive = false
    if state.fly and stopFly and startFly then stopFly(); task.wait(0.1); startFly() end
    if state.invisible and applyInvis then invSaved = {}; applyInvis() end
    if state.god and godApply then godApply() end
    if state.freeze then local r = hrp(); if r then r.Anchored = true end end
end)

notify("SQL Panel build 17 — F2 ouvre / ferme")
print("[SQL Panel] build 17")
