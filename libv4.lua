--============================================================
-- VOID DEV LIB v3.2
-- Roblox UI Library | Mobile-friendly | Backward-compatible API
--============================================================

local GuiLibrary = {
    Name = "Void Dev lib",
    Version = "3.2.0",
    Author = "Void Dev",
    CurrentWindow = nil,
    debugPrints = false,
    Icon = nil,
    ESPPreviewEnabled = false,
    NotificationsEnabled = true,
    NotificationDuration = 3,
    MaxNotifHistory = 50,
    MaxLog = 500,
    LogLevel = "info",
    SideButtons = nil,
}
GuiLibrary._events = {}
GuiLibrary._notifHistory = {}
GuiLibrary._log = {}

-- ── Services ─────────────────────────────────────────────────────────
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
local TextService      = getService("TextService")
local GuiService       = getService("GuiService")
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
    Dark = { PRIMARY=Color3.fromRGB(22,22,30), SECONDARY=Color3.fromRGB(15,15,22), ACCENT=Color3.fromRGB(108,92,231), SUCCESS=Color3.fromRGB(52,199,89), WARNING=Color3.fromRGB(255,204,0), DANGER=Color3.fromRGB(232,65,78), TEXT=Color3.fromRGB(240,240,250), TEXT_MUTED=Color3.fromRGB(120,120,150), BORDER=Color3.fromRGB(44,44,60), HOVER=Color3.fromRGB(32,32,44) },
    Light = { PRIMARY=Color3.fromRGB(248,248,255), SECONDARY=Color3.fromRGB(232,232,245), ACCENT=Color3.fromRGB(79,70,229), SUCCESS=Color3.fromRGB(34,197,94), WARNING=Color3.fromRGB(234,179,8), DANGER=Color3.fromRGB(239,68,68), TEXT=Color3.fromRGB(28,28,40), TEXT_MUTED=Color3.fromRGB(100,100,130), BORDER=Color3.fromRGB(208,208,224), HOVER=Color3.fromRGB(218,218,235) },
    Midnight = { PRIMARY=Color3.fromRGB(12,12,20), SECONDARY=Color3.fromRGB(8,8,16), ACCENT=Color3.fromRGB(99,102,241), SUCCESS=Color3.fromRGB(52,211,153), WARNING=Color3.fromRGB(251,191,36), DANGER=Color3.fromRGB(248,113,113), TEXT=Color3.fromRGB(224,230,240), TEXT_MUTED=Color3.fromRGB(90,110,140), BORDER=Color3.fromRGB(28,28,46), HOVER=Color3.fromRGB(22,22,36) },
    Forest = { PRIMARY=Color3.fromRGB(18,28,22), SECONDARY=Color3.fromRGB(12,20,16), ACCENT=Color3.fromRGB(52,168,83), SUCCESS=Color3.fromRGB(74,222,128), WARNING=Color3.fromRGB(234,179,8), DANGER=Color3.fromRGB(220,38,38), TEXT=Color3.fromRGB(220,240,220), TEXT_MUTED=Color3.fromRGB(110,155,125), BORDER=Color3.fromRGB(34,54,42), HOVER=Color3.fromRGB(26,42,32) },
    Ocean = { PRIMARY=Color3.fromRGB(12,22,38), SECONDARY=Color3.fromRGB(8,16,30), ACCENT=Color3.fromRGB(14,165,233), SUCCESS=Color3.fromRGB(34,211,238), WARNING=Color3.fromRGB(251,191,36), DANGER=Color3.fromRGB(244,63,94), TEXT=Color3.fromRGB(224,238,255), TEXT_MUTED=Color3.fromRGB(90,125,170), BORDER=Color3.fromRGB(26,48,78), HOVER=Color3.fromRGB(18,34,58) },
}

local function dprint(...) if GuiLibrary.debugPrints then print("[Void Dev lib]", ...) end end

local AUTO_SAVE_FOLDER = "GuiLibrary_AutoSaves"
local MAX_CONFIG_BYTES = 1024*1024
local currentPlaceId   = tostring(game.PlaceId)
local activeProfile    = "default"
local isInitializing   = false
local isLoadingConfig  = false
local setupGraceUntil  = 0
local queuedSaveWindow = nil
local queuedSaveToken  = 0

-- Weak tables para evitar vazamentos
local elementSetters     = setmetatable({}, {__mode = "k"})
local elementCallbacks   = setmetatable({}, {__mode = "k"})
local dropdownLists      = setmetatable({}, {__mode = "k"})
local dropdownClosers    = setmetatable({}, {__mode = "k"})
local rootGuis           = setmetatable({}, {__mode = "k"})
local elementIdCounts    = setmetatable({}, {__mode = "k"})
local windowConnections  = setmetatable({}, {__mode = "k"})
local activeInputConnections = {}
local libraryConnections = {}
local restorationQueue   = {}

-- ── Helpers ──────────────────────────────────────────────────────────
local function disconnectConnection(connection)
    if not connection then return end
    if typeof(connection) == "RBXScriptConnection" then
        if connection.Connected then pcall(function() connection:Disconnect() end) end
    elseif type(connection) == "table" and type(connection.Disconnect) == "function" then
        pcall(connection.Disconnect)
    end
end

local function disconnectConnections(connections)
    for i = #connections, 1, -1 do
        disconnectConnection(connections[i])
        connections[i] = nil
    end
end

local function safeCall(callback, ...)
    if type(callback) ~= "function" then return true, nil end
    local ok, result = pcall(callback, ...)
    if not ok then warn("[Void Dev lib] Callback failed: " .. tostring(result)) end
    return ok, result
end

local function trackWindowConn(window, conn)
    if not window or not conn then return conn end
    local list = windowConnections[window]
    if not list then list = {}; windowConnections[window] = list end
    table.insert(list, conn)
    return conn
end

local function makeElementId(tab, label, widgetType)
    setupGraceUntil = math.max(setupGraceUntil, os.clock() + 0.5)
    local tabName = tostring((tab and tab.Name) or "Tab"):gsub("%s+", "_")
    local labelName = tostring(label or widgetType or "Element"):gsub("%s+", "_")
    local base = tabName .. "_" .. labelName .. "_" .. tostring(widgetType or "Element")
    local counts = elementIdCounts[tab]
    if not counts then counts = {}; elementIdCounts[tab] = counts end
    counts[base] = (counts[base] or 0) + 1
    if counts[base] == 1 then return base end
    return base .. "__" .. tostring(counts[base])
end

local function parentToCoreGui(screenGui)
    local ok, err = pcall(function() screenGui.Parent = CoreGui end)
    if not ok and type(gethui) == "function" then
        local huiOk, hui = pcall(gethui)
        if huiOk and hui then
            ok, err = pcall(function() screenGui.Parent = hui end)
        end
    end
    if not ok then
        pcall(function() screenGui:Destroy() end)
        warn("[Void Dev lib] Unable to parent ScreenGui: " .. tostring(err))
        return false
    end
    screenGui.Archivable = false
    rootGuis[screenGui] = true
    screenGui.Destroying:Connect(function() rootGuis[screenGui] = nil end)
    return true
end

local function createCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function createStroke(parent, thickness, color)
    local s = Instance.new("UIStroke")
    s.Thickness = thickness or 1
    s.Color = color or COLORS.BORDER
    s.Parent = parent
    return s
end

local function createTween(obj, props, t)
    if not obj or not obj.Parent then return nil end
    local ti = TweenInfo.new(t or ANIM_TIME, EASING_STYLE, EASING_DIR)
    local tw = TweenService:Create(obj, ti, props)
    tw:Play()
    return tw
end

-- ── Extended mouse button (MB4 / MB5) support ────────────────────────
local SideButtons = { NAMES = { MB4 = 0x05, MB5 = 0x06 }, enabled = false }
do
    local env = (type(getgenv) == "function" and getgenv()) or _G or {}
    local function pick(...)
        for i = 1, select("#", ...) do
            local f = select(i, ...)
            if type(f) == "function" then return f end
        end
        return nil
    end
    local synT = rawget(env, "syn") or rawget(_G, "syn")
    local keyState = pick(
        rawget(env, "GetAsyncKeyState"), rawget(env, "getasynckeystate"),
        rawget(_G, "GetAsyncKeyState"), rawget(_G, "getasynckeystate"),
        type(synT) == "table" and (synT.get_async_key_state or synT.getasynckeystate) or nil
    )
    local rbxActive = pick(rawget(env, "isrbxactive"), rawget(_G, "isrbxactive"))

    local function isDownRaw(vk)
        if not keyState then return false end
        local ok, v = pcall(keyState, vk)
        if not ok then return false end
        if type(v) == "boolean" then return v end
        if type(v) == "number"  then return v ~= 0 end
        return false
    end

    function SideButtons.isDown(name)
        local vk = SideButtons.NAMES[name]
        return vk ~= nil and isDownRaw(vk)
    end

    local began, ended = {}, {}
    local function connect(store, fn)
        store[fn] = true
        return { Disconnect = function() store[fn] = nil end }
    end
    function SideButtons.onBegan(fn) return connect(began, fn) end
    function SideButtons.onEnded(fn) return connect(ended, fn) end

    local polling = false
    local function startPoll()
        if polling then return end
        polling = true
        local down = {}
        local pollConn = RunService.Heartbeat:Connect(function()
            local active = true
            if rbxActive then
                local ok, r = pcall(rbxActive)
                if ok then active = (r and true or false) end
            end
            for name, vk in pairs(SideButtons.NAMES) do
                local now = active and isDownRaw(vk)
                if now ~= (down[vk] or false) then
                    down[vk] = now
                    for fn in pairs(now and began or ended) do pcall(fn, name) end
                end
            end
        end)
        table.insert(libraryConnections, pollConn)
    end

    function SideButtons.setProvider(fn)
        if type(fn) ~= "function" then return false end
        keyState = fn
        SideButtons.enabled = true
        startPoll()
        return true
    end

    SideButtons.enabled = keyState ~= nil
    if SideButtons.enabled then startPoll() end
end
GuiLibrary.SideButtons = SideButtons

-- ── Config persistence ───────────────────────────────────────────────
local function sanitizeProfileName(name)
    name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
    name = name:gsub("[^%w _%-]", "_"):sub(1, 64)
    if name == "" or name:lower() == "_active" then return "default" end
    return name
end

local function getPlaceFolder() return AUTO_SAVE_FOLDER .. "/" .. currentPlaceId end
local function getProfilePath(name) return getPlaceFolder() .. "/" .. sanitizeProfileName(name) .. ".json" end
local function getActivePointerPath() return getPlaceFolder() .. "/_active.txt" end
local function getAutoSavePath() return getProfilePath(activeProfile) end

local function ensureProfileFolders()
    pcall(function()
        if not isfolder(AUTO_SAVE_FOLDER) then makefolder(AUTO_SAVE_FOLDER) end
        if not isfolder(getPlaceFolder()) then makefolder(getPlaceFolder()) end
    end)
end

local function listProfiles()
    local out = {}
    pcall(function()
        if not isfolder(getPlaceFolder()) then return end
        for _, fname in ipairs(listfiles(getPlaceFolder()) or {}) do
            local n = tostring(fname):match("([^/\\]+)%.json$")
            if n and sanitizeProfileName(n) == n then table.insert(out, n) end
        end
    end)
    table.sort(out)
    if #out == 0 then table.insert(out, "default") end
    return out
end

local function readActivePointer()
    local name = nil
    pcall(function()
        if isfile(getActivePointerPath()) then
            name = readfile(getActivePointerPath())
            if name then name = (name:gsub("[%s\r\n]+$", ""):gsub("^[%s\r\n]+", "")) end
        end
    end)
    if not name or name == "" then return nil end
    return sanitizeProfileName(name)
end

local function writeActivePointer(name)
    name = sanitizeProfileName(name)
    ensureProfileFolders()
    pcall(function() writefile(getActivePointerPath(), tostring(name or "default")) end)
end

local function migrateOldFormatIfNeeded()
    local oldPath = AUTO_SAVE_FOLDER .. "/" .. currentPlaceId .. ".json"
    local newDefault = getProfilePath("default")
    local oldExists, newExists = false, false
    pcall(function() oldExists = isfile(oldPath) end)
    pcall(function() newExists = isfile(newDefault) end)
    if oldExists and not newExists then
        ensureProfileFolders()
        pcall(function()
            local raw = readfile(oldPath)
            writefile(newDefault, raw)
            delfile(oldPath)
        end)
        dprint("Migrated old config to profile 'default'")
    end
end

local function resolveActiveProfile()
    migrateOldFormatIfNeeded()
    local p = readActivePointer()
    if p then activeProfile = p
    else
        activeProfile = "default"
        ensureProfileFolders()
        writeActivePointer("default")
    end
end

local function countTable(t) local n = 0; for _ in pairs(t or {}) do n = n + 1 end; return n end

local function decodeConfig(raw)
    if type(raw) ~= "string" or #raw == 0 or #raw > MAX_CONFIG_BYTES then return nil end
    local ok, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
    if ok and type(decoded) == "table" then return decoded end
    return nil
end

local function readValidFile(path)
    local exists = false
    pcall(function() exists = isfile(path) end)
    if not exists then return nil, nil end
    local ok, raw = pcall(function() return readfile(path) end)
    if not ok then return nil, nil end
    return decodeConfig(raw), raw
end

local function writeConfigVerified(path, json)
    local tempPath = path .. ".tmp"
    local backupPath = path .. ".bak"
    local _, oldRaw = readValidFile(path)
    if oldRaw then pcall(function() writefile(backupPath, oldRaw) end) end

    local stagedOk, stagedErr = pcall(function() writefile(tempPath, json) end)
    if not stagedOk then return false, stagedErr end
    local stagedConfig, stagedRaw = readValidFile(tempPath)
    if not stagedConfig or stagedRaw ~= json then
        pcall(function() delfile(tempPath) end)
        return false, "staging verification failed"
    end

    local writeOk, writeErr = pcall(function() writefile(path, stagedRaw) end)
    if not writeOk then
        pcall(function() delfile(tempPath) end)
        return false, writeErr
    end
    local finalConfig, finalRaw = readValidFile(path)
    if not finalConfig or finalRaw ~= json then
        if oldRaw then pcall(function() writefile(path, oldRaw) end) end
        pcall(function() delfile(tempPath) end)
        return false, "final verification failed"
    end

    pcall(function() writefile(backupPath, json) end)
    pcall(function() delfile(tempPath) end)
    return true
end

