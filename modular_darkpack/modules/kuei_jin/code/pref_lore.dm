/datum/splat/kuei_jin/prepare_human_for_preview(mob/living/carbon/human/human)
	human.set_haircolor("#1a1a1a", update = FALSE)
	human.set_hairstyle("Long Bedhead", update = TRUE)
	human.set_eye_color("#66ccaa")
	human.undershirt = "Shirt (Black)"
	human.update_body()

/datum/splat/kuei_jin/get_splat_description()
	return "The Wan Kuei, called Kuei-Jin by western Kindred, are Hungry Dead who escaped Yomi and seized a living body. They feed on Chi, walk a Dharma, and wage a constant war between the Hun and the P'o.\n\nIn San Fangcisco they move through Chinatown, the Triads, and the hidden courts of the New Promise Mandarinate, keeping their own laws while the Camarilla pretends the night still belongs to Kindred."

/datum/splat/kuei_jin/get_splat_lore()
	return list(
		"Kuei-Jin are not Cainites. They died, suffered in Yomi, and returned through the Second Breath. Their unlife is a cycle of Dharma, Chi imbalance, and the demon soul that rides every Hungry Dead.",
	)

/datum/splat/kuei_jin/create_pref_unique_perks()
	var/list/to_add = list()
	to_add += list(
		list(
			SPECIES_PERK_TYPE = SPECIES_NEUTRAL_PERK,
			SPECIES_PERK_ICON = FA_ICON_DHARMACHAKRA,
			SPECIES_PERK_NAME = "Dharma and Chi",
			SPECIES_PERK_DESC = "Choose one of the five classic Dharmas. You manage separate Yin and Yang Chi pools, meditate to absorb ambient Chi, and restrain the P'o.",
		),
		list(
			SPECIES_PERK_TYPE = SPECIES_NEGATIVE_PERK,
			SPECIES_PERK_ICON = FA_ICON_SUN,
			SPECIES_PERK_NAME = "Hungry Dead",
			SPECIES_PERK_DESC = "Sunlight and fire threaten you, wounds do not close without Chi, and an unchecked P'o can throw you into Soul Frenzy.",
		),
	)
	return to_add
