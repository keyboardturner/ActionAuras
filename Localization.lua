local AddonName, AuraDataAddon = ...

local L = {};
AuraDataAddon.L = L;

local function defaultFunc(L, key)
 -- If this function was called, we have no localization for this key.
 -- We could complain loudly to allow localizers to see the error of their ways, 
 -- but, for now, just return the key as its own localization. This allows you to—avoid writing the default localization out explicitly.
 return key;
end
setmetatable(L, {__index=defaultFunc});

local LOCALE = GetLocale()

if LOCALE == "enUS" then
	-- The EU English game client also
	-- uses the US English locale code.
	L["TOC_Title"] = "ActionAuras"
	L["TOC_Notes"] = "Aura frames placed on their associated action buttons, and other features like aura reminders."


	--ActionAuras
	L["LeftClick_Value"] = "Left-Click: %s"
	L["RightClick_Value"] = "Right-Click: %s"

	-- Cooldown_Textures
	L["ActionAuras_Texture_Default"] = "Action Auras Default"
	L["ActionAuras_Texture_Rounded"] = "Action Auras Rounded"
	L["ActionAuras_Texture_Square"] = "Action Auras Square"
	L["ActionAuras_Texture_Circle"] = "Action Auras Circle"
	L["ActionAuras_Texture_Octagon"] = "Action Auras Octagon"
	L["SquareMask"] = "SquareMask"
	L["PerksSquareGoldMask"] = "PerksSquareGoldMask"
	L["CircleMask"] = "CircleMask"

	-- Sounds.Presets
	L["glyph_minorcreate"] = "glyph_minorcreate"
	L["glyph_majordestroy"] = "glyph_majordestroy"
	L["babymurloc_clickable_04"] = "babymurloc_clickable_04"

	-- CreateNudgeButton & CreateAdvancedAnchor tooltips
	L["Nudge"] = "Nudge"
	L["Hold Shift to move further."] = "Hold Shift to move further."
	L["Dragtomove"] = "Drag to move"
	L["Dragtoresize"] = "Drag to resize"


	--ActionAurasAppearance

	-- CreateAppearancePreviewFrame
	L["AuraPreview"] = "Aura Preview"
	L["AlignHorizontally"] = "Align Horizontally / Reset X Offset"
	L["AlignVertically"] = "Align Vertically / Reset Y Offset"

	-- InitializeAppearanceColorSwatch
	L["ColorOptions"] = "Color Options"
	L["CopyColor"] = "Copy Color"
	L["PasteColor"] = "Paste Color"
	L["ClassColor"] = "Class Color"
	L["OpenColorPicker"] = "Open Color Picker"

	-- CreateAppearanceOptionsContainer
	L["AuraAppearance"] = "Aura Appearance"
	L["AuraTexture"] = "Aura Texture"
	L["AuraSize"] = "Aura Size"
	L["DesaturateTexture"] = "Desaturate Texture"
	L["UseTrackedAuraTexture"] = "Use Tracked Aura Texture"
	L["NormalStateColor"] = "Normal State Color"
	L["PandemicRegionColor"] = "Pandemic Region Color"
	L["BackgroundColor"] = "Background Color"
	L["CountdownNumbers"] = "Countdown Numbers"
	L["Duration_StacksText"] = "Duration / Stacks Text"
	L["Stacks"] = "Stacks"
	L["CountdownSize"] = "Countdown Size"
	L["CountdownXOffset"] = "Countdown X Offset"
	L["CountdownYOffset"] = "Countdown Y Offset"
	L["CountdownColor"] = "Countdown Color"
	L["AuraTexture_TT"] = "The texture used for the aura border. Unavailable while Use Tracked Aura Texture is enabled."
	L["AuraSize_TT"] = "The size of the aura frames placed on your action buttons."
	L["DesaturateTexture_TT"] = "Removes the texture's own colors so the aura colors tint it evenly."
	L["UseTrackedAuraTexture_TT"] = "Uses the icon of the tracked aura as the aura texture instead of the selected texture."
	L["NormalStateColor_TT"] = "The color of the aura frame while the aura is active."
	L["PandemicRegionColor_TT"] = "The color of the aura frame once the aura enters its pandemic window and can be refreshed without losing duration."
	L["BackgroundColor_TT"] = "The color of the cooldown swipe shown inside the aura frame while the aura's duration runs down."
	L["Duration_StacksText_TT"] = "Chooses what the countdown text shows."
	L["CountdownSize_TT"] = "The font size of the countdown text."
	L["CountdownXOffset_TT"] = "Moves the countdown text horizontally. Negative values move it to the left."
	L["CountdownYOffset_TT"] = "Moves the countdown text vertically. Negative values move it down."
	L["CountdownColor_TT"] = "The color of the countdown text."

	-- InitializeAppearanceTab
	L["Auras"] = "Auras"
	L["Appearance"] = "Appearance"
	L["Reminders"] = "Reminders"
	L["Assets"] = "Assets"


	--ActionAurasAssets

	-- Status & error messages
	L["EnterTexture"] = "Enter a texture file path or file ID"
	L["NoCustomAssets"] = "No custom assets added yet."
	L["InvalidFile"] = "Invalid file path or file ID."
	L["AssetAlreadyListed"] = "That asset is already in the list."
	L["FileNotFound_Reload"] = "File not found. Files added while the game is running require a /reload."

	-- Group, menu & action labels
	L["Forget"] = "Forget"
	L["HoldShiftToDelete"] = "Hold Shift to delete"
	L["FileID_Value"] = "File ID %d"
	L["Added_Value"] = "Added: %s"

	-- Preview tooltips & editbox hints
	L["CustomAsset"] = "Custom Asset"
	L["RegisteredBy_Value"] = "Registered by: %s"
	L["Flipbook_RowsColumnsFramesTime"] = "Flipbook: %d rows x %d columns, %d frames, %.1fs"
	L["AddonNotLoaded"] = "The addon that registered this asset is not loaded."
	L["FileNotFound"] = "File not found."
	L["FullFlipbookSheet"] = "Showing the full flipbook sheet."
	L["Examples"] = "Examples:"
	L["NumericFileID"] = "A numeric file ID also works."
	L["Add_TT"] = "Adds the texture file path or file ID entered in the box to your custom assets."


	--ActionAurasProfiles

	-- Spec & profile status prints
	L["NoSpecialization"] = "No Specialization"
	L["ProfileLoaded"] = "Profile '%s' loaded."
	L["ProfileExists"] = "A profile named '%s' already exists."
	L["ProfileRenamed"] = "Profile '%s' renamed to '%s'."
	L["ProfileDeleted"] = "Profile '%s' deleted."

	-- Static popups
	L["NewProfilePrompt"] = "Name for the new profile (copies your current appearance):"
	L["RenameProfilePrompt"] = "Rename profile '%s' to:"
	L["DeleteProfilePrompt"] = "Delete profile '%s'? Characters, specializations and individual aura entries using it will fall back to another profile."

	-- Import / export messages & dialogs
	L["ImportDifferentAddon"] = "That import string belongs to a different addon."
	L["ImportUnsupportedVersion"] = "Profile import is not supported by this game version."
	L["ImportInvalidString"] = "That import string is not valid."
	L["ImportIgnoredOptions"] = "Ignored unrecognized or invalid options: %s"
	L["ProfileOverwritten"] = "Profile '%s' overwritten with imported settings."
	L["ProfileImported"] = "Profile imported as '%s'."
	L["ExportNamedProfilePrompt"] = "Copy the code for '%s' (Ctrl+C):"
	L["ExportProfilePrompt"] = "Copy the profile code (Ctrl+C):"
	L["ImportProfilePrompt"] = "Paste a profile code (Ctrl+V):"
	L["InvalidProfileCode"] = "This is not a valid ActionAuras profile code."
	L["NewProfileName"] = "New profile name"
	L["ProfileToOverwrite"] = "Profile to overwrite"
	L["OverwriteCurrentProfile"] = "Overwrite current profile"

	-- Profile UI controls & tooltips
	L["CharacterProfile"] = "Character Profile"
	L["SaveNewProfileTooltip"] = "Save current appearance as a new profile"
	L["Export"] = "Export"
	L["ExportProfileTooltip"] = "Export the currently loaded profile as a shareable code"
	L["ImportProfileTooltip"] = "Import a profile code as a new profile or over the current one"
	L["DeleteProfile"] = "Delete Profile"
	L["RenameProfile"] = "Rename Profile"
	L["UseForThisSpec"] = "Use For This Specialization"
	L["ProfileFor"] = "Profile for: "
	L["UsingSpecProfileTooltip"] = "Currently using '%s' (linked to this specialization). Set the specialization profile to None to use the character profile."
	L["CurrentlyUsingProfile"] = "Currently using '%s'."


	--ActionAurasReminders

	-- Alert styles & extra animations
	L["MarchingAnts"] = "Marching Ants"
	L["Glow"] = "Glow"
	L["CornerSwoop"] = "Corner Swoop"
	L["GearSparks"] = "Gear Sparks"
	L["Hearthsteel"] = "Hearthsteel"
	L["DashboardInitiative"] = "Dashboard Initiative"
	L["GearStart"] = "Gear Start"
	L["Pulse"] = "Pulse"
	L["Fade"] = "Fade"

	-- Units, action types & row labels
	L["PlayerMissingBuff"] = "Player (missing buff)"
	L["TargetMissingDebuff"] = "Target (missing debuff)"
	L["ActionReady"] = "Action ready (off cooldown)"
	L["ReminderRowDesc"] = "Highlights an action button while an aura is missing or while the action is ready."
	L["NoRemindersAdded"] = "No reminders added yet."
	L["LearnedSpells"] = "Learned Spells"
	L["UnlearnedSpells"] = "Unlearned Spells"
	L["NewReminder"] = "New Reminder"
	L["AlertActionReadyDesc"] = "Alerts when the action is ready"
	L["AlertWhenMissing"] = "Alerts when missing: "
	L["ShiftClickToggle"] = "Shift-click to enable / disable"
	L["SelectAnAction"] = "Select an action"
	L["AlertsWhenReady"] = "Alerts when ready"
	L["MissingPrefix"] = "Missing: "
	L["NoAuraSet"] = "No aura set"

	-- Icon picker & reminder editor
	L["AlertPreview"] = "Alert preview"
	L["ActionOnBars"] = "Action on your bars"
	L["ActionIDInputDesc"] = "The spell or item ID of the action to highlight. Press Enter to apply."
	L["AuraIDsMissing"] = "Aura IDs (alert shows when none are present)"
	L["AuraIDsCommaDesc"] = "Aura spell IDs separated by commas. The alert hides as soon as any of them is present."
	L["CheckAuraOn"] = "Check Aura On"
	L["CountAurasAnySource"] = "Count auras from any source"
	L["PlayerPetAurasOnlyDesc"] = "When unchecked, only auras you (or your pet) applied count as present."
	L["OnlyShowInCombat"] = "Only show in combat"
	L["OnlyInCombatDesc"] = "When checked, the reminder is only displayed while you are in combat."
	L["AdvancedMode"] = "Advanced Mode"
	L["AdvancedModeReminderDesc"] = "Places this reminder anywhere on the screen instead of on an action button. It is shown even if the action is not on your bars."
	L["UnlockReminderDesc"] = "Unlock to drag, nudge or resize the reminder on screen, then lock it again."
	L["CenterOffsetDesc"] = "Offset from the center of the screen."
	L["ReminderScaleDesc"] = "Size multiplier for this reminder (0.25 - 5). You can also drag the corner of the unlocked reminder."
	L["ShowIcon"] = "Show Icon"
	L["ShowIconReminderDesc"] = "Draws the action's icon underneath the alert."
	L["CustomIconDesc"] = "Draws an icon of your choice underneath the alert instead of the action's icon."
	L["ClickToChooseIcon"] = "Click to choose an icon."
	L["AlertStyle"] = "Alert Style"
	L["AlertColor"] = "Alert Color"
	L["DesaturateAlertDesc"] = "Removes the texture's own colors so the alert color tints it evenly."
	L["AlertSize"] = "Alert Size"
	L["AlertSizeDesc"] = "Scales the alert relative to the action button. Large sizes are clipped at the edge of the reminder area."
	L["ExtraAnimation"] = "Extra Animation"
	L["SoundWhenShown"] = "Sound When Shown"
	L["SoundWhenHidden"] = "Sound When Hidden"
	L["DisableReminder"] = "Disable Reminder"
	L["DeleteReminder"] = "Delete Reminder"
	L["AuraIDsNotUsedActionReady"] = "Aura IDs (not used for Action ready)"
	L["AddReminder"] = "Add Reminder"
	L["ActionType_TT"] = "Whether the action to highlight is a spell or an item."
	L["CheckAuraOn_TT"] = "Where the aura IDs are checked: on you, on your target, or when the action is ready."
	L["AlertStyle_TT"] = "The visual style used to highlight the action button."
	L["AlertColor_TT"] = "The color used to tint the alert."
	L["ExtraAnimation_TT"] = "An extra animation, such as a pulse, flash or fade, applied to the alert."
	L["ReminderSoundWhenShown_TT"] = "Plays a sound when this reminder's alert appears."
	L["ReminderSoundWhenHidden_TT"] = "Plays a sound when this reminder's alert disappears."
	L["DisableReminder_TT"] = "Stops this reminder from showing without deleting it."


	--ActionAurasSettings

	-- Customization & category labels
	L["UseActiveProfile"] = "Use Active Profile"
	L["AuraDuration"] = "Aura Duration"
	L["CustomDuration"] = "Custom Duration"
	L["Automatic"] = "Automatic"
	L["Fire"] = "Fire"
	L["Earth"] = "Earth"
	L["Water"] = "Water"
	L["Air"] = "Air"
	L["LoadingEntries_Value"] = "Loading entries... %d%%"
	L["SelfBuffs"] = "Self Buffs"
	L["TargetDebuffs"] = "Target Debuffs"

	-- Popups, prints & tooltips
	L["RestoreClassDefaultsPrompt"] = "Restore default auras for your current class? Custom auras and other classes will be preserved."
	L["ClassDefaultsRestored"] = "ActionAuras: Class default auras restored."
	L["PrintItem_Value"] = "ActionAuras: Item %s (%d)"
	L["PrintSpellAura_Value"] = "ActionAuras: Spell %s (%d) - Aura %s (%d)"
	L["AddNewEntry"] = "Add New Entry"
	L["PlaceholderAction"] = "Placeholder Action"

	-- Customization frame controls
	L["Rank_Value"] = "Rank %d"
	L["TargetedAction_Value"] = "Targeted Action: %s"
	L["ItemIndex_Value"] = "Item #%d"
	L["NewItem"] = "New Item"
	L["SpellIndex_Value"] = "Spell #%d"
	L["NewSpell"] = "New Spell"
	L["TrackedAuras_Value"] = "Tracked Auras (%d)"
	L["AuraIndex_Value"] = "Aura #%d"
	L["NewAura"] = "New Aura"
	L["CastTimerDesc"] = "Shows a timer each time you successfully cast this spell instead of tracking an aura."
	L["TrackAuraDurationDesc"] = "Track the aura duration."
	L["TargetedActionNone"] = "Targeted Action: None"
	L["HelpfulTip"] = "Helpful tip here."
	L["TrackedAurasZero"] = "Tracked Auras (0)"
	L["AddAuraIDSingleDesc"] = "Type an Aura Spell ID to add it to the list."
	L["AddAuraIDCommaDesc"] = "Type an Aura Spell ID separated by commas to add it to the list."
	L["DisableTracking"] = "Disable Tracking"
	L["AdvancedModeEntryDesc"] = "Places this entry anywhere on the screen instead of on an action button. It is shown even if the action is not on your bars."
	L["UnlockEntryDesc"] = "Unlock to drag the entry on screen, then lock it again."
	L["EntryScaleDesc"] = "Size multiplier for this entry (0.25 - 5). You can also drag the corner of the unlocked entry."
	L["ShowIconEntryDesc"] = "Draws the tracked spell's icon inside the border."
	L["TimerDuration"] = "Timer Duration"
	L["TimerDurationDesc"] = "Timer length in seconds."
	L["Seconds"] = "seconds"
	L["TotemSlot"] = "Totem Slot"
	L["TotemSlotDesc"] = "Pins this totem to its element slot so multiple totems placed together are matched correctly."
	L["AppearanceProfile"] = "Appearance Profile"
	L["AppearanceProfileDesc"] = "Overrides the active appearance profile for this entry only."
	L["TrackedAurasList_TT"] = "Shows or hides the list of auras tracked by this entry."
	L["DisableTracking_TT"] = "Stops this entry from showing its aura without removing it."
	L["TimerDuration_TT"] = "Chooses whether the timer uses the aura's own duration or a custom duration."
	L["EntrySoundWhenShown_TT"] = "Plays a sound when this entry's aura appears."
	L["EntrySoundWhenHidden_TT"] = "Plays a sound when this entry's aura disappears."

	-- Main settings frame, filters, context menu & minimap/slash commands
	L["ActionAurasSettings"] = "ActionAuras Settings"
	L["RestoreClassDefaultAuras"] = "Restore Class Default Auras"
	L["ActionAuras"] = "ActionAuras"
	L["MinimapDrag"] = "Drag: Move"
	L["ToggleSettings"] = "Toggle Settings"
	L["MinimapHidden"] = "ActionAuras: Minimap button hidden. Type /aa minimap to show it again."
	L["MinimapShown"] = "ActionAuras: Minimap button shown."

	-- Scanner
	L["Scanner_Buffs"] = "Current Buffs"
	L["Scanner_ChooseItem"] = "Choose an Item"
	L["Scanner_ChooseSpell"] = "Choose a Spell"
	L["Scanner_ItemEffect"] = "Item Effect"
	L["Scanner_Button_TT"] = "Browse your spells and items"

	-- global strings
	L["None"] = NONE -- None
	L["Duration"] = AUCTION_HOUSE_DURATION_LABEL -- Duration
	L["Scale"] = HUD_EDIT_MODE_SETTING_SWING_TIMER_SCALE -- Scale
	L["UIScale"] = UI_SCALE -- UI Scale
	L["LockFrame"] = LOCK_FRAME -- Lock Frame
	L["NoResultsFound"] = QUEST_LOG_NO_RESULTS -- No Results Found
	L["Filters"] = FILTERS -- Filters
	L["HighestRank"] = HONOR_HIGHEST_RANK -- Highest Rank
	L["ResetPosition"] = RESET_POSITION -- Reset Position
	L["ColorPicker"] = COLOR_PICKER -- Color Picker
	L["Custom"] = CUSTOM -- Custom
	L["Flipbook"] = ANIMATION -- Animation
	L["Remove"] = REMOVE -- Remove
	L["Add"] = ADD -- Add
	L["Import"] = HUD_EDIT_MODE_IMPORT_LAYOUT -- Import
	L["New"] = NEW -- New
	L["Essence"] = POWER_TYPE_ESSENCE -- Essence
	L["Flash"] = CDMVIS_FLASH -- Flash
	L["Spell"] = STAT_CATEGORY_SPELL -- Spell
	L["Item"] = SPELL_TARGET_TYPE5_DESC -- Item
	L["Items"] = ITEMS -- Items
	L["ClickToEdit"] = HUD_EDIT_MODE_INSTRUCTIONS_CLICK_TO_EDIT -- Click To Edit
	L["Unlock"] = UNLOCK -- Unlock
	L["CustomIcon"] = ICON_SELECTION_TITLE_CUSTOM -- Custom Icon
	L["ChooseAnIcon"] = MACRO_POPUP_CHOOSE_ICON -- Choose an Icon:
	L["Lock"] = LOCK -- Lock
	L["Delete"] = DELETE -- Delete
	L["Totems"] = UNIT_NAME_FRIENDLY_TOTEMS -- Totems
	L["Other"] = OTHER -- Other
	L["Scanner_Spellbook"] = SPELLBOOK
	L["Scanner_ActionBars"] = ACTIONBARS_LABEL
	L["Scanner_Bags"] = HUD_EDIT_MODE_BAGS_LABEL
	L["Scanner_Equipped"] = EQUIPPED
	L["Scanner_Refresh"] = REFRESH
	L["Scanner_NoResults"] = QUEST_LOG_NO_RESULTS


return end

if LOCALE == "esMX" then
	-- Spanish (Mexico) translations go here

return end

if LOCALE == "esES" then
	-- Spanish translations go here

return end

if LOCALE == "deDE" then
	-- German translations go here

return end

if LOCALE == "frFR" then
	-- French translations go here

return end

if LOCALE == "itIT" then
	-- Italian translations go here

return end

if LOCALE == "ptBR" then
	-- Brazilian Portuguese translations go here

-- Note that the EU Portuguese WoW client also
-- uses the Brazilian Portuguese locale code.
return end

if LOCALE == "ruRU" then
	-- Russian translations go here

return end

if LOCALE == "koKR" then
	-- Korean translations go here

return end

if LOCALE == "zhCN" then
	-- Simplified Chinese translations go here

return end

if LOCALE == "zhTW" then
	-- Traditional Chinese translations go here

return end