local function saveConfig(window, force)
    if isInitializing or isLoadingConfig then return false end
    window = window or GuiLibrary.CurrentWindow
    if not window or not window.CurrentSize then return false end

    if force == false and os.clock() < setupGraceUntil then
        queuedSaveWindow = window
        queuedSaveToken = queuedSaveToken + 1
        local token = queuedSaveToken
        task.delay(math.max(setupGraceUntil - os.clock(), 0), function()
            if token ~= queuedSaveToken then return end
            local pending = queuedSaveWindow
            queuedSaveWindow = nil
            if pending and os.clock() < setupGraceUntil then
                saveConfig(pending, false)
                return
            end
            setupGraceUntil = 0
            if pending then saveConfig(pending, true) end
        end)
        return true
    end

    ensureProfileFolders()
    local mfPos = window.MainFrame and window.MainFrame.Position or UDim2.new(0, 0, 0, 0)
    local config = {
        FormatVersion = 2,
        SavedAt = os.time(),
        Profile = activeProfile,
        UIScale = window.CurrentSize.X.Offset / 600,
        SizeWidth = window.CurrentSize.X.Offset,
        SizeHeight = window.CurrentSize.Y.Offset,
        PosX = mfPos.X.Offset,
        PosY = mfPos.Y.Offset,
        AnimationsEnabled = (ANIM_TIME > 0.05),
        NotificationsEnabled = GuiLibrary.NotificationsEnabled,
        NotificationDuration = GuiLibrary.NotificationDuration,
        LockPosition = window.LockPosition or false,
        ShowFPS = window.FPSLabel and window.FPSLabel.Visible or false,
        Theme = nil,
        Components = {},
    }

    for name, theme in pairs(themes) do
        local match = true
        for k, v in pairs(theme) do
            if not COLORS[k] or COLORS[k] ~= v then match = false; break end
        end
        if match then config.Theme = name; break end
    end

    for _, tab in pairs(window.Tabs or {}) do
        for _, el in ipairs(tab.Elements or {}) do
            local id = el:GetAttribute("ElementID")
            if not id then
                local n = el.Name or ""
                id = makeElementId(tab, n, "Element")
                el:SetAttribute("ElementID", id)
            end
            local wt = el:GetAttribute("WidgetType")
            local data = nil
            if wt == "Toggle" then
                data = {Type = "Toggle", Value = el:GetAttribute("ToggleState") == 1}
            elseif wt == "Slider" then
                data = {Type = "Slider", Value = el:GetAttribute("SliderValue") or 0}
            elseif wt == "Dropdown" then
                local v = el:GetAttribute("DropdownValue")
                if v then data = {Type = "Dropdown", Value = v} end
            elseif wt == "ColorPicker" then
                local v = el:GetAttribute("ColorValue")
                if v then
                    local t = el:GetAttribute("TransparencyValue") or 0
                    data = {Type = "ColorPicker", Value = typeof(v) == "Color3" and {R = v.R, G = v.G, B = v.B, T = t} or v}
                end
            elseif wt == "Input" then
                local v = el:GetAttribute("InputValue")
                if v then data = {Type = "Input", Value = v} end
            elseif wt == "Textbox" then
                local v = el:GetAttribute("TextboxValue")
                if v then data = {Type = "Textbox", Value = v} end
            elseif wt == "Keybind" then
                local v = el:GetAttribute("KeybindValue")
                if v and v ~= "None" then data = {Type = "Keybind", Value = v} end
            elseif wt == "MultiSelect" then
                local v = el:GetAttribute("MultiSelectValue")
                if v then
                    local ok, t = pcall(function() return HttpService:JSONDecode(v) end)
                    if ok and type(t) == "table" then data = {Type = "MultiSelect", Value = t} end
                end
            elseif wt == "BindGroup" then
                local v = el:GetAttribute("BindGroupValue")
                if v then
                    local ok, t = pcall(function() return HttpService:JSONDecode(v) end)
                    if ok and type(t) == "table" then data = {Type = "BindGroup", Value = t} end
                end
            elseif wt == "ColorGradient" then
                local v = el:GetAttribute("ColorGradientValue")
                if v then
                    local ok, t = pcall(function() return HttpService:JSONDecode(v) end)
                    if ok and type(t) == "table" then data = {Type = "ColorGradient", Value = t} end
                end
            elseif wt == "Radio" then
                local v = el:GetAttribute("RadioValue")
                if v then data = {Type = "Radio", Value = v} end
            elseif wt == "Collapsible" then
                data = {Type = "Collapsible", Value = el:GetAttribute("CollapsibleState") == 1}
            elseif wt == "TabSelector" then
                local v = el:GetAttribute("SelectedTab")
                if v then data = {Type = "TabSelector", Value = v} end
            end
            if data then table.insert(config.Components, {ID = id, Data = data}) end
        end
    end

    local encodeOk, jsonStr = pcall(function() return HttpService:JSONEncode(config) end)
    if not encodeOk or type(jsonStr) ~= "string" then
        warn("[Void Dev lib] Config encode failed: " .. tostring(jsonStr))
        return false
    end
    local wOk, wErr = writeConfigVerified(getAutoSavePath(), jsonStr)
    if wOk then
        dprint(string.format("Config saved → %s | profile=%s, components=%d",
            getAutoSavePath(), activeProfile, #config.Components))
        GuiLibrary:Emit("config:saved", activeProfile, getAutoSavePath())
        return true
    else
        warn("[Void Dev lib] Save failed: " .. tostring(wErr))
        return false
    end
end
GuiLibrary.SaveConfig = saveConfig

local function loadConfig(window)
    if not window then return false end
    resolveActiveProfile()
    local path = getAutoSavePath()
    local config, rawData = readValidFile(path)
    local recovered = false
    if not config then
        config, rawData = readValidFile(path .. ".bak")
        recovered = config ~= nil
    end
    if not config then dprint("No valid profile → defaults"); return false end
    if recovered then
        warn("[Void Dev lib] Main profile was invalid; recovered from backup")
        pcall(function() writefile(path, rawData) end)
    end

    isLoadingConfig = true

    if config.AnimationsEnabled ~= nil then ANIM_TIME = config.AnimationsEnabled and 0.25 or 0.01 end
    if config.NotificationsEnabled ~= nil then GuiLibrary.NotificationsEnabled = config.NotificationsEnabled == true end
    if config.NotificationDuration then GuiLibrary.NotificationDuration = math.clamp(tonumber(config.NotificationDuration) or 3, 1, 30) end
    if config.LockPosition ~= nil then window.LockPosition = config.LockPosition == true end
    if config.ShowFPS ~= nil and window.FPSLabel then window.FPSLabel.Visible = config.ShowFPS == true end
    if config.Theme and themes[config.Theme] then
        for k, v in pairs(themes[config.Theme]) do COLORS[k] = v end
    end

    local savedWidth, savedHeight = tonumber(config.SizeWidth), tonumber(config.SizeHeight)
    if savedWidth and savedHeight then
        local ns = UDim2.new(0, math.clamp(savedWidth, 380, 4096), 0, math.clamp(savedHeight, 280, 2160))
        window.CurrentSize = ns
        if window.MainFrame then window.MainFrame.Size = ns end
    elseif tonumber(config.UIScale) then
        local scale = math.clamp(tonumber(config.UIScale) or 1, 0.5, 4)
        local ns = UDim2.new(0, 600 * scale, 0, 400 * scale)
        window.CurrentSize = ns
        if window.MainFrame then window.MainFrame.Size = ns end
    end

    local savedX, savedY = tonumber(config.PosX), tonumber(config.PosY)
    if savedX and savedY then
        window.SavedPosition = UDim2.new(0, math.clamp(savedX, -4096, 8192), 0, math.clamp(savedY, -2160, 4320))
        if window.MainFrame then window.MainFrame.Position = window.SavedPosition end
    end

    restorationQueue = {}
    for _, entry in ipairs(config.Components or {}) do
        restorationQueue[entry.ID] = entry.Data
    end

    local restoredCount = 0
    for _, tab in pairs(window.Tabs or {}) do
        for _, el in ipairs(tab.Elements or {}) do
            local id = el:GetAttribute("ElementID")
            if id and restorationQueue[id] then
                local setter = elementSetters[el]
                local val = restorationQueue[id].Value
                if setter and val ~= nil then
                    local ok = pcall(setter, val, false)
                    if ok then restoredCount = restoredCount + 1 end
                end
                restorationQueue[id] = nil
            end
        end
    end
    dprint("loadConfig: restored " .. restoredCount .. " widgets, " .. countTable(restorationQueue) .. " pending")

    updateElementColors(window, true)
    isLoadingConfig = false

    task.delay(2, function()
        GuiLibrary:CreateNotification("Profile", "Loaded profile '" .. activeProfile .. "'.", 3, "success")
    end)

    GuiLibrary:Emit("config:loaded", activeProfile, path)
    return true
end
GuiLibrary.LoadConfig = loadConfig

-- ── Event Bus ────────────────────────────────────────────────────────
function GuiLibrary:On(eventName, callback)
    if type(callback) ~= "function" then return nil end
    self._events[eventName] = self._events[eventName] or {}
    table.insert(self._events[eventName], callback)
    return {
        Disconnect = function()
            local list = self._events[eventName]
            if not list then return end
            for i = #list, 1, -1 do
                if list[i] == callback then table.remove(list, i) end
            end
        end
    }
end

function GuiLibrary:Emit(eventName, ...)
    local list = self._events[eventName]
    if not list then return end
    for _, cb in ipairs(list) do safeCall(cb, ...) end
end

-- ── Logger ───────────────────────────────────────────────────────────
function GuiLibrary:Log(level, message, ...)
    local msg = select("#", ...) > 0 and string.format(message, ...) or tostring(message)
    local entry = {level = tostring(level or "info"):lower(), message = msg, time = os.time(), tick = tick()}
    table.insert(self._log, entry)
    while #self._log > self.MaxLog do table.remove(self._log, 1) end
    if self.debugPrints then print(string.format("[VoidDevLib:%s] %s", entry.level, entry.message)) end
    self:Emit("log", entry)
    return entry
end

function GuiLibrary:GetLog()
    local copy = {}
    for i, e in ipairs(self._log) do copy[i] = e end
    return copy
end

function GuiLibrary:ClearLog() self._log = {} end

-- ── Themes ───────────────────────────────────────────────────────────
local function updateElementColors(window, instant)
    if not window then return end
    local function apply(obj, props)
        if not obj then return end
        if instant then
            for k, v in pairs(props) do obj[k] = v end
        else
            createTween(obj, props)
        end
    end

    if window.MainFrame then
        apply(window.MainFrame, {BackgroundColor3 = COLORS.PRIMARY})
        local s = window.MainFrame:FindFirstChildWhichIsA("UIStroke")
        if s then apply(s, {Color = COLORS.BORDER}) end
    end
    local tb = window.MainFrame and window.MainFrame:FindFirstChild("TitleBar")
    if tb then
        apply(tb, {BackgroundColor3 = COLORS.SECONDARY})
        local ta = tb:FindFirstChild("TitleAccent")
        if ta then apply(ta, {BackgroundColor3 = COLORS.ACCENT}) end
        local tl = tb:FindFirstChild("TitleLabel")
        if tl then apply(tl, {TextColor3 = COLORS.TEXT}) end
        local cb = tb:FindFirstChild("CloseButton")
        if cb then apply(cb, {BackgroundColor3 = COLORS.DANGER}) end
        local mb = tb:FindFirstChild("MinimizeButton")
        if mb then apply(mb, {BackgroundColor3 = COLORS.WARNING}) end
    end
    local cf = window.MainFrame and window.MainFrame:FindFirstChild("ContentFrame")
    if cf then
        local tbar = cf:FindFirstChild("TabBar")
        if tbar then
            apply(tbar, {BackgroundColor3 = COLORS.SECONDARY})
            local sep = tbar:FindFirstChild("TabBarSeparator")
            if sep then apply(sep, {BackgroundColor3 = COLORS.BORDER}) end
        end
    end

    for tabName, tab in pairs(window.Tabs or {}) do
        if tab.Button then
            local isActive = window.CurrentTab == tabName
            if isActive then
                apply(tab.Button, {BackgroundTransparency = 1, TextColor3 = COLORS.TEXT})
                tab.Button.Font = Enum.Font.GothamBold
                local ind = tab.Button:FindFirstChild("TabIndicator")
                if ind then apply(ind, {BackgroundColor3 = COLORS.ACCENT, BackgroundTransparency = 0}) end
            else
                apply(tab.Button, {BackgroundTransparency = 1, TextColor3 = COLORS.TEXT_MUTED})
                tab.Button.Font = Enum.Font.Gotham
                local ind = tab.Button:FindFirstChild("TabIndicator")
                if ind then apply(ind, {BackgroundTransparency = 1}) end
            end
        end
        if tab.Content then apply(tab.Content, {ScrollBarImageColor3 = COLORS.ACCENT}) end

        for _, el in ipairs(tab.Elements or {}) do
            if el and el:IsA("GuiObject") then
                local wt = el:GetAttribute("WidgetType")
                if wt == "Toggle" then
                    apply(el, {BackgroundColor3 = COLORS.HOVER})
                    local sw = el:FindFirstChild("ToggleSwitch")
                    if sw then
                        local raw = el:GetAttribute("ToggleState")
                        local isOn = (raw == 1) or (raw == true)
                        apply(sw, {BackgroundColor3 = isOn and COLORS.SUCCESS or COLORS.BORDER})
                    end
                    local lbl = el:FindFirstChildWhichIsA("TextLabel")
                    if lbl then apply(lbl, {TextColor3 = COLORS.TEXT}) end
                elseif wt == "Slider" then
                    apply(el, {BackgroundColor3 = COLORS.HOVER})
                    local tr = el:FindFirstChild("SliderTrack")
                    if tr then
                        apply(tr, {BackgroundColor3 = COLORS.BORDER})
                        local fill = tr:FindFirstChild("SliderFill")
                        if fill then apply(fill, {BackgroundColor3 = COLORS.ACCENT}) end
                        local h = tr:FindFirstChild("SliderHandle")
                        if h then apply(h, {BackgroundColor3 = Color3.new(1, 1, 1)}) end
                    end
                    local sl = el:FindFirstChild("SliderLabel")
                    if sl then apply(sl, {TextColor3 = COLORS.TEXT}) end
                    local sv = el:FindFirstChild("SliderValue")
                    if sv then apply(sv, {TextColor3 = COLORS.ACCENT}) end
                elseif wt == "Dropdown" or wt == "MultiSelect" then
                    apply(el, {BackgroundColor3 = COLORS.HOVER})
                    local btn = el:FindFirstChild("DropdownButton")
                    if btn then
                        apply(btn, {BackgroundColor3 = COLORS.PRIMARY})
                        local lbl = btn:FindFirstChildWhichIsA("TextLabel")
                        if lbl then apply(lbl, {TextColor3 = COLORS.TEXT}) end
                    end
                    local dl = dropdownLists[el]
                    if dl then
                        apply(dl, {BackgroundColor3 = COLORS.PRIMARY})
                        local ds = dl:FindFirstChildWhichIsA("UIStroke")
                        if ds then apply(ds, {Color = COLORS.BORDER}) end
                    end
                elseif wt == "Input" then
                    apply(el, {BackgroundColor3 = COLORS.HOVER})
                    local box = el:FindFirstChildWhichIsA("TextBox")
                    if box then apply(box, {BackgroundColor3 = COLORS.PRIMARY, TextColor3 = COLORS.TEXT, PlaceholderColor3 = COLORS.TEXT_MUTED}) end
                elseif wt == "Textbox" then
                    apply(el, {BackgroundColor3 = COLORS.HOVER})
                    local box = el:FindFirstChild("TextboxField")
                    if box then apply(box, {BackgroundColor3 = COLORS.PRIMARY, TextColor3 = COLORS.TEXT, PlaceholderColor3 = COLORS.TEXT_MUTED}) end
                elseif wt == "Keybind" then
                    apply(el, {BackgroundColor3 = COLORS.HOVER})
                    local lbl = el:FindFirstChildWhichIsA("TextLabel")
                    if lbl then apply(lbl, {TextColor3 = COLORS.TEXT}) end
                    local kb = el:FindFirstChild("KeybindButton")
                    if kb then apply(kb, {BackgroundColor3 = COLORS.PRIMARY, TextColor3 = COLORS.TEXT}) end
                elseif wt == "ColorPicker" then
                    apply(el, {BackgroundColor3 = COLORS.HOVER})
                    local lbl = el:FindFirstChildWhichIsA("TextLabel")
                    if lbl then apply(lbl, {TextColor3 = COLORS.TEXT}) end
                elseif wt == "Button" then
                    apply(el, {BackgroundColor3 = COLORS.ACCENT, TextColor3 = Color3.new(1, 1, 1)})
                elseif wt == "Radio" then
                    apply(el, {BackgroundColor3 = COLORS.HOVER})
                elseif wt == "Collapsible" then
                    apply(el, {BackgroundColor3 = COLORS.HOVER})
                elseif wt == "TabSelector" then
                    apply(el, {BackgroundColor3 = COLORS.SECONDARY})
                elseif wt == "Badge" then
                    -- badge tem cor própria, não altera
                elseif wt == "Chart" or wt == "ColorGradient" or wt == "ColorPicker" then
                    apply(el, {BackgroundColor3 = COLORS.HOVER})
                end
            end
        end
    end
end

function GuiLibrary:SetTheme(themeName, instant)
    local selected = themes[tostring(themeName or "")]
    if not selected then return false end
    for key, color in pairs(selected) do COLORS[key] = color end
    local current = GuiLibrary.CurrentWindow
    if current then updateElementColors(current, instant == true) end
    if not isInitializing then saveConfig(nil, false) end
    GuiLibrary:Emit("theme:changed", tostring(themeName))
    return true
end

function GuiLibrary:GetThemes()
    local names = {}
    for name in pairs(themes) do names[#names + 1] = name end
    table.sort(names)
    return names
end

function GuiLibrary:CreateTheme(name, baseTheme, overrides)
    if type(name) ~= "string" or name == "" then return false end
    local base = themes[baseTheme or "Dark"]
    if not base then return false end
    local newTheme = {}
    for k, v in pairs(base) do newTheme[k] = v end
    for k, v in pairs(overrides or {}) do
        if typeof(v) == "Color3" then newTheme[k] = v end
    end
    themes[name] = newTheme
    return true
end

function GuiLibrary:SetThemeAnimated(themeName, duration)
    local selected = themes[tostring(themeName or "")]
    if not selected then return false end
    duration = duration or 0.4

    local fromColors = {}
    for k, v in pairs(COLORS) do fromColors[k] = v end

    local startTime = tick()
    local conn
    conn = RunService.RenderStepped:Connect(function()
        local t = math.clamp((tick() - startTime) / duration, 0, 1)
        t = 1 - (1 - t) ^ 3
        for k, targetColor in pairs(selected) do
            local from = fromColors[k] or targetColor
            COLORS[k] = Color3.new(
                from.R + (targetColor.R - from.R) * t,
                from.G + (targetColor.G - from.G) * t,
                from.B + (targetColor.B - from.B) * t
            )
        end
        local win = GuiLibrary.CurrentWindow
        if win then updateElementColors(win, true) end
        if t >= 1 then
            conn:Disconnect()
            if not isInitializing then saveConfig(nil, false) end
        end
    end)
    table.insert(libraryConnections, conn)
    return true
end

-- ── Notifications ────────────────────────────────────────────────────
function GuiLibrary:CreateNotification(title, message, duration, kind)
    if GuiLibrary.NotificationsEnabled == false then return nil end
    duration = math.clamp(tonumber(duration) or GuiLibrary.NotificationDuration or 3, 1, 30)

    table.insert(self._notifHistory, 1, {
        title = title, message = message, kind = kind or "info", time = os.time(),
    })
    while #self._notifHistory > self.MaxNotifHistory do table.remove(self._notifHistory) end
    self:Emit("notification", title, message, kind)

    local color = COLORS.ACCENT
    if kind == "success" then color = COLORS.SUCCESS
    elseif kind == "warn" or kind == "warning" then color = COLORS.WARNING
    elseif kind == "error" or kind == "danger" then color = COLORS.DANGER end

    local win = GuiLibrary.CurrentWindow
    local parent = (win and win.MainFrame) or CoreGui

    local notif = Instance.new("Frame")
    notif.Name = "Notification"
    notif.Size = UDim2.new(0, 280, 0, 0)
    notif.Position = UDim2.new(1, -300, 0, 20)
    notif.BackgroundColor3 = COLORS.SECONDARY
    notif.BorderSizePixel = 0
    notif.ZIndex = 1000
    notif.Parent = parent
    createCorner(notif, 8); createStroke(notif, 1, COLORS.BORDER)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 1, 0)
    bar.BackgroundColor3 = color
    bar.BorderSizePixel = 0
    bar.ZIndex = 1001
    bar.Parent = notif
    createCorner(bar, 2)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -20, 0, 20)
    titleLbl.Position = UDim2.new(0, 12, 0, 6)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = tostring(title or "Notification")
    titleLbl.TextColor3 = COLORS.TEXT
    titleLbl.TextSize = 12
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.ZIndex = 1001
    titleLbl.Parent = notif

    local msgLbl = Instance.new("TextLabel")
    msgLbl.Size = UDim2.new(1, -20, 0, 32)
    msgLbl.Position = UDim2.new(0, 12, 0, 26)
    msgLbl.BackgroundTransparency = 1
    msgLbl.Text = tostring(message or "")
    msgLbl.TextColor3 = COLORS.TEXT_MUTED
    msgLbl.TextSize = 11
    msgLbl.Font = Enum.Font.Gotham
    msgLbl.TextXAlignment = Enum.TextXAlignment.Left
    msgLbl.TextYAlignment = Enum.TextYAlignment.Top
    msgLbl.TextWrapped = true
    msgLbl.ZIndex = 1001
    msgLbl.Parent = notif

    local targetH = 64
    createTween(notif, {Size = UDim2.new(0, 280, 0, targetH)})

    task.delay(duration, function()
        if notif.Parent then
            createTween(notif, {Size = UDim2.new(0, 280, 0, 0)})
            task.wait(ANIM_TIME)
            if notif.Parent then notif:Destroy() end
        end
    end)
    return notif
end

-- ── Window ───────────────────────────────────────────────────────────
function GuiLibrary:CreateWindow(options)
    options = options or {}
    local title = tostring(options.Title or options.Name or self.Name)
    local sizeW = math.clamp(tonumber(options.Width or 600), 380, 4096)
    local sizeH = math.clamp(tonumber(options.Height or 400), 280, 2160)

    if self.CurrentWindow and self.CurrentWindow.MainFrame and self.CurrentWindow.MainFrame.Parent then
        return self.CurrentWindow
    end

    isInitializing = true
    setupGraceUntil = os.clock() + 0.5

    local screen = Instance.new("ScreenGui")
    screen.Name = "VoidDevLib_" .. tostring(math.random(100000, 999999))
    screen.ResetOnSpawn = false
    screen.IgnoreGuiInset = true
    screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    if not parentToCoreGui(screen) then return nil end

    local main = Instance.new("Frame")
    main.Name = "MainFrame"
    main.Size = UDim2.new(0, sizeW, 0, sizeH)
    main.Position = UDim2.new(0.5, -sizeW / 2, 0.5, -sizeH / 2)
    main.BackgroundColor3 = COLORS.PRIMARY
    main.BorderSizePixel = 0
    main.Parent = screen
    createCorner(main, 10); createStroke(main, 1, COLORS.BORDER)

    local titleBar = Instance.new("Frame")
    titleBar.Name = "TitleBar"
    titleBar.Size = UDim2.new(1, 0, 0, 36)
    titleBar.BackgroundColor3 = COLORS.SECONDARY
    titleBar.BorderSizePixel = 0
    titleBar.Parent = main
    createCorner(titleBar, 10)

    local accent = Instance.new("Frame")
    accent.Name = "TitleAccent"
    accent.Size = UDim2.new(0, 4, 1, -8)
    accent.Position = UDim2.new(0, 8, 0, 4)
    accent.BackgroundColor3 = COLORS.ACCENT
    accent.BorderSizePixel = 0
    accent.Parent = titleBar
    createCorner(accent, 2)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "TitleLabel"
    titleLbl.Size = UDim2.new(1, -120, 1, 0)
    titleLbl.Position = UDim2.new(0, 20, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = title
    titleLbl.TextColor3 = COLORS.TEXT
    titleLbl.TextSize = 13
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = titleBar

    local close = Instance.new("TextButton")
    close.Name = "CloseButton"
    close.Size = UDim2.new(0, 14, 0, 14)
    close.Position = UDim2.new(1, -24, 0.5, -7)
    close.BackgroundColor3 = COLORS.DANGER
    close.BorderSizePixel = 0
    close.Text = ""
    close.AutoButtonColor = false
    close.Parent = titleBar
    createCorner(close, 7)
    close.MouseButton1Click:Connect(function() screen.Enabled = false end)

    local content = Instance.new("Frame")
    content.Name = "ContentFrame"
    content.Size = UDim2.new(1, 0, 1, -36)
    content.Position = UDim2.new(0, 0, 0, 36)
    content.BackgroundTransparency = 1
    content.Parent = main

    local tabBar = Instance.new("Frame")
    tabBar.Name = "TabBar"
    tabBar.Size = UDim2.new(1, 0, 0, 32)
    tabBar.Position = UDim2.new(0, 0, 0, 0)
    tabBar.BackgroundColor3 = COLORS.SECONDARY
    tabBar.BorderSizePixel = 0
    tabBar.Parent = content
    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.Padding = UDim.new(0, 4)
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Parent = tabBar

    local sep = Instance.new("Frame")
    sep.Name = "TabBarSeparator"
    sep.Size = UDim2.new(1, 0, 0, 1)
    sep.Position = UDim2.new(0, 0, 0, 32)
    sep.BackgroundColor3 = COLORS.BORDER
    sep.BorderSizePixel = 0
    sep.Parent = content

    local window = {
        ScreenGui = screen,
        MainFrame = main,
        TitleBar = titleBar,
        ContentFrame = content,
        TabBar = tabBar,
        Tabs = {},
        CurrentTab = nil,
        CurrentSize = UDim2.new(0, sizeW, 0, sizeH),
        LockPosition = false,
        FPSLabel = nil,
    }
    self.CurrentWindow = window

    -- Drag pela title bar
    local dragging, dragStart, startPos
    titleBar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
           or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = inp.Position
            startPos = main.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement
           or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                      startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1
           or inp.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
        end
    end)

    resolveActiveProfile()
    loadConfig(window)
    isInitializing = false

    task.delay(0.5, function()
        setupGraceUntil = 0
        saveConfig(window, true)
    end)

    GuiLibrary:Emit("window:created", window)
    return window
end

function GuiLibrary:CreateTab(window, name)
    window = window or self.CurrentWindow
    if not window then warn("[Void Dev lib] CreateTab: no window"); return nil end
    name = tostring(name or "Tab")
    if window.Tabs[name] then return window.Tabs[name] end

    local btn = Instance.new("TextButton")
    btn.Name = name .. "TabButton"
    btn.Size = UDim2.new(0, 90, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = name
    btn.TextColor3 = COLORS.TEXT_MUTED
    btn.TextSize = 12
    btn.Font = Enum.Font.Gotham
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Parent = window.TabBar

    local ind = Instance.new("Frame")
    ind.Name = "TabIndicator"
    ind.Size = UDim2.new(1, -12, 0, 2)
    ind.Position = UDim2.new(0, 6, 1, -2)
    ind.BackgroundColor3 = COLORS.ACCENT
    ind.BackgroundTransparency = 1
    ind.BorderSizePixel = 0
    ind.Parent = btn
    createCorner(ind, 1)

    local content = Instance.new("ScrollingFrame")
    content.Name = name .. "Content"
    content.Size = UDim2.new(1, 0, 1, -33)
    content.Position = UDim2.new(0, 0, 0, 33)
    content.BackgroundTransparency = 1
    content.BorderSizePixel = 0
    content.ScrollBarThickness = 4
    content.ScrollBarImageColor3 = COLORS.ACCENT
    content.CanvasSize = UDim2.new(0, 0, 0, 0)
    content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    content.Parent = window.ContentFrame
    content.Visible = false

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = content

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 10)
    pad.PaddingBottom = UDim.new(0, 10)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    pad.Parent = content

    local tab = {Name = name, Window = window, Button = btn, Content = content, Elements = {}}
    window.Tabs[name] = tab

    local function show()
        for _, t in pairs(window.Tabs) do
            if t.Content then t.Content.Visible = false end
            if t.Button then
                t.Button.TextColor3 = COLORS.TEXT_MUTED
                t.Button.Font = Enum.Font.Gotham
                local i = t.Button:FindFirstChild("TabIndicator")
                if i then i.BackgroundTransparency = 1 end
            end
        end
        content.Visible = true
        btn.TextColor3 = COLORS.TEXT
        btn.Font = Enum.Font.GothamBold
        ind.BackgroundTransparency = 0
        window.CurrentTab = name
    end

    btn.MouseButton1Click:Connect(show)
    if not window.CurrentTab then show() end
    return tab
end

-- ── Widgets básicos ──────────────────────────────────────────────────
function GuiLibrary:CreateButton(tab, text, callback)
    if not tab or not tab.Content then warn("[Void Dev lib] CreateButton: invalid tab"); return nil end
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
    btn:SetAttribute("WidgetType", "Button")
    btn:SetAttribute("ElementID", makeElementId(tab, text, "Button"))

    btn.MouseButton1Click:Connect(function()
        if callback then safeCall(callback) end
    end)
    btn.MouseEnter:Connect(function() createTween(btn, {BackgroundColor3 = COLORS.HOVER}) end)
    btn.MouseLeave:Connect(function() createTween(btn, {BackgroundColor3 = COLORS.ACCENT}) end)

    table.insert(tab.Elements, btn)
    local api = {Instance = btn, Frame = btn}
    api.GetText = function() return btn.Text end
    api.SetText = function(t) btn.Text = tostring(t or ""); return api end
    api.SetCallback = function(cb) callback = cb; return api end
    api.SetVisible = function(v) btn.Visible = v and true or false; return api end
    return api
end

function GuiLibrary:CreateToggle(tab, text, default, callback)
    if not tab or not tab.Content then warn("[Void Dev lib] CreateToggle: invalid tab"); return nil end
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
    local eid = makeElementId(tab, text, "Toggle")
    f:SetAttribute("ElementID", eid)
    f:SetAttribute("WidgetType", "Toggle")
    f:SetAttribute("ToggleState", isToggled and 1 or 0)

    local function setState(state, instant)
        isToggled = state and true or false
        if instant or isInitializing then
            sw.BackgroundColor3 = isToggled and COLORS.SUCCESS or COLORS.BORDER
            ind.Position = isToggled and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
        else
            createTween(sw, {BackgroundColor3 = isToggled and COLORS.SUCCESS or COLORS.BORDER})
            createTween(ind, {Position = isToggled and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)})
        end
        f:SetAttribute("ToggleState", isToggled and 1 or 0)
    end

    sw.MouseButton1Click:Connect(function()
        setState(not isToggled)
        safeCall(callback, isToggled)
        if not isInitializing then saveConfig(nil, false) end
    end)

    elementSetters[f] = function(v)
        setState(v)
        if callback then pcall(callback, v) end
    end

    if restorationQueue[eid] and restorationQueue[eid].Type == "Toggle" then
        local sv = restorationQueue[eid].Value
        setState(sv)
        if callback then pcall(callback, sv) end
        restorationQueue[eid] = nil
    end

    table.insert(tab.Elements, f)
    return {
        Frame = f,
        GetValue = function() return isToggled end,
        SetValue = function(v, instant)
            setState(v, instant)
            if not isInitializing then saveConfig(nil, false) end
        end,
    }
end

