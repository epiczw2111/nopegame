local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")

local lp = Players.LocalPlayer
local env = getgenv and getgenv() or _G

local conns = {}
local restoreAntiLagEffects
if env.GreyguyhubCleanup then
    pcall(env.GreyguyhubCleanup)
end
env.GreyguyhubCleanup = function()
    env.AstralFarmEnabled = false
    for _, c in ipairs(conns) do
        pcall(function()
            c:Disconnect()
        end)
    end
    conns = {}
    pcall(function()
        RunService:UnbindFromRenderStep("GGHAim")
    end)
    pcall(function()
        lp.CameraMode = Enum.CameraMode.Classic
    end)
    pcall(function()
        local c = lp.Character
        local h = c and c:FindFirstChildOfClass("Humanoid")
        if h then
            h.PlatformStand = false
        end
    end)
    if restoreAntiLagEffects then pcall(restoreAntiLagEffects) end
end

local cfg = {
    title = "Grey Guy Hub",
    version = "1.2",
    astralMap = "bp",
    center = Vector3.new(0, 0, 0),
    radius = 360,
    height = 50,
    fallbackY = 150,
    speed = 42,
    steps = 16,
    offsets = {0, 120, 240, 360, 480},
    tInterval = 30.5,
    ffCooldown = 30.5,
    ffMaxLife = 25,
    doomExtraHeight = 75,
    doomRadiusExtra = 120,
    hover = {enabled = true, height = 380, max = 1500, step = 150, follow = 8, radius = 800, speed = 38},
    qInterval = 15.05,
    qDelay = 0.1,
    slideCooldown = 3.05,
    recoverTimeout = 35,
    minHp = 4555,
    dodgeRadius = 110,
    dodgeSafe = 200,
    dodgeSpeed = 12,
    moveCooldown = 0.3,
    urgentCooldown = 0.1,
    maxThreats = 40,
    bossMaxRadius = 90,
    bossTpSpeed = 300,
    bossDownDelay = 35,
    orbRadius = 300,
    orbSafe = 60,
    orbLife = 15,
    orbSpawnRange = 250,
    orbMinSize = 6,
    orbMinSpeed = 15,
    orbMinGrowth = 20,
    orbLead = 0.6,
    hazardMinSize = 45,
    hazardMargin = 30,
    hazardMarginY = 8,
    hazardLife = 90,
    hazardMax = 40,
    hazardGrace = 8,
    morphDelay = 3,
    fullRestartDelay = 10,
    autoRestart = true,
    morphAfterBoss = false,
    groundMaxRise = 25,
    groundMaxDrop = 40,
    deathGrace = 6,
    missingTimeout = 3,
    maxTouch = 100000,
    chatGuiFallback = true,
    avoid = {
        {match = {"astral doom bringer", "astral doombringer"}, keep = 640, danger = 360, main = true, label = "Doombringer"},
        {match = {"astral templar"}, keep = 240, danger = 130, label = "Templar"},
    },
    lure = {
        modes = {},
        match = {"ultra g-box", "ultra g box", "ultra gbox", "g-box"},
        radius = 385,
    },
    blaster = {key = Enum.KeyCode.Y, interval = 0.6},
    ffBreakWords = {"destroy", "broke", "broken", "shatter", "depleted", "down", "gone"},
    gun = {
        shotCooldown = 0.5,
        shotgun = {pattern = "aerial", remote = true, click = false, activate = false},
    },
    win = {
        lobbyPrompt = "defauly",
        className = "Saw",
        toolName = "saw",
        redoDelay = 15,
        attackInterval = 0.1,
        clickInterval = 0.25,
        click = true,
        escapeHold = 1.2,
        boss = {
            truestart = {match = {"g-box", "gbox", "g box"}, exclude = {"upgraded"}},
            start = {match = {"upgraded g-box", "upgraded gbox", "upgraded g box"}},
        },
    },
}

local ignoreRoots = {
    Fprojs = true,
    GamepassCharacterData = true,
    Elites = true,
}

local st = {
    mode = nil,
    run = 0,
    orbiting = false,
    angle = 0,
    off = 0,
    offSm = 0,
    y = cfg.fallbackY,
    height = cfg.height,
    ground = 0,
    targetY = cfg.fallbackY,
    groundCheck = 0,
    groundOdd = 0,
    lastT = 0,
    lastQ = 0,
    holdUntil = 0,
    lastMove = 0,
    hum = nil,
    hp = math.huge,
    avoiders = {},
    avMap = {},
    avScan = 0,
    bossSeen = false,
    resumeAt = 0,
    touchParts = {},
    touchScan = 0,
    touchCursor = 1,
    touchProcessAt = 0,
    antiLag = false,
    antiLagExtreme = false,
    lagSamples = 0,
    lastLagSample = 0,
    lastDitchAt = -100,
    orbs = {},
    orbCount = 0,
    hazards = {},
    hazardCount = 0,
    hazardFrom = 0,
    prune = 0,
    center = cfg.center,
    rad = cfg.radius,
    base = 0,
    charRef = nil,
    orbitStart = 0,
    missingSince = nil,
    lureModel = nil,
    lureScan = 0,
    lastShot = 0,
    lastBlaster = 0,
    ffFlag = false,
    bonus = 0,
    hoverPos = nil,
    hoverExtra = 0,
    hoverStep = 0,
    hoverAngle = 0,
    lastSlide = -100,
    deaths = 0,
    sessionStart = 0,
    borrowedUiAt = 0,
    recovering = false,
    recoverStart = 0,
    recoverPick = false,
    ffReady = false,
    lastChatKey = "",
    lastChatAt = 0,
    winMode = "truestart",
    win = {
        boss = nil,
        target = nil,
        scanAt = 0,
        lastAct = 0,
        lastClick = 0,
        noclipAt = 0,
        bossSeen = false,
        doneAt = nil,
        escapePos = nil,
        escapeUntil = 0,
        escapeFrom = 0,
        tool = nil,
        toolAt = 0,
        noclipChar = nil,
        noclipParts = {},
        movingScanAt = 0,
        movingThreats = {},
    },
}

local winEntry = {match = {}, keep = 0, danger = 0, label = "G-Box"}

local function isFinal(name)
    local set = cfg.win.boss[st.winMode]
    if not set then
        return false
    end
    local n = name:lower()
    for _, m in ipairs(set.match) do
        if n:find(m, 1, true) then
            for _, x in ipairs(set.exclude or {}) do
                if n:find(x, 1, true) then
                    return false
                end
            end
            return true
        end
    end
    return false
end

local setMode

local parentGui
if gethui then
    local ok, ui = pcall(gethui)
    if ok and ui then
        parentGui = ui
    end
end
if not parentGui then
    local ok = pcall(function()
        local f = Instance.new("Folder")
        f.Parent = CoreGui
        f:Destroy()
    end)
    parentGui = ok and CoreGui or lp:WaitForChild("PlayerGui")
end

for _, name in ipairs({"GreyHubUI", "GreyguyhubUI", "GreyGuyHubUI"}) do
    local old = parentGui:FindFirstChild(name)
    if old then
        old:Destroy()
    end
