local AddonName, AuraDataAddon = ...;

local ICON_SIZE = 36;
local ICON_PADDING = 4;
local ICONS_PER_ROW = 7;
local SECTION_SPACING = 8;
local CONTENT_TOP_PADDING = 4;
local SELECTED_TEXTURE_ATLAS = "shop-gold-rim";
local SELECTED_TEXTURE_PADDING = 1;
local CUSTOMIZATION_FRAME_WIDTH = 220;
local CUSTOMIZATION_FRAME_GAP = 3;
local CUSTOMIZATION_ICON_SIZE = 32;

AuraSettingsListHeaderMixin = CreateFromMixins(ListHeaderMixin, ListHeaderVisualMixin);
AuraSettingsIconButtonMixin = {};

function AuraSettingsIconButtonMixin:OnLoad()
	self:RegisterForClicks("LeftButtonUp");
end

function AuraSettingsIconButtonMixin:SetEntry(entry)
	self.entry = entry;
	self.Icon:SetTexture(entry.icon);
end

function AuraSettingsIconButtonMixin:SetSelected(selected)
	self.selected = selected;
	self.SelectedTexture:SetShown(selected);
end

function AuraSettingsIconButtonMixin:IsSelected()
	return self.selected;
end

function AuraSettingsIconButtonMixin:OnClick()
	local entry = self.entry;
	if not entry then
		return;
	end

	if entry.itemID then
		print(string.format("[PH] ActionAuras: Item %s (%d)", entry.name, entry.itemID));
	else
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
	if entry.itemID then
		GameTooltip:SetItemByID(entry.itemID);
	elseif entry.spellID then
		GameTooltip:SetSpellByID(entry.spellID);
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

	Mixin(button, AuraSettingsIconButtonMixin);
	button:OnLoad();

	button:SetScript("OnClick", button.OnClick);
	button:SetScript("OnEnter", button.OnEnter);
	button:SetScript("OnLeave", button.OnLeave);

	return button;
end

AuraSettingsCategoryMixin = {};

function AuraSettingsCategoryMixin:Init(owner, titleBase)
	self.owner = owner;
	self.titleBase = titleBase;
	self.collapsed = false;
	self.buttons = {};
	
	self.Header:SetTitleColor(false, NORMAL_FONT_COLOR);
	self.Header:SetHeaderText(self.titleBase);
	self.Header:UpdateCollapsedState(self.collapsed);
	self.Header:SetClickHandler(function()
		self:SetCollapsed(not self.collapsed);
	end);

	self:SetEntries({});
end

