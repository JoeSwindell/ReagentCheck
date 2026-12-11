# ReagentCheck

Know at a glance whether that cloth, herb, ore or meat in your bags is worth keeping.

ReagentCheck adds a line per profession to item tooltips in World of Warcraft: Forever:

- ✅ **Tailoring: used in Bolt of Linen Cloth, Brown Linen Shirt (skill up)** — the item is a
  reagent in recipes this character knows. Recipe names are colored like the profession window
  (orange, yellow, green, gray), and **(skill up)** means one of them still gives skill points.
- ❌ **Tailoring (not learned): Brown Linen Robe** — it's only used in recipes you haven't learned yet.
- Optional: ✅ **Leatherworking (Thorilium): Light Armor Kit** — recipes your other characters know.

It works for every profession that has recipes: Cooking, First Aid, Tailoring, Blacksmithing,
Leatherworking, Alchemy, Engineering, Enchanting and Mining (smelting). Tooltips show everywhere
items do: bags, bank, auction house, loot windows and chat links. It only adds its own lines
under the others, so it sits happily next to AHledger and other tooltip addons.

## How it works
Open each of your profession windows once. ReagentCheck reads every recipe the game lists for
that profession, learned or not, along with its reagents, and saves it per character. From then
on tooltips work with the window closed. It refreshes itself every time you open a profession
window or learn a new recipe.

## Settings
Click the minimap button (drag it to move it), type `/rcheck`, or find ReagentCheck under
Options > AddOns:

- Mark reagents on item tooltips (on)
- Also list recipes you haven't learned (on)
- Also list recipes your other characters know (off)
- Color recipes by difficulty and mark skill-ups (on)
- Show minimap button (on)
- Recipe names shown per profession (4, then "and N more")
- Your recorded professions, each with a show/hide checkbox and a Forget button

Commands: `/rcheck`, `/rcheck scan`, `/rcheck forget <profession>`.
