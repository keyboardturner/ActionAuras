local AddonName, AuraDataAddon = ...;

local ROW_HEIGHT = 30;
local ROW_ICON_SIZE = 22;
local TOOLTIP_PREVIEW_SIZE = 128;
local CUSTOM_KEY_PREFIX = "custom:";
local MAX_PATH_LENGTH = 260;
local UNKNOWN_ICON = 134400;

local HINT_TEXT = "[PH] Enter a texture file path or file ID, then press Enter.";
local EMPTY_TEXT = "[PH] No custom assets added yet.";
local ERROR_INVALID = "[PH] Invalid file path or file ID.";
local ERROR_DUPLICATE = "[PH] That asset is already in the list.";
local ERROR_UNKNOWN = "[PH] File not found. Files added while the game is running require a /reload.";

local API_VERSION = 1;
local EXTERNAL_KEY_PREFIX = "ext:";
local MAX_PATH_LENGTH = 260;

local API = {};
_G.ActionAurasAPI = API;
API.version = API_VERSION;

-- [key] = config
local externalConfigs = {};
local refreshQueued = false;

local function GetAssetList()
	ActionAuras_DB = ActionAuras_DB or {};
	if type(ActionAuras_DB.customAssets) ~= "table" then
		ActionAuras_DB.customAssets = {};
	end
	return ActionAuras_DB.customAssets;
end

local function GetAssetKey(asset)
	return CUSTOM_KEY_PREFIX .. tostring(asset):lower();
end

local function GetAssetName(asset)
	if type(asset) == "number" then
		return string.format("[PH] File ID %d", asset);
	end
	return asset:match("([^\\]+)$") or asset;
end

local function NormalizeAsset(text)
	text = strtrim(text or "");
	text = text:gsub('^"(.*)"$', "%1");
	text = strtrim(text);
	if text == "" then
		return nil;
	end

	local fileID = tonumber(text);
	if fileID then
		if fileID > 0 and fileID == math.floor(fileID) then
			return fileID;
		end
		return nil;
	end

	if #text > MAX_PATH_LENGTH or text:find("|", 1, true) then
		return nil;
	end

	return (text:gsub("/", "\\"));
end

local function IsDuplicateAsset(asset)
	local needle = tostring(asset):lower();
	for _, config in ipairs(AuraDataAddon.Cooldown_Textures) do
		if config.texture ~= nil and tostring(config.texture):lower() == needle then
			return true;
		end
	end
	return false;
end

local function RegisterTexture(asset)
	local key = GetAssetKey(asset);
	for _, config in ipairs(AuraDataAddon.Cooldown_Textures) do
		if config.key == key then
			return;
		end
	end
	table.insert(AuraDataAddon.Cooldown_Textures, {
		key = key,
		name = GetAssetName(asset),
		texture = asset,
		isCustom = true,
	});
end

local function UnregisterTexture(asset)
	local key = GetAssetKey(asset);
	local textures = AuraDataAddon.Cooldown_Textures;
	for i = #textures, 1, -1 do
		if textures[i].key == key then
			table.remove(textures, i);
		end
	end
end

local function LoadCustomTextures()
	local list = GetAssetList();
	for i = #list, 1, -1 do
		local asset = list[i];
		if type(asset) ~= "string" and type(asset) ~= "number" then
			table.remove(list, i);
		end
	end
	for _, asset in ipairs(list) do
		RegisterTexture(asset);
	end

	if AuraDataAddon.RefreshTexture then
		AuraDataAddon.RefreshTexture();
	end
end

function AuraDataAddon.AddCustomAsset(text)
	local asset = NormalizeAsset(text);
	if not asset then
		return false, ERROR_INVALID;
	end
	if IsDuplicateAsset(asset) then
		return false, ERROR_DUPLICATE;
	end
	if not C_UIFileAsset.IsKnownFile(asset) then
		return false, ERROR_UNKNOWN;
	end

	table.insert(GetAssetList(), asset);
	RegisterTexture(asset);

	if AuraDataAddon.RefreshAppearanceUI then
		AuraDataAddon.RefreshAppearanceUI();
	end
	return true, asset;
end

