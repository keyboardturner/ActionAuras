local AddonName, AuraDataAddon = ...;
local debugAA = AuraDataAddon.debugAA;

local requestedItems = {};
local function RequestItemData(itemID)
	if not requestedItems[itemID] then
		requestedItems[itemID] = true;
		C_Item.RequestLoadItemDataByID(itemID);
	end
end

local ICON_SIZE = 36;
local ICON_PADDING = 4;
local ICONS_PER_ROW = 9;
local SECTION_SPACING = 8;
local CONTENT_TOP_PADDING = 4;
local SELECTED_TEXTURE_ATLAS = "shop-gold-rim";
local SELECTED_TEXTURE_PADDING = 1;
local CUSTOMIZATION_FRAME_WIDTH = 300;
local CUSTOMIZATION_FRAME_GAP = 3;
local CUSTOMIZATION_ICON_SIZE = 32;
local USE_ACTIVE_PROFILE_TEXT = "[PH] Use Active Profile";
local DEFAULT_DURATION_TEXT = "[PH] Aura Duration";
local CUSTOM_DURATION_TEXT = "[PH] Custom Duration";
local FALLBACK_CUSTOM_DURATION = 10;
local MAX_CUSTOM_DURATION = 86400;
local AuraSettingsFrame;
local AreRestrictionsActive = AuraDataAddon.AreRestrictionsActive;
local TOTEM_CATEGORY_KEY = "totems";
local OTHER_CATEGORY_KEY = "other";
local AUTO_TOTEM_SLOT_TEXT = "[PH] Automatic";
local TOTEM_SLOT_NAMES = {
	[1] = "[PH] Fire",
	[2] = "[PH] Earth",
	[3] = "[PH] Water",
	[4] = "[PH] Air",
};

local function CreateCustomSpellEntry(categoryKey, auraID)
	local dbEntry = {
		auras = { auraID or 0 },
		unit = (categoryKey == "targetDebuffs") and "target" or "player",
		isCustom = true,
	};
	if categoryKey == TOTEM_CATEGORY_KEY then
		dbEntry.totem = true;
		dbEntry.customDuration = FALLBACK_CUSTOM_DURATION;
	end
	return dbEntry;
end

StaticPopupDialogs["ACTIONAURAS_RESTORE_CLASS_DEFAULTS"] = {
	text = "[PH] Restore default auras for your current class? Custom auras and other classes will be preserved.",
	button1 = YES,
	button2 = NO,
	OnAccept = function()
		if AuraDataAddon.RestoreClassDefaults then
			AuraDataAddon.RestoreClassDefaults();
			if AuraSettingsFrame then
				AuraSettingsFrame:Refresh();
			end
			print("[PH] ActionAuras: Class default auras restored.");
		end
	end,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
	preferredIndex = 3,
};

local MeowFrameMixin = {};

MeowFrameMixin.SoundFileList = {
	-- baby murloc
	657586, 657588, 657590, 657592, 657594,
	657596, 657598, 544712, 544713, 544715,

	-- baby croc
	544686, 544685, 544687, 544683, 544684,
};

function MeowFrameMixin:OnLoad()
	self.clickCount = 0;
	self.clickThreshold = 20;
	self.timeFrame = .2;
	self.lastClickTime = 0;

	self:RegisterForClicks("AnyDown", "AnyUp");
end

function MeowFrameMixin:OnClick(button, down)
	local portrait = self:GetParent().PortraitContainer.portrait;
	local currentTime = GetTime();

	if not down then
		portrait:SetTexCoord(0.03, 1, 0.03, 1);
	else
		portrait:SetTexCoord(0.05, 0.98, 0.05, 0.98);
	end

	if currentTime - self.lastClickTime > self.timeFrame then
		self:ResetClicks();
	end

	self.clickCount = self.clickCount + 1;
	self.lastClickTime = currentTime;

	if self.clickCount >= self.clickThreshold then
		self:ResetClicks();
		self:Mrow();
	end
end

function MeowFrameMixin:ResetClicks()
	self.clickCount = 0;
end

