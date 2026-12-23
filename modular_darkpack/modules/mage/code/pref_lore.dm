/datum/splat/mage/prepare_human_for_preview(mob/living/carbon/human/human)
	human.set_haircolor("#3b2a1a", update = FALSE)
	human.set_hairstyle("Long Hair", update = TRUE)
	human.set_eye_color("#7755cc")
	human.undershirt = "Shirt (Black)"
	human.update_body()

/datum/splat/mage/get_splat_description()
	return "Mages are Awakened humans who impose their will on reality. They study the nine Spheres, spend Quintessence, and risk Paradox when Sleepers witness vulgar magick.\n\nIn San Fierro they gather in Chantries, coffee shops, labs, and forgotten shrines, walking a quiet war between the Traditions, the Technocracy, and those who belong to neither."

/datum/splat/mage/get_splat_lore()
	return list(
		"A Mage Awakens when their Avatar stirs. From that night on, belief and focus let them bend Correspondence, Entropy, Forces, Life, Matter, Mind, Prime, Spirit, and Time. Arete limits how far a Sphere can be taken. Paradox answers every vulgar working the Consensus cannot swallow.",
	)

/datum/splat/mage/create_pref_unique_perks()
	var/list/to_add = list()
	to_add += list(
		list(
			SPECIES_PERK_TYPE = SPECIES_NEUTRAL_PERK,
			SPECIES_PERK_ICON = FA_ICON_MAGIC_WAND_SPARKLES,
			SPECIES_PERK_NAME = "Arete and Spheres",
			SPECIES_PERK_DESC = "Choose an affiliation, set Arete, and assign Sphere dots. Cast rotes with Quintessence, a focus, and a living Avatar.",
		),
		list(
			SPECIES_PERK_TYPE = SPECIES_NEGATIVE_PERK,
			SPECIES_PERK_ICON = FA_ICON_BOLT,
			SPECIES_PERK_NAME = "Paradox",
			SPECIES_PERK_DESC = "Vulgar magick witnessed by Sleepers or other players raises Paradox. Enough backlash can wound you or lock a Sphere for a time.",
		),
	)
	return to_add