function AuraDataAddon.RemoveCustomAsset(index)
	local list = GetAssetList();
	local asset = list[index];
	if asset == nil then
		return;
	end

	table.remove(list, index);
	UnregisterTexture(asset);

	local key = GetAssetKey(asset);
	local fallback = (AuraDataAddon.Defaults and AuraDataAddon.Defaults.textureKey) or AuraDataAddon.Cooldown_Textures[1].key;
	local changed = false;

	if AuraDataAddon.textureKey == key then
		AuraDataAddon.textureKey = fallback;
		ActionAuras_DB.textureKey = fallback;
		changed = true;
	end

	if type(ActionAuras_DB.Profiles) == "table" then
		for _, profile in pairs(ActionAuras_DB.Profiles) do
			if type(profile) == "table" and profile.textureKey == key then
				profile.textureKey = fallback;
				changed = true;
			end
		end
	end

	if changed and AuraDataAddon.RefreshTexture then
		AuraDataAddon.RefreshTexture();
	end
	if AuraDataAddon.RefreshAppearanceUI then
		AuraDataAddon.RefreshAppearanceUI();
	end
end

local HOLD_SHIFT_TEXT = "[PH] Hold Shift to delete";

local function SetupShiftDelete(button, label, onDelete, disableWhenIdle)
	local function Update()
		local shift = IsShiftKeyDown();
		if disableWhenIdle then
			button:SetEnabled(shift);
		else
			local normal = button:GetNormalTexture();
			if normal then
				normal:SetDesaturated(not shift);
				normal:SetAlpha(shift and 1 or 0.6);
			end
		end
	end

	local function ShowTooltip()
		GameTooltip:SetOwner(button, "ANCHOR_RIGHT");
		GameTooltip:SetText(label, 1, 1, 1);
		if IsShiftKeyDown() then
			GameTooltip:AddLine(HOLD_SHIFT_TEXT, GREEN_FONT_COLOR:GetRGB());
		else
			GameTooltip:AddLine(HOLD_SHIFT_TEXT, RED_FONT_COLOR:GetRGB());
		end
		GameTooltip:Show();
	end

	button:SetScript("OnClick", function()
		if IsShiftKeyDown() then
			onDelete();
		end
	end);
	button:SetScript("OnEnter", ShowTooltip);
	button:SetScript("OnLeave", function()
		GameTooltip:Hide();
	end);
	button:SetScript("OnEvent", function()
		Update();
		if GameTooltip:IsShown() and GameTooltip:GetOwner() == button then
			ShowTooltip();
		end
	end);
	button:HookScript("OnShow", Update);
	button:RegisterEvent("MODIFIER_STATE_CHANGED");
	Update();
end

local function ShowAssetTooltip(owner, asset)
	GameTooltip:SetOwner(owner, "ANCHOR_RIGHT");
	GameTooltip:SetText(GetAssetName(asset), 1, 1, 1);
	GameTooltip:AddLine(tostring(asset), 0.7, 0.7, 0.7, true);

	if C_UIFileAsset.IsKnownFile(asset) then
		GameTooltip:AddLine(" ");
		GameTooltip:AddLine(string.format("|T%s:%d|t", tostring(asset), TOOLTIP_PREVIEW_SIZE));
	else
		GameTooltip:AddLine("[PH] File not found.", RED_FONT_COLOR:GetRGB());
	end
	GameTooltip:Show();
end

local function AssetRowInitializer(row, data)
	if not row.initialized then
		row.initialized = true;

		local highlight = row:CreateTexture(nil, "HIGHLIGHT");
		highlight:SetAllPoints(row);
		highlight:SetColorTexture(1, 1, 1, 0.08);

		local deleteButton = CreateFrame("Button", nil, row);
		deleteButton:SetSize(14, 14);
		deleteButton:SetPoint("RIGHT", row, "RIGHT", -8, 0);
		deleteButton:SetNormalAtlas("common-search-clearbutton");
		deleteButton:SetPushedAtlas("common-search-clearbutton");
		deleteButton:SetHighlightAtlas("common-search-clearbutton");
		deleteButton:GetHighlightTexture():SetAlpha(0.5);
		SetupShiftDelete(deleteButton, "[PH] Remove", function()
			if row.data then
				PlaySound(13828);
				GameTooltip:Hide();
				AuraDataAddon.RemoveCustomAsset(row.data.index);
				if row.owner then
					row.owner.Refresh();
				end
			end
		end);
		row.deleteButton = deleteButton;

		local icon = row:CreateTexture(nil, "ARTWORK");
		icon:SetSize(ROW_ICON_SIZE, ROW_ICON_SIZE);
		icon:SetPoint("LEFT", row, "LEFT", 8, 0);
		row.icon = icon;

		local label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight");
		label:SetPoint("LEFT", icon, "RIGHT", 8, 0);
		label:SetPoint("RIGHT", deleteButton, "LEFT", -8, 0);
		label:SetJustifyH("LEFT");
		label:SetWordWrap(false);
		row.label = label;

		row:SetScript("OnEnter", function(self)
			if self.data then
				ShowAssetTooltip(self, self.data.asset);
			end
		end);
		row:SetScript("OnLeave", function()
			GameTooltip:Hide();
		end);
	end

	row.data = data;
	row.owner = data.owner;

	local known = C_UIFileAsset.IsKnownFile(data.asset);
	row.icon:SetTexture(known and data.asset or UNKNOWN_ICON);
	row.label:SetText(GetAssetName(data.asset));
	if known then
		row.label:SetTextColor(HIGHLIGHT_FONT_COLOR:GetRGB());
	else
		row.label:SetTextColor(RED_FONT_COLOR:GetRGB());
	end
