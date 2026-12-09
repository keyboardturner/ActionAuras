local AddonName, AuraDataAddon = ...;

local requestedItems = {};
local function RequestItemData(itemID)
	if not requestedItems[itemID] then
		requestedItems[itemID] = true;
		C_Item.RequestLoadItemDataByID(itemID);
	end
end

local GROUP_KEY = "ActionAurasReminder";
local PRESENCE_SIZE = 128;
local DEFAULT_ALERT = "MarchingAnts";
local DEFAULT_UNIT = "player";
local READY_UNIT = "ready";
local GCD_SPELL_ID = 61304; -- not in Forever
local READY_MARGIN = 0.2;
local ANTS_ATLAS = "VisualAlert_Ants_Flipbook";
local GLOW_ATLAS = "UI-CooldownManager-VisualAlert-Glow";

local ALERT_STYLES = {
	{ key = "MarchingAnts", name = "[PH] Marching Ants", atlas = "VisualAlert_Ants_Flipbook", rows = 6, columns = 5, frames = 30, duration = 1 },
	{ key = "Flash", name = "[PH] Glow", atlas = "UI-CooldownManager-VisualAlert-Glow", static = true },
	{ key = "CornerSwoop", name = "[PH] Corner Swoop", atlas = "timerunning-fx-cornerswoop-flipbook", rows = 7, columns = 9, frames = 63, duration = 2 },
	{ key = "GearSparks", name = "[PH] Gear Sparks", atlas = "transmog-gearSlot-flipbook-sparks", rows = 4, columns = 6, frames = 24, duration = 1 },
	{ key = "Hearthsteel", name = "[PH] Hearthsteel", atlas = "hearthsteel-icon-xxl-fx-flipbook", rows = 10, columns = 6, frames = 60, duration = 1 },
	{ key = "DashboardInitiative", name = "[PH] Dashboard Initiative", atlas = "housing-dashboard-fillbar-icon-fx-flipbook", rows = 8, columns = 5, frames = 40, duration = 1 },
	{ key = "GearStart", name = "[PH] Gear Start", atlas = "transmog-gearSlot-flipbook-start", rows = 4, columns = 6, frames = 24, duration = 1 },
	{ key = "Essence", name = "[PH] Essence", atlas = "UF-Essence-Flipbook-FX-Circ", rows = 3, columns = 10, frames = 30, duration = 1 },
};
local ALERT_NAMES = {};
local ALERT_STYLE_BY_KEY = {};
for _, style in ipairs(ALERT_STYLES) do
	ALERT_NAMES[style.key] = style.name;
	ALERT_STYLE_BY_KEY[style.key] = style;
end

local EXTRA_ANIMATIONS = {
	{ key = "None", name = "[PH] None" },
	{
		key = "Pulse",
		name = "[PH] Pulse",
		build = function(group)
			group:SetLooping("BOUNCE");
			local scale = group:CreateAnimation("Scale");
			scale:SetOrder(1);
			scale:SetDuration(0.6);
			scale:SetSmoothing("IN_OUT");
			scale:SetScaleFrom(1, 1);
			scale:SetScaleTo(1.15, 1.15);
			scale:SetOrigin("CENTER", 0, 0);
		end,
	},
	{
		key = "Flash",
		name = "[PH] Flash",
		build = function(group)
			group:SetLooping("BOUNCE");
			local alpha = group:CreateAnimation("Alpha");
			alpha:SetOrder(1);
			alpha:SetDuration(0.3);
			alpha:SetSmoothing("IN_OUT");
			alpha:SetFromAlpha(1);
			alpha:SetToAlpha(0.2);
		end,
	},
	{
		key = "Fade",
		name = "[PH] Fade",
		build = function(group)
			group:SetLooping("BOUNCE");
			local alpha = group:CreateAnimation("Alpha");
			alpha:SetOrder(1);
			alpha:SetDuration(1);
			alpha:SetSmoothing("IN_OUT");
			alpha:SetFromAlpha(1);
			alpha:SetToAlpha(0.35);
		end,
	},
};
local EXTRA_BY_KEY = {};
for _, animation in ipairs(EXTRA_ANIMATIONS) do
	EXTRA_BY_KEY[animation.key] = animation;
end
local DEFAULT_EXTRA = "None";

local ALERT_PADDING = 17;
local ALERT_SCALE_MIN = 50;
local ALERT_SCALE_MAX = 200;
local ALERT_SCALE_STEP = 5;
local ALERT_SCALE_DEFAULT = 100;

local UNIT_NAMES = {
	player = "[PH] Player (missing buff)",
	target = "[PH] Target (missing debuff)",
	ready = "[PH] Action ready (off cooldown)",
};
local ACTION_TYPE_NAMES = {
	spell = "[PH] Spell",
	item = "[PH] Item",
};

local BAR_PREFIXES = {
	"ActionButton",
	"MultiBarBottomLeftButton",
	"MultiBarBottomRightButton",
	"MultiBarRightButton",
	"MultiBarLeftButton",
	"MultiBar5Button",
	"MultiBar6Button",
	"MultiBar7Button",
};
local BUTTONS_PER_BAR = 12;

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

local function GetReminderList()
	if not ActionAuras_DB then
		return {};
	end
	if type(ActionAuras_DB.reminders) ~= "table" then
		ActionAuras_DB.reminders = {};
	end
	return ActionAuras_DB.reminders;
end

local function CreateReminderEntry()
	return {
		actionType = "spell",
		actionID = 0,
		auras = {},
		unit = DEFAULT_UNIT,
		anySource = true,
		alert = DEFAULT_ALERT,
		alertDesaturate = true,
		alertScale = ALERT_SCALE_DEFAULT,
		alertAnimation = DEFAULT_EXTRA,
		combatOnly = false,
		disabled = false,
	};
end

local function NormalizeAlertKey(key)
	if ALERT_NAMES[key] then
		return key;
	end
	return DEFAULT_ALERT;
end

local function IsValidID(id)
	return type(id) == "number" and id > 0 and id == math.floor(id);
end

local function IsEntryUsable(entry)
	if type(entry) ~= "table" or entry.disabled then
		return false;
	end
	if not IsValidID(entry.actionID) then
		return false;
	end
	if entry.unit == READY_UNIT then
		return true;
	end
	if type(entry.auras) ~= "table" then
		return false;
	end
	for _, auraID in ipairs(entry.auras) do
		if IsValidID(auraID) then
			return true;
		end
	end
	return false;
end

local function BuildPresenceConfig(entry)
	local unit = (entry.unit == "target") and "target" or "player";
	local anySource = entry.anySource and true or false;

	local includeSpellIDs, sortedIDs = {}, {};
	for _, auraID in ipairs(entry.auras) do
		if IsValidID(auraID) and not includeSpellIDs[auraID] then
			includeSpellIDs[auraID] = true;
			table.insert(sortedIDs, auraID);
		end
	end
	table.sort(sortedIDs);

	local candidateFilters = { includeSpellIDs = includeSpellIDs };
	local filterParts = { (unit == "player") and AuraUtil.AuraFilters.Helpful or AuraUtil.AuraFilters.Harmful };
	if not anySource then
		candidateFilters.isFromPlayerOrPlayerPet = true;
		table.insert(filterParts, AuraUtil.AuraFilters.Player);
	end

	local filterString = AuraUtil.CreateFilterString(unpack(filterParts));
	local signature = unit .. "|" .. filterString .. "|" .. table.concat(sortedIDs, ",");
	return unit, filterString, candidateFilters, signature;
end

local function GetStyle(key)
	return ALERT_STYLE_BY_KEY[key] or ALERT_STYLE_BY_KEY[DEFAULT_ALERT];
end

local function GetEntryColor(entry)
	local color = entry.alertColor;
	if type(color) == "table" and type(color.r) == "number" and type(color.g) == "number" and type(color.b) == "number" then
		return Clamp(color.r, 0, 1), Clamp(color.g, 0, 1), Clamp(color.b, 0, 1);
	end
	return 1, 1, 1;
