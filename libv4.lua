--============================================================
-- VOID DEV LIB v3.0 — COMPLETE BUILD
-- Key System + Plans + Trial + Coupons + Analytics + Toast
--============================================================

local GuiLibrary = {
    Name = "Void Dev lib",
    Version = "3.0.0",
    Author = "Void Dev",
    CurrentWindow = nil,
    debugPrints = false,
    NotificationsEnabled = true,
    NotificationDuration = 3,
}

--============================================================
-- [BASE] CORE — services, colors, helpers
--============================================================

local function getService(name)
    local service = game:GetService(name)
    if type(cloneref) == "function" then
        local ok, ref = pcall(cloneref, service)
        if ok and ref then service = ref end
    end
    return service
end

local TweenService     = getService("TweenService")
local UserInputService = getService("UserInputService")
local RunService       = getService("RunService")
local HttpService      = getService("HttpService")
local CoreGui          = getService("CoreGui")
local Players          = getService("Players")

local ANIM_TIME    = 0.25
local EASING_STYLE = Enum.EasingStyle.Quart
local EASING_DIR   = Enum.EasingDirection.Out

local COLORS = {
    PRIMARY    = Color3.fromRGB(22,  22,  30 ),
    SECONDARY  = Color3.fromRGB(15,  15,  22 ),
    ACCENT     = Color3.fromRGB(108, 92,  231),
    SUCCESS    = Color3.fromRGB(52,  199, 89 ),
    WARNING    = Color3.fromRGB(255, 204, 0  ),
    DANGER     = Color3.fromRGB(232, 65,  78 ),
    TEXT       = Color3.fromRGB(240, 240, 250),
    TEXT_MUTED = Color3.fromRGB(120, 120, 150),
    BORDER     = Color3.fromRGB(44,  44,  60 ),
    HOVER      = Color3.fromRGB(32,  32,  44 ),
}

local themes = {
    Dark     = { PRIMARY=Color3.fromRGB(22,22,30),    SECONDARY=Color3.fromRGB(15,15,22),   ACCENT=Color3.fromRGB(108,92,231),  SUCCESS=Color3.fromRGB(52,199,89),   WARNING=Color3.fromRGB(255,204,0),  DANGER=Color3.fromRGB(232,65,78),   TEXT=Color3.fromRGB(240,240,250), TEXT_MUTED=Color3.fromRGB(120,120,150), BORDER=Color3.fromRGB(44,44,60),   HOVER=Color3.fromRGB(32,32,44)  },
    Light    = { PRIMARY=Color3.fromRGB(248,248,255), SECONDARY=Color3.fromRGB(232,232,245), ACCENT=Color3.fromRGB(79,70,229),   SUCCESS=Color3.fromRGB(34,197,94),   WARNING=Color3.fromRGB(234,179,8),  DANGER=Color3.fromRGB(239,68,68),   TEXT=Color3.fromRGB(28,28,40),    TEXT_MUTED=Color3.fromRGB(100,100,130), BORDER=Color3.fromRGB(208,208,224),HOVER=Color3.fromRGB(218,218,235) },
    Midnight = { PRIMARY=Color3.fromRGB(12,12,20),    SECONDARY=Color3.fromRGB(8,8,16),     ACCENT=Color3.fromRGB(99,102,241),  SUCCESS=Color3.fromRGB(52,211,153),  WARNING=Color3.fromRGB(251,191,36), DANGER=Color3.fromRGB(248,113,113), TEXT=Color3.fromRGB(224,230,240), TEXT_MUTED=Color3.fromRGB(90,110,140),  BORDER=Color3.fromRGB(28,28,46),   HOVER=Color3.fromRGB(22,22,36)  },
    Forest   = { PRIMARY=Color3.fromRGB(18,28,22),    SECONDARY=Color3.fromRGB(12,20,16),   ACCENT=Color3.fromRGB(52,168,83),   SUCCESS=Color3.fromRGB(74,222,128),  WARNING=Color3.fromRGB(234,179,8),  DANGER=Color3.fromRGB(220,38,38),   TEXT=Color3.fromRGB(220,240,220), TEXT_MUTED=Color3.fromRGB(110,155,125), BORDER=Color3.fromRGB(34,54,42),   HOVER=Color3.fromRGB(26,42,32)  },
    Ocean    = { PRIMARY=Color3.fromRGB(12,22,38),    SECONDARY=Color3.fromRGB(8,16,30),    ACCENT=Color3.fromRGB(14,165,233),  SUCCESS=Color3.fromRGB(34,211,238),  WARNING=Color3.fromRGB(251,191,36), DANGER=Color3.fromRGB(244,63,94),   TEXT=Color3.fromRGB(224,238,255), TEXT_MUTED=Color3.fromRGB(90,125,170),  BORDER=Color3.fromRGB(26,48,78),   HOVER=Color3.fromRGB(18,34,58)  },
}

local function dprint(...)
    if GuiLibrary.debugPrints then print("[Void Dev lib]", ...) end
end

local AUTO_SAVE_FOLDER = "GuiLibrary_AutoSaves"
local currentPlaceId   = tostring(game.PlaceId)
local activeProfile    = "default"
local elementSetters   = {}
local elementCallbacks = {}
local dropdownLists    = {}
local dropdownClosers  = {}
local restorationQueue = {}
local isInitializing   = false
local isLoadingConfig  = false
local setupGraceUntil  = 0
local libraryConnections = {}
local rootGuis = {}
local elementIdCounts = setmetatable({}, {__mode="k"})

local function disconnectConnection(c)
    if not c then return end
    if typeof(c)=="RBXScriptConnection" then
        if c.Connected then pcall(function() c:Disconnect() end) end
    elseif type(c)=="table" and type(c.Disconnect)=="function" then
        pcall(c.Disconnect)
    end
end

local function disconnectConnections(conns)
    for i=#conns,1,-1 do
        disconnectConnection(conns[i]); conns[i]=nil
    end
end

local function safeCall(cb, ...)
    if type(cb)~="function" then return true, nil end
    local ok, result = pcall(cb, ...)
    if not ok then warn("[Void Dev lib] Callback failed: "..tostring(result)) end
    return ok, result
end

local function parentToCoreGui(screenGui)
    local ok, err = pcall(function() screenGui.Parent = CoreGui end)
    if not ok and type(gethui)=="function" then
        local huiOk, hui = pcall(gethui)
        if huiOk and hui then
            ok, err = pcall(function() screenGui.Parent = hui end)
        end
    end
    if not ok then
        pcall(function() screenGui:Destroy() end)
        warn("[Void Dev lib] Unable to parent ScreenGui: "..tostring(err))
        return false
    end
    screenGui.Archivable = false
    rootGuis[screenGui] = true
    screenGui.Destroying:Connect(function() rootGuis[screenGui] = nil end)
    return true
end

local function makeElementId(tab, label, widgetType)
    setupGraceUntil = math.max(setupGraceUntil, os.clock() + 0.5)
    local tabName   = tostring((tab and tab.Name) or "Tab"):gsub("%s+", "_")
    local labelName = tostring(label or widgetType or "Element"):gsub("%s+", "_")
    local base = tabName.."_"..labelName.."_"..tostring(widgetType or "Element")
    local counts = elementIdCounts[tab]
    if not counts then counts = {}; elementIdCounts[tab] = counts end
    counts[base] = (counts[base] or 0) + 1
    if counts[base] == 1 then return base end
    return base.."__"..tostring(counts[base])
end

local function createTween(obj, props, t)
    if not obj or not obj.Parent then return nil end
    local ti = TweenInfo.new(t or ANIM_TIME, EASING_STYLE, EASING_DIR)
    local tw = TweenService:Create(obj, ti, props)
    tw:Play(); return tw
end

local function createCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent; return c
end

local function createStroke(parent, thickness, color)
    local s = Instance.new("UIStroke")
    s.Thickness = thickness or 1
    s.Color = color or COLORS.BORDER
    s.Parent = parent; return s
end

--============================================================
-- [2] KEY SYSTEM + PLANS
--============================================================

local KeySystem = {
    Enabled      = false,
    Mode         = "local",
    ValidKeys    = {},
    Plans        = {},
    CurrentPlan  = nil,
    API_URL      = nil,
    API_KEY      = nil,
    CacheFile    = "VoidDevLib_Key.txt",
    CacheTTL     = 86400,
    SessionToken = nil,
    Verified     = false,
    OnSuccess    = nil,
    OnFail       = nil,
    OnPlanChange = nil,
    HWID         = nil,
    _promptGui   = nil,
    _busy        = false,
}

local function normalizeFeatures(f)
    local out = {}
    if type(f) ~= "table" then return out end
    for k, v in pairs(f) do
        if type(k) == "number" then
            if type(v) == "string" then out[v] = true end
        else out[k] = (v == true) end
    end
    return out
end

function KeySystem.GetHWID()
    if KeySystem.HWID then return KeySystem.HWID end
    local parts = {
        tostring(Players.LocalPlayer.UserId),
        tostring(game.PlaceId),
        tostring(game.JobId ~= "" and game.JobId or "0"),
    }
    local env = (type(getgenv)=="function" and getgenv()) or _G
    for _, fn in ipairs({
        rawget(env,"get_hwid"), rawget(env,"gethwid"),
        rawget(_G,"get_hwid"),  rawget(_G,"gethwid"),
    }) do
        if type(fn) == "function" then
            local ok, h = pcall(fn)
            if ok and type(h) == "string" and #h > 0 then
                table.insert(parts, h); break
            end
        end
    end
    local raw = table.concat(parts, "|")
    local hash = 5381
    for i=1,#raw do
        hash = ((hash * 33) + string.byte(raw,i)) % 4294967296
    end
    KeySystem.HWID = string.format("%08X", hash)
    return KeySystem.HWID
end

local function sanitizeKey(k)
    if type(k) ~= "string" then return "" end
    return (k:gsub("[^%w%-_]", "")):sub(1,64):upper()
end

local function loadCache()
    local ok, data = pcall(function()
        if isfile(KeySystem.CacheFile) then return readfile(KeySystem.CacheFile) end
    end)
    if not ok or not data or data == "" then return nil end
    local lines = {}
    for line in data:gmatch("[^\r\n]+") do table.insert(lines, line) end
    if #lines < 5 then return nil end
    local key, hwid, token, ts, plan = lines[1], lines[2], lines[3], tonumber(lines[4]) or 0, lines[5]
    if os.time() - ts > KeySystem.CacheTTL then return nil end
    if hwid ~= KeySystem.GetHWID() then return nil end
    return { key = key, hwid = hwid, token = token, ts = ts, plan = plan ~= "" and plan or nil }
end

local function saveCache(key, token, planName)
    pcall(function()
        writefile(KeySystem.CacheFile, table.concat({
            sanitizeKey(key), KeySystem.GetHWID(),
            tostring(token or ""), tostring(os.time()),
            tostring(planName or ""),
        }, "\n"))
    end)
end

