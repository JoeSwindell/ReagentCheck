-- ReagentCheck: records each character's profession recipes and their reagents while a
-- profession window is open, and keeps them per character so item tooltips can use them.
--
-- C_TradeSkillUI.GetAllRecipeIDs returns an empty table until a profession window has been
-- opened, so recipes are read on TRADE_SKILL_SHOW / TRADE_SKILL_LIST_UPDATE and saved.
-- It lists learned and unlearned recipes; GetRecipeInfo(...).learned tells them apart.
local ADDON, ns = ...

local RC = {}
ns.RC = RC
RC.VERSION = "0.2.0"

local BASIC_REAGENT = 1 -- Enum.CraftingReagentType.Basic

local DEFAULTS = {
    tooltip = true,         -- add lines to item tooltips
    showUnlearned = true,   -- red X line for recipes you have not learned yet
    showAlts = false,       -- also list recipes your other characters know
    maxNames = 4,           -- recipe names listed before "and N more"
    hiddenProfs = {},       -- [profession name] = true to leave it off tooltips
    minimapHidden = false,
    minimapAngle = 220,
}

function RC.Print(...)
    print("|cffffb347ReagentCheck|r:", ...)
end

function RC.IsSecret(v)
    return issecretvalue ~= nil and issecretvalue(v) or false
end

local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if ok then return a, b end
    return nil
end

function RC.PlayerKey()
    local name = UnitName("player")
    if not name or RC.IsSecret(name) then return nil end
    local realm = GetNormalizedRealmName and GetNormalizedRealmName()
    if not realm or realm == "" or RC.IsSecret(realm) then
        realm = (tostring(GetRealmName() or ""):gsub("[%s%-]", ""))
    end
    return name .. "-" .. realm
end

function RC.ShortName(key)
    return (key and key:match("^([^%-]+)")) or key or "?"
end

------------------------------------------------------------------------
-- Saved data
-- ReagentCheckDB = {
--   settings = { ...DEFAULTS },
--   chars = { ["Name-Realm"] = { profs = { ["Tailoring"] = {
--       scanned = time(),
--       recipes = { [recipeID] = { name = "Linen Bag", learned = true,
--                                  reagents = { [itemID] = count } } },
--   } } } },
-- }
------------------------------------------------------------------------
function RC.InitDB()
    ReagentCheckDB = ReagentCheckDB or {}
    local db = ReagentCheckDB
    db.settings = db.settings or {}
    db.chars = db.chars or {}
    for k, v in pairs(DEFAULTS) do
        if db.settings[k] == nil then
            db.settings[k] = type(v) == "table" and {} or v
        end
    end
    RC.db = db
    RC.settings = db.settings
end

function RC.Me()
    local key = RC.PlayerKey()
    if not key or not RC.db then return nil end
    local c = RC.db.chars[key]
    if not c then
        c = { profs = {} }
        RC.db.chars[key] = c
    end
    c.profs = c.profs or {}
    return c, key
end

------------------------------------------------------------------------
-- Ingredient index: itemID -> list of { prof, char (nil = me), known = {names}, unknown = {names} }
-- Sorted: your own professions first (by name), then other characters'.
------------------------------------------------------------------------
local index = {}