end

local function IsEntryDesaturated(entry)
	return entry.alertDesaturate ~= false;
end

local function GetEntryScale(entry)
	local scale = tonumber(entry.alertScale) or ALERT_SCALE_DEFAULT;
	return Clamp(scale, ALERT_SCALE_MIN, ALERT_SCALE_MAX);
end

local function NormalizeExtraKey(key)
	if EXTRA_BY_KEY[key] then
		return key;
	end
	return DEFAULT_EXTRA;
end

local function GetAlertSignature(entry)
	local r, g, b = GetEntryColor(entry);
	return string.format("%s|%.3f,%.3f,%.3f|%s|%d|%s",
		NormalizeAlertKey(entry.alert), r, g, b, tostring(IsEntryDesaturated(entry)), GetEntryScale(entry), NormalizeExtraKey(entry.alertAnimation));
end

local function LayoutEffect(effect)
	local width, height = effect:GetSize();
	effect.texture:SetSize((width + ALERT_PADDING) * effect.scale, (height + ALERT_PADDING) * effect.scale);
end

local function CreateAlertEffect(parent, key)
	local style = GetStyle(key);

	local frame = CreateFrame("Frame", nil, parent);
	frame:EnableMouse(false);
	frame.scale = 1;

	local texture = frame:CreateTexture(nil, "ARTWORK");
	texture:SetPoint("CENTER", frame, "CENTER");
	texture:SetAtlas(style.atlas, false);
	frame.texture = texture;

	if not style.static then
		local group = texture:CreateAnimationGroup();
		group:SetLooping("REPEAT");
		local flipbook = group:CreateAnimation("FlipBook");
		flipbook:SetOrder(1);
		flipbook:SetDuration(style.duration);
		flipbook:SetFlipBookRows(style.rows);
		flipbook:SetFlipBookColumns(style.columns);
		flipbook:SetFlipBookFrames(style.frames);
		flipbook:SetFlipBookFrameWidth(0);
		flipbook:SetFlipBookFrameHeight(0);
		frame.animation = group;
	end

	frame:SetScript("OnSizeChanged", LayoutEffect);
	return frame;
end

local function SetEffectExtraAnimation(effect, key)
	if effect.activeExtra and effect.activeExtraKey ~= key then
		effect.activeExtra:Stop();
		effect.activeExtra = nil;
	end
	effect.activeExtraKey = key;

	local definition = EXTRA_BY_KEY[key];
	if not definition or not definition.build then
		effect.activeExtra = nil;
		return;
	end

	effect.extras = effect.extras or {};
	local group = effect.extras[key];
	if not group then
		group = effect:CreateAnimationGroup();
		definition.build(group);
		effect.extras[key] = group;
	end
	effect.activeExtra = group;
end

local function PlayAlert(cache, key)
	local effect = cache[key];
	if effect and effect:IsVisible() then
		local animation = effect.animation;
		if animation and not animation:IsPlaying() then
			animation:Play();
		end
		local extra = effect.activeExtra;
		if extra and not extra:IsPlaying() then
			extra:Play();
		end
	end
end

local function StopEffect(effect)
	if effect.animation then
		effect.animation:Stop();
	end
	if effect.activeExtra then
		effect.activeExtra:Stop();
	end
end

local function ConfigureEffect(effect, entry)
	local r, g, b = GetEntryColor(entry);
	effect.texture:SetDesaturated(IsEntryDesaturated(entry));
	effect.texture:SetVertexColor(r, g, b, 1);
	effect.scale = GetEntryScale(entry) / 100;
	LayoutEffect(effect);
	SetEffectExtraAnimation(effect, NormalizeExtraKey(entry.alertAnimation));
end

local function ApplyAlertStyle(parent, cache, entry, anchorTo)
	local key = NormalizeAlertKey(entry.alert);
	local effect = cache[key];
	if not effect then
		effect = CreateAlertEffect(parent, key);
		cache[key] = effect;
	end

	effect:ClearAllPoints();
	effect:SetPoint("TOPLEFT", anchorTo, "TOPLEFT");
	effect:SetPoint("BOTTOMRIGHT", anchorTo, "BOTTOMRIGHT");
	ConfigureEffect(effect, entry);

	for otherKey, otherEffect in pairs(cache) do
		otherEffect:SetShown(otherKey == key);
		if otherKey ~= key then
			StopEffect(otherEffect);
		end
	end
	PlayAlert(cache, key);
end

local pool = {};
local activeParts = {}; -- [entry] = part
local hookedButtons = {}; -- [button] = true
local applyQueued = false;
local QueueApply;
local readyPool = {};
local readyQueued = false;
local QueueReadyUpdate;

local function CreatePart(unit, filterString, candidateFilters, signature)
	local part = { targets = {}, unit = unit, signature = signature };

	local anchor = CreateFrame("Frame", nil, UIParent);
	anchor:SetSize(PRESENCE_SIZE, PRESENCE_SIZE);
	anchor:EnableMouse(false);
	part.anchor = anchor;

	local container = CreateFrame("AuraContainer", nil, UIParent, "CustomAuraContainerTemplate");
	container:SetEnabled(false);
	container:SetAuraProcessingPolicy(CustomAuraContainerAuraProcessingPolicy.None);
	container:SetPoint("TOPLEFT", anchor, "TOPLEFT");
	container:EnableMouse(false);
	part.container = container;

	local layout = { elementWidth = PRESENCE_SIZE + 1, elementHeight = PRESENCE_SIZE };
	container:AddAuraGroup(GROUP_KEY, filterString, {
		candidateFilters = candidateFilters,
		maxFrameCount = 1,
		layout = layout,
		initializeFrame = function(button)
			button:SetSize(layout.elementWidth, layout.elementHeight);
			button:SetAlpha(0);
			button:EnableMouse(false);
		end,
	});
	container:SetUnit(unit);
	container:SetEnabled(true);

	local clip = CreateFrame("Frame", nil, UIParent, "DisableUntrustedLayoutScriptsTemplate");
	clip:SetFrameStrata("HIGH");
	clip:SetClipsChildren(true);
	if clip.SetRoundLayoutToNearestPixel then
		clip:SetRoundLayoutToNearestPixel(true);
	end
	clip:EnableMouse(false);
	clip:SetPoint("TOPLEFT", container, "TOPRIGHT", -1, 0);
	clip:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", 0, 0);
	part.clip = clip;

	return part;
end

local function ConfigurePresence(part, unit, filterString, candidateFilters, signature)
	local container = part.container;
	container:SetAuraGroupMaxFrameCount(GROUP_KEY, 1);
	if part.unit ~= unit then
		container:SetUnit(unit);
	end
	container:SetAuraGroupFilterString(GROUP_KEY, filterString);
	if part.signature ~= signature then
		container:SetAuraGroupCandidateFilters(GROUP_KEY, candidateFilters);
	else
		container:UpdateAllAuras();
	end
	part.unit = unit;
	part.signature = signature;
end

local function AcquirePart(unit, filterString, candidateFilters, signature)
	local part = table.remove(pool);
	if not part then
		return CreatePart(unit, filterString, candidateFilters, signature);
	end
	part.container:Show();
	ConfigurePresence(part, unit, filterString, candidateFilters, signature);
	return part;
end

