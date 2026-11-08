local AddonName, AuraDataAddon = ...;

--local spellData = AuraDataAddon.spellData;
--local itemData = AuraDataAddon.itemData;

local DEFAULT_UNIT = "player";
local ICON_SIZE = 45;
local ICON_TEXTURE_PATH = "Interface\\AddOns\\ActionAuras\\Texture\\Button_Border_White.png";

local build = select(4, GetBuildInfo());
local IsForever = WOW_PROJECT_ID == WOW_PROJECT_CAMELOT;
AuraDataAddon.IsForever = IsForever;

local function IsEntryForThisClient(auraEntry)
	if type(auraEntry) == "table" and auraEntry.forever and not IsForever then
		return false;
	end
	return true;
end


local function InitializeAuraButton(button)
	button:SetSize(ICON_SIZE, ICON_SIZE);
	local icon = button:CreateTexture(nil, "ARTWORK");
	icon:SetAllPoints(button);
	icon:SetTexture(ICON_TEXTURE_PATH);

	local pandemicOverlay = button:CreateTexture(nil, "OVERLAY");
	pandemicOverlay:SetAllPoints(button);
	pandemicOverlay:SetTexture(ICON_TEXTURE_PATH);
	pandemicOverlay:SetVertexColor(1, 0, 0, 1);
	pandemicOverlay:Hide();
	button:AddPandemicRegion(pandemicOverlay);

	local cooldown = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate");
	cooldown:SetAllPoints(icon);
	cooldown:SetReverse(true);
	cooldown:SetDrawEdge(false);
	cooldown:SetHideCountdownNumbers(true);
	
	cooldown:SetSwipeTexture(ICON_TEXTURE_PATH);
	
	button:SetDurationCooldown(cooldown);

	if not InCombatLockdown() then
		button:EnableMouse(false);
	end
end

local activeSpellContainers = {};
local activeItemContainers = {};
local targetRefreshContainers = {};
local inUseContainers = {};
local containerPool = {};
local containerCount = 0;

local GROUP_KEY = "TrackedAura";

local function BuildContainerConfig(auraEntry)
	local auraSpellIDs;
	if type(auraEntry) == "table" then
		auraSpellIDs = auraEntry.auras or auraEntry;
	else
		auraSpellIDs = { auraEntry };
	end

	local includeSpellIDs = {};
	for _, auraSpellID in ipairs(auraSpellIDs) do
		includeSpellIDs[auraSpellID] = true;
	end

	local unit = (type(auraEntry) == "table" and auraEntry.unit) or DEFAULT_UNIT;
	local isSelfBuff = (unit == DEFAULT_UNIT);
	local allowAnySource = (type(auraEntry) == "table" and auraEntry.anySource) or false;
	local auraFilter = isSelfBuff and AuraUtil.AuraFilters.Helpful or AuraUtil.AuraFilters.Harmful;

	local candidateFilters = { includeSpellIDs = includeSpellIDs };
	if not allowAnySource then
		candidateFilters.isFromPlayerOrPlayerPet = true;
	end

	local filterParts = { auraFilter };
	if not allowAnySource then
		table.insert(filterParts, AuraUtil.AuraFilters.Player);
	end

	return unit, AuraUtil.CreateFilterString(unpack(filterParts)), candidateFilters;
end