function MeowFrameMixin:Mrow()
	local sound = self.SoundFileList[math.random(1, #self.SoundFileList)];
	PlaySoundFile(sound, "SFX");
end

AuraSettingsListHeaderMixin = CreateFromMixins(ListHeaderMixin, ListHeaderVisualMixin);
AuraSettingsIconButtonMixin = {};

local SOUND_ICON_ATLAS = "common-dropdown-icon-sound-on";
local SOUND_ICON_SIZE = 16;

local function EntryPlaysSound(entry)
	local dbEntry = entry.dbEntry;
	local Sounds = AuraDataAddon.Sounds;
	if entry.isNewButton or not dbEntry or not Sounds or not Sounds.HasSound(dbEntry) then
		return false;
	end
	if entry.itemID then
		return true;
	end
	local getDuration = AuraDataAddon.GetEntryCastDuration;
	local isCastTimer = getDuration and getDuration(dbEntry) ~= nil;
	return not isCastTimer or dbEntry.totem == true or dbEntry.slot ~= nil;
end

function AuraSettingsIconButtonMixin:OnLoad()
	self:RegisterForClicks("LeftButtonUp", "RightButtonUp");
end

function AuraSettingsIconButtonMixin:SetEntry(entry)
	self.entry = entry;
	if entry.atlas then
		self.Icon:SetAtlas(entry.atlas);
	elseif entry.icon then
		self.Icon:SetTexture(entry.icon);
	end
	
	local actionID = entry.spellID or entry.itemID or 0;
	local isInvalid = entry.disabled or (not entry.isNewButton and (type(actionID) == "string" or actionID <= 0));
	
	if self.Icon.SetDesaturated then
		self.Icon:SetDesaturated(isInvalid);
	end

	if entry.rank and entry.rank > 0 then
		self.RankText:SetText(entry.rank);
		self.RankText:Show();
	else
		self.RankText:Hide();
	end

	if EntryPlaysSound(entry) then
		if not self.SoundIcon then
			self.SoundIcon = self:CreateTexture(nil, "OVERLAY", nil, 3);
			self.SoundIcon:SetSize(SOUND_ICON_SIZE, SOUND_ICON_SIZE);
			self.SoundIcon:SetPoint("BOTTOMRIGHT", self.Icon, "BOTTOMRIGHT", 3, -3);
			self.SoundIcon:SetAtlas(SOUND_ICON_ATLAS);
		end
		self.SoundIcon:Show();
	elseif self.SoundIcon then
		self.SoundIcon:Hide();
	end

	if not entry.isCustom and not entry.isNewButton then
		if not self.DefaultFX then
			local offset = .1
			self.DefaultFX = self:CreateTexture(nil, "OVERLAY");
			self.DefaultFX:SetAllPoints(true);
			self.DefaultFX:SetAtlas("common-button-tertiary-normal-pending-FX");
			self.DefaultFX:SetVertexColor(0.0, 1.0, 1.0, 1.0);
			self.DefaultFX:SetTexCoord(0.0+offset, 1.0-offset, 0.0+offset, 1.0-offset);
		end
		self.DefaultFX:Show();
	else
		if self.DefaultFX then
			self.DefaultFX:Hide();
		end
	end
end

function AuraSettingsIconButtonMixin:SetSelected(selected)
	self.selected = selected;
	self.SelectedTexture:SetShown(selected);
end

function AuraSettingsIconButtonMixin:IsSelected()
	return self.selected;
end

function AuraSettingsIconButtonMixin:OnClick(button)
	local entry = self.entry;
	if not entry then
		return;
	end

	if entry.isNewButton then
		if button == "LeftButton" and self.owner then
			self.owner:AddNewEntry(entry.categoryKey);
		end
		return;
	end

	if IsShiftKeyDown() and button == "LeftButton" then
		entry.disabled = not entry.disabled;
		
		if entry.dbEntry then
			entry.dbEntry.disabled = entry.disabled;
		end
		
		if self.owner then
			self.owner:Refresh();
		end
		return;
	end

	if button == "RightButton" then
		MenuUtil.CreateContextMenu(self, function(owner, rootDescription)
			local deleteOption = rootDescription:CreateButton("[PH] Delete", function()
				if not IsShiftKeyDown() then
					return MenuResponse.Open;
				end
				if self.owner then
					self.owner:DeleteEntry(entry);
				end
			end);
			deleteOption:SetTooltip(function(tooltip)
				GameTooltip_SetTitle(tooltip, "[PH] Hold Shift to delete");
			end);
		end);
		return;
	end

	if entry.itemID and debugAA then
		print(string.format("[PH] ActionAuras: Item %s (%d)", entry.name, entry.itemID));
	elseif debugAA then
		print(string.format("[PH] ActionAuras: Spell %s (%d) - Aura %s (%d)", entry.name, entry.spellID, entry.auraName, entry.auraID));
	end

	if self.owner then
		if self:IsSelected() then
			self.owner:ClearSelection();
		else
			self.owner:SelectButton(self);
		end
	end
end

function AuraSettingsIconButtonMixin:OnEnter()
	local entry = self.entry;
	if not entry then
		return;
	end

	GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
	if entry.isNewButton then
		GameTooltip:SetText("[PH] Add New Entry", 1, 1, 1);
	elseif entry.itemID and type(entry.itemID) == "number" then
		GameTooltip:SetItemByID(entry.itemID);
	elseif entry.spellID and type(entry.spellID) == "number" then
		GameTooltip:SetSpellByID(entry.spellID);
	else
		GameTooltip:SetText(entry.name or "[PH] Placeholder Action", 1, 1, 1);
	end
	GameTooltip:Show();
end

function AuraSettingsIconButtonMixin:OnLeave()
	GameTooltip:Hide();
end

local function CreateListHeader(parent)
	local header = CreateFrame("Button", nil, parent, "ListHeaderCodeTemplate, ListHeaderVisualTemplate");
	header:SetHeight(24);
	Mixin(header, AuraSettingsListHeaderMixin);
	return header;
end

local function CreateIconButton(parent, owner)
	local button = CreateFrame("Button", nil, parent);
	button:SetSize(ICON_SIZE, ICON_SIZE);
	button.owner = owner;

	button.Icon = button:CreateTexture(nil, "ARTWORK");
	button.Icon:SetAllPoints(true);

	local highlight = button:CreateTexture(nil, "HIGHLIGHT");
	highlight:SetTexture("Interface\\Buttons\\ButtonHilight-Square");
	highlight:SetBlendMode("ADD");
	highlight:SetAllPoints(button);

	local selectedTexture = button:CreateTexture(nil, "OVERLAY");
	selectedTexture:SetAtlas(SELECTED_TEXTURE_ATLAS);
	selectedTexture:SetPoint("TOPLEFT", button, "TOPLEFT", -SELECTED_TEXTURE_PADDING, SELECTED_TEXTURE_PADDING);
	selectedTexture:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", SELECTED_TEXTURE_PADDING, -SELECTED_TEXTURE_PADDING);
	selectedTexture:Hide();
	button.SelectedTexture = selectedTexture;

	local rankText = button:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall");
	rankText:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -2, 2);
	rankText:SetJustifyH("RIGHT");
	button.RankText = rankText;

	Mixin(button, AuraSettingsIconButtonMixin);
	button:OnLoad();

	button:SetScript("OnClick", button.OnClick);
	button:SetScript("OnEnter", button.OnEnter);
	button:SetScript("OnLeave", button.OnLeave);

	return button;
end

function AuraDataAddon:SaveFramePosition(frame, key)
	if not ActionAuras_DB then return; end
	if not ActionAuras_DB.FramePositions then
		ActionAuras_DB.FramePositions = {};
	end
	
	local point, relativeTo, relativePoint, xOfs, yOfs = frame:GetPoint();
	ActionAuras_DB.FramePositions[key] = {
		point = point,
		relativePoint = relativePoint,
		x = xOfs,
		y = yOfs
	};
end

function AuraDataAddon:RestoreFramePosition(frame, key)
	frame:ClearAllPoints()
	if ActionAuras_DB and ActionAuras_DB.FramePositions and ActionAuras_DB.FramePositions[key] then
		local pos = ActionAuras_DB.FramePositions[key];
		frame:SetPoint(pos.point, UIParent, pos.relativePoint, pos.x, pos.y);
	else
		frame:SetPoint("CENTER");
	end
end

function AuraDataAddon:SaveFrameSetting(key, setting, value)
	if not ActionAuras_DB then return; end
	if not ActionAuras_DB.FrameSettings then
		ActionAuras_DB.FrameSettings = {};
	end
	if not ActionAuras_DB.FrameSettings[key] then
		ActionAuras_DB.FrameSettings[key] = {};
	end
	
	ActionAuras_DB.FrameSettings[key][setting] = value;
end

function AuraDataAddon:RestoreFrameSettings(frame, key)
	AuraDataAddon:RestoreFramePosition(frame, key);
	
	if ActionAuras_DB and ActionAuras_DB.FrameSettings and ActionAuras_DB.FrameSettings[key] then
		local settings = ActionAuras_DB.FrameSettings[key];
		
		if settings.scale then
			frame:SetScale(settings.scale);
		end
		
		if settings.locked ~= nil then
			local isLocked = settings.locked;
			frame:SetMovable(not isLocked);
			if frame.TitleContainer then
				frame.TitleContainer:SetMovable(not isLocked);
			end
		end
	end
end

AuraSettingsCategoryMixin = {};

function AuraSettingsCategoryMixin:Init(owner, titleBase, startCollapsed, hideNewButton)
	self.owner = owner;
	self.titleBase = titleBase;
	self.collapsed = startCollapsed or false;
	self.hideNewButton = hideNewButton or false;
	self.buttons = {};
	
	self.Header:SetTitleColor(false, NORMAL_FONT_COLOR);
	self.Header:SetHeaderText(self.titleBase);
	self.Header:UpdateCollapsedState(self.collapsed);
	self.Content:SetShown(not self.collapsed);
	self.Header:SetClickHandler(function()
		self:SetCollapsed(not self.collapsed);
	end);

	self:SetEntries({});
end

function AuraSettingsCategoryMixin:SetEntries(entries)
	self.entries = entries;

	for _, button in ipairs(self.buttons) do
		button:Hide();
		button:SetParent(nil);
	end
	wipe(self.buttons);

	local index = 0;
	if not self.hideNewButton then
		local newButton = CreateIconButton(self.Content, self.owner);
		newButton:SetEntry({
			isNewButton = true,
			categoryKey = self.key,
			atlas = "cdm-empty",
			name = "[PH] Add New Entry",
		});
		newButton:ClearAllPoints();
		newButton:SetPoint("TOPLEFT", self.Content, "TOPLEFT", 0, 0);
		newButton:Show();
		table.insert(self.buttons, newButton);
		index = 1;
	end
	for _, entry in ipairs(entries) do
		local button = CreateIconButton(self.Content, self.owner);
		button:SetEntry(entry);
		button:ClearAllPoints();

		local column = index % ICONS_PER_ROW;
		local row = math.floor(index / ICONS_PER_ROW);
		local x = column * (ICON_SIZE + ICON_PADDING);
		local y = -row * (ICON_SIZE + ICON_PADDING);

		button:SetPoint("TOPLEFT", self.Content, "TOPLEFT", x, y);
		button:Show();
		table.insert(self.buttons, button);

		index = index + 1;
	end

	local totalButtons = #entries + (self.hideNewButton and 0 or 1);
	local numRows = math.ceil(totalButtons / ICONS_PER_ROW);
	local contentHeight = (numRows > 0) and (numRows * (ICON_SIZE + ICON_PADDING) - ICON_PADDING) or 0;
	self.Content:SetHeight(math.max(contentHeight, 1));

	self.Header:SetHeaderText(string.format("%s (%d)", self.titleBase, #entries));
end

function AuraSettingsCategoryMixin:SetCollapsed(collapsed)
	self.collapsed = collapsed;
	self.Header:UpdateCollapsedState(collapsed);
	self.Content:SetShown(not collapsed);

	if self.owner then
		self.owner:Layout();
	end
end

function AuraSettingsCategoryMixin:GetSectionHeight()
	if self.collapsed then
		return self.Header:GetHeight();
	end
	return self.Header:GetHeight() + CONTENT_TOP_PADDING + self.Content:GetHeight();
end

local function CreateCategoryFrame(parent)
	local category = CreateFrame("Frame", nil, parent);
	Mixin(category, AuraSettingsCategoryMixin);

	local header = CreateListHeader(category);
	header:SetPoint("TOPLEFT", category, "TOPLEFT");
	header:SetPoint("TOPRIGHT", category, "TOPRIGHT");
	category.Header = header;

	local content = CreateFrame("Frame", nil, category);
	content:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 4, -4);
	content:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", -4, -4);
	category.Content = content;

	return category;
end

AuraCustomizationFrameMixin = {};

local function GetSpellDisplayInfo(spellID)
	if not spellID or type(spellID) ~= "number" or spellID <= 0 then
		return nil, nil;
	end
	local spellInfo = C_Spell.GetSpellInfo(spellID);
	if not spellInfo then
		return nil, nil;
	end
	return spellInfo.name, spellInfo.iconID;
end

function AuraCustomizationFrameMixin:SetEntry(entry)
	self.entry = entry;
	if not entry then
		return;
	end

	self.suppressEvents = true;

	self.Icon:SetTexture(entry.icon or 134400);
	self.Name:SetText(entry.name);

	if entry.rank and entry.rank > 0 then
		self.RankLabel:SetText(string.format("[PH] Rank %d", entry.rank));
		self.RankLabel:Show();
	else
		self.RankLabel:Hide();
	end

	if self.DisableCheckbox then
		self.DisableCheckbox:SetChecked(entry.disabled or false);
	end
	self:RefreshProfileDropdown();
	self:RefreshDurationUI();
	self:RefreshTotemSlotUI();

	local actionID = entry.spellID or entry.itemID or 0;
	self.ActionLabel:SetText(string.format("[PH] Targeted Action: %s", entry.name));
	
	self.ActionEditBox:SetText((type(actionID) == "number" and actionID > 0) and tostring(actionID) or "");

	local auraCount = entry.auras and #entry.auras or 0;
	self.AuraLabel:SetText(string.format("[PH] Tracked Auras (%d)", auraCount));
	self:RefreshAuraEditBoxText();

	if self.AuraListFrame:IsShown() then
		self.AuraListFrame:UpdateList(entry);
	end

	self.suppressEvents = false;
end

function AuraCustomizationFrameMixin:OnActionEditBoxChanged()
	if self.suppressEvents or not self.entry then return; end

	local rawText = self.ActionEditBox:GetText();
	local newActionID = tonumber(rawText);

	if not newActionID or newActionID <= 0 then
		self.owner.nextCustomID = (self.owner.nextCustomID or 0) + 1;
		newActionID = "custom_" .. self.owner.nextCustomID;
	end

	if self.entry.itemID then
		local oldID = self.entry.itemID;
		self.entry.itemID = newActionID;

		local name = C_Item.GetItemNameByID(newActionID);
		local icon = C_Item.GetItemIconByID(newActionID);
		self.entry.name = name or (type(newActionID) == "number" and newActionID < 900000 and string.format("[PH] Item #%d", newActionID) or "[PH] New Item");
		self.entry.icon = icon or 134400;

		if self.entry.wrapper then
			if oldID and oldID ~= newActionID then
				local dbEntry = self.entry.wrapper[oldID];
				self.entry.wrapper[oldID] = nil;
				if not dbEntry then
					dbEntry = {
						auras = { self.entry.auraID or 0 },
						isCustom = true,
					};
				end
				self.entry.dbEntry = dbEntry;
				self.entry.wrapper[newActionID] = dbEntry;
			end
		else
			local dbEntry = {
				auras = { self.entry.auraID or 0 },
				isCustom = true,
			};
			local wrapper = { [newActionID] = dbEntry };
			table.insert(AuraDataAddon.itemData, wrapper);
			self.entry.wrapper = wrapper;
			self.entry.dbEntry = dbEntry;
		end
	else
		local oldID = self.entry.spellID;
		self.entry.spellID = newActionID;

		local name, icon = GetSpellDisplayInfo(newActionID);
		self.entry.name = name or (type(newActionID) == "number" and newActionID < 900000 and string.format("[PH] Spell #%d", newActionID) or "[PH] New Spell");
		self.entry.icon = icon or 134400;

		if self.entry.wrapper then
			if oldID and oldID ~= newActionID then
				local dbEntry = self.entry.wrapper[oldID];
				self.entry.wrapper[oldID] = nil;
				if dbEntry then
					self.entry.wrapper[newActionID] = dbEntry;
				else
					self.entry.dbEntry = CreateCustomSpellEntry(self.entry.categoryKey, self.entry.auraID);
					self.entry.wrapper[newActionID] = self.entry.dbEntry;
				end
			end
		else
			local dbEntry = CreateCustomSpellEntry(self.entry.categoryKey, self.entry.auraID);
			local wrapper = { [newActionID] = dbEntry };
			table.insert(AuraDataAddon.spellData, wrapper);
			self.entry.wrapper = wrapper;
			self.entry.dbEntry = dbEntry;
		end
	end

	self.Icon:SetTexture(self.entry.icon);
	self.Name:SetText(self.entry.name);
	self.ActionLabel:SetText(string.format("[PH] Targeted Action: %s", self.entry.name));

	if self.owner then
		self.owner:Refresh();
	end
end

function AuraCustomizationFrameMixin:RefreshAuraEditBoxText()
	local auras = self.entry and self.entry.auras;
	self.AuraEditBox:SetText((auras and #auras > 0) and table.concat(auras, ", ") or "");
end

function AuraCustomizationFrameMixin:SetAuraList(newAuras)
	if not self.entry then return; end

	self.entry.auras = newAuras;

	self.entry.auraID = self.entry.auras[1] or 0;
	local auraName = GetSpellDisplayInfo(self.entry.auraID);
	self.entry.auraName = auraName or (self.entry.auraID > 0 and string.format("[PH] Aura #%d", self.entry.auraID) or "[PH] New Aura");

	self.AuraLabel:SetText(string.format("[PH] Tracked Auras (%d)", #self.entry.auras));

	if self.entry.dbEntry then
		self.entry.dbEntry.auras = self.entry.auras;
	elseif self.entry.wrapper and (self.entry.spellID or self.entry.itemID) then
		self.entry.dbEntry = { auras = self.entry.auras, isCustom = true };
		self.entry.wrapper[self.entry.spellID or self.entry.itemID] = self.entry.dbEntry;
	end

	self:RefreshAuraEditBoxText();

	if self.AuraListFrame:IsShown() then
		self.AuraListFrame:UpdateList(self.entry);
	end

	if self.owner then
		self.owner:Refresh();
	end
end

function AuraCustomizationFrameMixin:AddAuraByID(newAuraID)
	if self.suppressEvents or not self.entry then return; end

	newAuraID = tonumber(newAuraID) or 0;
	if newAuraID <= 0 then return; end

	self.entry.auras = self.entry.auras or {};
	table.insert(self.entry.auras, newAuraID);

	self:SetAuraList(self.entry.auras);
end

function AuraCustomizationFrameMixin:OnAuraEditBoxChanged()
	if self.suppressEvents or not self.entry then return; end

	local rawText = self.AuraEditBox:GetText();
	local newAuras = {};
	for token in rawText:gmatch("[^,]+") do
		local auraID = tonumber((token:gsub("^%s*(.-)%s*$", "%1")));
		if auraID and auraID > 0 then
			table.insert(newAuras, auraID);
		end
	end

	self:SetAuraList(newAuras);
	self.AuraEditBox:ClearFocus();
end

local function GetValidEntryProfile(entry)
	local profile = entry and entry.dbEntry and entry.dbEntry.profile;
	if profile and not (ActionAuras_DB and ActionAuras_DB.Profiles and ActionAuras_DB.Profiles[profile]) then
		return nil;
	end
	return profile;
end

function AuraCustomizationFrameMixin:RefreshProfileDropdown()
	if not self.ProfileDropdown then return; end
	self.ProfileDropdown:SetDefaultText(GetValidEntryProfile(self.entry) or USE_ACTIVE_PROFILE_TEXT);
	self.ProfileDropdown:GenerateMenu();
end

function AuraCustomizationFrameMixin:EnsureDBEntry()
	local entry = self.entry;
	if not entry then return nil; end
	if entry.dbEntry then
		return entry.dbEntry;
	end

	local wrapper = entry.wrapper;
	local actionID = entry.spellID or entry.itemID;
	if not wrapper or actionID == nil then
		return nil;
	end

	local kind = entry.itemID and "item" or "spell";
	local oldSignature = AuraDataAddon.GetEntrySignature(kind, actionID, wrapper[actionID]);

	local dbEntry = { auras = entry.auras };
	wrapper[actionID] = dbEntry;
	entry.dbEntry = dbEntry;

	local seen = ActionAuras_DB and ActionAuras_DB.seenDefaults;
	if seen and seen[oldSignature] then
		seen[AuraDataAddon.GetEntrySignature(kind, actionID, dbEntry)] = true;
	end

	return dbEntry;
end

function AuraCustomizationFrameMixin:SetEntryProfile(profileName)
	if self.suppressEvents or not self.entry then return; end

	local dbEntry = self:EnsureDBEntry();
	if not dbEntry then return; end

	dbEntry.profile = profileName;
	self:RefreshProfileDropdown();

	if self.owner then
		self.owner:Refresh();
	end
end

--nil / false = no sound, number = sound file ID
function AuraCustomizationFrameMixin:GetEntrySound(field)
	local dbEntry = self.entry and self.entry.dbEntry;
	if not dbEntry then
		return nil;
	end
	return dbEntry[field];
end

function AuraCustomizationFrameMixin:SetEntrySound(field, value)
	if self.suppressEvents or not self.entry then return; end

	local dbEntry = self:EnsureDBEntry();
	if not dbEntry then return; end

	dbEntry[field] = value;
	AuraDataAddon.Sounds.Preview(value);

	if self.owner then
		self.owner:Refresh();
	end
end

function AuraCustomizationFrameMixin:RefreshSoundUI()
	if not self.SoundShownDropdown then return; end

	local available = self.entry ~= nil and (self:IsTotemEntry() or not self:IsCustomDurationSelected());
	self.SoundShownLabel:SetShown(available);
	self.SoundShownDropdown:SetShown(available);
	self.SoundHiddenLabel:SetShown(available);
	self.SoundHiddenDropdown:SetShown(available);
	if available then
		self.SoundShownDropdown:GenerateMenu();
		self.SoundHiddenDropdown:GenerateMenu();
	end
end

local function HasTrackableAura(auraEntry)
	if not auraEntry then return false; end
	local auras = auraEntry.auras or auraEntry;
	if type(auras) == "table" then
		for _, auraID in ipairs(auras) do
			if type(auraID) == "number" and auraID > 0 then
				return true;
			end
		end
	elseif type(auras) == "number" and auras > 0 then
		return true;
	end
	return false;
end

function AuraCustomizationFrameMixin:IsCustomDurationSelected()
	local dbEntry = self.entry and self.entry.dbEntry;
	if not dbEntry then return false; end
	if dbEntry.customDuration ~= nil then
		return tonumber(dbEntry.customDuration) ~= nil and tonumber(dbEntry.customDuration) > 0;
	end
	if dbEntry.duration ~= nil and not HasTrackableAura(dbEntry) then
		return true;
	end
	return false;
end

function AuraCustomizationFrameMixin:GetCustomDuration()
	local dbEntry = self.entry and self.entry.dbEntry;
	if not dbEntry then return nil; end
	local custom = tonumber(dbEntry.customDuration);
	if custom and custom > 0 then
		return custom;
	end
	if dbEntry.duration ~= nil and not HasTrackableAura(dbEntry) then
		local premade = tonumber(dbEntry.duration);
		if premade and premade > 0 then
			return premade;
		end
	end
	return nil;
end

function AuraCustomizationFrameMixin:GetPremadeDuration()
	local dbEntry = self.entry and self.entry.dbEntry;
	local value = dbEntry and tonumber(dbEntry.duration);
	return (value and value > 0) and value or nil;
end

function AuraCustomizationFrameMixin:RefreshDurationUI()
	if not self.DurationDropdown then return; end

	local available = self.entry ~= nil and self.entry.itemID == nil;
	self.DurationLabel:SetShown(available);
	self.DurationDropdown:SetShown(available);
	self.DurationHint:SetShown(available);
	if not available then
		if self.DurationEditBox then self.DurationEditBox:Hide(); end
		if self.DurationUnit then self.DurationUnit:Hide(); end
		if self.AuraListBtn then self.AuraListBtn:Show(); end
		if self.AuraLabel then self.AuraLabel:Show(); end
		if self.AuraEditBox then self.AuraEditBox:Show(); end
		if self.DisableCheckbox then
			self.DisableCheckbox:ClearAllPoints();
			self.DisableCheckbox:SetPoint("TOPLEFT", self.AuraEditBox, "BOTTOMLEFT", -6, -8);
		end
		self.ProfileLabel:ClearAllPoints();
		self.ProfileLabel:SetPoint("TOPLEFT", self.DisableCheckbox, "BOTTOMLEFT", 6, -12);
		self:RefreshTotemSlotUI();
		return;
	end

	local custom = self:GetCustomDuration();
	self.DurationDropdown:SetDefaultText(custom and CUSTOM_DURATION_TEXT or DEFAULT_DURATION_TEXT);
	self.DurationDropdown:GenerateMenu();

	local isCustomSelected = self:IsCustomDurationSelected();

	if self.AuraListBtn then
		self.AuraListBtn:SetShown(not isCustomSelected);
	end
	if self.AuraLabel then
		self.AuraLabel:SetShown(not isCustomSelected);
	end
	if self.AuraEditBox then
		self.AuraEditBox:SetShown(not isCustomSelected);
	end
	if isCustomSelected and self.AuraListFrame and self.AuraListFrame:IsShown() then
		self.AuraListFrame:Hide();
	end

	if self.DurationEditBox then
		self.DurationEditBox:SetShown(isCustomSelected);
		if custom then
			self.DurationEditBox:SetText(string.format("%g", custom));
		end
	end
	if self.DurationUnit then
		self.DurationUnit:SetShown(isCustomSelected);
	end

	if self.DisableCheckbox then
		self.DisableCheckbox:ClearAllPoints();
		if isCustomSelected then
			self.DisableCheckbox:SetPoint("TOPLEFT", self.DurationEditBox, "BOTTOMLEFT", -6, -8);
		else
			self.DisableCheckbox:SetPoint("TOPLEFT", self.AuraEditBox, "BOTTOMLEFT", -6, -8);
		end
	end

	self.DurationHint:ClearAllPoints();
	self.DurationHint:SetPoint("TOPLEFT", self.DurationDropdown, "BOTTOMLEFT", 0, -4);
	self.DurationHint:SetPoint("RIGHT", self, "RIGHT", -16, 0);
	self.ProfileLabel:ClearAllPoints();
	self.ProfileLabel:SetPoint("TOPLEFT", self.DurationHint, "BOTTOMLEFT", 0, -14);

	local premade = self:GetPremadeDuration();
	if custom or premade then
		self.DurationHint:SetText("[PH] Shows a timer each time you successfully cast this spell instead of tracking an aura.");
	else
		self.DurationHint:SetText("[PH] Track the aura duration.");
	end

	self:RefreshTotemSlotUI();
end

function AuraCustomizationFrameMixin:IsTotemEntry()
	local entry = self.entry;
	if not entry or entry.itemID then return false; end
	return entry.categoryKey == TOTEM_CATEGORY_KEY or (entry.dbEntry ~= nil and entry.dbEntry.totem == true);
end

function AuraCustomizationFrameMixin:GetTotemSlot()
	local dbEntry = self.entry and self.entry.dbEntry;
	local slot = dbEntry and tonumber(dbEntry.totemslot);
	if slot and TOTEM_SLOT_NAMES[slot] then
		return slot;
	end
	return nil;
end

function AuraCustomizationFrameMixin:SetTotemSlot(slot)
	if self.suppressEvents or not self.entry then return; end
	local dbEntry = self:EnsureDBEntry();
	if not dbEntry then return; end
	dbEntry.totemslot = slot; -- nil = automatic
	self:RefreshTotemSlotUI();
	if AuraDataAddon.RefreshContainers then
		AuraDataAddon.RefreshContainers();
	end
	if self.owner then
		self.owner:Refresh();
	end
end

function AuraCustomizationFrameMixin:RefreshTotemSlotUI()
	if not self.TotemSlotDropdown then return; end

	local available = self:IsTotemEntry();
	self.TotemSlotLabel:SetShown(available);
	self.TotemSlotDropdown:SetShown(available);
	self.TotemSlotHint:SetShown(available);

	self.ProfileLabel:ClearAllPoints();
	if available then
		local slot = self:GetTotemSlot();
		self.TotemSlotDropdown:SetDefaultText(slot and TOTEM_SLOT_NAMES[slot] or AUTO_TOTEM_SLOT_TEXT);
		self.TotemSlotDropdown:GenerateMenu();
		self.ProfileLabel:SetPoint("TOPLEFT", self.TotemSlotHint, "BOTTOMLEFT", 0, -14);
	elseif self.DurationHint:IsShown() then
		self.ProfileLabel:SetPoint("TOPLEFT", self.DurationHint, "BOTTOMLEFT", 0, -14);
	else
		self.ProfileLabel:SetPoint("TOPLEFT", self.DisableCheckbox, "BOTTOMLEFT", 6, -12);
	end

	self:RefreshSoundUI();
end

function AuraCustomizationFrameMixin:SetCustomDuration(seconds)
	if self.suppressEvents or not self.entry then return; end

	local dbEntry = self:EnsureDBEntry();
	if not dbEntry then return; end

	dbEntry.customDuration = seconds;
	self:RefreshDurationUI();

	if self.owner then
		self.owner:Refresh();
	end
end

function AuraCustomizationFrameMixin:OnDurationEditBoxChanged()
	if self.suppressEvents or not self.entry then return; end

	local value = tonumber(self.DurationEditBox:GetText());
	if value and value > 0 then
		value = math.min(value, MAX_CUSTOM_DURATION);
		if value ~= self:GetCustomDuration() then
			self:SetCustomDuration(value);
		else
			self:RefreshDurationUI();
		end
	else
		self:RefreshDurationUI();
	end
end

local function CreateCustomizationFrame(parent)
	local customizationFrame = CreateFrame("Frame", "ActionAuraCustomizationFrame", parent, "DialogBorderTemplate");
	customizationFrame:SetPoint("TOPLEFT", parent, "TOPRIGHT", CUSTOMIZATION_FRAME_GAP, 0);
	customizationFrame:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", CUSTOMIZATION_FRAME_GAP+CUSTOMIZATION_FRAME_WIDTH, 0);
	customizationFrame:SetFrameStrata(parent:GetFrameStrata());
	Mixin(customizationFrame, AuraCustomizationFrameMixin);
	customizationFrame.owner = parent;

	local closeButton = CreateFrame("Button", nil, customizationFrame, "UIPanelCloseButton");
	closeButton:SetPoint("TOPRIGHT", customizationFrame, "TOPRIGHT", 0, 0);
	closeButton:SetScript("OnClick", function()
		parent:ClearSelection();
	end);

	local icon = customizationFrame:CreateTexture(nil, "ARTWORK");
	icon:SetSize(CUSTOMIZATION_ICON_SIZE, CUSTOMIZATION_ICON_SIZE);
	icon:SetPoint("TOPLEFT", customizationFrame, "TOPLEFT", 16, -16);
	customizationFrame.Icon = icon;

	local name = customizationFrame:CreateFontString(nil, "ARTWORK", "GameFontNormal");
	name:SetPoint("TOPLEFT", icon, "TOPRIGHT", 8, -2);
	name:SetPoint("RIGHT", customizationFrame, "RIGHT", -32, 0);
	name:SetJustifyH("LEFT");
	customizationFrame.Name = name;

	local rankLabel = customizationFrame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
	rankLabel:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -2);
	rankLabel:SetPoint("RIGHT", customizationFrame, "RIGHT", -32, 0);
	rankLabel:SetJustifyH("LEFT");
	customizationFrame.RankLabel = rankLabel;

	local actionLabel = customizationFrame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
	actionLabel:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -16);
	actionLabel:SetPoint("RIGHT", customizationFrame, "RIGHT", -16, 0);
	actionLabel:SetJustifyH("LEFT");
	actionLabel:SetText("[PH] Targeted Action: None");
	customizationFrame.ActionLabel = actionLabel;

	local actionEditBox = CreateFrame("EditBox", nil, customizationFrame, "InputBoxTemplate");
	actionEditBox:SetSize(CUSTOMIZATION_FRAME_WIDTH - 40, 20);
	actionEditBox:SetPoint("TOPLEFT", actionLabel, "BOTTOMLEFT", 6, -6);
	actionEditBox:SetAutoFocus(false);
	actionEditBox:SetScript("OnEnterPressed", function(eb)
		customizationFrame:OnActionEditBoxChanged();
		eb:ClearFocus();
	end);
	actionEditBox:SetScript("OnEditFocusLost", function(eb)
		customizationFrame:OnActionEditBoxChanged();
	end);
	actionEditBox:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
		GameTooltip:SetText("[PH] Helpful tip here.", 1, 1, 1, 1, true);
		GameTooltip:Show();
	end);
	actionEditBox:SetScript("OnLeave", function(self)
		GameTooltip:Hide();
	end);
	customizationFrame.ActionEditBox = actionEditBox;

	local auraListBtn = CreateFrame("Button", nil, customizationFrame);
	auraListBtn:SetSize(20, 20);
	auraListBtn:SetPoint("TOPLEFT", actionEditBox, "BOTTOMLEFT", 0, -14);
	auraListBtn:SetNormalAtlas("dressingroom-button-appearancelist-up");
	auraListBtn:SetPushedAtlas("dressingroom-button-appearancelist-down");
	auraListBtn:SetScript("OnClick", function()
		local lf = customizationFrame.AuraListFrame;
		lf:SetShown(not lf:IsShown());
		if lf:IsShown() then
			lf:UpdateList(customizationFrame.entry);
		end
	end);
	customizationFrame.AuraListBtn = auraListBtn;

	local auraLabel = customizationFrame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
	auraLabel:SetPoint("LEFT", auraListBtn, "RIGHT", 4, 0);
	auraLabel:SetPoint("RIGHT", customizationFrame, "RIGHT", -16, 0);
	auraLabel:SetJustifyH("LEFT");
	auraLabel:SetText("[PH] Tracked Auras (0)");
	customizationFrame.AuraLabel = auraLabel;

	local auraListFrame = CreateFrame("Frame", "ActionAuraListFrame", customizationFrame);
	auraListFrame:SetSize(240, 300);
	auraListFrame:SetPoint("TOPLEFT", auraListBtn, "TOPRIGHT", 0, 0);
	auraListFrame:SetFrameLevel(15);
	auraListFrame:Hide();

	local listBgBlack = auraListFrame:CreateTexture(nil, "BACKGROUND");
	listBgBlack:SetPoint("TOPLEFT", 6, -2);
	listBgBlack:SetPoint("BOTTOMRIGHT", -2, 4);
	listBgBlack:SetColorTexture(0, 0, 0, 0.8);

	local listBgTex = auraListFrame:CreateTexture(nil, "BORDER");
	listBgTex:SetAllPoints();
	listBgTex:SetAtlas("dressingroom-sideframe");

	local listEditBox = CreateFrame("EditBox", nil, auraListFrame, "InputBoxTemplate");
	listEditBox:SetSize(200, 20);
	listEditBox:SetPoint("TOPLEFT", auraListFrame, "TOPLEFT", 16, -20);
	listEditBox:SetAutoFocus(false);
	listEditBox:SetScript("OnEnterPressed", function(eb)
		local newAuraID = tonumber(eb:GetText()) or 0;
		customizationFrame:AddAuraByID(newAuraID);
		eb:SetText("");
		eb:ClearFocus();
	end);
	listEditBox:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
		GameTooltip:SetText("[PH] Type an Aura Spell ID to add it to the list.", 1, 1, 1, 1, true);
		GameTooltip:Show();
	end);
	listEditBox:SetScript("OnLeave", function(self)
		GameTooltip:Hide();
	end);
	auraListFrame.AddAuraEditBox = listEditBox;

	local listScrollFrame = CreateFrame("ScrollFrame", nil, auraListFrame);
	listScrollFrame:SetPoint("TOPLEFT", 10, -38);
	listScrollFrame:SetPoint("BOTTOMRIGHT", -26, 7);

	local listScrollChild = CreateFrame("Frame", nil, listScrollFrame);
	listScrollChild:SetSize(1, 1);
	listScrollFrame:SetScrollChild(listScrollChild);
	
	local listScrollBar = CreateFrame("EventFrame", nil, auraListFrame, "MinimalScrollBar");
	listScrollBar:SetPoint("TOPRIGHT", auraListFrame, "TOPRIGHT", -10, -15);
	listScrollBar:SetPoint("BOTTOMRIGHT", auraListFrame, "BOTTOMRIGHT", -10, 10);
	ScrollUtil.InitScrollFrameWithScrollBar(listScrollFrame, listScrollBar);
	
	auraListFrame.ScrollChild = listScrollChild;
	auraListFrame.rows = {};

	function auraListFrame:UpdateList(entry)
		for _, row in ipairs(self.rows) do
			row:Hide();
		end
		
		if not entry or not entry.auras then return end
		
		local yOffset = 0;
		for i, auraID in ipairs(entry.auras) do
			local row = self.rows[i];
			if not row then
				row = CreateFrame("Frame", nil, self.ScrollChild);
				row:SetSize(200, 24);
				row:EnableMouse(true);
				
				local delBtn = CreateFrame("Button", nil, row);
				delBtn:SetSize(11, 11);
				delBtn:SetPoint("LEFT", 0, 0);
				delBtn:SetNormalAtlas("common-search-clearbutton");
				delBtn:SetPushedAtlas("common-search-clearbutton");
				
				local icon = row:CreateTexture(nil, "ARTWORK");
				icon:SetSize(16, 16);
				icon:SetPoint("LEFT", delBtn, "RIGHT", 4, 0);

				local text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight");
				text:SetPoint("LEFT", icon, "RIGHT", 4, 0);
				text:SetPoint("RIGHT", row, "RIGHT", 0, 0);
				text:SetJustifyH("LEFT");
				
				row.delBtn = delBtn;
				row.icon = icon;
				row.text = text;
				self.rows[i] = row;
			end
			
			local spellName, spellIcon = GetSpellDisplayInfo(auraID);
			row.icon:SetTexture(spellIcon or 134400);
			row.text:SetText(spellName and string.format("%s (%d)", spellName, auraID) or tostring(auraID));

			row:SetScript("OnEnter", function(selfRow)
				if type(auraID) == "number" and auraID > 0 then
					GameTooltip:SetOwner(selfRow, "ANCHOR_RIGHT");
					GameTooltip:SetSpellByID(auraID);
					GameTooltip:Show();
				elseif spellName then
					GameTooltip:SetOwner(selfRow, "ANCHOR_RIGHT");
					GameTooltip:SetText(spellName, 1, 1, 1);
					GameTooltip:Show();
				end
			end);
			row:SetScript("OnLeave", function()
				GameTooltip:Hide();
			end);
			
			row.delBtn:SetScript("OnClick", function()
				table.remove(entry.auras, i);
				
				if entry.dbEntry then
					entry.dbEntry.auras = entry.auras;
				end

				PlaySound(13828);
				
				self:UpdateList(entry);
				customizationFrame:SetEntry(entry);
				if customizationFrame.owner then
					customizationFrame.owner:Refresh();
				end
			end);
			
			row:SetPoint("TOPLEFT", 0, -yOffset);
			row:Show();
			yOffset = yOffset + 26;
		end
		self.ScrollChild:SetHeight(math.max(yOffset, 1));
	end

	customizationFrame.AuraListFrame = auraListFrame;

	local auraEditBox = CreateFrame("EditBox", nil, customizationFrame, "InputBoxTemplate");
	auraEditBox:SetSize(CUSTOMIZATION_FRAME_WIDTH - 40, 20);
	auraEditBox:SetPoint("TOPLEFT", auraListBtn, "BOTTOMLEFT", 0, -4);
	auraEditBox:SetAutoFocus(false);
	auraEditBox:SetScript("OnEnterPressed", function(eb)
		customizationFrame:OnAuraEditBoxChanged();
	end);
	auraEditBox:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
		GameTooltip:SetText("[PH] Type an Aura Spell ID separated by commas to add it to the list.", 1, 1, 1, 1, true);
		GameTooltip:Show();
	end);
	auraEditBox:SetScript("OnLeave", function(self)
		GameTooltip:Hide();
	end);
	customizationFrame.AuraEditBox = auraEditBox;

	local disableCheckbox = CreateFrame("CheckButton", nil, customizationFrame, "UICheckButtonTemplate");
	disableCheckbox:SetSize(24, 24);
	disableCheckbox:SetPoint("TOPLEFT", auraEditBox, "BOTTOMLEFT", -6, -8);
	
	disableCheckbox.Text = disableCheckbox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
	disableCheckbox.Text:SetPoint("LEFT", disableCheckbox, "RIGHT", 4, 0);
	disableCheckbox.Text:SetText("[PH] Disable Tracking");
	
	disableCheckbox:SetScript("OnClick", function(self)
		if customizationFrame.suppressEvents or not customizationFrame.entry then return end
		local isChecked = self:GetChecked();
		customizationFrame.entry.disabled = isChecked;

		local entry = customizationFrame.entry;
		if entry.dbEntry then
			entry.dbEntry.disabled = isChecked;
		end

		if customizationFrame.owner then
			customizationFrame.owner:Refresh();
		end
	end);
	customizationFrame.DisableCheckbox = disableCheckbox;

	local durationLabel = customizationFrame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
	durationLabel:SetPoint("TOPLEFT", disableCheckbox, "BOTTOMLEFT", 6, -12);
	durationLabel:SetText("[PH] Timer Duration");
	customizationFrame.DurationLabel = durationLabel;

	local durationDropdown = CreateFrame("DropdownButton", nil, customizationFrame, "WowStyle1DropdownTemplate");
	durationDropdown:SetPoint("TOPLEFT", durationLabel, "BOTTOMLEFT", 0, -4);
	durationDropdown:SetWidth(CUSTOMIZATION_FRAME_WIDTH - 50);
	durationDropdown:SetDefaultText(DEFAULT_DURATION_TEXT);
	customizationFrame.DurationDropdown = durationDropdown;

	durationDropdown:SetupMenu(function(dropdown, rootDescription)
		local currentEntry = customizationFrame.entry;
		local isTotemEntry = currentEntry and (currentEntry.categoryKey == TOTEM_CATEGORY_KEY
			or (currentEntry.dbEntry and currentEntry.dbEntry.totem == true));
		if not isTotemEntry then
			rootDescription:CreateRadio(DEFAULT_DURATION_TEXT,
				function() return not customizationFrame:IsCustomDurationSelected(); end,
				function()
					local dbEntry = customizationFrame:EnsureDBEntry();
					if dbEntry then
						dbEntry.customDuration = false;
					end
					customizationFrame:RefreshDurationUI();
					if customizationFrame.owner then
						customizationFrame.owner:Refresh();
					end
				end
			);
		end
		rootDescription:CreateRadio(CUSTOM_DURATION_TEXT,
			function() return customizationFrame:IsCustomDurationSelected(); end,
			function()
				local dbEntry = customizationFrame:EnsureDBEntry();
				if dbEntry then
					if dbEntry.customDuration == nil or dbEntry.customDuration == false then
						dbEntry.customDuration = customizationFrame:GetPremadeDuration() or FALLBACK_CUSTOM_DURATION;
					end
				end
				customizationFrame:RefreshDurationUI();
				if customizationFrame.owner then customizationFrame.owner:Refresh(); end
			end
		);
	end);

	local durationEditBox = CreateFrame("EditBox", nil, customizationFrame, "InputBoxTemplate");
	durationEditBox:SetSize(80, 20);
	durationEditBox:SetPoint("TOPLEFT", actionEditBox, "BOTTOMLEFT", 0, -14);
	durationEditBox:SetAutoFocus(false);
	durationEditBox:SetMaxLetters(7);
	durationEditBox:SetScript("OnEnterPressed", function(eb)
		customizationFrame:OnDurationEditBoxChanged();
		eb:ClearFocus();
	end);
	durationEditBox:SetScript("OnEditFocusLost", function()
		customizationFrame:OnDurationEditBoxChanged();
	end);
	durationEditBox:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
		GameTooltip:SetText("[PH] Timer length in seconds.", 1, 1, 1, 1, true);
		GameTooltip:Show();
	end);
	durationEditBox:SetScript("OnLeave", function()
		GameTooltip:Hide();
	end);
	durationEditBox:Hide();
	customizationFrame.DurationEditBox = durationEditBox;

	local durationUnit = customizationFrame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
	durationUnit:SetPoint("LEFT", durationEditBox, "RIGHT", 6, 0);
	durationUnit:SetText("[PH] seconds");
	durationUnit:Hide();
	customizationFrame.DurationUnit = durationUnit;

	local durationHint = customizationFrame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall");
	durationHint:SetPoint("TOPLEFT", durationDropdown, "BOTTOMLEFT", 0, -4);
	durationHint:SetPoint("RIGHT", customizationFrame, "RIGHT", -16, 0);
	durationHint:SetJustifyH("LEFT");
	durationHint:SetWordWrap(true);
	customizationFrame.DurationHint = durationHint;

	local totemSlotLabel = customizationFrame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
	totemSlotLabel:SetPoint("TOPLEFT", durationHint, "BOTTOMLEFT", 0, -14);
	totemSlotLabel:SetText("[PH] Totem Slot");
	totemSlotLabel:Hide();
	customizationFrame.TotemSlotLabel = totemSlotLabel;

	local totemSlotDropdown = CreateFrame("DropdownButton", nil, customizationFrame, "WowStyle1DropdownTemplate");
	totemSlotDropdown:SetPoint("TOPLEFT", totemSlotLabel, "BOTTOMLEFT", 0, -4);
	totemSlotDropdown:SetWidth(CUSTOMIZATION_FRAME_WIDTH - 50);
	totemSlotDropdown:SetDefaultText(AUTO_TOTEM_SLOT_TEXT);
	totemSlotDropdown:Hide();
	customizationFrame.TotemSlotDropdown = totemSlotDropdown;

	totemSlotDropdown:SetupMenu(function(dropdown, rootDescription)
		rootDescription:CreateRadio(AUTO_TOTEM_SLOT_TEXT,
			function()
				return customizationFrame:GetTotemSlot() == nil;
			end,
			function()
				customizationFrame:SetTotemSlot(nil);
			end
		);
		rootDescription:CreateDivider();
		for slot = 1, 4 do
			rootDescription:CreateRadio(TOTEM_SLOT_NAMES[slot],
				function()
					return customizationFrame:GetTotemSlot() == slot;
				end,
				function()
					customizationFrame:SetTotemSlot(slot);
				end
			);
		end
	end);

	local totemSlotHint = customizationFrame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall");
	totemSlotHint:SetPoint("TOPLEFT", totemSlotDropdown, "BOTTOMLEFT", 0, -4);
	totemSlotHint:SetPoint("RIGHT", customizationFrame, "RIGHT", -16, 0);
	totemSlotHint:SetJustifyH("LEFT");
	totemSlotHint:SetWordWrap(true);
	totemSlotHint:SetText("[PH] Pins this totem to its element slot so multiple totems placed together are matched correctly.");
	totemSlotHint:Hide();
	customizationFrame.TotemSlotHint = totemSlotHint;

	local profileLabel = customizationFrame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
	profileLabel:SetPoint("TOPLEFT", durationHint, "BOTTOMLEFT", 0, -14);
	profileLabel:SetText("[PH] Appearance Profile");
	customizationFrame.ProfileLabel = profileLabel;

	local profileDropdown = CreateFrame("DropdownButton", nil, customizationFrame, "WowStyle1DropdownTemplate");
	profileDropdown:SetPoint("TOPLEFT", profileLabel, "BOTTOMLEFT", 0, -4);
	profileDropdown:SetWidth(CUSTOMIZATION_FRAME_WIDTH - 50);
	profileDropdown:SetDefaultText(USE_ACTIVE_PROFILE_TEXT);
	customizationFrame.ProfileDropdown = profileDropdown;

	profileDropdown:SetupMenu(function(dropdown, rootDescription)
		rootDescription:SetScrollMode(300);

		local function GetCurrent()
			return GetValidEntryProfile(customizationFrame.entry);
		end

		rootDescription:CreateRadio(USE_ACTIVE_PROFILE_TEXT,
			function() return GetCurrent() == nil; end,
			function() customizationFrame:SetEntryProfile(nil); end
		);
		rootDescription:CreateDivider();

		local names = AuraDataAddon.GetProfileNames and AuraDataAddon.GetProfileNames() or {};
		for _, name in ipairs(names) do
			rootDescription:CreateRadio(name,
				function() return GetCurrent() == name; end,
				function() customizationFrame:SetEntryProfile(name); end
			);
		end
	end);

	local profileHint = customizationFrame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall");
	profileHint:SetPoint("TOPLEFT", profileDropdown, "BOTTOMLEFT", 0, -4);
	profileHint:SetPoint("RIGHT", customizationFrame, "RIGHT", -16, 0);
	profileHint:SetJustifyH("LEFT");
	profileHint:SetWordWrap(true);
	profileHint:SetText("[PH] Overrides the active appearance profile for this entry only.");
	customizationFrame.ProfileHint = profileHint;

	local SOUND_DROPDOWN_WIDTH = math.floor((CUSTOMIZATION_FRAME_WIDTH - 50 - 10) / 2);

	local soundShownLabel = customizationFrame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
	soundShownLabel:SetPoint("TOPLEFT", profileHint, "BOTTOMLEFT", 0, -14);
	soundShownLabel:SetText("[PH] Sound When Shown");
	customizationFrame.SoundShownLabel = soundShownLabel;

	local soundShownDropdown = CreateFrame("DropdownButton", nil, customizationFrame, "WowStyle1DropdownTemplate");
	soundShownDropdown:SetPoint("TOPLEFT", soundShownLabel, "BOTTOMLEFT", 0, -4);
	soundShownDropdown:SetWidth(SOUND_DROPDOWN_WIDTH);
	customizationFrame.SoundShownDropdown = soundShownDropdown;

	local soundHiddenLabel = customizationFrame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
	soundHiddenLabel:SetPoint("TOPLEFT", soundShownLabel, "TOPLEFT", SOUND_DROPDOWN_WIDTH + 10, 0);
	soundHiddenLabel:SetText("[PH] Sound When Hidden");
	customizationFrame.SoundHiddenLabel = soundHiddenLabel;

	local soundHiddenDropdown = CreateFrame("DropdownButton", nil, customizationFrame, "WowStyle1DropdownTemplate");
	soundHiddenDropdown:SetPoint("TOPLEFT", soundHiddenLabel, "BOTTOMLEFT", 0, -4);
	soundHiddenDropdown:SetWidth(SOUND_DROPDOWN_WIDTH);
	customizationFrame.SoundHiddenDropdown = soundHiddenDropdown;

	local function SetupSoundDropdown(dropdown, field)
		dropdown:SetupMenu(function(_, rootDescription)
			rootDescription:SetScrollMode(300);
			AuraDataAddon.Sounds.PopulateMenu(rootDescription,
				function() return customizationFrame:GetEntrySound(field); end,
				function(value) customizationFrame:SetEntrySound(field, value); end
			);
		end);
	end
	SetupSoundDropdown(soundShownDropdown, "soundShown");
	SetupSoundDropdown(soundHiddenDropdown, "soundHidden");

	AuraDataAddon.RefreshEntryProfileUI = function()
		if customizationFrame:IsShown() and customizationFrame.entry then
			customizationFrame:RefreshProfileDropdown();
		end
	end;

	customizationFrame:Hide();
	return customizationFrame;