local function CreateReadyPart()
	local part = { targets = {}, unit = READY_UNIT, isReady = true, isReadyNow = false };

	local anchor = CreateFrame("Frame", nil, UIParent);
	anchor:SetSize(PRESENCE_SIZE, PRESENCE_SIZE);
	anchor:EnableMouse(false);
	part.anchor = anchor;

	local clip = CreateFrame("Frame", nil, UIParent, "DisableUntrustedLayoutScriptsTemplate");
	clip:SetFrameStrata("HIGH");
	clip:SetClipsChildren(true);
	if clip.SetRoundLayoutToNearestPixel then
		clip:SetRoundLayoutToNearestPixel(true);
	end
	clip:EnableMouse(false);
	clip:SetPoint("TOPLEFT", anchor, "TOPLEFT");
	clip:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT");
	clip:Hide();
	part.clip = clip;

	local cooldown = CreateFrame("Cooldown", nil, UIParent, "CooldownFrameTemplate");
	cooldown:SetSize(1, 1);
	cooldown:SetPoint("CENTER", anchor, "CENTER");
	cooldown:SetAlpha(0);
	cooldown:EnableMouse(false);
	cooldown:SetDrawSwipe(false);
	cooldown:SetDrawEdge(false);
	cooldown:SetDrawBling(false);
	cooldown:SetHideCountdownNumbers(true);
	cooldown:HookScript("OnCooldownDone", function()
		QueueReadyUpdate();
	end);
	part.cooldown = cooldown;

	return part;
end

local function ReleasePart(part)
	part.entry = nil;
	part.button = nil;
	part.alertKey = nil;
	part.alertSignature = nil;
	part.clip:Hide();
	if part.isReady then
		part.isReadyNow = false;
		part.prevReady = nil;
		part.recheckToken = (part.recheckToken or 0) + 1;
		part.cooldown:Clear();
		table.insert(readyPool, part);
		return;
	end
	part.container:SetAuraGroupMaxFrameCount(GROUP_KEY, 0);
	part.container:Hide();
	table.insert(pool, part);
end

local inCombat = UnitAffectingCombat("player");

local function ReadValue(value)
	if value == nil or (issecretvalue(value)) then
		return nil;
	end
	return value;
end

local function IsGCDCooldown(info, start, duration)
	local onGCD = info and ReadValue(info.isOnGCD);
	if onGCD ~= nil then
		return onGCD and true or false;
	end
	if start and duration then
		local gcd = C_Spell.GetSpellCooldown(GCD_SPELL_ID);
		if gcd and not issecretvalue(gcd) then
			local gcdActive = ReadValue(gcd.isOnGCD);
			local gcdStart, gcdDuration = ReadValue(gcd.startTime), ReadValue(gcd.duration);
			if gcdActive ~= nil and gcdStart and gcdDuration then
				return gcdActive and math.abs(start - gcdStart) < 0.05 and math.abs(duration - gcdDuration) < 0.05 or false;
			end
		end
	end
	return nil;
end

local function ScheduleReadyRecheck(part, delay)
	local token = part.recheckToken;
	C_Timer.After(delay + 0.05, function()
		if part.recheckToken == token and part.entry then
			QueueReadyUpdate();
		end
	end);
end

local function EvaluateReady(part, button)
	part.recheckToken = (part.recheckToken or 0) + 1;

	local slot = button and button.action;
	if not slot or not C_ActionBar then -- probably not super necessary but whonose
		return false;
	end

	local info = C_ActionBar.GetActionCooldown(slot);
	if info and issecretvalue(info) then
		info = nil;
	end

	if info then
		local start, duration = ReadValue(info.startTime), ReadValue(info.duration);
		if start and duration then
			part.cooldown:Clear();
			if duration <= 0 or IsGCDCooldown(info, start, duration) == true then
				return true;
			end
			local remain = duration - (GetTime() - start);
			if remain <= READY_MARGIN then
				return true;
			end
			ScheduleReadyRecheck(part, remain);
			return false;
		end
	end

	local running;
	local durationObject = C_ActionBar.GetActionCooldownDuration(slot);
	if durationObject then
		part.cooldown:SetCooldownFromDurationObject(durationObject, true);
		running = part.cooldown:IsShown();
	elseif button.cooldown and button.cooldown.IsShown then
		running = button.cooldown:IsShown();
	else
		return false;
	end

	if running then
		return IsGCDCooldown(info) == true;
	end
	return true;
end

local function PlayReadySound(part, isReadyNow)
	local entry = part.entry;
	local button = part.button;
	if not entry or not AuraDataAddon.Sounds or not button or not button:IsVisible() then
		return;
	end
	if entry.combatOnly and not inCombat then
		return;
	end
	local file = AuraDataAddon.Sounds.Resolve(entry, isReadyNow and "soundShown" or "soundHidden");
	if file then
		PlaySoundFile(file, "Master");
	end
end

local function RefreshReadyPart(part)
	local isReadyNow = false;
	if part.button then
		isReadyNow = EvaluateReady(part, part.button) and true or false;
	end
	local previous = part.prevReady;
	part.isReadyNow = isReadyNow;
	part.prevReady = isReadyNow;
	if previous ~= nil and previous ~= isReadyNow then
		PlayReadySound(part, isReadyNow);
	end
end

local function UpdatePartVisibility(part)
	local show = part.button ~= nil and part.button:IsVisible();
	if show and part.isReady then
		show = part.isReadyNow;
	end
	if show and part.unit == "target" then
		show = UnitExists("target") and UnitCanAttack("player", "target") and not UnitIsDead("target");
	end
	local entry = part.entry;
	if show and entry then
		if entry.combatOnly and not inCombat then
			show = false;
		end
	end
	part.clip:SetShown(show and true or false);
	if show and part.alertKey then
		PlayAlert(part.targets, part.alertKey);
	end
end

local function UpdateAllPartVisibility()
	for _, part in pairs(activeParts) do
		UpdatePartVisibility(part);
	end
end

local function UpdateAllReady()
	readyQueued = false;
	for _, part in pairs(activeParts) do
		if part.isReady then
			RefreshReadyPart(part);
			UpdatePartVisibility(part);
		end
	end
end

QueueReadyUpdate = function()
	if readyQueued then
		return;
	end
	readyQueued = true;
	RunNextFrame(UpdateAllReady);
end

local function GetSpellAndItemForAction(action)
	local actionType, actionID, subType = GetActionInfo(action);
	if actionType == "spell" then
		return actionID, nil;
	elseif actionType == "item" then
		return nil, actionID;
	elseif actionType == "macro" then
		if subType == "spell" then
			return actionID, nil;
		end
		local spellID = GetMacroSpell(actionID);
		if spellID then
			return spellID, nil;
		end
		local _, itemLink = GetMacroItem(actionID);
		if itemLink then
			return nil, tonumber(itemLink:match("item:(%d+)"));
		end
	end
	return nil, nil;
end

local function OnButtonVisibilityChanged()
	QueueApply();
end

local function ScanActionButtons()
	local bySpell, byItem = {}, {};
	for _, prefix in ipairs(BAR_PREFIXES) do
		for i = 1, BUTTONS_PER_BAR do
			local button = _G[prefix .. i];
			if button then
				if not hookedButtons[button] then
					hookedButtons[button] = true;
					button:HookScript("OnShow", OnButtonVisibilityChanged);
					button:HookScript("OnHide", OnButtonVisibilityChanged);
				end
				if button.action and button:IsVisible() then
					local spellID, itemID = GetSpellAndItemForAction(button.action);
					if spellID and not bySpell[spellID] then
						bySpell[spellID] = button;
					end
					if itemID and not byItem[itemID] then
						byItem[itemID] = button;
					end
				end
			end
		end
	end
	return bySpell, byItem;
end

