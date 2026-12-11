-- ReagentCheck: adds lines to item tooltips (bags, bank, auction house, loot, chat links) for
-- items that are reagents in your professions' recipes, one line per profession. Lines are
-- appended after whatever the game and other addons (AHledger) have added; nothing is replaced.
local _, ns = ...
local RC = ns.RC

local CHECK = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t"
local CROSS = "|TInterface\\RaidFrame\\ReadyCheck-NotReady:14|t"

-- Profession window colours by Enum.TradeskillRelativeDifficulty (0 orange .. 3 gray).
local DIFF_COLOR = { [0] = "ffff8040", [1] = "ffffff00", [2] = "ff40c040", [3] = "ff808080" }

-- " (skill up)" in the colour of the line's best skill-up recipe. Known recipes are sorted
-- skill-ups first, hardest first, so that is the first one with up set.
local function SkillUpTag(known)
    for _, r in ipairs(known) do
        if r.up then
            return " |c" .. (DIFF_COLOR[r.diff] or DIFF_COLOR[0]) .. "(skill up)|r"
        end
    end
    return ""
end

local function NameList(list, max, colorize)
    local shown = {}
    for i = 1, math.min(#list, max) do
        local r = list[i]
        local color = colorize and (r.up == false and DIFF_COLOR[3] or DIFF_COLOR[r.diff])
        shown[i] = color and ("|c" .. color .. r.name .. "|r") or r.name
    end
    local text = table.concat(shown, ", ")
    if #list > max then text = text .. (" and %d more"):format(#list - max) end
    return text
end

local function OnItemTooltip(tooltip, data)
    if not RC.settings or not RC.settings.tooltip then return end
    if tooltip.IsForbidden and tooltip:IsForbidden() then return end
    if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip then return end
    local itemID = data and data.id
    if type(itemID) ~= "number" or RC.IsSecret(itemID) then return end

    local entries = RC.Lookup(itemID)
    if not entries then return end
    local max = math.max(1, tonumber(RC.settings.maxNames) or 4)
    local unlearned = RC.settings.showUnlearned
    local skill = RC.settings.showSkillUp
    for _, e in ipairs(entries) do
        local label = e.char and (e.prof .. " (" .. e.char .. ")") or e.prof
        if #e.known > 0 then
            local names = NameList(e.known, max, skill)
            local tag = (skill and e.anyUp) and SkillUpTag(e.known) or ""
            if e.char then
                tooltip:AddLine(CHECK .. " " .. label .. ": " .. names .. tag, 0.55, 0.85, 1, true)
            else
                tooltip:AddLine(CHECK .. " " .. label .. ": used in " .. names .. tag, 0.25, 1, 0.25, true)
            end
        end
        if unlearned and not e.char and #e.unknown > 0 then
            local prefix = #e.known > 0 and (label .. " not learned yet: ") or (label .. " (not learned): ")
            tooltip:AddLine(CROSS .. " " .. prefix .. NameList(e.unknown, max, false), 1, 0.4, 0.4, true)
        end
    end
end

if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
        local ok, err = pcall(OnItemTooltip, tooltip, data)
        if not ok and RC.settings and RC.settings.debug then RC.Print(err) end
    end)
end