local function AcquireAuraContainer(auraEntry)
	local unit, filterString, candidateFilters = BuildContainerConfig(auraEntry);
	local container = table.remove(containerPool);

	if container then
		container:SetUnit(unit);
		container:SetAuraGroupFilterString(GROUP_KEY, filterString);
		container:SetAuraGroupCandidateFilters(GROUP_KEY, candidateFilters);
		container:SetAuraGroupMaxFrameCount(GROUP_KEY, 1);
		container:Show();
		container:UpdateAllAuras();
	else
		containerCount = containerCount + 1;
		container = CreateFrame("AuraContainer", "ActionAuraContainer"..containerCount, UIParent, "CustomAuraContainerTemplate");
		container:SetSize(ICON_SIZE, ICON_SIZE);
		container:SetFlowLayoutAxis(AnchorUtil.FlowLayoutAxis.Horizontal);
		container:SetFlowLayoutAnchorPoint("TOPLEFT");
		container:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Right, AnchorUtil.FlowDirection.Down);
		container:SetFlowLayoutPadding(0, 0, 0, 0);

		container:SetUnit(unit);

		--[[
			so the longest duration aura is given priority combined with maxframecount
			there's probably some creative way to show multiple stacks or something but idk how yet
		]]
		container:AddAuraGroup(GROUP_KEY, filterString, {
			maxFrameCount = 1,
			initializeFrame = InitializeAuraButton,
			sortMethod = AuraContainerSortMethod.Expiration,
			sortDirection = AuraContainerSortDirection.Reverse,
		});
		container:SetAuraGroupCandidateFilters(GROUP_KEY, candidateFilters);
	end

	container.trackedUnit = unit;
	container.isAnchored = false;
	table.insert(inUseContainers, container);

	if unit ~= DEFAULT_UNIT then
		table.insert(targetRefreshContainers, container);
	end

	return container;
end

local function RetireAllContainers()
	for _, container in ipairs(inUseContainers) do
		container:SetAuraGroupMaxFrameCount(GROUP_KEY, 0);
		container:Hide();
		container:ClearAllPoints();
		container:SetPoint("CENTER", UIParent, "BOTTOMLEFT", -9999, -9999);
		container.isAnchored = false;
		table.insert(containerPool, container);
	end
	wipe(inUseContainers);
	wipe(targetRefreshContainers);
	wipe(activeSpellContainers);
	wipe(activeItemContainers);
end

local function ShouldTrackEntry(auraEntry)
	if type(auraEntry) == "table" and auraEntry.disabled then
		return false;
	end
	return IsEntryForThisClient(auraEntry);
end

local function NormalizeItemEntry(entry)
	if type(entry) ~= "table" then
		return { auras = { entry } };
	end
	if entry.auras then
		return entry;
	end
	local normalized = { auras = {} };
	for k, v in pairs(entry) do
		if type(k) == "number" then
			normalized.auras[k] = v;
		else
			normalized[k] = v;
		end
	end
	return normalized;
end

local IGNORED_SIGNATURE_KEYS = { disabled = true, isCustom = true };

local function SerializeValue(value)
	if type(value) ~= "table" then
		return tostring(value);
	end
	local keys = {};
	for k in pairs(value) do
		if not IGNORED_SIGNATURE_KEYS[k] then
			table.insert(keys, k);
		end
	end
	table.sort(keys, function(a, b) return tostring(a) < tostring(b); end);
	local parts = {};
	for _, k in ipairs(keys) do
		table.insert(parts, tostring(k) .. "=" .. SerializeValue(value[k]));
	end
	return "{" .. table.concat(parts, ",") .. "}";
end

local function GetEntrySignature(kind, id, entry)
	return kind .. ":" .. tostring(id) .. ":" .. SerializeValue(entry);
end

local function ForEachEntry(list, callback)
	for _, wrapper in ipairs(list or {}) do
		if type(wrapper) == "table" then
			for id, entry in pairs(wrapper) do
				callback(id, entry);
			end
		end
	end
end

local function MarkAllDefaultsSeen()
	local seen = {};
	ForEachEntry(AuraDataAddon.DefaultSpellData, function(id, entry)
		seen[GetEntrySignature("spell", id, entry)] = true;
	end);
	ForEachEntry(AuraDataAddon.DefaultItemData, function(id, entry)
		seen[GetEntrySignature("item", id, entry)] = true;
	end);
	ActionAuras_DB.seenDefaults = seen;
end

