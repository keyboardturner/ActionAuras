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
	[59547] = {					-- Gift of the Naaru (Draenei)
		auras = { 59547 },
	},

	--Bloodlusts etc.
	[390386] = {			-- Fury of the Aspects
		auras = { 390386, 90355, 32182, 2825, 160452, 264667, 80353, 80354, 466904, 35476, 146555, 178207, 230935, 256740, 309658, 381301, 441076, 444257, 1243972 },
		anySource = true,
	},
	[80353] = {				-- Time Warp
		auras = { 390386, 90355, 32182, 2825, 160452, 264667, 80353, 80354, 466904, 35476, 146555, 178207, 230935, 256740, 309658, 381301, 441076, 444257, 1243972 },
		anySource = true,
	},
	[272678] = {			-- Primal Rage
		auras = { 390386, 90355, 32182, 2825, 160452, 264667, 80353, 80354, 466904, 35476, 146555, 178207, 230935, 256740, 309658, 381301, 441076, 444257, 1243972 },
		anySource = true,
	},
	[32182] = {				-- Heroism
		auras = { 390386, 90355, 32182, 2825, 160452, 264667, 80353, 80354, 466904, 35476, 146555, 178207, 230935, 256740, 309658, 381301, 441076, 444257, 1243972 },
		anySource = true,
	},
	[2825] = {				-- Bloodlust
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
		auras = { 8921, 8924, 164812 },
		unit = "target",
		--forever = true, -- compatible on both
	},
	[8924] = {				-- Moonfire (Rank 2)
		auras = { 8921, 8924 },
		unit = "target",
		forever = true,
	},
	[1126] = {				-- Mark of the Wild (Rank 1)
		auras = { 1126, 5232 },
		--forever = true, -- compatible on both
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
		--forever = true, -- compatible on both
	},
	[6795] = {				-- Growl
		auras = { 6795 },
		unit = "target",
	},
	[77761] = {				-- Stampeding Roar (Bear)
		auras = { 77761, 77764, 106898 },
	},
	[77764] = {				-- Stampeding Roar (Cat)
		auras = { 77761, 77764, 106898 },
	},
	[16979] = {				-- Wild Charge (Bear)
		auras = { 45334, 50259 },
		unit = "target",
	},
	[49376] = {				-- Wild Charge (Cat)
		auras = { 45334, 50259 },
		unit = "target",
	},
	[102359] = {			-- Mass Entanglement
		auras = { 102359 },
		unit = "target",
	},
	[22812] = {				-- Barkskin
		auras = { 22812 },
	},
	[1850] = {				-- Dash
		auras = { 1850 },
	},
	[102793] = {			-- Ursol's Vortex
		duration = 10,
	},

	-- Balance
	[93402] = {				-- Sunfire
		auras = { 164815 },
		unit = "target",
	},
	[194223] = {			-- Celestial Alignment
		auras = { 164815 },
	},
	[78675] = {				-- Solar Beam
		duration = 8,
	},
	[1233272] = {			-- Lunar Eclipse
		auras = { 48518 },
	},
	[1233346] = {			-- Solar Eclipse
		auras = { 48517 },
	},
	[191034] = {			-- Starfall
		auras = { 191034 },
	},


	-- Guardian
	[99] = {				-- Demoralizing Roar (Rank 1) / Incapacitating Roar
		auras = { 99 },
		unit = "target",
		--forever = true, -- compatible on both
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
	[77758] = {				-- Thrash
		auras = { 192090 },
		unit = "target",
	},
	[22842] = {				-- Frenzied Regeneration
		auras = { 22842 },
	},
	[192081] = {			-- Ironfur
		auras = { 192081 },
	},
	[50334] = {				-- Berserk (Bear)
		auras = { 50334, 106951, 102558 },
	},
	[102558] = {			-- Incarnation: Guardian of Ursoc
		auras = { 50334, 106951, 102558 },
	},
	[6807] = {				-- Ravage (Maul)
		auras = { 451177 },
		unit = "target",
	},
	[400254] = {			-- Ravage (Raze)
		auras = { 451177 },
		unit = "target",
	},
	[441605] = {			-- Ravage
		auras = { 451177 },
		unit = "target",
	},
	[204066] = {			-- Lunar Beam
		auras = { 1270292 },
		unit = "target",
	},

	-- Feral
	[106951] = {			-- Berserk (Cat)
		auras = { 50334, 106951, 102558 },
	},
	[5217] = {				-- Tiger's Fury
		auras = { 5217 },
	},
	[61336] = {				-- Survival Instincts
		auras = { 61336 },
	},
	[1822] = {				-- Rake
		auras = { 155722 },
		unit = "target",
	},
	[1079] = {				-- Rip
		auras = { 1079 },
		unit = "target",
	},
	[1243807] = {			-- Frantic Frenzy
		auras = { 274838, 1244079 },
		unit = "target",
	},
	[274837] = {			-- Feral Frenzy
		auras = { 274838, 1244079 },
		unit = "target",
	},
	[22568] = {				-- Ravage (Ferocious Bite)
		auras = { 441812 },
		unit = "target",
	},
	[441591] = {			-- Ravage
		auras = { 441812 },
		unit = "target",
	},

	-- Restoration
	[8936] = {				-- Regrowth
		auras = { 8936 },
	},
	[48438] = {				-- Wild Growth
		auras = { 48438 },
	},
	[145205] = {			-- Efflorescence
		auras = { 145205 },
	},
	[774] = {				-- Rejuvenation
		auras = { 774 },
	},
	[33763] = {				-- Lifebloom
		auras = { 33763 },
	},
	[102342] = {			-- Ironbark
		auras = { 102342 },
	},
	[474750] = {			-- Symbiotic Relationship
		auras = { 474754, 474750 },
	},



	-- Hunter
	[1978] = {				-- Serpent Sting (Rank 1)
		auras = { 1978 },
		unit = "target",
		forever = true,
	},
	[109248] = {			-- Binding Shot
		auras = { 117526 },
		unit = "target",
	},
	[19577] = {				-- Intimidation
		auras = { 24394 },
		unit = "target",
	},
	[187650] = {			-- Freezing Trap
		auras = { 3355 },
		unit = "target",
	},
	[5384] = {				-- Feign Death
		auras = { 5384 },
	},
	[109304] = {			-- Exhilaration
		auras = { 385540 },
	},
	[781] = {				-- Disengage
		auras = { 118922 },
	},
	[195645] = {			-- Wing Clip
		auras = { 195645 },
		unit = "target",
	},
	[1543] = {				-- Flare
		duration = 20,
	},
	[34477] = {				-- Misdirection
		auras = { 34477,35079 },
	},
	[136] = {				-- Mend Pet
		auras = { 136 },
		unit = "pet", -- need to add support
	},
	[264735] = {			-- Survival of the Fittest
		auras = { 264735 },
	},
	[186265] = {			-- Aspect of the Turtle
		auras = { 186265 },
	},
	[186257] = {			-- Aspect of the Cheetah
		auras = { 186257, 186258 },
	},
	[321297] = {			-- Eyes of the Beast
		auras = { 321297 },
	},
	[1462] = {				-- Beast Lore
		auras = { 1462 },
		unit = "target",
	},
	[199483] = {			-- Camouflage
		auras = { 199483 },
	},

	-- Marksman
	[288613] = {			-- Trueshot
		auras = { 288613 },
	},
	[260243] = {			-- Volley
		auras = { 260243 },
	},
	[257620] = {			-- Multi-Shot
		auras = { 257622 },
	},
	[212431] = {			-- Explosive Shot
		auras = { 212431 },
		unit = "target",
	},
	[474421] = {			-- Intimidation
		auras = { 474421 },
		unit = "target",
	},

	-- Beast Mastery
	[217200] = {			-- Barbed Shot
		auras = { 246152 },
	},
	[1264359] = {			-- Wild Thrash (Beast Cleave)
		auras = { 268877 },
	},
	[19574] = {				-- Bestial Wrath
		auras = { 19574 },
	},

	-- Survival
	[1250646] = {			-- Takedown
		auras = { 1250646 },
	},
	[259489] = {			-- Tip of the Spear (Kill Command)
		auras = { 260286 },
	},
	[259495] = {			-- Wildfire Bomb
		auras = { 1253171, 269747 },
		unit = "target",
	},
	[186289] = {			-- Aspect of the Eagle
		auras = { 186289 },
	},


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


	-- Warlock
	[104773] = {				-- Unending Resolve
		auras = { 104773 },
	},
	[108416] = {				-- Dark Pact
		auras = { 108416 },
	},
	[111771] = {				-- Demonic Gateway
		auras = { 113942 },
	},
	[385899] = {				-- Soulburn
		auras = { 387626 },
	},
	[334275] = {				-- Curse of Exhaustion
		auras = { 334275 },
		unit = "target",
	},
	[334275] = {				-- Curse of Exhaustion
		auras = { 334275 },
		unit = "target",
	},
	[702] = {					-- Curse of Weakness
		auras = { 702 },
		unit = "target",
	},
	[1714] = {					-- Curse of Weakness
		auras = { 1714 },
		unit = "target",
	},
	[48018] = {					-- Demonic Circle
		auras = { 48018 },
	},
	[20707] = {					-- Soulstone
		auras = { 20707 },
	},
	[6789] = {					-- Mortal Coil
		auras = { 6789 },
		unit = "target",
	},
	[5782] = {					-- Fear
		auras = { 118699 },
		unit = "target",
	},
	[445468] = {				-- Wither
		auras = { 445474 },
		unit = "target",
	},
	[5484] = {					-- Howl of Terror
		auras = { 5484 },
		unit = "target",
	},
	[442804] = {				-- Curse of the Satyr
		auras = { 442804 },
		unit = "target",
	},

	-- Affliction
	[48181] = {					-- Haunt
		auras = { 48181 },
		unit = "target",
	},
	--[172] = {					-- Corruption
	--	auras = { 146739 }, -- infinite duration once applied, may need to add in talent modifier
	--	unit = "target",
	--},
	[980] = {					-- Haunt
		auras = { 980 },
		unit = "target",
	},
	[205180] = {				-- Summon Darkglare
		auras = { 205180 },
	},
	[1259790] = {				-- Unstable Affliction
		auras = { 1259790 },
		unit = "target",
	},
	[27243] = {					-- Seed of Corruption
		auras = { 27243 },
		unit = "target",
	},
	[30283] = {					-- Shadowfury
		auras = { 30283 },
		unit = "target",
	},
	[710] = {					-- Banish
		auras = { 710 },
		unit = "target",
	},
	[5697] = {					-- Unending Breath
		auras = { 5697 },
	},

	-- Demonology
	[264178] = {				-- Demonbolt
		auras = { 264173 },
	},
	[119914] = {				-- Axe Toss
		auras = { 89766 },
		unit = "target",
	},
	[1276672] = {				-- Summon Doomguard
		auras = { 1276672 },
	},
	[1276467] = {				-- Grimoire: Fel Ravager
		auras = { 1288950 },
	},
	[388215] = {				-- Devour Magic (Grimoire: Fel Ravager)
		auras = { 1276610 },
	},

	-- Destruction
	[17962] = {					-- Backdraft (Conflagrate)
		auras = { 117828 },
	},
	[17877] = {					-- Shadowburn
		auras = { 1311913 },
		unit = "target",
	},
	[1122] = {					-- Rain of Chaos
		auras = { 266087 },
	},


	-- Mage
	[130] = {					-- Slow Fall
		auras = { 130 },
	},
	[342245] = {				-- Alter Time
		auras = { 342246 },
	},
	[342247] = {				-- Alter Time (On Use)
		auras = { 342246 },
	},
	[55342] = {					-- Mirror Image
		auras = { 55342 },
	},
	[45438] = {					-- Ice Block
		auras = { 45438 },
	},
	[110959] = {				-- Greater Invisibility
		auras = { 110960 },
	},
	[122] = {					-- Frost Nova
		auras = { 122 },
		unit = "target",
	},
	[118] = {					-- Polymorph
		auras = { 219393 },
		unit = "target",
	},
	[414658] = {				-- Ice Cold (Ice Block Talent)
		auras = { 414658 },
	},
	[31661] = {					-- Dragon's Breath
		auras = { 31661 },
		unit = "target",
	},

	-- Arcane
	[5143] = {					-- Arcane Missiles
		auras = { 263725 },
	},
	[321507] = {				-- Touch of the Magi
		auras = { 210824 },
		unit = "target",
	},
	[235450] = {				-- Prismatic Barrier
		auras = { 235450 },
	},
	[365350] = {				-- Arcane Surge
		auras = { 365362 },
	},

	-- Fire
	[235313] = {				-- Blazing Barrier
		auras = { 235313 },
	},
	[190319] = {				-- Combustion
		auras = { 190319 },
	},

	-- Frost
	[11426] = {					-- Ice Barrier
		auras = { 11426 },
	},


	-- Shaman
	[108271] = {				-- Astral Shift
		auras = { 108271 },
	},
	[58875] = {					-- Spirit Walk
		auras = { 58875 },
	},
	[51485] = {					-- Earthgrab Totem
		auras = { 64695 },
	},
	[192106] = {				-- Lightning Shield
		auras = { 192106 },
	},
	[462854] = {				-- Skyfury
		auras = { 462854 },
	},
	[974] = {					-- Earth Shield
		auras = { 383648 },
	},
	[470411] = {				-- Flame Shock
		auras = { 188389 },
		unit = "target",
	},
	[470057] = {				-- Voltaic Blaze (Flame Shock)
		auras = { 188389 },
		unit = "target",
	},
	[79206] = {					-- Spiritwalker's Grace
		auras = { 79206 },
	},
	[51514] = {					-- Hex
		auras = { 51514 },
		unit = "target",
	},

	-- Enhancement
	[187874] = {				-- Crash Lightning
		auras = { 1252415 },
	},
	[114051] = {				-- Ascendance
		auras = { 114051 },
	},

	-- Elemental
	[51505] = {					-- Lava Burst
		auras = { 77762 },
	},
	[191634] = {				-- Stormkeeper
		auras = { 191634 },
	},
	[117014] = {				-- Elemental Blast
		auras = { 173184, 173183, 118522 },
	},
	[114050] = {				-- Ascendance
		auras = { 114050 },
	},

	-- Restoration
	[73920] = {					-- Healing Rain
		auras = { 1307888 },
	},
	[444995] = {				-- Surging Totem (Healing Rain)
		auras = { 1307888 },
	},
	[52127] = {					-- Water Shield
		auras = { 52127 },
	},
	[114052] = {				-- Ascendance
		auras = { 114052 },
	},
	[61295] = {					-- Riptide
		auras = { 61295 },
	},


	-- Rogue
	[5277] = {					-- Evasion
		auras = { 5277 },
	},
	[1966] = {					-- Feint
		auras = { 1966 },
	},
	[2094] = {					-- Blind
		auras = { 2094, 427773 },
		unit = "target",
	},
	[408] = {					-- Kidney Shot
		auras = { 408 },
		unit = "target",
	},
	[1833] = {					-- Cheap Shot
		auras = { 1833 },
		unit = "target",
	},
	[2983] = {					-- Sprint
		auras = { 2983 },
	},
	[185311] = {				-- Crimson Vial
		auras = { 185311 },
	},
	[31224] = {					-- Cloak of Shadows
		auras = { 31224 },
	},
	[315496] = {				-- Slice and Dice
		auras = { 315496 },
	},
	[1856] = {					-- Vanish
		auras = { 11327 },
	},
	[114018] = {				-- Shroud of Concealment
		auras = { 114018 },
	},
	[6770] = {					-- Sap
		auras = { 6770 },
		unit = "target",
	},
	[115191] = {				-- Subterfuge (Stealth)
		auras = { 115192 },
	},

	-- Outlaw
	[1214909] = {				-- Roll the Bones
		auras = { 1214933, 1214934, 1214935, 1214937 }, -- 1, 2, 3, jackpot
	},
	[271877] = {				-- Blade Rush
		auras = { 271896, },
	},
	[13877] = {					-- Blade Flurry
		auras = { 13877 },
	},
	[13750] = {					-- Adrenaline Rush
		auras = { 13750 },
	},
	[381989] = {				-- Keep It Rolling
		auras = { 1214937 }, -- jackpot
	},

	-- Assassination
	[703] = {					-- Garrote
		auras = { 703 },
		unit = "target",
	},
	[1943] = {					-- Rupture
		auras = { 1943 },
		unit = "target",
	},
	[385627] = {				-- Kingsbane
		auras = { 385627 },
		unit = "target",
	},
	[36554] = {					-- Shadowstep
		auras = { 36554 },
	},
	[32645] = {					-- Envenom
		auras = { 32645 },
	},
	[360194] = {				-- Deathmark
		auras = { 360194 },
		unit = "target",
	},

	-- Subtlety
	[185313] = {				-- Shadow Dance
		auras = { 185422 },
	},
	[426591] = {				-- Goremaw's Bite
		auras = { 426593	 },
		unit = "target",
	},
	[121471] = {				-- Shadow Blades
		auras = { 121471 },
	},


	-- Monk
	[116841] = {				-- Tiger's Lust
		auras = { 116841 },
	},
	[109132] = {				-- Lighter Than Air (Roll)
		auras = { 449609 },
	},
	[115203] = {				-- Fortifying Brew
		auras = { 120954 },
	},
	[116844] = {				-- Ring of Peace
		duration = 5,
	},
	[115078] = {				-- Paralysis
		auras = { 115078 },
		unit = "target",
	},
	[119381] = {				-- Leg Sweep
		auras = { 119381 },
		unit = "target",
	},
	[101643] = {				-- Transcendance
		auras = { 101643 },
	},
	[115546] = {				-- Provoke
		auras = { 116189 },
		unit = "target",
	},
	[116680] = {				-- Thunder Focus Tea
		auras = { 116680 },
	},

	-- Brewmaster
	[132578] = {				-- Invoke Niuzao, the Black Ox
		auras = { 132578 },
	},
	[115181] = {				-- Breath of Fire
		auras = { 123725 },
		unit = "target",
	},
	[121253] = {				-- Keg Smash
		auras = { 121253 },
		unit = "target",
	},
	[1241059] = {				-- Celestial Infusion
		auras = { 1241059 },
	},
	[205523] = {				-- Elusive Brawler (Blackout Kick)
		auras = { 195630 },
	},

	-- Mistweaver
	[115151] = {				-- Renewing Mists
		auras = { 119611 },
	},
	[116849] = {				-- Life Cocoon
		auras = { 116849 },
	},
	[124682] = {				-- Enveloping Mist
		auras = { 124682 },
	},
	[325197] = {				-- Invoke Chi-Ji, the Red Crane
		auras = { 325197 },
	},
	[115294] = {				-- Mana Tea
		auras = { 115867 },
	},

	-- Windwalker
	[122470] = {				-- Touch of Karma
		auras = { 122470 },
		unit = "target",
	},
	[1249625] = {				-- Zenith
		auras = { 1249625 },
	},
	[1272696] = {				-- Zenith Stomp
		auras = { 1249625 },
	},



};

AuraDataAddon.spellData = spellData;

local itemData = {
	[250215] = {1250533},		-- Freightrunner's Flask (trinket test)
};

AuraDataAddon.itemData = itemData;