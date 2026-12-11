# Uploading ReagentCheck 0.3.1 to CurseForge

## 1. Create the project (first time only)
CurseForge → Authors → Create Project → World of Warcraft → Addons.

| Field | Value |
|---|---|
| Name | ReagentCheck |
| Summary | Marks item tooltips when an item is a reagent in your profession recipes, known or not yet learned. |
| Main category | Professions |
| Additional categories | Tooltip, Bags & Inventory (optional) |
| License | All Rights Reserved (or MIT if you want others to reuse the code) |
| Avatar | `curseforge-icon.png` |
| Description | paste `curseforge-description.md` (set the editor to Markdown) |
| Source | https://github.com/JoeSwindell/ReagentCheck |
| Issues | https://github.com/JoeSwindell/ReagentCheck/issues |

## 2. Upload the file
Project → Files → Upload File.

| Field | Value |
|---|---|
| File | `ReagentCheck-0.3.1.zip` |
| Display name | ReagentCheck 0.3.1 |
| Release type | **Alpha** |
| Game version | WoW Forever 1.60.1 |
| Changelog | paste the `# ReagentCheck 0.3.1` section of `CHANGELOG.md` (type: Markdown) |

## 3. Relations
None. ReagentCheck has no dependencies. It works alongside AHledger's tooltip lines.

## 4. After it's approved
- Alpha files aren't shown to people who only take Release files. Testers need to set
  ReagentCheck to "Alpha" in the CurseForge app (right-click → Release Type → Alpha).
- Tell testers to open each profession window once after installing; until then there is
  nothing to mark.