function KeySystem.ClearCache()
    pcall(function()
        if isfile(KeySystem.CacheFile) then delfile(KeySystem.CacheFile) end
    end)
    KeySystem.Verified = false
    KeySystem.SessionToken = nil
    KeySystem.CurrentPlan = nil
end

local function resolvePlanEntry(entry)
    if entry == true then
        local highest
        for name, plan in pairs(KeySystem.Plans) do
            if not highest or (plan.level or 0) > (highest.level or 0) then
                highest = { name = name, level = plan.level or 0 }
            end
        end
        return highest and highest.name or nil
    end
    if type(entry) == "string" then
        return KeySystem.Plans[entry] and entry or nil
    end
    if type(entry) == "table" and entry.plan then
        return KeySystem.Plans[entry.plan] and entry.plan or nil
    end
    return nil
end

local function validateLocal(key)
    local entry = KeySystem.ValidKeys[key]
    if entry == nil then return false, { reason = "invalid_key" } end
    return true, { plan = resolvePlanEntry(entry) }
end

local function validateHWID(key)
    local entry = KeySystem.ValidKeys[key]
    if entry ~= nil then return true, { plan = resolvePlanEntry(entry) } end
    local suffix = key:match("%-([%x]+)$")
    if suffix and suffix == KeySystem.GetHWID() then
        local planName = nil
        for name, _ in pairs(KeySystem.Plans) do planName = planName or name end
        return true, { plan = planName }
    end
    return false, { reason = "invalid_key_or_hwid" }
end

local function validateRemote(key)
    if not KeySystem.API_URL then return false, { reason = "api_url_not_configured" } end
    local body = HttpService:JSONEncode({
        key = key, hwid = KeySystem.GetHWID(),
        place = game.PlaceId, user = Players.LocalPlayer.UserId,
    })
    local headers = { ["Content-Type"] = "application/json" }
    if KeySystem.API_KEY then headers["X-API-Key"] = KeySystem.API_KEY end
    local ok, result = pcall(function()
        if type(request) == "function" then
            return request({ Url = KeySystem.API_URL, Method = "POST",
                Headers = headers, Body = body, Timeout = 15 })
        elseif type(syn) == "table" and type(syn.request) == "function" then
            return syn.request({ Url = KeySystem.API_URL, Method = "POST",
                Headers = headers, Body = body })
        else
            return { Body = HttpService:PostAsync(KeySystem.API_URL, body) }
        end
    end)
    if not ok then return false, { reason = "network_error" } end
    local response = result
    if type(result) == "table" and result.Body then response = result.Body end
    if type(response) ~= "string" then return false, { reason = "invalid_response" } end
    local dOk, decoded = pcall(function() return HttpService:JSONDecode(response) end)
    if not dOk or type(decoded) ~= "table" then return false, { reason = "invalid_response" } end
    if decoded.valid == true or decoded.success == true then
        return true, { plan = decoded.plan or decoded.tier or nil,
            token = decoded.token or decoded.session or decoded.sessionId }
    end
    return false, { reason = decoded.reason or decoded.message or "invalid_key" }
end

function KeySystem.Validate(key)
    key = sanitizeKey(key)
    if key == "" then return false, { reason = "empty_key" } end
    if KeySystem.Mode == "local"  then return validateLocal(key) end
    if KeySystem.Mode == "hwid"   then return validateHWID(key) end
    if KeySystem.Mode == "remote" then return validateRemote(key) end
    return false, { reason = "unknown_mode" }
end

function KeySystem.SetPlan(planName, token)
    local plan = planName and KeySystem.Plans[planName] or nil
    if plan then
        KeySystem.CurrentPlan = {
            name = planName, level = plan.level or 0,
            label = plan.label or planName,
            color = plan.color or COLORS.ACCENT,
            features = normalizeFeatures(plan.features),
        }
    else
        KeySystem.CurrentPlan = nil
    end
    KeySystem.Verified = true
    if token then KeySystem.SessionToken = token end
    if GuiLibrary and GuiLibrary.RefreshGates then
        pcall(GuiLibrary.RefreshGates, GuiLibrary)
    end
    if GuiLibrary and GuiLibrary.UpdatePlanBadge then
        pcall(GuiLibrary.UpdatePlanBadge, GuiLibrary)
    end
    if KeySystem.OnPlanChange then
        pcall(KeySystem.OnPlanChange, planName, KeySystem.CurrentPlan)
    end
end

function KeySystem.GetPlan()      return KeySystem.CurrentPlan end
function KeySystem.GetPlanName()  return KeySystem.CurrentPlan and KeySystem.CurrentPlan.name or nil end
function KeySystem.GetPlanLabel() return KeySystem.CurrentPlan and KeySystem.CurrentPlan.label or "Nenhum" end
function KeySystem.GetPlanColor() return KeySystem.CurrentPlan and KeySystem.CurrentPlan.color or COLORS.TEXT_MUTED end

function KeySystem.HasPlan(planName)
    if next(KeySystem.Plans) == nil then return true end
    local req = KeySystem.Plans[tostring(planName or "")]
    if not req then return false end
    local cur = KeySystem.CurrentPlan
    if not cur then return false end
    return (cur.level or 0) >= (req.level or 0)
end

function KeySystem.HasFeature(feature)
    local cur = KeySystem.CurrentPlan
    if not cur or type(feature) ~= "string" then return false end
    return cur.features and cur.features[feature] == true
end

function KeySystem.ShowPrompt(onSuccess)
    if KeySystem._promptGui and KeySystem._promptGui.Parent then
        return KeySystem._promptGui
    end
    local gui = Instance.new("ScreenGui")
    gui.Name = "VoidDevLib_KeyPrompt"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 999999
    if not parentToCoreGui(gui) then return nil end
    KeySystem._promptGui = gui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 400, 0, 290)
    frame.Position = UDim2.new(0.5, -200, 0.5, -145)
    frame.BackgroundColor3 = COLORS.PRIMARY
    frame.BorderSizePixel = 0
    frame.Parent = gui
    createCorner(frame, 12); createStroke(frame, 1, COLORS.BORDER)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 44); title.BackgroundTransparency = 1
    title.Text = "🔐  Autenticação"; title.TextColor3 = COLORS.TEXT
    title.TextSize = 16; title.Font = Enum.Font.GothamBold; title.Parent = frame

    local subtitle = Instance.new("TextLabel")
    subtitle.Size = UDim2.new(1, -40, 0, 20); subtitle.Position = UDim2.new(0, 20, 0, 44)
    subtitle.BackgroundTransparency = 1; subtitle.Text = "Digite sua key para continuar"
    subtitle.TextColor3 = COLORS.TEXT_MUTED; subtitle.TextSize = 12
    subtitle.Font = Enum.Font.Gotham; subtitle.TextXAlignment = Enum.TextXAlignment.Left
    subtitle.Parent = frame

    local hwidBox = Instance.new("Frame")
    hwidBox.Size = UDim2.new(1, -40, 0, 32); hwidBox.Position = UDim2.new(0, 20, 0, 72)
    hwidBox.BackgroundColor3 = COLORS.SECONDARY; hwidBox.BorderSizePixel = 0
    hwidBox.Parent = frame
    createCorner(hwidBox, 6); createStroke(hwidBox, 1, COLORS.BORDER)

    local hwidLbl = Instance.new("TextLabel")
    hwidLbl.Size = UDim2.new(1, -90, 1, 0); hwidLbl.Position = UDim2.new(0, 10, 0, 0)
    hwidLbl.BackgroundTransparency = 1
    hwidLbl.Text = "HWID: " .. KeySystem.GetHWID()
    hwidLbl.TextColor3 = COLORS.TEXT_MUTED; hwidLbl.TextSize = 11
    hwidLbl.Font = Enum.Font.Code; hwidLbl.TextXAlignment = Enum.TextXAlignment.Left
    hwidLbl.Parent = hwidBox

    local copyBtn = Instance.new("TextButton")
    copyBtn.Size = UDim2.new(0, 70, 1, -8); copyBtn.Position = UDim2.new(1, -75, 0, 4)
    copyBtn.BackgroundColor3 = COLORS.HOVER; copyBtn.Text = "Copiar"
    copyBtn.TextColor3 = COLORS.TEXT_MUTED; copyBtn.TextSize = 10
    copyBtn.Font = Enum.Font.Gotham; copyBtn.BorderSizePixel = 0
    copyBtn.AutoButtonColor = false; copyBtn.Parent = hwidBox
    createCorner(copyBtn, 4)

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -40, 0, 42); box.Position = UDim2.new(0, 20, 0, 114)
    box.BackgroundColor3 = COLORS.SECONDARY
    box.PlaceholderText = "VOID-XXXX-XXXX"; box.PlaceholderColor3 = COLORS.TEXT_MUTED
    box.Text = ""; box.TextColor3 = COLORS.TEXT; box.TextSize = 14
    box.Font = Enum.Font.Code; box.TextXAlignment = Enum.TextXAlignment.Center
    box.BorderSizePixel = 0; box.ClearTextOnFocus = false; box.Parent = frame
    createCorner(box, 8); createStroke(box, 1, COLORS.BORDER)

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -40, 0, 22); status.Position = UDim2.new(0, 20, 0, 164)
    status.BackgroundTransparency = 1; status.Text = ""
    status.TextColor3 = COLORS.DANGER; status.TextSize = 11
    status.Font = Enum.Font.Gotham; status.Parent = frame

    local validateBtn = Instance.new("TextButton")
    validateBtn.Size = UDim2.new(1, -40, 0, 42); validateBtn.Position = UDim2.new(0, 20, 0, 194)
    validateBtn.BackgroundColor3 = COLORS.ACCENT; validateBtn.Text = "Validar Key"
    validateBtn.TextColor3 = Color3.new(1,1,1); validateBtn.TextSize = 14
    validateBtn.Font = Enum.Font.GothamBold; validateBtn.BorderSizePixel = 0
    validateBtn.AutoButtonColor = false; validateBtn.Parent = frame
    createCorner(validateBtn, 8)

    local hint = Instance.new("TextLabel")
    hint.Size = UDim2.new(1, -40, 0, 16); hint.Position = UDim2.new(0, 20, 1, -26)
    hint.BackgroundTransparency = 1
    hint.Text = "Modo: " .. string.upper(KeySystem.Mode)
    hint.TextColor3 = COLORS.TEXT_MUTED; hint.TextSize = 10
    hint.Font = Enum.Font.Code; hint.Parent = frame

    local function setStatus(text, kind)
        status.Text = text or ""
        if kind == "success" then status.TextColor3 = COLORS.SUCCESS
        elseif kind == "warn" then status.TextColor3 = COLORS.WARNING
        else status.TextColor3 = COLORS.DANGER end
    end

    local function doValidate()
        if KeySystem._busy then return end
        local key = sanitizeKey(box.Text)
        if key == "" then setStatus("Digite uma key válida", "warn"); return end
        KeySystem._busy = true
        validateBtn.Text = "Validando..."
        validateBtn.BackgroundColor3 = COLORS.WARNING
        setStatus("", "warn")

        task.spawn(function()
            local valid, data = KeySystem.Validate(key)
            task.wait(0.1)
            if valid then
                local planName = data.plan
                local planLabel = (planName and KeySystem.Plans[planName] and KeySystem.Plans[planName].label) or "Padrão"
                validateBtn.Text = "✓ Válido"
                validateBtn.BackgroundColor3 = COLORS.SUCCESS
                setStatus("Autenticado! Plano: " .. planLabel, "success")
                KeySystem.SetPlan(planName, data.token)
                saveCache(key, data.token, planName)
                if KeySystem.OnSuccess then pcall(KeySystem.OnSuccess, key, data) end
                task.wait(0.7)
                if gui and gui.Parent then gui:Destroy() end
                KeySystem._promptGui = nil
                KeySystem._busy = false
                if onSuccess then pcall(onSuccess, key, data) end
            else
                validateBtn.Text = "Validar Key"
                validateBtn.BackgroundColor3 = COLORS.ACCENT
                setStatus("✗ " .. tostring(data.reason or "key inválida"), "error")
                KeySystem._busy = false
                if KeySystem.OnFail then pcall(KeySystem.OnFail, data.reason, data) end
            end
        end)
    end

    validateBtn.MouseButton1Click:Connect(doValidate)
    box.FocusLost:Connect(function(enter) if enter then doValidate() end end)
    copyBtn.MouseButton1Click:Connect(function()
        local ok = (type(setclipboard) == "function") and pcall(setclipboard, KeySystem.GetHWID())
        copyBtn.Text = ok and "Copiado!" or "HWID"
        task.delay(1.2, function() if copyBtn.Parent then copyBtn.Text = "Copiar" end end)
    end)
    gui.Destroying:Connect(function()
        KeySystem._promptGui = nil; KeySystem._busy = false
    end)
    task.defer(function()
        if box and box.Parent then pcall(function() box:CaptureFocus() end) end
    end)
    return gui
