local AddonName, AuraDataAddon = ...;

local DEFAULT_PROFILE = "Default";
local IsForever = WOW_PROJECT_ID == WOW_PROJECT_CAMELOT;

local APPEARANCE_KEYS = {
	"textureKey",
	"iconSize",
	"desaturateTexture",
	"useTrackedTexture",
	"NormalColor",
	"PandemicColor",
	"BackgroundColor",
	"hideCountdownNumbers",
	"showStacksInsteadOfDuration",
	"countdownSize",
	"countdownX",
	"countdownY",
	"countdownColor",
	"auraX",
	"auraY",
};

local COLOR_KEYS = {
	NormalColor = true,
	PandemicColor = true,
	BackgroundColor = true,
	countdownColor = true,
};

local loadedProfileName;
local UpdateProfileUI;

local function GetDefaultValue(key)
	local value = AuraDataAddon.Defaults and AuraDataAddon.Defaults[key];
	if type(value) == "table" then
		return CopyTable(value);
	end
	return value;
end

local function GetPlayerKey()
	local firstName, secondArg = UnitName("player");
	if not firstName or firstName == "" then
		return DEFAULT_PROFILE;
	end

	if IsForever then
		local fullName = GetUnitName("player") or firstName;
		if (not GetUnitName or fullName == firstName) and secondArg and secondArg ~= "" then
			fullName = firstName .. " " .. secondArg;
		end
		return fullName;
	end

	local realm = (secondArg and secondArg ~= "" and secondArg) or GetRealmName() or "";
	if realm ~= "" then
		return firstName .. " - " .. realm;
	end
	return firstName;
end

local function GetSpecIndex()
	if IsForever then
		return C_SpecializationInfo.GetActiveSpecGroup() or 1;
	end

	local index;
	index = C_SpecializationInfo.GetSpecialization();
	return index or 0;
end

local function GetSpecLabel(index)
	if IsForever then
		if index == 2 then
			return TALENT_SPEC_SECONDARY;
		end
		return TALENT_SPEC_PRIMARY;
	end

	if index and index > 0 then
		local _, name = C_SpecializationInfo.GetSpecializationInfo(index);
		if type(name) == "string" and name ~= "" then
			return name;
		end
	end
	return "[PH] No Specialization";
end

local function EnsureDB()
	ActionAuras_DB = ActionAuras_DB or {};
	local db = ActionAuras_DB;

	db.Profiles = db.Profiles or {};
	db.CharProfiles = db.CharProfiles or {};

	if not db.Profiles[DEFAULT_PROFILE] then
		local snapshot = {};
		for _, key in ipairs(APPEARANCE_KEYS) do
			local value = db[key];
			if value == nil then
				value = GetDefaultValue(key);
			elseif type(value) == "table" then
				value = CopyTable(value);
			end
			snapshot[key] = value;
		end
		db.Profiles[DEFAULT_PROFILE] = snapshot;
	end

	return db;
end

local function GetCharData()
	local db = EnsureDB();
	local key = GetPlayerKey();
	local char = db.CharProfiles[key];
	if not char then
		char = { profile = DEFAULT_PROFILE, specs = {} };
		db.CharProfiles[key] = char;
	end
	char.specs = char.specs or {};
	if not char.profile then
		char.profile = DEFAULT_PROFILE;
	end
	return char;
end

local function GetSortedProfileNames()
	local names = {};
	for name in pairs(EnsureDB().Profiles) do
		if name ~= DEFAULT_PROFILE then
			table.insert(names, name);
		end
	end
	table.sort(names, function(a, b) return a:lower() < b:lower(); end);
	table.insert(names, 1, DEFAULT_PROFILE);
	return names;
end

local function CaptureAppearance()
	local db = EnsureDB();
	local snapshot = {};
	for _, key in ipairs(APPEARANCE_KEYS) do
		local value = db[key];
		if value == nil then
			value = GetDefaultValue(key);
		elseif type(value) == "table" then
			value = CopyTable(value);
		end
		snapshot[key] = value;
	end
	return snapshot;
end

