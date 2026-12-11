-- ReagentCheck: adds lines to item tooltips (bags, bank, auction house, loot, chat links) for
-- items that are reagents in your professions' recipes, one line per profession. Lines are
-- appended after whatever the game and other addons (AHledger) have added; nothing is replaced.
local _, ns = ...
local RC = ns.RC

local CHECK = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t"
local CROSS = "|TInterface\\RaidFrame\\ReadyCheck-NotReady:14|t"

local function NameList(names, max)
    if #names <= max then return table.concat(names, ", ") end
    local shown = {}
    for i = 1, max do shown[i] = names[i] end
    return table.concat(shown, ", ") .. (" and %d more"):format(#names - max)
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
    for _, e in ipairs(entries) do
        local label = e.char and (e.prof .. " (" .. e.char .. ")") or e.prof
        if #e.known > 0 then
            if e.char then
                tooltip:AddLine(CHECK .. " " .. label .. ": " .. NameList(e.known, max), 0.55, 0.85, 1, true)
            else
                tooltip:AddLine(CHECK .. " " .. label .. ": used in " .. NameList(e.known, max), 0.25, 1, 0.25, true)
            end
        end
        if unlearned and not e.char and #e.unknown > 0 then
            local prefix = #e.known > 0 and (label .. " not learned yet: ") or (label .. " (not learned): ")
            tooltip:AddLine(CROSS .. " " .. prefix .. NameList(e.unknown, max), 1, 0.4, 0.4, true)
        end
    end
end

if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
        local ok, err = pcall(OnItemTooltip, tooltip, data)
        if not ok and RC.settings and RC.settings.debug then RC.Print(err) end
    end)
end