end

function KeySystem.Check()
    if not KeySystem.Enabled then return true end
    local cached = loadCache()
    if cached then
        local ok, data = KeySystem.Validate(cached.key)
        if ok then
            KeySystem.SetPlan(data.plan or cached.plan, data.token or cached.token)
            saveCache(cached.key, data.token or cached.token, data.plan or cached.plan)
            if KeySystem.OnSuccess then pcall(KeySystem.OnSuccess, cached.key, data) end
            return true
        else
            if KeySystem.Mode == "remote" and data.reason == "network_error" and cached.plan then
                KeySystem.SetPlan(cached.plan, cached.token)
                return true
            end
            KeySystem.ClearCache()
        end
    end
    return false
end

function GuiLibrary.KeySystem_Setup(cfg)
    if type(cfg) ~= "table" then return false end
    for k, v in pairs(cfg) do
        if KeySystem[k] ~= nil or k == "ValidKeys" or k == "Plans" then
            KeySystem[k] = v
        end
    end
    return true
end

function GuiLibrary.KeySystem_IsVerified() return KeySystem.Verified == true end
function GuiLibrary.KeySystem_GetHWID()     return KeySystem.GetHWID() end
function GuiLibrary.KeySystem_GetPlan()     return KeySystem.GetPlan() end
function GuiLibrary.KeySystem_GetPlanName() return KeySystem.GetPlanName() end
function GuiLibrary.KeySystem_HasPlan(p)    return KeySystem.HasPlan(p) end
function GuiLibrary.KeySystem_HasFeature(f) return KeySystem.HasFeature(f) end
function GuiLibrary.KeySystem_ClearCache()  KeySystem.ClearCache() end

function GuiLibrary.KeySystem_AddKey(key, planName)
    key = sanitizeKey(key)
    if key == "" then return false end
    KeySystem.ValidKeys[key] = planName or true
    return true
end

function GuiLibrary.KeySystem_RemoveKey(key)
    KeySystem.ValidKeys[sanitizeKey(key)] = nil
end

function GuiLibrary.KeySystem_Logout()
    KeySystem.ClearCache()
    if KeySystem._promptGui then
        pcall(function() KeySystem._promptGui:Destroy() end)
        KeySystem._promptGui = nil
    end
end

GuiLibrary.KeySystem = KeySystem

--============================================================
-- [3] GATING SYSTEM
--============================================================

local gatedWidgets = {}

local function widgetInstance(w)
    return (w and (w.Instance or w.Frame)) or nil
end

function GuiLibrary:AddLockBadge(widget, requiredPlan)
    local inst = widgetInstance(widget)
    if not inst then return widget end
    local unlocked = KeySystem.HasPlan(requiredPlan)

    local badge = Instance.new("TextLabel")
    badge.Name = "LockBadge"
    badge.Size = UDim2.new(0, 76, 0, 18)
    badge.Position = UDim2.new(1, -82, 0.5, -9)
    badge.BackgroundColor3 = unlocked and COLORS.SUCCESS or COLORS.DANGER
    badge.Text = unlocked and "✓ " .. requiredPlan or "🔒 " .. requiredPlan
    badge.TextColor3 = Color3.new(1, 1, 1)
    badge.TextSize = 10
    badge.Font = Enum.Font.GothamBold
    badge.BorderSizePixel = 0
    badge.ZIndex = 15
    badge.Parent = inst
    createCorner(badge, 4)

    local blocker = Instance.new("TextButton")
    blocker.Name = "GateBlocker"
    blocker.Size = UDim2.new(1, 0, 1, 0)
    blocker.BackgroundTransparency = 1
    blocker.Text = ""
    blocker.BorderSizePixel = 0
    blocker.AutoButtonColor = false
    blocker.ZIndex = 20
    blocker.Visible = not unlocked
    blocker.Parent = inst

    blocker.MouseButton1Click:Connect(function()
        if not KeySystem.HasPlan(requiredPlan) then
            if GuiLibrary.CenterToast_Show then
                GuiLibrary.CenterToast_Show("Bloqueado",
                    "Requer plano " .. requiredPlan, { kind = "warning" })
            elseif GuiLibrary.CreateNotification then
                GuiLibrary:CreateNotification("Bloqueado",
                    "Requer plano " .. requiredPlan, 2, "warning")
            end
        end
    end)

    if not unlocked then
        inst.BackgroundTransparency = math.min(inst.BackgroundTransparency + 0.3, 1)
    end

    widget._gate = {
        requiredPlan = requiredPlan, badge = badge, blocker = blocker,
        unlocked = unlocked, originalBg = inst.BackgroundTransparency,
    }
    table.insert(gatedWidgets, widget)
    return widget
end

function GuiLibrary:RefreshGates()
    for _, widget in ipairs(gatedWidgets) do
        local inst = widgetInstance(widget)
        if widget._gate and inst then
            local unlocked = KeySystem.HasPlan(widget._gate.requiredPlan)
            widget._gate.unlocked = unlocked
            if widget._gate.badge and widget._gate.badge.Parent then
                widget._gate.badge.Text = unlocked and ("✓ " .. widget._gate.requiredPlan)
                                              or ("🔒 " .. widget._gate.requiredPlan)
                widget._gate.badge.BackgroundColor3 = unlocked and COLORS.SUCCESS or COLORS.DANGER
            end
            if widget._gate.blocker and widget._gate.blocker.Parent then
                widget._gate.blocker.Visible = not unlocked
            end
            inst.BackgroundTransparency = unlocked and widget._gate.originalBg
                                                    or math.min(widget._gate.originalBg + 0.3, 1)
        end
    end
end

function GuiLibrary:Gate(requiredPlan, callback)
    return function(...)
        if KeySystem.HasPlan(requiredPlan) then
            return callback(...)
        else
            if self.CenterToast_Show then
                self.CenterToast_Show("Bloqueado",
                    "Requer plano " .. tostring(requiredPlan), { kind = "warning" })
            end
        end
    end
end

function GuiLibrary:CreateGatedButton(tab, text, requiredPlan, callback)
    local btn = self:CreateButton(tab, text, self:Gate(requiredPlan, callback))
    if btn then self:AddLockBadge(btn, requiredPlan) end
    return btn
end

function GuiLibrary:CreateGatedToggle(tab, text, default, requiredPlan, callback)
    local t = self:CreateToggle(tab, text, default, self:Gate(requiredPlan, callback))
    if t then self:AddLockBadge(t, requiredPlan) end
    return t
end

function GuiLibrary:CreateGatedSlider(tab, text, min, max, default, requiredPlan, callback)
    local s = self:CreateSlider(tab, text, min, max, default, self:Gate(requiredPlan, callback))
    if s then self:AddLockBadge(s, requiredPlan) end
    return s
end

function GuiLibrary:CreateGatedDropdown(tab, text, options, requiredPlan, callback)
    local d = self:CreateDropdown(tab, text, options, self:Gate(requiredPlan, callback))
    if d then self:AddLockBadge(d, requiredPlan) end
    return d
end

function GuiLibrary:CreateGatedKeybind(tab, text, defaultKey, requiredPlan, callback)
    local k = self:CreateKeybind(tab, text, defaultKey, self:Gate(requiredPlan, callback))
    if k then self:AddLockBadge(k, requiredPlan) end
    return k
end

--============================================================
-- [4] TITLEBAR BADGE
--============================================================

function GuiLibrary:AddPlanBadge()
    local window = GuiLibrary.CurrentWindow
    if not window or not window.MainFrame then return nil end
    local tb = window.MainFrame:FindFirstChild("TitleBar")
    if not tb then return nil end

    local existing = tb:FindFirstChild("PlanBadge")
    if existing then existing:Destroy() end

    local badge = Instance.new("TextButton")
    badge.Name = "PlanBadge"
    badge.Size = UDim2.new(0, 90, 0, 22)
    badge.Position = UDim2.new(0, 105, 0.5, -11)
    badge.BackgroundColor3 = COLORS.SECONDARY
    badge.Text = ""
    badge.TextColor3 = COLORS.TEXT
    badge.TextSize = 11
    badge.Font = Enum.Font.GothamBold
    badge.BorderSizePixel = 0
    badge.AutoButtonColor = false
    badge.ZIndex = 10
    badge.Parent = tb
    createCorner(badge, 5); createStroke(badge, 1, COLORS.BORDER)

    badge.MouseButton1Click:Connect(function()
        if GuiLibrary.ShowPlanComparison then
            GuiLibrary:ShowPlanComparison()
        end
    end)

    window.PlanBadge = badge
    self:UpdatePlanBadge()
    return badge
end

function GuiLibrary:UpdatePlanBadge()
    local window = GuiLibrary.CurrentWindow
    if not window or not window.PlanBadge or not window.PlanBadge.Parent then return end
    local badge = window.PlanBadge
    local plan = KeySystem.GetPlan()
    if plan then
        badge.Text = "👑 " .. plan.label
        badge.BackgroundColor3 = plan.color or COLORS.ACCENT
        badge.TextColor3 = Color3.new(1, 1, 1)
    else
        badge.Text = "Sem plano"
        badge.BackgroundColor3 = COLORS.HOVER
        badge.TextColor3 = COLORS.TEXT_MUTED
    end
    local textLen = #badge.Text
    badge.Size = UDim2.new(0, math.max(70, textLen * 8 + 26), 0, 22)
