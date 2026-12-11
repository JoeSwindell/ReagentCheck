# ReagentCheck

A World of Warcraft: Forever addon (client 1.60.1, Interface 16001) that marks item tooltips
when an item is a reagent in your profession recipes:

- ✓ **Tailoring: used in Bolt of Linen Cloth (skill up)** — a recipe this character knows (green);
  recipe names colored by difficulty like the profession window, with a tag when one still gives skill points.
- ✗ **Tailoring (not learned): Brown Linen Robe** — only in recipes you haven't learned (red).
- Optional: ✓ **Leatherworking (Thorilium): Light Armor Kit** — your other characters' recipes (blue).

Works for every profession with recipes (Cooking, First Aid, Tailoring, Blacksmithing,
Leatherworking, Alchemy, Engineering, Enchanting, Mining) and everywhere item tooltips show:
bags, bank, auction house, loot and chat links.

## Install
Copy the `ReagentCheck` folder into `World of Warcraft/_forever_/Interface/AddOns/`, or use the
release zip. Then open each of your profession windows once; recipes are saved per character
and refresh whenever you open a window or learn a recipe.

## Use
Minimap button (drag to move) or `/rcheck` opens the settings: tooltip on/off, unlearned recipes,
other characters, minimap button, names per profession, and a per-profession show/hide and
Forget button. `/rcheck scan`, `/rcheck forget <profession>`.

## How it works
`C_TradeSkillUI.GetAllRecipeIDs` lists learned and unlearned recipes, but only once a profession
window has been opened, so ReagentCheck reads `GetRecipeInfo` and `GetRecipeSchematic` reagents
then and caches them in `ReagentCheckDB`. Tooltip lines are added with
`TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, ...)`, after other addons' lines.

See [CHANGELOG.md](CHANGELOG.md).
