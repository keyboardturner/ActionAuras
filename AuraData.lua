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
	[1259416] = {				-- Walk on Air (Skyborne)
		auras = { 1259416, 1259417 },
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
	[8921] = {				-- Moonfire (Rank 1)
		auras = { 8921, 8924 },
		unit = "target",
		forever = true,
	},
	[8924] = {				-- Moonfire (Rank 2)
		auras = { 8921, 8924 },
		unit = "target",
		forever = true,
	},
	[1126] = {				-- Mark of the Wild (Rank 1)
		auras = { 1126, 5232 },
		forever = true,
	},
	[5232] = {				-- Mark of the Wild (Rank 2)
		auras = { 1126, 5232 },
		forever = true,
	},
	[467] = {				-- Thorns (Rank 1)
		auras = { 467, 782 },
		forever = true,
	},
	[782] = {				-- Thorns (Rank 2)
		auras = { 467, 782 },
		forever = true,
	},
	[16689] = {				-- Nature's Grasp (Rank 1)
		auras = { 16689 },
		forever = true,
	},
	[339] = {				-- Entanling Roots (Rank 1)
		auras = { 339 },
		unit = "target",
		forever = true,
	},

	-- Balance

	-- Guardian
	[99] = {				-- Demoralizing Roar (Rank 1)
		auras = { 99 },
		unit = "target",
		forever = true,
	},
	[5229] = {				-- Enrage
		auras = { 5229 },
		forever = true,
	},
	[5211] = {				-- Bash (Rank 1)
		auras = { 5211 },
		unit = "target",
		forever = true,
	},

	-- Feral

	-- Restoration

	-- Hunter
	[1978] = {				-- Serpent Sting (Rank 1)
		auras = { 1978 },
		unit = "target",
		forever = true,
	},

	-- Marksman

	-- Beast Mastery

	-- Survival


	-- Death Knight
	[49039] = {				-- Lichborne
		auras = { 49039 },
	},
	[43265] = {				-- Death and Decay
		auras = { 43265, 188290 },
	},
	[56222] = {				-- Dark Command
		auras = { 56222 },
		unit = "target",
	},
	[45524] = {				-- Chains of Ice
		auras = { 45524 },
		unit = "target",
	},
	[48707] = {				-- Anti-Magic Shell
		auras = { 48707 },
	},
	[48265] = {				-- Death's Advance
		auras = { 48265 },
	},
	[3714] = {				-- Path of Frost
		auras = { 3714 },
	},
	[207167] = {			-- Blinding Sleet
		auras = { 207167 },
		unit = "target",
	},
	[46585] = {				-- Raise Dead
		duration = 60, -- can't grab totem data because secret in combat
	},
	[51052] = {				-- Anti-Magic Zone
		duration = 8,
	},
	[48792] = {				-- Icebound Fortitude
		auras = { 48792 },
	},
	[439843] = {			-- Reaper's Mark
		auras = { 434765 },
		unit = "target",
	},

	-- Blood
	[195292] = {			-- Death's Caress (Blood Plague)
		auras = { 55078 },
		unit = "target",
	},
	[108199] = {			-- Gorefiend's Grasp
		auras = { 108199 },
		unit = "target",
	},
	[195182] = {			-- Marrowrend
		auras = { 195181 },
	},
	[221562] = {			-- Asphyxiate
		auras = { 221562 },
		unit = "target",
	},
	[49028] = {				-- Dancing Rune Weapon
		auras = { 81256 },
	},
	[50842] = {				-- Blood Boil (Blood Plague)
		auras = { 55078 },
		unit = "target",
	},
	[49998] = {				-- Death Strike (Blood Shield)
		auras = { 77535 },
	},

	-- Frost
	[196770] = {			-- Remorseless Winter
		auras = { 196770 },
	},
	[49184] = {				-- Howling Blast (Frost Fever)
		auras = { 55095 },
		unit = "target",
	},
	[51271] = {				-- Pillar of Frost
		auras = { 51271 },
	},
	[1249658] = {			-- Breath of Sindragosa
		auras = { 1249658 },
	},

	-- Unholy
	[77575] = {				-- Outbreak (Dread Plague)
		auras = { 1240996 },
		unit = "target",
	},
	[55090] = {				-- Scourge Strike (Virulent Plague)
		auras = { 191587 },
		unit = "target",
	},
	[85948] = {				-- Festering Strike (Lesser Ghoul)
		auras = { 1254252 },
	},
	[444347] = {			-- Death Charge
		auras = { 444347 },
	},
	[212552] = {			-- Wraith Walk
		auras = { 444347 },
	},
	[42650] = {				-- Army of the Dead
		auras = { 42650 },
	},
	[343294] = {			-- Soul Reaper
		auras = { 1241521 },
		unit = "target",
	},


	-- Warrior
	[23920] = {				-- Spell Reflection
		auras = { 23920 },
	},
	[18499] = {				-- Berserker Rage
		auras = { 18499 },
	},
	[46968] = {				-- Shockwave
		auras = { 132168 },
		unit = "target",
	},
	[107570] = {			-- Storm Bolt
		auras = { 132169 },
		unit = "target",
	},
	[1715] = {				-- Hamstring
		auras = { 1715 },
		unit = "target",
	},
	[97462] = {				-- Rallying Cry
		auras = { 97462 },
	},
	[355] = {				-- Taunt
		auras = { 355 },
		unit = "target",
	},
	[100] = {				-- Charge
		auras = { 105771 },
		unit = "target",
	},

	-- Arms
	[446035] = {				-- Bladestorm
		auras = { 446035 },
	},
	[118038] = {				-- Die by the Sword
		auras = { 118038 },
	},
	[167105] = {				-- Colossus Smash
		auras = { 208086 },
		unit = "target",
	},
	[772] = {					-- Rend
		auras = { 388539 },
		unit = "target",
	},

	-- Fury
	[190411] = {				-- Whirlwind
		auras = { 85739 },
	},
	[1719] = {					-- Recklessness
		auras = { 1719 },
	},
	[107574] = {				-- Avatar
		auras = { 107574 },
	},
	[5308] = {					-- Execute (Sudden Death)
		auras = { 52437 },
	},

	-- Protection
	[190456] = {				-- Ignore Pain
		auras = { 190456 },
	},
	[2565] = {					-- Shield Block
		auras = { 132404 },
	},
	[386071] = {				-- Disrupting Shout
		auras = { 386071 },
		unit = "target",
	},
	[1160] = {					-- Demoralizing Shout
		auras = { 1160 },
		unit = "target",
	},
	[12323] = {					-- Piercing Howl
		auras = { 12323 },
		unit = "target",
	},
	[871] = {					-- Shield Wall
		auras = { 871 },
	},

	-- Paladin
	[433568] = {				-- Rite of Sanctification
		auras = { 433550 },
	},
	[642] = {					-- Divine Shield
		auras = { 642 },
	},
	[190784] = {				-- Divine Steed
		auras = { 254474 },
	},
	[1044] = {					-- Blessing of Freedom
		auras = { 1044 },
	},
	[1022] = {					-- Blessing of Protection
		auras = { 1022 },
	},
	[6940] = {					-- Blessing of Sacrifice
		auras = { 6940 },
	},
	[62124] = {					-- Hand of Reckoning
		auras = { 62124 },
		unit = "target",
	},
	[853] = {					-- Hammer of Justice
		auras = { 853 },
		unit = "target",
	},
	[115750] = {				-- Blinding Light
		auras = { 105421 },
		unit = "target",
	},
	[375576] = {				-- Divine Hammer (Divine Toll)
		auras = { 198034 },
	},
	[403876] = {				-- Divine Protection
		auras = { 403876 },
	},




	-- Holy
	[275773] = {				-- Judgment
		auras = { 414022 },
		unit = "target",
	},
	[31821] = {					-- Aura Mastery
		auras = { 31821 },
	},
	[498] = {					-- Divine Protection
		auras = { 498 },
	},


	-- Retribution
	[24275] = {					-- Hammer of Wrath (Judgment)
		auras = { 197277 },
		unit = "target",
	},
	[20271] = {					-- Judgment
		auras = { 197277 },
		unit = "target",
	},
	[255937] = {				-- Truth's Wake (Wake of Ashes)
		auras = { 403695 },
		unit = "target",
	},
	[427453] = {				-- Hammer of Light (Wake of Ashes - Templar)
		auras = { 427441 }, --requires ACTIONBAR_UPDATE_USABLE, look into better solution later
	},
	[31884] = {					-- Avenging Wrath
		auras = { 31884 },
	},
	[343527] = {				-- Execution Sentence
		auras = { 1260251 },
		unit = "target",
	},
	[184575] = {				-- Execution Sentence
		auras = { 383346 },
		unit = "target",
	},



	-- Protection
	[31884] = {					-- Avenging Wrath
		auras = { 31884 },
	},
	[389539] = {				-- Avenging Wrath (Sentinel)
		auras = { 389539 },
	},
	[432472] = {				-- Sacred Weapon / Holy Bulwark
		auras = { 432496, 432502 },
	},
	[432459] = {				-- Sacred Weapon / Holy Bulwark
		auras = { 432496, 432502 },
	},
	[31935] = {					-- Avenger's Shield
		auras = { 31935 },
		unit = "target",
	},
	[31850] = {					-- Ardent Defender
		auras = { 31850 },
	},
	[26573] = {					-- Concecration
		auras = { 204242 },
		unit = "target",
	},
	[53600] = {					-- Shield of the Righteous
		auras = { 132403 },
	},
	[204019] = {				-- Blessed Hammer
		auras = { 204301 },
		unit = "target",
	},
	[86659] = {					-- Guardian of Ancient Kings
		auras = { 212641 },
	},
	[204018] = {				-- Blessing of Spellwarding
		auras = { 204018 },
	},
	[275779] = {				-- Judgment
		auras = { 197277 },
		unit = "target",
	},
	[1241413] = {				-- Hammer of Wrath (Judgment)
		auras = { 197277 },
		unit = "target",
	},




};

AuraDataAddon.spellData = spellData;

local itemData = {
	[250215] = {1250533},		-- Freightrunner's Flask (trinket test)
};

AuraDataAddon.itemData = itemData;