end

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function skin(obj, radius, rot)
    make("UICorner", {CornerRadius = UDim.new(0, radius)}, obj)
    if rot then
        obj.BackgroundColor3 = Color3.new(1, 1, 1)
        make("UIGradient", {
            Rotation = rot,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(70, 74, 80)),
                ColorSequenceKeypoint.new(0.45, Color3.fromRGB(145, 152, 162)),
                ColorSequenceKeypoint.new(0.55, Color3.fromRGB(185, 192, 202)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 64, 70)),
            }),
        }, obj)
        make("UIStroke", {
            Color = Color3.fromRGB(205, 212, 222),
            Thickness = 1.2,
            Transparency = 0.25,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, obj)
    end
end

local function draggable(obj)
    local dragging, dragInput, dragStart, startPos
    obj.InputBegan:Connect(function(input)
        local t = input.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = obj.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    obj.InputChanged:Connect(function(input)
        local t = input.UserInputType
        if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    conns[#conns + 1] = UIS.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local d = input.Position - dragStart
            obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

local gui = make("ScreenGui", {
    Name = "GreyGuyHubUI",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parentGui)

local mini = make("TextButton", {
    Size = UDim2.new(0, 60, 0, 34),
    Position = UDim2.new(0, 20, 0.5, -17),
    Text = "GGH",
    Font = Enum.Font.GothamBlack,
    TextSize = 13,
    TextColor3 = Color3.fromRGB(245, 248, 252),
    AutoButtonColor = false,
    Visible = false,
}, gui)
skin(mini, 8, 45)
draggable(mini)

local main = make("Frame", {
    Size = UDim2.new(0, 380, 0, 390),
    Position = UDim2.new(0.5, -190, 0.5, -195),
}, gui)
skin(main, 10, 35)
draggable(main)

local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = Color3.fromRGB(38, 40, 44),
    BackgroundTransparency = 0.2,
    BorderSizePixel = 0,
}, main)
skin(top, 10)

make("TextLabel", {
    Size = UDim2.new(1, -50, 1, 0),
    Position = UDim2.new(0, 15, 0, 0),
    BackgroundTransparency = 1,
    Text = cfg.title .. " " .. cfg.version,
    Font = Enum.Font.GothamBlack,
    TextSize = 18,
    TextColor3 = Color3.fromRGB(240, 244, 250),
    TextXAlignment = Enum.TextXAlignment.Left,
}, top)

local close = make("TextButton", {
    Size = UDim2.new(0, 28, 0, 28),
    Position = UDim2.new(1, -34, 0, 5),
    BackgroundColor3 = Color3.fromRGB(55, 58, 64),
    Text = "X",
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = Color3.fromRGB(235, 235, 235),
}, top)
skin(close, 6)

close.MouseButton1Click:Connect(function()
    main.Visible = false
    mini.Visible = true
end)

mini.MouseButton1Click:Connect(function()
    mini.Visible = false
    main.Visible = true
end)

local side = make("Frame", {
    Size = UDim2.new(0, 90, 1, -48),
    Position = UDim2.new(0, 8, 0, 42),
    BackgroundColor3 = Color3.fromRGB(35, 37, 41),
    BackgroundTransparency = 0.35,
}, main)
skin(side, 8)

local tab = make("TextButton", {
    Size = UDim2.new(1, -12, 0, 34),
    Position = UDim2.new(0, 6, 0, 8),
    BackgroundColor3 = Color3.fromRGB(160, 168, 178),
    Text = "Main",
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = Color3.fromRGB(25, 27, 30),
    AutoButtonColor = false,
}, side)
skin(tab, 6)

local content = make("Frame", {
    Size = UDim2.new(1, -112, 1, -48),
    Position = UDim2.new(0, 104, 0, 42),
    BackgroundColor3 = Color3.fromRGB(30, 32, 36),
    BackgroundTransparency = 0.35,
}, main)
skin(content, 8)

local toggles = {}

local function makeToggle(name, text, y)
    local row = make("Frame", {
        Size = UDim2.new(1, -16, 0, 40),
        Position = UDim2.new(0, 8, 0, y),
        BackgroundColor3 = Color3.fromRGB(48, 51, 56),
    }, content)
    skin(row, 7)
    make("TextLabel", {
        Size = UDim2.new(1, -70, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        TextWrapped = true,
        TextColor3 = Color3.fromRGB(235, 240, 245),
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local sw = make("TextButton", {
        Size = UDim2.new(0, 44, 0, 22),
        Position = UDim2.new(1, -54, 0.5, -11),
        BackgroundColor3 = Color3.fromRGB(80, 84, 90),
        Text = "",
        AutoButtonColor = false,
    }, row)
    skin(sw, 11)
    local knob = make("Frame", {
        Size = UDim2.new(0, 18, 0, 18),
        Position = UDim2.new(0, 2, 0.5, -9),
        BackgroundColor3 = Color3.fromRGB(230, 235, 240),
    }, sw)
    skin(knob, 9)
    local t = {}
    function t.visual(on)
        TweenService:Create(knob, TweenInfo.new(0.2), {
            Position = on and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9),
        }):Play()
        TweenService:Create(sw, TweenInfo.new(0.2), {
            BackgroundColor3 = on and Color3.fromRGB(185, 195, 210) or Color3.fromRGB(80, 84, 90),
        }):Play()
    end
    sw.MouseButton1Click:Connect(function()
        if st.mode == name then
            setMode(nil)
        else
            setMode(name)
        end
    end)
    toggles[name] = t
end

makeToggle("astral", "Astral Auto Farm", 6)
makeToggle("win", "Auto Win", 52)

-- Anti-Lag toggle: disables local visual effects and enables a lighter touch-processing budget.
local antiLagRow = make("Frame", {
    Size = UDim2.new(1, -16, 0, 40),
    Position = UDim2.new(0, 8, 0, 98),
    BackgroundColor3 = Color3.fromRGB(48, 51, 56),
}, content)
skin(antiLagRow, 7)
make("TextLabel", {
    Size = UDim2.new(1, -70, 1, 0),
    Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1,
    Text = "Anti-Lag (reduce visuals)",
    Font = Enum.Font.GothamSemibold,
    TextSize = 13,
    TextWrapped = true,
    TextColor3 = Color3.fromRGB(235, 240, 245),
    TextXAlignment = Enum.TextXAlignment.Left,
}, antiLagRow)
local antiLagSwitch = make("TextButton", {
    Size = UDim2.new(0, 44, 0, 22),
    Position = UDim2.new(1, -54, 0.5, -11),
    BackgroundColor3 = Color3.fromRGB(80, 84, 90),
    Text = "",
    AutoButtonColor = false,
}, antiLagRow)
skin(antiLagSwitch, 11)
local antiLagKnob = make("Frame", {
    Size = UDim2.new(0, 18, 0, 18),
    Position = UDim2.new(0, 2, 0.5, -9),
    BackgroundColor3 = Color3.fromRGB(230, 235, 240),
}, antiLagSwitch)
skin(antiLagKnob, 9)
local function antiLagVisual(on)
    TweenService:Create(antiLagKnob, TweenInfo.new(0.2), {
        Position = on and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9),
    }):Play()
    TweenService:Create(antiLagSwitch, TweenInfo.new(0.2), {
        BackgroundColor3 = on and Color3.fromRGB(185, 195, 210) or Color3.fromRGB(80, 84, 90),
    }):Play()
end

local borrowedHeader = make("TextLabel", {
    Size = UDim2.new(1, -16, 0, 20),
    Position = UDim2.new(0, 8, 0, 144),
    BackgroundTransparency = 1,
    Text = "Borrowed",
    Font = Enum.Font.GothamBlack,
    TextSize = 13,
    TextColor3 = Color3.fromRGB(220, 226, 234),
    TextXAlignment = Enum.TextXAlignment.Left,
}, content)

local function makeBorrowedStat(labelText, y)
    local row = make("Frame", {
        Size = UDim2.new(1, -16, 0, 34),
        Position = UDim2.new(0, 8, 0, y),
        BackgroundColor3 = Color3.fromRGB(48, 51, 56),
    }, content)
    skin(row, 7)
    make("TextLabel", {
        Size = UDim2.new(1, -90, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = labelText,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextColor3 = Color3.fromRGB(235, 240, 245),
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local value = make("TextLabel", {
        Size = UDim2.new(0, 76, 1, 0),
        Position = UDim2.new(1, -84, 0, 0),
        BackgroundTransparency = 1,
        Text = "00:00:00",
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = Color3.fromRGB(245, 248, 252),
        TextXAlignment = Enum.TextXAlignment.Right,
    }, row)
    return value
end

local borrowedTimeValue = makeBorrowedStat("Time Lapsed", 166)
local borrowedDeathsValue = makeBorrowedStat("Deaths", 206)
borrowedDeathsValue.Text = "0"

local dropRow = make("Frame", {
    Size = UDim2.new(1, -16, 0, 34),
    Position = UDim2.new(0, 8, 0, 246),
    BackgroundColor3 = Color3.fromRGB(48, 51, 56),
    ZIndex = 5,
}, content)
skin(dropRow, 7)

make("TextLabel", {
    Size = UDim2.new(0, 70, 1, 0),
    Position = UDim2.new(0, 10, 0, 0),
    BackgroundTransparency = 1,
    Text = "Win mode",
    Font = Enum.Font.GothamSemibold,
    TextSize = 12,
    TextColor3 = Color3.fromRGB(235, 240, 245),
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 5,
}, dropRow)

local dropBtn = make("TextButton", {
    Size = UDim2.new(1, -90, 0, 24),
    Position = UDim2.new(0, 82, 0.5, -12),
    BackgroundColor3 = Color3.fromRGB(80, 84, 90),
    Text = st.winMode .. "  v",
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextColor3 = Color3.fromRGB(240, 244, 250),
    AutoButtonColor = false,
    ZIndex = 5,
}, dropRow)
skin(dropBtn, 6)

local dropList = make("Frame", {
    Size = UDim2.new(1, -90, 0, 56),
    Position = UDim2.new(0, 82, 1, 2),
    BackgroundColor3 = Color3.fromRGB(38, 40, 44),
    Visible = false,
    ZIndex = 8,
}, dropRow)
skin(dropList, 6)

for i, opt in ipairs({"truestart", "start"}) do
    local b = make("TextButton", {
        Size = UDim2.new(1, -8, 0, 24),
        Position = UDim2.new(0, 4, 0, 2 + (i - 1) * 26),
        BackgroundColor3 = Color3.fromRGB(80, 84, 90),
        Text = opt,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Color3.fromRGB(240, 244, 250),
        AutoButtonColor = false,
        ZIndex = 9,
    }, dropList)
    skin(b, 5)
    b.MouseButton1Click:Connect(function()
        st.winMode = opt
        dropBtn.Text = opt .. "  v"
        dropList.Visible = false
    end)
end

dropBtn.MouseButton1Click:Connect(function()
    dropList.Visible = not dropList.Visible
end)

local statusLabel = make("TextLabel", {
    Size = UDim2.new(1, -16, 0, 40),
    Position = UDim2.new(0, 8, 0, 292),
    BackgroundTransparency = 1,
    Text = "Status: Off",
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextWrapped = true,
    TextColor3 = Color3.fromRGB(200, 207, 216),
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
}, content)

local shownStatus = ""
local function setStatus(text)
    if text ~= shownStatus then
        shownStatus = text
        statusLabel.Text = "Status: " .. text
    end
end


-- Anti-Lag v2: bounded, time-sliced, reversible visual cleanup.
local Lighting = game:GetService("Lighting")
local Terrain = Workspace:FindFirstChildOfClass("Terrain")

local AL_BUDGET = 0.0015
local AL_BUDGET_EXTREME = 0.003
local AL_QUEUE_CAP = 20000

local DISABLE_CLASSES = {
    ParticleEmitter = true, Trail = true, Beam = true, Smoke = true,
    Fire = true, Sparkles = true, Highlight = true,
    PointLight = true, SpotLight = true, SurfaceLight = true,
    BloomEffect = true, BlurEffect = true, ColorCorrectionEffect = true,
    DepthOfFieldEffect = true, SunRaysEffect = true,
}

local alOriginals = setmetatable({}, {__mode = "k"})
local alPending, alHead, alTail = {}, 1, 0
local alScanList, alScanIdx, alScanCount = nil, 1, 0
local alScanAnnounced = true
local alStepConn
local alAddConns = {}
local alGen = 0
local alOriginalQuality

local function alSet(obj, prop, value)
    local ok, current = pcall(function() return obj[prop] end)
    if not ok or current == value then return end
    local saved = alOriginals[obj]
    if not saved then
        saved = {}
        alOriginals[obj] = saved
    end
    if saved[prop] == nil then saved[prop] = current end
    pcall(function() obj[prop] = value end)
end

local function alRelevant(obj, extreme)
    if DISABLE_CLASSES[obj.ClassName] then return true end
    if obj:IsA("Decal") then return true end
    return extreme and obj:IsA("BasePart") and obj ~= Terrain
end

local function alApply(obj, extreme)
    if not obj.Parent then return end
    local cls = obj.ClassName
    if DISABLE_CLASSES[cls] then
        alSet(obj, "Enabled", false)
        if cls == "ParticleEmitter" then pcall(obj.Clear, obj) end
    elseif obj:IsA("Decal") then
        alSet(obj, "Transparency", 1)
    elseif extreme and obj:IsA("BasePart") and obj ~= Terrain then
        alSet(obj, "CastShadow", false)
        alSet(obj, "Reflectance", 0)
        alSet(obj, "Material", Enum.Material.Plastic)
    end
end

local function alApplyGlobals(extreme)
    alSet(Lighting, "GlobalShadows", false)
    if Terrain then
        alSet(Terrain, "WaterWaveSize", 0)
        alSet(Terrain, "WaterWaveSpeed", 0)
        alSet(Terrain, "WaterReflectance", 0)
        alSet(Terrain, "Decoration", false)
    end
    pcall(function()
        local rendering = settings().Rendering
        if alOriginalQuality == nil then alOriginalQuality = rendering.QualityLevel end
        local target = extreme and Enum.QualityLevel.Level01 or Enum.QualityLevel.Level05
        local cur = rendering.QualityLevel.Value
        if cur == 0 or cur > target.Value then
            rendering.QualityLevel = target
        end
    end)
end

local function alEnqueue(obj)
    if not st.antiLag or alTail - alHead >= AL_QUEUE_CAP then return end
    if not alRelevant(obj, st.antiLagExtreme) then return end
    alTail += 1
    alPending[alTail] = obj
end

local function alStep()
    if not st.antiLag then return end
    local extreme = st.antiLagExtreme
    local budget = extreme and AL_BUDGET_EXTREME or AL_BUDGET
    local t0 = os.clock()
    local n = 0
    while true do
        local obj
        if alHead <= alTail then
            obj = alPending[alHead]
            alPending[alHead] = nil
            alHead += 1
            if alHead > alTail then alHead, alTail = 1, 0 end
        elseif alScanList then
            if alScanIdx > alScanCount then
                alScanList = nil
                if not alScanAnnounced then
                    alScanAnnounced = true
                    setStatus(extreme and "LAST DITCH: extreme cleanup applied" or "Anti-Lag: active")
                end
                break
            end
            obj = alScanList[alScanIdx]
            alScanList[alScanIdx] = false
            alScanIdx += 1
        else
            break
        end
        if obj then alApply(obj, extreme) end
        n += 1
        if n % 32 == 0 and os.clock() - t0 > budget then break end
    end
end

restoreAntiLagEffects = function()
    alGen += 1
    local gen = alGen
    st.antiLag = false
    st.antiLagExtreme = false

    if alStepConn then
        alStepConn:Disconnect()
        alStepConn = nil
    end
    for _, c in ipairs(alAddConns) do pcall(function() c:Disconnect() end) end
    table.clear(alAddConns)

    table.clear(alPending)
    alHead, alTail = 1, 0
    alScanList = nil

    pcall(function()
        if alOriginalQuality ~= nil then
            settings().Rendering.QualityLevel = alOriginalQuality
        end
    end)
    alOriginalQuality = nil

    local list = {}
    for obj in pairs(alOriginals) do list[#list + 1] = obj end
    task.spawn(function()
        local t0 = os.clock()
        for i = 1, #list do
            if alGen ~= gen then return end
            local obj = list[i]
            local props = alOriginals[obj]
            if props then
                if obj.Parent then
                    for prop, value in pairs(props) do
                        pcall(function() obj[prop] = value end)
                    end
                end
                alOriginals[obj] = nil
            end
            if i % 64 == 0 and os.clock() - t0 > 0.003 then
                task.wait()
                t0 = os.clock()
            end
        end
    end)
end

local function applyAntiLag(enabled, extreme)
    if not enabled then
        restoreAntiLagEffects()
        antiLagVisual(false)
        setStatus("Anti-Lag off (visual settings restored)")
        return
    end

    alGen += 1
    st.antiLag = true
    st.antiLagExtreme = extreme == true
    antiLagVisual(true)
    setStatus(st.antiLagExtreme and "LAST DITCH: applying extreme cleanup" or "Anti-Lag: reducing visual effects")

    alApplyGlobals(st.antiLagExtreme)

    if not alStepConn then
        alStepConn = RunService.Heartbeat:Connect(alStep)
        alAddConns[1] = Workspace.DescendantAdded:Connect(alEnqueue)
        alAddConns[2] = Lighting.DescendantAdded:Connect(alEnqueue)
    end

    local list, count = {}, 0
    for _, rootObj in ipairs({Workspace, Lighting}) do
        for _, d in ipairs(rootObj:GetDescendants()) do
            count += 1
            list[count] = d
        end
    end
    alScanList, alScanIdx, alScanCount = list, 1, count
    alScanAnnounced = false
end

antiLagSwitch.MouseButton1Click:Connect(function()
    applyAntiLag(not st.antiLag, false)
end)

conns[#conns + 1] = Workspace.DescendantAdded:Connect(alEnqueue)
conns[#conns + 1] = Lighting.DescendantAdded:Connect(alEnqueue)

env.AstralFarmEnabled = false

local vim
local hasVim = pcall(function()
    vim = game:GetService("VirtualInputManager")
end)

local seenPos = setmetatable({}, {__mode = "k"})
local seenTime = setmetatable({}, {__mode = "k"})

local overlap = OverlapParams.new()
overlap.FilterType = Enum.RaycastFilterType.Exclude
overlap.MaxParts = 250

local function root()
    local c = lp.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function humanoid()
    local c = lp.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function alive(id)
    return st.mode ~= nil and st.run == id
end

local function waitRoot(timeout)
    local start = os.clock()
    while os.clock() - start < timeout do
        local r = root()
        if r then
            return r
        end
        task.wait(0.2)
    end
end

local function childCI(parent, name)
    if not parent then
        return nil
    end
    local direct = parent:FindFirstChild(name)
    if direct then
        return direct
    end
    local low = name:lower()
    for _, c in ipairs(parent:GetChildren()) do
        if c.Name:lower() == low then
            return c
        end
    end
end

local function enemiesFolder()
    return childCI(Workspace, "Enemies")
end

local function promptIn(obj)
    if obj:IsA("ProximityPrompt") then
        return obj
    end
    return obj:FindFirstChildWhichIsA("ProximityPrompt", true)
end

local function findPrompt(name)
    local low = name:lower()
    local btns = childCI(childCI(Workspace, "lobby"), "btns")
    if btns then
        for _, child in ipairs(btns:GetChildren()) do
            if child.Name:lower() == low then
                local p = promptIn(child)
                if p then
                    return p, child
                end
            end
        end
    end
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d.Name:lower() == low then
            local p = promptIn(d)
            if p then
                return p, d
            end
        end
    end
    if btns then
        for _, child in ipairs(btns:GetChildren()) do
            if child.Name:lower():find(low, 1, true) then
                local p = promptIn(child)
                if p then
                    return p, child
                end
            end
        end
    end
end

local function usePrompt(prompt)
    pcall(function()
        prompt.HoldDuration = 0
        prompt.RequiresLineOfSight = false
        prompt.MaxActivationDistance = 9999
        prompt.Enabled = true
    end)
    if fireproximityprompt then
        for _ = 1, 8 do
            pcall(fireproximityprompt, prompt)
            task.wait(0.07)
        end
    else
        pcall(function()
            prompt:InputHoldBegin()
            task.wait(0.5)
            prompt:InputHoldEnd()
        end)
    end
end

local function promptSpot(prompt, target)
    local holder = prompt.Parent
    if holder and holder:IsA("BasePart") then
        return holder.CFrame + Vector3.new(0, 4, 0)
    end
    if target:IsA("BasePart") then
        return target.CFrame + Vector3.new(0, 4, 0)
    end
    local part = target:FindFirstChildWhichIsA("BasePart", true)
    if part then
        return part.CFrame + Vector3.new(0, 4, 0)
    end
end

local function runPrompt(prompt, target, id)
    local r = waitRoot(5)
    if not r then
        return false
    end
    local spot = promptSpot(prompt, target)
    if spot then
        for _ = 1, 4 do
            if not alive(id) then
                return false
            end
            pcall(function()
                r.CFrame = spot
            end)
            task.wait(0.15)
        end
    end
    task.wait(0.3)
    usePrompt(prompt)
    return true
end

local function doPrompt(name, id)
    local prompt, target = findPrompt(name)
    if not prompt then
        warn("no prompt for " .. name)
        return false
    end
    return runPrompt(prompt, target, id)
end

local function mouseTap(x, y)
    if not hasVim then
        return
    end
    pcall(function()
        vim:SendMouseMoveEvent(x, y, game)
    end)
    task.wait(0.05)
    pcall(function()
        vim:SendMouseButtonEvent(x, y, 0, true, game, 1)
        task.wait(0.08)
        vim:SendMouseButtonEvent(x, y, 0, false, game, 1)
    end)
end

local function touchTap(x, y)
    if not hasVim then
        return
    end
    pcall(function()
        vim:SendTouchEvent(1, 0, x, y)
        task.wait(0.08)
        vim:SendTouchEvent(1, 2, x, y)
    end)
end

local function pokeButton(btn)
    if not getconnections then
        return
    end
    for _, sig in ipairs({"MouseButton1Down", "MouseButton1Click", "Activated", "MouseButton1Up"}) do
        pcall(function()
            for _, c in ipairs(getconnections(btn[sig])) do
                pcall(function()
                    c:Fire()
                end)
            end
        end)
    end
end

local function fireSignals(btn)
    if not firesignal then
        return
    end
    for _, sig in ipairs({"MouseButton1Click", "Activated"}) do
        pcall(firesignal, btn[sig])
    end
end

local function selectEnter(btn)
    if not hasVim then
        return
    end
    pcall(function()
        btn.Selectable = true
        GuiService.SelectedObject = btn
    end)
    task.wait(0.1)
    pcall(function()
        vim:SendKeyEvent(true, Enum.KeyCode.Return, false, game)
        task.wait(0.05)
        vim:SendKeyEvent(false, Enum.KeyCode.Return, false, game)
    end)
    task.wait(0.1)
    pcall(function()
        GuiService.SelectedObject = nil
    end)
end

local function revealButton(btn)
    local holder = btn:FindFirstAncestorWhichIsA("ScrollingFrame")
    if not holder then
        return
    end
    local btnCenter = btn.AbsolutePosition + btn.AbsoluteSize / 2
    local holderCenter = holder.AbsolutePosition + holder.AbsoluteSize / 2
    local delta = btnCenter - holderCenter
    local half = holder.AbsoluteSize / 2
    if math.abs(delta.X) > half.X - 10 or math.abs(delta.Y) > half.Y - 10 then
        pcall(function()
            holder.CanvasPosition = holder.CanvasPosition + delta
        end)
        task.wait(0.2)
    end
end

local function inView(btn, holder)
    local bp, bs = btn.AbsolutePosition, btn.AbsoluteSize
    local hp, hs = holder.AbsolutePosition, holder.AbsoluteSize
    return bp.X >= hp.X - 2 and bp.Y >= hp.Y - 2 and bp.X + bs.X <= hp.X + hs.X + 2 and bp.Y + bs.Y <= hp.Y + hs.Y + 2
end

local function scrollToButton(btn)
    local holder = btn:FindFirstAncestorWhichIsA("ScrollingFrame")
    if not holder or inView(btn, holder) then
        return
    end
    revealButton(btn)
    if inView(btn, holder) then
        return
    end
    local maxY = math.max(0, holder.AbsoluteCanvasSize.Y - holder.AbsoluteSize.Y)
    local y = 0
    while y <= maxY + 80 do
        pcall(function()
            holder.CanvasPosition = Vector2.new(holder.CanvasPosition.X, y)
        end)
        task.wait(0.12)
        if inView(btn, holder) then
            return
        end
        y = y + 80
    end
end

local function pickClass(id, scrollName, buttonName)
    local pg = lp:WaitForChild("PlayerGui", 10)
    local classGui = pg and pg:FindFirstChild("CharClass")
    if not classGui then
        warn("CharClass not found")
        return false
    end
    local scroll = scrollName and classGui:FindFirstChild(scrollName)
    if scroll then
        scroll.Visible = true
    end
    task.wait(0.6)

    local low = buttonName:lower()
    local function search(container)
        for _, d in ipairs(container:GetDescendants()) do
            if d:IsA("GuiButton") and d.Name:lower() == low then
                return d
            end
        end
    end
    local btn = (scroll and search(scroll)) or search(classGui)
    if not btn then
        warn(buttonName .. " not found")
        return false
    end

    local node = btn.Parent
    while node and node ~= classGui do
        if node:IsA("GuiObject") then
            node.Visible = true
        end
        node = node.Parent
    end
    local watch = btn:FindFirstAncestorWhichIsA("ScrollingFrame") or scroll or btn

    local baseChar = lp.Character
    local h0 = humanoid()
    local baseMax = h0 and h0.MaxHealth or 0

    local function picked()
        if lp.Character ~= baseChar then
            return true
        end
        local h = humanoid()
        if h and h.MaxHealth ~= baseMax then
            return true
        end
        return not watch.Parent or not watch.Visible
    end

    local inset = GuiService:GetGuiInset().Y
    local offA, offB = inset, 0
    if classGui:IsA("ScreenGui") and classGui.IgnoreGuiInset then
        offA, offB = 0, inset
    end

    local methods = {
        function(x, y) mouseTap(x, y + offA) end,
        function(x, y) mouseTap(x, y + offB) end,
        function(x, y) touchTap(x, y + offA) end,
        function(x, y) touchTap(x, y + offB) end,
        function() pokeButton(btn) end,
        function() fireSignals(btn) end,
        function() selectEnter(btn) end,
    }

    for _, method in ipairs(methods) do
        if not alive(id) then
            return false
        end
        if picked() then
            return true
        end
        scrollToButton(btn)
        local pos, size = btn.AbsolutePosition, btn.AbsoluteSize
        pcall(method, pos.X + size.X / 2, pos.Y + size.Y / 2)
        task.wait(1)
    end
    return picked()
end

local function pickStormDiver(id)
    return pickClass(id, "ScrollT3", "StormDiver")
end

local function resetCharacter()
    local old = lp.Character
    local h = humanoid()
    if h then
        pcall(function()
            h.Health = 0
        end)
    end
    if old then
        pcall(function()
            old:BreakJoints()
        end)
    end
    local start = os.clock()
    while os.clock() - start < 12 do
        local c = lp.Character
        if c and c ~= old and c:FindFirstChild("HumanoidRootPart") and c:FindFirstChildOfClass("Humanoid") then
            task.wait(1)
            return true
        end
        task.wait(0.2)
    end
    return false
end

local function skill(key)
    pcall(function()
        local c = lp.Character
        local ls = c and c:FindFirstChild("LocalScript")
        local ev = ls and ls:FindFirstChild("uhh")
        if ev and ev:IsA("RemoteEvent") then
            ev:FireServer(key)
        end
    end)
end

local function touchEnemies(r)
    if not firetouchinterest then
        return
    end
    local now = os.clock()
    local scanInterval = st.antiLag and 0.8 or 0.25
    if now - st.touchScan >= scanInterval then
        st.touchScan = now
        st.touchParts = {}
        st.touchCursor = 1
        local folder = enemiesFolder()
        if folder then
            for _, d in ipairs(folder:GetDescendants()) do
                if d:IsA("BasePart") then
                    st.touchParts[#st.touchParts + 1] = d
                end
            end
        end
    end

    if st.antiLag then
        -- Spread touch checks across frames instead of processing every enemy part each frame.
        if now - st.touchProcessAt < 0.12 then return end
        st.touchProcessAt = now
        local total = #st.touchParts
        if total == 0 then return end
        local budget = math.min(350, total)
        for _ = 1, budget do
            if st.touchCursor > total then st.touchCursor = 1 end
            local part = st.touchParts[st.touchCursor]
            st.touchCursor = st.touchCursor + 1
            if part and part.Parent and (part.Position - r.Position).Magnitude <= 600 then
                pcall(firetouchinterest, r, part, 0)
                pcall(firetouchinterest, r, part, 1)
            end
        end
    else
        for i = 1, math.min(#st.touchParts, cfg.maxTouch) do
            local part = st.touchParts[i]
            if part.Parent then
                pcall(firetouchinterest, r, part, 0)
                pcall(firetouchinterest, r, part, 1)
            end
        end
    end
end

local groundParams = RaycastParams.new()
groundParams.FilterType = Enum.RaycastFilterType.Exclude
groundParams.RespectCanCollide = true

local function groundBelow(x, z, fromY)
    local skip = {}
    if lp.Character then
        skip[#skip + 1] = lp.Character
    end
    for _, f in ipairs(Workspace:GetChildren()) do
        local low = f.Name:lower()
        if low == "enemies" or low:sub(1, 5) == "elite" then
            skip[#skip + 1] = f
        end
    end
    groundParams.FilterDescendantsInstances = skip
    local ok, hit = pcall(function()
        return Workspace:Raycast(Vector3.new(x, fromY, z), Vector3.new(0, -3000, 0), groundParams)
    end)
    if ok and hit then
        return hit.Position.Y
    end
end

local function measureBase()
    local r = root()
    local center = groundBelow(cfg.center.X, cfg.center.Z, 2000)
    local mine = r and groundBelow(r.Position.X, r.Position.Z, r.Position.Y + 5)
    if center and mine then
        return math.min(center, mine)
    end
    return center or mine or (r and r.Position.Y - 3) or (cfg.fallbackY - cfg.height)
end

local function updateGround(pos, now)
    if now - st.groundCheck < 0.15 then
        return
    end
    st.groundCheck = now
    local gy = groundBelow(pos.X, pos.Z, pos.Y + 150)
    if gy and gy >= st.base - cfg.groundMaxDrop and gy <= st.base + cfg.groundMaxRise then
        st.ground = gy
    end
end

local function measureY()
    st.height = cfg.height
    st.center = cfg.center
    st.rad = cfg.radius
    st.base = measureBase()
    st.ground = st.base
    st.groundOdd = 0
    st.y = st.base + st.height
    st.targetY = st.y
end

local function ringPos(a, off)
    local rad = math.rad(a)
    local rr = st.rad + (off or st.offSm)
    return Vector3.new(st.center.X + math.cos(rad) * rr, st.y, st.center.Z + math.sin(rad) * rr)
end

local function bossPart(model)
    local hrp = model:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:IsA("BasePart") then
        return hrp
    end
    if model:IsA("BasePart") then
        return model
    end
    if model:IsA("Model") and model.PrimaryPart then
        return model.PrimaryPart
    end
    return model:FindFirstChildWhichIsA("BasePart", true)
end

local function nameEntry(name)
    local n = name:lower()
    for _, e in ipairs(cfg.avoid) do
        for _, m in ipairs(e.match) do
            if n:find(m, 1, true) then
                return e
            end
        end
    end
    if st.mode == "win" and isFinal(name) then
        return winEntry
    end
end

local function scanAvoiders(now)
    if now - st.avScan < 0.2 then
        return
    end
    st.avScan = now
    local list = {}
    local enemies = enemiesFolder()
    if enemies then
        for _, m in ipairs(enemies:GetChildren()) do
            local e = nameEntry(m.Name)
            if e then
                local h = m:FindFirstChildOfClass("Humanoid")
                if not h or h.Health > 0 then
                    local rec = st.avMap[m]
                    if not rec then
                        rec = {model = m, entry = e, pos = Vector3.new(0, 0, 0), r = 0, geo = 0, tpAt = 0}
                        st.avMap[m] = rec
                    end
                    list[#list + 1] = rec
                end
            end
        end
    end
    for m in pairs(st.avMap) do
        if not m.Parent then
            st.avMap[m] = nil
        end
    end
    st.avoiders = list
end

local function updateAvoider(rec, now, dt)
    local part = bossPart(rec.model)
    if part then
        local p = part.Position
        if rec.last and dt > 0 and (p - rec.last).Magnitude / dt >= cfg.bossTpSpeed then
            rec.tpAt = now
        end
        rec.last = p
        rec.pos = p
    end
    if now - rec.geo >= 0.25 then
        rec.geo = now
        local radius = part and part.Size.Magnitude / 2 or 0
        if rec.model:IsA("Model") then
            local ok, _, size = pcall(function()
                return rec.model:GetBoundingBox()
            end)
            if ok and size then
                radius = math.max(radius, size.Magnitude / 2)
            end
        end
        rec.r = math.min(radius, cfg.bossMaxRadius)
    end
end

local function shouldIgnore(part)
    local node = part
    while node and node ~= Workspace do
        if Players:GetPlayerFromCharacter(node) then
            return true
        end
        local low = node.Name:lower()
        if low == lp.Name:lower() or low == lp.DisplayName:lower() then
            return true
        end
        if node.Parent == Workspace and (ignoreRoots[node.Name] or low:sub(1, 5) == "elite") then
            return true
        end
        node = node.Parent
    end
    return false
end

local function hazardClearance(p)
    local best = math.huge
    for part in pairs(st.hazards) do
        if part.Parent then
            local lpnt = part.CFrame:PointToObjectSpace(p)
            local half = part.Size / 2
            local dx = math.abs(lpnt.X) - half.X - cfg.hazardMargin
            local dy = math.abs(lpnt.Y) - half.Y - cfg.hazardMarginY
            local dz = math.abs(lpnt.Z) - half.Z - cfg.hazardMargin
            local m = math.max(dx, dy, dz)
            if m < best then
                best = m
            end
        end
    end
    return best
end

local function pruneHazards(now)
    if now - st.prune < 0.5 then
        return
    end
    st.prune = now
    for part, rec in pairs(st.hazards) do
        if not part.Parent or now > rec.expiry then
            st.hazards[part] = nil
            st.hazardCount = st.hazardCount - 1
        end
    end
end

conns[#conns + 1] = Workspace.DescendantAdded:Connect(function(obj)
    if not st.mode or not obj:IsA("BasePart") then
        return
    end
    if not st.orbiting then
        return
    end
    task.defer(function()
        local now = os.clock()
        if not obj.Parent or now < st.hazardFrom or shouldIgnore(obj) then
            return
        end
        local model = obj:FindFirstAncestorOfClass("Model")
        if model and (st.avMap[model] or model:FindFirstChildOfClass("Humanoid")) then
            return
        end
        local size = obj.Size
        local biggest = math.max(size.X, size.Y, size.Z)
        if biggest >= cfg.hazardMinSize and obj.Transparency < 0.98 then
            if st.hazardCount < cfg.hazardMax and not st.hazards[obj] then
                st.hazards[obj] = {expiry = now + cfg.hazardLife}
                st.hazardCount = st.hazardCount + 1
            end
        elseif size.Magnitude >= cfg.orbMinSize and st.orbCount < 60 and not st.orbs[obj] then
            for _, rec in ipairs(st.avoiders) do
                if (obj.Position - rec.pos).Magnitude <= cfg.orbSpawnRange + rec.r then
                    st.orbs[obj] = {
                        expiry = now + cfg.orbLife,
                        last = obj.Position,
                        lastT = now,
                        vel = Vector3.new(0, 0, 0),
                        mag = size.Magnitude,
                        grow = 0,
                    }
                    st.orbCount = st.orbCount + 1
                    break
                end
            end
        end
    end)
end)

local function collectOrbs(now, pos, threats)
    local hit, inside = false, false
    for part, rec in pairs(st.orbs) do
        if not part.Parent or now > rec.expiry then
            st.orbs[part] = nil
            st.orbCount = st.orbCount - 1
        else
            local p = part.Position
            local elapsed = now - rec.lastT
            if elapsed > 0 then
                local mag = part.Size.Magnitude
                rec.vel = (p - rec.last) / elapsed
                rec.grow = (mag - rec.mag) / elapsed
                rec.last = p
                rec.lastT = now
                rec.mag = mag
            end
            local speed = math.max(rec.vel.Magnitude, part.AssemblyLinearVelocity.Magnitude)
            if speed >= cfg.orbMinSpeed or rec.grow >= cfg.orbMinGrowth then
                local lead = rec.vel * cfg.orbLead
                if lead.Magnitude > 400 then
                    lead = lead.Unit * 400
                end
                local ahead = p + lead
                local radius = math.max(part.Size.Magnitude / 2, cfg.orbRadius)
                threats[#threats + 1] = {pos = ahead, radius = radius, safe = cfg.orbSafe, vel = rec.vel}
                local edge = math.min((pos - p).Magnitude, (pos - ahead).Magnitude) - radius
                if edge < cfg.orbSafe then
                    hit = true
                end
                if edge < 0 then
                    inside = true
                end
            end
        end
    end
    return hit, inside
end

local function inEnemies(part)
    local e = enemiesFolder()
    return e ~= nil and part:IsDescendantOf(e)
end

local function isBody(part)
    local m = part:FindFirstAncestorOfClass("Model")
    return m ~= nil and m:FindFirstChildOfClass("Humanoid") ~= nil
end

local function movingNear(pos, now, skipEnemies)
    local found = {}
    overlap.FilterDescendantsInstances = lp.Character and {lp.Character} or {}
    local ok, parts = pcall(function()
        return Workspace:GetPartBoundsInRadius(pos, cfg.dodgeRadius, overlap)
    end)
    if not ok or not parts then
        return found
    end
    for _, part in ipairs(parts) do
        local p = part.Position
        local oldP, oldT = seenPos[part], seenTime[part]
        seenPos[part] = p
        seenTime[part] = now
        if oldP and oldT and now > oldT and now - oldT <= 0.4 then
            local vel = (p - oldP) / (now - oldT)
            local phys = part.AssemblyLinearVelocity
            if phys.Magnitude > vel.Magnitude then
                vel = phys
            end
            if vel.Magnitude >= cfg.dodgeSpeed and not shouldIgnore(part) and not (skipEnemies and (inEnemies(part) or isBody(part))) then
                found[#found + 1] = {part = part, vel = vel}
                if #found >= cfg.maxThreats then
                    break
                end
            end
        end
    end
    return found
end

local function pickSpot(threats)
    local step = 360 / cfg.steps
    local bestA, bestOff, bestCost = nil, nil, math.huge
    local fbA, fbOff, fbScore = st.angle, st.off, -math.huge
    for oi, off in ipairs(cfg.offsets) do
        for i = 0, cfg.steps - 1 do
            local disp = math.min(i, cfg.steps - i)
            local a = (st.angle + i * step) % 360
            local p = ringPos(a, off)
            local clear = true
            local worst = math.huge
            for _, t in ipairs(threats) do
                local margin = (p - t.pos).Magnitude - t.radius - t.safe
                if margin < 0 then
                    clear = false
                end
                worst = math.min(worst, margin)
            end
            local hz = hazardClearance(p)
            if hz < 0 then
                clear = false
            end
            worst = math.min(worst, hz)
            local cost = disp + (oi - 1) * 6
            if clear and cost < bestCost then
                bestA, bestOff, bestCost = a, off, cost
            end
            if worst > fbScore then
                fbA, fbOff, fbScore = a, off, worst
            end
        end
    end
    if bestA then
        return bestA, bestOff
    end
    return fbA, fbOff
end

local function enemyThreats()
    local list = {}
    local folder = enemiesFolder()
    if folder then
        for _, e in ipairs(folder:GetChildren()) do
            local part = bossPart(e)
            if part then
                list[#list + 1] = {pos = part.Position, radius = 0, safe = 100000}
                if #list >= 40 then
                    break
                end
            end
        end
    end
    return list
end

local function blockedAt(p)
    for _, rec in ipairs(st.avoiders) do
        if (p - rec.pos).Magnitude - rec.r < rec.entry.keep then
            return true
        end
    end
    return hazardClearance(p) < 0
end

local function findLure()
    local elites = Workspace:FindFirstChild("Elites")
    if not elites then
        return nil
    end
    for _, m in ipairs(elites:GetChildren()) do
        local n = m.Name:lower()
        for _, pat in ipairs(cfg.lure.match) do
            if n:find(pat, 1, true) then
                local h = m:FindFirstChildOfClass("Humanoid")
                if not h or h.Health > 0 then
                    return m
                end
            end
        end
    end
end

local startFarm

local function handleDeath(deadChar)
    st.orbiting = false
    st.recovering = false
    st.deaths = st.deaths + 1
    local full = st.deaths >= 2
    st.run = st.run + 1
    local id = st.run
    setStatus(full and "Died again, full restart" or "Died, redoing morph")
    local start = os.clock()
    while alive(id) and os.clock() - start < 20 do
        local c = lp.Character
        if c and c ~= deadChar and c:FindFirstChild("HumanoidRootPart") then
            break
        end
        task.wait(0.2)
    end
    if not alive(id) then
        return
    end
    if full then
        setStatus("Resetting character")
        resetCharacter()
        if not alive(id) then
            return
        end
        st.deaths = 0
        for i = cfg.fullRestartDelay, 1, -1 do
            if not alive(id) then
                return
            end
            setStatus("Restarting in " .. i .. "s")
            task.wait(1)
        end
    else
        task.wait(cfg.morphDelay)
    end
    if alive(id) then
        startFarm(id)
    end
end

local function startAstral(id)
    st.orbiting = false
    st.bossSeen = false
    st.resumeAt = 0
    st.holdUntil = 0
    st.avoiders = {}
    st.avMap = {}
    st.orbs = {}
    st.orbCount = 0
    st.hazards = {}
    st.hazardCount = 0
    st.recovering = false
    st.ffReady = false
    st.groundOdd = 0
    st.off = 0
    st.offSm = 0

    st.ffFlag = false
    st.bonus = 0

    setStatus("Astral: " .. cfg.astralMap .. " prompt")
    doPrompt(cfg.astralMap, id)
    if not alive(id) then
        return
    end
    task.wait(1)
    setStatus("Astral: Astra prompt")
    doPrompt("astra", id)
    if not alive(id) then
        return
    end
    task.wait(1)
    setStatus("Astral: Picking Storm Diver")
    pickStormDiver(id)
    task.wait(2)

    if not alive(id) then
        return
    end
    waitRoot(10)
    if not alive(id) then
        return
    end
    measureY()
    st.hum = nil
    st.lastT = 0
    st.lastQ = 0
    st.lastMove = 0
    st.hazardFrom = os.clock() + cfg.hazardGrace
    st.charRef = lp.Character
    st.orbitStart = os.clock()
    st.missingSince = nil
    st.orbiting = true
    setStatus("Farming")
end

local function startWin(id)
    st.orbiting = false
    st.avoiders = {}
    st.avMap = {}
    st.orbs = {}
    st.orbCount = 0
    st.hazards = {}
    st.hazardCount = 0
    local w = st.win
    w.boss = nil
    w.target = nil
    w.bossSeen = false
    w.doneAt = nil
    w.escapePos = nil
    w.escapeUntil = 0
    w.escapeFrom = 0
    w.tool = nil
    w.toolAt = 0

    setStatus("Win: " .. cfg.win.lobbyPrompt .. " prompt")
    doPrompt(cfg.win.lobbyPrompt, id)
    if not alive(id) then
        return
    end
    task.wait(1.5)
    setStatus("Win: " .. st.winMode .. " prompt")
    doPrompt(st.winMode, id)
    if not alive(id) then
        return
    end
    task.wait(1.5)
    setStatus("Win: picking " .. cfg.win.className)
    pickClass(id, nil, cfg.win.className)
    task.wait(2)
    if not alive(id) then
        return
    end
    waitRoot(10)
    if not alive(id) then
        return
    end
    st.hum = nil
    st.hazardFrom = os.clock() + cfg.hazardGrace
    st.charRef = lp.Character
    st.orbitStart = os.clock()
    st.missingSince = nil
    st.orbiting = true
    setStatus("Win: killing boxes")
end

startFarm = function(id)
    if st.mode == "win" then
        startWin(id)
    else
        startAstral(id)
    end
end

local function blockedBy(p, threats)
    if hazardClearance(p) < 0 then
        return true
    end
    for _, t in ipairs(threats) do
        if (p - t.pos).Magnitude - t.radius < t.safe then
            return true
        end
    end
    return false
end

local findTool, equipTool, fireTool

local function farmStep(dt)
    local r = root()
    local hum = humanoid()
    if not r or not hum then
        return
    end

    if hum ~= st.hum then
        st.hum = hum
        st.hp = hum.Health
        local ch = hum.Parent
        if ch then
            ch.ChildRemoved:Connect(function(c)
                if c:IsA("ForceField") and st.orbiting and os.clock() - st.lastT < cfg.ffMaxLife and os.clock() - st.orbitStart > 2 then
                    st.ffFlag = true
                end
            end)
        end
        if cfg.autoRestart then
            hum.Died:Connect(function()
                if st.mode and st.orbiting and st.hum == hum then
                    handleDeath(lp.Character)
                end
            end)
        end
    end

    hum.PlatformStand = true
    r.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    r.AssemblyAngularVelocity = Vector3.new(0, 0, 0)

    local now = os.clock()
    local hp = hum.Health
    local hurt = hp < st.hp
    st.hp = hp

    if (hurt or st.ffFlag) and now - st.lastSlide >= cfg.slideCooldown then
        st.lastSlide = now
        skill("slide")
    end

    if (hurt or st.ffFlag) and not st.recovering then
        st.recovering = true
        st.recoverStart = now
        st.recoverPick = true
        st.ffReady = false
    end
    st.ffFlag = false

    local pos = r.Position
    updateGround(pos, now)

    scanAvoiders(now)
    pruneHazards(now)

    local threats = {}
    local mustMove = false
    local urgent = false
    local qNow = false
    local label = "Farming"
    local mainAlive = false

    local hoverRec = nil
    for _, rec in ipairs(st.avoiders) do
        updateAvoider(rec, now, dt)
        local e = rec.entry
        local edge = (pos - rec.pos).Magnitude - rec.r
        if e.main and cfg.hover.enabled then
            mainAlive = true
            hoverRec = rec
            if edge < e.danger or hurt or now - rec.tpAt < 0.5 then
                qNow = true
            end
        else
            local tped = now - rec.tpAt < 0.5 and edge < e.keep + 100
            if edge < e.keep or hurt or tped then
                mustMove = true
            end
            if edge < e.danger or hurt or tped then
                urgent = true
                qNow = true
            end
            threats[#threats + 1] = {pos = rec.pos, radius = rec.r, safe = e.keep + 40}
            label = "Avoiding " .. e.label
            if e.main then
                mainAlive = true
            end
        end
    end

    local lurePos = nil
    if mainAlive and cfg.lure.modes[st.mode] then
        if now - st.lureScan >= 0.5 then
            st.lureScan = now
            st.lureModel = findLure()
        end
        local lm = st.lureModel
        local lpart = lm and lm.Parent and bossPart(lm)
        if lpart then
            lurePos = lpart.Position
            label = "Luring boss to G-Box"
        end
    end
    local wantCenter = lurePos and Vector3.new(lurePos.X, 0, lurePos.Z) or cfg.center
    local wantRad = lurePos and cfg.lure.radius or (mainAlive and cfg.radius + cfg.doomRadiusExtra or cfg.radius)
    local lerpK = math.min(1, dt * 2.5)
    st.center = st.center:Lerp(wantCenter, lerpK)
    st.rad = st.rad + (wantRad - st.rad) * lerpK
    st.bonus = st.bonus + (((mainAlive and not cfg.hover.enabled) and cfg.doomExtraHeight or 0) - st.bonus) * math.min(1, dt * 2)
    st.targetY = st.ground + st.height + st.bonus
    st.y = st.y + (st.targetY - st.y) * math.min(1, dt * 10)

    if mainAlive then
        st.bossSeen = true
        st.resumeAt = 0
    elseif st.bossSeen then
        if st.resumeAt == 0 then
            st.resumeAt = now + cfg.bossDownDelay
            st.deaths = 0
        elseif now >= st.resumeAt then
            st.bossSeen = false
            st.resumeAt = 0
            if cfg.morphAfterBoss then
                st.orbiting = false
                st.run = st.run + 1
                task.spawn(startFarm, st.run)
                return
            end
        end
        if st.resumeAt > 0 then
            label = "Boss down (" .. math.max(0, math.ceil(st.resumeAt - now)) .. "s)"
        end
    end

    local orbHit, orbInside = collectOrbs(now, pos, threats)
    if orbHit then
        mustMove = true
        urgent = true
        label = "Orb incoming"
    end
    if orbInside then
        qNow = true
    end

    if hazardClearance(pos) < 0 then
        mustMove = true
        urgent = true
        label = "Leaving lightning zone"
    end

    if qNow and now - st.lastQ >= cfg.qInterval then
        st.lastQ = now
        skill(Enum.KeyCode.Q)
        st.holdUntil = now + cfg.qDelay
    end

    for _, m in ipairs(movingNear(pos, now)) do
        threats[#threats + 1] = {
            pos = m.part.Position,
            radius = math.min(m.part.Size.Magnitude / 2, 40),
            safe = cfg.dodgeSafe,
        }
        mustMove = true
        if label == "Farming" then
            label = "Dodging"
        end
    end

    if hoverRec then
        mustMove = false
        urgent = false
        label = "Circling " .. hoverRec.entry.label
        if (orbInside or hazardClearance(pos) < 0) and now - st.hoverStep > 0.5 then
            st.hoverStep = now
            st.hoverExtra = math.min(cfg.hover.max - cfg.hover.height, st.hoverExtra + cfg.hover.step)
        end
        local bp = hoverRec.pos
        if not st.hoverPos then
            st.hoverAngle = math.deg(math.atan2(pos.Z - bp.Z, pos.X - bp.X))
        end
        st.hoverAngle = (st.hoverAngle + cfg.hover.speed * dt) % 360
        local rad = math.rad(st.hoverAngle)
        local want = Vector3.new(
            bp.X + math.cos(rad) * cfg.hover.radius,
            bp.Y + cfg.hover.height + st.hoverExtra,
            bp.Z + math.sin(rad) * cfg.hover.radius
        )
        st.hoverPos = (st.hoverPos or pos):Lerp(want, math.min(1, dt * cfg.hover.follow))
    else
        st.hoverPos = nil
        st.hoverExtra = 0
    end

    if st.recovering then
        if st.ffReady or now - st.lastT >= cfg.ffCooldown or now - st.recoverStart >= cfg.recoverTimeout then
            st.recovering = false
            st.ffReady = false
            st.lastT = now
            skill(Enum.KeyCode.T)
        end
        if st.recovering and label == "Farming" then
            label = "FF down, recast in " .. math.max(0, math.ceil(math.min(cfg.recoverTimeout - (now - st.recoverStart), cfg.ffCooldown - (now - st.lastT)))) .. "s"
        end
    end

    local faceTo = nil
    if st.recovering and mainAlive then
        local bossRec = nil
        for _, rec in ipairs(st.avoiders) do
            if rec.entry.main then
                bossRec = rec
                break
            end
        end
        if bossRec then
            faceTo = bossRec.pos
            if label == "Farming" or label:sub(1, 8) == "Avoiding" or label:sub(1, 4) == "FF d" or label:sub(1, 5) == "Circl" then
                label = "FF down, shooting Doombringer"
            end
            if now - st.lastShot >= cfg.gun.shotCooldown then
                local tool = findTool(cfg.gun.shotgun.pattern)
                if tool and equipTool(tool, hum) then
                    st.lastShot = now
                    fireTool(cfg.gun.shotgun, tool, bossRec.pos)
                end
            end
            if now - st.lastBlaster >= cfg.blaster.interval then
                st.lastBlaster = now
                skill(cfg.blaster.key)
            end
        end
    end

    local newPos
    if hoverRec then
        newPos = st.hoverPos
    else
        if mustMove and now >= st.holdUntil and now - st.lastMove >= (urgent and cfg.urgentCooldown or cfg.moveCooldown) then
            st.lastMove = now
            st.angle, st.off = pickSpot(threats)
            st.offSm = st.off
        end

        local nextAngle = (st.angle + cfg.speed * dt) % 360
        local chosen = cfg.offsets[#cfg.offsets]
        for _, off in ipairs(cfg.offsets) do
            if not blockedBy(ringPos(nextAngle, off), threats) then
                chosen = off
                break
            end
        end
        st.angle = nextAngle
        st.off = chosen
        st.offSm = st.offSm + (st.off - st.offSm) * math.min(1, dt * 4)
        newPos = ringPos(st.angle)
    end

    if faceTo and (faceTo.X - newPos.X) ^ 2 + (faceTo.Z - newPos.Z) ^ 2 > 25 then
        local lookY = hoverRec and faceTo.Y or newPos.Y
        r.CFrame = CFrame.lookAt(newPos, Vector3.new(faceTo.X, lookY, faceTo.Z))
    else
        r.CFrame = CFrame.new(newPos)
    end
    setStatus("Astral: " .. label)

    if not st.recovering and now - st.lastT >= cfg.tInterval then
        st.lastT = now
        skill(Enum.KeyCode.T)
    end

    if now - st.lastQ >= cfg.qInterval then
        st.lastQ = now
        skill(Enum.KeyCode.Q)
    end

    touchEnemies(r)
end

findTool = function(pattern)
    for _, container in ipairs({lp.Character, lp:FindFirstChildOfClass("Backpack")}) do
        if container then
            for _, c in ipairs(container:GetChildren()) do
                if c:IsA("Tool") and c.Name:lower():find(pattern, 1, true) then
                    return c
                end
            end
        end
    end
end

equipTool = function(tool, hum)
    if tool.Parent == lp.Character then
        return true
    end
    pcall(function()
        hum:EquipTool(tool)
    end)
    return tool.Parent == lp.Character
end

local function clickCenter()
    if not hasVim then
        return
    end
    task.spawn(function()
        local cam = Workspace.CurrentCamera
        if not cam then
            return
        end
        local vp = cam.ViewportSize
        local x, y = vp.X / 2, vp.Y / 2
        pcall(function()
            vim:SendMouseButtonEvent(x, y, 0, true, game, 1)
            task.wait(0.04)
            vim:SendMouseButtonEvent(x, y, 0, false, game, 1)
        end)
    end)
end

fireTool = function(spec, tool, aimPos)
    local remote = spec.remote and tool:FindFirstChild("Fire")
    local used = false
    if remote and remote:IsA("RemoteFunction") then
        used = true
        task.spawn(function()
            pcall(function()
                remote:InvokeServer(aimPos, false)
            end)
        end)
    elseif remote and remote:IsA("RemoteEvent") then
        used = true
        pcall(function()
            remote:FireServer(aimPos, false)
        end)
    end
    if spec.click or not used then
        clickCenter()
    end
    if spec.activate or not used then
        pcall(function()
            tool:Activate()
        end)
    end
end

local function findToolNamed(name)
    local low = name:lower()
    for pass = 1, 2 do
        for _, container in ipairs({lp.Character, lp:FindFirstChildOfClass("Backpack")}) do
            if container then
                for _, c in ipairs(container:GetChildren()) do
                    if c:IsA("Tool") then
                        local n = c.Name:lower()
                        if (pass == 1 and n == low) or (pass == 2 and n:find(low, 1, true)) then
                            return c
                        end
                    end
                end
            end
        end
    end
end

local function noclip(char, w, now)
    if w.noclipChar ~= char or now - w.noclipAt >= 1 then
        w.noclipChar = char
        w.noclipParts = {}
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") then
                w.noclipParts[#w.noclipParts + 1] = d
            end
        end
        w.noclipAt = now
    end
    for i = #w.noclipParts, 1, -1 do
        local part = w.noclipParts[i]
        if part.Parent then
            part.CanCollide = false
        else
            table.remove(w.noclipParts, i)
        end
    end
end

local function pickEscape(from, threats)
    local fb, fbScore = Vector3.new(from.X, from.Y + 40, from.Z), -math.huge
    for _, rad in ipairs({150, 250, 400, 600}) do
        local best, bestScore = nil, -math.huge
        for i = 0, 15 do
            local a = math.rad(i * 22.5)
            local p = Vector3.new(from.X + math.cos(a) * rad, from.Y + 40, from.Z + math.sin(a) * rad)
            local worst = hazardClearance(p)
            for _, t in ipairs(threats) do
                worst = math.min(worst, (p - t.pos).Magnitude - t.radius - t.safe)
            end
            if worst > bestScore then
                best, bestScore = p, worst
            end
            if worst > fbScore then
                fb, fbScore = p, worst
            end
        end
        if best and bestScore >= 0 then
            return best
        end
    end
    return fb
end

local function winTarget(pos, now)
    local w = st.win
    if w.target and w.target.Parent and now - w.scanAt < 0.15 then
        return w.target
    end
    w.scanAt = now
    local best, bestD, boss = nil, math.huge, nil
    local folder = enemiesFolder()
    if folder then
        for _, e in ipairs(folder:GetChildren()) do
            local part = bossPart(e)
            if part then
                local h = e:FindFirstChildOfClass("Humanoid")
                if not h or h.Health > 0 then
                    if isFinal(e.Name) then
                        boss = e
                    else
                        local d = (part.Position - pos).Magnitude
                        if d < bestD then
                            best, bestD = e, d
                        end
                    end
                end
            end
        end
    end
    w.boss = boss
    w.target = boss or best
    return w.target
end

local function winStep(dt)
    local w = st.win
    local r = root()
    local hum = humanoid()
    if not r or not hum then
        return
    end
    local now = os.clock()

    hum.PlatformStand = true
    r.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    r.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
    local ch = lp.Character
    if ch and (w.noclipChar ~= ch or now - w.noclipAt >= 1) then
        noclip(ch, w, now)
    elseif ch then
        noclip(ch, w, now)
    end

    local pos = r.Position
    scanAvoiders(now)
    pruneHazards(now)
    for _, rec in ipairs(st.avoiders) do
        updateAvoider(rec, now, dt)
    end

    local target = winTarget(pos, now)
    local tpart = target and bossPart(target)
    local tpos = tpart and tpart.Position

    local label
    if w.boss then
        w.bossSeen = true
        w.doneAt = nil
    elseif w.bossSeen then
        if not w.doneAt then
            w.doneAt = now
        end
        if now - w.doneAt >= cfg.win.redoDelay then
            w.bossSeen = false
            w.doneAt = nil
            st.orbiting = false
            st.run = st.run + 1
            task.spawn(startFarm, st.run)
            return
        end
        label = "Win: boss down, redo in " .. math.max(0, math.ceil(cfg.win.redoDelay - (now - w.doneAt))) .. "s"
    end

    local threats = {}
    collectOrbs(now, pos, threats)
    if w.boss then
        if now - w.movingScanAt >= 0.12 then
            w.movingScanAt = now
            w.movingThreats = movingNear(pos, now, true)
        end
        for i = #w.movingThreats, 1, -1 do
            local m = w.movingThreats[i]
            if m.part and m.part.Parent then
                threats[#threats + 1] = {
                    pos = m.part.Position,
                    radius = math.min(m.part.Size.Magnitude / 2, 40),
                    safe = cfg.dodgeSafe,
                    vel = m.vel,
                }
            else
                table.remove(w.movingThreats, i)
            end
        end
    end

    if w.escapePos and now < w.escapeUntil then
        r.CFrame = CFrame.new(w.escapePos)
        local back = tpos or w.escapePos
        if now - w.escapeFrom > 0.4 and not blockedBy(back, threats) then
            w.escapePos = nil
        end
        setStatus("Win: dodging")
        return
    end
    w.escapePos = nil

    if blockedBy(pos, threats) then
        w.escapePos = pickEscape(pos, threats)
        w.escapeUntil = now + cfg.win.escapeHold
        w.escapeFrom = now
        r.CFrame = CFrame.new(w.escapePos)
        setStatus("Win: dodging")
        return
    end

    if tpos then
        r.CFrame = CFrame.new(tpos)
        if not w.tool or not w.tool.Parent or now - w.toolAt > 1 then
            w.toolAt = now
            w.tool = findToolNamed(cfg.win.toolName)
        end
        local tool = w.tool
        if tool and equipTool(tool, hum) then
            if now - w.lastAct >= cfg.win.attackInterval then
                w.lastAct = now
                pcall(function()
                    tool:Activate()
                end)
            end
            if cfg.win.click and now - w.lastClick >= cfg.win.clickInterval then
                w.lastClick = now
                clickCenter()
            end
        elseif not tool then
            label = "Win: no saw tool found"
        end
        if not label then
            label = (w.boss and "Win: killing boss " or "Win: killing ") .. target.Name
        end
    elseif not label then
        label = "Win: waiting for enemies"
    end
    setStatus(label)
end

local function stripText(text)
    local t = tostring(text):gsub("<[^>]+>", ""):lower()
    return t:match("^%s*(.-)%s*$")
end

local function onChat(text)
    local t = stripText(text)
    if t == "" or not st.mode then
        return
    end
    local now = os.clock()
    if t == st.lastChatKey and now - st.lastChatAt < 1.5 then
        return
    end
    st.lastChatKey = t
    st.lastChatAt = now

    if t:find("forcefield", 1, true) then
        if t:find("ready", 1, true) then
            if st.recovering then
                st.ffReady = true
            end
            return
        end
        if st.mode == "astral" then
            for _, w in ipairs(cfg.ffBreakWords) do
                if t:find(w, 1, true) then
                    st.ffFlag = true
                    return
                end
            end
        end
    end

end

pcall(function()
    conns[#conns + 1] = game:GetService("TextChatService").MessageReceived:Connect(function(msg)
        if msg.TextSource then
            return
        end
        onChat(msg.Text)
    end)
end)

pcall(function()
    local events = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
    local ev = events and events:FindFirstChild("OnMessageDoneFiltering")
    if ev then
        conns[#conns + 1] = ev.OnClientEvent:Connect(function(data)
            if type(data) ~= "table" or not data.Message then
                return
            end
            local speaker = data.FromSpeaker
            if speaker and speaker ~= "" and Players:FindFirstChild(speaker) then
                return
            end
            onChat(data.Message)
        end)
    end
end)

if cfg.chatGuiFallback then
    pcall(function()
        conns[#conns + 1] = CoreGui.DescendantAdded:Connect(function(obj)
            if not (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then
                return
            end
            if not (obj:FindFirstAncestor("ExperienceChat") or obj:FindFirstAncestor("Chat")) then
                return
            end
            local function check()
                local txt = obj.Text
                if txt and #txt > 0 and #txt < 200 then
                    onChat(txt)
                end
            end
            check()
            conns[#conns + 1] = obj:GetPropertyChangedSignal("Text"):Connect(check)
        end)
    end)
end

local function checkDeath()
    local now = os.clock()
    if now - st.orbitStart < cfg.deathGrace then
        return
    end
    local c = lp.Character
    local hum = humanoid()
    local r = root()
    local dead = false
    if st.charRef and c ~= st.charRef then
        dead = true
    elseif hum and hum.Health <= 0 then
        dead = true
    elseif not hum or not r then
        st.missingSince = st.missingSince or now
        if now - st.missingSince > cfg.missingTimeout then
            dead = true
        end
    else
        st.missingSince = nil
    end
    if dead then
        st.missingSince = nil
        local old = st.charRef or c
        task.spawn(handleDeath, old)
    end
end

conns[#conns + 1] = RunService.Heartbeat:Connect(function(dt)
    local uiNow = os.clock()

    -- Accumulate severe frame stalls; a few isolated slow frames won't trigger emergency mode.
    if dt >= 0.22 then
        st.lagSamples = st.lagSamples + 1
    else
        st.lagSamples = math.max(0, st.lagSamples - 0.5)
    end
    if st.lagSamples >= 2 and not st.antiLagExtreme and uiNow - st.lastDitchAt >= 45 then
        st.lastDitchAt = uiNow
        st.lagSamples = 0
        applyAntiLag(true, true)
    end
    if uiNow - st.borrowedUiAt >= 0.5 then
        st.borrowedUiAt = uiNow
        local elapsed = st.sessionStart > 0 and math.max(0, math.floor(uiNow - st.sessionStart)) or 0
        local hours = math.floor(elapsed / 3600)
        local minutes = math.floor((elapsed % 3600) / 60)
        local seconds = elapsed % 60
        borrowedTimeValue.Text = string.format("%02d:%02d:%02d", hours, minutes, seconds)
        borrowedDeathsValue.Text = tostring(st.deaths)
    end
    if st.mode and st.orbiting then
        checkDeath()
        if st.orbiting then
            if st.mode == "win" then
                winStep(dt)
            else
                farmStep(dt)
            end
        end
    end
end)

setMode = function(newMode)
    st.run = st.run + 1
    local id = st.run
    st.mode = newMode
    env.AstralFarmEnabled = newMode ~= nil
    st.orbiting = false
    st.bossSeen = false
    st.resumeAt = 0
    st.holdUntil = 0
    st.avoiders = {}
    st.avMap = {}
    st.orbs = {}
    st.orbCount = 0
    st.hazards = {}
    st.hazardCount = 0
    st.deaths = 0
    st.sessionStart = newMode and os.clock() or 0
    borrowedDeathsValue.Text = "0"
    borrowedTimeValue.Text = "00:00:00"
    st.recovering = false
    st.ffReady = false
    st.ffFlag = false
    st.bonus = 0
    st.off = 0
    st.offSm = 0
    st.hum = nil
    st.win.noclipChar = nil
    st.win.noclipParts = {}
    st.win.movingScanAt = 0
    st.win.movingThreats = {}

    for name, t in pairs(toggles) do
        t.visual(name == newMode)
    end

    local h = humanoid()
    if h then
        h.PlatformStand = false
    end

    if newMode == "astral" or newMode == "win" then
        task.spawn(startFarm, id)
    else
        setStatus("Off")
    end
end