function AuraDataAddon.SaveActiveProfile()
	local db = EnsureDB();
	if loadedProfileName and db.Profiles[loadedProfileName] then
		db.Profiles[loadedProfileName] = CaptureAppearance();
	end
end

local function ApplyAppearance(profileData)
	local db = EnsureDB();

	for _, key in ipairs(APPEARANCE_KEYS) do
		local value = profileData[key];
		if value == nil then
			value = GetDefaultValue(key);
		elseif type(value) == "table" then
			value = CopyTable(value);
		end

		db[key] = value;
		if COLOR_KEYS[key] then
			AuraDataAddon[key] = CreateColor(value.r, value.g, value.b, value.a);
		else
			AuraDataAddon[key] = value;
		end
	end

	local A = AuraDataAddon;
	if A.RefreshAuraSize then A.RefreshAuraSize(); end
	if A.RefreshTexture then A.RefreshTexture(); end
	if A.RefreshActiveAuraColors then A.RefreshActiveAuraColors(); end
	if A.RefreshCooldownNumbers then A.RefreshCooldownNumbers(); end
	if A.RefreshCountdownSize then A.RefreshCountdownSize(); end
	if A.RefreshCountdownOffset then A.RefreshCountdownOffset(); end
	if A.RefreshCountdownColor then A.RefreshCountdownColor(); end
	if A.RefreshAuraOffset then A.RefreshAuraOffset(); end
	if A.RefreshContainers then A.RefreshContainers(); end

	if A.RefreshAppearanceUI then A.RefreshAppearanceUI(); end
end

function AuraDataAddon.LoadProfile(profileName, silent)
	local db = EnsureDB();
	local profile = profileName and db.Profiles[profileName];
	if not profile then return false; end

	if loadedProfileName and loadedProfileName ~= profileName then
		AuraDataAddon.SaveActiveProfile();
	end

	loadedProfileName = profileName;
	ApplyAppearance(profile);

	if not silent then
		print(string.format("[PH] Profile '%s' loaded.", profileName));
	end
	if UpdateProfileUI then UpdateProfileUI(); end
	return true;
end

function AuraDataAddon.CheckForLinkedProfile(silent)
	local db = EnsureDB();
	local char = GetCharData();
	local specIndex = GetSpecIndex();

	local target = char.specs[specIndex];
	if target and not db.Profiles[target] then
		char.specs[specIndex] = nil;
		target = nil;
	end
	if not target then
		target = char.profile;
		if not db.Profiles[target] then
			char.profile = DEFAULT_PROFILE;
			target = DEFAULT_PROFILE;
		end
	end

	if target ~= loadedProfileName then
		AuraDataAddon.LoadProfile(target, silent);
	elseif UpdateProfileUI then
		UpdateProfileUI();
	end
end

function AuraDataAddon.SetCharacterProfile(profileName)
	local char = GetCharData();
	if not EnsureDB().Profiles[profileName] then return; end
	char.profile = profileName;
	AuraDataAddon.CheckForLinkedProfile();
end

function AuraDataAddon.SetProfileForCurrentSpec(profileName)
	local char = GetCharData();
	local specIndex = GetSpecIndex();

	if profileName and EnsureDB().Profiles[profileName] then
		char.specs[specIndex] = profileName;
	else
		char.specs[specIndex] = nil;
	end
	AuraDataAddon.CheckForLinkedProfile();
end

function AuraDataAddon.GetProfileAppearance(profileName)
	if not profileName or profileName == loadedProfileName then return nil; end
	local data = EnsureDB().Profiles[profileName];
	if not data then return nil; end

	local resolved = {};
	for _, key in ipairs(APPEARANCE_KEYS) do
		local value = data[key];
		if value == nil then
			value = GetDefaultValue(key);
		end
		if COLOR_KEYS[key] then
			value = CreateColor(value.r, value.g, value.b, value.a);
		end
		resolved[key] = value;
	end
	return resolved;
end

AuraDataAddon.GetProfileNames = GetSortedProfileNames;

local function ForEachTrackedEntry(callback)
	for _, list in ipairs({ AuraDataAddon.spellData or {}, AuraDataAddon.itemData or {} }) do
		for _, wrapper in ipairs(list) do
			if type(wrapper) == "table" then
				for _, entry in pairs(wrapper) do
					if type(entry) == "table" then
						callback(entry);
					end
				end
			end
		end
	end
