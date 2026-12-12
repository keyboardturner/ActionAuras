local AddonName, AuraDataAddon = ...;
local debugAA = AuraDataAddon.debugAA;

AuraDataAddon.NormalColor = AuraDataAddon.NormalColor;
AuraDataAddon.PandemicColor = AuraDataAddon.PandemicColor;
AuraDataAddon.BackgroundColor = AuraDataAddon.BackgroundColor;
AuraDataAddon.countdownColor = AuraDataAddon.countdownColor;

local APPEARANCE_FRAME_WIDTH = 300;
local APPEARANCE_FRAME_GAP = 3;
local ACTION_BUTTON_SIZE = 45;

local AppearancePreviewFrame;
local AppearanceOptionsContainer;
local TabButtonAuras, TabButtonAppearance, TabButtonReminders, TabButtonAssets;
local RemindersContainer;
local AssetsContainer;

local function ApplyPreviewStackText(pb)
	local fs = pb and pb.StackText;
	if not fs then return; end
	local cdText = pb.Cooldown:GetCountdownFontString();
	if cdText then
		local fontPath, _, fontFlags = cdText:GetFont();
		if fontPath then
			fs:SetFont(fontPath, AuraDataAddon.countdownSize or 16, fontFlags);
		end
	end
	fs:SetTextColor(AuraDataAddon.countdownColor:GetRGBA());
	fs:ClearAllPoints();
	fs:SetPoint("CENTER", pb.Cooldown, "CENTER", AuraDataAddon.countdownX or 0, AuraDataAddon.countdownY or 0);
	fs:SetText("3");
	fs:SetShown(AuraDataAddon.showStacksInsteadOfDuration and true or false);
end

