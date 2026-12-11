-- ReagentCheck: settings window and draggable minimap button.
local _, ns = ...
local RC = ns.RC

local ICON = "Interface\\Icons\\INV_Misc_Bag_10"
local MAX_ROWS = 8

------------------------------------------------------------------------
-- Settings window
------------------------------------------------------------------------
local win = CreateFrame("Frame", "ReagentCheckOptions", UIParent, "BasicFrameTemplateWithInset")
win:SetSize(380, 324)
win:SetPoint("CENTER")
win:SetFrameStrata("DIALOG")
win:SetMovable(true)
win:EnableMouse(true)
win:RegisterForDrag("LeftButton")
win:SetClampedToScreen(true)
win:SetScript("OnDragStart", win.StartMoving)
win:SetScript("OnDragStop", win.StopMovingOrSizing)
win:Hide()
tinsert(UISpecialFrames, "ReagentCheckOptions")

-- Everything goes on a holder above the template's Inset so it is drawn and clickable.
local body = CreateFrame("Frame", nil, win)
body:SetAllPoints()
body:SetFrameLevel(win:GetFrameLevel() + 10)

local title = body:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
title:SetPoint("TOP", win, "TOP", 0, -5)
title:SetText("ReagentCheck " .. RC.VERSION)

local function NewCheck(parent, x, y)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetSize(26, 26)
    cb:SetPoint("TOPLEFT", x, y)
    local text = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("LEFT", cb, "RIGHT", 4, 1)
    text:SetJustifyH("LEFT")
    cb.label = text
    return cb
end

local checks = {}
local function AddCheck(key, label, y, onChange)
    local cb = NewCheck(body, 16, y)
    cb.label:SetText(label)
    cb:SetScript("OnClick", function(self)
        local on = self:GetChecked() and true or false
        if key then RC.settings[key] = on end
        if onChange then onChange(on) end
    end)
    checks[#checks + 1] = { cb = cb, key = key }
    return cb
end

AddCheck("tooltip", "Mark reagents on item tooltips", -32)
AddCheck("showUnlearned", "Also list recipes you haven't learned (red X)", -56)
AddCheck("showAlts", "Also list recipes your other characters know", -80, function()
    RC.RebuildIndex()
end)
AddCheck("showSkillUp", "Color recipes by difficulty and mark skill-ups", -104, function()
    RC.RebuildIndex()
end)
local miniCheck = AddCheck(nil, "Show minimap button", -128, function(on)
    RC.settings.minimapHidden = not on
    RC.ApplyMinimap()
end)

-- Number of recipe names listed before "and N more".
local maxLabel = body:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
maxLabel:SetPoint("TOPLEFT", 22, -162)
local function StepButton(text, x, delta)
    local b = CreateFrame("Button", nil, body, "UIPanelButtonTemplate")
    b:SetSize(24, 22)
    b:SetPoint("TOPLEFT", x, -157)
    b:SetText(text)
    b:SetScript("OnClick", function()
        local n = (tonumber(RC.settings.maxNames) or 4) + delta
        RC.settings.maxNames = math.max(1, math.min(20, n))
        RC.RefreshOptions()
    end)
end
StepButton("-", 290, -1)
StepButton("+", 318, 1)

-- One row per recorded profession: show on tooltips, counts, Forget.
local header = body:CreateFontString(nil, "OVERLAY", "GameFontNormal")
header:SetPoint("TOPLEFT", 22, -194)
header:SetText("Professions recorded for this character")

local rows = {}
for i = 1, MAX_ROWS do
    local y = -210 - (i - 1) * 26
    local cb = NewCheck(body, 16, y)
    cb.label:SetWidth(240)
    local forget = CreateFrame("Button", nil, body, "UIPanelButtonTemplate")
    forget:SetSize(64, 22)
    forget:SetPoint("TOPRIGHT", win, "TOPRIGHT", -16, y - 2)
    forget:SetText("Forget")
    cb:SetScript("OnClick", function(self)
        if self.prof then
            RC.settings.hiddenProfs[self.prof] = (not self:GetChecked()) or nil
            RC.RebuildIndex()
        end
    end)
    forget:SetScript("OnClick", function()
        if cb.prof then RC.ForgetProfession(cb.prof) end
    end)
    forget:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine("Forget this profession", 1, 1, 1)
        GameTooltip:AddLine("Use it after you drop a profession. Opening its window reads it again.", nil, nil, nil, true)
        GameTooltip:Show()
    end)
    forget:SetScript("OnLeave", GameTooltip_Hide)
    rows[i] = { cb = cb, forget = forget }
end

local help = body:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
help:SetJustifyH("LEFT")
help:SetPoint("RIGHT", win, "RIGHT", -16, 0)