function GuiLibrary:CreateSlider(tab, text, min, max, default, callback)
    if not tab or not tab.Content then warn("[Void Dev lib] CreateSlider: invalid tab"); return nil end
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
    lbl.Name = "SliderLabel"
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
    val.Name = "SliderValue"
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

    local eid = makeElementId(tab, text, "Slider")
    f:SetAttribute("ElementID", eid)
    f:SetAttribute("WidgetType", "Slider")
    f:SetAttribute("SliderMin", min)
    f:SetAttribute("SliderMax", max)

    local cur = default
    local dragging = false
    local curPct = 0
    local dragInput = nil
    local sliderSaveToken = 0

    local function updateSlider(v, shouldSave)
        if shouldSave == nil then shouldSave = false end
        cur = math.clamp(tonumber(v) or cur or min, min, max)
        curPct = (cur - min) / (max - min)
        fill.Size = UDim2.new(curPct, 0, 1, 0)
        handle.Position = UDim2.new(curPct, -9, 0.5, -9)
        val.Text = string.format("%.1f", cur)
        f:SetAttribute("SliderValue", cur)
        safeCall(callback, cur)
        if shouldSave and not isInitializing then saveConfig(nil, false) end
        if dragging and not shouldSave and not isInitializing then
            sliderSaveToken = sliderSaveToken + 1
            local token = sliderSaveToken
            task.delay(0.25, function()
                if token == sliderSaveToken and f.Parent then saveConfig(nil, false) end
            end)
        end
    end

    handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragInput = inp
        end
    end)

    handle.MouseEnter:Connect(function()
        if not dragging then createTween(handle, {Size = UDim2.new(0, 22, 0, 22), Position = UDim2.new(curPct, -11, 0.5, -11)}) end
    end)
    handle.MouseLeave:Connect(function()
        if not dragging then createTween(handle, {Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(curPct, -9, 0.5, -9)}) end
    end)

    local endConn = UserInputService.InputEnded:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            dragInput = nil
            sliderSaveToken = sliderSaveToken + 1
            createTween(handle, {Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(curPct, -9, 0.5, -9)})
            if not isInitializing then saveConfig(nil, false) end
        end
    end)
    trackWindowConn(tab.Window, endConn)

    local chgConn = UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp == dragInput) then
            local pos = inp.Position
            local usePos = (inp.UserInputType == Enum.UserInputType.Touch)
                and Vector2.new(pos.X, pos.Y) or UserInputService:GetMouseLocation()
            local pct = math.clamp((usePos.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            updateSlider(min + (max - min) * pct)
        end
    end)
    trackWindowConn(tab.Window, chgConn)

    track.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragInput = inp
            local pct = math.clamp((inp.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            updateSlider(min + (max - min) * pct)
        end
    end)

    elementSetters[f] = updateSlider
    elementCallbacks[f] = callback

    if restorationQueue[eid] and restorationQueue[eid].Type == "Slider" then
        local sv = tonumber(restorationQueue[eid].Value)
        updateSlider(sv ~= nil and sv or cur, false)
        restorationQueue[eid] = nil
    else
        updateSlider(cur, false)
    end

    table.insert(tab.Elements, f)
    return {
        Frame = f,
        GetValue = function() return cur end,
        SetValue = function(v)
            updateSlider(v, false)
            if not isInitializing then saveConfig(nil, false) end
        end,
    }
end

function GuiLibrary:CreateDropdown(tab, text, options, callback)
    if not tab or not tab.Content then warn("[Void Dev lib] CreateDropdown: invalid tab"); return nil end
    text = tostring(text or "Dropdown")
    if type(options) ~= "table" then options = {} end
    local mf = GuiLibrary.CurrentWindow and GuiLibrary.CurrentWindow.MainFrame

    local dropFrame = Instance.new("Frame")
    dropFrame.Name = text .. "Dropdown"
    dropFrame.Size = UDim2.new(1, 0, 0, 40)
    dropFrame.BackgroundColor3 = COLORS.HOVER
    dropFrame.BorderSizePixel = 0
    dropFrame.Parent = tab.Content
    createCorner(dropFrame, 8); createStroke(dropFrame, 1, COLORS.BORDER)

    local dropBtn = Instance.new("TextButton")
    dropBtn.Name = "DropdownButton"
    dropBtn.Size = UDim2.new(1, -16, 0, 28)
    dropBtn.Position = UDim2.new(0, 8, 0.5, -14)
    dropBtn.BackgroundColor3 = COLORS.PRIMARY
    dropBtn.Text = ""
    dropBtn.BorderSizePixel = 0
    dropBtn.AutoButtonColor = false
    dropBtn.ZIndex = 2
    dropBtn.Parent = dropFrame
    createCorner(dropBtn, 6)

    local dropLbl = Instance.new("TextLabel")
    dropLbl.Name = "DropdownLabel"
    dropLbl.Size = UDim2.new(1, -30, 1, 0)
    dropLbl.Position = UDim2.new(0, 10, 0, 0)
    dropLbl.BackgroundTransparency = 1
    dropLbl.Text = text .. ":  " .. (options[1] or "None")
    dropLbl.TextColor3 = COLORS.TEXT
    dropLbl.TextSize = 12
    dropLbl.Font = Enum.Font.Gotham
    dropLbl.TextXAlignment = Enum.TextXAlignment.Left
    dropLbl.ZIndex = 3
    dropLbl.Parent = dropBtn

    local dropArrow = Instance.new("TextLabel")
    dropArrow.Name = "DropdownArrow"
    dropArrow.Size = UDim2.new(0, 20, 1, 0)
    dropArrow.Position = UDim2.new(1, -22, 0, 0)
    dropArrow.BackgroundTransparency = 1
    dropArrow.Text = "v"
    dropArrow.TextColor3 = COLORS.TEXT_MUTED
    dropArrow.TextSize = 11
    dropArrow.Font = Enum.Font.GothamBold
    dropArrow.ZIndex = 3
    dropArrow.Parent = dropBtn

    local dropList = Instance.new("ScrollingFrame")
    dropList.Name = "DropdownList_" .. text
    dropList.Size = UDim2.new(0, 0, 0, 0)
    dropList.BackgroundColor3 = COLORS.PRIMARY
    dropList.Visible = false
    dropList.ZIndex = 600
    dropList.ScrollBarThickness = 4
    dropList.ScrollBarImageColor3 = COLORS.ACCENT
    dropList.BorderSizePixel = 0
    dropList.Parent = mf or tab.Content
    createCorner(dropList, 8); createStroke(dropList, 1, COLORS.BORDER)
    dropdownLists[dropFrame] = dropList

    local listLayout = Instance.new("UIListLayout")
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = dropList

    local listPad = Instance.new("UIPadding")
    listPad.PaddingTop = UDim.new(0, 4)
    listPad.PaddingBottom = UDim.new(0, 4)
    listPad.PaddingLeft = UDim.new(0, 4)
    listPad.PaddingRight = UDim.new(0, 4)
    listPad.Parent = dropList

    local curOpts = {table.unpack(options)}
    local curSel = curOpts[1] or "None"
    local isOpen = false
    local closeToken = 0

    local function getListRect()
        local btnAbs = dropBtn.AbsolutePosition
        local mfAbs = mf and mf.AbsolutePosition or Vector2.new(0, 0)
        local bounds = mf and mf.AbsoluteSize or Vector2.new(600, 400)
        local w = math.min(dropBtn.AbsoluteSize.X, math.max(bounds.X - 8, 1))
        local h = math.min(#curOpts * 28 + 8, 136, math.max(bounds.Y - 8, 1))
        local relX = math.clamp(btnAbs.X - mfAbs.X, 4, math.max(4, bounds.X - w - 4))
        local belowY = btnAbs.Y - mfAbs.Y + dropBtn.AbsoluteSize.Y + 6
        local aboveY = btnAbs.Y - mfAbs.Y - h - 6
        local relY = belowY
        if belowY + h > bounds.Y - 4 and aboveY >= 4 then relY = aboveY end
        relY = math.clamp(relY, 4, math.max(4, bounds.Y - h - 4))
        return relX, relY, w, h
    end

    local function closeInstant()
        closeToken = closeToken + 1
        isOpen = false
        dropArrow.Text = "v"
        dropArrow.Rotation = 0
        dropList.Visible = false
        dropList.Size = UDim2.new(0, dropList.Size.X.Offset, 0, 0)
    end

    dropdownClosers[dropFrame] = closeInstant

    local function updateListPosition()
        if not isOpen or not dropList.Parent then return end
        local rx, ry, w = getListRect()
        dropList.Position = UDim2.new(0, rx, 0, ry)
        dropList.Size = UDim2.new(0, w, 0, dropList.Size.Y.Offset)
    end

    dropBtn:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateListPosition)
    dropBtn:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateListPosition)
    if tab.Content:IsA("ScrollingFrame") then
        tab.Content:GetPropertyChangedSignal("CanvasPosition"):Connect(updateListPosition)
    end

    local function buildOptions(opts)
        for _, c in ipairs(dropList:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        dropList.CanvasSize = UDim2.new(0, 0, 0, #opts * 28 + 8)
        for i, opt in ipairs(opts) do
            local ob = Instance.new("TextButton")
            ob.Size = UDim2.new(1, 0, 0, 28)
            ob.BackgroundColor3 = COLORS.ACCENT
            ob.BackgroundTransparency = 1
            ob.Text = ""
            ob.BorderSizePixel = 0
            ob.LayoutOrder = i
            ob.ZIndex = 601
            ob.Parent = dropList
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
                dropLbl.Text = text .. ":  " .. opt
                dropFrame:SetAttribute("DropdownValue", opt)
                closeInstant()
                safeCall(callback, opt)
                if not isInitializing then saveConfig(nil, false) end
            end)
            ob.MouseEnter:Connect(function()
                createTween(ob, {BackgroundTransparency = 0.82})
                createTween(ol, {TextColor3 = COLORS.TEXT})
            end)
            ob.MouseLeave:Connect(function()
                createTween(ob, {BackgroundTransparency = 1})
                createTween(ol, {TextColor3 = COLORS.TEXT_MUTED})
            end)
        end
    end
    buildOptions(curOpts)

    local function setOpen(shouldOpen)
        shouldOpen = shouldOpen == true
        if shouldOpen == isOpen then
            if shouldOpen then updateListPosition() end
            return
        end
        if shouldOpen then
            for frame, closer in pairs(dropdownClosers) do
                if frame ~= dropFrame then pcall(closer) end
            end
            closeToken = closeToken + 1
            isOpen = true
            local rx, ry, w, h = getListRect()
            dropList.Position = UDim2.new(0, rx, 0, ry)
            dropList.Size = UDim2.new(0, w, 0, 0)
            dropList.CanvasSize = UDim2.new(0, 0, 0, #curOpts * 28 + 8)
            dropList.Visible = true
            createTween(dropArrow, {Rotation = 180})
            createTween(dropList, {Size = UDim2.new(0, w, 0, h)})
        else
            closeToken = closeToken + 1
            local token = closeToken
            isOpen = false
            createTween(dropArrow, {Rotation = 0})
            createTween(dropList, {Size = UDim2.new(0, dropList.Size.X.Offset, 0, 0)})
            task.wait(ANIM_TIME)
            if token == closeToken and not isOpen then
                dropList.Visible = false
                dropArrow.Rotation = 0
            end
        end
    end

    dropBtn.MouseButton1Click:Connect(function() setOpen(not isOpen) end)
    dropFrame.AncestryChanged:Connect(function()
        if not dropFrame:IsDescendantOf(game) then
            pcall(function() dropList:Destroy() end)
            dropdownLists[dropFrame] = nil
            dropdownClosers[dropFrame] = nil
        end
    end)

    local function setVal(v)
        if not v then return end
        for _, opt in ipairs(curOpts) do
            if opt == v then
                curSel = opt
                dropLbl.Text = text .. ":  " .. tostring(opt)
                dropFrame:SetAttribute("DropdownValue", tostring(opt))
                safeCall(callback, opt)
                return
            end
        end
    end

    local function updateOptions(newOpts, keep)
        if isOpen then closeInstant() end
        curOpts = {table.unpack(newOpts)}
        buildOptions(curOpts)
        local valid = false
        if keep then
            for _, o in ipairs(curOpts) do
                if o == curSel then valid = true; break end
            end
        end
        if valid then
            dropLbl.Text = text .. ":  " .. curSel
            dropFrame:SetAttribute("DropdownValue", curSel)
        else
            curSel = curOpts[1] or "None"
            dropLbl.Text = text .. ":  " .. curSel
            dropFrame:SetAttribute("DropdownValue", tostring(curSel))
            safeCall(callback, curSel)
        end
        if not isInitializing then saveConfig(nil, false) end
    end

    local eid = makeElementId(tab, text, "Dropdown")
    dropFrame:SetAttribute("ElementID", eid)
    dropFrame:SetAttribute("WidgetType", "Dropdown")
    dropFrame:SetAttribute("DropdownValue", curSel)

    elementSetters[dropFrame] = function(v)
        setVal(v)
        if not isInitializing then saveConfig(nil, false) end
    end
    elementCallbacks[dropFrame] = callback

    if restorationQueue[eid] and restorationQueue[eid].Type == "Dropdown" then
        setVal(restorationQueue[eid].Value)
        restorationQueue[eid] = nil
    end

    table.insert(tab.Elements, dropFrame)
    return {
        Frame = dropFrame,
        GetValue = function() return curSel end,
        SetValue = function(v)
            setVal(v)
            if not isInitializing then saveConfig(nil, false) end
        end,
        UpdateOptions = updateOptions,
        SetOpen = setOpen,
        Close = function() setOpen(false) end,
        IsOpen = function() return isOpen end,
    }
end

function GuiLibrary:CreateLabel(tab, text)
    if not tab or not tab.Content then warn("[Void Dev lib] CreateLabel: invalid tab"); return nil end
    text = tostring(text or "")
    local lbl = Instance.new("TextLabel")
    lbl.Name = text .. "Label"
    lbl.Size = UDim2.new(1, 0, 0, 15)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = COLORS.TEXT_MUTED
    lbl.TextSize = 12
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextYAlignment = Enum.TextYAlignment.Center
    lbl.Parent = tab.Content
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, 14)
    p.Parent = lbl
    table.insert(tab.Elements, lbl)

    local api = {Instance = lbl, Frame = lbl}
    api.GetText = function() return lbl.Text end
    api.SetText = function(t) lbl.Text = tostring(t or ""); return api end
    api.SetColor = function(c3) if typeof(c3) == "Color3" then lbl.TextColor3 = c3 end; return api end
    api.SetVisible = function(v) lbl.Visible = v and true or false; return api end
    return api
end

function GuiLibrary:CreateSection(tab, title)
    if not tab or not tab.Content then warn("[Void Dev lib] CreateSection: invalid tab"); return nil end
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
    local api = {Instance = f, Frame = f}
    api.GetText = function() return lbl.Text end
    api.SetText = function(t) lbl.Text = string.upper(tostring(t or "")); return api end
    api.SetVisible = function(v) f.Visible = v and true or false; return api end
    return api
end

function GuiLibrary:CreateInput(tab, placeholder, callback)
    if not tab or not tab.Content then warn("[Void Dev lib] CreateInput: invalid tab"); return nil end
    placeholder = tostring(placeholder or "")
    local f = Instance.new("Frame")
    f.Name = placeholder .. "Input"
    f.Size = UDim2.new(1, 0, 0, 40)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -20, 1, -12)
    box.Position = UDim2.new(0, 10, 0, 6)
    box.BackgroundColor3 = COLORS.PRIMARY
    box.PlaceholderText = placeholder
    box.PlaceholderColor3 = COLORS.TEXT_MUTED
    box.Text = ""
    box.TextColor3 = COLORS.TEXT
    box.TextSize = 12
    box.Font = Enum.Font.Gotham
    box.BorderSizePixel = 0
    box.ClearTextOnFocus = false
    box.Parent = f
    createCorner(box, 6)

    local bp = Instance.new("UIPadding")
    bp.PaddingLeft = UDim.new(0, 8)
    bp.Parent = box

    box.FocusLost:Connect(function(enter)
        f:SetAttribute("InputValue", box.Text)
        if enter then safeCall(callback, box.Text) end
        if not isInitializing then saveConfig(nil, false) end
    end)
    box.Focused:Connect(function()
        local existing = box:FindFirstChildWhichIsA("UIStroke")
        if not existing then createStroke(box, 1.5, COLORS.ACCENT) end
    end)
    box.FocusLost:Connect(function()
        local s = box:FindFirstChildWhichIsA("UIStroke")
        if s then s:Destroy() end
    end)

    local eid = makeElementId(tab, placeholder, "Input")
    f:SetAttribute("ElementID", eid)
    f:SetAttribute("WidgetType", "Input")
    f:SetAttribute("InputValue", "")

    local function setInput(v)
        if type(v) == "string" then
            box.Text = v
            f:SetAttribute("InputValue", v)
            safeCall(callback, v)
            if not isInitializing then saveConfig(nil, false) end
        end
    end
    elementSetters[f] = setInput
    elementCallbacks[f] = callback

    if restorationQueue[eid] and restorationQueue[eid].Type == "Input" then
        setInput(restorationQueue[eid].Value)
        restorationQueue[eid] = nil
    end

    table.insert(tab.Elements, f)
    return {
        Frame = f,
        TextBox = box,
        GetValue = function() return box.Text end,
        SetValue = function(v) setInput(v) end,
    }
end

function GuiLibrary:CreateTextbox(tab, label, default, onChange, opts)
    if not tab or not tab.Content then warn("[Void Dev lib] CreateTextbox: invalid tab"); return nil end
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
    box.Name = "TextboxField"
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

    local bp = Instance.new("UIPadding")
    bp.PaddingLeft = UDim.new(0, 6)
    bp.PaddingRight = UDim.new(0, 6)
    bp.Parent = box

    local isPassword = opts.password == true
    local realText = box.Text
    if isPassword then
        box.Text = string.rep("•", #realText)
    end

    local lastValid = realText

    local function tryApply(text, fromKeystroke)
        local accept = true
        if opts.validate then
            local ok, result = safeCall(opts.validate, text)
            accept = ok and result ~= false
        end
        if accept and onChange then
            local ok, result = safeCall(onChange, text)
            if not ok or result == false then accept = false end
        end
        if accept then
            lastValid = text
            f:SetAttribute("TextboxValue", text)
            if not isInitializing and not fromKeystroke then saveConfig(nil, false) end
        else
            if not fromKeystroke then box.Text = lastValid end
        end
    end

    if opts.live then
        box:GetPropertyChangedSignal("Text"):Connect(function()
            if isPassword then
                realText = box.Text
                tryApply(realText, true)
            else
                tryApply(box.Text, true)
            end
        end)
    end

    box.Focused:Connect(function()
        if isPassword then box.Text = realText end
    end)

    box.FocusLost:Connect(function()
        if isPassword then
            realText = box.Text
            box.Text = string.rep("•", #realText)
            tryApply(realText, false)
        else
            tryApply(box.Text, false)
        end
    end)

    local eid = makeElementId(tab, label, "Textbox")
    f:SetAttribute("ElementID", eid)
    f:SetAttribute("WidgetType", "Textbox")
    f:SetAttribute("TextboxValue", realText)

    elementSetters[f] = function(v)
        if type(v) == "string" then
            realText = v
            box.Text = isPassword and string.rep("•", #v) or v
            lastValid = v
            f:SetAttribute("TextboxValue", v)
        end
    end

    if restorationQueue[eid] and restorationQueue[eid].Type == "Textbox" then
        local v = tostring(restorationQueue[eid].Value or "")
        realText = v
        box.Text = isPassword and string.rep("•", #v) or v
        lastValid = v
        f:SetAttribute("TextboxValue", v)
        restorationQueue[eid] = nil
    end

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f, TextBox = box,
        GetValue = function() return isPassword and realText or box.Text end,
        SetValue = function(v)
            if type(v) == "string" then
                realText = v
                box.Text = isPassword and string.rep("•", #v) or v
                lastValid = v
                f:SetAttribute("TextboxValue", v)
            end
        end,
    }
end

function GuiLibrary:CreateColorPicker(tab, text, defaultColor, callback)
    if not tab or not tab.Content then warn("[Void Dev lib] CreateColorPicker: invalid tab"); return nil end
    local baseH = 50
    local cf = Instance.new("Frame")
    cf.Name = text .. "ColorPicker"
    cf.Size = UDim2.new(1, 0, 0, baseH)
    cf.BackgroundColor3 = COLORS.HOVER
    cf.BorderSizePixel = 0
    cf.ClipsDescendants = false
    cf.Parent = tab.Content
    createCorner(cf, 8); createStroke(cf, 1, COLORS.BORDER)

    local swatch = Instance.new("TextButton")
    swatch.Size = UDim2.new(0, 34, 0, 34)
    swatch.Position = UDim2.new(0, 8, 0, 8)
    swatch.BackgroundColor3 = defaultColor or Color3.new(1, 1, 1)
    swatch.Text = ""
    swatch.BorderSizePixel = 0
    swatch.AutoButtonColor = false
    swatch.ZIndex = 210
    swatch.Parent = cf
    createCorner(swatch, 8); createStroke(swatch, 1.5, COLORS.BORDER)

    local clbl = Instance.new("TextLabel")
    clbl.Size = UDim2.new(0.5, 0, 0, 20)
    clbl.Position = UDim2.new(0, 52, 0, 7)
    clbl.BackgroundTransparency = 1
    clbl.Text = text
    clbl.TextColor3 = COLORS.TEXT
    clbl.TextSize = 13
    clbl.Font = Enum.Font.Gotham
    clbl.TextXAlignment = Enum.TextXAlignment.Left
    clbl.Parent = cf

    local function mkBox(lx, defVal)
        local box = Instance.new("TextBox")
        box.Size = UDim2.new(0, 38, 0, 18)
        box.Position = UDim2.new(0, lx, 0, 28)
        box.BackgroundColor3 = COLORS.PRIMARY
        box.Text = tostring(defVal)
        box.PlaceholderText = "0-255"
        box.PlaceholderColor3 = COLORS.TEXT_MUTED
        box.TextColor3 = COLORS.TEXT
        box.TextSize = 11
        box.Font = Enum.Font.GothamBold
        box.TextXAlignment = Enum.TextXAlignment.Center
        box.BorderSizePixel = 0
        box.Parent = cf
        createCorner(box, 4)
        return box
    end

    local dc = defaultColor or Color3.new(1, 1, 1)
    local rBox = mkBox(52, math.floor(dc.R * 255))
    local gBox = mkBox(95, math.floor(dc.G * 255))
    local bBox = mkBox(138, math.floor(dc.B * 255))

    for _, pair in ipairs({{"R", 52}, {"G", 95}, {"B", 138}}) do
        local lb = Instance.new("TextLabel")
        lb.Size = UDim2.new(0, 10, 0, 18)
        lb.Position = UDim2.new(0, pair[2] - 12, 0, 28)
        lb.BackgroundTransparency = 1
        lb.Text = pair[1]
        lb.TextColor3 = COLORS.TEXT_MUTED
        lb.TextSize = 9
        lb.Font = Enum.Font.GothamBold
        lb.Parent = cf
    end

    local curColor = dc
    local hue, sat, val = Color3.toHSV(dc)
    local transparency = 0
    local popOpen = false

    local function setHSV(h, s, v, t)
        hue = math.clamp(h or hue, 0, 1)
        sat = math.clamp(s or sat, 0, 1)
        val = math.clamp(v or val, 0, 1)
        transparency = math.clamp(t or transparency, 0, 1)
        curColor = Color3.fromHSV(hue, sat, val)
        rBox.Text = tostring(math.floor(curColor.R * 255))
        gBox.Text = tostring(math.floor(curColor.G * 255))
        bBox.Text = tostring(math.floor(curColor.B * 255))
        swatch.BackgroundColor3 = curColor
        swatch.BackgroundTransparency = transparency
        cf:SetAttribute("ColorValue", curColor)
        cf:SetAttribute("TransparencyValue", transparency)
        safeCall(callback, curColor, transparency)
        if not isInitializing then saveConfig(nil, false) end
    end

    local function setColor(inp, t)
        local c = nil
        if typeof(inp) == "Color3" then
            c = inp
        elseif type(inp) == "table" and inp.R then
            c = Color3.new(inp.R, inp.G, inp.B)
            if t == nil and inp.T then t = inp.T end
        end
        if c then
            curColor = c
            hue, sat, val = Color3.toHSV(c)
            setHSV(hue, sat, val, t)
            return true
        end
        return false
    end

    local function onRGB()
        local r = math.clamp(tonumber(rBox.Text) or 0, 0, 255)
        local g = math.clamp(tonumber(gBox.Text) or 0, 0, 255)
        local b = math.clamp(tonumber(bBox.Text) or 0, 0, 255)
        setColor(Color3.new(r / 255, g / 255, b / 255))
    end
    rBox.FocusLost:Connect(onRGB)
    gBox.FocusLost:Connect(onRGB)
    bBox.FocusLost:Connect(onRGB)

    swatch.MouseButton1Click:Connect(function()
        popOpen = not popOpen
        swatch:SetAttribute("Open", popOpen and 1 or 0)
    end)

    local eid = makeElementId(tab, text, "ColorPicker")
    cf:SetAttribute("ElementID", eid)
    cf:SetAttribute("WidgetType", "ColorPicker")
    cf:SetAttribute("ColorValue", curColor)
    cf:SetAttribute("TransparencyValue", transparency)

    elementSetters[cf] = setColor
    elementCallbacks[cf] = callback

    if restorationQueue[eid] and restorationQueue[eid].Type == "ColorPicker" then
        if setColor(restorationQueue[eid].Value) then restorationQueue[eid] = nil end
    end

    table.insert(tab.Elements, cf)
    return {
        Frame = cf,
        GetValue = function() return curColor end,
        GetTransparency = function() return transparency end,
        SetColor = function(c, t) if setColor(c, t) then return true end; return false end,
        SetTransparency = function(t) setHSV(hue, sat, val, t) end,
    }
end

-- ── Keybind helpers ──────────────────────────────────────────────────
local function mouseName(uit)
    local n = tostring(uit):match("MouseButton(%d+)")
    return n and ("MB" .. n) or nil
end

local function isMouseButton(uit)
    return typeof(uit) == "EnumItem" and uit.EnumType == Enum.UserInputType and mouseName(uit) ~= nil
end

local function isBindableMouse(uit)
    return isMouseButton(uit) and uit ~= Enum.UserInputType.MouseButton1
end

local function bindIsBanned(b)
    return b ~= nil and b.type == "mouse" and b.value == Enum.UserInputType.MouseButton1
end

local DIGIT_KC = {["0"]="Zero", ["1"]="One", ["2"]="Two", ["3"]="Three", ["4"]="Four",
                  ["5"]="Five", ["6"]="Six", ["7"]="Seven", ["8"]="Eight", ["9"]="Nine"}

local function charToKeyCode(ch)
    if type(ch) ~= "string" or ch == "" then return nil end
    if ch == " " then return Enum.KeyCode.Space end
    local up = ch:upper()
    local name
    if up:match("^%a$") then name = up
    elseif DIGIT_KC[ch] then name = DIGIT_KC[ch] end
    if not name then return nil end
    local ok, kc = pcall(function() return Enum.KeyCode[name] end)
    if ok and kc then return kc end
    return nil
end

local function bindToString(b)
    if not b then return "None" end
    if b.type == "key" then return b.value.Name end
    if b.type == "side" then return b.name end
    if b.type == "mouse" then return mouseName(b.value) or "None" end
    return "None"
end

local function stringToBind(s)
    if not s or s == "" or s == "None" then return nil end
    if SideButtons.NAMES[s] then return {type = "side", name = s} end
    local mb = s:match("^MB(%d+)$")
    if mb then
        local ok, uit = pcall(function() return Enum.UserInputType["MouseButton" .. mb] end)
        if ok and uit then return {type = "mouse", value = uit} end
        return nil
    end
    local ok, kc = pcall(function() return Enum.KeyCode[s] end)
    if ok and kc then return {type = "key", value = kc} end
    return nil
end

local function matchesBind(b, inp)
    if not b then return false end
    if b.type == "key" then
        return inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode == b.value
    end
    if b.type == "mouse" then return inp.UserInputType == b.value end
    return false
end

function GuiLibrary:CreateKeybind(tab, text, defaultKey, callback)
    if not tab or not tab.Content then warn("[Void Dev lib] CreateKeybind: invalid tab"); return nil end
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

    local curBind
    if typeof(defaultKey) == "EnumItem" then
        if defaultKey.EnumType == Enum.KeyCode then
            curBind = {type = "key", value = defaultKey}
        elseif isMouseButton(defaultKey) then
            curBind = {type = "mouse", value = defaultKey}
        end
    end

    local kbBtn = Instance.new("TextButton")
    kbBtn.Name = "KeybindButton"
    kbBtn.Size = UDim2.new(0, 72, 0, 26)
    kbBtn.Position = UDim2.new(1, -80, 0.5, -13)
    kbBtn.BackgroundColor3 = COLORS.PRIMARY
    kbBtn.Text = bindToString(curBind)
    kbBtn.TextColor3 = COLORS.TEXT
    kbBtn.TextSize = 11
    kbBtn.Font = Enum.Font.GothamBold
    kbBtn.BorderSizePixel = 0
    kbBtn.AutoButtonColor = false
    kbBtn.Parent = f
    createCorner(kbBtn, 6); createStroke(kbBtn, 1, COLORS.BORDER)

    local listening = false
    local lastTrig = 0

    local function commit()
        kbBtn.Text = bindToString(curBind)
        f:SetAttribute("KeybindValue", bindToString(curBind))
    end

    local function setKeybind(v)
        if v == nil or v == false or v == "None" or v == "" then
            curBind = nil
            commit()
            return true
        end
        local b
        if typeof(v) == "EnumItem" then
            if v.EnumType == Enum.KeyCode then b = {type = "key", value = v}
            elseif isMouseButton(v) then b = {type = "mouse", value = v} end
        elseif type(v) == "string" then
            b = stringToBind(v)
        end
        if bindIsBanned(b) then curBind = nil; commit(); return true end
        if b then curBind = b; commit(); return true end
        return false
    end

    commit()

    kbBtn.MouseButton1Click:Connect(function()
        if listening then return end
        listening = true
        kbBtn.Text = "..."
        createTween(kbBtn, {BackgroundColor3 = COLORS.WARNING})

        local uisConn, sideConn, textConn, focusConn, box, done
        local function finish(newBind)
            if done then return end
            done = true
            curBind = newBind
            commit()
            listening = false
            createTween(kbBtn, {BackgroundColor3 = COLORS.PRIMARY})
            if uisConn then uisConn:Disconnect() end
            if sideConn then sideConn:Disconnect() end
            if textConn then textConn:Disconnect() end
            if focusConn then focusConn:Disconnect() end
            if box then box:Destroy() end
            if not isInitializing then saveConfig(nil, false) end
        end

        box = Instance.new("TextBox")
        box.Size = UDim2.new(0, 1, 0, 1)
        box.BackgroundTransparency = 1
        box.TextTransparency = 1
        box.Text = ""
        box.ClearTextOnFocus = false
        box.MultiLine = false
        box.Parent = f

        textConn = box:GetPropertyChangedSignal("Text"):Connect(function()
            local t = box.Text
            if t == "" then return end
            local kc = charToKeyCode(t:sub(-1))
            box.Text = ""
            if kc then finish({type = "key", value = kc}) end
        end)

        focusConn = box.FocusLost:Connect(function(_, inp)
            if inp and inp.KeyCode == Enum.KeyCode.Escape then finish(nil) end
        end)

        uisConn = UserInputService.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.Keyboard then
                local kc = inp.KeyCode
                if kc == Enum.KeyCode.Backspace or kc == Enum.KeyCode.Delete or kc == Enum.KeyCode.Escape then
                    finish(nil)
                elseif kc ~= Enum.KeyCode.Unknown then
                    finish({type = "key", value = kc})
                end
            elseif isBindableMouse(inp.UserInputType) then
                finish({type = "mouse", value = inp.UserInputType})
            end
        end)

        sideConn = SideButtons.onBegan(function(name)
            finish({type = "side", name = name})
        end)

        task.defer(function()
            if not done and box then pcall(function() box:CaptureFocus() end) end
        end)
        task.delay(10, function() finish(curBind) end)
    end)

    kbBtn.MouseButton2Click:Connect(function()
        if listening then return end
        setKeybind(nil)
        if not isInitializing then saveConfig(nil, false) end
    end)

    local kbConn = UserInputService.InputBegan:Connect(function(inp, gp)
        if listening then return end
        if UserInputService:GetFocusedTextBox() then return end
        if curBind and curBind.type == "mouse" and gp then return end
        if tick() - lastTrig < 0.2 then return end
        if matchesBind(curBind, inp) then
            lastTrig = tick()
            safeCall(callback)
        end
    end)
    trackWindowConn(tab.Window, kbConn)

    local sideTrig = SideButtons.onBegan(function(name)
        if listening then return end
        if not (curBind and curBind.type == "side" and curBind.name == name) then return end
        if tick() - lastTrig < 0.2 then return end
        lastTrig = tick()
        safeCall(callback)
    end)
    trackWindowConn(tab.Window, sideTrig)

    local eid = makeElementId(tab, text, "Keybind")
    f:SetAttribute("ElementID", eid)
    f:SetAttribute("WidgetType", "Keybind")
    f:SetAttribute("KeybindValue", bindToString(curBind))

    elementSetters[f] = function(v)
        if setKeybind(v) and not isInitializing then saveConfig(nil, false) end
    end

    if restorationQueue[eid] and restorationQueue[eid].Type == "Keybind" then
        if setKeybind(restorationQueue[eid].Value) then restorationQueue[eid] = nil end
    end

    table.insert(tab.Elements, f)
    return {
        Frame = f,
        GetKey = function() return curBind and curBind.type == "key" and curBind.value or nil end,
        GetBind = function() return curBind and {type = curBind.type, value = curBind.value, name = curBind.name} or nil end,
        IsDown = function()
            if not curBind then return false end
            if curBind.type == "side" then return SideButtons.isDown(curBind.name) end
            if curBind.type == "key" then return UserInputService:IsKeyDown(curBind.value) end
            if curBind.type == "mouse" then return UserInputService:IsMouseButtonPressed(curBind.value) end
            return false
        end,
        SetKey = function(v)
            local ok = setKeybind(v)
            if ok and not isInitializing then saveConfig(nil, false) end
            return ok
        end,
    }
end

function GuiLibrary:CreateMultiSelect(tab, text, options, defaults, callback)
    if not tab or not tab.Content then warn("[Void Dev lib] CreateMultiSelect: invalid tab"); return nil end
    local mf = GuiLibrary.CurrentWindow and GuiLibrary.CurrentWindow.MainFrame

    local dropFrame = Instance.new("Frame")
    dropFrame.Name = text .. "MultiSelect"
    dropFrame.Size = UDim2.new(1, 0, 0, 40)
    dropFrame.BackgroundColor3 = COLORS.HOVER
    dropFrame.BorderSizePixel = 0
    dropFrame.Parent = tab.Content
    createCorner(dropFrame, 8); createStroke(dropFrame, 1, COLORS.BORDER)

    local dropBtn = Instance.new("TextButton")
    dropBtn.Name = "DropdownButton"
    dropBtn.Size = UDim2.new(1, -16, 0, 28)
    dropBtn.Position = UDim2.new(0, 8, 0.5, -14)
    dropBtn.BackgroundColor3 = COLORS.PRIMARY
    dropBtn.Text = ""
    dropBtn.BorderSizePixel = 0
    dropBtn.AutoButtonColor = false
    dropBtn.ZIndex = 2
    dropBtn.Parent = dropFrame
    createCorner(dropBtn, 6)

    local dropLbl = Instance.new("TextLabel")
    dropLbl.Size = UDim2.new(1, -30, 1, 0)
    dropLbl.Position = UDim2.new(0, 10, 0, 0)
    dropLbl.BackgroundTransparency = 1
    dropLbl.TextColor3 = COLORS.TEXT
    dropLbl.TextSize = 12
    dropLbl.Font = Enum.Font.Gotham
    dropLbl.TextXAlignment = Enum.TextXAlignment.Left
    dropLbl.ZIndex = 3
    dropLbl.Parent = dropBtn

    local dropArrow = Instance.new("TextLabel")
    dropArrow.Size = UDim2.new(0, 20, 1, 0)
    dropArrow.Position = UDim2.new(1, -22, 0, 0)
    dropArrow.BackgroundTransparency = 1
    dropArrow.Text = "v"
    dropArrow.TextColor3 = COLORS.TEXT_MUTED
    dropArrow.TextSize = 11
    dropArrow.Font = Enum.Font.GothamBold
    dropArrow.ZIndex = 3
    dropArrow.Parent = dropBtn

    local dropList = Instance.new("ScrollingFrame")
    dropList.Name = "MultiSelectList_" .. text
    dropList.Size = UDim2.new(0, 0, 0, 0)
    dropList.BackgroundColor3 = COLORS.PRIMARY
    dropList.Visible = false
    dropList.ZIndex = 600
    dropList.ScrollBarThickness = 4
    dropList.ScrollBarImageColor3 = COLORS.ACCENT
    dropList.BorderSizePixel = 0
    dropList.Parent = mf or tab.Content
    createCorner(dropList, 8); createStroke(dropList, 1, COLORS.BORDER)
    dropdownLists[dropFrame] = dropList

    local lp = Instance.new("UIListLayout")
    lp.SortOrder = Enum.SortOrder.LayoutOrder
    lp.Parent = dropList

    local ldp = Instance.new("UIPadding")
    ldp.PaddingTop = UDim.new(0, 4)
    ldp.PaddingBottom = UDim.new(0, 4)
    ldp.PaddingLeft = UDim.new(0, 4)
    ldp.PaddingRight = UDim.new(0, 4)
    ldp.Parent = dropList

    local curOpts = {table.unpack(options)}
    local selected = {}
    for _, o in ipairs(defaults or {}) do selected[o] = true end
    local isOpen = false
    local closeToken = 0

    local function summary()
        local n = 0
        for _, v in pairs(selected) do if v then n = n + 1 end end
        if n == 0 then return text .. ":  none"
        elseif n <= 3 then
            local parts = {}
            for _, o in ipairs(curOpts) do
                if selected[o] then table.insert(parts, o) end
            end
            return text .. ":  " .. table.concat(parts, ", ")
        else
            return text .. ":  " .. n .. " selected"
        end
    end

    local function refreshLabel() dropLbl.Text = summary() end

    local function getListRect()
        local btnAbs = dropBtn.AbsolutePosition
        local mfAbs = mf and mf.AbsolutePosition or Vector2.new(0, 0)
        local bounds = mf and mf.AbsoluteSize or Vector2.new(600, 400)
        local w = math.min(dropBtn.AbsoluteSize.X, math.max(bounds.X - 8, 1))
        local h = math.min(#curOpts * 28 + 8, 200, math.max(bounds.Y - 8, 1))
        local relX = math.clamp(btnAbs.X - mfAbs.X, 4, math.max(4, bounds.X - w - 4))
        local belowY = btnAbs.Y - mfAbs.Y + dropBtn.AbsoluteSize.Y + 6
        local aboveY = btnAbs.Y - mfAbs.Y - h - 6
        local relY = belowY
        if belowY + h > bounds.Y - 4 and aboveY >= 4 then relY = aboveY end
        relY = math.clamp(relY, 4, math.max(4, bounds.Y - h - 4))
        return relX, relY, w, h
    end

    local function closeInstant()
        closeToken = closeToken + 1
        isOpen = false
        dropArrow.Text = "v"
        dropArrow.Rotation = 0
        dropList.Visible = false
        dropList.Size = UDim2.new(0, dropList.Size.X.Offset, 0, 0)
    end
    dropdownClosers[dropFrame] = closeInstant

    local function updateListPosition()
        if not isOpen or not dropList.Parent then return end
        local rx, ry, w = getListRect()
        dropList.Position = UDim2.new(0, rx, 0, ry)
        dropList.Size = UDim2.new(0, w, 0, dropList.Size.Y.Offset)
    end

    dropBtn:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateListPosition)
    dropBtn:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateListPosition)
    if tab.Content:IsA("ScrollingFrame") then
        tab.Content:GetPropertyChangedSignal("CanvasPosition"):Connect(updateListPosition)
    end

    local function buildOptions()
        for _, c in ipairs(dropList:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        dropList.CanvasSize = UDim2.new(0, 0, 0, #curOpts * 28 + 8)
        for i, opt in ipairs(curOpts) do
            local row = Instance.new("TextButton")
            row.Size = UDim2.new(1, 0, 0, 28)
            row.BackgroundColor3 = COLORS.ACCENT
            row.BackgroundTransparency = 1
            row.Text = ""
            row.BorderSizePixel = 0
            row.LayoutOrder = i
            row.ZIndex = 601
            row.Parent = dropList
            createCorner(row, 5)

            local check = Instance.new("TextLabel")
            check.Size = UDim2.new(0, 18, 0, 18)
            check.Position = UDim2.new(0, 6, 0.5, -9)
            check.BackgroundTransparency = 1
            check.Text = selected[opt] and "✓" or ""
            check.TextColor3 = COLORS.SUCCESS
            check.TextSize = 14
            check.Font = Enum.Font.GothamBold
            check.ZIndex = 602
            check.Parent = row

            local rl = Instance.new("TextLabel")
            rl.Size = UDim2.new(1, -32, 1, 0)
            rl.Position = UDim2.new(0, 28, 0, 0)
            rl.BackgroundTransparency = 1
            rl.Text = opt
            rl.TextColor3 = COLORS.TEXT_MUTED
            rl.TextSize = 12
            rl.Font = Enum.Font.Gotham
            rl.TextXAlignment = Enum.TextXAlignment.Left
            rl.ZIndex = 602
            rl.Parent = row

            row.MouseButton1Click:Connect(function()
                selected[opt] = not selected[opt]
                check.Text = selected[opt] and "✓" or ""
                refreshLabel()
                local snap = {}
                for k, v in pairs(selected) do if v then snap[k] = true end end
                dropFrame:SetAttribute("MultiSelectValue", HttpService:JSONEncode(snap))
                safeCall(callback, snap)
                if not isInitializing then saveConfig(nil, false) end
            end)
            row.MouseEnter:Connect(function()
                createTween(row, {BackgroundTransparency = 0.82})
                createTween(rl, {TextColor3 = COLORS.TEXT})
            end)
            row.MouseLeave:Connect(function()
                createTween(row, {BackgroundTransparency = 1})
                createTween(rl, {TextColor3 = COLORS.TEXT_MUTED})
            end)
        end
    end
    buildOptions()
    refreshLabel()

    local function setOpen(shouldOpen)
        shouldOpen = shouldOpen == true
        if shouldOpen == isOpen then
            if shouldOpen then updateListPosition() end
            return
        end
        if shouldOpen then
            for frame, closer in pairs(dropdownClosers) do
                if frame ~= dropFrame then pcall(closer) end
            end
            closeToken = closeToken + 1
            isOpen = true
            local rx, ry, w, h = getListRect()
            dropList.Position = UDim2.new(0, rx, 0, ry)
            dropList.Size = UDim2.new(0, w, 0, 0)
            dropList.CanvasSize = UDim2.new(0, 0, 0, #curOpts * 28 + 8)
            dropList.Visible = true
            createTween(dropArrow, {Rotation = 180})
            createTween(dropList, {Size = UDim2.new(0, w, 0, h)})
        else
            closeToken = closeToken + 1
            local token = closeToken
            isOpen = false
            createTween(dropArrow, {Rotation = 0})
            createTween(dropList, {Size = UDim2.new(0, dropList.Size.X.Offset, 0, 0)})
            task.wait(ANIM_TIME)
            if token == closeToken and not isOpen then dropList.Visible = false end
        end
    end

    dropBtn.MouseButton1Click:Connect(function() setOpen(not isOpen) end)
    dropFrame.AncestryChanged:Connect(function()
        if not dropFrame:IsDescendantOf(game) then
            pcall(function() dropList:Destroy() end)
            dropdownLists[dropFrame] = nil
            dropdownClosers[dropFrame] = nil
        end
    end)

    local function setSel(v)
        if type(v) ~= "table" then return false end
        selected = {}
        for k, b in pairs(v) do if b then selected[k] = true end end
        buildOptions()
        refreshLabel()
        dropFrame:SetAttribute("MultiSelectValue", HttpService:JSONEncode(selected))
        if callback then
            local snap = {}
            for k, b in pairs(selected) do if b then snap[k] = true end end
            safeCall(callback, snap)
        end
        return true
    end

    local function updateOptions(newOpts, keepSel)
        if isOpen then closeInstant() end
        curOpts = {table.unpack(newOpts)}
        if not keepSel then selected = {} end
        buildOptions()
        refreshLabel()
        dropFrame:SetAttribute("MultiSelectValue", HttpService:JSONEncode(selected))
        if not isInitializing then saveConfig(nil, false) end
    end

    local eid = makeElementId(tab, text, "MultiSelect")
    dropFrame:SetAttribute("ElementID", eid)
    dropFrame:SetAttribute("WidgetType", "MultiSelect")
    dropFrame:SetAttribute("MultiSelectValue", HttpService:JSONEncode(selected))

    elementSetters[dropFrame] = function(v)
        if setSel(v) and not isInitializing then saveConfig(nil, false) end
    end

    if restorationQueue[eid] and restorationQueue[eid].Type == "MultiSelect" then
        setSel(restorationQueue[eid].Value)
        restorationQueue[eid] = nil
    end

    table.insert(tab.Elements, dropFrame)
    return {
        Frame = dropFrame,
        GetValue = function()
            local snap = {}
            for k, b in pairs(selected) do if b then snap[k] = true end end
            return snap
        end,
        SetValue = function(v)
            local ok = setSel(v)
            if ok and not isInitializing then saveConfig(nil, false) end
            return ok
        end,
        UpdateOptions = updateOptions,
        SetOpen = setOpen,
        Close = function() setOpen(false) end,
        IsOpen = function() return isOpen end,
    }
end

-- ── BindGroup ────────────────────────────────────────────────────────
function GuiLibrary:CreateBindGroup(tab, title, list)
    if not tab or not tab.Content then warn("[Void Dev lib] CreateBindGroup: invalid tab"); return nil end
    list = list or {}
    local rowH = 30
    local headerH = title and 22 or 0
    local totalH = headerH + #list * rowH + 12

    local f = Instance.new("Frame")
    f.Name = (title or "BindGroup") .. "BindGroup"
    f.Size = UDim2.new(1, 0, 0, totalH)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    if title then
        local titleLbl = Instance.new("TextLabel")
        titleLbl.Size = UDim2.new(1, -20, 0, headerH)
        titleLbl.Position = UDim2.new(0, 12, 0, 4)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = title
        titleLbl.TextColor3 = COLORS.ACCENT
        titleLbl.TextSize = 11
        titleLbl.Font = Enum.Font.GothamBold
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left
        titleLbl.Parent = f
    end

    local bindings = {}

    local function listenKey(kbBtn, onFinish)
        if kbBtn:GetAttribute("Listening") then return end
        kbBtn:SetAttribute("Listening", true)
        kbBtn.Text = "..."
        createTween(kbBtn, {BackgroundColor3 = COLORS.WARNING})

        local uisConn, sideConn, textConn, focusConn, box, done
        local function finish(newBind)
            if done then return end
            done = true
            kbBtn:SetAttribute("Listening", false)
            createTween(kbBtn, {BackgroundColor3 = COLORS.PRIMARY})
            if uisConn then uisConn:Disconnect() end
            if sideConn then sideConn:Disconnect() end
            if textConn then textConn:Disconnect() end
            if focusConn then focusConn:Disconnect() end
            if box then box:Destroy() end
            onFinish(newBind)
        end

        box = Instance.new("TextBox")
        box.Size = UDim2.new(0, 1, 0, 1)
        box.BackgroundTransparency = 1
        box.TextTransparency = 1
        box.Text = ""
        box.ClearTextOnFocus = false
        box.MultiLine = false
        box.Parent = kbBtn

        textConn = box:GetPropertyChangedSignal("Text"):Connect(function()
            local t = box.Text
            if t == "" then return end
            local kc = charToKeyCode(t:sub(-1))
            box.Text = ""
            if kc then finish({type = "key", value = kc}) end
        end)

        focusConn = box.FocusLost:Connect(function(_, inp)
            if inp and inp.KeyCode == Enum.KeyCode.Escape then finish(nil) end
        end)

        uisConn = UserInputService.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.Keyboard then
                local kc = inp.KeyCode
                if kc == Enum.KeyCode.Backspace or kc == Enum.KeyCode.Delete or kc == Enum.KeyCode.Escape then
                    finish(nil)
                elseif kc ~= Enum.KeyCode.Unknown then
                    finish({type = "key", value = kc})
                end
            elseif isBindableMouse(inp.UserInputType) then
                finish({type = "mouse", value = inp.UserInputType})
            end
        end)

        sideConn = SideButtons.onBegan(function(name)
            finish({type = "side", name = name})
        end)

        task.defer(function()
            if not done and box then pcall(function() box:CaptureFocus() end) end
        end)
        task.delay(10, function() finish(nil) end)
    end

    for i, entry in ipairs(list) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -12, 0, rowH - 4)
        row.Position = UDim2.new(0, 6, 0, headerH + (i - 1) * rowH + 6)
        row.BackgroundTransparency = 1
        row.BorderSizePixel = 0
        row.Parent = f

        local rl = Instance.new("TextLabel")
        rl.Size = UDim2.new(1, -90, 1, 0)
        rl.Position = UDim2.new(0, 8, 0, 0)
        rl.BackgroundTransparency = 1
        rl.Text = entry.label or ("Bind " .. i)
        rl.TextColor3 = COLORS.TEXT
        rl.TextSize = 12
        rl.Font = Enum.Font.Gotham
        rl.TextXAlignment = Enum.TextXAlignment.Left
        rl.Parent = row

        local kbBtn = Instance.new("TextButton")
        kbBtn.Size = UDim2.new(0, 70, 0, 22)
        kbBtn.Position = UDim2.new(1, -78, 0.5, -11)
        kbBtn.BackgroundColor3 = COLORS.PRIMARY
        kbBtn.TextColor3 = COLORS.TEXT
        kbBtn.TextSize = 10
        kbBtn.Font = Enum.Font.GothamBold
        kbBtn.BorderSizePixel = 0
        kbBtn.AutoButtonColor = false
        kbBtn.Parent = row
        createCorner(kbBtn, 5); createStroke(kbBtn, 1, COLORS.BORDER)

        local curBind
        if typeof(entry.default) == "EnumItem" then
            if entry.default.EnumType == Enum.KeyCode then
                curBind = {type = "key", value = entry.default}
            elseif isBindableMouse(entry.default) then
                curBind = {type = "mouse", value = entry.default}
            end
        end
        kbBtn.Text = bindToString(curBind)

        local function applyBind(b)
            curBind = b
            kbBtn.Text = bindToString(curBind)
            local snap = {}
            for k, v in pairs(bindings) do snap[k] = bindToString(v.getBind()) end
            f:SetAttribute("BindGroupValue", HttpService:JSONEncode(snap))
            if not isInitializing then saveConfig(nil, false) end
            if entry.callback then safeCall(entry.callback, curBind) end
        end

        kbBtn.MouseButton1Click:Connect(function()
            listenKey(kbBtn, function(newBind) applyBind(newBind) end)
        end)

        local lastTrig = 0
        local function fireIfMatch()
            if not curBind then return end
            if tick() - lastTrig < 0.2 then return end
            lastTrig = tick()
            if entry.callback then safeCall(entry.callback, curBind) end
        end

        local uisConn = UserInputService.InputBegan:Connect(function(inp, gp)
            if not curBind then return end
            if curBind.type == "mouse" and gp then return end
            if matchesBind(curBind, inp) then fireIfMatch() end
        end)
        trackWindowConn(tab.Window, uisConn)

        local sideConn = SideButtons.onBegan(function(name)
            if curBind and curBind.type == "side" and curBind.name == name then
                fireIfMatch()
            end
        end)
        trackWindowConn(tab.Window, sideConn)

        bindings[entry.label or i] = {
            getBind = function() return curBind end,
            setBind = applyBind,
            IsDown = function()
                if not curBind then return false end
                if curBind.type == "side" then return SideButtons.isDown(curBind.name) end
                if curBind.type == "key" then return UserInputService:IsKeyDown(curBind.value) end
                if curBind.type == "mouse" then return UserInputService:IsMouseButtonPressed(curBind.value) end
                return false
            end,
        }
    end

    local eid = makeElementId(tab, title or "BindGroup", "BindGroup")
    f:SetAttribute("ElementID", eid)
    f:SetAttribute("WidgetType", "BindGroup")

    if restorationQueue[eid] and restorationQueue[eid].Type == "BindGroup" then
        local saved = restorationQueue[eid].Value
        if type(saved) == "table" then
            for label, strBind in pairs(saved) do
                local b = bindings[label]
                if b then b.setBind(stringToBind(strBind)) end
            end
        end
        restorationQueue[eid] = nil
    end

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f,
        GetBindings = function()
            local out = {}
            for k, b in pairs(bindings) do out[k] = b.getBind() end
            return out
        end,
        SetBinding = function(label, v)
            local b = bindings[label]
            if not b then return false end
            local parsed = typeof(v) == "string" and stringToBind(v) or v
            b.setBind(parsed)
            return true
        end,
    }
end

-- ── Search / ProgressBar / Gauge / PlayerList ────────────────────────
function GuiLibrary:CreateSearch(tab, placeholder, getItems, onPick)
    if not tab or not tab.Content then warn("[Void Dev lib] CreateSearch: invalid tab"); return nil end
    local rowH = 26
    local maxRows = 6

    local f = Instance.new("Frame")
    f.Name = "Search"
    f.Size = UDim2.new(1, 0, 0, 36 + rowH * maxRows + 8)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -20, 0, 26)
    box.Position = UDim2.new(0, 10, 0, 5)
    box.BackgroundColor3 = COLORS.PRIMARY
    box.Text = ""
    box.PlaceholderText = placeholder or "Search..."
    box.PlaceholderColor3 = COLORS.TEXT_MUTED
    box.TextColor3 = COLORS.TEXT
    box.TextSize = 12
    box.Font = Enum.Font.Gotham
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.BorderSizePixel = 0
    box.ClearTextOnFocus = false
    box.Parent = f
    createCorner(box, 5)

    local bp = Instance.new("UIPadding")
    bp.PaddingLeft = UDim.new(0, 8)
    bp.PaddingRight = UDim.new(0, 8)
    bp.Parent = box

    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.new(1, -16, 1, -44)
    list.Position = UDim2.new(0, 8, 0, 38)
    list.BackgroundColor3 = COLORS.PRIMARY
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 3
    list.ScrollBarImageColor3 = COLORS.ACCENT
    list.Parent = f
    createCorner(list, 6)

    local ll = Instance.new("UIListLayout")
    ll.SortOrder = Enum.SortOrder.LayoutOrder
    ll.Padding = UDim.new(0, 2)
    ll.Parent = list

    local lpp = Instance.new("UIPadding")
    lpp.PaddingTop = UDim.new(0, 4)
    lpp.PaddingLeft = UDim.new(0, 4)
    lpp.PaddingRight = UDim.new(0, 4)
    lpp.PaddingBottom = UDim.new(0, 4)
    lpp.Parent = list

    local function refresh()
        for _, c in ipairs(list:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        local _, items = safeCall(getItems, box.Text)
        if type(items) ~= "table" then items = {} end
        local q = box.Text:lower()
        local shown = {}
        for _, item in ipairs(items) do
            local name = type(item) == "string" and item or tostring(item.Name or item)
            if q == "" or name:lower():find(q, 1, true) then table.insert(shown, item) end
        end
        for i, item in ipairs(shown) do
            local name = type(item) == "string" and item or tostring(item.Name or item)
            local row = Instance.new("TextButton")
            row.Size = UDim2.new(1, 0, 0, rowH - 2)
            row.BackgroundColor3 = COLORS.HOVER
            row.BackgroundTransparency = 0.5
            row.Text = ""
            row.BorderSizePixel = 0
            row.LayoutOrder = i
            row.AutoButtonColor = false
            row.Parent = list
            createCorner(row, 4)

            local rl = Instance.new("TextLabel")
            rl.Size = UDim2.new(1, -16, 1, 0)
            rl.Position = UDim2.new(0, 10, 0, 0)
            rl.BackgroundTransparency = 1
            rl.Text = name
            rl.TextColor3 = COLORS.TEXT
            rl.TextSize = 12
            rl.Font = Enum.Font.Gotham
            rl.TextXAlignment = Enum.TextXAlignment.Left
            rl.Parent = row

            row.MouseEnter:Connect(function()
                createTween(row, {BackgroundTransparency = 0.2, BackgroundColor3 = COLORS.ACCENT})
            end)
            row.MouseLeave:Connect(function()
                createTween(row, {BackgroundTransparency = 0.5, BackgroundColor3 = COLORS.HOVER})
            end)
            row.MouseButton1Click:Connect(function() safeCall(onPick, item) end)
        end
        list.CanvasSize = UDim2.new(0, 0, 0, #shown * rowH + 8)
    end

    box:GetPropertyChangedSignal("Text"):Connect(refresh)
    refresh()

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f,
        Refresh = refresh,
        GetQuery = function() return box.Text end,
        SetQuery = function(q) box.Text = tostring(q or "") end,
    }
end

function GuiLibrary:CreateProgressBar(tab, label, getValue, opts)
    if not tab or not tab.Content then warn("[Void Dev lib] CreateProgressBar: invalid tab"); return nil end
    opts = opts or {}
    local pollInterval = math.clamp(tonumber(opts.interval) or 0.1, 0.03, 60)

    local f = Instance.new("Frame")
    f.Name = label .. "ProgressBar"
    f.Size = UDim2.new(1, 0, 0, 44)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.6, -10, 0, 16)
    lbl.Position = UDim2.new(0, 10, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = COLORS.TEXT
    lbl.TextSize = 12
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0.4, -10, 0, 16)
    valLbl.Position = UDim2.new(0.6, 0, 0, 4)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = "0%"
    valLbl.TextColor3 = COLORS.ACCENT
    valLbl.TextSize = 12
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = f

    local track = Instance.new("Frame")
    track.Name = "ProgressTrack"
    track.Size = UDim2.new(1, -20, 0, 8)
    track.Position = UDim2.new(0, 10, 1, -14)
    track.BackgroundColor3 = COLORS.BORDER
    track.BorderSizePixel = 0
    track.Parent = f
    createCorner(track, 4)

    local fill = Instance.new("Frame")
    fill.Name = "ProgressFill"
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = COLORS.ACCENT
    fill.BorderSizePixel = 0
    fill.Parent = track
    createCorner(fill, 4)

    local running = true
    local lastV = -1
    task.spawn(function()
        while running and f.Parent do
            local ok, v = pcall(getValue)
            if ok and type(v) == "number" then
                v = math.clamp(v, 0, 1)
                if math.abs(v - lastV) > 0.001 then
                    fill.Size = UDim2.new(v, 0, 1, 0)
                    valLbl.Text = string.format("%d%%", math.floor(v * 100 + 0.5))
                    lastV = v
                end
            end
            task.wait(pollInterval)
        end
    end)
    f.AncestryChanged:Connect(function()
        if not f:IsDescendantOf(game) then running = false end
    end)

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f,
        Stop = function() running = false end,
        Start = function()
            if running then return end
            running = true
            task.spawn(function()
                while running and f.Parent do
                    local ok, v = pcall(getValue)
                    if ok and type(v) == "number" then
                        v = math.clamp(v, 0, 1)
                        fill.Size = UDim2.new(v, 0, 1, 0)
                        valLbl.Text = string.format("%d%%", math.floor(v * 100 + 0.5))
                    end
                    task.wait(pollInterval)
                end
            end)
        end,
        SetGetter = function(fn) getValue = fn end,
    }
end

function GuiLibrary:CreateGauge(tab, label, minVal, maxVal, getValue, opts)
    if not tab or not tab.Content then warn("[Void Dev lib] CreateGauge: invalid tab"); return nil end
    opts = opts or {}
    minVal = tonumber(minVal) or 0
    maxVal = tonumber(maxVal) or (minVal + 100)
    if maxVal <= minVal then maxVal = minVal + 1 end
    local pollInterval = math.clamp(tonumber(opts.interval) or 0.1, 0.03, 60)
    local fmt = opts.format or "%.0f"

    local f = Instance.new("Frame")
    f.Name = label .. "Gauge"
    f.Size = UDim2.new(1, 0, 0, 48)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.6, -10, 0, 16)
    lbl.Position = UDim2.new(0, 10, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = COLORS.TEXT
    lbl.TextSize = 12
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0.4, -10, 0, 16)
    valLbl.Position = UDim2.new(0.6, 0, 0, 4)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = "-"
    valLbl.TextColor3 = COLORS.ACCENT
    valLbl.TextSize = 12
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = f

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -20, 0, 6)
    track.Position = UDim2.new(0, 10, 1, -14)
    track.BackgroundColor3 = COLORS.BORDER
    track.BorderSizePixel = 0
    track.Parent = f
    createCorner(track, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = COLORS.ACCENT
    fill.BorderSizePixel = 0
    fill.Parent = track
    createCorner(fill, 3)

    local minLbl = Instance.new("TextLabel")
    minLbl.Size = UDim2.new(0, 40, 0, 12)
    minLbl.Position = UDim2.new(0, 10, 1, -4)
    minLbl.BackgroundTransparency = 1
    minLbl.Text = string.format(fmt, minVal)
    minLbl.TextColor3 = COLORS.TEXT_MUTED
    minLbl.TextSize = 9
    minLbl.Font = Enum.Font.Gotham
    minLbl.TextXAlignment = Enum.TextXAlignment.Left
    minLbl.Parent = f

    local maxLbl = Instance.new("TextLabel")
    maxLbl.Size = UDim2.new(0, 40, 0, 12)
    maxLbl.Position = UDim2.new(1, -50, 1, -4)
    maxLbl.BackgroundTransparency = 1
    maxLbl.Text = string.format(fmt, maxVal)
    maxLbl.TextColor3 = COLORS.TEXT_MUTED
    maxLbl.TextSize = 9
    maxLbl.Font = Enum.Font.Gotham
    maxLbl.TextXAlignment = Enum.TextXAlignment.Right
    maxLbl.Parent = f

    local running = true
    task.spawn(function()
        while running and f.Parent do
            local ok, v = pcall(getValue)
            if ok and type(v) == "number" then
                local pct = math.clamp((v - minVal) / (maxVal - minVal), 0, 1)
                fill.Size = UDim2.new(pct, 0, 1, 0)
                valLbl.Text = string.format(fmt, v)
            end
            task.wait(pollInterval)
        end
    end)
    f.AncestryChanged:Connect(function()
        if not f:IsDescendantOf(game) then running = false end
    end)

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f,
        Stop = function() running = false end,
        SetGetter = function(fn) getValue = fn end,
    }