local function CreateAppearancePreviewFrame(parent)
	local frame = CreateFrame("Frame", "ActionAuraAppearancePreviewFrame", parent, "DialogBorderTemplate");
	frame:SetPoint("TOPLEFT", parent, "TOPRIGHT", APPEARANCE_FRAME_GAP, 0);
	frame:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", APPEARANCE_FRAME_GAP + APPEARANCE_FRAME_WIDTH, 0);
	frame:SetFrameStrata(parent:GetFrameStrata());
	frame.previewScale = 1;

	local closeButton = CreateFrame("Button", nil, frame, "UIPanelCloseButton");
	closeButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0);
	closeButton:SetScript("OnClick", function()
		if TabButtonAuras then
			TabButtonAuras:Click();
		end
	end);

	local title = frame:CreateFontString(nil, "ARTWORK", "GameFontNormal");
	title:SetPoint("TOP", frame, "TOP", 0, -16);
	title:SetText("[PH] Aura Preview");

	local backdropInfo = {
		bgFile = "interface\\reforging\\itemupgradetooltipfullmask",
		edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		tile = false,
		tileEdge = true,
		tileSize = 8,
		edgeSize = 8,
		insets = { left = 1, right = 1, top = 1, bottom = 1 },
	};

	local dummyBounds = CreateFrame("Frame", nil, frame, "BackdropTemplate");
	dummyBounds:SetBackdrop(backdropInfo);
	dummyBounds:SetSize(APPEARANCE_FRAME_WIDTH - 20, 180);
	dummyBounds:SetPoint("TOP", frame, "TOP", 0, -40);

	local dummyPlate = CreateFrame("Frame", nil, dummyBounds, "BackdropTemplate");
	dummyPlate:SetSize(45, 45);
	dummyPlate:SetPoint("CENTER", 0, 0);

	local bg = dummyPlate:CreateTexture(nil, "BACKGROUND");
	bg:SetAllPoints();
	bg:SetAtlas("transmog-setCard-transmogrified");

	local actionIcon = dummyPlate:CreateTexture(nil, "ARTWORK");
	actionIcon:SetAllPoints(dummyPlate);
	actionIcon:SetTexture(136081); --interface/icons/spell_nature_rejuvenation.blp
	dummyPlate.Icon = actionIcon;

	local config = AuraDataAddon.GetCurrentTextureConfig();
	local initialSize = AuraDataAddon.iconSize or 45;

	local previewButton = CreateFrame("Button", nil, dummyBounds);
	previewButton:SetSize(initialSize, initialSize);
	previewButton.elapsedSinceStart = 0;

	local function UpdateDummyPlate()
		local auraSize = AuraDataAddon.iconSize or 45;
		local w = math.max(auraSize, ACTION_BUTTON_SIZE);
		local h = w;
		local maxW = dummyBounds:GetWidth() - 20;
		local maxH = dummyBounds:GetHeight() - 20;
		local scale = math.min(maxW / w, maxH / h, 1);
		frame.previewScale = scale;

		dummyPlate:SetSize(ACTION_BUTTON_SIZE * scale, ACTION_BUTTON_SIZE * scale);
		dummyPlate:SetPoint("CENTER", dummyBounds, "CENTER", 0, 0);

		local posX = (AuraDataAddon.auraX or 0) * scale;
		local posY = (AuraDataAddon.auraY or 0) * scale;
		previewButton:ClearAllPoints();
		previewButton:SetPoint("CENTER", dummyPlate, "CENTER", posX, posY);
	end

	local normalBorder = previewButton:CreateTexture(nil, "ARTWORK", nil, 1);
	normalBorder:SetSize(initialSize, initialSize);
	normalBorder:SetPoint("CENTER", previewButton, "CENTER");
	AuraDataAddon.ApplyBorderTexture(normalBorder, config);
	normalBorder:SetVertexColor(AuraDataAddon.NormalColor:GetRGBA());
	previewButton.NormalBorder = normalBorder;

	local pandemicOverlay = previewButton:CreateTexture(nil, "OVERLAY");
	pandemicOverlay:SetSize(initialSize, initialSize);
	pandemicOverlay:SetPoint("CENTER", previewButton, "CENTER");
	AuraDataAddon.ApplyBorderTexture(pandemicOverlay, config);
	pandemicOverlay:SetVertexColor(AuraDataAddon.PandemicColor:GetRGBA());
	pandemicOverlay:Hide();
	previewButton.PandemicOverlay = pandemicOverlay;

	local cooldown = CreateFrame("Cooldown", nil, previewButton, "CooldownFrameTemplate");
	cooldown:ClearAllPoints();
	cooldown:SetPoint("TOPLEFT", previewButton, "TOPLEFT", 0, 0);
	cooldown:SetPoint("BOTTOMRIGHT", previewButton, "BOTTOMRIGHT", 0, 0);
	cooldown:SetReverse(true);
	cooldown:SetDrawEdge(false);
	cooldown:SetDrawSwipe(true);
	cooldown:SetHideCountdownNumbers(AuraDataAddon.hideCountdownNumbers or AuraDataAddon.showStacksInsteadOfDuration);
	AuraDataAddon.ApplySwipeTexture(cooldown, config);

	local cdText = cooldown:GetCountdownFontString();
	if cdText then
		local fontPath, _, fontFlags = cdText:GetFont();
		cdText:SetFont(fontPath, AuraDataAddon.countdownSize or 16, fontFlags);
		cdText:SetTextColor(AuraDataAddon.countdownColor:GetRGBA());
		cdText:ClearAllPoints();
		cdText:SetPoint("CENTER", cooldown, "CENTER", AuraDataAddon.countdownX or 0, AuraDataAddon.countdownY or 0);
	end

	previewButton.Cooldown = cooldown;

	local previewStackText = cooldown:CreateFontString(nil, "OVERLAY");
	previewStackText:SetFontObject("NumberFontNormal");
	previewButton.StackText = previewStackText;
	ApplyPreviewStackText(previewButton);

	frame.PreviewButton = previewButton;
	frame.UpdateDummyPlate = UpdateDummyPlate;

	previewButton:EnableMouse(true);
	local dragOffsetX, dragOffsetY = 0, 0;

	previewButton:SetScript("OnMouseDown", function(self, button)
		if button ~= "LeftButton" then return; end
		local scale = UIParent:GetEffectiveScale();
		local mouseX, mouseY = GetCursorPosition();
		mouseX, mouseY = mouseX / scale, mouseY / scale;

		local iconX, iconY = self:GetCenter();
		dragOffsetX = mouseX - iconX;
		dragOffsetY = mouseY - iconY;

		self:SetScript("OnUpdate", function(self)
			local mx, my = GetCursorPosition();
			mx, my = mx / scale, my / scale;

			local halfW = self:GetWidth() / 2;
			local halfH = self:GetHeight() / 2;

			local targetX = mx - dragOffsetX;
			local targetY = my - dragOffsetY;
			targetX = math.max(dummyBounds:GetLeft() + halfW, math.min(dummyBounds:GetRight() - halfW, targetX));
			targetY = math.max(dummyBounds:GetBottom() + halfH, math.min(dummyBounds:GetTop() - halfH, targetY));

			self:ClearAllPoints();
			self:SetPoint("CENTER", UIParent, "BOTTOMLEFT", targetX, targetY);
		end);
	end);

	previewButton:SetScript("OnMouseUp", function(self, button)
		if button ~= "LeftButton" then return; end
		self:SetScript("OnUpdate", nil);

		local dpX, dpY = dummyPlate:GetCenter();
		local icX, icY = self:GetCenter();
		local dX = icX - dpX;
		local dY = icY - dpY;

		local realX = dX / frame.previewScale;
		local realY = dY / frame.previewScale;

		AuraDataAddon.auraX = realX;
		ActionAuras_DB.auraX = realX;
		AuraDataAddon.auraY = realY;
		ActionAuras_DB.auraY = realY;

		if AuraDataAddon.RefreshAuraOffset then
			AuraDataAddon.RefreshAuraOffset();
		end

		self:ClearAllPoints();
		self:SetPoint("CENTER", dummyPlate, "CENTER", dX, dY);

		self.elapsedSinceStart = 0;
		cooldown:SetCooldown(GetTime(), 10);
		pandemicOverlay:Hide();

		self:SetScript("OnUpdate", function(s, elapsed)
			s.elapsedSinceStart = s.elapsedSinceStart + elapsed;
			if s.elapsedSinceStart >= 10 then
				s.elapsedSinceStart = 0;
				cooldown:SetCooldown(GetTime(), 10);
			end

			local remaining = 10 - s.elapsedSinceStart;
			if remaining <= 5 then
				pandemicOverlay:Show();
			else
				pandemicOverlay:Hide();
			end
		end);
	end);

	local function ResetAuraPosition(axis)
		if axis == "X" then
			AuraDataAddon.auraX = 0;
			ActionAuras_DB.auraX = 0;
		elseif axis == "Y" then
			AuraDataAddon.auraY = 0;
			ActionAuras_DB.auraY = 0;
		end

		if AuraDataAddon.RefreshAuraOffset then
			AuraDataAddon.RefreshAuraOffset();
		end
		UpdateDummyPlate();
	end

	local vLine = CreateFrame("Button", nil, dummyBounds);
	vLine:SetWidth(4);
	vLine:SetPoint("TOP", dummyBounds, "TOP", 0, 0);
	vLine:SetPoint("BOTTOM", dummyBounds, "BOTTOM", 0, 0);
	vLine:SetFrameLevel(dummyPlate:GetFrameLevel() + 1);
	local vTex = vLine:CreateTexture(nil, "BACKGROUND");
	vTex:SetAllPoints();
	vTex:SetColorTexture(0, 1, 1, 0.2);
	vLine:SetScript("OnEnter", function(self)
		vTex:SetColorTexture(0, 1, 1, 0.6);
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
		GameTooltip:SetText("[PH] Align Horizontally / Reset X Offset", 1, 1, 1);
		GameTooltip:Show();
	end);
	vLine:SetScript("OnLeave", function()
		vTex:SetColorTexture(0, 1, 1, 0.2);
		GameTooltip_Hide();
	end);
	vLine:SetScript("OnClick", function() ResetAuraPosition("X"); end);

	local hLine = CreateFrame("Button", nil, dummyBounds);
	hLine:SetHeight(4);
	hLine:SetPoint("LEFT", dummyBounds, "LEFT", 0, 0);
	hLine:SetPoint("RIGHT", dummyBounds, "RIGHT", 0, 0);
	hLine:SetFrameLevel(dummyPlate:GetFrameLevel() + 1);
	local hTex = hLine:CreateTexture(nil, "BACKGROUND");
	hTex:SetAllPoints();
	hTex:SetColorTexture(0, 1, 1, 0.2);
	hLine:SetScript("OnEnter", function(self)
		hTex:SetColorTexture(0, 1, 1, 0.6);
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
		GameTooltip:SetText("[PH] Align Vertically / Reset Y Offset", 1, 1, 1);
		GameTooltip:Show();
	end);
	hLine:SetScript("OnLeave", function()
		hTex:SetColorTexture(0, 1, 1, 0.2);
		GameTooltip_Hide();
	end);
	hLine:SetScript("OnClick", function() ResetAuraPosition("Y"); end);

	previewButton:SetFrameLevel(vLine:GetFrameLevel() + 2);

	frame:SetScript("OnShow", function()
		previewButton.elapsedSinceStart = 0;
		UpdateDummyPlate();
		cooldown:SetCooldown(GetTime(), 10);
		pandemicOverlay:Hide();

		previewButton:SetScript("OnUpdate", function(self, elapsed)
			self.elapsedSinceStart = self.elapsedSinceStart + elapsed;
			if self.elapsedSinceStart >= 10 then
				self.elapsedSinceStart = 0;
				cooldown:SetCooldown(GetTime(), 10);
			end

			local remaining = 10 - self.elapsedSinceStart;
			if remaining <= 5 then
				pandemicOverlay:Show();
			else
				pandemicOverlay:Hide();
			end
		end);
	end);

	frame:SetScript("OnHide", function()
		previewButton:SetScript("OnUpdate", nil);
		cooldown:Clear();
		pandemicOverlay:Hide();
	end);

	frame:Hide();
	return frame;