end

AuraSettingsFrameMixin = {};

local function IsEntryForThisClient(auraEntry)
	local isForeverEntry = type(auraEntry) == "table" and auraEntry.forever;

	if AuraDataAddon.IsForever then
		return isForeverEntry and true or false;
	end
	return not isForeverEntry;
end

local function IsEntryAllowedForPlayer(auraEntry)
	if not IsEntryForThisClient(auraEntry) then
		return false;
	end

	if type(auraEntry) ~= "table" then
		return true;
	end

	if auraEntry.classes then
		local _, _, classID = UnitClass("player");
		local allowed = false;
		for _, allowedClassID in ipairs(auraEntry.classes) do
			if allowedClassID == classID then
				allowed = true;
				break;
			end
		end
		if not allowed then
			return false;
		end
	end

	if auraEntry.races then
		local _, _, raceID = UnitRace("player");
		local allowed = false;
		for _, allowedRaceID in ipairs(auraEntry.races) do
			if allowedRaceID == raceID then
				allowed = true;
				break;
			end
		end
		if not allowed then
			return false;
		end
	end

	return true;
end

local function GetItemAuraList(auraSpellIDs)
	if type(auraSpellIDs) ~= "table" then
		return { auraSpellIDs };
	end
	return auraSpellIDs.auras or auraSpellIDs;