end

local function NotifyEntryOverridesChanged()
	if AuraDataAddon.RefreshContainers then
		AuraDataAddon.RefreshContainers();
	end
	if AuraDataAddon.RefreshEntryProfileUI then
		AuraDataAddon.RefreshEntryProfileUI();
	end
end

local function TrimName(name)
	return name and name:match("^%s*(.-)%s*$") or "";
end

function AuraDataAddon.CreateProfile(rawName)
	local db = EnsureDB();
	local name = TrimName(rawName);
	if name == "" then return false; end
	if db.Profiles[name] then
		print(string.format("[PH] A profile named '%s' already exists.", name));
		return false;
	end

	db.Profiles[name] = CaptureAppearance();

	local char = GetCharData();
	local specIndex = GetSpecIndex();
	if char.specs[specIndex] then
		char.specs[specIndex] = name;
	else
		char.profile = name;
	end

	AuraDataAddon.CheckForLinkedProfile();
	return true;
end

function AuraDataAddon.RenameProfile(oldName, rawNewName)
	local db = EnsureDB();
	local newName = TrimName(rawNewName);
	if oldName == DEFAULT_PROFILE or not db.Profiles[oldName] then return false; end
	if newName == "" or newName == oldName then return false; end
	if db.Profiles[newName] then
		print(string.format("[PH] A profile named '%s' already exists.", newName));
		return false;
	end

	if loadedProfileName == oldName then
		AuraDataAddon.SaveActiveProfile();
	end

	db.Profiles[newName] = db.Profiles[oldName];
	db.Profiles[oldName] = nil;

	for _, char in pairs(db.CharProfiles) do
		if char.profile == oldName then
			char.profile = newName;
		end
		for specIndex, linked in pairs(char.specs or {}) do
			if linked == oldName then
				char.specs[specIndex] = newName;
			end
		end
	end
	if loadedProfileName == oldName then
		loadedProfileName = newName;
	end

	ForEachTrackedEntry(function(entry)
		if entry.profile == oldName then
			entry.profile = newName;
		end
	end);

	print(string.format("[PH] Profile '%s' renamed to '%s'.", oldName, newName));
	if UpdateProfileUI then UpdateProfileUI(); end
	NotifyEntryOverridesChanged();
	return true;
end

function AuraDataAddon.DeleteProfile(name)
	local db = EnsureDB();
	if name == DEFAULT_PROFILE or not db.Profiles[name] then return false; end

	db.Profiles[name] = nil;

	for _, char in pairs(db.CharProfiles) do
		if char.profile == name then
			char.profile = DEFAULT_PROFILE;
		end
		for specIndex, linked in pairs(char.specs or {}) do
			if linked == name then
				char.specs[specIndex] = nil;
			end
		end
	end

	if loadedProfileName == name then
		loadedProfileName = nil;
	end

	ForEachTrackedEntry(function(entry)
		if entry.profile == name then
			entry.profile = nil;
		end
	end);

	print(string.format("[PH] Profile '%s' deleted.", name));
	AuraDataAddon.CheckForLinkedProfile();
	NotifyEntryOverridesChanged();
	return true;
end

StaticPopupDialogs["ACTIONAURAS_NEW_PROFILE"] = {
	text = "[PH] Name for the new profile (copies your current appearance):",
	button1 = ACCEPT,
	button2 = CANCEL,
	hasEditBox = true,
	OnShow = function(self)
		local editBox = self:GetEditBox();
		editBox:SetText("");
		editBox:SetFocus();
	end,
	OnAccept = function(self)
		AuraDataAddon.CreateProfile(self:GetEditBox():GetText());
	end,
	EditBoxOnEnterPressed = function(self)
		local dialog = self:GetParent();
		if dialog:GetButton1():IsEnabled() then
			StaticPopup_OnClick(dialog, 1);
		end
	end,
	EditBoxOnEscapePressed = function(self)
		self:GetParent():Hide();
	end,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
};