end

local function RefreshAppearancePreview()
	local pb = AppearancePreviewFrame and AppearancePreviewFrame.PreviewButton;
	if not pb then return; end
	local size = AuraDataAddon.iconSize or 45;
	local config = AuraDataAddon.GetCurrentTextureConfig();
	pb:SetSize(size, size);
	if AppearancePreviewFrame.UpdateDummyPlate then
		AppearancePreviewFrame.UpdateDummyPlate();
	end
	pb.NormalBorder:SetSize(size, size);
	pb.PandemicOverlay:SetSize(size, size);
	if AuraDataAddon.useTrackedTexture then
		pb.NormalBorder:SetTexture(136081);
		pb.NormalBorder:SetTexCoord(0, 1, 0, 1);
		pb.NormalBorder:SetDesaturated(AuraDataAddon.desaturateTexture);

		pb.PandemicOverlay:SetTexture(136081);
		pb.PandemicOverlay:SetTexCoord(0, 1, 0, 1);
		pb.PandemicOverlay:SetDesaturated(AuraDataAddon.desaturateTexture);

		pb.Cooldown:SetSwipeTexture(136081, 1, 1, 1, 1);
		pb.Cooldown:SetTexCoordRange(CreateVector2D(0, 0), CreateVector2D(1, 1));
	else
		AuraDataAddon.ApplyBorderTexture(pb.NormalBorder, config);
		AuraDataAddon.ApplyBorderTexture(pb.PandemicOverlay, config);
		AuraDataAddon.ApplySwipeTexture(pb.Cooldown, config);
	end
	pb.NormalBorder:SetVertexColor(AuraDataAddon.NormalColor:GetRGBA());
	pb.PandemicOverlay:SetVertexColor(AuraDataAddon.PandemicColor:GetRGBA());
	pb.Cooldown:SetSwipeColor(AuraDataAddon.BackgroundColor:GetRGBA());
	pb.Cooldown:SetHideCountdownNumbers(AuraDataAddon.hideCountdownNumbers or AuraDataAddon.showStacksInsteadOfDuration);

	pb.elapsedSinceStart = 0;
	if pb.Cooldown then
		pb.Cooldown:SetCooldown(GetTime(), 10);
	end
	if pb.PandemicOverlay then
		pb.PandemicOverlay:Hide();
	end

	local cdText = pb.Cooldown:GetCountdownFontString();
	if cdText then
		local fontPath, _, fontFlags = cdText:GetFont();
		cdText:SetFont(fontPath, AuraDataAddon.countdownSize or 16, fontFlags);
		cdText:SetTextColor(AuraDataAddon.countdownColor:GetRGBA());
		cdText:ClearAllPoints();
		cdText:SetPoint("CENTER", pb.Cooldown, "CENTER", AuraDataAddon.countdownX or 0, AuraDataAddon.countdownY or 0);
	end

	ApplyPreviewStackText(pb);