local function MergeNewDefaults(dbList, defaultList, kind, seen)
	for _, wrapper in ipairs(defaultList or {}) do
		if type(wrapper) == "table" then
			local newWrapper;
			for id, entry in pairs(wrapper) do
				local sig = GetEntrySignature(kind, id, entry);
				if not seen[sig] then
					seen[sig] = true;
					newWrapper = newWrapper or {};
					newWrapper[id] = CopyTable(entry);
				end
			end
			if newWrapper then
				table.insert(dbList, newWrapper);
			end
		end
	end
end

local function SyncDefaultsIntoDB()
	local isFreshProfile = not ActionAuras_DB.spellData and not ActionAuras_DB.itemData;

	if not ActionAuras_DB.spellData then
		ActionAuras_DB.spellData = CopyTable(AuraDataAddon.DefaultSpellData);
	end
	if not ActionAuras_DB.itemData then
		ActionAuras_DB.itemData = CopyTable(AuraDataAddon.DefaultItemData);
	end

	if isFreshProfile then
		MarkAllDefaultsSeen();
		return;
	end

	local seen = ActionAuras_DB.seenDefaults;
	if not seen then
		seen = {};
		ForEachEntry(ActionAuras_DB.spellData, function(id, entry)
			seen[GetEntrySignature("spell", id, entry)] = true;
		end);
		ForEachEntry(ActionAuras_DB.itemData, function(id, entry)
			seen[GetEntrySignature("item", id, entry)] = true;
		end);
		ActionAuras_DB.seenDefaults = seen;
	end

	MergeNewDefaults(ActionAuras_DB.spellData, AuraDataAddon.DefaultSpellData, "spell", seen);
	MergeNewDefaults(ActionAuras_DB.itemData, AuraDataAddon.DefaultItemData, "item", seen);
end

local initFrame = CreateFrame("Frame");
initFrame:RegisterEvent("ADDON_LOADED");
initFrame:SetScript("OnEvent", function(self, event, addonName)
	if addonName == AddonName then
		ActionAuras_DB = ActionAuras_DB or {};

		SyncDefaultsIntoDB();

		AuraDataAddon.spellData = ActionAuras_DB.spellData;
		AuraDataAddon.itemData = ActionAuras_DB.itemData;

		if AuraDataAddon.InitializeContainers then
			AuraDataAddon.InitializeContainers();
		end

		self:UnregisterEvent("ADDON_LOADED");
	end
end);

function AuraDataAddon.RestoreClassDefaults()
	local _, _, classID = UnitClass("player");
	local newSpellData = {};

	for _, wrapper in ipairs(ActionAuras_DB.spellData or {}) do
		if type(wrapper) == "table" then
			local keep = false;
			for _, auraEntry in pairs(wrapper) do
				if type(auraEntry) == "table" then
					if auraEntry.isCustom then
						keep = true;
					elseif auraEntry.classes then
						local isForThisClass = false;
						for _, cid in ipairs(auraEntry.classes) do
							if cid == classID then
								isForThisClass = true;
								break;
							end
						end
						if not isForThisClass then
							keep = true;
						end
					end
				end
			end
			if keep then
				table.insert(newSpellData, wrapper);
			end
		end
	end

	for _, wrapper in ipairs(AuraDataAddon.DefaultSpellData or {}) do
		if type(wrapper) == "table" then
			for _, auraEntry in pairs(wrapper) do
				if type(auraEntry) == "table" then
					local addDefault = false;
					if not auraEntry.classes then
						addDefault = true;
					else
						for _, cid in ipairs(auraEntry.classes) do
							if cid == classID then
								addDefault = true;
								break;
							end
						end
					end
					if addDefault and IsEntryForThisClient(auraEntry) then
						table.insert(newSpellData, CopyTable(wrapper));
					end
				end
			end
		end
	end

	ActionAuras_DB.spellData = newSpellData;
	AuraDataAddon.spellData = ActionAuras_DB.spellData;

	local newItemData = {};
	for _, wrapper in ipairs(ActionAuras_DB.itemData or {}) do
		if type(wrapper) == "table" then
			local keep = false;
			for _, auraEntry in pairs(wrapper) do
				if type(auraEntry) == "table" and (auraEntry.isCustom or not IsEntryForThisClient(auraEntry)) then
					keep = true;
				end
			end
			if keep then
				table.insert(newItemData, wrapper);
			end
		end
	end
	for _, wrapper in ipairs(AuraDataAddon.DefaultItemData or {}) do
		if type(wrapper) == "table" then
			for _, auraEntry in pairs(wrapper) do
				if IsEntryForThisClient(auraEntry) then
					table.insert(newItemData, CopyTable(wrapper));
					break;
				end
			end
		end
	end

	ActionAuras_DB.itemData = newItemData;
	AuraDataAddon.itemData = ActionAuras_DB.itemData;

	if AuraDataAddon.RefreshContainers then
		AuraDataAddon.RefreshContainers();
	end