end

function AuraSettingsFrameMixin:BuildCategoryData()
	local selfBuffs, targetDebuffs, totems, items, other = {}, {}, {}, {}, {};
	local spellData = AuraDataAddon.spellData or {};

	local highestRanks = {};
	if self.filterHighestRank then
		for _, wrapper in ipairs(spellData) do
			if type(wrapper) == "table" then
				for actionSpellID, auraEntry in pairs(wrapper) do
					if type(auraEntry) == "table" and not auraEntry.isCustom and IsEntryAllowedForPlayer(auraEntry) then
						if auraEntry.basespell and auraEntry.rank then
							local isLearned = not self.filterLearned or C_SpellBook.IsSpellKnown(actionSpellID);
							if isLearned then
								highestRanks[auraEntry.basespell] = math.max(highestRanks[auraEntry.basespell] or 0, auraEntry.rank);
							end
						end
					end
				end
			end
		end
	end

	local otherHighestRanks = {};
	if self.filterHighestRank then
		for _, wrapper in ipairs(spellData) do
			if type(wrapper) == "table" then
				for _, auraEntry in pairs(wrapper) do
					if type(auraEntry) == "table" and not auraEntry.isCustom and IsEntryForThisClient(auraEntry) and not IsEntryAllowedForPlayer(auraEntry) and auraEntry.basespell and auraEntry.rank then
						otherHighestRanks[auraEntry.basespell] = math.max(otherHighestRanks[auraEntry.basespell] or 0, auraEntry.rank);
					end
				end
			end
		end
	end

	for _, wrapper in ipairs(spellData) do
		if type(wrapper) == "table" then
			for actionSpellID, auraEntry in pairs(wrapper) do
				local isCustom = type(auraEntry) == "table" and auraEntry.isCustom;
				local isOther = not isCustom and not IsEntryAllowedForPlayer(auraEntry) and IsEntryForThisClient(auraEntry);
				if isCustom or isOther or IsEntryAllowedForPlayer(auraEntry) then
					local passesFilter = true;

					if isOther then
						if self.filterHighestRank and type(auraEntry) == "table" and auraEntry.basespell and auraEntry.rank then
							if auraEntry.rank < (otherHighestRanks[auraEntry.basespell] or 0) then
								passesFilter = false;
							end
						end
					end

					if not isCustom and not isOther and type(auraEntry) == "table" then
						if self.filterLearned and not C_SpellBook.IsSpellKnown(actionSpellID) then
							passesFilter = false;
						end

						if passesFilter and self.filterHighestRank and auraEntry.basespell and auraEntry.rank then
							if auraEntry.rank < (highestRanks[auraEntry.basespell] or 0) then
								passesFilter = false;
							end
						end
					end

					if passesFilter then
						local isTargetUnit = (type(auraEntry) == "table") and (auraEntry.unit == "target");
						local auraSpellIDs = (type(auraEntry) == "table") and (auraEntry.auras or {}) or { auraEntry };
						local primaryAuraID = auraSpellIDs[1] or 0;

						local name, icon = GetSpellDisplayInfo(actionSpellID);
						local auraName = GetSpellDisplayInfo(primaryAuraID);

						local isTotem = (type(auraEntry) == "table") and (auraEntry.totem == true);
						local categoryKey = isTotem and TOTEM_CATEGORY_KEY or (isTargetUnit and "targetDebuffs" or "selfBuffs");
						if isOther then
							categoryKey = OTHER_CATEGORY_KEY;
						end
						local disabled = (type(auraEntry) == "table" and auraEntry.disabled) or false;
						local entry = {
							spellID = actionSpellID,
							name = name or (type(actionSpellID) == "number" and string.format("[PH] Spell #%d", actionSpellID) or "[PH] New Spell"),
							icon = icon or 134400,
							auras = auraSpellIDs,
							auraID = primaryAuraID,
							auraName = auraName or (primaryAuraID > 0 and string.format("[PH] Aura #%d", primaryAuraID) or "[PH] New Aura"),
							isCustom = isCustom,
							categoryKey = categoryKey,
							disabled = disabled,
							rank = (type(auraEntry) == "table" and auraEntry.rank) or 0,
							dbEntry = type(auraEntry) == "table" and auraEntry or nil,
							wrapper = wrapper,
						};
						if isOther then
							table.insert(other, entry);
						elseif isTotem then
							table.insert(totems, entry);
						else
							table.insert(isTargetUnit and targetDebuffs or selfBuffs, entry);
						end
					end
				end
			end
		end
	end



	local itemData = AuraDataAddon.itemData or {};
	for _, wrapper in ipairs(itemData) do
		if type(wrapper) == "table" then
			for itemID, auraEntry in pairs(wrapper) do
				local isCustom = type(auraEntry) == "table" and auraEntry.isCustom;
				local isOther = not isCustom and not IsEntryAllowedForPlayer(auraEntry) and IsEntryForThisClient(auraEntry);
				if isCustom or isOther or IsEntryAllowedForPlayer(auraEntry) then
					local auraList = GetItemAuraList(auraEntry);
					local primaryAuraID = auraList[1] or 0;
					local auraName = GetSpellDisplayInfo(primaryAuraID);

					local itemName = C_Item.GetItemNameByID(itemID);
					local itemIcon = C_Item.GetItemIconByID(itemID);
					if not itemName and type(itemID) == "number" and itemID > 0 then
						RequestItemData(itemID);
					end

					local disabled = (type(auraEntry) == "table" and auraEntry.disabled) or false;
					table.insert(isOther and other or items, {
						itemID = itemID,
						name = itemName or (type(itemID) == "number" and string.format("[PH] Item #%d", itemID) or "[PH] New Item"),
						icon = itemIcon or 134400,
						auras = auraList,
						auraID = primaryAuraID,
						auraName = auraName or (primaryAuraID > 0 and string.format("[PH] Aura #%d", primaryAuraID) or "[PH] New Aura"),
						isCustom = isCustom,
						categoryKey = isOther and OTHER_CATEGORY_KEY or "items",
						disabled = disabled,
						dbEntry = type(auraEntry) == "table" and auraEntry or nil,
						wrapper = wrapper,
					});
				end
			end
		end
	end

	local function SortEntries(a, b)
		local aDisabled = a.disabled or false;
		local bDisabled = b.disabled or false;

		if aDisabled ~= bDisabled then
			return not aDisabled;
		end

		local aCustom = a.isCustom or false;
		local bCustom = b.isCustom or false;
		if aCustom ~= bCustom then
			return aCustom;
		end

		local nameA = a.name or "";
		local nameB = b.name or "";
		if nameA == nameB then
			return (a.rank or 0) < (b.rank or 0);
		end
		return nameA < nameB;
	end

	table.sort(selfBuffs, SortEntries);
	table.sort(targetDebuffs, SortEntries);
	table.sort(totems, SortEntries);
	table.sort(items, SortEntries);
	table.sort(other, SortEntries);

	return {
		{ key = "selfBuffs", title = "[PH] Self Buffs", entries = selfBuffs },
		{ key = "targetDebuffs", title = "[PH] Target Debuffs", entries = targetDebuffs },
		{ key = TOTEM_CATEGORY_KEY, title = "[PH] Totems", entries = totems },
		{ key = "items", title = "[PH] Items", entries = items },
		{ key = OTHER_CATEGORY_KEY, title = "[PH] Other", entries = other },
	};
