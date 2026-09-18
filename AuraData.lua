local AddonName, AuraDataAddon = ...;

local spellData = {

	-- Racials
	[256948] = {				-- Spacial Rift (Void Elf)
		auras = { 256948, },
	},
	[257040] = {				-- Spacial Rift Active Use (Void Elf)
		auras = { 256948, },
	},
	[1259705] = {				-- Read Ley Line (Skyborne)
		auras = { 1270842, 1259691, },
	},

	--Bloodlusts etc.
	[390386] = {			-- Fury of the Aspects
		auras = { 390386, 90355, 32182, 2825, 160452, 264667, 80353, 80354, 466904, 35476, 146555, 178207, 230935, 256740, 309658, 381301, 441076, 444257, 1243972 },
		anySource = true,
	},


	-- Priest
	[586] = {				-- Fade
		auras = { 586, },
	},
	[19236] = {				-- Desperate Prayer
		auras = { 19236, },
	},
	[15286] = {				-- Vampiric Embrace
		auras = { 15286, },
	},
	[10060] = {				-- Power Infusion
		auras = { 10060, },
	},
	[121536] = {			-- Angelic Feather
		auras = { 121557, },
	},
	[17] = {				-- Power Word: Shield
		auras = { 17, },
	},
	

	-- Discipline

	[33206] = {				-- Pain Suppression
		auras = { 33206, },
	},
	[47536] = {				-- Rapture
		auras = { 47536, },
	},
	[472433] = {			-- Evangelism
		auras = { 81700, },
	},
	[246287] = {			-- Evangelism (old)
		auras = { 246287, },
	},
	[271466] = {			-- Luminous Barrier
		auras = { 271466, },
	},
	[8092] = {				-- Mind Blast (Entropic Rift)
		auras = { 450193, },
	},
	--[62618] = { duration = 10 },		 -- Power Word: Barrier

	-- Holy
	--[21562] = 21562,		-- Power Word: Fortitude (test)
	[33076] = {				-- Prayer of Mending (self test)
		auras = { 41635, },
	},
	[200183] = {			-- Apotheosis
		auras = { 200183, },
	},
	[64843] = {				-- Divine Hymn
		auras = { 64843, },
	},
	[47788] = {				-- Guardian Spirit
		auras = { 47788, },
	},
	[64901] = {				-- Symbol of Hope
		auras = { 64901, },
	},
	[14914] = {				-- Holy Fire
		auras = { 14914, },
		unit = "target",
	},

	--Shadow
	[34914] = {				-- Vampiric Touch (target debuff test)
		auras = { 34914, },
		unit = "target",
	},
	[589] = {				-- Shadow Word: Pain
		auras = { 589, },
		unit = "target",
	},
	[335467] = {			-- Shadow Word: Madness
		auras = { 335467, },
		unit = "target",
	},
	[335467] = {			-- Devouring Plague
		auras = { 335467, },
		unit = "target",
	},
	[204197] = {			-- Purge the Wicked
		auras = { 204197, },
		unit = "target",
	},
	[228260] = {			-- Voidform
		auras = { 194249, },
	},
	[1242173] = {			-- Void Volley (Voidform)
		auras = { 194249, },
	},
	[228260] = {			-- Voidform
		auras = { 194249, },
	},
	[120644] = {			-- Halo (Power Surge)
		auras = { 453113, },
	},
	[47585] = {				-- Dispersion
		auras = { 47585, },
	},
	[391109] = {			-- Dark Ascension
		auras = { 391109, },
	},
	[15487] = {				-- Silence
		auras = { 15487, },
		unit = "target",
	},



	-- Demon Hunter
	[196718] = {			-- Darkness
		auras = { 209426, 398130, 398131, 398132, },
	},
	[207684] = {			-- Sigil of Misery (Effect)
		auras = { 207685 },
		unit = "target",
	},
	[217832] = {			-- Imprison
		auras = { 217832 },
		unit = "target",
	},
	[185245] = {			-- Torment (taunt)
		auras = { 185245 },
		unit = "target",
	},
	[179057] = {			-- Chaos Nova
		auras = { 179057 },
		unit = "target",
	},
	[202138] = {			-- Sigil of Chains (Effect)
		auras = { 204843 },
		unit = "target",
	},
	[202137] = {			-- Sigil of Chains (Effect)
		auras = { 204843 },
		unit = "target",
	},
	[188501] = {			-- Spectral Sight
		auras = { 188501, 1251417 },
	},
	[1251417] = {			-- Spectral Sight (Devourer)
		auras = { 188501, 1251417 },
	},

	-- Havoc
	[191427] = {			-- Metamorphosis
		auras = { 162264 },
	},
	[258920] = {			-- Immolation Aura (primary)
		auras = { 258920, 427912, 427913, 427914, },
	},
	[427917] = {			-- Immolation Aura (secondary)
		auras = { 258920, 427912, 427913, 427914, },
	},
	[456640] = {			-- Immolation Aura (primary - meta)
		auras = { 258920, 427912, 427913, 427914, },
	},
	[452487] = {			-- Immolation Aura (secondary - meta)
		auras = { 258920, 427912, 427913, 427914, },
	},
	[198589] = {			-- Blur
		auras = { 198589 },
	},

	-- Devourer
	[198589] = {			-- Blur
		auras = { 212800 },
	},
	[1241937] = {			-- Soul Immolation
		auras = { 1241937 },
	},
	[1245412] = {			-- Voidblade
		auras = { 1241532 },
		unit = "target",
	},
	[1245483] = {			-- Pierce the Veil (Voidblade)
		auras = { 1241532 },
		unit = "target",
	},
	[1245470] = {			-- Reaper's Toll (Voidblade)
		auras = { 1241532 },
		unit = "target",
	},
	[1239123] = {			-- Hungering Slash (Voidblade)
		auras = { 1241532 },
		unit = "target",
	},
	[1234195] = {			-- Void Nova
		auras = { 1234195 },
		unit = "target",
	},

	-- Vengeance
	[203720] = {			-- Demon Spikes
		auras = { 203819 },
	},
	[204021] = {			-- Fiery Brand
		auras = { 207771 },
		unit = "target",
	},
	[204596] = {			-- Sigil of Flame (Effect)
		auras = { 204598 },
		unit = "target",
	},
	[187827] = {			-- Metamorphosis
		auras = { 187827 },
	},
	[202137] = {			-- Sigil of Silence (Effect)
		auras = { 204490 },
		unit = "target",
	},
	[207407] = {			-- Soul Carver
		auras = { 207407 },
		unit = "target",
	},

	--Evoker
	[360806] = {			-- Sleep Walk
		auras = { 360806 },
		unit = "target",
	},
	[358385] = {			-- Landslide
		auras = { 355689 },
		unit = "target",
	},
	[363916] = {			-- Obsidian Scales
		auras = { 363916 },
	},
	[358267] = {			-- Hover
		auras = { 358267 },
	},
	[357208] = {			-- Fire Breath
		auras = { 357209 },
		unit = "target",
	},
	[374227] = {			-- Zephyr
		auras = { 374227 },
	},
	[372048] = {			-- Oppressing Roar
		auras = { 372048 },
	},
	[374968] = {			-- Time Spiral
		auras = { 375234 },
	},
	[406732] = {			-- Spatial Paradox
		auras = { 406732 },
	},

	-- Devastation
	[356995] = {			-- Disintegrate
		auras = { 436336 },
	},
	[375087] = {			-- Dragonrage
		auras = { 375087 },
	},
	[1292321] = {			-- Unbound Flame (Dragonrage)
		auras = { 1292323 },
	},

	-- Preservation
	[442204] = {			-- Breath of Eons
		auras = { 442204 },
	},
	[374348] = {			-- Renewing Blaze
		auras = { 374348 },
	},
	[355936] = {			-- Dream Breath
		auras = { 355941 },
	},
	[363534] = {			-- Rewind
		auras = { 363534 },
	},
	[366155] = {			-- Reversion
		auras = { 366155 },
	},
	[357170] = {			-- Time Dilation
		auras = { 357170 },
	},
	[370564] = {			-- Stasis
		auras = { 370562 },
	},
	[370537] = {			-- Stasis
		auras = { 370562 },
	},
	[1291636] = {			-- Temporal Barrier
		auras = { 1291636 },
	},

	-- Augmentation
	[442204] = {			-- Breath of Eons
		auras = { 442204 },
	},
	[395152] = {			-- Ebon Might
		auras = { 395152 },
	},
	[360827] = {			-- Blistering Scales
		auras = { 360827 },
	},

	-- Druid
	[8921] = {				-- Moonfire
		auras = { 8921 },
		unit = "target",
	},
	[1126] = {				-- Mark of the Wild
		auras = { 1126 },
	},
	[467] = {				-- Thorns
		auras = { 467 },
	},

	-- Balance

	-- Guardian

	-- Feral

	-- Restoration

};

AuraDataAddon.spellData = spellData;

local itemData = {
	[250215] = {1250533},		-- Freightrunner's Flask (trinket test)
};

AuraDataAddon.itemData = itemData;