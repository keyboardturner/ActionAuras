# ActionAuras

ActionAuras allows for customizable aura timers and reminders directly on action buttons.

Works with Mainline (modern/retail) and Forever.

### Main features
- Buff and debuff timers on their matching action buttons
- Preset spell data for every class plus racials
- Pandemic window coloring (mainline only)
- Reminders for missing buffs, missing debuffs, and (Forever/12.2.0+) ready abilities
- Custom timers, totem tracking
- Shareable appearance profiles with per-specialization switching
- Support for some of the popular action bar addons and gamepad buttons

### Aura Tracking
The addon adapts to spells wherever they sit on your bars.
- Self buffs and target debuffs
- Optional countdown / stack count text
- Sounds on show / hide

Since of course it's impossible to cover every spell possible, there's also the ability to add your own spells and items by ID, or pick them with the built-in browser. The browser scans your spellbook, current buffs (out of combat), action bars, inventory items, and equipped items. I'd recommend tooltip addons that let you see spell ID or search them up on a database (wowhead/wowdb) if it can't cover those.

### Reminders
Reminders highlight an action under certain conditions. Each one can watch for:
* **Player (missing buff)**: none of the listed buffs are on you
* **Target (missing debuff)**: none of the listed debuffs are on your target
* **Action ready**: the spell or item is off cooldown (requires patch 12.2.0 or later on Mainline. It's currently available on Forever however.)

Reminder Customization:
- **Alert styles:** Includes animated (flipbook) and static textures.
- **Color, size, and desaturation**
- **Extra animation effects:** Pulse, Flash, or Fade effects

### Advanced Mode
Advanced mode lets you do some extra stuff so you're not bound strictly to the action bars. It'll let you place the aura anywhere on your screen and resize it a bit more. Also allows for a custom icon picker (with compatibility for [IconBrowser](https://www.curseforge.com/wow/addons/iconbrowser)).

Advanced entries don't need to be on your action bars.

### Profiles
- **A profile for each character([PH]?)**
- **Optional overrides for each specialization**
- **Optional overrides for individual aura entries**
- **Import/Export codes**

Profiles store appearance settings. Your tracked aura list and reminders are not part of an export code.

### Custom Assets
Add your own textures in the Assets tab using a file path or file ID, then use them as aura borders or reminder alerts.

Note: files added to your game folder while the game is running need a `/reload` before they're discoverable.

### Compatibility
ActionAuras supports the default Blizzard action bars, gamepad UI, and:
- Bartender4
- Dominos
- ElvUI
- EllesmereUI
- DaylightUI
- ConsolePort
- (Maybe?) Other bar addons built on LibActionButton

### Commands
/actionauras or /aa

🇪🇸🇲🇽: /actionauras /aa

🇩🇪: /actionauras /aa

🇫🇷: /actionauras /aa

🇮🇹: /actionauras /aa

🇵🇹🇧🇷: /actionauras /aa

🇷🇺: /экшнаурас /actionauras /aa

🇰🇷: /액션오라스 /actionauras /aa

🇨🇳: /动作光环 /actionauras /aa

🇹🇼: /動作光環 /actionauras /aa

The settings window can be moved, locked, and scaled upon right click.

### For Addon Authors
ActionAuras exposes a small API `ActionAurasAPI` so other addons can register their own textures, including animated flipbooks (for Reminders).

`RegisterTexture(source, id, name, texture, flipbook)` --Add or update a texture

`UnregisterTexture(source, id)` --Remove a texture

`IsTextureRegistered(source, id)` --Check whether it's registered

`GetTextureKey(source, id)` --Get its ActionAuras key

`source` and `id` can't contain `:`

```lua
local ADDON_NAME = "MyAddonName";

local function RegisterMyAssets()
    local api = _G.ActionAurasAPI;
    if not api then
        return; -- ActionAuras is not installed or enabled
    end

    -- Register a static texture (using a file path or file ID)
    local ok1, keyOrErr1 = api.RegisterTexture(
        ADDON_NAME,                                         -- source (must not contain ':')
        "custom_ring",                                      -- id / key (must not contain ':')
        "My Custom Ring",                                   -- display name
        "Interface\\AddOns\\MyAddon\\Textures\\Ring.tga"    -- file path or File ID
    );
    if not ok1 then
        print("Failed to register static texture:", keyOrErr1);
    end

    -- File ID example
    api.RegisterTexture(
        ADDON_NAME,
        "arcane_icon",
        "Arcane Blast Icon",
        135735
    );


    -- Register a flipbook texture
    local ok2, keyOrErr2 = api.RegisterTexture(
        ADDON_NAME,                                             -- source
        "fire_swirl_anim",                                      -- id
        "Fire Swirl Flipbook",                                  -- display name
        "Interface\\AddOns\\MyAddon\\Textures\\FireSwirl.tga",  -- sprite sheet texture
        {
            rows = 6,           -- required (whole number)
            columns = 5,        -- required (whole number)
            frames = 28,        -- optional (defaults to rows * columns (30)
            duration = 1.5,     -- optional (animation length in seconds (defaults to 1))
        }
    );
    if not ok2 then
        print("Failed to register flipbook:", keyOrErr2);
    end
end

EventUtil.ContinueOnAddOnLoaded("ActionAuras", RegisterMyAssets); -- no need to make it an optional dep if you use this
```