end

function AuraDataAddon.InitializeContainers()
	RetireAllContainers();

	local spellData = AuraDataAddon.spellData;
	local itemData = AuraDataAddon.itemData;

	for _, entry in ipairs(spellData) do
		local actionSpellID, auraEntry = next(entry);
		if actionSpellID and auraEntry and ShouldTrackEntry(auraEntry) then
			local container = AcquireAuraContainer(auraEntry);
			activeSpellContainers[actionSpellID] = activeSpellContainers[actionSpellID] or {};
			table.insert(activeSpellContainers[actionSpellID], container);
		end
	end

	for _, wrapper in ipairs(itemData) do
		for actionItemID, auraEntry in pairs(wrapper) do
			if ShouldTrackEntry(auraEntry) then
				local container = AcquireAuraContainer(auraEntry);
				activeItemContainers[actionItemID] = activeItemContainers[actionItemID] or {};
				table.insert(activeItemContainers[actionItemID], container);
			end
		end
	end
end

local actionBarMappings = {
	{ start = 1, stop = 12, prefix = "ActionButton" },
	{ start = 61, stop = 72, prefix = "MultiBarBottomLeftButton" },
	{ start = 49, stop = 60, prefix = "MultiBarBottomRightButton" },
	{ start = 25, stop = 36, prefix = "MultiBarRightButton" },
	{ start = 37, stop = 48, prefix = "MultiBarLeftButton" },
	{ start = 145, stop = 156, prefix = "MultiBar5Button" },
	{ start = 157, stop = 168, prefix = "MultiBar6Button" },
	{ start = 169, stop = 180, prefix = "MultiBar7Button" },
	{ start = 73, stop = 84, prefix = "ActionButton" },
	{ start = 121, stop = 132, prefix = "ActionButton" },
};

local function ResetContainers(containerTable)
	for _, containers in pairs(containerTable) do
		for _, container in ipairs(containers) do
			container:ClearAllPoints();
			container:SetPoint("CENTER", UIParent, "BOTTOMLEFT", -9999, -9999); -- yeah uhhh don't look at this :^)
			container.isAnchored = false;
		end
	end
end

local function AnchorContainer(containerTable, key, button)
	local containers = key and containerTable[key];
	if not containers then
		return false;
	end

	local anchoredAny = false;
	for _, container in ipairs(containers) do
		if not container.isAnchored then
			container:SetPoint("CENTER", button, "CENTER", 0, 0);
			container:SetFrameStrata("HIGH");
			container.isAnchored = true;
			anchoredAny = true;
		end
	end
	return anchoredAny;
end