end

function AuraSettingsFrameMixin:AddNewEntry(categoryKey)
	for _, category in ipairs(self.categories) do
		if category.key == categoryKey then
			for _, button in ipairs(category.buttons) do
				local bEntry = button.entry;
				if bEntry and not bEntry.isNewButton then
					local actionID = bEntry.spellID or bEntry.itemID;
					if type(actionID) == "string" and (bEntry.auraID == nil or bEntry.auraID == 0) then
						self:SelectButton(button);
						return;
					end
				end
			end
		end
	end

	self.nextCustomID = (self.nextCustomID or 0) + 1;
	local newID = "custom_" .. self.nextCustomID;

	if categoryKey == "items" then
		table.insert(AuraDataAddon.itemData, { [newID] = { auras = { 0 }, isCustom = true } });
	else
		table.insert(AuraDataAddon.spellData, { [newID] = CreateCustomSpellEntry(categoryKey, 0) });
	end

	PlaySoundFile(567487); -- soundkit not in forever

	self:Refresh();

	for _, category in ipairs(self.categories) do
		if category.key == categoryKey then
			for _, button in ipairs(category.buttons) do
				local bEntry = button.entry;
				if bEntry and not bEntry.isNewButton then
					if (bEntry.spellID == newID) or (bEntry.itemID == newID) then
						self:SelectButton(button);
						break;
					end
				end
			end
		end
	end