local function AddProf(prof, p, charName, withUnknown)
    if RC.settings.hiddenProfs[prof] then return end
    local entries = {}
    for _, r in pairs(p.recipes or {}) do
        if r.name and r.reagents and (r.learned or withUnknown) then
            for itemID in pairs(r.reagents) do
                local e = entries[itemID]
                if not e then
                    e = { prof = prof, char = charName, known = {}, unknown = {} }
                    entries[itemID] = e
                end
                local list = r.learned and e.known or e.unknown
                list[#list + 1] = r.name
            end
        end
    end
    for itemID, e in pairs(entries) do
        table.sort(e.known)
        table.sort(e.unknown)
        index[itemID] = index[itemID] or {}
        table.insert(index[itemID], e)
    end
end

local function ByProfName(a, b) return a[1] < b[1] end

local function SortedProfs(profs)
    local list = {}
    for name, p in pairs(profs or {}) do list[#list + 1] = { name, p } end
    table.sort(list, ByProfName)
    return list
end

function RC.RebuildIndex()
    wipe(index)
    if not RC.db then return end
    local me, myKey = RC.Me()
    if not me then return end
    for _, np in ipairs(SortedProfs(me.profs)) do
        AddProf(np[1], np[2], nil, true)
    end
    if RC.settings.showAlts then
        local keys = {}
        for key in pairs(RC.db.chars) do
            if key ~= myKey then keys[#keys + 1] = key end
        end
        table.sort(keys)
        for _, key in ipairs(keys) do
            for _, np in ipairs(SortedProfs(RC.db.chars[key].profs)) do
                AddProf(np[1], np[2], RC.ShortName(key), false)
            end
        end
    end
end

function RC.Lookup(itemID)
    return itemID and index[itemID]
end

-- Own professions with counts, for the settings window: { {name, known, total, scanned}, ... }
function RC.MyProfessions()
    local me = RC.Me()
    local out = {}
    for _, np in ipairs(SortedProfs(me and me.profs)) do
        local known, total = 0, 0
        for _, r in pairs(np[2].recipes or {}) do
            total = total + 1
            if r.learned then known = known + 1 end
        end
        out[#out + 1] = { name = np[1], known = known, total = total, scanned = np[2].scanned }
    end
    return out
end

function RC.ItemCount()
    local n = 0
    for _ in pairs(index) do n = n + 1 end
    return n
end

function RC.ForgetProfession(name)
    local me = RC.Me()
    if me and me.profs[name] then
        me.profs[name] = nil
        RC.RebuildIndex()
        RC.Print(("Forgot %s for this character. Open its window to read it again."):format(name))
    end
    if RC.RefreshOptions then RC.RefreshOptions() end
end

------------------------------------------------------------------------
-- Scanning the open profession window (any profession with recipes)
------------------------------------------------------------------------
local function OpenProfessionName()
    local T = C_TradeSkillUI
    if not (T and T.GetBaseProfessionInfo) then return nil end
    if Call(T.IsTradeSkillLinked) or Call(T.IsTradeSkillGuild) or Call(T.IsNPCCrafting) then
        return nil -- someone else's recipes
    end
    local info = Call(T.GetBaseProfessionInfo)
    if type(info) ~= "table" then return nil end
    local name = info.professionName
    if not name or name == "" then name = info.parentProfessionName end
    if not name or name == "" or RC.IsSecret(name) then return nil end
    return name
end

local function ReadReagents(recipeID)
    local schematic = Call(C_TradeSkillUI.GetRecipeSchematic, recipeID, false)
    if type(schematic) ~= "table" then return nil end
    local basic = (Enum and Enum.CraftingReagentType and Enum.CraftingReagentType.Basic) or BASIC_REAGENT
    local out, any = {}, false
    for _, slot in ipairs(schematic.reagentSlotSchematics or {}) do
        if slot.reagentType == nil or slot.reagentType == basic then
            for _, r in ipairs(slot.reagents or {}) do
                if r.itemID then
                    out[r.itemID] = slot.quantityRequired or 1
                    any = true
                end
            end
        end
    end
    return any and out or nil
end

function RC.Scan()
    if not RC.db then return end
    local T = C_TradeSkillUI
    if not (T and T.GetAllRecipeIDs and T.GetRecipeInfo and T.GetRecipeSchematic) then return end
    if T.IsTradeSkillReady and not Call(T.IsTradeSkillReady) then return end
    local prof = OpenProfessionName()
    if not prof then return end
    local me = RC.Me()
    if not me then return end

    local ids = Call(T.GetAllRecipeIDs)
    if type(ids) ~= "table" or #ids == 0 then return end

    local p = me.profs[prof] or { recipes = {} }
    p.recipes = p.recipes or {}
    local beforeKnown = 0
    for _, r in pairs(p.recipes) do if r.learned then beforeKnown = beforeKnown + 1 end end

    local withReagents = 0
    for _, recipeID in ipairs(ids) do
        local info = Call(T.GetRecipeInfo, recipeID)
        if type(info) == "table" and info.name and not info.isRecraft and not info.isDummyRecipe
            and not info.isGatheringRecipe then
            local old = p.recipes[recipeID]
            local reagents = ReadReagents(recipeID) or (old and old.reagents)
            if reagents then
                p.recipes[recipeID] = {
                    name = info.name,
                    -- Recipes are never unlearned; keep "learned" even if a later read disagrees.
                    learned = (info.learned and true) or (old and old.learned) or false,
                    reagents = reagents,
                }
                withReagents = withReagents + 1
            end
        end
    end
    if withReagents == 0 and not me.profs[prof] then return end -- nothing to mark (e.g. Fishing)
    p.scanned = time()
    me.profs[prof] = p
    RC.RebuildIndex()

    local afterKnown = 0
    for _, r in pairs(p.recipes) do if r.learned then afterKnown = afterKnown + 1 end end
    if afterKnown ~= beforeKnown then
        RC.Print(("%s: %d recipes known; their reagents are now marked on tooltips."):format(prof, afterKnown))
    end
    if RC.RefreshOptions then RC.RefreshOptions() end
end

-- TRADE_SKILL_LIST_UPDATE fires in bursts; read once, shortly after the last one.
local scanToken = 0
local function QueueScan()
    scanToken = scanToken + 1
    local token = scanToken
    C_Timer.After(0.5, function()
        if token == scanToken then RC.Scan() end
    end)
end

------------------------------------------------------------------------
-- Events
------------------------------------------------------------------------
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("TRADE_SKILL_SHOW")
f:RegisterEvent("TRADE_SKILL_LIST_UPDATE")
f:RegisterEvent("TRADE_SKILL_DATA_SOURCE_CHANGED")
f:RegisterEvent("NEW_RECIPE_LEARNED")
f:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == ADDON then RC.InitDB() end
    elseif event == "PLAYER_LOGIN" then
        RC.RebuildIndex()
        if RC.ApplyMinimap then RC.ApplyMinimap() end
    elseif event == "NEW_RECIPE_LEARNED" then
        -- payload: recipeID. Mark it learned now if we have seen it in any profession.
        local me = RC.Me()
        if me and type(arg1) == "number" then
            for _, p in pairs(me.profs) do
                local r = p.recipes and p.recipes[arg1]
                if r and not r.learned then
                    r.learned = true
                    RC.RebuildIndex()
                    RC.Print(("Learned %s."):format(r.name or "a recipe"))
                    if RC.RefreshOptions then RC.RefreshOptions() end
                end
            end
        end
        QueueScan()
    else
        QueueScan()
    end
end)

------------------------------------------------------------------------
-- Slash command (the minimap button and settings window are the main way in)
------------------------------------------------------------------------
SLASH_REAGENTCHECK1 = "/reagentcheck"
SLASH_REAGENTCHECK2 = "/rcheck"
SlashCmdList.REAGENTCHECK = function(msg)
    msg = strtrim(msg or "")
    local cmd, rest = msg:match("^(%S*)%s*(.-)$")
    cmd = (cmd or ""):lower()
    if cmd == "scan" then
        RC.Scan()
        for _, p in ipairs(RC.MyProfessions()) do
            RC.Print(("%s: %d of %d recipes known."):format(p.name, p.known, p.total))
        end
    elseif cmd == "forget" and rest ~= "" then
        RC.ForgetProfession(rest)
    else
        if RC.ToggleOptions then RC.ToggleOptions() end
    end
end