function RC.RefreshOptions()
    if not RC.settings or not win:IsShown() then return end
    for _, c in ipairs(checks) do
        if c.key then c.cb:SetChecked(RC.settings[c.key] and true or false) end
    end
    miniCheck:SetChecked(not RC.settings.minimapHidden)
    maxLabel:SetText(("Recipe names shown per profession: %d"):format(tonumber(RC.settings.maxNames) or 4))

    local profs = RC.MyProfessions()
    for i, row in ipairs(rows) do
        local p = profs[i]
        row.cb.prof = p and p.name
        row.cb:SetShown(p ~= nil)
        row.cb.label:SetShown(p ~= nil)
        row.forget:SetShown(p ~= nil)
        if p then
            row.cb:SetChecked(not RC.settings.hiddenProfs[p.name])
            row.cb.label:SetText(("%s  |cffffffff%d of %d known|r"):format(p.name, p.known, p.total))
        end
    end
    local n = math.min(#profs, MAX_ROWS)
    local bottom = -210 - n * 26 - 8
    help:ClearAllPoints()
    help:SetPoint("TOPLEFT", 22, bottom)
    help:SetPoint("RIGHT", win, "RIGHT", -16, 0)
    if #profs == 0 then
        help:SetText("|cffff6060Nothing recorded yet.|r Open each of your profession windows once (Cooking, First Aid, Tailoring...). It updates by itself whenever you open one or learn a recipe.")
    else
        help:SetText(("%d items marked. Open a profession window to add it here; uncheck one to leave it off tooltips."):format(RC.ItemCount()))
    end
    win:SetHeight(-bottom + 48)
end
win:SetScript("OnShow", RC.RefreshOptions)

function RC.ToggleOptions()
    win:SetShown(not win:IsShown())
end

------------------------------------------------------------------------
-- Minimap button: click opens settings, drag moves it around the minimap.
------------------------------------------------------------------------
local mini = CreateFrame("Button", "ReagentCheckMinimapButton", Minimap)
mini:SetSize(31, 31)
mini:SetFrameStrata("MEDIUM")
mini:SetFrameLevel(8)
mini:RegisterForClicks("LeftButtonUp", "RightButtonUp")
mini:RegisterForDrag("LeftButton")
mini:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
mini:Hide()

local bg = mini:CreateTexture(nil, "BACKGROUND")
bg:SetSize(20, 20)
bg:SetPoint("TOPLEFT", 7, -5)
bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")

local icon = mini:CreateTexture(nil, "ARTWORK")
icon:SetSize(18, 18)
icon:SetPoint("TOPLEFT", 7, -6)
icon:SetTexture(ICON)
icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

local border = mini:CreateTexture(nil, "OVERLAY")
border:SetSize(53, 53)
border:SetPoint("TOPLEFT")
border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

local function Place()
    local angle = math.rad(RC.settings.minimapAngle or 220)
    local r = (Minimap:GetWidth() / 2) + 10
    mini:ClearAllPoints()
    mini:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * r, math.sin(angle) * r)
end

function RC.ApplyMinimap()
    if not RC.settings then return end
    Place()
    mini:SetShown(not RC.settings.minimapHidden)
    RC.RefreshOptions()
end

local function FollowCursor()
    local mx, my = Minimap:GetCenter()
    local px, py = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    RC.settings.minimapAngle = math.deg(math.atan2(py / scale - my, px / scale - mx)) % 360
    Place()
end

local dragged = false
mini:SetScript("OnMouseDown", function() dragged = false end)
mini:SetScript("OnDragStart", function(self)
    dragged = true
    GameTooltip:Hide()
    self:SetScript("OnUpdate", FollowCursor)
end)
mini:SetScript("OnDragStop", function(self)
    self:SetScript("OnUpdate", nil)
end)
mini:SetScript("OnClick", function()
    if dragged then
        dragged = false
    else
        RC.ToggleOptions()
    end
end)
mini:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("ReagentCheck", 1, 0.7, 0.28)
    local profs = RC.MyProfessions()
    if #profs == 0 then
        GameTooltip:AddLine("Open your profession windows to read your recipes.", 1, 0.4, 0.4, true)
    else
        for _, p in ipairs(profs) do
            GameTooltip:AddDoubleLine(p.name, ("%d of %d known"):format(p.known, p.total), 1, 1, 1, 0.8, 0.8, 0.8)
        end
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("Click: settings", 0.5, 0.8, 1)
    GameTooltip:AddLine("Drag: move this button", 0.5, 0.8, 1)
    GameTooltip:Show()
end)
mini:SetScript("OnLeave", GameTooltip_Hide)

------------------------------------------------------------------------
-- Also list the window in the game's AddOns settings, if that API is present.
------------------------------------------------------------------------
if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
    pcall(function()
        local panel = CreateFrame("Frame")
        local t = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        t:SetPoint("TOPLEFT", 16, -16)
        t:SetText("ReagentCheck")
        local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        b:SetSize(180, 24)
        b:SetPoint("TOPLEFT", 16, -48)
        b:SetText("Open ReagentCheck settings")
        b:SetScript("OnClick", function()
            if SettingsPanel and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
            win:Show()
        end)
        local category = Settings.RegisterCanvasLayoutCategory(panel, "ReagentCheck")
        Settings.RegisterAddOnCategory(category)
    end)
end