end

function GuiLibrary:CreatePlayerList(tab, onPickPlayer, opts)
    if not tab or not tab.Content then warn("[Void Dev lib] CreatePlayerList: invalid tab"); return nil end
    opts = opts or {}
    local LocalPlayer = Players.LocalPlayer
    local includeLocal = opts.includeLocal == true
    local rowH = 30
    local maxRows = opts.maxRows or 6

    local f = Instance.new("Frame")
    f.Name = "PlayerList"
    f.Size = UDim2.new(1, 0, 0, rowH * maxRows + 12)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.new(1, -12, 1, -12)
    list.Position = UDim2.new(0, 6, 0, 6)
    list.BackgroundColor3 = COLORS.PRIMARY
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 3
    list.ScrollBarImageColor3 = COLORS.ACCENT
    list.Parent = f
    createCorner(list, 6)

    local ll = Instance.new("UIListLayout")
    ll.SortOrder = Enum.SortOrder.Name
    ll.Padding = UDim.new(0, 2)
    ll.Parent = list

    local lpp = Instance.new("UIPadding")
    lpp.PaddingTop = UDim.new(0, 4)
    lpp.PaddingLeft = UDim.new(0, 4)
    lpp.PaddingRight = UDim.new(0, 4)
    lpp.PaddingBottom = UDim.new(0, 4)
    lpp.Parent = list

    local function refresh()
        for _, c in ipairs(list:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        local count = 0
        for _, p in ipairs(Players:GetPlayers()) do
            if includeLocal or p ~= LocalPlayer then
                count = count + 1
                local row = Instance.new("TextButton")
                row.Name = p.Name
                row.Size = UDim2.new(1, 0, 0, rowH - 2)
                row.BackgroundColor3 = COLORS.HOVER
                row.BackgroundTransparency = 0.5
                row.Text = ""
                row.BorderSizePixel = 0
                row.AutoButtonColor = false
                row.Parent = list
                createCorner(row, 4)

                local img = Instance.new("ImageLabel")
                img.Size = UDim2.new(0, 20, 0, 20)
                img.Position = UDim2.new(0, 6, 0.5, -10)
                img.BackgroundTransparency = 1
                img.BorderSizePixel = 0
                img.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=48&h=48", p.UserId)
                img.Parent = row
                createCorner(img, 10)

                local nm = Instance.new("TextLabel")
                nm.Size = UDim2.new(1, -36, 1, 0)
                nm.Position = UDim2.new(0, 32, 0, 0)
                nm.BackgroundTransparency = 1
                nm.Text = p.DisplayName ~= p.Name and (p.DisplayName .. " (@" .. p.Name .. ")") or p.Name
                nm.TextColor3 = COLORS.TEXT
                nm.TextSize = 12
                nm.Font = Enum.Font.Gotham
                nm.TextXAlignment = Enum.TextXAlignment.Left
                nm.Parent = row

                row.MouseEnter:Connect(function()
                    createTween(row, {BackgroundTransparency = 0.2, BackgroundColor3 = COLORS.ACCENT})
                end)
                row.MouseLeave:Connect(function()
                    createTween(row, {BackgroundTransparency = 0.5, BackgroundColor3 = COLORS.HOVER})
                end)
                row.MouseButton1Click:Connect(function()
                    if onPickPlayer then onPickPlayer(p) end
                end)
            end
        end
        list.CanvasSize = UDim2.new(0, 0, 0, count * rowH + 8)
    end

    refresh()
    local addConn = Players.PlayerAdded:Connect(refresh)
    local remConn = Players.PlayerRemoving:Connect(refresh)
    trackWindowConn(tab.Window, addConn)
    trackWindowConn(tab.Window, remConn)

    f.AncestryChanged:Connect(function()
        if not f:IsDescendantOf(game) then
            pcall(function() addConn:Disconnect() end)
            pcall(function() remConn:Disconnect() end)
        end
    end)

    table.insert(tab.Elements, f)
    return {Frame = f, Instance = f, Refresh = refresh}
end

-- ── Helper: pseudo-tab & list container ──────────────────────────────
local function makePseudoTab(parentTab, name, contentFrame)
    return {
        Name = tostring(parentTab.Name or "Tab") .. "_" .. tostring(name),
        Content = contentFrame,
        Elements = parentTab.Elements,
        Window = parentTab.Window,
    }
end

local function makeListContainer(parent, layoutOrder)
    local f = Instance.new("Frame")
    f.Name = "SubContainer_" .. tostring(math.random(10000, 99999))
    f.Size = UDim2.new(1, 0, 0, 0)
    f.AutomaticSize = Enum.AutomaticSize.Y
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.LayoutOrder = layoutOrder or 1
    f.Parent = parent
    local L = Instance.new("UIListLayout")
    L.SortOrder = Enum.SortOrder.LayoutOrder
    L.Padding = UDim.new(0, 6)
    L.Parent = f
    return f
end

-- ── Visual: Divider, Spacer, Badge, Stat, Image, Avatar ──────────────
function GuiLibrary:CreateDivider(tab, label)
    if not tab or not tab.Content then return nil end
    local f = Instance.new("Frame")
    f.Name = "Divider"
    f.Size = UDim2.new(1, 0, 0, label and 22 or 12)
    f.BackgroundTransparency = 1
    f.Parent = tab.Content

    local line = Instance.new("Frame")
    line.Size = UDim2.new(1, 0, 0, 1)
    line.Position = UDim2.new(0, 0, 0.5, 0)
    line.BackgroundColor3 = COLORS.BORDER
    line.BorderSizePixel = 0
    line.Parent = f

    if label then
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0, 0, 0, 20)
        lbl.AutomaticSize = Enum.AutomaticSize.X
        lbl.Position = UDim2.new(0.5, 0, 0.5, 0)
        lbl.AnchorPoint = Vector2.new(0.5, 0.5)
        lbl.BackgroundColor3 = COLORS.PRIMARY
        lbl.BorderSizePixel = 0
        lbl.Text = "  " .. tostring(label) .. "  "
        lbl.TextColor3 = COLORS.TEXT_MUTED
        lbl.TextSize = 10
        lbl.Font = Enum.Font.GothamBold
        lbl.Parent = f
    end
    table.insert(tab.Elements, f)
    return {Frame = f, Instance = f}
