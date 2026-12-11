# ReagentCheck 0.3.1

## Fixed
- The **(skill up)** tag now has the color of the best skill-up recipe on that line (yellow
  when the best is yellow, green when green) instead of always orange.

# ReagentCheck 0.3.0

## New
- **Skill-up marker.** Recipe names on the tooltip are colored like the profession window:
  orange, yellow and green still give skill points, gray no longer does. Lines with at least one
  skill-up recipe end in an orange **(skill up)** tag, and those recipes are listed first, so
  they aren't hidden behind "and N more".
- Setting: "Color recipes by difficulty and mark skill-ups" (on).

Colors are as of the last time you opened that profession window. ReagentCheck re-reads the
window whenever it opens and while you craft, so they stay current as you level.

# ReagentCheck 0.2.0

**Renamed from CookingCheck**, because it now covers every profession.

## New
- **All professions.** Any profession window you open is read: Cooking, First Aid, Tailoring,
  Blacksmithing, Leatherworking, Alchemy, Engineering, Enchanting, Mining (smelting) and so on.
  Tooltips get one line per profession, for example
  "✓ Tailoring: used in Bolt of Linen Cloth" and "✓ First Aid: used in Linen Bandage".
- **Other characters (optional, off by default).** "Also list recipes your other characters know"
  adds blue lines such as "✓ Tailoring (Thorilium): Linen Bag". Only learned recipes are shown
  for other characters.
- **Settings: professions list.** Each recorded profession shows "N of M known", a checkbox to
  leave it off tooltips, and a **Forget** button for after you drop a profession.
- Minimap button tooltip lists your recorded professions.
- Commands are now `/rcheck` (settings), `/rcheck scan`, `/rcheck forget <profession>`.

## Changed
- Settings and recipes start fresh (the game keeps saved data per addon name): open your
  Cooking window again. Delete the old CookingCheck folder from your AddOns if you have one.
- Gathering skills with no reagents (Fishing, Herbalism, Skinning) are skipped.

# CookingCheck 0.1.0

First release.

## Features
- **Item tooltips mark Cooking ingredients.** A green check and "Cooking: used in Herb Baked
  Egg, Spiced Wolf Meat" when the item goes into a recipe this character knows. Works in your
  bags and bank, at the auction house, on loot and on chat links.
- **Recipes you haven't learned yet** get a red X line ("Cooking (not learned): ...") — read from
  the game's own recipe list, no hand-written database.
- **Reads your recipes automatically** whenever the Cooking window opens or you learn a recipe,
  and remembers them per character, so tooltips work with the window closed.
- **Settings window** with tooltip on/off, unlearned recipes on/off, minimap button on/off and
  how many recipe names to list per item. Also listed under Options > AddOns.
- **Minimap button**: click for settings, drag to move it.
- Commands: `/ccheck` (settings), `/ccheck scan`, `/ccheck reset`.