end

--============================================================
-- [5] TRIAL SYSTEM
--============================================================

local Trial = {
    Enabled    = false,
    Duration   = 3600,
    TargetPlan = "Premium",
    FilePrefix = "VoidDevLib_Trial_",
    Active     = false,
    _timerId   = nil,
    _lastWarn  = 0,
}

local function trialFilePath()
    return Trial.FilePrefix .. KeySystem.GetHWID() .. ".txt"
end

local function readTrialRecord()
    local path = trialFilePath()
    local ok, data = pcall(function()
        if isfile(path) then return readfile(path) end
    end)
    if not ok or not data then return nil end
    local started  = tonumber(data:match("started=(%d+)"))
    local duration = tonumber(data:match("duration=(%d+)"))
    local plan     = data:match("plan=(%w+)")
    if not started then return nil end
    return { started = started, duration = duration or Trial.Duration,
             plan = plan or Trial.TargetPlan }
end

local function writeTrialRecord(plan, duration)
    pcall(function()
        writefile(trialFilePath(), string.format(
            "started=%d\nduration=%d\nplan=%s\nhwid=%s\n",
            os.time(), duration, plan, KeySystem.GetHWID()))
    end)
end

function Trial.WasUsed() return readTrialRecord() ~= nil end

function Trial.IsActive()
    local rec = readTrialRecord()
    if not rec then return false end
    return (os.time() - rec.started) < rec.duration
end

function Trial.GetRemaining()
    local rec = readTrialRecord()
    if not rec then return 0 end
    return math.max(0, rec.duration - (os.time() - rec.started))
end

function Trial._startTimer()
    if Trial._timerId then pcall(task.cancel, Trial._timerId); Trial._timerId = nil end
    Trial._timerId = task.spawn(function()
        while Trial.Active do
            local remaining = Trial.GetRemaining()
            if remaining <= 0 then Trial.Expire(); break end
            if remaining <= 300 and remaining > 295 and Trial._lastWarn ~= 300 then
                Trial._lastWarn = 300
                if GuiLibrary.CenterToast_Show then
                    GuiLibrary.CenterToast_Show("Trial",
                        "Expira em 5 minutos!", { kind = "warning" })
                end
            elseif remaining <= 60 and remaining > 55 and Trial._lastWarn ~= 60 then
                Trial._lastWarn = 60
                if GuiLibrary.CenterToast_Show then
                    GuiLibrary.CenterToast_Show("Trial",
                        "Expira em 1 minuto!", { kind = "warning" })
                end
            elseif remaining <= 10 and remaining > 5 and Trial._lastWarn ~= 10 then
                Trial._lastWarn = 10
                if GuiLibrary.CenterToast_Show then
                    GuiLibrary.CenterToast_Show("Trial",
                        "Expira em 10 segundos!", { kind = "error" })
                end
            end
            task.wait(5)
        end
    end)
end

function Trial.Start()
    if not Trial.Enabled then return false, "trial_disabled" end
    if Trial.WasUsed() then return false, "already_used" end
    if not KeySystem.Plans[Trial.TargetPlan] then
        return false, "target_plan_not_defined"
    end
    writeTrialRecord(Trial.TargetPlan, Trial.Duration)
    KeySystem.SetPlan(Trial.TargetPlan, "trial_" .. os.time())
    Trial.Active = true
    Trial._startTimer()
    return true
end

function Trial.Expire()
    Trial.Active = false
    Trial._lastWarn = 0
    if Trial._timerId then pcall(task.cancel, Trial._timerId); Trial._timerId = nil end
    local fallback = nil
    for name, plan in pairs(KeySystem.Plans) do
        if (plan.level or 0) == 1 then fallback = name; break end
    end
    KeySystem.SetPlan(fallback, nil)
    if GuiLibrary.CenterToast_Show then
        GuiLibrary.CenterToast_Show("Trial Expirado",
            "Seu trial acabou. Adquira um plano!", { kind = "warning" })
    end
end

function Trial.Reset()
    pcall(function()
        local path = trialFilePath()
        if isfile(path) then delfile(path) end
    end)
    Trial.Active = false
    Trial._lastWarn = 0
    if Trial._timerId then pcall(task.cancel, Trial._timerId); Trial._timerId = nil end
end

function Trial.ResumeIfActive()
    if not Trial.Enabled then return false end
    if Trial.IsActive() then
        local rec = readTrialRecord()
        if rec and KeySystem.Plans[rec.plan] then
            KeySystem.SetPlan(rec.plan, "trial_resumed")
            Trial.Active = true
            Trial._startTimer()
            return true
        end
    end
    return false
end

function GuiLibrary.Trial_Setup(cfg)
    if type(cfg) ~= "table" then return false end
    for k, v in pairs(cfg) do
        if Trial[k] ~= nil then Trial[k] = v end
    end
    return true
end

function GuiLibrary.Trial_Start()        return Trial.Start() end
function GuiLibrary.Trial_IsActive()     return Trial.IsActive() end
function GuiLibrary.Trial_WasUsed()      return Trial.WasUsed() end
function GuiLibrary.Trial_GetRemaining() return Trial.GetRemaining() end
function GuiLibrary.Trial_Reset()        return Trial.Reset() end

GuiLibrary.Trial = Trial

--============================================================
-- [6] PLAN COMPARISON UI
--============================================================

function GuiLibrary:ShowPlanComparison()
    local existing = CoreGui:FindFirstChild("VoidDevLib_PlanComparison")
    if existing then existing:Destroy() end

    local plans = KeySystem.Plans
    if next(plans) == nil then
        if self.CenterToast_Show then
            self.CenterToast_Show("Planos", "Nenhum plano configurado", { kind = "warning" })
        end
        return
    end

    local sorted = {}
    for name, plan in pairs(plans) do
        table.insert(sorted, { name = name, plan = plan })
    end
    table.sort(sorted, function(a, b)
        return (a.plan.level or 0) < (b.plan.level or 0)
    end)

    local allFeatures, featureSet = {}, {}
    for _, entry in ipairs(sorted) do
        for f, _ in pairs(entry.plan.features or {}) do
            if not featureSet[f] then
                featureSet[f] = true
                table.insert(allFeatures, f)
            end
        end
    end
    table.sort(allFeatures)

    local gui = Instance.new("ScreenGui")
    gui.Name = "VoidDevLib_PlanComparison"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 100000
    parentToCoreGui(gui)

    local overlay = Instance.new("TextButton")
    overlay.Size = UDim2.new(1, 0, 1, 0)
    overlay.BackgroundColor3 = Color3.new(0, 0, 0)
    overlay.BackgroundTransparency = 0.5
    overlay.Text = ""
    overlay.BorderSizePixel = 0
    overlay.AutoButtonColor = false
    overlay.Parent = gui
    overlay.MouseButton1Click:Connect(function() gui:Destroy() end)

    local panel = Instance.new("Frame")
    panel.Size = UDim2.new(0, 720, 0, 520)
    panel.Position = UDim2.new(0.5, -360, 0.5, -260)
    panel.BackgroundColor3 = COLORS.PRIMARY
    panel.BorderSizePixel = 0
    panel.Active = true
    panel.Parent = gui
    createCorner(panel, 12); createStroke(panel, 1, COLORS.BORDER)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -60, 0, 36)
    title.Position = UDim2.new(0, 20, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "👑  Comparar Planos"
    title.TextColor3 = COLORS.TEXT
    title.TextSize = 18
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = panel

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 28, 0, 28)
    closeBtn.Position = UDim2.new(1, -38, 0, 14)
    closeBtn.BackgroundColor3 = COLORS.DANGER
    closeBtn.Text = "×"
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.TextSize = 18
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.BorderSizePixel = 0
    closeBtn.AutoButtonColor = false
    closeBtn.Parent = panel
    createCorner(closeBtn, 6)
    closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

    local curPlan = KeySystem.GetPlan()
    local curLabel = Instance.new("TextLabel")
    curLabel.Size = UDim2.new(1, -40, 0, 20)
    curLabel.Position = UDim2.new(0, 20, 0, 48)
    curLabel.BackgroundTransparency = 1
    curLabel.Text = curPlan and ("Plano atual: " .. curPlan.label) or "Nenhum plano ativo"
    curLabel.TextColor3 = curPlan and curPlan.color or COLORS.TEXT_MUTED
    curLabel.TextSize = 12
    curLabel.Font = Enum.Font.Gotham
    curLabel.TextXAlignment = Enum.TextXAlignment.Left
    curLabel.Parent = panel

    local tableFrame = Instance.new("ScrollingFrame")
    tableFrame.Size = UDim2.new(1, -40, 1, -118)
    tableFrame.Position = UDim2.new(0, 20, 0, 76)
    tableFrame.BackgroundColor3 = COLORS.SECONDARY
    tableFrame.BorderSizePixel = 0
    tableFrame.ScrollBarThickness = 4
    tableFrame.ScrollBarImageColor3 = COLORS.ACCENT
    tableFrame.CanvasSize = UDim2.new(0, 0, 0, 40 + (#allFeatures + 1) * 34)
    tableFrame.Parent = panel
    createCorner(tableFrame, 8); createStroke(tableFrame, 1, COLORS.BORDER)

    local nPlans = #sorted
    local featureColW = 0.34
    local planColW = (1 - featureColW) / math.max(nPlans, 1)

    local hdr = Instance.new("Frame")
    hdr.Size = UDim2.new(1, 0, 0, 34)
    hdr.BackgroundColor3 = COLORS.PRIMARY
    hdr.BorderSizePixel = 0
    hdr.Parent = tableFrame

    local featHdr = Instance.new("TextLabel")
    featHdr.Size = UDim2.new(featureColW, 0, 1, 0)
    featHdr.Position = UDim2.new(0, 12, 0, 0)
    featHdr.BackgroundTransparency = 1
    featHdr.Text = "FEATURE"
    featHdr.TextColor3 = COLORS.TEXT_MUTED
    featHdr.TextSize = 10
    featHdr.Font = Enum.Font.GothamBold
    featHdr.TextXAlignment = Enum.TextXAlignment.Left
    featHdr.Parent = hdr

    for i, entry in ipairs(sorted) do
        local plan = entry.plan
        local colX = featureColW + (i - 1) * planColW
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(planColW, 0, 1, 0)
        lbl.Position = UDim2.new(colX, 0, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = (plan.label or entry.name)
        lbl.TextColor3 = plan.color or COLORS.TEXT
        lbl.TextSize = 11
        lbl.Font = Enum.Font.GothamBold
        lbl.TextXAlignment = Enum.TextXAlignment.Center
        lbl.Parent = hdr
    end

    for rowIdx, feature in ipairs(allFeatures) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 32)
        row.Position = UDim2.new(0, 0, 0, 34 + (rowIdx - 1) * 34)
        row.BackgroundColor3 = (rowIdx % 2 == 0) and COLORS.PRIMARY or COLORS.SECONDARY
        row.BackgroundTransparency = 0.4
        row.BorderSizePixel = 0
        row.Parent = tableFrame

        local featLbl = Instance.new("TextLabel")
        featLbl.Size = UDim2.new(featureColW, 0, 1, 0)
        featLbl.Position = UDim2.new(0, 12, 0, 0)
        featLbl.BackgroundTransparency = 1
        featLbl.Text = feature
        featLbl.TextColor3 = COLORS.TEXT
        featLbl.TextSize = 11
        featLbl.Font = Enum.Font.Gotham
        featLbl.TextXAlignment = Enum.TextXAlignment.Left
        featLbl.Parent = row

        for i, entry in ipairs(sorted) do
            local plan = entry.plan
            local colX = featureColW + (i - 1) * planColW
            local has = plan.features and plan.features[feature]
            local cell = Instance.new("TextLabel")
            cell.Size = UDim2.new(planColW, 0, 1, 0)
            cell.Position = UDim2.new(colX, 0, 0, 0)
            cell.BackgroundTransparency = 1
            cell.Text = has and "✓" or "—"
            cell.TextColor3 = has and COLORS.SUCCESS or COLORS.TEXT_MUTED
            cell.TextSize = 14
            cell.Font = Enum.Font.GothamBold
            cell.TextXAlignment = Enum.TextXAlignment.Center
            cell.Parent = row
        end
    end

    if Trial.Enabled then
        local footer = Instance.new("Frame")
        footer.Size = UDim2.new(1, -40, 0, 42)
        footer.Position = UDim2.new(0, 20, 1, -52)
        footer.BackgroundColor3 = COLORS.HOVER
        footer.BorderSizePixel = 0
        footer.Parent = panel
        createCorner(footer, 6)

        if Trial.WasUsed() then
            if Trial.IsActive() then
                local rem = Trial.GetRemaining()
                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, 0, 1, 0)
                lbl.BackgroundTransparency = 1
                lbl.Text = "⏱ Trial ativo — " .. string.format("%d:%02d restantes",
                    math.floor(rem / 60), rem % 60)
                lbl.TextColor3 = COLORS.WARNING
                lbl.TextSize = 13
                lbl.Font = Enum.Font.GothamBold
                lbl.Parent = footer
            else
                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, 0, 1, 0)
                lbl.BackgroundTransparency = 1
                lbl.Text = "✗ Trial já utilizado neste dispositivo"
                lbl.TextColor3 = COLORS.TEXT_MUTED
                lbl.TextSize = 12
                lbl.Font = Enum.Font.Gotham
                lbl.Parent = footer
            end
        else
            local trialBtn = Instance.new("TextButton")
            trialBtn.Size = UDim2.new(1, 0, 1, 0)
            trialBtn.BackgroundColor3 = COLORS.SUCCESS
            trialBtn.Text = string.format("🎁  Iniciar Trial Grátis — %d min de %s",
                math.floor(Trial.Duration / 60), Trial.TargetPlan)
            trialBtn.TextColor3 = Color3.new(1, 1, 1)
            trialBtn.TextSize = 13
            trialBtn.Font = Enum.Font.GothamBold
            trialBtn.BorderSizePixel = 0
            trialBtn.AutoButtonColor = false
            trialBtn.Parent = footer
            createCorner(trialBtn, 6)

            trialBtn.MouseButton1Click:Connect(function()
                local ok, err = Trial.Start()
                if ok then
                    gui:Destroy()
                    if GuiLibrary.CenterToast_Show then
                        GuiLibrary.CenterToast_Show("Trial Iniciado",
                            "Aproveite " .. Trial.TargetPlan, { kind = "success" })
                    end
                else
                    if GuiLibrary.CenterToast_Show then
                        GuiLibrary.CenterToast_Show("Trial",
                            "Erro: " .. tostring(err), { kind = "error" })
                    end
                end
            end)
        end
    end

    return gui