end

function GuiLibrary:CreateSpacer(tab, height)
    if not tab or not tab.Content then return nil end
    local f = Instance.new("Frame")
    f.Name = "Spacer"
    f.Size = UDim2.new(1, 0, 0, math.clamp(tonumber(height) or 8, 2, 200))
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    table.insert(tab.Elements, f)
    return {Frame = f, Instance = f}
end

function GuiLibrary:CreateBadge(tab, text, colorKind)
    if not tab or not tab.Content then return nil end
    local color = COLORS.ACCENT
    if colorKind == "success" then color = COLORS.SUCCESS
    elseif colorKind == "warn" or colorKind == "warning" then color = COLORS.WARNING
    elseif colorKind == "danger" or colorKind == "error" then color = COLORS.DANGER end

    local f = Instance.new("Frame")
    f.Name = "Badge"
    f.Size = UDim2.new(1, 0, 0, 22)
    f.BackgroundTransparency = 1
    f.Parent = tab.Content

    local tag = Instance.new("TextLabel")
    tag.Size = UDim2.new(0, 0, 0, 20)
    tag.AutomaticSize = Enum.AutomaticSize.X
    tag.Position = UDim2.new(0, 4, 0.5, 0)
    tag.AnchorPoint = Vector2.new(0, 0.5)
    tag.BackgroundColor3 = color
    tag.BorderSizePixel = 0
    tag.Text = " " .. tostring(text or "") .. " "
    tag.TextColor3 = Color3.new(1, 1, 1)
    tag.TextSize = 10
    tag.Font = Enum.Font.GothamBold
    tag.Parent = f
    createCorner(tag, 4)

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f,
        SetText = function(t) tag.Text = " " .. tostring(t) .. " " end,
        SetColor = function(c) tag.BackgroundColor3 = c end,
    }
