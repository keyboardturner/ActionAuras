local AddonName, AuraDataAddon = ...;

local spellData = {

	-- Racials
	{
		[256948] = {				-- Spacial Rift (Void Elf)
			auras = { 256948, },
			races = { 29 },
		},
	},
	{
		[257040] = {				-- Spacial Rift Active Use (Void Elf)
			auras = { 256948, },
			races = { 29 },
		},
	},
	{
		[1259705] = {				-- Read Ley Line (Skyborne)
			auras = { 1270842, 1259691, },
			races = { 95, 96 },
		},
	},
	{
		[1259416] = {				-- Walk on Air (Skyborne)
			auras = { 1259416, 1259417 },
			races = { 95, 96 },
		},
	},
	{
		[59547] = {					-- Gift of the Naaru (Draenei)
			auras = { 59547 },
			races = { 11 },
		},
	},

	--Bloodlusts etc.
	{
		[390386] = {			-- Fury of the Aspects
			auras = { 390386, 90355, 32182, 2825, 160452, 264667, 80353, 80354, 466904, 35476, 146555, 178207, 230935, 256740, 309658, 381301, 441076, 444257, 1243972 },
			anySource = true,
			classes = { 13 },
		},
	},
	{
		[80353] = {				-- Time Warp
			auras = { 390386, 90355, 32182, 2825, 160452, 264667, 80353, 80354, 466904, 35476, 146555, 178207, 230935, 256740, 309658, 381301, 441076, 444257, 1243972 },
			anySource = true,
			classes = { 8 },
		},
	},
	{
		[272678] = {			-- Primal Rage
			auras = { 390386, 90355, 32182, 2825, 160452, 264667, 80353, 80354, 466904, 35476, 146555, 178207, 230935, 256740, 309658, 381301, 441076, 444257, 1243972 },
			anySource = true,
			classes = { 3 },
		},
	},
	{
		[32182] = {				-- Heroism
			auras = { 390386, 90355, 32182, 2825, 160452, 264667, 80353, 80354, 466904, 35476, 146555, 178207, 230935, 256740, 309658, 381301, 441076, 444257, 1243972 },
			anySource = true,
			classes = { 7 },
		},
	},
	{
		[2825] = {				-- Bloodlust
			auras = { 390386, 90355, 32182, 2825, 160452, 264667, 80353, 80354, 466904, 35476, 146555, 178207, 230935, 256740, 309658, 381301, 441076, 444257, 1243972 },
			anySource = true,
			classes = { 7 },
		},
	},


	-- Priest
	{
		[586] = {				-- Fade
			auras = { 586, },
			classes = { 5 },
		},
	},
	{
		[19236] = {				-- Desperate Prayer
			auras = { 19236, },
			classes = { 5 },
		},
	},
	{
		[15286] = {				-- Vampiric Embrace
			auras = { 15286, },
			classes = { 5 },
		},
	},
	{
		[10060] = {				-- Power Infusion
			auras = { 10060, },
			classes = { 5 },
		},
	},
	{
		[121536] = {			-- Angelic Feather
			auras = { 121557, },
			classes = { 5 },
		},
	},
	{
		[17] = {				-- Power Word: Shield
			auras = { 17, },
			classes = { 5 },
		},
	},
	

	-- Discipline

	{
		[33206] = {				-- Pain Suppression
			auras = { 33206, },
			classes = { 5 },
		},
	},
	{
		[47536] = {				-- Rapture
			auras = { 47536, },
			classes = { 5 },
		},
	},
	{
		[472433] = {			-- Evangelism
			auras = { 81700, },
			classes = { 5 },
		},
	},
	--[246287] = {			-- Evangelism (old)
	--	auras = { 246287, },
	--	classes = { 5 },
	--},
	{
		[271466] = {			-- Luminous Barrier
			auras = { 271466, },
			classes = { 5 },
		},
	},
	{
		[8092] = {				-- Mind Blast (Entropic Rift)
			auras = { 450193, },
			classes = { 5 },
		},
	},
	{
		[62618] = {				 -- Power Word: Barrier
			duration = 10,
			classes = { 5 },
		},
	},

	-- Holy
	--[21562] = 21562,		-- Power Word: Fortitude (test)
	{
		[33076] = {				-- Prayer of Mending (self test)
			auras = { 41635, },
			classes = { 5 },
		},
	},
	{
		[200183] = {			-- Apotheosis
			auras = { 200183, },
			classes = { 5 },
		},
	},
	{
		[64843] = {				-- Divine Hymn
			auras = { 64843, },
			classes = { 5 },
		},
	},
	{
		[47788] = {				-- Guardian Spirit
			auras = { 47788, },
			classes = { 5 },
		},
	},
	{
		[64901] = {				-- Symbol of Hope
			auras = { 64901, },
			classes = { 5 },
		},
	},
	{
		[14914] = {				-- Holy Fire
			auras = { 14914, },
			unit = "target",
			classes = { 5 },
		},
	},

	--Shadow
	{
		[34914] = {				-- Vampiric Touch (target debuff test)
			auras = { 34914, },
			unit = "target",
			classes = { 5 },
		},
	},
	{
		[589] = {				-- Shadow Word: Pain
			auras = { 589, },
			unit = "target",
			classes = { 5 },
		},
	},
	{
		[335467] = {			-- Shadow Word: Madness
			auras = { 335467, },
			unit = "target",
			classes = { 5 },
		},
	},
	{
		[204197] = {			-- Purge the Wicked
			auras = { 204197, },
			unit = "target",
			classes = { 5 },
		},
	},
	{
		[228260] = {			-- Voidform
			auras = { 194249, },
			classes = { 5 },
		},
	},
	{
		[1242173] = {			-- Void Volley (Voidform)
			auras = { 194249, },
			classes = { 5 },
		},
	},
	{
		[120644] = {			-- Halo (Power Surge)
			auras = { 453113, },
			classes = { 5 },
		},
	},
	{
		[47585] = {				-- Dispersion
			auras = { 47585, },
			classes = { 5 },
		},
	},
	{
		[391109] = {			-- Dark Ascension
			auras = { 391109, },
			classes = { 5 },
		},
	},
	{
		[15487] = {				-- Silence
			auras = { 15487, },
			unit = "target",
			classes = { 5 },
		},
	},



	-- Demon Hunter
	{
		[196718] = {			-- Darkness
			auras = { 209426, 398130, 398131, 398132, },
			classes = { 12 },
		},
	},
	{
		[207684] = {			-- Sigil of Misery (Effect)
			auras = { 207685 },
			unit = "target",
			classes = { 12 },
		},
	},
	{
		[217832] = {			-- Imprison
			auras = { 217832 },
			unit = "target",
			classes = { 12 },
		},
	},
	{
		[185245] = {			-- Torment (taunt)
			auras = { 185245 },
			unit = "target",
			classes = { 12 },
		},
	},
	{
		[179057] = {			-- Chaos Nova
			auras = { 179057 },
			unit = "target",
			classes = { 12 },
		},
	},
	{
		[202138] = {			-- Sigil of Chains (Effect)
			auras = { 204843 },
			unit = "target",
			classes = { 12 },
		},
	},
	{
		[188501] = {			-- Spectral Sight
			auras = { 188501, 1251417 },
			classes = { 12 },
		},
	},
	{
		[1251417] = {			-- Spectral Sight (Devourer)
			auras = { 188501, 1251417 },
			classes = { 12 },
		},
	},
	{
		[198589] = {			-- Blur
			auras = { 198589, 212800 },
			classes = { 12 },
		},
	},

	-- Havoc
	{
		[191427] = {			-- Metamorphosis
			auras = { 162264 },
			classes = { 12 },
		},
	},
	{
		[258920] = {			-- Immolation Aura (primary)
			auras = { 258920, 427912, 427913, 427914, },
			classes = { 12 },
		},
	},
	{
		[427917] = {			-- Immolation Aura (secondary)
			auras = { 258920, 427912, 427913, 427914, },
			classes = { 12 },
		},
	},
	{
		[456640] = {			-- Immolation Aura (primary - meta)
			auras = { 258920, 427912, 427913, 427914, },
			classes = { 12 },
		},
	},
	{
		[452487] = {			-- Immolation Aura (secondary - meta)
			auras = { 258920, 427912, 427913, 427914, },
			classes = { 12 },
		},
	},

	-- Devourer
	{
		[1241937] = {			-- Soul Immolation
			auras = { 1241937 },
			classes = { 12 },
		},
	},
	{
		[1245412] = {			-- Voidblade
			auras = { 1241532 },
			unit = "target",
			classes = { 12 },
		},
	},
	{
		[1245483] = {			-- Pierce the Veil (Voidblade)
			auras = { 1241532 },
			unit = "target",
			classes = { 12 },
		},
	},
	{
		[1245470] = {			-- Reaper's Toll (Voidblade)
			auras = { 1241532 },
			unit = "target",
			classes = { 12 },
		},
	},
	{
		[1239123] = {			-- Hungering Slash (Voidblade)
			auras = { 1241532 },
			unit = "target",
			classes = { 12 },
		},
	},
	{
		[1234195] = {			-- Void Nova
			auras = { 1234195 },
			unit = "target",
			classes = { 12 },
		},
	},

	-- Vengeance
	{
		[203720] = {			-- Demon Spikes
			auras = { 203819 },
			classes = { 12 },
		},
	},
	{
		[204021] = {			-- Fiery Brand
			auras = { 207771 },
			unit = "target",
			classes = { 12 },
		},
	},
	{
		[204596] = {			-- Sigil of Flame (Effect)
			auras = { 204598 },
			unit = "target",
			classes = { 12 },
		},
	},
	{
		[187827] = {			-- Metamorphosis
			auras = { 187827 },
			classes = { 12 },
		},
	},
	{
		[202137] = {			-- Sigil of Silence (Effect)
			auras = { 204490 },
			unit = "target",
			classes = { 12 },
		},
	},
	{
		[207407] = {			-- Soul Carver
			auras = { 207407 },
			unit = "target",
			classes = { 12 },
		},
	},


	--Evoker
	{
		[360806] = {			-- Sleep Walk
			auras = { 360806 },
			unit = "target",
			classes = { 13 },
		},
	},
	{
		[358385] = {			-- Landslide
			auras = { 355689 },
			unit = "target",
			classes = { 13 },
		},
	},
	{
		[363916] = {			-- Obsidian Scales
			auras = { 363916 },
			classes = { 13 },
		},
	},
	{
		[358267] = {			-- Hover
			auras = { 358267 },
			classes = { 13 },
		},
	},
	{
		[357208] = {			-- Fire Breath
			auras = { 357209 },
			unit = "target",
			classes = { 13 },
		},
	},
	{
		[374227] = {			-- Zephyr
			auras = { 374227 },
			classes = { 13 },
		},
	},
	{
		[372048] = {			-- Oppressing Roar
			auras = { 372048 },
			classes = { 13 },
		},
	},
	{
		[374968] = {			-- Time Spiral
			auras = { 375234 },
			classes = { 13 },
		},
	},
	{
		[406732] = {			-- Spatial Paradox
			auras = { 406732 },
			classes = { 13 },
		},
	},

	-- Devastation
	{
		[356995] = {			-- Disintegrate
			auras = { 436336 },
			classes = { 13 },
		},
	},
	{
		[375087] = {			-- Dragonrage
			auras = { 375087 },
			classes = { 13 },
		},
	},
	{
		[1292321] = {			-- Unbound Flame (Dragonrage)
			auras = { 1292323 },
			classes = { 13 },
		},
	},

	-- Preservation
	{
		[442204] = {			-- Breath of Eons
			auras = { 442204 },
			classes = { 13 },
		},
	},
	{
		[374348] = {			-- Renewing Blaze
			auras = { 374348 },
			classes = { 13 },
		},
	},
	{
		[355936] = {			-- Dream Breath
			auras = { 355941 },
			classes = { 13 },
		},
	},
	{
		[363534] = {			-- Rewind
			auras = { 363534 },
			classes = { 13 },
		},
	},
	{
		[366155] = {			-- Reversion
			auras = { 366155 },
			classes = { 13 },
		},
	},
	{
		[357170] = {			-- Time Dilation
			auras = { 357170 },
			classes = { 13 },
		},
	},
	{
		[370564] = {			-- Stasis
			auras = { 370562 },
			classes = { 13 },
		},
	},
	{
		[370537] = {			-- Stasis
			auras = { 370562 },
			classes = { 13 },
		},
	},
	{
		[1291636] = {			-- Temporal Barrier
			auras = { 1291636 },
			classes = { 13 },
		},
	},

	-- Augmentation
	{
		[395152] = {			-- Ebon Might
			auras = { 395152 },
			classes = { 13 },
		},
	},
	{
		[360827] = {			-- Blistering Scales
			auras = { 360827 },
			classes = { 13 },
		},
	},


	-- Druid
	{
		[8921] = {				-- Moonfire
			auras = { 8921, 8924, 164812 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[8921] = {				-- Moonfire (Rank 1)
			auras = { 8921, 8924, 8925, 8926, 8927, 8928, 8929, 9833, 9834, 9835 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[8924] = {				-- Moonfire (Rank 2)
			auras = { 8924, 8925, 8926, 8927, 8928, 8929, 9833, 9834, 9835 },
			unit = "target",
			forever = true,
			classes = { 11 },
		},
	},
	{
		[8925] = {				-- Moonfire (Rank 3)
			auras = { 8925, 8926, 8927, 8928, 8929, 9833, 9834, 9835 },
			unit = "target",
			forever = true,
			classes = { 11 },
		},
	},
	{
		[8926] = {				-- Moonfire (Rank 4)
			auras = { 8926, 8927, 8928, 8929, 9833, 9834, 9835 },
			unit = "target",
			forever = true,
			classes = { 11 },
		},
	},
	{
		[8927] = {				-- Moonfire (Rank 5)
			auras = { 8927, 8928, 8929, 9833, 9834, 9835 },
			unit = "target",
			forever = true,
			classes = { 11 },
		},
	},
	{
		[8928] = {				-- Moonfire (Rank 6)
			auras = { 8928, 8929, 9833, 9834, 9835 },
			unit = "target",
			forever = true,
			classes = { 11 },
		},
	},
	{
		[8929] = {				-- Moonfire (Rank 7)
			auras = { 8929, 9833, 9834, 9835 },
			unit = "target",
			forever = true,
			classes = { 11 },
		},
	},
	{
		[9833] = {				-- Moonfire (Rank 8)
			auras = { 9833, 9834, 9835 },
			unit = "target",
			forever = true,
			classes = { 11 },
		},
	},
	{
		[9834] = {				-- Moonfire (Rank 9)
			auras = { 9834, 9835 },
			unit = "target",
			forever = true,
			classes = { 11 },
		},
	},
	{
		[9835] = {				-- Moonfire (Rank 10)
			auras = { 9835 },
			unit = "target",
			forever = true,
			classes = { 11 },
		},
	},
	{
		[1126] = {				-- Mark of the Wild
			auras = { 1126, 5232, 6756, 5234, 8907, 9884, 9885, 21849, 21850, },
			classes = { 11 },
			anySource = true,
		},
	},
	{
		[1126] = {				-- Mark of the Wild (Rank 1)
			auras = { 1126, 5232, 6756, 5234, 8907, 9884, 9885, 21849, 21850, }, -- only higher ranks show
			classes = { 11 },
			forever = true,
			anySource = true,
		},
	},
	{
		[5232] = {				-- Mark of the Wild (Rank 2)
			auras = { 5232, 6756, 5234, 8907, 9884, 9885, 21849, 21850, },
			forever = true,
			classes = { 11 },
			anySource = true,
		},
	},
	{
		[6756] = {				-- Mark of the Wild (Rank 3)
			auras = { 6756, 5234, 8907, 9884, 9885, 21849, 21850, },
			forever = true,
			classes = { 11 },
			anySource = true,
		},
	},
	{
		[5234] = {				-- Mark of the Wild (Rank 4)
			auras = { 5234, 8907, 9884, 9885, 21849, 21850, },
			forever = true,
			classes = { 11 },
			anySource = true,
		},
	},
	{
		[8907] = {				-- Mark of the Wild (Rank 5)
			auras = { 8907, 9884, 9885, 21849, 21850, },
			forever = true,
			classes = { 11 },
			anySource = true,
		},
	},
	{
		[9884] = {				-- Mark of the Wild (Rank 6)
			auras = { 9884, 9885, 21849, 21850, },
			forever = true,
			classes = { 11 },
			anySource = true,
		},
	},
	{
		[9885] = {				-- Mark of the Wild (Rank 7)
			auras = { 9885, 21850 },
			forever = true,
			classes = { 11 },
			anySource = true,
		},
	},
	{
		[21849] = {				-- Gift of the Wild (Rank 1)
			auras = { 9884, 9885, 21849, 21850, },
			forever = true,
			classes = { 11 },
			anySource = true,
		},
	},
	{
		[21850] = {				-- Gift of the Wild (Rank 2)
			auras = { 9885, 21850 },
			forever = true,
			classes = { 11 },
			anySource = true,
		},
	},
	{
		[467] = {				-- Thorns (Rank 1)
			auras = { 467, 782, 1075, 8914, 9756, 9910 },
			forever = true,
			classes = { 11 },
		},
	},
	{
		[782] = {				-- Thorns (Rank 2)
			auras = { 782, 1075, 8914, 9756, 9910 },
			forever = true,
			classes = { 11 },
		},
	},
	{
		[1075] = {				-- Thorns (Rank 3)
			auras = { 1075, 8914, 9756, 9910 },
			forever = true,
			classes = { 11 },
		},
	},
	{
		[8914] = {				-- Thorns (Rank 4)
			auras = { 8914, 9756, 9910 },
			forever = true,
			classes = { 11 },
		},
	},
	{
		[9756] = {				-- Thorns (Rank 5)
			auras = { 9756, 9910 },
			forever = true,
			classes = { 11 },
		},
	},
	{
		[9910] = {				-- Thorns (Rank 6)
			auras = { 9910 },
			forever = true,
			classes = { 11 },
		},
	},
	{
		[16689] = {				-- Nature's Grasp (Rank 1)
			auras = { 16689, 16810, 16811, 16812, 16813, 17329 },
			forever = true,
			classes = { 11 },
		},
	},
	{
		[16810] = {				-- Nature's Grasp (Rank 2)
			auras = { 16810, 16811, 16812, 16813, 17329 },
			forever = true,
			classes = { 11 },
		},
	},
	{
		[16811] = {				-- Nature's Grasp (Rank 3)
			auras = { 16811, 16812, 16813, 17329 },
			forever = true,
			classes = { 11 },
		},
	},
	{
		[16812] = {				-- Nature's Grasp (Rank 4)
			auras = { 16812, 16813, 17329 },
			forever = true,
			classes = { 11 },
		},
	},
	{
		[16813] = {				-- Nature's Grasp (Rank 5)
			auras = { 16813, 17329 },
			forever = true,
			classes = { 11 },
		},
	},
	{
		[17329] = {				-- Nature's Grasp (Rank 6)
			auras = { 17329 },
			forever = true,
			classes = { 11 },
		},
	},
	{
		[339] = {				-- Entangling Roots
			auras = { 339 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[339] = {				-- Entangling Roots (Rank 1)
			auras = { 339, 1062, 5195, 5196, 9852, 9853 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[1062] = {				-- Entangling Roots (Rank 2)
			auras = { 1062, 5195, 5196, 9852, 9853 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[5195] = {				-- Entangling Roots (Rank 3)
			auras = { 5195, 5196, 9852, 9853 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[5196] = {				-- Entangling Roots (Rank 4)
			auras = { 5196, 9852, 9853 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9852] = {				-- Entangling Roots (Rank 5)
			auras = { 9852, 9853 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9853] = {				-- Entangling Roots (Rank 6)
			auras = { 9853 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[770] = {				-- Faerie Fire (Rank 1)
			auras = { 770, 778, 9749, 9907 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[778] = {				-- Faerie Fire (Rank 2)
			auras = { 778, 9749, 9907 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9749] = {				-- Faerie Fire (Rank 3)
			auras = { 9749, 9907 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9907] = {				-- Faerie Fire (Rank 4)
			auras = { 9907 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[2637] = {				-- Hibernate (Rank 1)
			auras = { 2637, 18657, 18658 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[18657] = {				-- Hibernate (Rank 2)
			auras = { 2637, 18657, 18658 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[18658] = {				-- Hibernate (Rank 3)
			auras = { 2637, 18657, 18658 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[6795] = {				-- Growl
			auras = { 6795 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[77761] = {				-- Stampeding Roar (Bear)
			auras = { 77761, 77764, 106898 },
			classes = { 11 },
		},
	},
	{
		[77764] = {				-- Stampeding Roar (Cat)
			auras = { 77761, 77764, 106898 },
			classes = { 11 },
		},
	},
	{
		[16979] = {				-- Wild Charge (Bear)
			auras = { 45334, 50259 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[49376] = {				-- Wild Charge (Cat)
			auras = { 45334, 50259 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[102359] = {			-- Mass Entanglement
			auras = { 102359 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[22812] = {				-- Barkskin
			auras = { 22812 },
			classes = { 11 },
		},
	},
	{
		[1850] = {				-- Dash
			auras = { 1850 },
			classes = { 11 },
		},
	},
	{
		[102793] = {			-- Ursol's Vortex
			duration = 10,
			classes = { 11 },
		},
	},

	-- Balance
	{
		[93402] = {				-- Sunfire
			auras = { 164815 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[194223] = {			-- Celestial Alignment
			auras = { 164815 },
			classes = { 11 },
		},
	},
	{
		[78675] = {				-- Solar Beam
			duration = 8,
			classes = { 11 },
		},
	},
	{
		[1233272] = {			-- Lunar Eclipse
			auras = { 48518 },
			classes = { 11 },
		},
	},
	{
		[1233346] = {			-- Solar Eclipse
			auras = { 48517 },
			classes = { 11 },
		},
	},
	{
		[191034] = {			-- Starfall
			auras = { 191034 },
			classes = { 11 },
		},
	},
	{
		[5570] = {				-- Insect Swarm (Rank 1)
			auras = { 5570 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[24974] = {				-- Insect Swarm (Rank 2)
			auras = { 24974 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[24975] = {				-- Insect Swarm (Rank 3)
			auras = { 24975 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[24976] = {				-- Insect Swarm (Rank 4)
			auras = { 24976 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[24977] = {				-- Insect Swarm (Rank 5)
			auras = { 24977 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[2908] = {				-- Soothe Animal (Rank 1)
			auras = { 2908, 8955, 9901 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[8955] = {				-- Soothe Animal (Rank 2)
			auras = { 2908, 8955, 9901 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9901] = {				-- Soothe Animal (Rank 3)
			auras = { 2908, 8955, 9901 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[414684] = {				-- Sunfire (Balance)
			auras = { 414684, 414689, 414687 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[414689] = {				-- Sunfire (Cat)
			auras = { 414684, 414689, 414687 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[414687] = {				-- Sunfire (Bear)
			auras = { 414684, 414689, 414687 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},



	-- Guardian
	{
		[99] = {				-- Incapacitating Roar
			auras = { 99 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[99] = {				-- Demoralizing Roar (Rank 1)
			auras = { 99, 1735, 9490, 9747, 9898 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[1735] = {				-- Demoralizing Roar (Rank 2)
			auras = { 1735, 9490, 9747, 9898 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9490] = {				-- Demoralizing Roar (Rank 3)
			auras = { 9490, 9747, 9898 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9747] = {				-- Demoralizing Roar (Rank 4)
			auras = { 9747, 9898 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9898] = {				-- Demoralizing Roar (Rank 5)
			auras = { 9898 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[5229] = {				-- Enrage
			auras = { 5229 },
			forever = true,
			classes = { 11 },
		},
	},
	{
		[5211] = {				-- Bash (Rank 1)
			auras = { 5211 },
			unit = "target",
			forever = true,
			classes = { 11 },
		},
	},
	{
		[77758] = {				-- Thrash
			auras = { 192090 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[22842] = {				-- Frenzied Regeneration
			auras = { 22842 },
			classes = { 11 },
		},
	},
	{
		[192081] = {			-- Ironfur
			auras = { 192081 },
			classes = { 11 },
		},
	},
	{
		[50334] = {				-- Berserk (Bear)
			auras = { 50334, 106951, 102558 },
			classes = { 11 },
		},
	},
	{
		[102558] = {			-- Incarnation: Guardian of Ursoc
			auras = { 50334, 106951, 102558 },
			classes = { 11 },
		},
	},
	{
		[6807] = {				-- Ravage (Maul)
			auras = { 451177 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[400254] = {			-- Ravage (Raze)
			auras = { 451177 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[441605] = {			-- Ravage
			auras = { 451177 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[204066] = {			-- Lunar Beam
			auras = { 1270292 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[414644] = {			-- Lacerate (Rank 1)
			auras = { 414644 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[1235826] = {			-- Lacerate (Rank 2)
			auras = { 1235826 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[1235827] = {			-- Lacerate (Rank 3)
			auras = { 1235827 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},

	-- Feral
	{
		[106951] = {			-- Berserk (Cat)
			auras = { 50334, 106951, 102558 },
			classes = { 11 },
		},
	},
	{
		[5217] = {				-- Tiger's Fury
			auras = { 5217 },
			classes = { 11 },
		},
	},
	{
		[61336] = {				-- Survival Instincts
			auras = { 61336 },
			classes = { 11 },
		},
	},
	{
		[408024] = {			-- Survival Instincts
			auras = { 408024 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[1822] = {				-- Rake
			auras = { 155722 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[1822] = {			-- Rake (Rank 1)
			auras = { 1822, 1823, 1824, 9904 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[1823] = {			-- Rake (Rank 2)
			auras = { 1823, 1824, 9904 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[1824] = {			-- Rake (Rank 3)
			auras = { 1824, 9904 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9904] = {			-- Rake (Rank 4)
			auras = { 9904 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[1079] = {				-- Rip
			auras = { 1079 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[1243807] = {			-- Frantic Frenzy
			auras = { 274838, 1244079 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[274837] = {			-- Feral Frenzy
			auras = { 274838, 1244079 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[22568] = {				-- Ravage (Ferocious Bite)
			auras = { 441812 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[441591] = {			-- Ravage
			auras = { 441812 },
			unit = "target",
			classes = { 11 },
		},
	},
	{
		[9005] = {				-- Pounce (Rank 1)
			auras = { 9005, 9823, 9827 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9823] = {				-- Pounce (Rank 2)
			auras = { 9005, 9823, 9827 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9827] = {				-- Pounce (Rank 3)
			auras = { 9005, 9823, 9827 },
			unit = "target",
			classes = { 11 },
			forever = true,
		},
	},

	-- Restoration
	{
		[8936] = {				-- Regrowth
			auras = { 8936 },
			classes = { 11 },
		},
	},
	{
		[8936] = {				-- Regrowth (Rank 1)
			auras = { 8936, 8938, 8939, 8940, 8941, 9750, 9856, 9857, 9858 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[8938] = {				-- Regrowth (Rank 2)
			auras = { 8938, 8939, 8940, 8941, 9750, 9856, 9857, 9858 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[8939] = {				-- Regrowth (Rank 3)
			auras = { 8939, 8940, 8941, 9750, 9856, 9857, 9858 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[8940] = {				-- Regrowth (Rank 4)
			auras = { 8940, 8941, 9750, 9856, 9857, 9858 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[8941] = {				-- Regrowth (Rank 5)
			auras = { 8941, 9750, 9856, 9857, 9858 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9750] = {				-- Regrowth (Rank 6)
			auras = { 9750, 9856, 9857, 9858 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9856] = {				-- Regrowth (Rank 7)
			auras = { 9856, 9857, 9858 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9857] = {				-- Regrowth (Rank 8)
			auras = { 9857, 9858 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9858] = {				-- Regrowth (Rank 9)
			auras = { 9858 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[48438] = {				-- Wild Growth
			auras = { 48438 },
			classes = { 11 },
		},
	},
	{
		[408120] = {				-- Wild Growth (Rank 1)
			auras = { 408120, 1238214, 1238215 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[1238214] = {				-- Wild Growth (Rank 1)
			auras = { 1238214, 1238215 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[1238215] = {				-- Wild Growth (Rank 1)
			auras = { 1238215 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[145205] = {			-- Efflorescence
			auras = { 145205 },
			classes = { 11 },
		},
	},
	{
		[774] = {				-- Rejuvenation
			auras = { 774 },
			classes = { 11 },
		},
	},
	{
		[774] = {				-- Rejuvenation (Rank 1)
			auras = { 774, 1058, 1430, 2090, 2091, 3627, 8910, 9839, 9840, 9841, 25299 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[1058] = {				-- Rejuvenation (Rank 2)
			auras = { 1058, 1430, 2090, 2091, 3627, 8910, 9839, 9840, 9841, 25299 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[1430] = {				-- Rejuvenation (Rank 3)
			auras = { 1430, 2090, 2091, 3627, 8910, 9839, 9840, 9841, 25299 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[2090] = {				-- Rejuvenation (Rank 4)
			auras = { 2090, 2091, 3627, 8910, 9839, 9840, 9841, 25299 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[2091] = {				-- Rejuvenation (Rank 5)
			auras = { 2091, 3627, 8910, 9839, 9840, 9841, 25299 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[3627] = {				-- Rejuvenation (Rank 6)
			auras = { 3627, 8910, 9839, 9840, 9841, 25299 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[8910] = {				-- Rejuvenation (Rank 7)
			auras = { 8910, 9839, 9840, 9841, 25299 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9839] = {				-- Rejuvenation (Rank 8)
			auras = { 9839, 9840, 9841, 25299 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9840] = {				-- Rejuvenation (Rank 9)
			auras = { 9840, 9841, 25299 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[9841] = {				-- Rejuvenation (Rank 10)
			auras = { 9841, 25299 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[25299] = {				-- Rejuvenation (Rank 11)
			auras = { 25299 },
			classes = { 11 },
			forever = true,
		},
	},
	{
		[33763] = {				-- Lifebloom
			auras = { 33763 },
			classes = { 11 },
		},
	},
	{
		[102342] = {			-- Ironbark
			auras = { 102342 },
			classes = { 11 },
		},
	},
	{
		[474750] = {			-- Symbiotic Relationship
			auras = { 474754, 474750 },
			classes = { 11 },
		},
	},



	-- Hunter
	{
		[1978] = {				-- Serpent Sting (Rank 1)
			auras = { 1978 },
			unit = "target",
			forever = true,
			classes = { 3 },
		},
	},
	{
		[109248] = {			-- Binding Shot
			auras = { 117526 },
			unit = "target",
			classes = { 3 },
		},
	},
	{
		[19577] = {				-- Intimidation
			auras = { 24394 },
			unit = "target",
			classes = { 3 },
		},
	},
	{
		[187650] = {			-- Freezing Trap
			auras = { 3355 },
			unit = "target",
			classes = { 3 },
		},
	},
	{
		[5384] = {				-- Feign Death
			auras = { 5384 },
			classes = { 3 },
		},
	},
	{
		[109304] = {			-- Exhilaration
			auras = { 385540 },
			classes = { 3 },
		},
	},
	{
		[781] = {				-- Disengage
			auras = { 118922 },
			classes = { 3 },
		},
	},
	{
		[195645] = {			-- Wing Clip
			auras = { 195645 },
			unit = "target",
			classes = { 3 },
		},
	},
	{
		[1543] = {				-- Flare
			duration = 20,
			classes = { 3 },
		},
	},
	{
		[34477] = {				-- Misdirection
			auras = { 34477,35079 },
			classes = { 3 },
		},
	},
	{
		[136] = {				-- Mend Pet
			auras = { 136 },
			unit = "pet", -- need to add support
			classes = { 3 },
		},
	},
	{
		[264735] = {			-- Survival of the Fittest
			auras = { 264735 },
			classes = { 3 },
		},
	},
	{
		[186265] = {			-- Aspect of the Turtle
			auras = { 186265 },
			classes = { 3 },
		},
	},
	{
		[186257] = {			-- Aspect of the Cheetah
			auras = { 186257, 186258 },
			classes = { 3 },
		},
	},
	{
		[321297] = {			-- Eyes of the Beast
			auras = { 321297 },
			classes = { 3 },
		},
	},
	{
		[1462] = {				-- Beast Lore
			auras = { 1462 },
			unit = "target",
			classes = { 3 },
		},
	},
	{
		[199483] = {			-- Camouflage
			auras = { 199483 },
			classes = { 3 },
		},
	},

	-- Marksman
	{
		[288613] = {			-- Trueshot
			auras = { 288613 },
			classes = { 3 },
		},
	},
	{
		[260243] = {			-- Volley
			auras = { 260243 },
			classes = { 3 },
		},
	},
	{
		[257620] = {			-- Multi-Shot
			auras = { 257622 },
			classes = { 3 },
		},
	},
	{
		[212431] = {			-- Explosive Shot
			auras = { 212431 },
			unit = "target",
			classes = { 3 },
		},
	},
	{
		[474421] = {			-- Intimidation
			auras = { 474421 },
			unit = "target",
			classes = { 3 },
		},
	},

	-- Beast Mastery
	{
		[217200] = {			-- Barbed Shot
			auras = { 246152 },
			classes = { 3 },
		},
	},
	{
		[1264359] = {			-- Wild Thrash (Beast Cleave)
			auras = { 268877 },
			classes = { 3 },
		},
	},
	{
		[19574] = {				-- Bestial Wrath
			auras = { 19574 },
			classes = { 3 },
		},
	},

	-- Survival
	{
		[1250646] = {			-- Takedown
			auras = { 1250646 },
			classes = { 3 },
		},
	},
	{
		[259489] = {			-- Tip of the Spear (Kill Command)
			auras = { 260286 },
			classes = { 3 },
		},
	},
	{
		[259495] = {			-- Wildfire Bomb
			auras = { 1253171, 269747 },
			unit = "target",
			classes = { 3 },
		},
	},
	{
		[186289] = {			-- Aspect of the Eagle
			auras = { 186289 },
			classes = { 3 },
		},
	},


	-- Death Knight
	{
		[49039] = {				-- Lichborne
			auras = { 49039 },
			classes = { 6 },
		},
	},
	{
		[43265] = {				-- Death and Decay
			auras = { 43265, 188290 },
			classes = { 6 },
		},
	},
	{
		[56222] = {				-- Dark Command
			auras = { 56222 },
			unit = "target",
			classes = { 6 },
		},
	},
	{
		[45524] = {				-- Chains of Ice
			auras = { 45524 },
			unit = "target",
			classes = { 6 },
		},
	},
	{
		[48707] = {				-- Anti-Magic Shell
			auras = { 48707 },
			classes = { 6 },
		},
	},
	{
		[48265] = {				-- Death's Advance
			auras = { 48265 },
			classes = { 6 },
		},
	},
	{
		[3714] = {				-- Path of Frost
			auras = { 3714 },
			classes = { 6 },
		},
	},
	{
		[207167] = {			-- Blinding Sleet
			auras = { 207167 },
			unit = "target",
			classes = { 6 },
		},
	},
	{
		[46585] = {				-- Raise Dead
			duration = 60, -- can't grab totem data because secret in combat
			classes = { 6 },
		},
	},
	{
		[51052] = {				-- Anti-Magic Zone
			duration = 8,
			classes = { 6 },
		},
	},
	{
		[48792] = {				-- Icebound Fortitude
			auras = { 48792 },
			classes = { 6 },
		},
	},
	{
		[439843] = {			-- Reaper's Mark
			auras = { 434765 },
			unit = "target",
			classes = { 6 },
		},
	},

	-- Blood
	{
		[195292] = {			-- Death's Caress (Blood Plague)
			auras = { 55078 },
			unit = "target",
			classes = { 6 },
		},
	},
	{
		[108199] = {			-- Gorefiend's Grasp
			auras = { 108199 },
			unit = "target",
			classes = { 6 },
		},
	},
	{
		[195182] = {			-- Marrowrend
			auras = { 195181 },
			classes = { 6 },
		},
	},
	{
		[221562] = {			-- Asphyxiate
			auras = { 221562 },
			unit = "target",
			classes = { 6 },
		},
	},
	{
		[49028] = {				-- Dancing Rune Weapon
			auras = { 81256 },
			classes = { 6 },
		},
	},
	{
		[50842] = {				-- Blood Boil (Blood Plague)
			auras = { 55078 },
			unit = "target",
			classes = { 6 },
		},
	},
	{
		[49998] = {				-- Death Strike (Blood Shield)
			auras = { 77535 },
			classes = { 6 },
		},
	},

	-- Frost
	{
		[196770] = {			-- Remorseless Winter
			auras = { 196770 },
			classes = { 6 },
		},
	},
	{
		[49184] = {				-- Howling Blast (Frost Fever)
			auras = { 55095 },
			unit = "target",
			classes = { 6 },
		},
	},
	{
		[51271] = {				-- Pillar of Frost
			auras = { 51271 },
			classes = { 6 },
		},
	},
	{
		[1249658] = {			-- Breath of Sindragosa
			auras = { 1249658 },
			classes = { 6 },
		},
	},

	-- Unholy
	{
		[77575] = {				-- Outbreak (Dread Plague)
			auras = { 1240996 },
			unit = "target",
			classes = { 6 },
		},
	},
	{
		[55090] = {				-- Scourge Strike (Virulent Plague)
			auras = { 191587 },
			unit = "target",
			classes = { 6 },
		},
	},
	{
		[85948] = {				-- Festering Strike (Lesser Ghoul)
			auras = { 1254252 },
			classes = { 6 },
		},
	},
	{
		[444347] = {			-- Death Charge
			auras = { 444347 },
			classes = { 6 },
		},
	},
	{
		[212552] = {			-- Wraith Walk
			auras = { 444347 },
			classes = { 6 },
		},
	},
	{
		[42650] = {				-- Army of the Dead
			auras = { 42650 },
			classes = { 6 },
		},
	},
	{
		[343294] = {			-- Soul Reaper
			auras = { 1241521 },
			unit = "target",
			classes = { 6 },
		},
	},


	-- Warrior
	{
		[23920] = {				-- Spell Reflection
			auras = { 23920 },
			classes = { 1 },
		},
	},
	{
		[18499] = {				-- Berserker Rage
			auras = { 18499 },
			classes = { 1 },
		},
	},
	{
		[46968] = {				-- Shockwave
			auras = { 132168 },
			unit = "target",
			classes = { 1 },
		},
	},
	{
		[107570] = {			-- Storm Bolt
			auras = { 132169 },
			unit = "target",
			classes = { 1 },
		},
	},
	{
		[1715] = {				-- Hamstring
			auras = { 1715 },
			unit = "target",
			classes = { 1 },
		},
	},
	{
		[97462] = {				-- Rallying Cry
			auras = { 97462 },
			classes = { 1 },
		},
	},
	{
		[355] = {				-- Taunt
			auras = { 355 },
			unit = "target",
			classes = { 1 },
		},
	},
	{
		[100] = {				-- Charge
			auras = { 105771 },
			unit = "target",
			classes = { 1 },
		},
	},

	-- Arms
	{
		[446035] = {				-- Bladestorm
			auras = { 446035 },
			classes = { 1 },
		},
	},
	{
		[118038] = {				-- Die by the Sword
			auras = { 118038 },
			classes = { 1 },
		},
	},
	{
		[167105] = {				-- Colossus Smash
			auras = { 208086 },
			unit = "target",
			classes = { 1 },
		},
	},
	{
		[772] = {					-- Rend
			auras = { 388539 },
			unit = "target",
			classes = { 1 },
		},
	},

	-- Fury
	{
		[190411] = {				-- Whirlwind
			auras = { 85739 },
			classes = { 1 },
		},
	},
	{
		[1719] = {					-- Recklessness
			auras = { 1719 },
			classes = { 1 },
		},
	},
	{
		[107574] = {				-- Avatar
			auras = { 107574 },
			classes = { 1 },
		},
	},
	{
		[5308] = {					-- Execute (Sudden Death)
			auras = { 52437 },
			classes = { 1 },
		},
	},

	-- Protection
	{
		[190456] = {				-- Ignore Pain
			auras = { 190456 },
			classes = { 1 },
		},
	},
	{
		[2565] = {					-- Shield Block
			auras = { 132404 },
			classes = { 1 },
		},
	},
	{
		[386071] = {				-- Disrupting Shout
			auras = { 386071 },
			unit = "target",
			classes = { 1 },
		},
	},
	{
		[1160] = {					-- Demoralizing Shout
			auras = { 1160 },
			unit = "target",
			classes = { 1 },
		},
	},
	{
		[12323] = {					-- Piercing Howl
			auras = { 12323 },
			unit = "target",
			classes = { 1 },
		},
	},
	{
		[871] = {					-- Shield Wall
			auras = { 871 },
			classes = { 1 },
		},
	},


	-- Paladin
	{
		[433568] = {				-- Rite of Sanctification
			auras = { 433550 },
			classes = { 2 },
		},
	},
	{
		[642] = {					-- Divine Shield
			auras = { 642 },
			classes = { 2 },
		},
	},
	{
		[190784] = {				-- Divine Steed
			auras = { 254474 },
			classes = { 2 },
		},
	},
	{
		[1044] = {					-- Blessing of Freedom
			auras = { 1044 },
			classes = { 2 },
		},
	},
	{
		[1022] = {					-- Blessing of Protection
			auras = { 1022 },
			classes = { 2 },
		},
	},
	{
		[6940] = {					-- Blessing of Sacrifice
			auras = { 6940 },
			classes = { 2 },
		},
	},
	{
		[62124] = {					-- Hand of Reckoning
			auras = { 62124 },
			unit = "target",
			classes = { 2 },
		},
	},
	{
		[853] = {					-- Hammer of Justice
			auras = { 853 },
			unit = "target",
			classes = { 2 },
		},
	},
	{
		[115750] = {				-- Blinding Light
			auras = { 105421 },
			unit = "target",
			classes = { 2 },
		},
	},
	{
		[375576] = {				-- Divine Hammer (Divine Toll)
			auras = { 198034 },
			classes = { 2 },
		},
	},
	{
		[403876] = {				-- Divine Protection
			auras = { 403876 },
			classes = { 2 },
		},
	},

	-- Holy
	{
		[275773] = {				-- Judgment
			auras = { 414022 },
			unit = "target",
			classes = { 2 },
		},
	},
	{
		[31821] = {					-- Aura Mastery
			auras = { 31821 },
			classes = { 2 },
		},
	},
	{
		[498] = {					-- Divine Protection
			auras = { 498 },
			classes = { 2 },
		},
	},

	-- Retribution
	{
		[24275] = {					-- Hammer of Wrath (Judgment)
			auras = { 197277 },
			unit = "target",
			classes = { 2 },
		},
	},
	{
		[20271] = {					-- Judgment
			auras = { 197277 },
			unit = "target",
			classes = { 2 },
		},
	},
	{
		[255937] = {				-- Truth's Wake (Wake of Ashes)
			auras = { 403695 },
			unit = "target",
			classes = { 2 },
		},
	},
	{
		[427453] = {				-- Hammer of Light (Wake of Ashes - Templar)
			auras = { 427441 }, --requires ACTIONBAR_UPDATE_USABLE, look into better solution later
			classes = { 2 },
		},
	},
	{
		[31884] = {					-- Avenging Wrath
			auras = { 31884 },
			classes = { 2 },
		},
	},
	{
		[343527] = {				-- Execution Sentence
			auras = { 1260251 },
			unit = "target",
			classes = { 2 },
		},
	},
	{
		[184575] = {				-- Execution Sentence
			auras = { 383346 },
			unit = "target",
			classes = { 2 },
		},
	},


	-- Protection
	{
		[389539] = {				-- Avenging Wrath (Sentinel)
			auras = { 389539 },
			classes = { 2 },
		},
	},
	{
		[432472] = {				-- Sacred Weapon / Holy Bulwark
			auras = { 432496, 432502 },
			classes = { 2 },
		},
	},
	{
		[432459] = {				-- Sacred Weapon / Holy Bulwark
			auras = { 432496, 432502 },
			classes = { 2 },
		},
	},
	{
		[31935] = {					-- Avenger's Shield
			auras = { 31935 },
			unit = "target",
			classes = { 2 },
		},
	},
	{
		[31850] = {					-- Ardent Defender
			auras = { 31850 },
			classes = { 2 },
		},
	},
	{
		[26573] = {					-- Concecration
			auras = { 204242 },
			unit = "target",
			classes = { 2 },
		},
	},
	{
		[53600] = {					-- Shield of the Righteous
			auras = { 132403 },
			classes = { 2 },
		},
	},
	{
		[204019] = {				-- Blessed Hammer
			auras = { 204301 },
			unit = "target",
			classes = { 2 },
		},
	},
	{
		[86659] = {					-- Guardian of Ancient Kings
			auras = { 212641 },
			classes = { 2 },
		},
	},
	{
		[204018] = {				-- Blessing of Spellwarding
			auras = { 204018 },
			classes = { 2 },
		},
	},
	{
		[275779] = {				-- Judgment
			auras = { 197277 },
			unit = "target",
			classes = { 2 },
		},
	},
	{
		[1241413] = {				-- Hammer of Wrath (Judgment)
			auras = { 197277 },
			unit = "target",
			classes = { 2 },
		},
	},


	-- Warlock
	{
		[104773] = {				-- Unending Resolve
			auras = { 104773 },
			classes = { 9 },
		},
	},
	{
		[108416] = {				-- Dark Pact
			auras = { 108416 },
			classes = { 9 },
		},
	},
	{
		[111771] = {				-- Demonic Gateway
			auras = { 113942 },
			classes = { 9 },
		},
	},
	{
		[385899] = {				-- Soulburn
			auras = { 387626 },
			classes = { 9 },
		},
	},
	{
		[334275] = {				-- Curse of Exhaustion
			auras = { 334275 },
			unit = "target",
			classes = { 9 },
		},
	},
	{
		[702] = {					-- Curse of Weakness
			auras = { 702 },
			unit = "target",
			classes = { 9 },
		},
	},
	{
		[1714] = {					-- Curse of Weakness
			auras = { 1714 },
			unit = "target",
			classes = { 9 },
		},
	},
	{
		[48018] = {					-- Demonic Circle
			auras = { 48018 },
			classes = { 9 },
		},
	},
	{
		[20707] = {					-- Soulstone
			auras = { 20707 },
			classes = { 9 },
		},
	},
	{
		[6789] = {					-- Mortal Coil
			auras = { 6789 },
			unit = "target",
			classes = { 9 },
		},
	},
	{
		[5782] = {					-- Fear
			auras = { 118699 },
			unit = "target",
			classes = { 9 },
		},
	},
	{
		[445468] = {				-- Wither
			auras = { 445474 },
			unit = "target",
			classes = { 9 },
		},
	},
	{
		[5484] = {					-- Howl of Terror
			auras = { 5484 },
			unit = "target",
			classes = { 9 },
		},
	},
	{
		[442804] = {				-- Curse of the Satyr
			auras = { 442804 },
			unit = "target",
			classes = { 9 },
		},
	},

	-- Affliction
	{
		[48181] = {					-- Haunt
			auras = { 48181 },
			unit = "target",
			classes = { 9 },
		},
	},
	--[172] = {					-- Corruption
	--	auras = { 146739 }, -- infinite duration once applied, may need to add in talent modifier
	--	unit = "target",
	--	classes = { 9 },
	--},
	{
		[980] = {					-- Haunt
			auras = { 980 },
			unit = "target",
			classes = { 9 },
		},
	},
	{
		[205180] = {				-- Summon Darkglare
			auras = { 205180 },
			classes = { 9 },
		},
	},
	{
		[1259790] = {				-- Unstable Affliction
			auras = { 1259790 },
			unit = "target",
			classes = { 9 },
		},
	},
	{
		[27243] = {					-- Seed of Corruption
			auras = { 27243 },
			unit = "target",
			classes = { 9 },
		},
	},
	{
		[30283] = {					-- Shadowfury
			auras = { 30283 },
			unit = "target",
			classes = { 9 },
		},
	},
	{
		[710] = {					-- Banish
			auras = { 710 },
			unit = "target",
			classes = { 9 },
		},
	},
	{
		[5697] = {					-- Unending Breath
			auras = { 5697 },
			classes = { 9 },
		},
	},

	-- Demonology
	{
		[264178] = {				-- Demonbolt
			auras = { 264173 },
			classes = { 9 },
		},
	},
	{
		[119914] = {				-- Axe Toss
			auras = { 89766 },
			unit = "target",
			classes = { 9 },
		},
	},
	{
		[1276672] = {				-- Summon Doomguard
			auras = { 1276672 },
			classes = { 9 },
		},
	},
	{
		[1276467] = {				-- Grimoire: Fel Ravager
			auras = { 1288950 },
			classes = { 9 },
		},
	},
	{
		[388215] = {				-- Devour Magic (Grimoire: Fel Ravager)
			auras = { 1276610 },
			classes = { 9 },
		},
	},

	-- Destruction
	{
		[17962] = {					-- Backdraft (Conflagrate)
			auras = { 117828 },
			classes = { 9 },
		},
	},
	{
		[17877] = {					-- Shadowburn
			auras = { 1311913 },
			unit = "target",
			classes = { 9 },
		},
	},
	{
		[1122] = {					-- Rain of Chaos
			auras = { 266087 },
			classes = { 9 },
		},
	},


	-- Mage
	{
		[130] = {					-- Slow Fall
			auras = { 130 },
			classes = { 8 },
		},
	},
	{
		[342245] = {				-- Alter Time
			auras = { 342246 },
			classes = { 8 },
		},
	},
	{
		[342247] = {				-- Alter Time (On Use)
			auras = { 342246 },
			classes = { 8 },
		},
	},
	{
		[55342] = {					-- Mirror Image
			auras = { 55342 },
			classes = { 8 },
		},
	},
	{
		[45438] = {					-- Ice Block
			auras = { 45438 },
			classes = { 8 },
		},
	},
	{
		[110959] = {				-- Greater Invisibility
			auras = { 110960 },
			classes = { 8 },
		},
	},
	{
		[122] = {					-- Frost Nova
			auras = { 122 },
			unit = "target",
			classes = { 8 },
		},
	},
	{
		[118] = {					-- Polymorph
			auras = { 219393 },
			unit = "target",
			classes = { 8 },
		},
	},
	{
		[414658] = {				-- Ice Cold (Ice Block Talent)
			auras = { 414658 },
			classes = { 8 },
		},
	},
	{
		[31661] = {					-- Dragon's Breath
			auras = { 31661 },
			unit = "target",
			classes = { 8 },
		},
	},

	-- Arcane
	{
		[5143] = {					-- Arcane Missiles
			auras = { 263725 },
			classes = { 8 },
		},
	},
	{
		[321507] = {				-- Touch of the Magi
			auras = { 210824 },
			unit = "target",
			classes = { 8 },
		},
	},
	{
		[235450] = {				-- Prismatic Barrier
			auras = { 235450 },
			classes = { 8 },
		},
	},
	{
		[365350] = {				-- Arcane Surge
			auras = { 365362 },
			classes = { 8 },
		},
	},

	-- Fire
	{
		[235313] = {				-- Blazing Barrier
			auras = { 235313 },
			classes = { 8 },
		},
	},
	{
		[190319] = {				-- Combustion
			auras = { 190319 },
			classes = { 8 },
		},
	},

	-- Frost
	{
		[11426] = {					-- Ice Barrier
			auras = { 11426 },
			classes = { 8 },
		},
	},


	-- Shaman
	{
		[108271] = {				-- Astral Shift
			auras = { 108271 },
			classes = { 7 },
		},
	},
	{
		[58875] = {					-- Spirit Walk
			auras = { 58875 },
			classes = { 7 },
		},
	},
	{
		[51485] = {					-- Earthgrab Totem
			auras = { 64695 },
			classes = { 7 },
		},
	},
	{
		[192106] = {				-- Lightning Shield
			auras = { 192106 },
			classes = { 7 },
		},
	},
	{
		[462854] = {				-- Skyfury
			auras = { 462854 },
			classes = { 7 },
		},
	},
	{
		[974] = {					-- Earth Shield
			auras = { 383648 },
			classes = { 7 },
		},
	},
	{
		[470411] = {				-- Flame Shock
			auras = { 188389 },
			unit = "target",
			classes = { 7 },
		},
	},
	{
		[470057] = {				-- Voltaic Blaze (Flame Shock)
			auras = { 188389 },
			unit = "target",
			classes = { 7 },
		},
	},
	{
		[79206] = {					-- Spiritwalker's Grace
			auras = { 79206 },
			classes = { 7 },
		},
	},
	{
		[51514] = {					-- Hex
			auras = { 51514 },
			unit = "target",
			classes = { 7 },
		},
	},

	-- Enhancement
	{
		[187874] = {				-- Crash Lightning
			auras = { 1252415 },
			classes = { 7 },
		},
	},
	{
		[114051] = {				-- Ascendance
			auras = { 114051 },
			classes = { 7 },
		},
	},

	-- Elemental
	{
		[51505] = {					-- Lava Burst
			auras = { 77762 },
			classes = { 7 },
		},
	},
	{
		[191634] = {				-- Stormkeeper
			auras = { 191634 },
			classes = { 7 },
		},
	},
	{
		[117014] = {				-- Elemental Blast
			auras = { 173184, 173183, 118522 },
			classes = { 7 },
		},
	},
	{
		[114050] = {				-- Ascendance
			auras = { 114050 },
			classes = { 7 },
		},
	},

	-- Restoration
	{
		[73920] = {					-- Healing Rain
			auras = { 1307888 },
			classes = { 7 },
		},
	},
	{
		[444995] = {				-- Surging Totem (Healing Rain)
			auras = { 1307888 },
			classes = { 7 },
		},
	},
	{
		[52127] = {					-- Water Shield
			auras = { 52127 },
			classes = { 7 },
		},
	},
	{
		[114052] = {				-- Ascendance
			auras = { 114052 },
			classes = { 7 },
		},
	},
	{
		[61295] = {					-- Riptide
			auras = { 61295 },
			classes = { 7 },
		},
	},


	-- Rogue
	{
		[5277] = {					-- Evasion
			auras = { 5277 },
			classes = { 4 },
		},
	},
	{
		[1966] = {					-- Feint
			auras = { 1966 },
			classes = { 4 },
		},
	},
	{
		[2094] = {					-- Blind
			auras = { 2094, 427773 },
			unit = "target",
			classes = { 4 },
		},
	},
	{
		[408] = {					-- Kidney Shot
			auras = { 408 },
			unit = "target",
			classes = { 4 },
		},
	},
	{
		[1833] = {					-- Cheap Shot
			auras = { 1833 },
			unit = "target",
			classes = { 4 },
		},
	},
	{
		[2983] = {					-- Sprint
			auras = { 2983 },
			classes = { 4 },
		},
	},
	{
		[185311] = {				-- Crimson Vial
			auras = { 185311 },
			classes = { 4 },
		},
	},
	{
		[31224] = {					-- Cloak of Shadows
			auras = { 31224 },
			classes = { 4 },
		},
	},
	{
		[315496] = {				-- Slice and Dice
			auras = { 315496 },
			classes = { 4 },
		},
	},
	{
		[1856] = {					-- Vanish
			auras = { 11327 },
			classes = { 4 },
		},
	},
	{
		[114018] = {				-- Shroud of Concealment
			auras = { 114018 },
			classes = { 4 },
		},
	},
	{
		[6770] = {					-- Sap
			auras = { 6770 },
			unit = "target",
			classes = { 4 },
		},
	},
	{
		[115191] = {				-- Subterfuge (Stealth)
			auras = { 115192 },
			classes = { 4 },
		},
	},

	-- Outlaw
	{
		[1214909] = {				-- Roll the Bones
			auras = { 1214933, 1214934, 1214935, 1214937 }, -- 1, 2, 3, jackpot
			classes = { 4 },
		},
	},
	{
		[271877] = {				-- Blade Rush
			auras = { 271896, },
			classes = { 4 },
		},
	},
	{
		[13877] = {					-- Blade Flurry
			auras = { 13877 },
			classes = { 4 },
		},
	},
	{
		[13750] = {					-- Adrenaline Rush
			auras = { 13750 },
			classes = { 4 },
		},
	},
	{
		[381989] = {				-- Keep It Rolling
			auras = { 1214937 }, -- jackpot
			classes = { 4 },
		},
	},

	-- Assassination
	{
		[703] = {					-- Garrote
			auras = { 703 },
			unit = "target",
			classes = { 4 },
		},
	},
	{
		[1943] = {					-- Rupture
			auras = { 1943 },
			unit = "target",
			classes = { 4 },
		},
	},
	{
		[385627] = {				-- Kingsbane
			auras = { 385627 },
			unit = "target",
			classes = { 4 },
		},
	},
	{
		[36554] = {					-- Shadowstep
			auras = { 36554 },
			classes = { 4 },
		},
	},
	{
		[32645] = {					-- Envenom
			auras = { 32645 },
			classes = { 4 },
		},
	},
	{
		[360194] = {				-- Deathmark
			auras = { 360194 },
			unit = "target",
			classes = { 4 },
		},
	},

	-- Subtlety
	{
		[185313] = {				-- Shadow Dance
			auras = { 185422 },
			classes = { 4 },
		},
	},
	{
		[426591] = {				-- Goremaw's Bite
			auras = { 426593	 },
			unit = "target",
			classes = { 4 },
		},
	},
	{
		[121471] = {				-- Shadow Blades
			auras = { 121471 },
			classes = { 4 },
		},
	},


	-- Monk
	{
		[116841] = {				-- Tiger's Lust
			auras = { 116841 },
			classes = { 10 },
		},
	},
	{
		[109132] = {				-- Lighter Than Air (Roll)
			auras = { 449609 },
			classes = { 10 },
		},
	},
	{
		[115203] = {				-- Fortifying Brew
			auras = { 120954 },
			classes = { 10 },
		},
	},
	{
		[116844] = {				-- Ring of Peace
			duration = 5,
			classes = { 10 },
		},
	},
	{
		[115078] = {				-- Paralysis
			auras = { 115078 },
			unit = "target",
			classes = { 10 },
		},
	},
	{
		[119381] = {				-- Leg Sweep
			auras = { 119381 },
			unit = "target",
			classes = { 10 },
		},
	},
	{
		[101643] = {				-- Transcendance
			auras = { 101643 },
			classes = { 10 },
		},
	},
	{
		[115546] = {				-- Provoke
			auras = { 116189 },
			unit = "target",
			classes = { 10 },
		},
	},
	{
		[116680] = {				-- Thunder Focus Tea
			auras = { 116680 },
			classes = { 10 },
		},
	},

	-- Brewmaster
	{
		[132578] = {				-- Invoke Niuzao, the Black Ox
			auras = { 132578 },
			classes = { 10 },
		},
	},
	{
		[115181] = {				-- Breath of Fire
			auras = { 123725 },
			unit = "target",
			classes = { 10 },
		},
	},
	{
		[121253] = {				-- Keg Smash
			auras = { 121253 },
			unit = "target",
			classes = { 10 },
		},
	},
	{
		[1241059] = {				-- Celestial Infusion
			auras = { 1241059 },
			classes = { 10 },
		},
	},
	{
		[205523] = {				-- Elusive Brawler (Blackout Kick)
			auras = { 195630 },
			classes = { 10 },
		},
	},

	-- Mistweaver
	{
		[115151] = {				-- Renewing Mists
			auras = { 119611 },
			classes = { 10 },
		},
	},
	{
		[116849] = {				-- Life Cocoon
			auras = { 116849 },
			classes = { 10 },
		},
	},
	{
		[124682] = {				-- Enveloping Mist
			auras = { 124682 },
			classes = { 10 },
		},
	},
	{
		[325197] = {				-- Invoke Chi-Ji, the Red Crane
			auras = { 325197 },
			classes = { 10 },
		},
	},
	{
		[115294] = {				-- Mana Tea
			auras = { 115867 },
			classes = { 10 },
		},
	},

	-- Windwalker
	{
		[122470] = {				-- Touch of Karma
			auras = { 122470 },
			unit = "target",
			classes = { 10 },
		},
	},
	{
		[1249625] = {				-- Zenith
			auras = { 1249625 },
			classes = { 10 },
		},
	},
	{
		[1272696] = {				-- Zenith Stomp
			auras = { 1249625 },
			classes = { 10 },
		},
	},



};

AuraDataAddon.spellData = spellData;

local itemData = {
	[250215] = {1250533},		-- Freightrunner's Flask (trinket test)
};

AuraDataAddon.itemData = itemData;