end

--============================================================
-- [7] ANALYTICS SYSTEM
--============================================================

local Analytics = {
    Enabled    = false,
    File       = "VoidDevLib_Analytics.json",
    SessionId  = nil,
    Events     = {},
    MaxEvents  = 500,
    _loaded    = false,
    _saveTimer = nil,
}

local function analyticsLoad()
    if Analytics._loaded then return end
    Analytics._loaded = true
    pcall(function()
        if isfile(Analytics.File) then
            local raw = readfile(Analytics.File)
            local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
            if ok and type(data) == "table" then
                Analytics.Events = data.events or {}
                Analytics.SessionId = data.sessionId
            end
        end
    end)
end

local function analyticsSave()
    if Analytics._saveTimer then pcall(task.cancel, Analytics._saveTimer); Analytics._saveTimer = nil end
    Analytics._saveTimer = task.delay(2, function()
        Analytics._saveTimer = nil
        pcall(function()
            if #Analytics.Events > Analytics.MaxEvents then
                local trimmed = {}
                for i = #Analytics.Events - Analytics.MaxEvents + 1, #Analytics.Events do
                    table.insert(trimmed, Analytics.Events[i])
                end
                Analytics.Events = trimmed
            end
            writefile(Analytics.File, HttpService:JSONEncode({
                sessionId = Analytics.SessionId,
                hwid = KeySystem.GetHWID(),
                updatedAt = os.time(),
                events = Analytics.Events,
            }))
        end)
    end)
end

function Analytics.Init()
    if not Analytics.Enabled then return end
    analyticsLoad()
    if not Analytics.SessionId then
        Analytics.SessionId = "sess_" .. tostring(os.time()) .. "_" ..
            tostring(math.random(100000, 999999))
    end
    Analytics.Log("session_start", {
        plan = KeySystem.GetPlanName(),
        planLabel = KeySystem.GetPlanLabel(),
        place = game.PlaceId,
    })
end

function Analytics.Log(event, data)
    if not Analytics.Enabled then return end
    analyticsLoad()
    table.insert(Analytics.Events, { t = os.time(), ev = event, data = data or {} })
    analyticsSave()
end

function Analytics.GetSummary()
    analyticsLoad()
    local summary = {
        totalEvents = #Analytics.Events, sessions = 0,
        plans = {}, features = {},
        trials = { started = 0, expired = 0 },
        logouts = 0,
    }
    for _, ev in ipairs(Analytics.Events) do
        if ev.ev == "session_start" then
            summary.sessions = summary.sessions + 1
            local p = ev.data and ev.data.plan or "none"
            summary.plans[p] = (summary.plans[p] or 0) + 1
        elseif ev.ev == "feature_used" then
            local f = ev.data and ev.data.feature
            if f then summary.features[f] = (summary.features[f] or 0) + 1 end
        elseif ev.ev == "trial_started" then
            summary.trials.started = summary.trials.started + 1
        elseif ev.ev == "trial_expired" then
            summary.trials.expired = summary.trials.expired + 1
        elseif ev.ev == "logout" then
            summary.logouts = summary.logouts + 1
        end
    end
    return summary
end

function Analytics.Export()
    analyticsLoad()
    return HttpService:JSONEncode({
        exportedAt = os.time(),
        hwid = KeySystem.GetHWID(),
        summary = Analytics.GetSummary(),
        events = Analytics.Events,
    })
end

function Analytics.Clear()
    Analytics.Events = {}
    Analytics.SessionId = nil
    Analytics._loaded = false
    pcall(function()
        if isfile(Analytics.File) then delfile(Analytics.File) end
    end)
end

do
    local origPlanChange = KeySystem.OnPlanChange
    KeySystem.OnPlanChange = function(planName, planObj)
        if Analytics.Enabled then
            Analytics.Log("plan_change", { plan = planName,
                planLabel = planObj and planObj.label or nil })
        end
        if origPlanChange then pcall(origPlanChange, planName, planObj) end
    end
    local origSuccess = KeySystem.OnSuccess
    KeySystem.OnSuccess = function(key, data)
        if Analytics.Enabled then Analytics.Log("auth_success", { plan = data and data.plan }) end
        if origSuccess then pcall(origSuccess, key, data) end
    end
    local origFail = KeySystem.OnFail
    KeySystem.OnFail = function(reason, data)
        if Analytics.Enabled then Analytics.Log("auth_fail", { reason = reason }) end
        if origFail then pcall(origFail, reason, data) end
    end
end

function GuiLibrary.Analytics_Setup(cfg)
    if type(cfg) ~= "table" then return false end
    for k, v in pairs(cfg) do
        if Analytics[k] ~= nil then Analytics[k] = v end
    end
    return true
end

function GuiLibrary.Analytics_Log(event, data) Analytics.Log(event, data) end
function GuiLibrary.Analytics_GetSummary()     return Analytics.GetSummary() end
function GuiLibrary.Analytics_Export()         return Analytics.Export() end
function GuiLibrary.Analytics_Clear()          Analytics.Clear() end

GuiLibrary.Analytics = Analytics

--============================================================
-- [8] COUPON SYSTEM
--============================================================

local Coupons = {
    Enabled      = false,
    RedeemFile   = "VoidDevLib_Coupons.json",
    ActiveCoupons = {},
    Definitions  = {},
    _redeemed    = {},
    _loaded      = false,
    _timerId     = nil,
}

local function couponsLoad()
    if Coupons._loaded then return end
    Coupons._loaded = true
    pcall(function()
        if isfile(Coupons.RedeemFile) then
            local raw = readfile(Coupons.RedeemFile)
            local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
            if ok and type(data) == "table" then
                Coupons._redeemed = data.redeemed or {}
                Coupons.ActiveCoupons = data.active or {}
            end
        end
    end)
end

local function couponsSave()
    pcall(function()
        writefile(Coupons.RedeemFile, HttpService:JSONEncode({
            hwid = KeySystem.GetHWID(),
            redeemed = Coupons._redeemed,
            active = Coupons.ActiveCoupons,
        }))
    end)
end

function Coupons.Redeem(code)
    if not Coupons.Enabled then return false, "coupons_disabled" end
    couponsLoad()
    code = tostring(code or ""):upper():gsub("%s+", "")
    if code == "" then return false, "empty_code" end
    local def = Coupons.Definitions[code]
    if not def then return false, "invalid_code" end
    if Coupons._redeemed[code] then return false, "already_redeemed" end
    if def.expiresAt and os.time() > def.expiresAt then return false, "coupon_expired" end
    if def.maxUses and def.uses and def.uses >= def.maxUses then return false, "coupon_exhausted" end
    if not KeySystem.Plans[def.plan] then return false, "invalid_plan" end

    local now = os.time()
    local expiresAt = now + (def.duration or 3600)
    Coupons._redeemed[code] = now
    Coupons.ActiveCoupons[code] = { plan = def.plan, grantedAt = now, expiresAt = expiresAt }
    couponsSave()
    Coupons._applyActivePlan()
    Coupons._startTimer()
    return true, { plan = def.plan, expiresAt = expiresAt, remaining = expiresAt - now }
end