end

function GuiLibrary:CreateStat(tab, label, getValue, opts)
    if not tab or not tab.Content then return nil end
    opts = opts or {}
    local interval = math.clamp(tonumber(opts.interval) or 0.25, 0.05, 5)

    local f = Instance.new("Frame")
    f.Name = label .. "Stat"
    f.Size = UDim2.new(1, 0, 0, 30)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.6, -10, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = tostring(label or "Stat")
    lbl.TextColor3 = COLORS.TEXT_MUTED
    lbl.TextSize = 12
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local val = Instance.new("TextLabel")
    val.Size = UDim2.new(0.4, -10, 1, 0)
    val.Position = UDim2.new(0.6, 0, 0, 0)
    val.BackgroundTransparency = 1
    val.Text = opts.default or "—"
    val.TextColor3 = COLORS.ACCENT
    val.TextSize = 12
    val.Font = Enum.Font.GothamBold
    val.TextXAlignment = Enum.TextXAlignment.Right
    val.Parent = f

    local running = true
    task.spawn(function()
        while running and f.Parent do
            local ok, v = pcall(getValue)
            if ok and v ~= nil then val.Text = tostring(v) end
            task.wait(interval)
        end
    end)
    f.AncestryChanged:Connect(function()
        if not f:IsDescendantOf(game) then running = false end
    end)

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f,
        SetGetter = function(fn) getValue = fn end,
        SetText = function(t) val.Text = tostring(t) end,
        Stop = function() running = false end,
    }
end

function GuiLibrary:CreateImage(tab, imageId, height, opts)
    if not tab or not tab.Content then return nil end
    opts = opts or {}
    local f = Instance.new("Frame")
    f.Name = "ImageWidget"
    f.Size = UDim2.new(1, 0, 0, math.clamp(tonumber(height) or 120, 32, 800))
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local img = Instance.new("ImageLabel")
    img.Size = UDim2.new(1, -8, 1, -8)
    img.Position = UDim2.new(0, 4, 0, 4)
    img.BackgroundTransparency = 1
    img.ScaleType = Enum.ScaleType.Fit
    img.Image = tostring(imageId or "")
    img.Parent = f
    createCorner(img, 6)

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f, Image = img,
        SetImage = function(id) img.Image = tostring(id) end,
        SetHeight = function(h) f.Size = UDim2.new(1, 0, 0, h) end,
    }
end

function GuiLibrary:CreateAvatar(tab, userId, opts)
    if not tab or not tab.Content then return nil end
    opts = opts or {}
    local size = math.clamp(tonumber(opts.size) or 80, 32, 400)

    local f = Instance.new("Frame")
    f.Name = "AvatarWidget"
    f.Size = UDim2.new(1, 0, 0, size + 20)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local img = Instance.new("ImageLabel")
    img.Size = UDim2.new(0, size, 0, size)
    img.Position = UDim2.new(0.5, -size / 2, 0.5, -size / 2)
    img.BackgroundColor3 = COLORS.PRIMARY
    img.BorderSizePixel = 0
    img.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", tonumber(userId) or 0)
    img.Parent = f
    createCorner(img, math.floor(size / 2))
    createStroke(img, 2, COLORS.ACCENT)

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f, Image = img,
        SetUser = function(uid)
            img.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", tonumber(uid) or 0)
        end,
    }
end

-- ── Interativos: Radio, ButtonRow, Collapsible, TabSelector ──────────
function GuiLibrary:CreateRadio(tab, text, options, callback)
    if not tab or not tab.Content then return nil end
    options = options or {}
    if #options == 0 then return nil end

    local f = Instance.new("Frame")
    f.Name = text .. "Radio"
    f.Size = UDim2.new(1, 0, 0, 40)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 22)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = tostring(text or "Radio")
    lbl.TextColor3 = COLORS.TEXT
    lbl.TextSize = 12
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local radioRow = Instance.new("Frame")
    radioRow.Size = UDim2.new(1, -16, 0, 22)
    radioRow.Position = UDim2.new(0, 8, 0, 16)
    radioRow.BackgroundTransparency = 1
    radioRow.Parent = f
    local rl = Instance.new("UIListLayout")
    rl.FillDirection = Enum.FillDirection.Horizontal
    rl.SortOrder = Enum.SortOrder.LayoutOrder
    rl.Padding = UDim.new(0, 4)
    rl.Parent = radioRow

    local current = options[1]
    local dots, labels = {}, {}

    local function applySelection(sel, fireCallback)
        current = sel
        for name, dot in pairs(dots) do
            local isOn = (name == sel)
            dot.BackgroundColor3 = isOn and COLORS.ACCENT or COLORS.BORDER
            local inner = dot:FindFirstChild("Inner")
            if inner then inner.Visible = isOn end
            if labels[name] then labels[name].TextColor3 = isOn and COLORS.TEXT or COLORS.TEXT_MUTED end
        end
        f:SetAttribute("RadioValue", tostring(sel))
        if fireCallback then safeCall(callback, sel) end
    end

    for i, opt in ipairs(options) do
        local row = Instance.new("TextButton")
        row.Size = UDim2.new(0, 0, 1, 0)
        row.AutomaticSize = Enum.AutomaticSize.X
        row.BackgroundTransparency = 1
        row.Text = ""
        row.BorderSizePixel = 0
        row.AutoButtonColor = false
        row.LayoutOrder = i
        row.Parent = radioRow

        local dot = Instance.new("Frame")
        dot.Size = UDim2.new(0, 14, 0, 14)
        dot.Position = UDim2.new(0, 0, 0.5, -7)
        dot.BackgroundColor3 = COLORS.BORDER
        dot.BorderSizePixel = 0
        dot.Parent = row
        createCorner(dot, 7)

        local inner = Instance.new("Frame")
        inner.Name = "Inner"
        inner.Size = UDim2.new(0, 8, 0, 8)
        inner.Position = UDim2.new(0.5, -4, 0.5, -4)
        inner.BackgroundColor3 = Color3.new(1, 1, 1)
        inner.BorderSizePixel = 0
        inner.Visible = false
        inner.Parent = dot
        createCorner(inner, 4)

        local ol = Instance.new("TextLabel")
        ol.Size = UDim2.new(0, 0, 1, 0)
        ol.AutomaticSize = Enum.AutomaticSize.X
        ol.Position = UDim2.new(0, 18, 0, 0)
        ol.BackgroundTransparency = 1
        ol.Text = tostring(opt)
        ol.TextColor3 = COLORS.TEXT_MUTED
        ol.TextSize = 11
        ol.Font = Enum.Font.Gotham
        ol.Parent = row

        dots[opt] = dot
        labels[opt] = ol

        row.MouseButton1Click:Connect(function()
            applySelection(opt, true)
            if not isInitializing then saveConfig(nil, false) end
        end)
    end

    local eid = makeElementId(tab, text, "Radio")
    f:SetAttribute("ElementID", eid)
    f:SetAttribute("WidgetType", "Radio")
    applySelection(current, false)

    elementSetters[f] = function(v) applySelection(tostring(v), true) end

    if restorationQueue[eid] and restorationQueue[eid].Type == "Radio" then
        applySelection(tostring(restorationQueue[eid].Value or current), false)
        restorationQueue[eid] = nil
    end

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f,
        GetValue = function() return current end,
        SetValue = function(v)
            applySelection(tostring(v), true)
            if not isInitializing then saveConfig(nil, false) end
        end,
    }
end

function GuiLibrary:CreateButtonRow(tab, buttons)
    if not tab or not tab.Content then return nil end
    buttons = buttons or {}

    local f = Instance.new("Frame")
    f.Name = "ButtonRow"
    f.Size = UDim2.new(1, 0, 0, 36)
    f.BackgroundTransparency = 1
    f.Parent = tab.Content
    local L = Instance.new("UIListLayout")
    L.FillDirection = Enum.FillDirection.Horizontal
    L.SortOrder = Enum.SortOrder.LayoutOrder
    L.Padding = UDim.new(0, 6)
    L.Parent = f

    local handles = {}
    for i, entry in ipairs(buttons) do
        local btn = Instance.new("TextButton")
        btn.Name = (entry.text or "Btn") .. "Btn"
        btn.Size = UDim2.new(1 / math.max(#buttons, 1), -(#buttons - 1) * 2, 1, 0)
        btn.BackgroundColor3 = entry.color or COLORS.ACCENT
        btn.Text = tostring(entry.text or "")
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.TextSize = 12
        btn.Font = Enum.Font.GothamBold
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = false
        btn.LayoutOrder = i
        btn.Parent = f
        createCorner(btn, 6)

        local baseColor = entry.color or COLORS.ACCENT
        btn.MouseEnter:Connect(function()
            createTween(btn, {BackgroundColor3 = Color3.fromRGB(
                math.min(math.floor(baseColor.R * 255) + 25, 255),
                math.min(math.floor(baseColor.G * 255) + 25, 255),
                math.min(math.floor(baseColor.B * 255) + 25, 255))})
        end)
        btn.MouseLeave:Connect(function()
            createTween(btn, {BackgroundColor3 = baseColor})
        end)
        btn.MouseButton1Click:Connect(function()
            if entry.callback then safeCall(entry.callback) end
        end)
        handles[entry.text or i] = btn
    end

    table.insert(tab.Elements, f)
    return {Frame = f, Instance = f, Buttons = handles}
end

function GuiLibrary:CreateCollapsible(tab, title, defaultOpen)
    if not tab or not tab.Content then return nil end
    defaultOpen = defaultOpen ~= false

    local f = Instance.new("Frame")
    f.Name = (title or "Section") .. "Collapsible"
    f.Size = UDim2.new(1, 0, 0, 28)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 6); createStroke(f, 1, COLORS.BORDER)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -40, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = tostring(title or "Section")
    lbl.TextColor3 = COLORS.ACCENT
    lbl.TextSize = 11
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local arrow = Instance.new("TextLabel")
    arrow.Size = UDim2.new(0, 20, 1, 0)
    arrow.Position = UDim2.new(1, -26, 0, 0)
    arrow.BackgroundTransparency = 1
    arrow.Text = defaultOpen and "▼" or "▶"
    arrow.TextColor3 = COLORS.TEXT_MUTED
    arrow.TextSize = 10
    arrow.Font = Enum.Font.GothamBold
    arrow.Parent = f

    local bodyWrap = Instance.new("Frame")
    bodyWrap.Name = "CollapsibleBody"
    bodyWrap.Size = UDim2.new(1, -10, 0, 0)
    bodyWrap.AutomaticSize = Enum.AutomaticSize.Y
    bodyWrap.BackgroundTransparency = 1
    bodyWrap.BorderSizePixel = 0
    bodyWrap.Visible = defaultOpen
    bodyWrap.Parent = tab.Content

    local body = makeListContainer(bodyWrap, 1)
    body.Size = UDim2.new(1, 0, 0, 0)
    body.Position = UDim2.new(0, 0, 0, 0)

    local open = defaultOpen
    local function toggle(state)
        open = state
        bodyWrap.Visible = open
        arrow.Text = open and "▼" or "▶"
        f:SetAttribute("CollapsibleState", open and 1 or 0)
        if not isInitializing then saveConfig(nil, false) end
    end

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Parent = f
    btn.MouseButton1Click:Connect(function() toggle(not open) end)

    local eid = makeElementId(tab, title, "Collapsible")
    f:SetAttribute("ElementID", eid)
    f:SetAttribute("WidgetType", "Collapsible")
    f:SetAttribute("CollapsibleState", defaultOpen and 1 or 0)

    elementSetters[f] = function(v) toggle(v and true or false) end

    if restorationQueue[eid] and restorationQueue[eid].Type == "Collapsible" then
        toggle(restorationQueue[eid].Value and true or false)
        restorationQueue[eid] = nil
    end

    table.insert(tab.Elements, f)
    table.insert(tab.Elements, bodyWrap)

    local pseudoTab = makePseudoTab(tab, title, body)
    pseudoTab.Toggle = toggle
    pseudoTab.IsOpen = function() return open end
    pseudoTab.Header = f
    pseudoTab.BodyWrap = bodyWrap
    return pseudoTab
end

function GuiLibrary:CreateTabSelector(tab, tabNames, onChange)
    if not tab or not tab.Content then return nil end
    tabNames = tabNames or {}
    if #tabNames == 0 then return nil end

    local bar = Instance.new("Frame")
    bar.Name = "TabSelectorBar"
    bar.Size = UDim2.new(1, 0, 0, 30)
    bar.BackgroundColor3 = COLORS.SECONDARY
    bar.BorderSizePixel = 0
    bar.Parent = tab.Content
    createCorner(bar, 6)
    local L = Instance.new("UIListLayout")
    L.FillDirection = Enum.FillDirection.Horizontal
    L.SortOrder = Enum.SortOrder.LayoutOrder
    L.Padding = UDim.new(0, 2)
    L.Parent = bar

    local subTabs, buttons, bodies = {}, {}, {}
    local current = tabNames[1]

    for i, name in ipairs(tabNames) do
        local btn = Instance.new("TextButton")
        btn.Name = name .. "SelBtn"
        btn.Size = UDim2.new(0, 80, 1, -4)
        btn.Position = UDim2.new(0, 0, 0, 2)
        btn.BackgroundTransparency = 1
        btn.Text = tostring(name)
        btn.TextColor3 = COLORS.TEXT_MUTED
        btn.TextSize = 12
        btn.Font = Enum.Font.Gotham
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = false
        btn.LayoutOrder = i
        btn.Parent = bar
        buttons[name] = btn

        local body = makeListContainer(tab.Content, 1)
        body.Visible = (i == 1)
        bodies[name] = body

        local pt = makePseudoTab(tab, name, body)
        pt.Body = body
        subTabs[name] = pt
    end

    local function select(name)
        if not subTabs[name] then return end
        current = name
        for n, body in pairs(bodies) do body.Visible = (n == name) end
        for n, btn in pairs(buttons) do
            btn.TextColor3 = (n == name) and COLORS.TEXT or COLORS.TEXT_MUTED
            btn.Font = (n == name) and Enum.Font.GothamBold or Enum.Font.Gotham
        end
        bar:SetAttribute("SelectedTab", tostring(name))
        if onChange then safeCall(onChange, name) end
    end

    for name, btn in pairs(buttons) do
        btn.MouseButton1Click:Connect(function() select(name) end)
    end

    local eid = makeElementId(tab, "TabSelector", "TabSelector")
    bar:SetAttribute("ElementID", eid)
    bar:SetAttribute("WidgetType", "TabSelector")
    bar:SetAttribute("SelectedTab", tostring(current))
    select(current)

    elementSetters[bar] = function(v) select(tostring(v)) end
    if restorationQueue[eid] and restorationQueue[eid].Type == "TabSelector" then
        select(tostring(restorationQueue[eid].Value or current))
        restorationQueue[eid] = nil
    end

    table.insert(tab.Elements, bar)
    table.insert(tab.Elements, bodies[tabNames[1]])

    return {
        Frame = bar, Instance = bar,
        GetTab = function(name) return subTabs[name] end,
        GetCurrent = function() return current end,
        Select = select,
    }
end

-- ── Dialogs: Confirm / Prompt / Tooltip ──────────────────────────────
function GuiLibrary:CreateConfirm(title, message, onConfirm, onCancel)
    local win = GuiLibrary.CurrentWindow
    if not win or not win.MainFrame then
        warn("[Void Dev lib] CreateConfirm: no window")
        return nil
    end

    local backdrop = Instance.new("Frame")
    backdrop.Size = UDim2.new(1, 0, 1, 0)
    backdrop.BackgroundColor3 = Color3.new(0, 0, 0)
    backdrop.BackgroundTransparency = 0.5
    backdrop.BorderSizePixel = 0
    backdrop.ZIndex = 5000
    backdrop.Parent = win.MainFrame

    local dialog = Instance.new("Frame")
    dialog.Size = UDim2.new(0, 340, 0, 170)
    dialog.Position = UDim2.new(0.5, -170, 0.5, -85)
    dialog.BackgroundColor3 = COLORS.PRIMARY
    dialog.BorderSizePixel = 0
    dialog.ZIndex = 5001
    dialog.Parent = backdrop
    createCorner(dialog, 10); createStroke(dialog, 1, COLORS.BORDER)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -20, 0, 32)
    titleLbl.Position = UDim2.new(0, 10, 0, 8)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = tostring(title or "Confirm")
    titleLbl.TextColor3 = COLORS.TEXT
    titleLbl.TextSize = 14
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.ZIndex = 5002
    titleLbl.Parent = dialog

    local msgLbl = Instance.new("TextLabel")
    msgLbl.Size = UDim2.new(1, -20, 0, 60)
    msgLbl.Position = UDim2.new(0, 10, 0, 44)
    msgLbl.BackgroundTransparency = 1
    msgLbl.Text = tostring(message or "")
    msgLbl.TextColor3 = COLORS.TEXT_MUTED
    msgLbl.TextSize = 12
    msgLbl.Font = Enum.Font.Gotham
    msgLbl.TextXAlignment = Enum.TextXAlignment.Left
    msgLbl.TextYAlignment = Enum.TextYAlignment.Top
    msgLbl.TextWrapped = true
    msgLbl.ZIndex = 5002
    msgLbl.Parent = dialog

    local function close(result)
        if backdrop.Parent then backdrop:Destroy() end
        if result and onConfirm then safeCall(onConfirm) end
        if not result and onCancel then safeCall(onCancel) end
    end

    local cancelBtn = Instance.new("TextButton")
    cancelBtn.Size = UDim2.new(0, 100, 0, 32)
    cancelBtn.Position = UDim2.new(0.5, -110, 1, -44)
    cancelBtn.BackgroundColor3 = COLORS.HOVER
    cancelBtn.Text = "Cancel"
    cancelBtn.TextColor3 = COLORS.TEXT
    cancelBtn.TextSize = 12
    cancelBtn.Font = Enum.Font.GothamBold
    cancelBtn.BorderSizePixel = 0
    cancelBtn.AutoButtonColor = false
    cancelBtn.ZIndex = 5002
    cancelBtn.Parent = dialog
    createCorner(cancelBtn, 6)
    cancelBtn.MouseButton1Click:Connect(function() close(false) end)

    local confirmBtn = Instance.new("TextButton")
    confirmBtn.Size = UDim2.new(0, 100, 0, 32)
    confirmBtn.Position = UDim2.new(0.5, 10, 1, -44)
    confirmBtn.BackgroundColor3 = COLORS.ACCENT
    confirmBtn.Text = "Confirm"
    confirmBtn.TextColor3 = Color3.new(1, 1, 1)
    confirmBtn.TextSize = 12
    confirmBtn.Font = Enum.Font.GothamBold
    confirmBtn.BorderSizePixel = 0
    confirmBtn.AutoButtonColor = false
    confirmBtn.ZIndex = 5002
    confirmBtn.Parent = dialog
    createCorner(confirmBtn, 6)
    confirmBtn.MouseButton1Click:Connect(function() close(true) end)

    return {Close = function() close(false) end, Confirm = function() close(true) end}
end

function GuiLibrary:CreatePrompt(title, fields, onSubmit, onCancel)
    local win = GuiLibrary.CurrentWindow
    if not win or not win.MainFrame then
        warn("[Void Dev lib] CreatePrompt: no window")
        return nil
    end
    fields = fields or {}

    local dialogH = 100 + #fields * 66 + 60
    local backdrop = Instance.new("Frame")
    backdrop.Size = UDim2.new(1, 0, 1, 0)
    backdrop.BackgroundColor3 = Color3.new(0, 0, 0)
    backdrop.BackgroundTransparency = 0.5
    backdrop.BorderSizePixel = 0
    backdrop.ZIndex = 5000
    backdrop.Parent = win.MainFrame

    local dialog = Instance.new("Frame")
    dialog.Size = UDim2.new(0, 380, 0, dialogH)
    dialog.Position = UDim2.new(0.5, -190, 0.5, -dialogH / 2)
    dialog.BackgroundColor3 = COLORS.PRIMARY
    dialog.BorderSizePixel = 0
    dialog.ZIndex = 5001
    dialog.Parent = backdrop
    createCorner(dialog, 10); createStroke(dialog, 1, COLORS.BORDER)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -20, 0, 32)
    titleLbl.Position = UDim2.new(0, 10, 0, 8)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = tostring(title or "Prompt")
    titleLbl.TextColor3 = COLORS.TEXT
    titleLbl.TextSize = 14
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.ZIndex = 5002
    titleLbl.Parent = dialog

    local inputs = {}
    for i, field in ipairs(fields) do
        local y = 48 + (i - 1) * 66
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -20, 0, 16)
        lbl.Position = UDim2.new(0, 10, 0, y)
        lbl.BackgroundTransparency = 1
        lbl.Text = tostring(field.label or field.key)
        lbl.TextColor3 = COLORS.TEXT_MUTED
        lbl.TextSize = 11
        lbl.Font = Enum.Font.GothamBold
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 5002
        lbl.Parent = dialog

        local box = Instance.new("TextBox")
        box.Size = UDim2.new(1, -20, 0, 32)
        box.Position = UDim2.new(0, 10, 0, y + 18)
        box.BackgroundColor3 = COLORS.HOVER
        box.Text = tostring(field.default or "")
        box.PlaceholderText = tostring(field.placeholder or "")
        box.PlaceholderColor3 = COLORS.TEXT_MUTED
        box.TextColor3 = COLORS.TEXT
        box.TextSize = 12
        box.Font = Enum.Font.Gotham
        box.TextXAlignment = Enum.TextXAlignment.Left
        box.BorderSizePixel = 0
        box.ClearTextOnFocus = false
        box.ZIndex = 5002
        box.Parent = dialog
        createCorner(box, 6); createStroke(box, 1, COLORS.BORDER)

        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 8)
        pad.PaddingRight = UDim.new(0, 8)
        pad.Parent = box
        inputs[field.key] = box
    end

    local function close(confirmed)
        local results = {}
        if confirmed then
            for k, box in pairs(inputs) do results[k] = box.Text end
        end
        if backdrop.Parent then backdrop:Destroy() end
        if confirmed and onSubmit then safeCall(onSubmit, results) end
        if not confirmed and onCancel then safeCall(onCancel) end
    end

    local btnY = dialogH - 48
    local cancelBtn = Instance.new("TextButton")
    cancelBtn.Size = UDim2.new(0, 100, 0, 32)
    cancelBtn.Position = UDim2.new(0.5, -110, 0, btnY)
    cancelBtn.BackgroundColor3 = COLORS.HOVER
    cancelBtn.Text = "Cancel"
    cancelBtn.TextColor3 = COLORS.TEXT
    cancelBtn.TextSize = 12
    cancelBtn.Font = Enum.Font.GothamBold
    cancelBtn.BorderSizePixel = 0
    cancelBtn.AutoButtonColor = false
    cancelBtn.ZIndex = 5002
    cancelBtn.Parent = dialog
    createCorner(cancelBtn, 6)
    cancelBtn.MouseButton1Click:Connect(function() close(false) end)

    local okBtn = Instance.new("TextButton")
    okBtn.Size = UDim2.new(0, 100, 0, 32)
    okBtn.Position = UDim2.new(0.5, 10, 0, btnY)
    okBtn.BackgroundColor3 = COLORS.ACCENT
    okBtn.Text = "OK"
    okBtn.TextColor3 = Color3.new(1, 1, 1)
    okBtn.TextSize = 12
    okBtn.Font = Enum.Font.GothamBold
    okBtn.BorderSizePixel = 0
    okBtn.AutoButtonColor = false
    okBtn.ZIndex = 5002
    okBtn.Parent = dialog
    createCorner(okBtn, 6)
    okBtn.MouseButton1Click:Connect(function() close(true) end)

    return {Close = function() close(false) end, Submit = function() close(true) end}