end

local function CreateAssetsContainer(parent)
	local container = CreateFrame("Frame", nil, parent);
	container:SetAllPoints(parent.Inset);
	container:Hide();

	local addButton = CreateFrame("Button", nil, container, "UIPanelButtonTemplate");
	addButton:SetSize(60, 22);
	addButton:SetPoint("TOPRIGHT", container, "TOPRIGHT", -8, -4);
	addButton:SetText("[PH] Add");
	container.AddButton = addButton;

	local editBox = CreateFrame("EditBox", nil, container, "InputBoxTemplate");
	editBox:SetHeight(20);
	editBox:SetPoint("TOPLEFT", container, "TOPLEFT", 12, -5);
	editBox:SetPoint("RIGHT", addButton, "LEFT", -6, 0);
	editBox:SetAutoFocus(false);
	editBox:SetMaxLetters(MAX_PATH_LENGTH);
	container.EditBox = editBox;

	local statusText = container:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall");
	statusText:SetPoint("TOPLEFT", container, "TOPLEFT", 12, -30);
	statusText:SetPoint("RIGHT", container, "RIGHT", -12, 0);
	statusText:SetJustifyH("LEFT");
	statusText:SetWordWrap(false);
	container.StatusText = statusText;

	local function SetStatus(text, color)
		statusText:SetText(text or "");
		statusText:SetTextColor((color or GRAY_FONT_COLOR):GetRGB());
	end
	SetStatus(HINT_TEXT);

	local scrollBox = CreateFrame("Frame", nil, container, "WowScrollBoxList");
	scrollBox:SetPoint("TOPLEFT", 5, -50);
	scrollBox:SetPoint("BOTTOMRIGHT", -20, 5);

	local scrollBar = CreateFrame("EventFrame", nil, container, "MinimalScrollBar");
	scrollBar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", 10, 0);
	scrollBar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", 10, 0);

	local bg = container:CreateTexture(nil, "BACKGROUND", nil, -2);
	bg:SetPoint("TOPLEFT", scrollBox, "TOPLEFT", -2, 2);
	bg:SetPoint("BOTTOMRIGHT", scrollBox, "BOTTOMRIGHT", 2, -2);
	bg:SetAtlas("GO-bg-Group");
	bg:SetTextureSliceMargins(10, 10, 10, 10);
	bg:SetTextureSliceMode(Enum.UITextureSliceMode.Stretched);

	local emptyText = container:CreateFontString(nil, "OVERLAY", "GameFontDisable");
	emptyText:SetPoint("CENTER", scrollBox, "CENTER", 0, 0);
	emptyText:SetText(EMPTY_TEXT);

	local scrollView = CreateScrollBoxListLinearView();
	ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, scrollView);
	scrollView:SetElementInitializer("Button", AssetRowInitializer);
	scrollView:SetElementExtent(ROW_HEIGHT);
	scrollView:SetPadding(5, 5, 5, 5, 0);

	function container.Refresh()
		local rows = {};
		for index, asset in ipairs(GetAssetList()) do
			table.insert(rows, { index = index, asset = asset, owner = container });
		end
		scrollView:SetDataProvider(CreateDataProvider(rows), ScrollBoxConstants.RetainScrollPosition);
		emptyText:SetShown(#rows == 0);
	end

	local function SubmitAsset()
		local text = editBox:GetText();
		if strtrim(text) == "" then
			SetStatus(HINT_TEXT);
			return;
		end

		local success, result = AuraDataAddon.AddCustomAsset(text);
		if success then
			PlaySoundFile(567487);
			editBox:SetText("");
			SetStatus(string.format("[PH] Added: %s", GetAssetName(result)), GREEN_FONT_COLOR);
			container.Refresh();
		else
			SetStatus(result, RED_FONT_COLOR);
		end
	end

	addButton:SetScript("OnClick", SubmitAsset);
	editBox:SetScript("OnEnterPressed", SubmitAsset);
	editBox:HookScript("OnTextChanged", function(self, userInput)
		if userInput then
			SetStatus(HINT_TEXT);
		end
	end);
	editBox:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
		GameTooltip:SetText("[PH] Example: Interface\\Textures\\CoolTexture.blp or Interface\\AddOns\\MyAddon\\Texture\\Border.png", 1, 1, 1, 1, true);
		GameTooltip:AddLine("[PH] A numeric file ID also works.", 0.7, 0.7, 0.7, true);
		GameTooltip:Show();
	end);
	editBox:SetScript("OnLeave", function()
		GameTooltip:Hide();
	end);

	container:SetScript("OnShow", function()
		container.Refresh();
	end);
	container:SetScript("OnHide", function()
		editBox:ClearFocus();
	end);

	container.Refresh();
	return container;