StaticPopupDialogs["ACTIONAURAS_RENAME_PROFILE"] = {
	text = "[PH] Rename profile '%s' to:",
	button1 = ACCEPT,
	button2 = CANCEL,
	hasEditBox = true,
	OnShow = function(self, profileName)
		local editBox = self:GetEditBox();
		editBox:SetText(profileName or "");
		editBox:HighlightText();
	end,
	OnAccept = function(self, oldName)
		AuraDataAddon.RenameProfile(oldName, self:GetEditBox():GetText());
	end,
	EditBoxOnEnterPressed = function(self)
		local dialog = self:GetParent();
		if dialog:GetButton1():IsEnabled() then
			StaticPopup_OnClick(dialog, 1);
		end
	end,
	EditBoxOnEscapePressed = function(self)
		self:GetParent():Hide();
	end,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
};

StaticPopupDialogs["ACTIONAURAS_DELETE_PROFILE"] = {
	text = "[PH] Delete profile '%s'? Characters, specializations and individual aura entries using it will fall back to another profile.",
	button1 = YES,
	button2 = NO,
	OnAccept = function(self, profileName)
		AuraDataAddon.DeleteProfile(profileName);
	end,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
};

local PROFILE_UI_TOP_OFFSET = -232;
local NONE_TEXT = NONE or "None";