end

function GuiLibrary:AttachTooltip(target, text)
    if not target or not target.IsA or not target:IsA("GuiObject") then return nil end

    local hoverConn, leaveConn, tipRef

    local function hide()
        if tipRef and tipRef.Parent then
            local t = tipRef
            tipRef = nil
            createTween(t, {BackgroundTransparency = 1}, 0.1)
            task.delay(0.12, function() if t.Parent then t:Destroy() end end)
        end
    end

    local function show()
        hide()
        local win = GuiLibrary.CurrentWindow
        if not win or not win.MainFrame then return end

        local measured = TextService:GetTextSize(
            tostring(text or ""), 11, Enum.Font.Gotham, Vector2.new(1000, 1000)
        )
        local w = math.clamp(measured.X + 24, 60, 320)
        local h = 28

        local t = Instance.new("Frame")
        t.Name = "Tooltip"
        t.Size = UDim2.new(0, w, 0, h)
        t.BackgroundColor3 = COLORS.SECONDARY
        t.BackgroundTransparency = 1
        t.BorderSizePixel = 0
        t.ZIndex = 3000
        t.Parent = win.MainFrame
        createCorner(t, 6); createStroke(t, 1, COLORS.BORDER)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -12, 1, 0)
        lbl.Position = UDim2.new(0, 6, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = tostring(text or "")
        lbl.TextColor3 = COLORS.TEXT
        lbl.TextSize = 11
        lbl.Font = Enum.Font.Gotham
        lbl.TextTransparency = 1
        lbl.ZIndex = 3001
        lbl.Parent = t

        local abs = target.AbsolutePosition
        local sz = target.AbsoluteSize
        local mfAbs = win.MainFrame.AbsolutePosition
        local mfSz = win.MainFrame.AbsoluteSize
        local rx = math.clamp(abs.X - mfAbs.X, 4, mfSz.X - w - 4)
        local ry = abs.Y - mfAbs.Y + sz.Y + 6
        if ry + h > mfSz.Y - 4 then ry = abs.Y - mfAbs.Y - h - 6 end
        ry = math.clamp(ry, 4, mfSz.Y - h - 4)
        t.Position = UDim2.new(0, rx, 0, ry)

        createTween(t, {BackgroundTransparency = 0}, 0.15)
        createTween(lbl, {TextTransparency = 0}, 0.15)
        tipRef = t
    end

    hoverConn = target.MouseEnter:Connect(show)
    leaveConn = target.MouseLeave:Connect(hide)

    if GuiLibrary.CurrentWindow then
        trackWindowConn(GuiLibrary.CurrentWindow, hoverConn)
        trackWindowConn(GuiLibrary.CurrentWindow, leaveConn)
    else
        table.insert(libraryConnections, hoverConn)
        table.insert(libraryConnections, leaveConn)
    end

    return {
        Disconnect = function()
            hoverConn:Disconnect()
            leaveConn:Disconnect()
            hide()
        end,
        SetText = function(newText) text = newText end,
    }
end

-- ── Window enhancements ──────────────────────────────────────────────
function GuiLibrary:MakeResizable(window, minW, minH)
    window = window or GuiLibrary.CurrentWindow
    if not window or not window.MainFrame then return end
    minW = minW or 380
    minH = minH or 280

    local handle = Instance.new("Frame")
    handle.Name = "ResizeHandle"
    handle.Size = UDim2.new(0, 18, 0, 18)
    handle.Position = UDim2.new(1, -18, 1, -18)
    handle.BackgroundTransparency = 1
    handle.ZIndex = 100
    handle.Parent = window.MainFrame

    local glyph = Instance.new("TextLabel")
    glyph.Size = UDim2.new(1, 0, 1, 0)
    glyph.BackgroundTransparency = 1
    glyph.Text = "◢"
    glyph.TextColor3 = COLORS.TEXT_MUTED
    glyph.TextSize = 14
    glyph.Font = Enum.Font.GothamBold
    glyph.ZIndex = 101
    glyph.Parent = handle

    local dragging = false
    local startW, startH, startPos

    handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
           or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startW = window.MainFrame.Size.X.Offset
            startH = window.MainFrame.Size.Y.Offset
            startPos = inp.Position
        end
    end)

    local conn1 = UserInputService.InputChanged:Connect(function(inp)
        if not dragging then return end
        if inp.UserInputType == Enum.UserInputType.MouseMovement
           or inp.UserInputType == Enum.UserInputType.Touch then
            local dx = inp.Position.X - startPos.X
            local dy = inp.Position.Y - startPos.Y
            local newW = math.max(minW, startW + dx)
            local newH = math.max(minH, startH + dy)
            window.MainFrame.Size = UDim2.new(0, newW, 0, newH)
            window.CurrentSize = window.MainFrame.Size
        end
    end)
    local conn2 = UserInputService.InputEnded:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1
           or inp.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            if not isInitializing then saveConfig(window, false) end
        end
    end)
    trackWindowConn(window, conn1)
    trackWindowConn(window, conn2)
    return handle
end

function GuiLibrary:MakeMinimizable(window)
    window = window or GuiLibrary.CurrentWindow
    if not window or not window.TitleBar then return end

    local btn = Instance.new("TextButton")
    btn.Name = "MinimizeButton"
    btn.Size = UDim2.new(0, 14, 0, 14)
    btn.Position = UDim2.new(1, -44, 0.5, -7)
    btn.BackgroundColor3 = COLORS.WARNING
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = window.TitleBar
    createCorner(btn, 7)

    local minimized = false
    local savedSize = nil
    btn.MouseButton1Click:Connect(function()
        minimized = not minimized
        if minimized then
            savedSize = window.MainFrame.Size
            window.MainFrame.Size = UDim2.new(0, savedSize.X.Offset, 0, 36)
            if window.ContentFrame then window.ContentFrame.Visible = false end
        else
            if savedSize then window.MainFrame.Size = savedSize end
            if window.ContentFrame then window.ContentFrame.Visible = true end
        end
    end)
    return btn
end

function GuiLibrary:SetToggleHotkey(keyCode, callback)
    if not keyCode then return nil end
    local conn = UserInputService.InputBegan:Connect(function(inp, gp)
        if gp then return end
        if inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode == keyCode then
            local win = GuiLibrary.CurrentWindow
            if win and win.ScreenGui then
                win.ScreenGui.Enabled = not win.ScreenGui.Enabled
                if callback then safeCall(callback, win.ScreenGui.Enabled) end
            end
        end
    end)
    table.insert(libraryConnections, conn)
    return conn
end

function GuiLibrary:EnableTabDrag(window)
    window = window or GuiLibrary.CurrentWindow
    if not window or not window.TabBar then return end

    for _, tab in pairs(window.Tabs) do
        local btn = tab.Button
        if btn then
            local dragging = false
            local dragStart, startLayoutOrder

            btn.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1
                   or inp.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    dragStart = inp.Position
                    startLayoutOrder = btn.LayoutOrder
                end
            end)

            local conn = UserInputService.InputChanged:Connect(function(inp)
                if not dragging then return end
                if inp.UserInputType == Enum.UserInputType.MouseMovement
                   or inp.UserInputType == Enum.UserInputType.Touch then
                    local dx = inp.Position.X - dragStart.X
                    if math.abs(dx) < 8 then return end
                    local mouseX = inp.Position.X
                    local bestOrder = startLayoutOrder
                    for _, other in pairs(window.Tabs) do
                        if other.Button and other.Button ~= btn then
                            local abs = other.Button.AbsolutePosition
                            local sz = other.Button.AbsoluteSize
                            if mouseX > abs.X and mouseX < abs.X + sz.X then
                                bestOrder = other.Button.LayoutOrder
                                break
                            end
                        end
                    end
                    if bestOrder ~= btn.LayoutOrder then
                        btn.LayoutOrder = bestOrder
                        for _, other in pairs(window.Tabs) do
                            if other.Button and other.Button ~= btn then
                                if other.Button.LayoutOrder == bestOrder then
                                    other.Button.LayoutOrder = startLayoutOrder
                                end
                            end
                        end
                        startLayoutOrder = bestOrder
                    end
                end
            end)
            local conn2 = UserInputService.InputEnded:Connect(function(inp)
                if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1
                   or inp.UserInputType == Enum.UserInputType.Touch) then
                    dragging = false
                end
            end)
            table.insert(libraryConnections, conn)
            table.insert(libraryConnections, conn2)
        end
    end
end

-- ── Charts / CodeBlock / ColorGradient / Notification Center ─────────
function GuiLibrary:CreateChart(tab, label, getValue, opts)
    if not tab or not tab.Content then return nil end
    opts = opts or {}
    local points = math.clamp(tonumber(opts.points) or 60, 10, 200)
    local interval = math.clamp(tonumber(opts.interval) or 0.2, 0.05, 5)
    local height = math.clamp(tonumber(opts.height) or 80, 40, 300)
    local lineColor = opts.color or COLORS.ACCENT
    local fillColor = opts.fillColor or COLORS.ACCENT
    local unit = opts.unit or ""
    local showRange = opts.showRange ~= false

    local f = Instance.new("Frame")
    f.Name = label .. "Chart"
    f.Size = UDim2.new(1, 0, 0, height + 40)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.6, -10, 0, 18)
    lbl.Position = UDim2.new(0, 12, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Text = tostring(label or "Chart")
    lbl.TextColor3 = COLORS.TEXT
    lbl.TextSize = 12
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0.4, -10, 0, 18)
    valLbl.Position = UDim2.new(0.6, 0, 0, 6)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = "—"
    valLbl.TextColor3 = lineColor
    valLbl.TextSize = 12
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = f

    local canvas = Instance.new("Frame")
    canvas.Name = "ChartCanvas"
    canvas.Size = UDim2.new(1, -20, 0, height)
    canvas.Position = UDim2.new(0, 10, 0, 30)
    canvas.BackgroundColor3 = COLORS.PRIMARY
    canvas.BorderSizePixel = 0
    canvas.ClipsDescendants = true
    canvas.Parent = f
    createCorner(canvas, 6)

    local minLbl = Instance.new("TextLabel")
    minLbl.Size = UDim2.new(0, 60, 0, 12)
    minLbl.Position = UDim2.new(0, 12, 1, -16)
    minLbl.BackgroundTransparency = 1
    minLbl.Text = "min: —"
    minLbl.TextColor3 = COLORS.TEXT_MUTED
    minLbl.TextSize = 9
    minLbl.Font = Enum.Font.Gotham
    minLbl.TextXAlignment = Enum.TextXAlignment.Left
    minLbl.Visible = showRange
    minLbl.Parent = f

    local maxLbl = Instance.new("TextLabel")
    maxLbl.Size = UDim2.new(0, 60, 0, 12)
    maxLbl.Position = UDim2.new(1, -72, 1, -16)
    maxLbl.BackgroundTransparency = 1
    maxLbl.Text = "max: —"
    maxLbl.TextColor3 = COLORS.TEXT_MUTED
    maxLbl.TextSize = 9
    maxLbl.Font = Enum.Font.Gotham
    maxLbl.TextXAlignment = Enum.TextXAlignment.Right
    maxLbl.Visible = showRange
    maxLbl.Parent = f

    local history = {}
    local segments = {}
    local fillBars = {}
    for i = 1, points - 1 do
        local seg = Instance.new("Frame")
        seg.BackgroundColor3 = lineColor
        seg.BorderSizePixel = 0
        seg.Visible = false
        seg.ZIndex = 2
        seg.Parent = canvas
        segments[i] = seg

        local bar = Instance.new("Frame")
        bar.BackgroundColor3 = fillColor
        bar.BackgroundTransparency = 0.7
        bar.BorderSizePixel = 0
        bar.Visible = false
        bar.ZIndex = 1
        bar.Parent = canvas
        fillBars[i] = bar
    end

    local running = true
    local function redraw()
        local n = #history
        if n < 2 then return end
        local mn, mx = history[1], history[1]
        for i = 2, n do
            if history[i] < mn then mn = history[i] end
            if history[i] > mx then mx = history[i] end
        end
        local range = mx - mn
        if range <= 0 then range = 1 end

        local stepX = canvas.AbsoluteSize.X / (points - 1)
        if stepX <= 0 then return end

        local function yFor(v)
            local normalized = (v - mn) / range
            return canvas.AbsoluteSize.Y * (1 - normalized)
        end

        for i = 1, points - 1 do
            local seg = segments[i]
            local bar = fillBars[i]
            if i <= n - 1 then
                local x1 = (i - 1) * stepX
                local y1 = yFor(history[i])
                local y2 = yFor(history[i + 1])
                local h = math.max(2, math.abs(y2 - y1))
                local y = math.min(y1, y2)
                seg.Visible = true
                seg.Size = UDim2.new(0, stepX + 1, 0, h)
                seg.Position = UDim2.new(0, x1, 0, y)
                bar.Visible = true
                bar.Size = UDim2.new(0, stepX + 1, 0, math.max(1, canvas.AbsoluteSize.Y - y))
                bar.Position = UDim2.new(0, x1, 0, y)
            else
                seg.Visible = false
                bar.Visible = false
            end
        end

        if showRange then
            minLbl.Text = "min: " .. string.format("%.1f", mn) .. unit
            maxLbl.Text = "max: " .. string.format("%.1f", mx) .. unit
        end
    end

    local lastSize = canvas.AbsoluteSize
    local sizeConn = canvas:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if canvas.AbsoluteSize ~= lastSize then
            lastSize = canvas.AbsoluteSize
            redraw()
        end
    end)
    table.insert(libraryConnections, sizeConn)

    task.spawn(function()
        while running and f.Parent do
            local ok, v = pcall(getValue)
            if ok and type(v) == "number" then
                table.insert(history, v)
                while #history > points do table.remove(history, 1) end
                valLbl.Text = string.format("%.2f", v) .. unit
                redraw()
            end
            task.wait(interval)
        end
    end)
    f.AncestryChanged:Connect(function()
        if not f:IsDescendantOf(game) then running = false end
    end)

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f,
        Stop = function() running = false end,
        SetGetter = function(fn) getValue = fn end,
        Clear = function() history = {}; redraw() end,
    }
end

function GuiLibrary:CreateCodeBlock(tab, title, code, opts)
    if not tab or not tab.Content then return nil end
    opts = opts or {}
    local lineH = 16
    local lines = {}
    for line in (tostring(code or "") .. "\n"):gmatch("(.-)\n") do
        table.insert(lines, line)
    end
    local maxLines = opts.maxLines or 20
    local h = math.min(#lines, maxLines) * lineH + 44

    local f = Instance.new("Frame")
    f.Name = "CodeBlock"
    f.Size = UDim2.new(1, 0, 0, h)
    f.BackgroundColor3 = COLORS.PRIMARY
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 32)
    header.BackgroundColor3 = COLORS.SECONDARY
    header.BorderSizePixel = 0
    header.Parent = f
    createCorner(header, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = tostring(title or "Code")
    lbl.TextColor3 = COLORS.TEXT
    lbl.TextSize = 11
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = header

    local copyBtn = Instance.new("TextButton")
    copyBtn.Size = UDim2.new(0, 54, 0, 22)
    copyBtn.Position = UDim2.new(1, -62, 0.5, -11)
    copyBtn.BackgroundColor3 = COLORS.ACCENT
    copyBtn.Text = "Copy"
    copyBtn.TextColor3 = Color3.new(1, 1, 1)
    copyBtn.TextSize = 10
    copyBtn.Font = Enum.Font.GothamBold
    copyBtn.BorderSizePixel = 0
    copyBtn.AutoButtonColor = false
    copyBtn.Parent = header
    createCorner(copyBtn, 4)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, 0, 1, -32)
    scroll.Position = UDim2.new(0, 0, 0, 32)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = COLORS.ACCENT
    scroll.CanvasSize = UDim2.new(0, 0, 0, #lines * lineH + 8)
    scroll.Parent = f

    local linePad = Instance.new("UIPadding")
    linePad.PaddingTop = UDim.new(0, 6)
    linePad.PaddingLeft = UDim.new(0, 10)
    linePad.PaddingRight = UDim.new(0, 10)
    linePad.Parent = scroll

    for i, line in ipairs(lines) do
        if i > maxLines then break end
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, lineH)
        row.Position = UDim2.new(0, 0, 0, (i - 1) * lineH + 6)
        row.BackgroundTransparency = 1
        row.Parent = scroll

        local num = Instance.new("TextLabel")
        num.Size = UDim2.new(0, 24, 1, 0)
        num.Position = UDim2.new(0, 0, 0, 0)
        num.BackgroundTransparency = 1
        num.Text = tostring(i)
        num.TextColor3 = COLORS.TEXT_MUTED
        num.TextSize = 11
        num.Font = Enum.Font.Code
        num.TextXAlignment = Enum.TextXAlignment.Right
        num.Parent = row

        local codeLbl = Instance.new("TextLabel")
        codeLbl.Size = UDim2.new(1, -32, 1, 0)
        codeLbl.Position = UDim2.new(0, 30, 0, 0)
        codeLbl.BackgroundTransparency = 1
        codeLbl.Text = line
        codeLbl.TextColor3 = COLORS.TEXT
        codeLbl.TextSize = 11
        codeLbl.Font = Enum.Font.Code
        codeLbl.TextXAlignment = Enum.TextXAlignment.Left
        codeLbl.TextTruncate = Enum.TextTruncate.AtEnd
        codeLbl.Parent = row
    end

    copyBtn.MouseButton1Click:Connect(function()
        local ok = pcall(function()
            if setclipboard then setclipboard(tostring(code or "")) end
        end)
        copyBtn.Text = ok and "✓" or "!"
        task.delay(1.2, function()
            if copyBtn.Parent then copyBtn.Text = "Copy" end
        end)
    end)

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f,
        SetCode = function(newCode) code = newCode end,
    }
end

