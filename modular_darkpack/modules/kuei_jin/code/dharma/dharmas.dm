/datum/subsplat/dharma/devil_tiger
	name = "Howl of the Devil-Tiger"
	id = DHARMA_DEVIL_TIGER
	desc = "The Devil-Tigers believe they returned from Yomi to punish the wicked and scour sin from the Middle Kingdom. They cultivate pain, terror, and righteous cruelty as tools of Dharma, walking a razor's edge between justice and the P'o's hunger for suffering."
	roleplay_level = "Advanced"
	starting_yin = 4
	starting_yang = 7
	chi_affinity = CHI_ASPECT_YANG
	po_archetype = "Demon"
	icon = "daimonion"
	dharma_disciplines = list(
		/datum/discipline/kuei_jin/demon_shintai,
		/datum/discipline/kuei_jin/yang_prana,
		/datum/discipline/kuei_jin/ghost_flame_shintai,
	)

/datum/subsplat/dharma/song_of_the_shadow
	name = "Song of the Shadow"
	id = DHARMA_SONG_OF_SHADOW
	desc = "The Shadow-Singers accept that they are dead and study the cold wisdom of Yin. They walk among ghosts, graves, and forgotten places, seeking enlightenment through detachment, funerary duty, and the quiet of the Yomi World."
	roleplay_level = "Intermediate"
	starting_yin = 7
	starting_yang = 4
	chi_affinity = CHI_ASPECT_YIN
	po_archetype = "Fool"
	icon = "necromancy"
	dharma_disciplines = list(
		/datum/discipline/kuei_jin/yin_prana,
		/datum/discipline/kuei_jin/equilibrium,
		/datum/discipline/kuei_jin/bone_shintai,
	)

/datum/subsplat/dharma/thousand_whispers
	name = "Thousand Whispers"
	id = DHARMA_THOUSAND_WHISPERS
	desc = "The Thousand Whispers seek the lost secrets of the Wan Xian by living many lives and wearing many faces. They treat identity as a mask, gathering experience, secrets, and mortal connections while keeping Hun and P'o in careful balance."
	roleplay_level = "Intermediate"
	starting_yin = 5
	starting_yang = 5
	chi_affinity = CHI_ASPECT_MIXED
	po_archetype = "Monkey"
	icon = "obfuscate"
	dharma_disciplines = list(
		/datum/discipline/kuei_jin/equilibrium,
		/datum/discipline/kuei_jin/yin_prana,
		/datum/discipline/kuei_jin/flesh_shintai,
	)

/datum/subsplat/dharma/thrashing_dragon
	name = "Thrashing Dragon"
	id = DHARMA_THRASHING_DRAGON
	desc = "The Thrashing Dragons chase the surge of Yang through struggle, sensation, and worldly power. They throw themselves into conflict and ambition, believing that only by riding the storm of life can a Kuei-Jin remember what it means to exist."
	roleplay_level = "Beginner Friendly"
	starting_yin = 4
	starting_yang = 7
	chi_affinity = CHI_ASPECT_YANG
	po_archetype = "Rebel"
	icon = "celerity"
	dharma_disciplines = list(
		/datum/discipline/kuei_jin/yang_prana,
		/datum/discipline/kuei_jin/demon_shintai,
		/datum/discipline/kuei_jin/black_wind,
	)

/datum/subsplat/dharma/resplendent_crane
	name = "Resplendent Crane"
	id = DHARMA_RESPLENDENT_CRANE
	desc = "The Resplendent Cranes pursue enlightenment through ritual, duty, and perfect balance. They keep ledgers of obligation, mediate between courts, and treat every breath of Chi as a sacred weight that must be measured and repaid."
	roleplay_level = "Intermediate"
	starting_yin = 6
	starting_yang = 6
	chi_affinity = CHI_ASPECT_MIXED
	po_archetype = "Legalist"
	icon = "auspex"
	dharma_disciplines = list(
		/datum/discipline/kuei_jin/equilibrium,
		/datum/discipline/kuei_jin/yang_prana,
		/datum/discipline/kuei_jin/jade_shintai,
	)