end

local function InitializeAppearanceCheckbox(button, data)
	button:SetHeight(30);
	button:SetScript("OnEnter", function()
		PlaySound(286119);
	end)
	if not button.checkbox then
		button.checkbox = CreateFrame("CheckButton", nil, button, "ChatConfigCheckButtonTemplate");
		button.checkbox:SetPoint("LEFT", 10, 0);
		button.checkbox:SetSize(24, 24);

		button.label = button.checkbox.Text;
		button.label:ClearAllPoints();
		button.label:SetPoint("LEFT", button.checkbox, "RIGHT", 5, 0);
		button.label:SetPoint("RIGHT", button, "RIGHT", -5, 0);
		button.label:SetJustifyH("LEFT");
	end
	button.checkbox:Show();
	button.label:Show();
	button.label:SetText(data.label);

	local isChecked = data.getValue and data.getValue() or false;
	button.checkbox:SetChecked(isChecked);
	button.checkbox:SetScript("OnClick", function(self)
		local val = self:GetChecked();
		if data.setValue then
			data.setValue(val);
		end
		if data.callback then
			data.callback(val);
		end
		PlaySound(286147);
	end);
end

local function InitializeAppearanceDropdown(button, data)
	button:SetHeight(30);
	button:SetScript("OnEnter", function()
		PlaySound(286119);
	end)
	if not button.dropdown then
		button.dropdown = CreateFrame("DropdownButton", nil, button, "WowStyle1DropdownTemplate");
		button.dropdown:SetPoint("RIGHT", button, "RIGHT", -10, 0);
		button.dropdown:SetWidth(150);

		button.dropdownLabel = button:CreateFontString(nil, "OVERLAY", "GameTooltipText");
		button.dropdownLabel:SetPoint("LEFT", button, "LEFT", 25, 0);
		button.dropdownLabel:SetPoint("RIGHT", button.dropdown, "LEFT", -10, 0);
		button.dropdownLabel:SetJustifyH("LEFT");
	end
	button.dropdown:Show();
	button.dropdownLabel:Show();
	button.dropdownLabel:SetText(data.label);

	local function GetOptions()
		if type(data.options) == "function" then
			return data.options();
		end
		return data.options;
	end

	local function GetCurrentValue()
		return data.getValue and data.getValue() or data.defaultValue;
	end

	local function GetDisplayText()
		if data.getText then
			return data.getText();
		end
		local currentVal = GetCurrentValue();
		for _, opt in ipairs(GetOptions()) do
			if opt.value == currentVal then
				return opt.text;
			end
		end
		return nil;
	end

	local function UpdateDropdownText()
		local text = GetDisplayText();
		if text then
			button.dropdown.Text:SetText(text);
		end
	end

	local function UpdateEnabledState()
		local disabled = data.isDisabled and data.isDisabled() or false;
		button.dropdown:SetEnabled(not disabled);
		if disabled then
			button.dropdownLabel:SetTextColor(0.5, 0.5, 0.5);
		else
			button.dropdownLabel:SetTextColor(1, 1, 1);
		end
	end
	UpdateEnabledState();

	local function SelectValue(value)
		if data.setValue then
			data.setValue(value);
		end
		UpdateDropdownText();
		if data.callback then
			data.callback(value);
		end
	end

	button.dropdown:SetupMenu(function(dropdown, rootDescription)
		rootDescription:SetScrollMode(300);
		if data.menuGenerator then
			data.menuGenerator(rootDescription, function(value) return GetCurrentValue() == value; end, SelectValue);
			return;
		end
		for _, option in ipairs(GetOptions()) do
			rootDescription:CreateRadio(option.text, function() return GetCurrentValue() == option.value; end, function()
				SelectValue(option.value);
			end, option.value);
		end
	end);

	button.dropdown:SetSelectionText(GetDisplayText);
	UpdateDropdownText();
end

local function InitializeAppearanceSlider(button, data)
	button:SetHeight(30);
	button:SetScript("OnEnter", function()
		PlaySound(286119);
	end)
	local options = Settings.CreateSliderOptions(data.min, data.max, data.step);
	options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, data.formatter);

	if not button.slider then
		button.slider = CreateFrame("Frame", nil, button, "MinimalSliderWithSteppersTemplate");
		button.slider:SetPoint("RIGHT", button, "RIGHT", -10, 0);
		button.slider:SetWidth(150);
		button.slider.RightText:ClearAllPoints();
		button.slider.RightText:SetPoint("TOP", button.slider, "TOP", 0, 0);

		button.sliderLabel = button:CreateFontString(nil, "OVERLAY", "GameTooltipText");
		button.sliderLabel:SetPoint("LEFT", button, "LEFT", 25, 0);
		button.sliderLabel:SetPoint("RIGHT", button.slider, "LEFT", -10, 0);
		button.sliderLabel:SetJustifyH("LEFT");
		button.sliderLabel:SetTextColor(1, 1, 1);
	end
	button.slider:Show();
	button.sliderLabel:Show();
	button.sliderLabel:SetText(data.label);

	if button.slider.OnValueChangedCallback then
		button.slider:UnregisterCallback("OnValueChanged", button.slider.OnValueChangedCallback);
		button.slider.OnValueChangedCallback = nil;
	end

	button.slider.isInitializing = true;
	local currentVal = tonumber(data.getValue and data.getValue() or data.defaultValue);
	button.slider:Init(currentVal, options.minValue, options.maxValue, options.steps, options.formatters);

	button.slider.OnValueChangedCallback = function(self, value)
		if button.slider.isInitializing then return; end
		if data.setValue then
			data.setValue(value);
		end
		if data.callback then
			data.callback(value);
		end
	end;
	button.slider:RegisterCallback("OnValueChanged", button.slider.OnValueChangedCallback, button.slider);
	button.slider:SetValue(currentVal);
	button.slider.isInitializing = false;