end

function AuraSettingsFrameMixin:DeleteEntry(entry)
	if not entry then
		return;
	end

	if entry.wrapper then
		local list = entry.itemID and AuraDataAddon.itemData or AuraDataAddon.spellData;
		for i, wrapper in ipairs(list or {}) do
			if wrapper == entry.wrapper then
				table.remove(list, i);
				break;
			end
		end
	elseif entry.itemID then
		for i, wrapper in ipairs(AuraDataAddon.itemData or {}) do
			if wrapper[entry.itemID] then
				table.remove(AuraDataAddon.itemData, i);
				break;
			end
		end
	elseif entry.spellID then
		for i, wrapper in ipairs(AuraDataAddon.spellData or {}) do
			if wrapper[entry.spellID] then
				table.remove(AuraDataAddon.spellData, i);
				break;
			end
		end
	end

	PlaySoundFile(567410); -- soundkit not in forever

	if self.selectedButton and self.selectedButton.entry then
		local selEntry = self.selectedButton.entry;
		local same;
		if entry.wrapper then
			same = (selEntry.wrapper == entry.wrapper);
		elseif entry.dbEntry then
			same = (selEntry.dbEntry == entry.dbEntry);
		else
			same = (entry.itemID and selEntry.itemID == entry.itemID) or (entry.spellID and selEntry.spellID == entry.spellID);
		end
		if same then
			self:ClearSelection();
		end
	end

	self:Refresh();