local function UpdateContainerAnchor(eventthing, event)
	--print("firing event", event); -- spammy debug
	ResetContainers(activeSpellContainers);
	ResetContainers(activeItemContainers);

	for _, barInfo in ipairs(actionBarMappings) do
		for i = barInfo.start, barInfo.stop do
			local buttonName = barInfo.prefix .. (i - barInfo.start + 1);
			local button = _G[buttonName];
			
			if button and button.action then
				local actionType, actionID, subType = GetActionInfo(button.action);
				local spellIDToCheck = nil;
				local itemIDToCheck = nil;
				
				if actionType == "spell" then
					spellIDToCheck = actionID;
				elseif actionType == "item" then
					itemIDToCheck = actionID;
				elseif actionType == "macro" then
					if subType == "spell" then
						spellIDToCheck = actionID;
					else
						spellIDToCheck = GetMacroSpell(actionID);
						if not spellIDToCheck then
							local _, itemLink = GetMacroItem(actionID);
							if itemLink then
								itemIDToCheck = tonumber(itemLink:match("item:(%d+)"));
							end
						end
					end
				end
				
				AnchorContainer(activeSpellContainers, spellIDToCheck, button);
				AnchorContainer(activeItemContainers, itemIDToCheck, button);
			end
		end
	end
end

local anchorFrame = CreateFrame("Frame");
anchorFrame:RegisterEvent("PLAYER_ENTERING_WORLD");
anchorFrame:RegisterEvent("ACTIONBAR_SLOT_CHANGED");
anchorFrame:RegisterEvent("ACTIONBAR_PAGE_CHANGED");
--anchorFrame:RegisterEvent("ACTIONBAR_UPDATE_STATE");
--anchorFrame:RegisterEvent("ACTIONBAR_UPDATE_USABLE"); -- both of these cause a bit higher CPU usage than i'd like atm?
anchorFrame:RegisterEvent("UPDATE_BONUS_ACTIONBAR");
anchorFrame:SetScript("OnEvent", UpdateContainerAnchor);

local refreshQueued = false;
function AuraDataAddon.RefreshContainers()
	if refreshQueued then
		return;
	end
	refreshQueued = true;
	RunNextFrame(function()
		refreshQueued = false;
		AuraDataAddon.InitializeContainers();
		UpdateContainerAnchor();
	end);
end

--[[
	autacontainers can be stale if you swpa targets. SetUnit doesn't work unless the token changes
	UpdateAllAuras will force it to proper sync upon target switch.
]]
local targetRefreshFrame = CreateFrame("Frame");
targetRefreshFrame:RegisterEvent("PLAYER_TARGET_CHANGED");
targetRefreshFrame:SetScript("OnEvent", function()
	for _, container in ipairs(targetRefreshContainers) do
		container:UpdateAllAuras();
	end
end);

--[[
--
local antTypes = {
	Enum.VisualAlertType.MarchingAnts,
	Enum.VisualAlertType.MarchingAntsCyan,
	Enum.VisualAlertType.MarchingAntsRed,
	Enum.VisualAlertType.MarchingAntsGreen,
	Enum.VisualAlertType.MarchingAntsBlue,
	Enum.VisualAlertType.Flash,
	Enum.VisualAlertType.FlashCyan,
	Enum.VisualAlertType.FlashRed,
	Enum.VisualAlertType.FlashGreen,
	Enum.VisualAlertType.FlashBlue,
};

local container = CreateFrame("Frame", "MarchingAntsGallery", UIParent);
container:SetSize((100 * #antTypes) + (20 * (#antTypes - 1)), 100);
container:SetPoint("CENTER");

container:RegisterEvent("PLAYER_LOGIN");
container:SetScript("OnEvent", function(self, event)
	for i, alertType in ipairs(antTypes) do
		local frame = CreateFrame("Frame", nil, self);
		frame:SetSize(100, 100);
		frame:SetPoint("LEFT", (i - 1) * 120, 0);

		local bg = frame:CreateTexture(nil, "BACKGROUND");
		bg:SetAllPoints();
		bg:SetColorTexture(0, 0, 0, 1);

		Mixin(frame, VisualAlertTargetMixin);
		
		local alert = VisualAlertsManager:AcquireAlert(alertType, frame);
		if alert then
			alert:SetManualRelease(true);
		end
	end
end);

]]