function Coupons._applyActivePlan()
    couponsLoad()
    local now = os.time()
    local bestPlan, bestExpiry = nil, 0
    for code, info in pairs(Coupons.ActiveCoupons) do
        if info.expiresAt <= now then
            Coupons.ActiveCoupons[code] = nil
        elseif info.expiresAt > bestExpiry then
            bestPlan = info.plan; bestExpiry = info.expiresAt
        end
    end
    if bestPlan then KeySystem.SetPlan(bestPlan, "coupon") end
    couponsSave()
end

function Coupons._startTimer()
    if Coupons._timerId then pcall(task.cancel, Coupons._timerId); Coupons._timerId = nil end
    Coupons._timerId = task.spawn(function()
        while Coupons.Enabled do
            local now = os.time()
            local anyExpired = false
            for code, info in pairs(Coupons.ActiveCoupons) do
                if info.expiresAt <= now then
                    Coupons.ActiveCoupons[code] = nil
                    anyExpired = true
                    if GuiLibrary.CenterToast_Show then
                        GuiLibrary.CenterToast_Show("Cupom",
                            "Cupom " .. code .. " expirou.", { kind = "warning" })
                    end
                    Analytics.Log("coupon_expired", { code = code })
                elseif info.expiresAt - now <= 60 and not info._warned then
                    info._warned = true
                    if GuiLibrary.CenterToast_Show then
                        GuiLibrary.CenterToast_Show("Cupom",
                            "Cupom " .. code .. " expira em 1 minuto!", { kind = "warning" })
                    end
                end
            end
            if anyExpired then
                couponsSave()
                local fallback = nil
                for name, plan in pairs(KeySystem.Plans) do
                    if (plan.level or 0) == 1 then fallback = name; break end
                end
                KeySystem.SetPlan(fallback, nil)
            end
            task.wait(5)
        end
    end)
end

function Coupons.ListActive()
    couponsLoad()
    local now = os.time()
    local out = {}
    for code, info in pairs(Coupons.ActiveCoupons) do
        if info.expiresAt > now then
            out[code] = { plan = info.plan,
                remaining = info.expiresAt - now, expiresAt = info.expiresAt }
        end
    end
    return out
end

function Coupons.ClearUsed()
    Coupons._redeemed = {}
    Coupons.ActiveCoupons = {}
    couponsSave()
end

function GuiLibrary.Coupon_Setup(cfg)
    if type(cfg) ~= "table" then return false end
    for k, v in pairs(cfg) do
        if Coupons[k] ~= nil or k == "Definitions" then Coupons[k] = v end
    end
    return true
end

function GuiLibrary.Coupon_Redeem(code)  return Coupons.Redeem(code) end
function GuiLibrary.Coupon_ListActive()  return Coupons.ListActive() end
function GuiLibrary.Coupon_ClearUsed()   Coupons.ClearUsed() end

GuiLibrary.Coupons = Coupons

--============================================================
-- [9] CENTER TOAST
--============================================================

local CenterToast = { Duration = 3, _queue = {}, _active = false }

function CenterToast.Show(title, message, opts)
    opts = opts or {}
    if opts.queue then
        table.insert(CenterToast._queue, { title = title, message = message, opts = opts })
        if not CenterToast._active then CenterToast._processQueue() end
        return
    end
    CenterToast._display(title, message, opts)
end

function CenterToast._processQueue()
    if CenterToast._active or #CenterToast._queue == 0 then return end
    CenterToast._active = true
    local first = table.remove(CenterToast._queue, 1)
    CenterToast._display(first.title, first.message, first.opts, function()
        CenterToast._active = false
        task.wait(0.3)
        CenterToast._processQueue()
    end)
end

function CenterToast._display(title, message, opts, onComplete)
    local gui = Instance.new("ScreenGui")
    gui.Name = "VoidDevLib_CenterToast"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 100001
    parentToCoreGui(gui)

    local kind = opts.kind or "info"
    local colors = { info = COLORS.ACCENT, success = COLORS.SUCCESS,
                     warning = COLORS.WARNING, error = COLORS.DANGER }
    local accent = opts.color or colors[kind] or COLORS.ACCENT

    local container = Instance.new("Frame")
    container.Size = UDim2.new(0, 440, 0, 130)
    container.Position = UDim2.new(0.5, -220, 0.5, -65)
    container.BackgroundColor3 = COLORS.PRIMARY
    container.BorderSizePixel = 0
    container.Parent = gui
    createCorner(container, 14); createStroke(container, 2, accent)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 5, 1, -20)
    bar.Position = UDim2.new(0, 10, 0, 10)
    bar.BackgroundColor3 = accent
    bar.BorderSizePixel = 0
    bar.Parent = container
    createCorner(bar, 3)

    local icons = { info = "ℹ", success = "✓", warning = "⚠", error = "✕" }
    local icon = Instance.new("TextLabel")
    icon.Size = UDim2.new(0, 40, 0, 40)
    icon.Position = UDim2.new(0, 26, 0, 18)
    icon.BackgroundColor3 = accent
    icon.BackgroundTransparency = 0.85
    icon.Text = icons[kind] or "ℹ"
    icon.TextColor3 = accent
    icon.TextSize = 22
    icon.Font = Enum.Font.GothamBold
    icon.BorderSizePixel = 0
    icon.Parent = container
    createCorner(icon, 20)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -90, 0, 24)
    titleLbl.Position = UDim2.new(0, 76, 0, 20)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = title or ""
    titleLbl.TextColor3 = COLORS.TEXT
    titleLbl.TextSize = 15
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = container

    local msgLbl = Instance.new("TextLabel")
    msgLbl.Size = UDim2.new(1, -90, 0, 40)
    msgLbl.Position = UDim2.new(0, 76, 0, 46)
    msgLbl.BackgroundTransparency = 1
    msgLbl.Text = message or ""
    msgLbl.TextColor3 = COLORS.TEXT_MUTED
    msgLbl.TextSize = 13
    msgLbl.Font = Enum.Font.Gotham
    msgLbl.TextXAlignment = Enum.TextXAlignment.Left
    msgLbl.TextYAlignment = Enum.TextYAlignment.Top
    msgLbl.TextWrapped = true
    msgLbl.Parent = container

    local duration = opts.duration or CenterToast.Duration
    local progTrack = Instance.new("Frame")
    progTrack.Size = UDim2.new(1, -36, 0, 3)
    progTrack.Position = UDim2.new(0, 26, 1, -14)
    progTrack.BackgroundColor3 = COLORS.BORDER
    progTrack.BorderSizePixel = 0
    progTrack.Parent = container
    createCorner(progTrack, 2)

    local progFill = Instance.new("Frame")
    progFill.Size = UDim2.new(1, 0, 1, 0)
    progFill.BackgroundColor3 = accent
    progFill.BorderSizePixel = 0
    progFill.Parent = progTrack
    createCorner(progFill, 2)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 26, 0, 26)
    closeBtn.Position = UDim2.new(1, -34, 0, 10)
    closeBtn.BackgroundColor3 = COLORS.HOVER
    closeBtn.Text = "×"
    closeBtn.TextColor3 = COLORS.TEXT_MUTED
    closeBtn.TextSize = 16
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.BorderSizePixel = 0
    closeBtn.AutoButtonColor = false
    closeBtn.Parent = container
    createCorner(closeBtn, 6)

    container.Position = UDim2.new(0.5, -220, 0.5, -40)
    container.Size = UDim2.new(0, 440, 0, 0)
    createTween(container, {
        Position = UDim2.new(0.5, -220, 0.5, -65),
        Size = UDim2.new(0, 440, 0, 130),
    })

    local startTime = tick()
    local closing = false
    local function close()
        if closing then return end
        closing = true
        createTween(container, {
            Size = UDim2.new(0, 440, 0, 0),
            Position = UDim2.new(0.5, -220, 0.5, -40),
        })
        task.wait(0.25)
        if gui and gui.Parent then gui:Destroy() end
        if onComplete then pcall(onComplete) end
    end

    closeBtn.MouseButton1Click:Connect(close)

    task.spawn(function()
        while not closing and container.Parent do
            local elapsed = tick() - startTime
            local pct = math.clamp(1 - (elapsed / duration), 0, 1)
            progFill.Size = UDim2.new(pct, 0, 1, 0)
            if pct <= 0 then close(); break end
            task.wait(0.05)
        end
    end)

    return gui
end

function CenterToast.Clear()
    local existing = CoreGui:FindFirstChild("VoidDevLib_CenterToast")
    while existing do
        existing:Destroy()
        existing = CoreGui:FindFirstChild("VoidDevLib_CenterToast")
    end
    CenterToast._queue = {}
    CenterToast._active = false
end

function GuiLibrary.CenterToast_Show(title, message, opts)
    CenterToast.Show(title, message, opts)
end

function GuiLibrary.CenterToast_Clear() CenterToast.Clear() end

GuiLibrary.CenterToast = CenterToast

--============================================================
-- [10] MINIMAL UI CONSTRUCTORS (CreateWindow/Tab/Widgets)
-- Se sua lib já tem essas funções, substitua este bloco
--============================================================

function GuiLibrary:SetTheme(themeName, instant)
    local selected = themes[tostring(themeName or "")]
    if not selected then return false end
    for key, color in pairs(selected) do COLORS[key] = color end
    return true
end