end

local function InitializeAppearanceColorSwatch(button, data)
	button:SetHeight(30);
	button:SetScript("OnEnter", function()
		PlaySound(286119);
	end)
	if not button.swatch then
		local swatch = CreateFrame("Button", nil, button, "ColorSwatchTemplate");
		swatch:SetPoint("LEFT", button, "LEFT", 10, 0);
		swatch:RegisterForClicks("AnyUp");
		button.swatch = swatch;

		button.label = button:CreateFontString(nil, "OVERLAY", "GameTooltipText");
		button.label:SetPoint("LEFT", swatch, "RIGHT", 10, 0);
		button.label:SetPoint("RIGHT", button, "RIGHT", -10, 0);
		button.label:SetJustifyH("LEFT");
	end
	button.swatch:Show();
	button.label:Show();
	button.label:SetText(data.label);

	local function UpdateSwatchColor()
		local c = data.getColorFunc();
		if button.swatch.Color then
			button.swatch.Color:SetVertexColor(c.r, c.g, c.b, c.a);
		end
	end
	UpdateSwatchColor();

	button.swatch:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
		GameTooltip:SetText(data.label, 1, 1, 1);
		GameTooltip:AddLine("[PH] Left-Click to open Color Picker", 1, 1, 1);
		GameTooltip:AddLine("[PH] Right-Click for color options", 1, 1, 1);
		GameTooltip:Show();
	end);
	button.swatch:SetScript("OnLeave", GameTooltip_Hide);

	local function ApplyColor(r, g, b, a)
		local colorObj = CreateColor(r, g, b, a);
		data.setColorFunc(colorObj);
		UpdateSwatchColor();
		RefreshAppearancePreview();
		
		if AuraDataAddon.RefreshActiveAuraColors then
			AuraDataAddon.RefreshActiveAuraColors();
		end
		
		if AuraDataAddon.RefreshContainers then
			AuraDataAddon.RefreshContainers();
		end
	end

	button.swatch:SetScript("OnClick", function(_, buttonName)
		if buttonName == "RightButton" then
			MenuUtil.CreateContextMenu(button.swatch, function(owner, rootDescription)
				rootDescription:CreateTitle("[PH] Color Options");

				rootDescription:CreateButton("[PH] Copy Color", function()
					local current = data.getColorFunc();
					AuraDataAddon.ColorClipboard = { r = current.r, g = current.g, b = current.b, a = current.a };
				end);

				local pasteBtn = rootDescription:CreateButton("[PH] Paste Color", function()
					if not AuraDataAddon.ColorClipboard then return; end
					local c = AuraDataAddon.ColorClipboard;
					ApplyColor(c.r, c.g, c.b, c.a or data.getColorFunc().a);
				end);
				if not AuraDataAddon.ColorClipboard then pasteBtn:SetEnabled(false); end

				rootDescription:CreateButton("[PH] Class Color", function()
					local _, classFilename = UnitClass("player");
					local classColor = C_ClassColor.GetClassColor(classFilename);
					if classColor then
						local current = data.getColorFunc();
						ApplyColor(classColor.r, classColor.g, classColor.b, current.a);
					end
				end);

				rootDescription:CreateButton(RESET_TO_DEFAULT, function()
					if data.defaultColor then
						local c = data.defaultColor;
						ApplyColor(c.r, c.g, c.b, c.a);
					end
				end);
			end);
			return;
		end

		local current = data.getColorFunc();
		local info = {
			r = current.r,
			g = current.g,
			b = current.b,
			opacity = current.a,
			hasOpacity = true,
			swatchFunc = function()
				local r, g, b = ColorPickerFrame:GetColorRGB();
				ApplyColor(r, g, b, ColorPickerFrame:GetColorAlpha());
			end,
			opacityFunc = function()
				local r, g, b = ColorPickerFrame:GetColorRGB();
				ApplyColor(r, g, b, ColorPickerFrame:GetColorAlpha());
			end,
			cancelFunc = function()
				ApplyColor(ColorPickerFrame:GetPreviousValues());
			end,
		};

		ColorPickerFrame:SetupColorPickerAndShow(info);
	end);
end

local function InitializeAppearanceHeader(button, data)
	button:SetHeight(30);
	button:SetScript("OnEnter", function()
		PlaySound(286119);
	end)
	if not button.headerLabel then
		button.headerLabel = button:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge");
		button.headerLabel:SetPoint("LEFT", 10, -5);
		button.headerLabel:SetPoint("RIGHT", -10, -5);
		button.headerLabel:SetJustifyH("LEFT");
		button.headerLabel:SetTextColor(1, 0.82, 0);
	end
	button.headerLabel:Show();
	button.headerLabel:SetText(data.label);
end