local function ApplyReminders()
	applyQueued = false;
	if not ActionAuras_DB then
		return;
	end

	local bySpell, byItem = ScanActionButtons();
	local used = {};

	for _, entry in ipairs(GetReminderList()) do
		if IsEntryUsable(entry) then
			local button = ((entry.actionType == "item") and byItem or bySpell)[entry.actionID];
			if button then
				used[entry] = true;

				local isReady = entry.unit == READY_UNIT;
				local part = activeParts[entry];

				if part and (part.isReady and true or false) ~= isReady then
					ReleasePart(part);
					activeParts[entry] = nil;
					part = nil;
					if AuraDataAddon.Sounds then
						AuraDataAddon.Sounds.Release(entry);
					end
				end

				local unit, filterString, candidateFilters, signature;
				if isReady then
					unit = READY_UNIT;
					if not part then
						part = table.remove(readyPool) or CreateReadyPart();
						activeParts[entry] = part;
					end
				else
					unit, filterString, candidateFilters, signature = BuildPresenceConfig(entry);
					if not part then
						part = AcquirePart(unit, filterString, candidateFilters, signature);
						activeParts[entry] = part;
					elseif part.signature ~= signature then
						ConfigurePresence(part, unit, filterString, candidateFilters, signature);
					end
				end

				local alertKey = NormalizeAlertKey(entry.alert);
				local alertSignature = GetAlertSignature(entry);
				if part.button ~= button then
					part.prevReady = nil;
					part.anchor:ClearAllPoints();
					part.anchor:SetPoint("CENTER", button, "CENTER");
				end
				if part.button ~= button or part.alertSignature ~= alertSignature then
					ApplyAlertStyle(part.clip, part.targets, entry, button);
				end

				part.entry = entry;
				part.button = button;
				part.alertKey = alertKey;
				part.alertSignature = alertSignature;
				if isReady then
					RefreshReadyPart(part);
				end
				UpdatePartVisibility(part);

				if not isReady and AuraDataAddon.Sounds then
					AuraDataAddon.Sounds.Sync(entry, unit, entry.auras, entry, AuraDataAddon.Sounds.ReminderSpec);
				end
			end
		end
	end

	for entry, part in pairs(activeParts) do
		if not used[entry] then
			ReleasePart(part);
			activeParts[entry] = nil;
			if AuraDataAddon.Sounds then
				AuraDataAddon.Sounds.Release(entry);
			end
		end
	end
end

QueueApply = function()
	if applyQueued then
		return;
	end
	applyQueued = true;
	RunNextFrame(ApplyReminders);
end
AuraDataAddon.RefreshReminders = QueueApply;

local eventFrame = CreateFrame("Frame");
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD");
eventFrame:RegisterEvent("ACTIONBAR_SLOT_CHANGED");
eventFrame:RegisterEvent("ACTIONBAR_PAGE_CHANGED");
eventFrame:RegisterEvent("UPDATE_BONUS_ACTIONBAR");
eventFrame:RegisterEvent("SPELLS_CHANGED");
eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED");
eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED");
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED");
eventFrame:RegisterEvent("ACTIONBAR_UPDATE_COOLDOWN");
eventFrame:RegisterEvent("SPELL_UPDATE_COOLDOWN");
eventFrame:RegisterEvent("SPELL_UPDATE_CHARGES");
eventFrame:RegisterEvent("BAG_UPDATE_COOLDOWN");
eventFrame:SetScript("OnEvent", function(_, event)
	if event == "ACTIONBAR_UPDATE_COOLDOWN" or event == "SPELL_UPDATE_COOLDOWN"
		or event == "SPELL_UPDATE_CHARGES" or event == "BAG_UPDATE_COOLDOWN" then
		QueueReadyUpdate();
		return;
	end
	if event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
		inCombat = (event == "PLAYER_REGEN_DISABLED");
		UpdateAllPartVisibility();
		QueueReadyUpdate();
		return;
	end
	if event == "PLAYER_ENTERING_WORLD" then
		inCombat = UnitAffectingCombat("player") and true or false;
	end
	if event == "PLAYER_TARGET_CHANGED" then
		for _, part in pairs(activeParts) do
			if part.unit == "target" then
				part.container:UpdateAllAuras();
				UpdatePartVisibility(part);
			end
		end
		return;
	end
	if event == "SPELLS_CHANGED" and AuraDataAddon.RefreshRemindersUI then
		AuraDataAddon.RefreshRemindersUI();
	end
	QueueApply();
end);

local ROW_HEIGHT = 40;
local ROW_ICON_SIZE = 28;
local EDITOR_WIDTH = 300;
local EDITOR_GAP = 3;
local EDITOR_ICON_SIZE = 32;
local PREVIEW_SIZE = 44;
local CONTENT_WIDTH = EDITOR_WIDTH - 42;
local CONTENT_HEIGHT = 580;
local UNKNOWN_ICON = 134400;

local HINT_TEXT = "[PH] Highlights an action button while an aura is missing or while the action is ready.";
local EMPTY_TEXT = "[PH] No reminders added yet.";

local function GetActionDisplay(entry)
	local id = entry.actionID;
	if not IsValidID(id) then
		return nil, nil;
	end
	if entry.actionType == "item" then
		local name = C_Item.GetItemNameByID(id);
		if not name then
			RequestItemData(id);
		end
		return name, C_Item.GetItemIconByID(id);
	end
	local info = C_Spell.GetSpellInfo(id);
	if info then
		return info.name, info.iconID;
	end
	return nil, nil;
end

local function GetAuraNames(entry)
	local names = {};
	for _, auraID in ipairs(entry.auras or {}) do
		if IsValidID(auraID) then
			local info = C_Spell.GetSpellInfo(auraID);
			table.insert(names, info and info.name or string.format("#%d", auraID));
		end
	end
	return names;
end

local function JoinIDs(list)
	return table.concat(list or {}, ", ");
end

local HEADER_HEIGHT = 24;

local CATEGORIES = {
	{ key = "items", title = "[PH] Items" },
	{ key = "learned", title = "[PH] Learned Spells" },
	{ key = "unlearned", title = "[PH] Unlearned Spells" },
};

local function GetEntryCategory(entry)
	if entry.actionType == "item" then
		return "items";
	end
	if IsValidID(entry.actionID) and not C_SpellBook.IsSpellKnown(entry.actionID) then
		return "unlearned";
	end
	return "learned";
end