function GuiLibrary:GetThemes()
    local names = {}
    for name in pairs(themes) do names[#names+1] = name end
    table.sort(names); return names
end

function GuiLibrary:CreateNotification(title, message, duration, kind)
    if not GuiLibrary.NotificationsEnabled then return end
    CenterToast.Show(title, message, { kind = kind or "info",
        duration = duration or GuiLibrary.NotificationDuration })
end

function GuiLibrary:CreateWindow(title)
    title = tostring(title or "Void Dev lib")

    local gui = Instance.new("ScreenGui")
    gui.Name = "VoidDevLib_" .. title
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    if not parentToCoreGui(gui) then return nil end

    local main = Instance.new("Frame")
    main.Name = "MainFrame"
    main.Size = UDim2.new(0, 600, 0, 400)
    main.Position = UDim2.new(0.5, -300, 0.5, -200)
    main.BackgroundColor3 = COLORS.PRIMARY
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    main.Parent = gui
    createCorner(main, 10); createStroke(main, 1, COLORS.BORDER)

    local titleBar = Instance.new("Frame")
    titleBar.Name = "TitleBar"
    titleBar.Size = UDim2.new(1, 0, 0, 40)
    titleBar.BackgroundColor3 = COLORS.SECONDARY
    titleBar.BorderSizePixel = 0
    titleBar.Parent = main

    local titleAccent = Instance.new("Frame")
    titleAccent.Name = "TitleAccent"
    titleAccent.Size = UDim2.new(0, 3, 1, -12)
    titleAccent.Position = UDim2.new(0, 10, 0, 6)
    titleAccent.BackgroundColor3 = COLORS.ACCENT
    titleAccent.BorderSizePixel = 0
    titleAccent.Parent = titleBar

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "TitleLabel"
    titleLabel.Size = UDim2.new(1, -200, 1, 0)
    titleLabel.Position = UDim2.new(0, 20, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = COLORS.TEXT
    titleLabel.TextSize = 14
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = titleBar

    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "CloseButton"
    closeBtn.Size = UDim2.new(0, 28, 0, 28)
    closeBtn.Position = UDim2.new(1, -36, 0.5, -14)
    closeBtn.BackgroundColor3 = COLORS.DANGER
    closeBtn.Text = "×"
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.TextSize = 16
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.BorderSizePixel = 0
    closeBtn.AutoButtonColor = false
    closeBtn.Parent = titleBar
    createCorner(closeBtn, 6)
    closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

    local contentFrame = Instance.new("Frame")
    contentFrame.Name = "ContentFrame"
    contentFrame.Size = UDim2.new(1, 0, 1, -40)
    contentFrame.Position = UDim2.new(0, 0, 0, 40)
    contentFrame.BackgroundTransparency = 1
    contentFrame.Parent = main

    local tabBar = Instance.new("Frame")
    tabBar.Name = "TabBar"
    tabBar.Size = UDim2.new(1, 0, 0, 36)
    tabBar.BackgroundColor3 = COLORS.SECONDARY
    tabBar.BorderSizePixel = 0
    tabBar.Parent = contentFrame

    local tabList = Instance.new("Frame")
    tabList.Name = "TabList"
    tabList.Size = UDim2.new(1, -20, 1, 0)
    tabList.Position = UDim2.new(0, 10, 0, 0)
    tabList.BackgroundTransparency = 1
    tabList.Parent = tabBar

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Padding = UDim.new(0, 4)
    tabLayout.Parent = tabList

    local tabSeparator = Instance.new("Frame")
    tabSeparator.Name = "TabBarSeparator"
    tabSeparator.Size = UDim2.new(1, 0, 0, 1)
    tabSeparator.Position = UDim2.new(0, 0, 1, -1)
    tabSeparator.BackgroundColor3 = COLORS.BORDER
    tabSeparator.BorderSizePixel = 0
    tabSeparator.Parent = tabBar

    -- Drag
    local dragging, dragStart, startPos
    titleBar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or
           inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = inp.Position; startPos = main.Position
            inp.Changed:Connect(function()
                if not dragging then return end
                if inp.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or
                         inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale,
                startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    local window = {
        MainFrame = main, Gui = gui, Tabs = {}, CurrentTab = nil,
        CurrentSize = UDim2.new(0, 600, 0, 400),
    }

    function window:CreateTab(name)
        name = tostring(name or "Tab")
        local tabBtn = Instance.new("TextButton")
        tabBtn.Size = UDim2.new(0, 100, 1, 0)
        tabBtn.BackgroundTransparency = 1
        tabBtn.Text = name
        tabBtn.TextColor3 = COLORS.TEXT_MUTED
        tabBtn.TextSize = 12
        tabBtn.Font = Enum.Font.Gotham
        tabBtn.BorderSizePixel = 0
        tabBtn.AutoButtonColor = false
        tabBtn.Parent = tabList

        local indicator = Instance.new("Frame")
        indicator.Name = "TabIndicator"
        indicator.Size = UDim2.new(1, 0, 0, 2)
        indicator.Position = UDim2.new(0, 0, 1, -2)
        indicator.BackgroundColor3 = COLORS.ACCENT
        indicator.BackgroundTransparency = 1
        indicator.BorderSizePixel = 0
        indicator.Parent = tabBtn

        local content = Instance.new("ScrollingFrame")
        content.Size = UDim2.new(1, 0, 1, -36)
        content.Position = UDim2.new(0, 0, 0, 36)
        content.BackgroundTransparency = 1
        content.BorderSizePixel = 0
        content.ScrollBarThickness = 4
        content.ScrollBarImageColor3 = COLORS.ACCENT
        content.CanvasSize = UDim2.new(0, 0, 0, 0)
        content.Visible = false
        content.Parent = contentFrame

        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 6)
        layout.Parent = content

        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 8); pad.PaddingBottom = UDim.new(0, 8)
        pad.PaddingLeft = UDim.new(0, 8); pad.PaddingRight = UDim.new(0, 8)
        pad.Parent = content

        local tab = { Name = name, Button = tabBtn, Content = content, Elements = {} }
        window.Tabs[name] = tab

        local function select()
            for _, t in pairs(window.Tabs) do
                t.Content.Visible = false
                t.Button.TextColor3 = COLORS.TEXT_MUTED
                t.Button.Font = Enum.Font.Gotham
                local ind = t.Button:FindFirstChild("TabIndicator")
                if ind then ind.BackgroundTransparency = 1 end
            end
            content.Visible = true
            tabBtn.TextColor3 = COLORS.TEXT
            tabBtn.Font = Enum.Font.GothamBold
            indicator.BackgroundTransparency = 0
            window.CurrentTab = name
        end
        tabBtn.MouseButton1Click:Connect(select)

        -- Auto-select primeira tab
        if not window.CurrentTab then select() end

        return tab
    end

    function window:SetSize(w, h)
        window.CurrentSize = UDim2.new(0, w, 0, h)
        main.Size = window.CurrentSize
    end

    window:SetSize(600, 400)
    GuiLibrary.CurrentWindow = window
    return window
end

--============================================================
-- [11] WIDGET CONSTRUCTORS
--============================================================

function GuiLibrary:CreateButton(tab, text, callback)
    if not tab or not tab.Content then return nil end
    text = tostring(text or "Button")
    local btn = Instance.new("TextButton")
    btn.Name = text .. "Button"
    btn.Size = UDim2.new(1, 0, 0, 38)
    btn.BackgroundColor3 = COLORS.ACCENT
    btn.Text = text
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Parent = tab.Content
    createCorner(btn, 8)

    btn.MouseButton1Click:Connect(function()
        if callback then safeCall(callback) end
    end)
    btn.MouseEnter:Connect(function()
        createTween(btn, { BackgroundColor3 = COLORS.HOVER })
    end)
    btn.MouseLeave:Connect(function()
        createTween(btn, { BackgroundColor3 = COLORS.ACCENT })
    end)

    table.insert(tab.Elements, btn)
    return { Instance = btn, Frame = btn, SetText = function(t) btn.Text = t end }
end

function GuiLibrary:CreateToggle(tab, text, default, callback)
    if not tab or not tab.Content then return nil end
    text = tostring(text or "Toggle")
    local f = Instance.new("Frame")
    f.Name = text .. "Toggle"
    f.Size = UDim2.new(1, 0, 0, 40)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = COLORS.TEXT
    lbl.TextSize = 13
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local sw = Instance.new("TextButton")
    sw.Name = "ToggleSwitch"
    sw.Size = UDim2.new(0, 44, 0, 24)
    sw.Position = UDim2.new(1, -54, 0.5, -12)
    sw.BackgroundColor3 = default and COLORS.SUCCESS or COLORS.BORDER
    sw.Text = ""
    sw.BorderSizePixel = 0
    sw.AutoButtonColor = false
    sw.Parent = f
    createCorner(sw, 12)

    local ind = Instance.new("Frame")
    ind.Name = "Indicator"
    ind.Size = UDim2.new(0, 18, 0, 18)
    ind.Position = default and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
    ind.BackgroundColor3 = Color3.new(1, 1, 1)
    ind.BorderSizePixel = 0
    ind.Parent = sw
    createCorner(ind, 9)

    local isToggled = default or false
    f:SetAttribute("ToggleState", isToggled and 1 or 0)

    local function setState(state)
        isToggled = state and true or false
        createTween(sw, { BackgroundColor3 = isToggled and COLORS.SUCCESS or COLORS.BORDER })
        createTween(ind, { Position = isToggled and UDim2.new(1, -21, 0.5, -9)
                                            or UDim2.new(0, 3, 0.5, -9) })
        f:SetAttribute("ToggleState", isToggled and 1 or 0)
    end

    sw.MouseButton1Click:Connect(function()
        setState(not isToggled)
        safeCall(callback, isToggled)
    end)

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f,
        GetValue = function() return isToggled end,
        SetValue = function(v) setState(v) end,
    }
end

function GuiLibrary:CreateSlider(tab, text, min, max, default, callback)
    if not tab or not tab.Content then return nil end
    text = tostring(text or "Slider")
    min = tonumber(min) or 0
    max = tonumber(max) or (min + 100)
    if max <= min then max = min + 1 end
    default = math.clamp(tonumber(default) or min, min, max)

    local f = Instance.new("Frame")
    f.Name = text .. "Slider"
    f.Size = UDim2.new(1, 0, 0, 54)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.65, 0, 0, 22)
    lbl.Position = UDim2.new(0, 14, 0, 8)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = COLORS.TEXT
    lbl.TextSize = 13
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local val = Instance.new("TextLabel")
    val.Size = UDim2.new(0.35, -14, 0, 22)
    val.Position = UDim2.new(0.65, 0, 0, 8)
    val.BackgroundTransparency = 1
    val.Text = tostring(default)
    val.TextColor3 = COLORS.ACCENT
    val.TextSize = 13
    val.Font = Enum.Font.GothamBold
    val.TextXAlignment = Enum.TextXAlignment.Right
    val.Parent = f

    local track = Instance.new("Frame")
    track.Name = "SliderTrack"
    track.Size = UDim2.new(1, -28, 0, 6)
    track.Position = UDim2.new(0, 14, 1, -20)
    track.BackgroundColor3 = COLORS.BORDER
    track.BorderSizePixel = 0
    track.Parent = f
    createCorner(track, 3)

    local fill = Instance.new("Frame")
    fill.Name = "SliderFill"
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = COLORS.ACCENT
    fill.BorderSizePixel = 0
    fill.Parent = track
    createCorner(fill, 3)

    local handle = Instance.new("TextButton")
    handle.Name = "SliderHandle"
    handle.Size = UDim2.new(0, 18, 0, 18)
    handle.Position = UDim2.new(0, -9, 0.5, -9)
    handle.BackgroundColor3 = Color3.new(1, 1, 1)
    handle.Text = ""
    handle.BorderSizePixel = 0
    handle.AutoButtonColor = false
    handle.ZIndex = 2
    handle.Parent = track
    createCorner(handle, 9); createStroke(handle, 1.5, COLORS.ACCENT)

    local cur = default
    local dragging = false
    local curPct = (cur - min) / (max - min)

    local function update(v)
        cur = math.clamp(tonumber(v) or cur, min, max)
        curPct = (cur - min) / (max - min)
        fill.Size = UDim2.new(curPct, 0, 1, 0)
        handle.Position = UDim2.new(curPct, -9, 0.5, -9)
        val.Text = string.format("%.1f", cur)
        safeCall(callback, cur)
    end

    handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or
           inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)

    UserInputService.InputEnded:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or
                         inp.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or
                         inp.UserInputType == Enum.UserInputType.Touch) then
            local pct = math.clamp((inp.Position.X - track.AbsolutePosition.X) /
                                   math.max(track.AbsoluteSize.X, 1), 0, 1)
            update(min + (max - min) * pct)
        end
    end)

    track.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or
           inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            local pct = math.clamp((inp.Position.X - track.AbsolutePosition.X) /
                                   math.max(track.AbsoluteSize.X, 1), 0, 1)
            update(min + (max - min) * pct)
        end
    end)

    update(cur)
    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f,
        GetValue = function() return cur end,
        SetValue = function(v) update(v) end,
    }