local function AppearanceRowInitializer(button, data)
	if button.checkbox then
		button.checkbox:Hide();
		button.label:Hide();
	end
	if button.dropdown then
		button.dropdown:Hide();
		button.dropdownLabel:Hide();
	end
	if button.slider then
		button.slider:Hide();
		button.sliderLabel:Hide();
	end
	if button.swatch then
		button.swatch:Hide();
		button.label:Hide();
	end
	if button.headerLabel then
		button.headerLabel:Hide();
	end

	if data.type == "checkbox" then
		InitializeAppearanceCheckbox(button, data);
	elseif data.type == "dropdown" then
		InitializeAppearanceDropdown(button, data);
	elseif data.type == "slider" then
		InitializeAppearanceSlider(button, data);
	elseif data.type == "color" then
		InitializeAppearanceColorSwatch(button, data);
	elseif data.type == "header" then
		InitializeAppearanceHeader(button, data);
	end
end

local function CreateAppearanceOptionsContainer(parent)
	local container = CreateFrame("Frame", nil, parent);
	container:SetAllPoints(parent.Inset);
	container:Hide();

	local searchBox = CreateFrame("EditBox", nil, container, "SearchBoxTemplate");
	searchBox:SetPoint("TOPLEFT", container, "TOPLEFT", 65, 0);
	searchBox:SetPoint("TOPRIGHT", container, "TOPRIGHT", -25, 0);
	searchBox:SetHeight(20);
	searchBox:SetAutoFocus(false);
	container.SearchBox = searchBox;

	local scrollBox = CreateFrame("Frame", nil, container, "WowScrollBoxList");
	scrollBox:SetPoint("TOPLEFT", 5, -25);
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

	local scrollView = CreateScrollBoxListLinearView();
	ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, scrollView);
	scrollView:SetElementInitializer("Button", AppearanceRowInitializer);
	scrollView:SetElementExtent(30);
	scrollView:SetPadding(5, 5, 5, 5, 5);

	local appearanceSettingsData = {
		{
			type = "header",
			label = "[PH] Aura Appearance",
		},
		{
			type = "dropdown",
			label = "[PH] Aura Texture",
			defaultValue = "ActionAurasDefault",
			isDisabled = function() return AuraDataAddon.useTrackedTexture; end,
			options = function()
				local opts = {};
				for _, t in ipairs(AuraDataAddon.Cooldown_Textures) do
					table.insert(opts, { text = t.name, value = t.key });
				end
				return opts;
			end,
			menuGenerator = function(rootDescription, isSelected, onSelect)
				if AuraDataAddon.PopulateTextureMenu then
					AuraDataAddon.PopulateTextureMenu(rootDescription, isSelected, onSelect);
					return;
				end
				for _, t in ipairs(AuraDataAddon.Cooldown_Textures) do
					rootDescription:CreateRadio(t.name, function() return isSelected(t.key); end, function() onSelect(t.key); end, t.key);
				end
			end,
			getText = function()
				if AuraDataAddon.GetTextureDisplayText then
					return AuraDataAddon.GetTextureDisplayText(AuraDataAddon.textureKey);
				end
				return AuraDataAddon.GetCurrentTextureConfig().name;
			end,
			getValue = function() return AuraDataAddon.textureKey; end,
			setValue = function(val)
				AuraDataAddon.textureKey = val;
				ActionAuras_DB.textureKey = val;
				RefreshAppearancePreview();
				if AuraDataAddon.RefreshTexture then
					AuraDataAddon.RefreshTexture();
				end
			end,
		},
		{
			type = "slider",
			label = "[PH] Aura Size",
			min = 20,
			max = 96,
			step = 1,
			defaultValue = AuraDataAddon.Defaults.iconSize,
			getValue = function() return AuraDataAddon.iconSize; end,
			setValue = function(val)
				AuraDataAddon.iconSize = val;
				ActionAuras_DB.iconSize = val;
				if AuraDataAddon.RefreshAuraSize then
					AuraDataAddon.RefreshAuraSize();
				end
				RefreshAppearancePreview();
			end,
			formatter = function(value) return string.format("%d", value); end,
		},
		{
			type = "checkbox",
			label = "[PH] Desaturate Texture",
			getValue = function() return AuraDataAddon.desaturateTexture; end,
			setValue = function(val)
				AuraDataAddon.desaturateTexture = val;
				ActionAuras_DB.desaturateTexture = val;
				if AuraDataAddon.RefreshTexture then
					AuraDataAddon.RefreshTexture();
				end
				RefreshAppearancePreview();
			end,
		},
		{
			type = "checkbox",
			label = "[PH] Use Tracked Aura Texture",
			getValue = function() return AuraDataAddon.useTrackedTexture; end,
			setValue = function(val)
				AuraDataAddon.useTrackedTexture = val;
				ActionAuras_DB.useTrackedTexture = val;
				if AuraDataAddon.RefreshTexture then
					AuraDataAddon.RefreshTexture();
				end
				RefreshAppearancePreview();
				if AuraDataAddon.RefreshAppearanceUI then
					AuraDataAddon.RefreshAppearanceUI();
				end
			end,
		},
		{
			type = "color",
			label = "[PH] Normal State Color",
			getColorFunc = function() return AuraDataAddon.NormalColor; end,
			setColorFunc = function(c)
				AuraDataAddon.NormalColor = c;
				ActionAuras_DB.NormalColor = { r = c.r, g = c.g, b = c.b, a = c.a };
			end,
			defaultColor = AuraDataAddon.Defaults.NormalColor,
		},
		{
			type = "color",
			label = "[PH] Pandemic Region Color",
			getColorFunc = function() return AuraDataAddon.PandemicColor; end,
			setColorFunc = function(c)
				AuraDataAddon.PandemicColor = c;
				ActionAuras_DB.PandemicColor = { r = c.r, g = c.g, b = c.b, a = c.a };
			end,
			defaultColor = AuraDataAddon.Defaults.PandemicColor,
		},
		{
			type = "color",
			label = "[PH] Background Color",
			getColorFunc = function() return AuraDataAddon.BackgroundColor; end,
			setColorFunc = function(c)
				AuraDataAddon.BackgroundColor = c;
				ActionAuras_DB.BackgroundColor = { r = c.r, g = c.g, b = c.b, a = c.a };
			end,
			defaultColor = AuraDataAddon.Defaults.BackgroundColor,
		},
		{
			type = "header",
			label = "[PH] Countdown Numbers",
		},
		{
			type = "dropdown",
			label = "[PH] Duration / Stacks Text",
			defaultValue = "None",
			options = {
				{ text = "[PH] None", value = "None" },
				{ text = "[PH] Duration", value = "Duration" },
				{ text = "[PH] Stacks", value = "Stacks" },
			},
			getValue = function()
				if AuraDataAddon.showStacksInsteadOfDuration then
					return "Stacks";
				elseif AuraDataAddon.hideCountdownNumbers then
					return "None";
				end
				return "Duration";
			end,
			setValue = function(val)
				local stacks = (val == "Stacks");
				local hide = (val ~= "Duration");
				AuraDataAddon.showStacksInsteadOfDuration = stacks;
				ActionAuras_DB.showStacksInsteadOfDuration = stacks;
				AuraDataAddon.hideCountdownNumbers = hide;
				ActionAuras_DB.hideCountdownNumbers = hide;
				if AuraDataAddon.RefreshCooldownNumbers then
					AuraDataAddon.RefreshCooldownNumbers();
				end
				RefreshAppearancePreview();
			end,
		},
		{
			type = "slider",
			label = "[PH] Countdown Size",
			min = 8,
			max = 32,
			step = 1,
			defaultValue = AuraDataAddon.Defaults.countdownSize,
			getValue = function() return AuraDataAddon.countdownSize; end,
			setValue = function(val)
				AuraDataAddon.countdownSize = val;
				ActionAuras_DB.countdownSize = val;
				if AuraDataAddon.RefreshCountdownSize then
					AuraDataAddon.RefreshCountdownSize();
				end
				RefreshAppearancePreview();
			end,
			formatter = function(value) return string.format("%d", value); end,
		},
		{
			type = "slider",
			label = "[PH] Countdown X Offset",
			min = -30,
			max = 30,
			step = 1,
			defaultValue = AuraDataAddon.Defaults.countdownX,
			getValue = function() return AuraDataAddon.countdownX; end,
			setValue = function(val)
				AuraDataAddon.countdownX = val;
				ActionAuras_DB.countdownX = val;
				if AuraDataAddon.RefreshCountdownOffset then
					AuraDataAddon.RefreshCountdownOffset();
				end
				RefreshAppearancePreview();
			end,
			formatter = function(value) return string.format("%d", value); end,
		},
		{
			type = "slider",
			label = "[PH] Countdown Y Offset",
			min = -30,
			max = 30,
			step = 1,
			defaultValue = AuraDataAddon.Defaults.countdownY,
			getValue = function() return AuraDataAddon.countdownY; end,
			setValue = function(val)
				AuraDataAddon.countdownY = val;
				ActionAuras_DB.countdownY = val;
				if AuraDataAddon.RefreshCountdownOffset then
					AuraDataAddon.RefreshCountdownOffset();
				end
				RefreshAppearancePreview();
			end,
			formatter = function(value) return string.format("%d", value); end,
		},
		{
			type = "color",
			label = "[PH] Countdown Color",
			getColorFunc = function() return AuraDataAddon.countdownColor; end,
			setColorFunc = function(c)
				AuraDataAddon.countdownColor = c;
				ActionAuras_DB.countdownColor = { r = c.r, g = c.g, b = c.b, a = c.a };
				if AuraDataAddon.RefreshCountdownColor then
					AuraDataAddon.RefreshCountdownColor();
				end
			end,
			defaultColor = AuraDataAddon.Defaults.countdownColor,
		},
	};

	for _, data in ipairs(appearanceSettingsData) do
		if data.label then
			data.searchText = data.label:lower();
		end
	end

	local function FilterAppearanceSettings()
		local query = searchBox:GetText():lower();
		local filtered = {};
		local currentHeaderData = nil;
		local headerAdded = false;

		for _, data in ipairs(appearanceSettingsData) do
			if data.type == "header" then
				currentHeaderData = data;
				headerAdded = false;
			end
			local isMatch = query == "" or (data.searchText and data.searchText:find(query, 1, true));
			if isMatch then
				if currentHeaderData and not headerAdded then
					if data ~= currentHeaderData then
						table.insert(filtered, currentHeaderData);
					end
					headerAdded = true;
				end
				table.insert(filtered, data);
			end
		end

		scrollView:SetDataProvider(CreateDataProvider(filtered));
	end

	searchBox:HookScript("OnTextChanged", function(self)
		self.t = 0;
		self:SetScript("OnUpdate", function(self, elapsed)
			self.t = self.t + elapsed;
			if self.t >= 0.2 then
				self.t = 0;
				self:SetScript("OnUpdate", nil);
				FilterAppearanceSettings();
			end
		end);
	end);

	container.Refresh = FilterAppearanceSettings;
	FilterAppearanceSettings();
	return container;