local function BuildRows(owner)
	local buckets = {};
	for _, category in ipairs(CATEGORIES) do
		buckets[category.key] = {};
	end

	for index, entry in ipairs(GetReminderList()) do
		local name = GetActionDisplay(entry);
		table.insert(buckets[GetEntryCategory(entry)], {
			entry = entry,
			owner = owner,
			sortName = name or "",
			index = index,
		});
	end

	local rows = {};
	for _, category in ipairs(CATEGORIES) do
		local list = buckets[category.key];
		if #list > 0 then
			table.sort(list, function(a, b)
				local result = strcmputf8i(a.sortName, b.sortName);
				if result ~= 0 then
					return result < 0;
				end
				return a.index < b.index;
			end);
			table.insert(rows, { isHeader = true, title = category.title, count = #list });
			for _, row in ipairs(list) do
				table.insert(rows, row);
			end
		end
	end
	return rows;
end

local function HeaderInitializer(header, data)
	if not header.initialized then
		header.initialized = true;

		local label = header:CreateFontString(nil, "OVERLAY", "GameFontNormal");
		label:SetPoint("LEFT", header, "LEFT", 10, -2);
		header.label = label;

		local line = header:CreateTexture(nil, "ARTWORK");
		line:SetColorTexture(1, 1, 1, 0.15);
		line:SetHeight(1);
		line:SetPoint("BOTTOMLEFT", header, "BOTTOMLEFT", 8, 1);
		line:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", -8, 1);
	end
	header.label:SetText(string.format("%s (%d)", data.title, data.count));
end

local function ShowRowTooltip(row, entry)
	GameTooltip:SetOwner(row, "ANCHOR_RIGHT");
	local name = GetActionDisplay(entry);
	GameTooltip:SetText(name or "[PH] New Reminder", 1, 1, 1);

	local auraNames = GetAuraNames(entry);
	if entry.unit == READY_UNIT then
		GameTooltip:AddLine("[PH] Alerts when the action is ready", 0.7, 0.7, 0.7, true);
	elseif #auraNames > 0 then
		GameTooltip:AddLine("[PH] Alerts when missing: " .. table.concat(auraNames, ", "), 0.7, 0.7, 0.7, true);
	end
	GameTooltip:AddLine(" ");
	GameTooltip:AddLine("[PH] Click to edit", 0.5, 0.8, 1);
	GameTooltip:AddLine("[PH] Shift-click to enable / disable", 0.5, 0.8, 1);
	GameTooltip:Show();
end

local function RowInitializer(row, data)
	if not row.initialized then
		row.initialized = true;
		row:RegisterForClicks("LeftButtonUp");

		local selected = row:CreateTexture(nil, "BACKGROUND");
		selected:SetAllPoints(row);
		selected:SetColorTexture(1, 0.82, 0, 0.15);
		selected:Hide();
		row.selectedTexture = selected;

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
				row.data.owner.Delete(row.data.entry);
			end
		end);
		row.deleteButton = deleteButton;

		local icon = row:CreateTexture(nil, "ARTWORK");
		icon:SetSize(ROW_ICON_SIZE, ROW_ICON_SIZE);
		icon:SetPoint("LEFT", row, "LEFT", 8, 0);
		row.icon = icon;

		local soundIcon = row:CreateTexture(nil, "OVERLAY");
		soundIcon:SetSize(14, 14);
		soundIcon:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 3, -3);
		soundIcon:SetAtlas("common-dropdown-icon-sound-on");
		row.soundIcon = soundIcon;

		local title = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight");
		title:SetPoint("TOPLEFT", icon, "TOPRIGHT", 8, 0);
		title:SetPoint("RIGHT", deleteButton, "LEFT", -8, 0);
		title:SetJustifyH("LEFT");
		title:SetWordWrap(false);
		row.title = title;

		local subtitle = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall");
		subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2);
		subtitle:SetPoint("RIGHT", deleteButton, "LEFT", -8, 0);
		subtitle:SetJustifyH("LEFT");
		subtitle:SetWordWrap(false);
		row.subtitle = subtitle;

		row:SetScript("OnClick", function(self)
			local rowData = self.data;
			if not rowData then
				return;
			end
			if IsShiftKeyDown() then
				rowData.entry.disabled = not rowData.entry.disabled;
				rowData.owner.Changed();
				if rowData.owner.selected == rowData.entry then
					rowData.owner.Editor:SetEntry(rowData.entry);
				end
			elseif rowData.owner.selected == rowData.entry then
				rowData.owner.ClearSelection();
			else
				rowData.owner.Select(rowData.entry);
			end
		end);
		row:SetScript("OnEnter", function(self)
			if self.data then
				ShowRowTooltip(self, self.data.entry);
			end
		end);
		row:SetScript("OnLeave", function()
			GameTooltip:Hide();
		end);
	end

	row.data = data;
	local entry = data.entry;
	local name, texture = GetActionDisplay(entry);
	local auraNames = GetAuraNames(entry);

	row.icon:SetTexture(texture or UNKNOWN_ICON);
	row.icon:SetDesaturated(entry.disabled and true or false);
	row.soundIcon:SetShown(AuraDataAddon.Sounds ~= nil and AuraDataAddon.Sounds.HasSound(entry));
	row.title:SetText(name or "[PH] Select an action");
	if entry.unit == READY_UNIT then
		row.subtitle:SetText("[PH] Alerts when ready");
	else
		row.subtitle:SetText(#auraNames > 0 and ("[PH] Missing: " .. table.concat(auraNames, ", ")) or "[PH] No aura set");
	end
	row.selectedTexture:SetShown(data.owner.selected == entry);

	if entry.disabled then
		row.title:SetTextColor(GRAY_FONT_COLOR:GetRGB());
		row.subtitle:SetTextColor(GRAY_FONT_COLOR:GetRGB());
	elseif not IsEntryUsable(entry) then
		row.title:SetTextColor(RED_FONT_COLOR:GetRGB());
		row.subtitle:SetTextColor(GRAY_FONT_COLOR:GetRGB());
	else
		row.title:SetTextColor(HIGHLIGHT_FONT_COLOR:GetRGB());
		row.subtitle:SetTextColor(GRAY_FONT_COLOR:GetRGB());
	end
end

local function CreateLabel(parent, text)
	local label = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
	label:SetJustifyH("LEFT");
	label:SetText(text);
	return label;
end

local function CreateCheckbox(parent, text)
	local checkbox = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate");
	checkbox:SetSize(24, 24);
	checkbox.Label = checkbox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
	checkbox.Label:SetPoint("LEFT", checkbox, "RIGHT", 4, 0);
	checkbox.Label:SetText(text);
	return checkbox;
end

local function CreateTooltipHook(frame, text)
	frame:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
		GameTooltip:SetText(text, 1, 1, 1, 1, true);
		GameTooltip:Show();
	end);
	frame:SetScript("OnLeave", function()
		GameTooltip:Hide();
	end);
end