end

function GuiLibrary:CreateDropdown(tab, text, options, callback)
    if not tab or not tab.Content then return nil end
    text = tostring(text or "Dropdown")
    if type(options) ~= "table" then options = {} end

    local f = Instance.new("Frame")
    f.Name = text .. "Dropdown"
    f.Size = UDim2.new(1, 0, 0, 40)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local btn = Instance.new("TextButton")
    btn.Name = "DropdownButton"
    btn.Size = UDim2.new(1, -16, 0, 28)
    btn.Position = UDim2.new(0, 8, 0.5, -14)
    btn.BackgroundColor3 = COLORS.PRIMARY
    btn.Text = ""
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.ZIndex = 2
    btn.Parent = f
    createCorner(btn, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Name = "DropdownLabel"
    lbl.Size = UDim2.new(1, -30, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text .. ":  " .. (options[1] or "None")
    lbl.TextColor3 = COLORS.TEXT
    lbl.TextSize = 12
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 3
    lbl.Parent = btn

    local arrow = Instance.new("TextLabel")
    arrow.Name = "DropdownArrow"
    arrow.Size = UDim2.new(0, 20, 1, 0)
    arrow.Position = UDim2.new(1, -22, 0, 0)
    arrow.BackgroundTransparency = 1
    arrow.Text = "v"
    arrow.TextColor3 = COLORS.TEXT_MUTED
    arrow.TextSize = 11
    arrow.Font = Enum.Font.GothamBold
    arrow.ZIndex = 3
    arrow.Parent = btn

    local list = Instance.new("ScrollingFrame")
    list.Name = "DropdownList_" .. text
    list.Size = UDim2.new(0, 0, 0, 0)
    list.BackgroundColor3 = COLORS.PRIMARY
    list.Visible = false
    list.ZIndex = 600
    list.ScrollBarThickness = 4
    list.ScrollBarImageColor3 = COLORS.ACCENT
    list.BorderSizePixel = 0
    list.Parent = GuiLibrary.CurrentWindow and GuiLibrary.CurrentWindow.MainFrame or tab.Content
    createCorner(list, 8); createStroke(list, 1, COLORS.BORDER)

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = list

    local curOpts = { table.unpack(options) }
    local curSel = curOpts[1] or "None"
    local isOpen = false

    local function buildOptions()
        for _, c in ipairs(list:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        list.CanvasSize = UDim2.new(0, 0, 0, #curOpts * 28 + 8)
        for i, opt in ipairs(curOpts) do
            local ob = Instance.new("TextButton")
            ob.Size = UDim2.new(1, 0, 0, 28)
            ob.BackgroundColor3 = COLORS.ACCENT
            ob.BackgroundTransparency = 1
            ob.Text = ""
            ob.BorderSizePixel = 0
            ob.LayoutOrder = i
            ob.ZIndex = 601
            ob.Parent = list
            createCorner(ob, 5)

            local ol = Instance.new("TextLabel")
            ol.Size = UDim2.new(1, -12, 1, 0)
            ol.Position = UDim2.new(0, 10, 0, 0)
            ol.BackgroundTransparency = 1
            ol.Text = opt
            ol.TextColor3 = COLORS.TEXT_MUTED
            ol.TextSize = 12
            ol.Font = Enum.Font.Gotham
            ol.TextXAlignment = Enum.TextXAlignment.Left
            ol.ZIndex = 602
            ol.Parent = ob

            ob.MouseButton1Click:Connect(function()
                curSel = opt
                lbl.Text = text .. ":  " .. opt
                isOpen = false
                list.Visible = false
                arrow.Rotation = 0
                safeCall(callback, opt)
            end)
            ob.MouseEnter:Connect(function()
                createTween(ob, { BackgroundTransparency = 0.82 })
                createTween(ol, { TextColor3 = COLORS.TEXT })
            end)
            ob.MouseLeave:Connect(function()
                createTween(ob, { BackgroundTransparency = 1 })
                createTween(ol, { TextColor3 = COLORS.TEXT_MUTED })
            end)
        end
    end

    buildOptions()

    btn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        if isOpen then
            list.Position = UDim2.new(0, btn.AbsolutePosition.X -
                (GuiLibrary.CurrentWindow.MainFrame.AbsolutePosition.X or 0),
                0, btn.AbsolutePosition.Y -
                (GuiLibrary.CurrentWindow.MainFrame.AbsolutePosition.Y or 0) +
                btn.AbsoluteSize.Y + 6)
            list.Size = UDim2.new(0, btn.AbsoluteSize.X, 0, #curOpts * 28 + 8)
            list.Visible = true
            createTween(arrow, { Rotation = 180 })
        else
            list.Visible = false
            createTween(arrow, { Rotation = 0 })
        end
    end)

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f,
        GetValue = function() return curSel end,
        SetValue = function(v)
            for _, opt in ipairs(curOpts) do
                if opt == v then
                    curSel = opt
                    lbl.Text = text .. ":  " .. opt
                    safeCall(callback, opt)
                    return
                end
            end
        end,
    }
end

function GuiLibrary:CreateSection(tab, title)
    if not tab or not tab.Content then return nil end
    title = tostring(title or "Section")
    local f = Instance.new("Frame")
    f.Name = title .. "Section"
    f.Size = UDim2.new(1, 0, 0, 26)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.Parent = tab.Content

    local bar = Instance.new("Frame")
    bar.Name = "AccentBar"
    bar.Size = UDim2.new(0, 3, 1, -10)
    bar.Position = UDim2.new(0, 0, 0, 5)
    bar.BackgroundColor3 = COLORS.ACCENT
    bar.BorderSizePixel = 0
    bar.Parent = f
    createCorner(bar, 2)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -12, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = string.upper(title)
    lbl.TextColor3 = COLORS.ACCENT
    lbl.TextSize = 10
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    table.insert(tab.Elements, f)
    return { Instance = f, Frame = f }
end

function GuiLibrary:CreateLabel(tab, text)
    if not tab or not tab.Content then return nil end
    text = tostring(text or "")
    local lbl = Instance.new("TextLabel")
    lbl.Name = text .. "Label"
    lbl.Size = UDim2.new(1, 0, 0, 20)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = COLORS.TEXT_MUTED
    lbl.TextSize = 12
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = tab.Content
    table.insert(tab.Elements, lbl)
    return {
        Instance = lbl, Frame = lbl,
        SetText = function(t) lbl.Text = tostring(t) end,
    }
end

function GuiLibrary:CreateTextbox(tab, label, default, onChange, opts)
    if not tab or not tab.Content then return nil end
    opts = opts or {}
    local f = Instance.new("Frame")
    f.Name = label .. "Textbox"
    f.Size = UDim2.new(1, 0, 0, 52)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 16)
    lbl.Position = UDim2.new(0, 10, 0, 5)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = COLORS.TEXT_MUTED
    lbl.TextSize = 11
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -20, 0, 22)
    box.Position = UDim2.new(0, 10, 1, -26)
    box.BackgroundColor3 = COLORS.PRIMARY
    box.Text = tostring(default or "")
    box.PlaceholderText = opts.placeholder or ""
    box.PlaceholderColor3 = COLORS.TEXT_MUTED
    box.TextColor3 = COLORS.TEXT
    box.TextSize = 12
    box.Font = Enum.Font.Gotham
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.BorderSizePixel = 0
    box.ClearTextOnFocus = false
    box.Parent = f
    createCorner(box, 5)

    box.FocusLost:Connect(function(enter)
        if enter and onChange then safeCall(onChange, box.Text) end
    end)

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f, TextBox = box,
        GetValue = function() return box.Text end,
        SetValue = function(v) box.Text = tostring(v or "") end,
    }
end

function GuiLibrary:CreateKeybind(tab, text, defaultKey, callback)
    if not tab or not tab.Content then return nil end
    text = tostring(text or "Keybind")
    local f = Instance.new("Frame")
    f.Name = text .. "Keybind"
    f.Size = UDim2.new(1, 0, 0, 40)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -90, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = COLORS.TEXT
    lbl.TextSize = 13
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local curBind = defaultKey
    local kbBtn = Instance.new("TextButton")
    kbBtn.Name = "KeybindButton"
    kbBtn.Size = UDim2.new(0, 72, 0, 26)
    kbBtn.Position = UDim2.new(1, -80, 0.5, -13)
    kbBtn.BackgroundColor3 = COLORS.PRIMARY
    kbBtn.Text = defaultKey and tostring(defaultKey.Name) or "None"
    kbBtn.TextColor3 = COLORS.TEXT
    kbBtn.TextSize = 11
    kbBtn.Font = Enum.Font.GothamBold
    kbBtn.BorderSizePixel = 0
    kbBtn.AutoButtonColor = false
    kbBtn.Parent = f
    createCorner(kbBtn, 6); createStroke(kbBtn, 1, COLORS.BORDER)

    local listening = false
    kbBtn.MouseButton1Click:Connect(function()
        if listening then return end
        listening = true
        kbBtn.Text = "..."
        local conn
        conn = UserInputService.InputBegan:Connect(function(inp, gp)
            if inp.UserInputType == Enum.UserInputType.Keyboard then
                curBind = inp.KeyCode
                kbBtn.Text = curBind.Name
                listening = false
                conn:Disconnect()
            end
        end)
        task.delay(5, function()
            if listening then
                listening = false
                kbBtn.Text = curBind and curBind.Name or "None"
                conn:Disconnect()
            end
        end)
    end)

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f,
        GetKey = function() return curBind end,
    }
end

--============================================================
-- [12] INTEGRAÇÃO: CreateWindow wrapper (KeySystem + Cache)
--============================================================

local _origCreateWindow = GuiLibrary.CreateWindow
function GuiLibrary:CreateWindow(title, ...)
    if not KeySystem.Enabled then
        return _origCreateWindow(self, title, ...)
    end

    if KeySystem.Check() then
        return _origCreateWindow(self, title, ...)
    end

    KeySystem.ShowPrompt(function()
        _origCreateWindow(self, title, ...)
    end)
    return nil
end

--============================================================
-- API FINAL
--============================================================

function GuiLibrary:Destroy()
    disconnectConnections(libraryConnections)
    for gui in pairs(rootGuis) do
        pcall(function() gui:Destroy() end)
    end
    rootGuis = {}
    if KeySystem._promptGui then
        pcall(function() KeySystem._promptGui:Destroy() end)
        KeySystem._promptGui = nil
    end
    CenterToast.Clear()
end

print("[Void Dev lib] v3.0 carregado com KeySystem + Plans + Trial + Coupons + Analytics + CenterToast")
return GuiLibrary