end

function AuraSettingsFrameMixin:OnLoad()
	self.TitleContainer.TitleText:SetText("[PH] ActionAuras Settings");
	self.PortraitContainer.portrait:SetTexture("Interface\\AddOns\\ActionAuras\\Texture\\ActionAurasIcon_Small.png");

	self.ScrollFrame:SetScript("OnSizeChanged", function(scrollFrame, width)
		scrollFrame.ScrollChild:SetWidth(width);
	end);

	self.categories = {};
	for _, categoryDef in ipairs(self:BuildCategoryData()) do
		local category = CreateCategoryFrame(self.ScrollFrame.ScrollChild);
		category.key = categoryDef.key;
		local isOther = categoryDef.key == OTHER_CATEGORY_KEY;
		category:Init(self, categoryDef.title, isOther, isOther);
		table.insert(self.categories, category);
	end

	tinsert(UISpecialFrames, "AuraSettingsFrame");
end

function AuraSettingsFrameMixin:OnShow()
	self:Refresh();
	PlaySound(166313);
end

function AuraSettingsFrameMixin:GetSelectedButton()
	return self.selectedButton;
end

function AuraSettingsFrameMixin:SelectButton(button)
	if self.selectedButton and self.selectedButton ~= button then
		self.selectedButton:SetSelected(false);
	end

	self.selectedButton = button;
	button:SetSelected(true);

	PlaySound(54130);

	self.CustomizationFrame:SetEntry(button.entry);
	self.CustomizationFrame:Show();
end

function AuraSettingsFrameMixin:ClearSelection()
	if self.selectedButton then
		self.selectedButton:SetSelected(false);
		self.selectedButton = nil;
		PlaySound(54131);
	end

	self.CustomizationFrame:Hide();
	if self.CustomizationFrame.AuraListFrame then
		self.CustomizationFrame.AuraListFrame:Hide();
	end
end

function AuraSettingsFrameMixin:Refresh()
	local selectedEntry = self.selectedButton and self.selectedButton.entry;

	local categoryData = self:BuildCategoryData();
	local byKey = {};
	for _, categoryDef in ipairs(categoryData) do
		byKey[categoryDef.key] = categoryDef.entries;
	end

	for _, category in ipairs(self.categories) do
		category:SetEntries(byKey[category.key] or {});
	end

	self:Layout();

	if selectedEntry then
		local found = false;
		for _, category in ipairs(self.categories) do
			for _, button in ipairs(category.buttons) do
				local e = button.entry;
				if e and not e.isNewButton then
					local isMatch = false;
					if selectedEntry.wrapper then
						isMatch = (e.wrapper == selectedEntry.wrapper);
					elseif selectedEntry.dbEntry then
						isMatch = (e.dbEntry == selectedEntry.dbEntry);
					elseif selectedEntry.itemID and e.itemID == selectedEntry.itemID then
						isMatch = true;
					elseif selectedEntry.spellID and e.spellID == selectedEntry.spellID then
						isMatch = true;
					end

					if isMatch then
						self:SelectButton(button);
						found = true;
						break;
					end
				end
			end
			if found then break; end
		end
		if not found then
			self:ClearSelection();
		end
	end
	
	if AuraDataAddon.RefreshContainers then
		AuraDataAddon.RefreshContainers();
	end
end

function AuraSettingsFrameMixin:Layout()
	local scrollChild = self.ScrollFrame.ScrollChild;
	local previous;
	local totalHeight = 0;

	for _, category in ipairs(self.categories) do
		category:ClearAllPoints();
		if previous then
			category:SetPoint("TOPLEFT", previous, "BOTTOMLEFT", 0, -SECTION_SPACING);
			category:SetPoint("TOPRIGHT", previous, "BOTTOMRIGHT", 0, -SECTION_SPACING);
		else
			category:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, 0);
			category:SetPoint("TOPRIGHT", scrollChild, "TOPRIGHT", 0, 0);
		end

		local sectionHeight = category:GetSectionHeight();
		category:SetHeight(sectionHeight);

		totalHeight = totalHeight + sectionHeight + SECTION_SPACING;
		previous = category;
	end

	scrollChild:SetHeight(math.max(totalHeight, 1));
end

AuraSettingsFrame = CreateFrame("Frame", "ActionAurasSettingsFrame", UIParent, "PortraitFrameTemplate");
AuraSettingsFrame:SetSize(410, 500);
--AuraSettingsFrame:SetPoint("CENTER");
AuraSettingsFrame:SetFrameStrata("HIGH");
AuraSettingsFrame:SetToplevel(true);
AuraSettingsFrame:SetClampedToScreen(true);
AuraSettingsFrame:Hide();
AuraDataAddon:RestoreFrameSettings(AuraSettingsFrame, "SettingsFrame");
tinsert(UISpecialFrames, "ActionAurasSettingsFrame");

Mixin(AuraSettingsFrame, AuraSettingsFrameMixin);

local meowButton = CreateFrame("Button", nil, AuraSettingsFrame);
meowButton:SetAllPoints(AuraSettingsFrame.PortraitContainer.portrait);

FrameUtil.SpecializeFrameWithMixins(meowButton, MeowFrameMixin);

meowButton:OnLoad();
meowButton:SetScript("OnClick", meowButton.OnClick);