function AuraSettingsCategoryMixin:SetEntries(entries)
	self.entries = entries;

	for _, button in ipairs(self.buttons) do
		if self.owner and self.owner:GetSelectedButton() == button then
			self.owner:ClearSelection();
		end
		button:Hide();
		button:SetParent(nil);
	end
	wipe(self.buttons);

	local column, row = 0, 0;
	for _, entry in ipairs(entries) do
		local button = CreateIconButton(self.Content, self.owner);
		button:SetEntry(entry);
		button:ClearAllPoints();
		local x = column * (ICON_SIZE + ICON_PADDING);
		local y = -row * (ICON_SIZE + ICON_PADDING);
		button:SetPoint("TOPLEFT", self.Content, "TOPLEFT", x, y);
		button:Show();
		table.insert(self.buttons, button);

		column = column + 1;
		if column >= ICONS_PER_ROW then
			column = 0;
			row = row + 1;
		end
	end

	local numRows = (#entries == 0) and 0 or (math.floor((#entries - 1) / ICONS_PER_ROW) + 1);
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

function AuraCustomizationFrameMixin:SetEntry(entry)
	self.entry = entry;
	if not entry then
		return;
	end

	self.Icon:SetTexture(entry.icon);
	self.Name:SetText(entry.name);
end

local function CreateCustomizationFrame(parent)
	local customizationFrame = CreateFrame("Frame", "ActionAuraCustomizationFrame", parent, "DialogBorderTemplate");
	customizationFrame:SetPoint("TOPLEFT", parent, "TOPRIGHT", CUSTOMIZATION_FRAME_GAP, 0);
	customizationFrame:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", CUSTOMIZATION_FRAME_GAP+CUSTOMIZATION_FRAME_WIDTH, 0);
	customizationFrame:SetFrameStrata(parent:GetFrameStrata());
	Mixin(customizationFrame, AuraCustomizationFrameMixin);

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
	name:SetPoint("LEFT", icon, "RIGHT", 8, 0);
	name:SetPoint("RIGHT", customizationFrame, "RIGHT", -32, 0);
	name:SetJustifyH("LEFT");
	customizationFrame.Name = name;

	customizationFrame:Hide();

	return customizationFrame;
end

AuraSettingsFrameMixin = {};

local function GetSpellDisplayInfo(spellID)
	if not spellID then
		return nil, nil;
	end
	local spellInfo = C_Spell.GetSpellInfo(spellID);
	if not spellInfo then
		return nil, nil;
	end
	return spellInfo.name, spellInfo.iconID;
end

local function GetItemAuraList(auraSpellIDs)
	if type(auraSpellIDs) ~= "table" then
		return { auraSpellIDs };
	end
	return auraSpellIDs.auras or auraSpellIDs;
end

function AuraSettingsFrameMixin:BuildCategoryData()
	local selfBuffs, targetDebuffs, items = {}, {}, {};

	local spellData = AuraDataAddon.spellData or {};
	for actionSpellID, auraEntry in pairs(spellData) do
		if C_SpellBook.IsSpellKnown(actionSpellID) then
			local isTargetUnit = (type(auraEntry) == "table") and (auraEntry.unit == "target");
			local auraSpellIDs = (type(auraEntry) == "table" and auraEntry.auras) or { auraEntry };
			local primaryAuraID = auraSpellIDs[1];

			local name, icon = GetSpellDisplayInfo(actionSpellID);
			local auraName = GetSpellDisplayInfo(primaryAuraID);

			local entry = {
				spellID = actionSpellID,
				name = name,
				icon = icon,
				auraID = primaryAuraID,
				auraName = auraName,
			};

			table.insert(isTargetUnit and targetDebuffs or selfBuffs, entry);
		end
	end

	local itemData = AuraDataAddon.itemData or {};
	for itemID, auraSpellIDs in pairs(itemData) do
		local auraList = GetItemAuraList(auraSpellIDs);
		local primaryAuraID = auraList[1];
		local auraName = GetSpellDisplayInfo(primaryAuraID);

		local itemName = C_Item.GetItemNameByID(itemID);
		local itemIcon = C_Item.GetItemIconByID(itemID);
		if not itemName then
			C_Item.RequestLoadItemDataByID(itemID);
		end

		table.insert(items, {
			itemID = itemID,
			name = itemName or string.format("Item #%d", itemID),
			icon = itemIcon,
			auraID = primaryAuraID,
			auraName = auraName,
		});
	end

	local function SortByName(a, b)
		return (a.name or "") < (b.name or "");
	end
	table.sort(selfBuffs, SortByName);
	table.sort(targetDebuffs, SortByName);
	table.sort(items, SortByName);

	return {
		{ key = "selfBuffs", title = "[PH] Self Buffs", entries = selfBuffs },
		{ key = "targetDebuffs", title = "[PH] Target Debuffs", entries = targetDebuffs },
		{ key = "items", title = "[PH] Items", entries = items },
	};
end

function AuraSettingsFrameMixin:OnLoad()
	self.TitleContainer.TitleText:SetText("[PH] ActionAuras Settings");
	self.PortraitContainer.portrait:SetTexture(237542);

	self.ScrollFrame:SetScript("OnSizeChanged", function(scrollFrame, width)
		scrollFrame.ScrollChild:SetWidth(width);
	end);

	self.categories = {};
	for _, categoryDef in ipairs(self:BuildCategoryData()) do
		local category = CreateCategoryFrame(self.ScrollFrame.ScrollChild);
		category:Init(self, categoryDef.title);
		category.key = categoryDef.key;
		table.insert(self.categories, category);
	end

	tinsert(UISpecialFrames, "AuraSettingsFrame");
end

function AuraSettingsFrameMixin:OnShow()
	self:Refresh();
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

	self.CustomizationFrame:SetEntry(button.entry);
	self.CustomizationFrame:Show();
end

function AuraSettingsFrameMixin:ClearSelection()
	if self.selectedButton then
		self.selectedButton:SetSelected(false);
		self.selectedButton = nil;
	end

	self.CustomizationFrame:Hide();
end

function AuraSettingsFrameMixin:Refresh()
	local categoryData = self:BuildCategoryData();
	local byKey = {};
	for _, categoryDef in ipairs(categoryData) do
		byKey[categoryDef.key] = categoryDef.entries;
	end

	for _, category in ipairs(self.categories) do
		category:SetEntries(byKey[category.key] or {});
	end

	self:Layout();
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

local AuraSettingsFrame = CreateFrame("Frame", "AuctionAuraSettingsFrame", UIParent, "PortraitFrameTemplate");
AuraSettingsFrame:SetSize(360, 480);
AuraSettingsFrame:SetPoint("CENTER");
AuraSettingsFrame:SetFrameStrata("HIGH");
AuraSettingsFrame:SetToplevel(true);
AuraSettingsFrame:Hide();

Mixin(AuraSettingsFrame, AuraSettingsFrameMixin);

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

AuraSettingsFrame.CustomizationFrame = CreateCustomizationFrame(AuraSettingsFrame);

AuraSettingsFrame:SetMovable(true);
AuraSettingsFrame:EnableMouse(true);
AuraSettingsFrame:RegisterForDrag("LeftButton");
AuraSettingsFrame:SetScript("OnDragStart", ClickToDragMixin.OnDragStart);
AuraSettingsFrame:SetScript("OnDragStop", ClickToDragMixin.OnDragStop);

AuraSettingsFrame:SetScript("OnShow", AuraSettingsFrame.OnShow);
AuraSettingsFrame:SetScript("OnHide", function(self)
	self:ClearSelection();
end);
AuraSettingsFrame:OnLoad();

function AuraSettingsFrame_Toggle()
	if AuraSettingsFrame:IsShown() then
		AuraSettingsFrame:Hide();
	else
		AuraSettingsFrame:Show();
	end
end

SLASH_ACTIONAURASSETTINGS1 = "/actionauras";
SLASH_ACTIONAURASSETTINGS2 = "/aa";
SlashCmdList["ACTIONAURASSETTINGS"] = AuraSettingsFrame_Toggle;

local itemLoadWatcher = CreateFrame("Frame");
itemLoadWatcher:RegisterEvent("ITEM_DATA_LOAD_RESULT");
itemLoadWatcher:SetScript("OnEvent", function(_, _, itemID, success)
	if success and AuraSettingsFrame and AuraSettingsFrame:IsShown() then
		AuraSettingsFrame:Refresh();
	end
end);