end

AuraDataAddon.CreateAssetsContainer = CreateAssetsContainer;

local loader = CreateFrame("Frame");
loader:RegisterEvent("ADDON_LOADED");
loader:SetScript("OnEvent", function(self, event, addonName)
	if addonName == AddonName then
		self:UnregisterEvent("ADDON_LOADED");
		LoadCustomTextures();
	end
end);



--global API stuff


local function BuildKey(source, id)
	return EXTERNAL_KEY_PREFIX .. source:lower() .. ":" .. id:lower();
end

local function IsValidTexture(texture)
	if type(texture) == "number" then
		return texture > 0 and texture == math.floor(texture);
	end
	if type(texture) == "string" then
		return texture ~= "" and #texture <= MAX_PATH_LENGTH and not texture:find("|", 1, true);
	end
	return false;
end

-- an addon registering many textures only triggers one UI rebuild
local function QueueRefresh()
	if refreshQueued then
		return;
	end
	refreshQueued = true;
	RunNextFrame(function()
		refreshQueued = false;
		if AuraDataAddon.RefreshTexture then
			AuraDataAddon.RefreshTexture();
		end
		if AuraDataAddon.RefreshAppearanceUI then
			AuraDataAddon.RefreshAppearanceUI();
		end
	end);
end

function API.RegisterTexture(source, id, name, texture)
	if type(source) ~= "string" or source == "" or source:find(":", 1, true) then
		return false, "source must be a non-empty string without ':'";
	end
	if type(id) ~= "string" or id == "" or id:find(":", 1, true) then
		return false, "id must be a non-empty string without ':'";
	end
	if not IsValidTexture(texture) then
		return false, "texture must be a file path or file ID";
	end
	if type(name) ~= "string" or name == "" then
		name = id;
	end
	if type(texture) == "string" then
		texture = texture:gsub("/", "\\");
	end

	local textures = AuraDataAddon.Cooldown_Textures;
	if not textures then
		return false, "ActionAuras is not initialized yet";
	end

	local key = BuildKey(source, id);
	local config = externalConfigs[key];

	if config then
		config.name = name;
		config.texture = texture;
	else
		config = {
			key = key,
			name = name,
			texture = texture,
			isExternal = true,
			source = source,
		};
		externalConfigs[key] = config;
		table.insert(textures, config);
	end

	QueueRefresh();
	return true, key;
end

--- remove a texture previously registered
function API.UnregisterTexture(source, id)
	if type(source) ~= "string" or type(id) ~= "string" then
		return false;
	end
	local key = BuildKey(source, id);
	if not externalConfigs[key] then
		return false;
	end
	externalConfigs[key] = nil;

	local textures = AuraDataAddon.Cooldown_Textures;
	for i = #textures, 1, -1 do
		if textures[i].key == key then
			table.remove(textures, i);
		end
	end

	QueueRefresh();
	return true;
end

--- returns true if a texture is currently registered
function API.IsTextureRegistered(source, id)
	return type(source) == "string" and type(id) == "string" and externalConfigs[BuildKey(source, id)] ~= nil;
end

--- returns the key ActionAuras stores for a texture
function API.GetTextureKey(source, id)
	return BuildKey(source, id);
end

--- is the given saved textureKey provided by an external addon that is currently loaded?
function AuraDataAddon.IsExternalKeyAvailable(key)
	return externalConfigs[key] ~= nil;
end