local function CreateReminderEditor(settingsFrame, owner)
	local editor = CreateFrame("Frame", "ActionAuraReminderEditFrame", settingsFrame, "DialogBorderTemplate");
	editor:SetPoint("TOPLEFT", settingsFrame, "TOPRIGHT", EDITOR_GAP, 0);
	editor:SetPoint("BOTTOMRIGHT", settingsFrame, "BOTTOMRIGHT", EDITOR_GAP + EDITOR_WIDTH, 0);
	editor:SetFrameStrata(settingsFrame:GetFrameStrata());
	editor:Hide();

	local closeButton = CreateFrame("Button", nil, editor, "UIPanelCloseButton");
	closeButton:SetPoint("TOPRIGHT", editor, "TOPRIGHT", 0, 0);
	closeButton:SetScript("OnClick", function()
		owner.ClearSelection();
	end);

	-- header
	local icon = editor:CreateTexture(nil, "ARTWORK");
	icon:SetSize(EDITOR_ICON_SIZE, EDITOR_ICON_SIZE);
	icon:SetPoint("TOPLEFT", editor, "TOPLEFT", 16, -16);

	local preview = CreateFrame("Frame", nil, editor);
	preview:SetSize(PREVIEW_SIZE, PREVIEW_SIZE);
	preview:SetPoint("TOPRIGHT", editor, "TOPRIGHT", -42, -12);
	preview.targets = {};
	local previewBG = preview:CreateTexture(nil, "BACKGROUND");
	previewBG:SetAllPoints();
	previewBG:SetColorTexture(0, 0, 0, 0.8);
	local previewIcon = preview:CreateTexture(nil, "ARTWORK");
	previewIcon:SetAllPoints();
	previewIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93);
	CreateTooltipHook(preview, "[PH] Alert preview");

	local nameText = editor:CreateFontString(nil, "ARTWORK", "GameFontNormal");
	nameText:SetPoint("LEFT", icon, "RIGHT", 8, 0);
	nameText:SetPoint("RIGHT", preview, "LEFT", -8, 0);
	nameText:SetJustifyH("LEFT");
	nameText:SetWordWrap(false);

	local scroll = CreateFrame("ScrollFrame", nil, editor, "ScrollFrameTemplate");
	scroll:SetPoint("TOPLEFT", editor, "TOPLEFT", 12, -(16 + EDITOR_ICON_SIZE + 8));
	scroll:SetPoint("BOTTOMRIGHT", editor, "BOTTOMRIGHT", -30, 48);
	scroll.ScrollBar:ClearAllPoints();
	scroll.ScrollBar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 6, 0);
	scroll.ScrollBar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 6, 0);

	local content = CreateFrame("Frame", nil, scroll);
	content:SetSize(CONTENT_WIDTH, CONTENT_HEIGHT);
	scroll:SetScrollChild(content);

	-- action
	local actionLabel = CreateLabel(content, "[PH] Action on your bars");
	actionLabel:SetPoint("TOPLEFT", content, "TOPLEFT", 4, -8);

	local typeDropdown = CreateFrame("DropdownButton", nil, content, "WowStyle1DropdownTemplate");
	typeDropdown:SetPoint("TOPLEFT", actionLabel, "BOTTOMLEFT", 0, -4);
	typeDropdown:SetWidth(100);

	local actionEdit = CreateFrame("EditBox", nil, content, "InputBoxTemplate");
	actionEdit:SetSize(CONTENT_WIDTH - 4 - 100 - 20 - 2, 20);
	actionEdit:SetPoint("LEFT", typeDropdown, "RIGHT", 20, 0);
	actionEdit:SetAutoFocus(false);
	actionEdit:SetMaxLetters(10);
	actionEdit:SetNumeric(true);
	CreateTooltipHook(actionEdit, "[PH] The spell or item ID of the action to highlight. Press Enter to apply.");

	-- auras
	local AURA_LABEL_TEXT = "[PH] Aura IDs (alert shows when none are present)";
	local auraLabel = CreateLabel(content, AURA_LABEL_TEXT);
	auraLabel:SetPoint("TOPLEFT", typeDropdown, "BOTTOMLEFT", 0, -14);
	auraLabel:SetPoint("RIGHT", content, "RIGHT", -4, 0);

	local auraEdit = CreateFrame("EditBox", nil, content, "InputBoxTemplate");
	auraEdit:SetSize(CONTENT_WIDTH - 4 - 6 - 2, 20);
	auraEdit:SetPoint("TOPLEFT", auraLabel, "BOTTOMLEFT", 6, -6);
	auraEdit:SetAutoFocus(false);
	CreateTooltipHook(auraEdit, "[PH] Aura spell IDs separated by commas. The alert hides as soon as any of them is present.");

	local auraNames = content:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall");
	auraNames:SetPoint("TOPLEFT", auraEdit, "BOTTOMLEFT", -6, -4);
	auraNames:SetPoint("RIGHT", content, "RIGHT", -4, 0);
	auraNames:SetJustifyH("LEFT");
	auraNames:SetWordWrap(true);

	-- unit / source
	local unitLabel = CreateLabel(content, "[PH] Check Aura On");
	unitLabel:SetPoint("TOPLEFT", auraNames, "BOTTOMLEFT", 0, -14);

	local unitDropdown = CreateFrame("DropdownButton", nil, content, "WowStyle1DropdownTemplate");
	unitDropdown:SetPoint("TOPLEFT", unitLabel, "BOTTOMLEFT", 0, -4);
	unitDropdown:SetWidth(EDITOR_WIDTH - 50);

	local sourceCheckbox = CreateCheckbox(content, "[PH] Count auras from any source");
	sourceCheckbox:SetPoint("TOPLEFT", unitDropdown, "BOTTOMLEFT", -6, -6);
	CreateTooltipHook(sourceCheckbox, "[PH] When unchecked, only auras you (or your pet) applied count as present.");

	local combatCheckbox = CreateCheckbox(content, "[PH] Only show in combat");
	combatCheckbox:SetPoint("TOPLEFT", sourceCheckbox, "BOTTOMLEFT", 0, -2);
	CreateTooltipHook(combatCheckbox, "[PH] When checked, the reminder is only displayed while you are in combat.");

	-- separator
	local separator = CreateFrame("Frame", nil, content);
	separator:SetHeight(1);
	separator:SetPoint("TOPLEFT", combatCheckbox, "BOTTOMLEFT", 6, -10);
	separator:SetPoint("RIGHT", content, "RIGHT", -4, 0);
	separator.Line = separator:CreateTexture(nil, "ARTWORK");
	separator.Line:SetAllPoints();
	separator.Line:SetColorTexture(1, 1, 1, 0.15);

	-- alert style
	local alertLabel = CreateLabel(content, "[PH] Alert Style");
	alertLabel:SetPoint("TOPLEFT", separator, "BOTTOMLEFT", 0, -10);

	local alertDropdown = CreateFrame("DropdownButton", nil, content, "WowStyle1DropdownTemplate");
	alertDropdown:SetPoint("TOPLEFT", alertLabel, "BOTTOMLEFT", 0, -4);
	alertDropdown:SetWidth(EDITOR_WIDTH - 50);

	-- alert color
	local colorSwatch = CreateFrame("Button", nil, content, "ColorSwatchTemplate");
	colorSwatch:SetPoint("TOPLEFT", alertDropdown, "BOTTOMLEFT", 0, -10);
	colorSwatch:RegisterForClicks("AnyUp");

	local colorText = CreateLabel(content, "[PH] Alert Color");
	colorText:SetPoint("LEFT", colorSwatch, "RIGHT", 8, 0);

	local desaturateCheckbox = CreateCheckbox(content, "[PH] Desaturate texture");
	desaturateCheckbox:SetPoint("TOPLEFT", colorSwatch, "BOTTOMLEFT", -6, -6);
	CreateTooltipHook(desaturateCheckbox, "[PH] Removes the texture's own colors so the alert color tints it evenly.");

	-- alert size
	local sizeLabel = CreateLabel(content, "[PH] Alert Size");
	sizeLabel:SetPoint("TOPLEFT", desaturateCheckbox, "BOTTOMLEFT", 6, -8);

	local sizeValue = content:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
	sizeValue:SetJustifyH("RIGHT");

	local sizeSlider = CreateFrame("Frame", nil, content, "MinimalSliderWithSteppersTemplate");
	sizeSlider:SetPoint("TOPLEFT", sizeLabel, "BOTTOMLEFT", 0, -6);
	sizeSlider:SetWidth(EDITOR_WIDTH - 60);
	sizeValue:SetPoint("TOPRIGHT", sizeSlider, "TOPRIGHT", 0, 18);
	do
		local options = Settings.CreateSliderOptions(ALERT_SCALE_MIN, ALERT_SCALE_MAX, ALERT_SCALE_STEP);
		sizeSlider:Init(ALERT_SCALE_DEFAULT, options.minValue, options.maxValue, options.steps, options.formatters);
	end
	local sizeTooltipHost = CreateFrame("Frame", nil, content);
	sizeTooltipHost:SetAllPoints(sizeLabel);
	sizeTooltipHost:EnableMouse(true);
	CreateTooltipHook(sizeTooltipHost, "[PH] Scales the alert relative to the action button. Large sizes are clipped at the edge of the reminder area.");

	-- extra animation
	local animLabel = CreateLabel(content, "[PH] Extra Animation");
	animLabel:SetPoint("TOPLEFT", sizeSlider, "BOTTOMLEFT", 0, -12);

	local animDropdown = CreateFrame("DropdownButton", nil, content, "WowStyle1DropdownTemplate");
	animDropdown:SetPoint("TOPLEFT", animLabel, "BOTTOMLEFT", 0, -4);
	animDropdown:SetWidth(EDITOR_WIDTH - 50);

	-- sounds
	local SOUND_DROPDOWN_WIDTH = math.floor((EDITOR_WIDTH - 50 - 10) / 2);

	local soundShownLabel = CreateLabel(content, "[PH] Sound When Shown");
	soundShownLabel:SetPoint("TOPLEFT", animDropdown, "BOTTOMLEFT", 0, -14);

	local soundShownDropdown = CreateFrame("DropdownButton", nil, content, "WowStyle1DropdownTemplate");
	soundShownDropdown:SetPoint("TOPLEFT", soundShownLabel, "BOTTOMLEFT", 0, -4);
	soundShownDropdown:SetWidth(SOUND_DROPDOWN_WIDTH);

	local soundHiddenLabel = CreateLabel(content, "[PH] Sound When Hidden");
	soundHiddenLabel:SetPoint("TOPLEFT", soundShownLabel, "TOPLEFT", SOUND_DROPDOWN_WIDTH + 10, 0);

	local soundHiddenDropdown = CreateFrame("DropdownButton", nil, content, "WowStyle1DropdownTemplate");
	soundHiddenDropdown:SetPoint("TOPLEFT", soundHiddenLabel, "BOTTOMLEFT", 0, -4);
	soundHiddenDropdown:SetWidth(SOUND_DROPDOWN_WIDTH);

	local disableCheckbox = CreateCheckbox(content, "[PH] Disable Reminder");
	disableCheckbox:SetPoint("TOPLEFT", soundShownDropdown, "BOTTOMLEFT", -6, -10);

	local deleteButton = CreateFrame("Button", nil, editor, "UIPanelButtonTemplate");
	deleteButton:SetSize(140, 22);
	deleteButton:SetPoint("BOTTOM", editor, "BOTTOM", 0, 18);
	deleteButton:SetText("[PH] Delete Reminder");
	SetupShiftDelete(deleteButton, "[PH] Delete Reminder", function()
		if editor.entry then
			owner.Delete(editor.entry);
		end
	end, true);

	-- behaviour
	function editor:RefreshHeader()
		local entry = self.entry;
		if not entry then
			return;
		end
		local name, texture = GetActionDisplay(entry);
		icon:SetTexture(texture or UNKNOWN_ICON);
		previewIcon:SetTexture(texture or UNKNOWN_ICON);
		nameText:SetText(name or "[PH] New Reminder");

		local names = GetAuraNames(entry);
		auraNames:SetText(#names > 0 and table.concat(names, ", ") or "");
	end

	function editor:RefreshPreview()
		if not self.entry then
			return;
		end
		ApplyAlertStyle(preview, preview.targets, self.entry, preview);
	end

	function editor:RefreshAlertControls()
		local entry = self.entry;
		if not entry then
			return;
		end
		local wasSuppressed = self.suppress;
		self.suppress = true;

		local r, g, b = GetEntryColor(entry);
		if colorSwatch.Color then
			colorSwatch.Color:SetVertexColor(r, g, b, 1);
		end
		desaturateCheckbox:SetChecked(IsEntryDesaturated(entry));

		local scale = GetEntryScale(entry);
		sizeSlider:SetValue(scale);
		sizeValue:SetText(string.format("%d%%", scale));

		self.suppress = wasSuppressed;
	end

	function editor:RefreshModeControls()
		local entry = self.entry;
		if not entry then
			return;
		end
		local isReady = entry.unit == READY_UNIT;
		local color = isReady and GRAY_FONT_COLOR or HIGHLIGHT_FONT_COLOR;
		auraLabel:SetText(isReady and "[PH] Aura IDs (not used for Action ready)" or AURA_LABEL_TEXT);
		auraLabel:SetTextColor(color:GetRGB());
		auraEdit:SetEnabled(not isReady);
		auraNames:SetShown(not isReady);
		sourceCheckbox:SetEnabled(not isReady);
		sourceCheckbox.Label:SetTextColor(color:GetRGB());
	end

	function editor:SetEntry(entry)
		self.entry = entry;
		if not entry then
			return;
		end
		self.suppress = true;

		actionEdit:SetText(IsValidID(entry.actionID) and tostring(entry.actionID) or "");
		auraEdit:SetText(JoinIDs(entry.auras));
		sourceCheckbox:SetChecked(entry.anySource and true or false);
		combatCheckbox:SetChecked(entry.combatOnly and true or false);
		disableCheckbox:SetChecked(entry.disabled and true or false);
		typeDropdown:GenerateMenu();
		unitDropdown:GenerateMenu();
		alertDropdown:GenerateMenu();
		animDropdown:GenerateMenu();
		self:RefreshAlertControls();
		soundShownDropdown:GenerateMenu();
		soundHiddenDropdown:GenerateMenu();
		self:RefreshHeader();
		self:RefreshPreview();
		self:RefreshModeControls();

		self.suppress = false;
	end

	local function Changed()
		editor:RefreshHeader();
		owner.Changed();
	end

	local function ApplyActionID()
		local entry = editor.entry;
		if editor.suppress or not entry then
			return;
		end
		local id = tonumber(actionEdit:GetText());
		id = IsValidID(id) and id or 0;
		actionEdit:SetText(id > 0 and tostring(id) or "");
		if id ~= entry.actionID then
			entry.actionID = id;
			Changed();
		end
	end
	actionEdit:SetScript("OnEnterPressed", function(eb)
		ApplyActionID();
		eb:ClearFocus();
	end);
	actionEdit:SetScript("OnEditFocusLost", ApplyActionID);

	local function ApplyAuras()
		local entry = editor.entry;
		if editor.suppress or not entry then
			return;
		end
		local list, seen = {}, {};
		for token in auraEdit:GetText():gmatch("[^,%s]+") do
			local id = tonumber(token);
			if IsValidID(id) and not seen[id] then
				seen[id] = true;
				table.insert(list, id);
			end
		end
		auraEdit:SetText(JoinIDs(list));
		if JoinIDs(list) ~= JoinIDs(entry.auras) then
			entry.auras = list;
			Changed();
		end
	end
	auraEdit:SetScript("OnEnterPressed", function(eb)
		ApplyAuras();
		eb:ClearFocus();
	end);
	auraEdit:SetScript("OnEditFocusLost", ApplyAuras);

	typeDropdown:SetupMenu(function(_, root)
		for _, key in ipairs({ "spell", "item" }) do
			root:CreateRadio(ACTION_TYPE_NAMES[key],
				function() return editor.entry and editor.entry.actionType == key; end,
				function()
					if editor.entry then
						editor.entry.actionType = key;
						Changed();
					end
				end
			);
		end
	end);

	unitDropdown:SetupMenu(function(_, root)
		for _, key in ipairs({ "player", "target", READY_UNIT }) do
			root:CreateRadio(UNIT_NAMES[key],
				function() return editor.entry and (editor.entry.unit or DEFAULT_UNIT) == key; end,
				function()
					local entry = editor.entry;
					if not entry or entry.unit == key then
						return;
					end
					entry.unit = key;
					if key ~= READY_UNIT then
						entry.anySource = (key == "player");
					end
					sourceCheckbox:SetChecked(entry.anySource and true or false);
					editor:RefreshModeControls();
					Changed();
				end
			);
		end
	end);

	alertDropdown:SetupMenu(function(_, root)
		root:SetScrollMode(300);
		for _, style in ipairs(ALERT_STYLES) do
			root:CreateRadio(style.name,
				function() return editor.entry and NormalizeAlertKey(editor.entry.alert) == style.key; end,
				function()
					if editor.entry then
						editor.entry.alert = style.key;
						editor:RefreshAlertControls();
						editor:RefreshPreview();
						Changed();
					end
				end
			);
		end
	end);

	local function AlertAppearanceChanged()
		editor:RefreshAlertControls();
		editor:RefreshPreview();
		QueueApply();
	end

	colorSwatch:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
		GameTooltip:SetText("[PH] Alert Color", 1, 1, 1);
		GameTooltip:AddLine("[PH] Left-Click to open Color Picker", 1, 1, 1);
		GameTooltip:AddLine("[PH] Right-Click for color options", 1, 1, 1);
		GameTooltip:Show();
	end);
	colorSwatch:SetScript("OnLeave", GameTooltip_Hide);
	local function ApplyAlertColor(entry, r, g, b)
		if r == nil then
			entry.alertColor = nil;
		else
			entry.alertColor = { r = r, g = g, b = b };
		end
		if editor.entry == entry then
			AlertAppearanceChanged();
		else
			QueueApply();
		end
	end

	colorSwatch:SetScript("OnClick", function(self, buttonName)
		local entry = editor.entry;
		if not entry then
			return;
		end

		if buttonName == "RightButton" then
			MenuUtil.CreateContextMenu(self, function(owner, rootDescription)
				rootDescription:CreateTitle("[PH] Color Options");
				rootDescription:CreateButton("[PH] Copy Color", function()
					local cr, cg, cb = GetEntryColor(entry);
					AuraDataAddon.ColorClipboard = { r = cr, g = cg, b = cb };
				end);

				local pasteBtn = rootDescription:CreateButton("[PH] Paste Color", function()
					local c = AuraDataAddon.ColorClipboard;
					if not c then
						return;
					end
					ApplyAlertColor(entry, Clamp(c.r, 0, 1), Clamp(c.g, 0, 1), Clamp(c.b, 0, 1));
				end);
				if not AuraDataAddon.ColorClipboard then
					pasteBtn:SetEnabled(false);
				end

				rootDescription:CreateButton("[PH] Class Color", function()
					local _, classFilename = UnitClass("player");
					local classColor = C_ClassColor.GetClassColor(classFilename);
					if classColor then
						ApplyAlertColor(entry, classColor.r, classColor.g, classColor.b);
					end
				end);

				rootDescription:CreateButton(RESET_TO_DEFAULT, function()
					ApplyAlertColor(entry, nil);
				end);
			end);
			return;
		end

		local r, g, b = GetEntryColor(entry);
		local previous = entry.alertColor and { r = entry.alertColor.r, g = entry.alertColor.g, b = entry.alertColor.b } or nil;

		ColorPickerFrame:SetupColorPickerAndShow({
			r = r,
			g = g,
			b = b,
			hasOpacity = false,
			swatchFunc = function()
				local cr, cg, cb = ColorPickerFrame:GetColorRGB();
				entry.alertColor = { r = cr, g = cg, b = cb };
				if editor.entry == entry then
					AlertAppearanceChanged();
				else
					QueueApply();
				end
			end,
			cancelFunc = function()
				entry.alertColor = previous;
				if editor.entry == entry then
					AlertAppearanceChanged();
				else
					QueueApply();
				end
			end,
		});
	end);

	desaturateCheckbox:SetScript("OnClick", function(self)
		if editor.suppress or not editor.entry then
			return;
		end
		editor.entry.alertDesaturate = self:GetChecked() and true or false;
		AlertAppearanceChanged();
	end);

	sizeSlider:RegisterCallback("OnValueChanged", function(_, value)
		if editor.suppress or not editor.entry then
			return;
		end
		editor.entry.alertScale = value;
		sizeValue:SetText(string.format("%d%%", value));
		editor:RefreshPreview();
		QueueApply();
	end, sizeSlider);

	animDropdown:SetupMenu(function(_, root)
		for _, animation in ipairs(EXTRA_ANIMATIONS) do
			root:CreateRadio(animation.name,
				function() return editor.entry and NormalizeExtraKey(editor.entry.alertAnimation) == animation.key; end,
				function()
					if editor.entry then
						editor.entry.alertAnimation = animation.key;
						AlertAppearanceChanged();
					end
				end
			);
		end
	end);

	local function SetupSoundDropdown(dropdown, field)
		dropdown:SetupMenu(function(_, root)
			root:SetScrollMode(300);
			AuraDataAddon.Sounds.PopulateMenu(root,
				function() return editor.entry and editor.entry[field]; end,
				function(value)
					local entry = editor.entry;
					if not entry then
						return;
					end
					entry[field] = value;
					AuraDataAddon.Sounds.Preview(value);
					Changed();
				end
			);
		end);
	end
	SetupSoundDropdown(soundShownDropdown, "soundShown");
	SetupSoundDropdown(soundHiddenDropdown, "soundHidden");

	sourceCheckbox:SetScript("OnClick", function(self)
		if editor.suppress or not editor.entry then
			return;
		end
		editor.entry.anySource = self:GetChecked() and true or false;
		Changed();
	end);

	combatCheckbox:SetScript("OnClick", function(self)
		if editor.suppress or not editor.entry then
			return;
		end
		editor.entry.combatOnly = self:GetChecked() and true or false;
		Changed();
	end);

	disableCheckbox:SetScript("OnClick", function(self)
		if editor.suppress or not editor.entry then
			return;
		end
		editor.entry.disabled = self:GetChecked() and true or false;
		Changed();
	end);

	editor:SetScript("OnHide", function()
		actionEdit:ClearFocus();
		auraEdit:ClearFocus();
	end);

	return editor;