local inset = CreateFrame("Frame", nil, AuraSettingsFrame, "InsetFrameTemplate");
inset:SetPoint("TOPLEFT", AuraSettingsFrame, "TOPLEFT", 8, -60);
inset:SetPoint("BOTTOMRIGHT", AuraSettingsFrame, "BOTTOMRIGHT", -8, 8);
AuraSettingsFrame.Inset = inset;

local scrollFrame = CreateFrame("ScrollFrame", nil, inset);
scrollFrame:SetPoint("TOPLEFT", inset, "TOPLEFT", 4, -4);
scrollFrame:SetPoint("BOTTOMRIGHT", inset, "BOTTOMRIGHT", -26, 4);
AuraSettingsFrame.ScrollFrame = scrollFrame;

local scrollChild = CreateFrame("Frame", nil, scrollFrame);
scrollChild:SetSize(1, 1);
scrollFrame:SetScrollChild(scrollChild);
scrollFrame.ScrollChild = scrollChild;

local scrollBar = CreateFrame("EventFrame", nil, AuraSettingsFrame, "MinimalScrollBar");
scrollBar:SetPoint("TOPRIGHT", inset, "TOPRIGHT", -6, -6);
scrollBar:SetPoint("BOTTOMRIGHT", inset, "BOTTOMRIGHT", -6, 6);
ScrollUtil.InitScrollFrameWithScrollBar(scrollFrame, scrollBar);
AuraSettingsFrame.ScrollBar = scrollBar;

AuraSettingsFrame.CustomizationFrame = CreateCustomizationFrame(AuraSettingsFrame);

local filterDropdown = CreateFrame("DropdownButton", nil, AuraSettingsFrame, "WowStyle1DropdownTemplate");
filterDropdown:SetPoint("TOPRIGHT", AuraSettingsFrame, "TOPRIGHT", -40, -32);
filterDropdown:SetDefaultText("[PH] Filters");

filterDropdown:SetupMenu(function(dropdown, rootDescription)
	rootDescription:CreateCheckbox("[PH] Learned Spells",
		function() return AuraSettingsFrame.filterLearned end,
		function()
			AuraSettingsFrame.filterLearned = not AuraSettingsFrame.filterLearned;
			AuraSettingsFrame:Refresh();
		end
	);

	rootDescription:CreateCheckbox("[PH] Highest Rank",
		function() return AuraSettingsFrame.filterHighestRank end,
		function()
			AuraSettingsFrame.filterHighestRank = not AuraSettingsFrame.filterHighestRank;
			AuraSettingsFrame:Refresh();
		end
	);

	rootDescription:CreateDivider();

	rootDescription:CreateButton("[PH] Restore Class Default Auras", function()
		StaticPopup_Show("ACTIONAURAS_RESTORE_CLASS_DEFAULTS");
	end);
end);

AuraSettingsFrame.FilterDropdown = filterDropdown;

AuraSettingsFrame:SetMovable(true);
AuraSettingsFrame:EnableMouse(true);
AuraSettingsFrame:RegisterForDrag("LeftButton");
AuraSettingsFrame:SetScript("OnDragStart", function(self)
	self:StopMovingOrSizing();
	if self:IsMovable() then
		self:StartMoving();
	end
end);
AuraSettingsFrame:SetScript("OnDragStop", function(self)
	self:StopMovingOrSizing();
	AuraDataAddon:SaveFramePosition(self, "SettingsFrame");
end);

if AuraSettingsFrame.TitleContainer then
	AuraSettingsFrame.TitleContainer:EnableMouse(true);
	AuraSettingsFrame.TitleContainer:RegisterForDrag("LeftButton");
	AuraSettingsFrame.TitleContainer:SetScript("OnDragStart", function(self)
		AuraSettingsFrame:StopMovingOrSizing();
		if AuraSettingsFrame:IsMovable() then
			AuraSettingsFrame:StartMoving();
		end
	end);
	AuraSettingsFrame.TitleContainer:SetScript("OnDragStop", function(self)
		AuraSettingsFrame:StopMovingOrSizing();
		AuraDataAddon:SaveFramePosition(AuraSettingsFrame, "SettingsFrame");
	end);

	AuraSettingsFrame.TitleContainer:SetScript("OnMouseUp", function(self, button)
		if button == "RightButton" then
			MenuUtil.CreateContextMenu(self, function(owner, rootDescription)
				rootDescription:CreateTitle("[PH] ActionAuras");

				local function IsLocked() return not AuraSettingsFrame:IsMovable() end
				local function ToggleLock()
					local locked = not AuraSettingsFrame:IsMovable();
					AuraSettingsFrame:SetMovable(locked);
					if AuraSettingsFrame.TitleContainer then
						AuraSettingsFrame.TitleContainer:SetMovable(locked);
					end
					AuraDataAddon:SaveFrameSetting("SettingsFrame", "locked", not locked);
				end

				rootDescription:CreateCheckbox("[PH] Lock Frame", IsLocked, ToggleLock);
				rootDescription:CreateButton("[PH] Reset Position", function()
					AuraSettingsFrame:ClearAllPoints();
					AuraSettingsFrame:SetPoint("CENTER");
					AuraDataAddon:SaveFramePosition(AuraSettingsFrame, "SettingsFrame");
				end);

				local submenu = rootDescription:CreateButton("[PH] UI Scale");
				local presets = {1.4, 1.2, 1.0, 0.8, 0.6};
				
				for _, scale in ipairs(presets) do
					local text = string.format("%d%%", scale * 100);
					submenu:CreateRadio(text, function() return math.abs(AuraSettingsFrame:GetScale() - scale) < 0.01 end, function()
						AuraSettingsFile = AuraSettingsFrame:SetScale(scale);
						AuraDataAddon:SaveFrameSetting("SettingsFrame", "scale", scale);
					end);
				end
			end);
		end
	end);
end

AuraSettingsFrame:SetScript("OnShow", AuraSettingsFrame.OnShow);
AuraSettingsFrame:SetScript("OnHide", function(self)
	self:ClearSelection();
	PlaySound(58158);
end);
AuraSettingsFrame:OnLoad();

local reopenAfterCombat = false;

local originalShow = AuraSettingsFrame.Show;
function AuraSettingsFrame:Show()
	if AreRestrictionsActive() then
		reopenAfterCombat = true;
		return;
	end
	originalShow(self);
end

function AuraSettingsFrame_Toggle()
	if AuraSettingsFrame:IsShown() then
		AuraSettingsFrame:Hide();
	else
		AuraSettingsFrame:Show();
	end
end

local LDB = LibStub and LibStub("LibDataBroker-1.1", true);
local LDBIcon = LibStub and LibStub("LibDBIcon-1.0", true);

local function SetupMinimapButton()
	if not LDB or not LDBIcon then
		return;
	end

	ActionAurasAccount_DB = ActionAurasAccount_DB or {};
	ActionAurasAccount_DB.minimap = ActionAurasAccount_DB.minimap or { hide = false };

	local launcher = LDB:NewDataObject("ActionAuras", {
		type = "launcher",
		text = "[PH] ActionAuras",
		icon = "Interface\\AddOns\\ActionAuras\\Texture\\ActionAurasIcon_Small.png",
		OnClick = function(_, button)
			if button == "LeftButton" then
				AuraSettingsFrame_Toggle();
			end
		end,
		OnTooltipShow = function(tooltip)
			tooltip:AddLine("[PH] ActionAuras");
			tooltip:AddLine("[PH] |cffffffffLeft-click|r to toggle settings", 0.8, 0.8, 0.8);
			tooltip:AddLine("[PH] |cffffffffDrag|r to move this button", 0.8, 0.8, 0.8);
		end,
	});

	LDBIcon:Register("ActionAuras", launcher, ActionAurasAccount_DB.minimap);
end

local minimapLoader = CreateFrame("Frame");
minimapLoader:RegisterEvent("ADDON_LOADED");
minimapLoader:SetScript("OnEvent", function(self, _, addonName)
	if addonName == AddonName then
		self:UnregisterEvent("ADDON_LOADED");
		SetupMinimapButton();
	end
end);

SLASH_ACTIONAURASSETTINGS1 = "/actionauras";
SLASH_ACTIONAURASSETTINGS2 = "/aa";
SlashCmdList["ACTIONAURASSETTINGS"] = function(msg)
	if msg and msg:lower():match("^%s*minimap%s*$") and LDBIcon and ActionAurasAccount_DB then
		local db = ActionAurasAccount_DB.minimap;
		db.hide = not db.hide;
		if db.hide then
			LDBIcon:Hide("ActionAuras");
			print("[PH] ActionAuras: Minimap button hidden. Type /aa minimap to show it again.");
		else
			LDBIcon:Show("ActionAuras");
			print("[PH] ActionAuras: Minimap button shown.");
		end
		return;
	end
	AuraSettingsFrame_Toggle();
end;

local itemLoadWatcher = CreateFrame("Frame");
itemLoadWatcher:RegisterEvent("ITEM_DATA_LOAD_RESULT");
local itemRefreshQueued = false;
itemLoadWatcher:SetScript("OnEvent", function(_, _, itemID, success)
	if not requestedItems[itemID] or not success then
		return;
	end
	if not (AuraSettingsFrame and AuraSettingsFrame:IsShown()) then
		return;
	end
	if not itemRefreshQueued then
		itemRefreshQueued = true;
		RunNextFrame(function()
			itemRefreshQueued = false;
			if AuraSettingsFrame and AuraSettingsFrame:IsShown() then
				AuraSettingsFrame:Refresh();
			end
		end);
	end
end);

--stuff explodes in combat, kinda expected, so just hide it away on combat start, re-open after if was open when it started
local combatLockdownWatcher = CreateFrame("Frame");
combatLockdownWatcher:RegisterEvent("PLAYER_REGEN_DISABLED");
combatLockdownWatcher:RegisterEvent("PLAYER_REGEN_ENABLED");
combatLockdownWatcher:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED");
combatLockdownWatcher:SetScript("OnEvent", function(self, event)
	if AreRestrictionsActive() then
		if AuraSettingsFrame and AuraSettingsFrame:IsShown() then
			reopenAfterCombat = true;
			AuraSettingsFrame:Hide();
		end

		if ColorPickerFrame and ColorPickerFrame:IsShown() then
			ColorPickerFrame:Hide();
		end
	else
		if reopenAfterCombat then
			reopenAfterCombat = false;
			if AuraSettingsFrame then
				AuraSettingsFrame:Show();
			end
		end
	end
end);