local AddonName, AuraDataAddon = ...;

local spellData = AuraDataAddon.spellData;
local itemData = AuraDataAddon.itemData;

local DEFAULT_UNIT = "player";
local ICON_SIZE = 45;
local ICON_TEXTURE_PATH = "Interface\\AddOns\\ActionAuras\\Texture\\Button_Border_White.png";

local build = select(4, GetBuildInfo());
local IsForever = build >= 16000 and build < 20000;
AuraDataAddon.IsForever = IsForever;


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

local function CreateAuraContainer(namePrefix, actionID, auraEntry, uniqueSuffix)
	local uniqueKey = actionID..(uniqueSuffix and ("_"..uniqueSuffix) or "");
	local container = CreateFrame("AuraContainer", namePrefix..uniqueKey, UIParent, "CustomAuraContainerTemplate");
	container:SetSize(ICON_SIZE, ICON_SIZE);
	container:SetFlowLayoutAxis(AnchorUtil.FlowLayoutAxis.Horizontal);
	container:SetFlowLayoutAnchorPoint("TOPLEFT");
	container:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Right, AnchorUtil.FlowDirection.Down);
	container:SetFlowLayoutPadding(0, 0, 0, 0);

	local auraSpellIDs = type(auraEntry) == "table" and auraEntry.auras or { auraEntry };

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

	container:SetUnit(unit);
	container.trackedUnit = unit;

	if unit ~= DEFAULT_UNIT then
		table.insert(targetRefreshContainers, container);
	end

	local groupKey = "TrackedAura_"..uniqueKey;

	local filterParts = { auraFilter };
	if not allowAnySource then
		table.insert(filterParts, AuraUtil.AuraFilters.Player);
	end
	local filterString = AuraUtil.CreateFilterString(unpack(filterParts));
	
	--[[
		so the longest duration aura is given priority combined with maxframecount
		there's probably some creative way to show multiple stacks or something but idk how yet
	]]
	container:AddAuraGroup(groupKey, filterString, {
		maxFrameCount = 1,
		initializeFrame = InitializeAuraButton,
		sortMethod = AuraContainerSortMethod.Expiration,
		sortDirection = AuraContainerSortDirection.Reverse,
	});
	container:SetAuraGroupCandidateFilters(groupKey, candidateFilters);

	return container;
end

for index, entry in ipairs(spellData) do
	local actionSpellID, auraEntry = next(entry);
	local container = CreateAuraContainer("ActionAuraContainer_Spell_", actionSpellID, auraEntry, index);
	activeSpellContainers[actionSpellID] = activeSpellContainers[actionSpellID] or {};
	table.insert(activeSpellContainers[actionSpellID], container);
end

for actionItemID, auraEntry in pairs(itemData) do
	local container = CreateAuraContainer("ActionAuraContainer_Item_", actionItemID, auraEntry);
	activeItemContainers[actionItemID] = activeItemContainers[actionItemID] or {};
	table.insert(activeItemContainers[actionItemID], container);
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