function AuraDataAddon.InitializeProfileUI(parent)
	if not parent or parent.ProfileUI then return; end
	EnsureDB();

	local ui = {};
	parent.ProfileUI = ui;

	local divider = parent:CreateTexture(nil, "ARTWORK");
	divider:SetColorTexture(1, 1, 1, 0.15);
	divider:SetHeight(1);
	divider:SetPoint("TOPLEFT", parent, "TOPLEFT", 20, PROFILE_UI_TOP_OFFSET + 4);
	divider:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -20, PROFILE_UI_TOP_OFFSET + 4);

	local profileLabel = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal");
	profileLabel:SetPoint("TOPLEFT", parent, "TOPLEFT", 22, PROFILE_UI_TOP_OFFSET - 8);
	profileLabel:SetText("[PH] Character Profile");
	ui.profileLabel = profileLabel;

	local profileDropdown = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate");
	profileDropdown:SetPoint("TOPLEFT", profileLabel, "BOTTOMLEFT", 0, -4);
	profileDropdown:SetWidth(190);
	ui.profileDropdown = profileDropdown;

	local newButton = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate");
	newButton:SetSize(75, 24);
	newButton:SetText("[PH] New");
	newButton:SetPoint("LEFT", profileDropdown, "RIGHT", 6, 0);
	newButton:SetScript("OnClick", function()
		StaticPopup_Show("ACTIONAURAS_NEW_PROFILE");
	end);
	newButton:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
		GameTooltip:SetText("[PH] Save current appearance as a new profile", 1, 1, 1, 1, true);
		GameTooltip:Show();
	end);
	newButton:SetScript("OnLeave", GameTooltip_Hide);
	ui.newButton = newButton;

	local specLabel = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal");
	specLabel:SetPoint("TOPLEFT", profileDropdown, "BOTTOMLEFT", 0, -16);
	ui.specLabel = specLabel;

	local specDropdown = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate");
	specDropdown:SetPoint("TOPLEFT", specLabel, "BOTTOMLEFT", 0, -4);
	specDropdown:SetWidth(190);
	ui.specDropdown = specDropdown;

	local hint = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall");
	hint:SetPoint("TOPLEFT", specDropdown, "BOTTOMLEFT", 0, -8);
	hint:SetPoint("RIGHT", parent, "RIGHT", -22, 0);
	hint:SetJustifyH("LEFT");
	hint:SetWordWrap(true);
	ui.hint = hint;

	profileDropdown:SetupMenu(function(dropdown, rootDescription)
		rootDescription:CreateTitle("[PH] Character Profile");

		local function IsSelected(name)
			return GetCharData().profile == name;
		end
		local function SetSelected(name)
			AuraDataAddon.SetCharacterProfile(name);
		end

		for _, pName in ipairs(GetSortedProfileNames()) do
			local button = rootDescription:CreateRadio(pName, IsSelected, SetSelected, pName);

			if pName ~= DEFAULT_PROFILE then
				button:AddInitializer(function(btn, description, menu)
					local cancelButton = MenuTemplates.AttachAutoHideCancelButton(btn);
					cancelButton:SetPoint("RIGHT", btn, "RIGHT", -5, 0);
					cancelButton:SetScript("OnClick", function()
						menu:Close();
						StaticPopup_Show("ACTIONAURAS_DELETE_PROFILE", pName, nil, pName);
					end);
					MenuUtil.HookTooltipScripts(cancelButton, function(tooltip)
						GameTooltip_SetTitle(tooltip, "[PH] Delete Profile");
					end);

					local gearButton = MenuTemplates.AttachAutoHideGearButton(btn);
					gearButton:SetPoint("RIGHT", cancelButton, "LEFT", -3, 0);
					gearButton:SetScript("OnClick", function()
						menu:Close();
						StaticPopup_Show("ACTIONAURAS_RENAME_PROFILE", pName, nil, pName);
					end);
					MenuUtil.HookTooltipScripts(gearButton, function(tooltip)
						GameTooltip_SetTitle(tooltip, "[PH] Rename Profile");
					end);
				end);
			end
		end
	end);

	specDropdown:SetupMenu(function(dropdown, rootDescription)
		rootDescription:CreateTitle("[PH] Use For This Specialization");

		local function IsSelected(name)
			return GetCharData().specs[GetSpecIndex()] == (name ~= NONE_TEXT and name or nil);
		end
		local function SetSelected(name)
			AuraDataAddon.SetProfileForCurrentSpec(name ~= NONE_TEXT and name or nil);
		end

		rootDescription:CreateRadio(NONE_TEXT, IsSelected, SetSelected, NONE_TEXT);
		for _, pName in ipairs(GetSortedProfileNames()) do
			rootDescription:CreateRadio(pName, IsSelected, SetSelected, pName);
		end
	end);

	UpdateProfileUI = function()
		local char = GetCharData();
		local specIndex = GetSpecIndex();
		local linked = char.specs[specIndex];
		if linked and not EnsureDB().Profiles[linked] then
			linked = nil;
		end

		profileDropdown:SetDefaultText(char.profile or DEFAULT_PROFILE);
		profileDropdown:SetEnabled(linked == nil);
		profileDropdown:GenerateMenu();

		specLabel:SetText("[PH] Profile for: " .. GetSpecLabel(specIndex));
		specDropdown:SetDefaultText(linked or NONE_TEXT);
		specDropdown:GenerateMenu();

		if linked then
			hint:SetText(string.format("[PH] Currently using '%s' (linked to this specialization). Set the specialization profile to None to use the character profile.", linked));
		else
			hint:SetText(string.format("[PH] Currently using '%s'.", loadedProfileName or char.profile or DEFAULT_PROFILE));
		end
	end;

	parent:HookScript("OnHide", AuraDataAddon.SaveActiveProfile);
	parent:HookScript("OnShow", UpdateProfileUI);
	local settingsFrame = parent:GetParent();
	if settingsFrame and settingsFrame.HookScript then
		settingsFrame:HookScript("OnHide", AuraDataAddon.SaveActiveProfile);
	end

	UpdateProfileUI();
end

local eventFrame = CreateFrame("Frame");
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD");
eventFrame:RegisterEvent("PLAYER_LOGOUT");
eventFrame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED");
eventFrame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED");

eventFrame:SetScript("OnEvent", function(self, event, arg1)
	if event == "PLAYER_ENTERING_WORLD" then
		EnsureDB();
		AuraDataAddon.CheckForLinkedProfile(loadedProfileName == nil);
	elseif event == "PLAYER_SPECIALIZATION_CHANGED" then
		if arg1 == "player" then
			AuraDataAddon.CheckForLinkedProfile();
		end
	elseif event == "ACTIVE_TALENT_GROUP_CHANGED" then
		AuraDataAddon.CheckForLinkedProfile();
	elseif event == "PLAYER_LOGOUT" then
		AuraDataAddon.SaveActiveProfile();
	end
end);