function GuiLibrary:CreateColorGradient(tab, label, defaultKeys, callback)
    if not tab or not tab.Content then return nil end
    defaultKeys = defaultKeys or {
        {t = 0, color = Color3.fromRGB(108, 92, 231)},
        {t = 1, color = Color3.fromRGB(232, 65, 78)},
    }

    local f = Instance.new("Frame")
    f.Name = label .. "ColorGradient"
    f.Size = UDim2.new(1, 0, 0, 120)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 18)
    lbl.Position = UDim2.new(0, 12, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Text = tostring(label or "Gradient")
    lbl.TextColor3 = COLORS.TEXT
    lbl.TextSize = 12
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local bar = Instance.new("Frame")
    bar.Name = "GradientBar"
    bar.Size = UDim2.new(1, -20, 0, 28)
    bar.Position = UDim2.new(0, 10, 0, 28)
    bar.BackgroundColor3 = COLORS.PRIMARY
    bar.BorderSizePixel = 0
    bar.ClipsDescendants = false
    bar.Parent = f
    createCorner(bar, 6); createStroke(bar, 1, COLORS.BORDER)

    local keys = {}
    for i, k in ipairs(defaultKeys) do
        keys[i] = {t = k.t or 0, color = k.color or Color3.new(1, 1, 1)}
    end
    local handles = {}

    local function buildColorSequence()
        local sorted = {}
        for _, k in ipairs(keys) do table.insert(sorted, k) end
        table.sort(sorted, function(a, b) return a.t < b.t end)
        local keypoints = {}
        for _, k in ipairs(sorted) do
            table.insert(keypoints, ColorSequenceKeypoint.new(k.t, k.color))
        end
        if #keypoints < 2 then
            table.insert(keypoints, ColorSequenceKeypoint.new(1, Color3.new(0, 0, 0)))
        end
        return ColorSequence.new(keypoints)
    end

    local function updateGradient()
        local grad = bar:FindFirstChildWhichIsA("UIGradient")
        if grad then grad:Destroy() end
        local newGrad = Instance.new("UIGradient")
        newGrad.Color = buildColorSequence()
        newGrad.Parent = bar
    end

    local function applyToAttr(fireCallback)
        updateGradient()
        local encoded = {}
        local sorted = {}
        for _, k in ipairs(keys) do table.insert(sorted, k) end
        table.sort(sorted, function(a, b) return a.t < b.t end)
        for _, k in ipairs(sorted) do
            table.insert(encoded, {t = k.t, R = k.color.R, G = k.color.G, B = k.color.B})
        end
        f:SetAttribute("ColorGradientValue", HttpService:JSONEncode(encoded))
        if fireCallback then safeCall(callback, buildColorSequence(), sorted) end
        if not isInitializing then saveConfig(nil, false) end
    end

    local function refreshHandles()
        for _, h in ipairs(handles) do
            if h and h.Parent then h:Destroy() end
        end
        handles = {}
        for i, k in ipairs(keys) do
            local dot = Instance.new("TextButton")
            dot.Size = UDim2.new(0, 16, 0, 16)
            dot.Position = UDim2.new(k.t, -8, 0.5, -8)
            dot.BackgroundColor3 = k.color
            dot.BorderSizePixel = 0
            dot.Text = ""
            dot.AutoButtonColor = false
            dot.ZIndex = 10
            dot.Parent = bar
            createCorner(dot, 8); createStroke(dot, 1.5, Color3.new(1, 1, 1))

            local dragging = false
            dot.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1
                   or inp.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                end
            end)
            local conn = UserInputService.InputChanged:Connect(function(inp)
                if not dragging then return end
                if inp.UserInputType == Enum.UserInputType.MouseMovement
                   or inp.UserInputType == Enum.UserInputType.Touch then
                    local pct = math.clamp(
                        (inp.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1),
                        0, 1)
                    k.t = pct
                    dot.Position = UDim2.new(k.t, -8, 0.5, -8)
                    updateGradient()
                end
            end)
            local conn2 = UserInputService.InputEnded:Connect(function(inp)
                if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1
                   or inp.UserInputType == Enum.UserInputType.Touch) then
                    dragging = false
                    applyToAttr(true)
                end
            end)
            table.insert(libraryConnections, conn)
            table.insert(libraryConnections, conn2)
            table.insert(handles, dot)
        end
    end

    bar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            local pct = math.clamp(
                (inp.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1),
                0, 1)
            for _, k in ipairs(keys) do
                if math.abs(k.t - pct) < 0.05 then return end
            end
            table.insert(keys, {t = pct, color = Color3.new(1, 1, 1)})
            refreshHandles()
            applyToAttr(true)
        end
    end)

    local eid = makeElementId(tab, label, "ColorGradient")
    f:SetAttribute("ElementID", eid)
    f:SetAttribute("WidgetType", "ColorGradient")

    updateGradient()
    refreshHandles()
    applyToAttr(false)

    elementSetters[f] = function(v)
        if type(v) == "table" then
            keys = {}
            for i, k in ipairs(v) do
                keys[i] = {t = k.t or k[1], color = k.color or k[2] or Color3.new(1, 1, 1)}
            end
            refreshHandles()
            applyToAttr(true)
        end
    end

    if restorationQueue[eid] and restorationQueue[eid].Type == "ColorGradient" then
        local ok, decoded = pcall(function() return HttpService:JSONDecode(restorationQueue[eid].Value) end)
        if ok and type(decoded) == "table" then
            keys = {}
            for _, k in ipairs(decoded) do
                keys[#keys + 1] = {t = k.t, color = Color3.new(k.R or 1, k.G or 1, k.B or 1)}
            end
            refreshHandles()
            applyToAttr(true)
        end
        restorationQueue[eid] = nil
    end

    table.insert(tab.Elements, f)
    return {
        Frame = f, Instance = f,
        GetValue = function() return buildColorSequence(), keys end,
        SetValue = function(newKeys) elementSetters[f](newKeys) end,
        AddKey = function(t, color)
            table.insert(keys, {t = t or 0.5, color = color or Color3.new(1, 1, 1)})
            refreshHandles()
            applyToAttr(true)
        end,
        RemoveKey = function(index)
            if keys[index] then
                table.remove(keys, index)
                refreshHandles()
                applyToAttr(true)
            end
        end,
    }
end

function GuiLibrary:CreateNotificationCenter(tab)
    if not tab or not tab.Content then return nil end

    local f = Instance.new("Frame")
    f.Name = "NotificationCenter"
    f.Size = UDim2.new(1, 0, 0, 260)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 22)
    lbl.Position = UDim2.new(0, 12, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Text = "Notificações"
    lbl.TextColor3 = COLORS.TEXT
    lbl.TextSize = 12
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local clearBtn = Instance.new("TextButton")
    clearBtn.Size = UDim2.new(0, 60, 0, 20)
    clearBtn.Position = UDim2.new(1, -70, 0, 7)
    clearBtn.BackgroundColor3 = COLORS.DANGER
    clearBtn.Text = "Limpar"
    clearBtn.TextColor3 = Color3.new(1, 1, 1)
    clearBtn.TextSize = 10
    clearBtn.Font = Enum.Font.GothamBold
    clearBtn.BorderSizePixel = 0
    clearBtn.AutoButtonColor = false
    clearBtn.Parent = f
    createCorner(clearBtn, 4)

    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.new(1, -16, 1, -36)
    list.Position = UDim2.new(0, 8, 0, 32)
    list.BackgroundColor3 = COLORS.PRIMARY
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 3
    list.ScrollBarImageColor3 = COLORS.ACCENT
    list.CanvasSize = UDim2.new(0, 0, 0, 0)
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.Parent = f
    createCorner(list, 6)

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 4)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = list

    local function refresh()
        for _, c in ipairs(list:GetChildren()) do
            if c:IsA("Frame") then c:Destroy() end
        end
        if #GuiLibrary._notifHistory == 0 then
            local empty = Instance.new("TextLabel")
            empty.Size = UDim2.new(1, 0, 0, 40)
            empty.BackgroundTransparency = 1
            empty.Text = "Nenhuma notificação"
            empty.TextColor3 = COLORS.TEXT_MUTED
            empty.TextSize = 11
            empty.Font = Enum.Font.Gotham
            empty.Parent = list
            return
        end
        for i, n in ipairs(GuiLibrary._notifHistory) do
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -8, 0, 44)
            row.BackgroundColor3 = COLORS.HOVER
            row.BorderSizePixel = 0
            row.LayoutOrder = i
            row.Parent = list
            createCorner(row, 4)

            local color = COLORS.ACCENT
            if n.kind == "success" then color = COLORS.SUCCESS
            elseif n.kind == "warn" or n.kind == "warning" then color = COLORS.WARNING
            elseif n.kind == "error" or n.kind == "danger" then color = COLORS.DANGER end

            local bar = Instance.new("Frame")
            bar.Size = UDim2.new(0, 3, 1, -8)
            bar.Position = UDim2.new(0, 4, 0, 4)
            bar.BackgroundColor3 = color
            bar.BorderSizePixel = 0
            bar.Parent = row
            createCorner(bar, 2)

            local t = Instance.new("TextLabel")
            t.Size = UDim2.new(1, -50, 0, 16)
            t.Position = UDim2.new(0, 12, 0, 4)
            t.BackgroundTransparency = 1
            t.Text = tostring(n.title or "")
            t.TextColor3 = COLORS.TEXT
            t.TextSize = 11
            t.Font = Enum.Font.GothamBold
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.Parent = row

            local m = Instance.new("TextLabel")
            m.Size = UDim2.new(1, -50, 0, 16)
            m.Position = UDim2.new(0, 12, 0, 22)
            m.BackgroundTransparency = 1
            m.Text = tostring(n.message or "")
            m.TextColor3 = COLORS.TEXT_MUTED
            m.TextSize = 10
            m.Font = Enum.Font.Gotham
            m.TextXAlignment = Enum.TextXAlignment.Left
            m.TextTruncate = Enum.TextTruncate.AtEnd
            m.Parent = row

            local timeLbl = Instance.new("TextLabel")
            timeLbl.Size = UDim2.new(0, 36, 0, 14)
            timeLbl.Position = UDim2.new(1, -40, 0, 4)
            timeLbl.BackgroundTransparency = 1
            local dt = os.date("*t", n.time or os.time())
            timeLbl.Text = string.format("%02d:%02d", dt.hour, dt.min)
            timeLbl.TextColor3 = COLORS.TEXT_MUTED
            timeLbl.TextSize = 9
            timeLbl.Font = Enum.Font.Code
            timeLbl.Parent = row
        end
    end

    clearBtn.MouseButton1Click:Connect(function()
        GuiLibrary._notifHistory = {}
        refresh()
    end)

    refresh()
    local running = true
    task.spawn(function()
        while running and f.Parent do
            refresh()
            task.wait(1)
        end
    end)
    f.AncestryChanged:Connect(function()
        if not f:IsDescendantOf(game) then running = false end
    end)

    table.insert(tab.Elements, f)
    return {Frame = f, Instance = f, Refresh = refresh}
end

-- ── Animations / Debounce / Mobile helpers ───────────────────────────
function GuiLibrary:Fade(object, targetTransparency, duration)
    if not object then return end
    duration = duration or 0.3
    local props = {}
    if object:IsA("GuiObject") then
        props.BackgroundTransparency = targetTransparency
        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            props.TextTransparency = targetTransparency
        elseif object:IsA("ImageLabel") or object:IsA("ImageButton") then
            props.ImageTransparency = targetTransparency
        end
    end
    return createTween(object, props, duration)
end

function GuiLibrary:Slide(object, targetPos, duration)
    if not object or not targetPos then return end
    return createTween(object, {Position = targetPos}, duration or 0.35)
end

function GuiLibrary:Pulse(object, intensity, speed)
    if not object then return nil end
    intensity = intensity or 1.08
    speed = speed or 0.6
    local origSize = object.Size
    local running = true
    local function beat()
        if not running or not object.Parent then return end
        local big = UDim2.new(origSize.X.Scale * intensity, origSize.X.Offset * intensity,
                              origSize.Y.Scale * intensity, origSize.Y.Offset * intensity)
        createTween(object, {Size = big}, speed * 0.4)
        task.wait(speed * 0.4)
        createTween(object, {Size = origSize}, speed * 0.6)
        task.wait(speed * 0.6)
        beat()
    end
    task.spawn(beat)
    return {
        Stop = function()
            running = false
            if object and object.Parent then createTween(object, {Size = origSize}) end
        end,
    }
end

function GuiLibrary:Shake(object, intensity, duration)
    if not object then return end
    intensity = intensity or 6
    duration = duration or 0.4
    local origPos = object.Position
    local startTime = tick()
    local conn
    conn = RunService.RenderStepped:Connect(function()
        local elapsed = tick() - startTime
        if elapsed >= duration then
            object.Position = origPos
            conn:Disconnect()
            return
        end
        local decay = 1 - (elapsed / duration)
        local dx = math.random(-intensity, intensity) * decay
        local dy = math.random(-intensity, intensity) * decay
        object.Position = UDim2.new(origPos.X.Scale, origPos.X.Offset + dx,
                                    origPos.Y.Scale, origPos.Y.Offset + dy)
    end)
    table.insert(libraryConnections, conn)
end

function GuiLibrary:Debounce(fn, waitTime)
    waitTime = waitTime or 0.3
    local lastCall = 0
    local scheduled = false
    return function(...)
        local args = {...}
        lastCall = tick()
        if scheduled then return end
        scheduled = true
        task.delay(waitTime, function()
            scheduled = false
            if tick() - lastCall >= waitTime - 0.01 then
                safeCall(fn, table.unpack(args))
            end
        end)
    end
end

function GuiLibrary:Throttle(fn, interval)
    interval = interval or 0.5
    local lastRun = 0
    return function(...)
        local now = tick()
        if now - lastRun >= interval then
            lastRun = now
            safeCall(fn, ...)
        end
    end
end

function GuiLibrary:Once(fn)
    local called = false
    return function(...)
        if called then return end
        called = true
        safeCall(fn, ...)
    end
end

function GuiLibrary:MakeDraggable(target, handle)
    handle = handle or target
    local dragging, dragStart, startPos

    handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
           or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = inp.Position
            startPos = target.Position
        end
    end)
    local conn = UserInputService.InputChanged:Connect(function(inp)
        if not dragging then return end
        if inp.UserInputType == Enum.UserInputType.MouseMovement
           or inp.UserInputType == Enum.UserInputType.Touch then
            local delta = inp.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                        startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    local conn2 = UserInputService.InputEnded:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1
           or inp.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
        end
    end)
    table.insert(libraryConnections, conn)
    table.insert(libraryConnections, conn2)
    return {DragStart = function() dragging = true end}
end

function GuiLibrary:ApplySafeArea(frame, margin)
    if not frame then return end
    margin = margin or 12
    local topLeft = GuiService:GetGuiInset()
    frame.Position = UDim2.new(0.5, -frame.Size.X.Offset / 2,
                               0.5, -frame.Size.Y.Offset / 2 + topLeft.Y / 2)
end

function GuiLibrary:ClampToScreen(frame)
    if not frame then return end
    local viewport = workspace.CurrentCamera.ViewportSize
    local abs = frame.AbsolutePosition
    local sz = frame.AbsoluteSize
    local newX = math.clamp(abs.X, 0, viewport.X - sz.X)
    local newY = math.clamp(abs.Y, 0, viewport.Y - sz.Y)
    frame.Position = UDim2.new(0, newX, 0, newY)
end

-- ── Inspector / LogViewer / StatusBar ────────────────────────────────
function GuiLibrary:CreateInspector(tab)
    if not tab or not tab.Content then return nil end

    local f = Instance.new("Frame")
    f.Name = "Inspector"
    f.Size = UDim2.new(1, 0, 0, 300)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 20)
    lbl.Position = UDim2.new(0, 12, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Text = "Inspector (debug)"
    lbl.TextColor3 = COLORS.TEXT
    lbl.TextSize = 12
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local refreshBtn = Instance.new("TextButton")
    refreshBtn.Size = UDim2.new(0, 60, 0, 20)
    refreshBtn.Position = UDim2.new(1, -70, 0, 7)
    refreshBtn.BackgroundColor3 = COLORS.ACCENT
    refreshBtn.Text = "Refresh"
    refreshBtn.TextColor3 = Color3.new(1, 1, 1)
    refreshBtn.TextSize = 10
    refreshBtn.Font = Enum.Font.GothamBold
    refreshBtn.BorderSizePixel = 0
    refreshBtn.AutoButtonColor = false
    refreshBtn.Parent = f
    createCorner(refreshBtn, 4)

    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.new(1, -16, 1, -34)
    list.Position = UDim2.new(0, 8, 0, 30)
    list.BackgroundColor3 = COLORS.PRIMARY
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 3
    list.ScrollBarImageColor3 = COLORS.ACCENT
    list.CanvasSize = UDim2.new(0, 0, 0, 0)
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.Parent = f
    createCorner(list, 6)

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 3)
    layout.Parent = list

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 4)
    pad.PaddingLeft = UDim.new(0, 6)
    pad.PaddingRight = UDim.new(0, 6)
    pad.Parent = list

    local function refresh()
        for _, c in ipairs(list:GetChildren()) do
            if c:IsA("TextLabel") then c:Destroy() end
        end
        local win = GuiLibrary.CurrentWindow
        if not win then return end
        local count = 0
        for tabName, tb in pairs(win.Tabs) do
            for _, el in ipairs(tb.Elements or {}) do
                if el and el:IsA("GuiObject") then
                    count = count + 1
                    local wt = el:GetAttribute("WidgetType") or "?"
                    local eid = el:GetAttribute("ElementID") or "?"
                    local line = Instance.new("TextLabel")
                    line.Size = UDim2.new(1, -8, 0, 18)
                    line.BackgroundTransparency = 1
                    line.Text = string.format("[%s] %s :: %s", wt, tabName, eid)
                    line.TextColor3 = COLORS.TEXT_MUTED
                    line.TextSize = 10
                    line.Font = Enum.Font.Code
                    line.TextXAlignment = Enum.TextXAlignment.Left
                    line.Parent = list
                end
            end
        end
        local summary = Instance.new("TextLabel")
        summary.Size = UDim2.new(1, -8, 0, 22)
        summary.BackgroundTransparency = 1
        summary.Text = "Total: " .. count .. " widgets"
        summary.TextColor3 = COLORS.ACCENT
        summary.TextSize = 11
        summary.Font = Enum.Font.GothamBold
        summary.TextXAlignment = Enum.TextXAlignment.Left
        summary.Parent = list
    end

    refreshBtn.MouseButton1Click:Connect(refresh)
    refresh()

    table.insert(tab.Elements, f)
    return {Frame = f, Instance = f, Refresh = refresh}
end

function GuiLibrary:CreateLogViewer(tab)
    if not tab or not tab.Content then return nil end

    local f = Instance.new("Frame")
    f.Name = "LogViewer"
    f.Size = UDim2.new(1, 0, 0, 260)
    f.BackgroundColor3 = COLORS.HOVER
    f.BorderSizePixel = 0
    f.Parent = tab.Content
    createCorner(f, 8); createStroke(f, 1, COLORS.BORDER)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 20)
    lbl.Position = UDim2.new(0, 12, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Text = "Logs"
    lbl.TextColor3 = COLORS.TEXT
    lbl.TextSize = 12
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local clearBtn = Instance.new("TextButton")
    clearBtn.Size = UDim2.new(0, 60, 0, 20)
    clearBtn.Position = UDim2.new(1, -70, 0, 7)
    clearBtn.BackgroundColor3 = COLORS.DANGER
    clearBtn.Text = "Limpar"
    clearBtn.TextColor3 = Color3.new(1, 1, 1)
    clearBtn.TextSize = 10
    clearBtn.Font = Enum.Font.GothamBold
    clearBtn.BorderSizePixel = 0
    clearBtn.AutoButtonColor = false
    clearBtn.Parent = f
    createCorner(clearBtn, 4)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -16, 1, -34)
    scroll.Position = UDim2.new(0, 8, 0, 30)
    scroll.BackgroundColor3 = COLORS.PRIMARY
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = COLORS.ACCENT
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Parent = f
    createCorner(scroll, 6)

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 2)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = scroll

    local function refresh()
        for _, c in ipairs(scroll:GetChildren()) do
            if c:IsA("TextLabel") then c:Destroy() end
        end
        local logs = GuiLibrary:GetLog()
        for i = #logs, 1, -1 do
            local entry = logs[i]
            local line = Instance.new("TextLabel")
            line.Size = UDim2.new(1, -8, 0, 14)
            line.BackgroundTransparency = 1
            line.LayoutOrder = #logs - i
            local dt = os.date("*t", entry.time)
            line.Text = string.format("[%02d:%02d:%02d] [%s] %s",
                dt.hour, dt.min, dt.sec, entry.level:upper(), entry.message)
            local color = COLORS.TEXT_MUTED
            if entry.level == "warn" then color = COLORS.WARNING
            elseif entry.level == "error" then color = COLORS.DANGER
            elseif entry.level == "success" then color = COLORS.SUCCESS end
            line.TextColor3 = color
            line.TextSize = 10
            line.Font = Enum.Font.Code
            line.TextXAlignment = Enum.TextXAlignment.Left
            line.TextTruncate = Enum.TextTruncate.AtEnd
            line.Parent = scroll
        end
    end

    clearBtn.MouseButton1Click:Connect(function()
        GuiLibrary:ClearLog()
        refresh()
    end)

    local conn = GuiLibrary:On("log", refresh)
    local running = true
    task.spawn(function()
        while running and f.Parent do
            task.wait(1)
        end
        if conn then conn.Disconnect() end
    end)
    f.AncestryChanged:Connect(function()
        if not f:IsDescendantOf(game) then running = false end
    end)

    refresh()
    table.insert(tab.Elements, f)
    return {Frame = f, Instance = f, Refresh = refresh}
end

function GuiLibrary:CreateStatusBar(window)
    window = window or GuiLibrary.CurrentWindow
    if not window or not window.MainFrame then return nil end

    local bar = Instance.new("Frame")
    bar.Name = "StatusBar"
    bar.Size = UDim2.new(1, 0, 0, 20)
    bar.Position = UDim2.new(0, 0, 1, -20)
    bar.BackgroundColor3 = COLORS.SECONDARY
    bar.BorderSizePixel = 0
    bar.ZIndex = 500
    bar.Parent = window.MainFrame
    createCorner(bar, 0)

    local sep = Instance.new("Frame")
    sep.Size = UDim2.new(1, 0, 0, 1)
    sep.BackgroundColor3 = COLORS.BORDER
    sep.BorderSizePixel = 0
    sep.Parent = bar

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(0.6, -10, 1, 0)
    status.Position = UDim2.new(0, 12, 0, 0)
    status.BackgroundTransparency = 1
    status.Text = "Ready"
    status.TextColor3 = COLORS.TEXT_MUTED
    status.TextSize = 10
    status.Font = Enum.Font.Gotham
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.ZIndex = 501
    status.Parent = bar

    local version = Instance.new("TextLabel")
    version.Size = UDim2.new(0.4, -10, 1, 0)
    version.Position = UDim2.new(0.6, 0, 0, 0)
    version.BackgroundTransparency = 1
    version.Text = "v" .. tostring(GuiLibrary.Version)
    version.TextColor3 = COLORS.TEXT_MUTED
    version.TextSize = 10
    version.Font = Enum.Font.Gotham
    version.TextXAlignment = Enum.TextXAlignment.Right
    version.ZIndex = 501
    version.Parent = bar

    return {
        Frame = bar, Instance = bar,
        SetStatus = function(text, color)
            status.Text = tostring(text or "Ready")
            if color then status.TextColor3 = color end
        end,
    }
end

-- ── Export / Import ──────────────────────────────────────────────────
function GuiLibrary:ExportConfig(window)
    window = window or GuiLibrary.CurrentWindow
    if not window then return nil end
    saveConfig(window, true)
    local path = getAutoSavePath()
    local raw = nil
    pcall(function() if isfile(path) then raw = readfile(path) end end)
    return raw
end

function GuiLibrary:ImportConfig(window, jsonString)
    window = window or GuiLibrary.CurrentWindow
    if not window then return false end
    if type(jsonString) ~= "string" or #jsonString == 0 then return false end
    if not decodeConfig(jsonString) then
        warn("[Void Dev lib] ImportConfig: invalid JSON")
        return false
    end
    ensureProfileFolders()
    local ok = writeConfigVerified(getAutoSavePath(), jsonString)
    if not ok then return false end
    loadConfig(window)
    return true
end

function GuiLibrary:CopyConfigToClipboard(window)
    local data = self:ExportConfig(window)
    if not data then return false end
    local ok = pcall(function()
        if setclipboard then setclipboard(data) end
    end)
    return ok
end

-- ── Destroy ──────────────────────────────────────────────────────────
function GuiLibrary:Destroy()
    disconnectConnections(libraryConnections)
    for win, conns in pairs(windowConnections) do
        disconnectConnections(conns)
    end
    for screen in pairs(rootGuis) do
        if screen and screen.Parent then pcall(function() screen:Destroy() end) end
    end
    GuiLibrary:Emit("window:destroyed", self.CurrentWindow)
    self.CurrentWindow = nil
    elementSetters = setmetatable({}, {__mode = "k"})
    elementCallbacks = setmetatable({}, {__mode = "k"})
    dropdownLists = setmetatable({}, {__mode = "k"})
    dropdownClosers = setmetatable({}, {__mode = "k"})
    restorationQueue = {}
    elementIdCounts = setmetatable({}, {__mode = "k"})
    table.clear(activeInputConnections)
    table.clear(libraryConnections)
    table.clear(rootGuis)
end

-- ── Test helper ──────────────────────────────────────────────────────
function GuiLibrary:TestFileSaving()
    print("[Void Dev lib] ===== FILE I/O TEST =====")
    local f = "GuiLibrary_AutoSaves/test_" .. tostring(game.PlaceId) .. ".json"
    local ok1 = pcall(function() if not isfolder("GuiLibrary_AutoSaves") then makefolder("GuiLibrary_AutoSaves") end end)
    if not ok1 then print("✗ Folder failed"); return false end
    local ok2 = pcall(function() writefile(f, HttpService:JSONEncode({test = true})) end)
    if not ok2 then print("✗ Write failed"); return false end
    local ok3, data = pcall(function() return HttpService:JSONDecode(readfile(f)) end)
    if not ok3 or not data then print("✗ Read failed"); return false end
    pcall(function() delfile(f) end)
    print("[Void Dev lib] ===== ALL PASSED =====")
    return true
end

return GuiLibrary