end

local function InitializeAppearanceTab(settingsFrame)
	local aurasContentContainer = CreateFrame("Frame", nil, settingsFrame);
	aurasContentContainer:SetAllPoints(settingsFrame);

	if settingsFrame.Inset then
		settingsFrame.Inset:SetParent(aurasContentContainer);
	end
	if settingsFrame.ScrollBar then
		settingsFrame.ScrollBar:SetParent(aurasContentContainer);
	end
	if settingsFrame.FilterDropdown then
		settingsFrame.FilterDropdown:SetParent(aurasContentContainer);
	end

	AppearancePreviewFrame = CreateAppearancePreviewFrame(settingsFrame);
	AppearanceOptionsContainer = CreateAppearanceOptionsContainer(settingsFrame);

	RemindersContainer = AuraDataAddon.CreateRemindersContainer and AuraDataAddon.CreateRemindersContainer(settingsFrame) or nil;

	AssetsContainer = AuraDataAddon.CreateAssetsContainer and AuraDataAddon.CreateAssetsContainer(settingsFrame) or nil;

	local nextTabID = 3;
	local remindersTabID, assetsTabID;
	if RemindersContainer then
		remindersTabID = nextTabID;
		nextTabID = nextTabID + 1;
	end
	if AssetsContainer then
		assetsTabID = nextTabID;
		nextTabID = nextTabID + 1;
	end

	local function SwitchTab(tabID)
		PanelTemplates_SetTab(settingsFrame, tabID);
		if tabID ~= 1 and settingsFrame.CustomizationFrame then
			settingsFrame:ClearSelection();
			settingsFrame.CustomizationFrame:Hide();
		end

		aurasContentContainer:SetShown(tabID == 1);
		if AppearanceOptionsContainer then
			AppearanceOptionsContainer:SetShown(tabID == 2);
		end
		if AppearancePreviewFrame then
			AppearancePreviewFrame:SetShown(tabID == 2);
		end
		if RemindersContainer then
			RemindersContainer:SetShown(tabID == remindersTabID);
		end
		if AssetsContainer then
			AssetsContainer:SetShown(tabID == assetsTabID);
		end
		PlaySound(681);
	end

	TabButtonAuras = CreateFrame("Button", nil, settingsFrame, "PanelTabButtonTemplate");
	TabButtonAuras:SetID(1);
	TabButtonAuras:SetText("[PH] Auras");
	TabButtonAuras:SetPoint("TOPLEFT", settingsFrame, "BOTTOMLEFT", 15, 2);
	PanelTemplates_TabResize(TabButtonAuras, 0);
	TabButtonAuras:SetScript("OnClick", function()
		SwitchTab(1);
	end);

	TabButtonAppearance = CreateFrame("Button", nil, settingsFrame, "PanelTabButtonTemplate");
	TabButtonAppearance:SetID(2);
	TabButtonAppearance:SetText("[PH] Appearance");
	TabButtonAppearance:SetPoint("LEFT", TabButtonAuras, "RIGHT", 0, 0);
	PanelTemplates_TabResize(TabButtonAppearance, 0);
	TabButtonAppearance:SetScript("OnClick", function()
		SwitchTab(2);
	end);

	local numTabs = 2;
	local lastTab = TabButtonAppearance;
	if RemindersContainer then
		TabButtonReminders = CreateFrame("Button", nil, settingsFrame, "PanelTabButtonTemplate");
		TabButtonReminders:SetID(remindersTabID);
		TabButtonReminders:SetText("[PH] Reminders");
		TabButtonReminders:SetPoint("LEFT", lastTab, "RIGHT", 0, 0);
		PanelTemplates_TabResize(TabButtonReminders, 0);
		TabButtonReminders:SetScript("OnClick", function()
			SwitchTab(remindersTabID);
		end);
		lastTab = TabButtonReminders;
		numTabs = numTabs + 1;
	end
	if AssetsContainer then
		TabButtonAssets = CreateFrame("Button", nil, settingsFrame, "PanelTabButtonTemplate");
		TabButtonAssets:SetID(assetsTabID);
		TabButtonAssets:SetText("[PH] Assets");
		TabButtonAssets:SetPoint("LEFT", lastTab, "RIGHT", 0, 0);
		PanelTemplates_TabResize(TabButtonAssets, 0);
		TabButtonAssets:SetScript("OnClick", function()
			SwitchTab(assetsTabID);
		end);
		lastTab = TabButtonAssets;
		numTabs = numTabs + 1;
	end

	settingsFrame.numTabs = numTabs;
	PanelTemplates_SetNumTabs(settingsFrame, numTabs);
	SwitchTab(1);

	AuraDataAddon.AppearancePreviewFrame = AppearancePreviewFrame;
	AuraDataAddon.RefreshAppearanceUI = function()
		RefreshAppearancePreview();
		if AppearanceOptionsContainer and AppearanceOptionsContainer.Refresh then
			AppearanceOptionsContainer.Refresh();
		end
	end;
	if AuraDataAddon.InitializeProfileUI then
		AuraDataAddon.InitializeProfileUI(AppearancePreviewFrame);
	end
end

local initFrame = CreateFrame("Frame");
initFrame:RegisterEvent("PLAYER_LOGIN");
initFrame:SetScript("OnEvent", function()
	InitializeAppearanceTab(_G["ActionAurasSettingsFrame"]);
end);