end

local function CreateRemindersContainer(parent)
	local container = CreateFrame("Frame", nil, parent);
	container:SetAllPoints(parent.Inset);
	container:Hide();

	local addButton = CreateFrame("Button", nil, container, "UIPanelButtonTemplate");
	addButton:SetSize(110, 22);
	addButton:SetPoint("TOPRIGHT", container, "TOPRIGHT", -8, -4);
	addButton:SetText("[PH] Add Reminder");
	container.AddButton = addButton;

	local hint = container:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall");
	hint:SetPoint("TOPLEFT", container, "TOPLEFT", 12, -6);
	hint:SetPoint("RIGHT", addButton, "LEFT", -6, 0);
	hint:SetJustifyH("LEFT");
	hint:SetWordWrap(true);
	hint:SetTextColor(GRAY_FONT_COLOR:GetRGB());
	hint:SetText(HINT_TEXT);

	local scrollBox = CreateFrame("Frame", nil, container, "WowScrollBoxList");
	scrollBox:SetPoint("TOPLEFT", 5, -34);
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
	scrollView:SetElementFactory(function(factory, elementData)
		if elementData.isHeader then
			factory("Frame", HeaderInitializer);
		else
			factory("Button", RowInitializer);
		end
	end);
	scrollView:SetElementExtentCalculator(function(_, elementData)
		return elementData.isHeader and HEADER_HEIGHT or ROW_HEIGHT;
	end);
	scrollView:SetPadding(5, 5, 5, 5, 0);

	container.Editor = CreateReminderEditor(parent, container);

	function container.Refresh()
		local rows = BuildRows(container);
		scrollView:SetDataProvider(CreateDataProvider(rows), ScrollBoxConstants.RetainScrollPosition);
		emptyText:SetShown(#rows == 0);
	end

	function container.Changed()
		container.Refresh();
		QueueApply();
	end

	function container.Select(entry)
		container.selected = entry;
		container.Editor:Show();
		container.Editor:SetEntry(entry);
		container.Refresh();
		PlaySound(54130);
	end

	function container.ClearSelection()
		if container.selected then
			PlaySound(54131);
		end
		container.selected = nil;
		container.Editor.entry = nil;
		container.Editor:Hide();
		container.Refresh();
	end

	function container.Delete(entry)
		local list = GetReminderList();
		for i, other in ipairs(list) do
			if other == entry then
				table.remove(list, i);
				break;
			end
		end
		PlaySound(13828);
		GameTooltip:Hide();
		if container.selected == entry then
			container.ClearSelection();
		end
		container.Changed();
	end

	addButton:SetScript("OnClick", function()
		local entry = CreateReminderEntry();
		table.insert(GetReminderList(), entry);
		PlaySoundFile(567487);
		container.Select(entry);
		scrollBox:ScrollToElementDataByPredicate(function(elementData)
			return elementData.entry == entry;
		end);
	end);

	container:SetScript("OnShow", function()
		container.Refresh();
	end);
	container:SetScript("OnHide", function()
		container.selected = nil;
		container.Editor.entry = nil;
		container.Editor:Hide();
	end);

	AuraDataAddon.RefreshRemindersUI = function()
		if container:IsShown() then
			container.Refresh();
			if container.Editor:IsShown() and container.Editor.entry then
				container.Editor:RefreshHeader();
			end
		end
	end;

	container.Refresh();
	return container;
end

AuraDataAddon.CreateRemindersContainer = CreateRemindersContainer;

local itemLoadWatcher = CreateFrame("Frame");
itemLoadWatcher:RegisterEvent("ITEM_DATA_LOAD_RESULT");
local itemRefreshQueued = false;
itemLoadWatcher:SetScript("OnEvent", function(_, _, itemID, success)
	if not requestedItems[itemID] or not success then
		return;
	end
	if not itemRefreshQueued then
		itemRefreshQueued = true;
		RunNextFrame(function()
			itemRefreshQueued = false;
			if AuraDataAddon.RefreshRemindersUI then
				AuraDataAddon.RefreshRemindersUI();
			end
		end);
	end
end);