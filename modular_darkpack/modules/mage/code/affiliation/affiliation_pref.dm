/datum/preference/choiced/subsplat/mage_affiliation
	savefile_key = "mage_affiliation"
	main_feature_name = "Affiliation"
	relevant_inherent_trait = TRAIT_MAGE

/datum/preference/choiced/subsplat/mage_affiliation/init_possible_values()
	return assoc_to_keys(GLOB.mage_affiliation_list)

/datum/preference/choiced/subsplat/mage_affiliation/create_default_value()
	return "Orphans"

/datum/preference/choiced/subsplat/mage_affiliation/icon_for(value)
	return uni_icon('icons/effects/effects.dmi', "nothing")

/datum/preference/choiced/subsplat/mage_affiliation/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	var/joining_round = !isdummy(target)
	target.set_mage_affiliation(value, joining_round)

/datum/preference/choiced/subsplat/mage_affiliation/post_set_preference(mob/user, value)
	var/datum/subsplat/mage_affiliation/affiliation = get_mage_affiliation_datum(value)
	affiliation?.show_lore(user)

/mob/living/carbon/human/proc/set_mage_affiliation(setting_affiliation, joining_round)
	var/datum/splat/mage/mage = get_mage_splat(src)
	if(!mage)
		return

	var/datum/subsplat/mage_affiliation/previous_affiliation = mage.affiliation
	var/datum/subsplat/mage_affiliation/new_affiliation = get_mage_affiliation_datum(setting_affiliation)

	previous_affiliation?.on_lose(src)
	mage.affiliation = new_affiliation
	if(!new_affiliation)
		return

	new_affiliation.on_gain(src, mage, joining_round)

/datum/preference/numeric/mage_arete
	savefile_key = "mage_arete"
	savefile_identifier = PREFERENCE_CHARACTER
	// Numeric prefs cannot live in FEATURES: that category is rendered as icon buttons
	// and indexes catalog.icons[value]. A fresh Mage defaults to Arete 3, which crashed
	// PreferencesMenu with "Cannot read properties of undefined (reading '3')".
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	priority = PREFERENCE_PRIORITY_WORLD_OF_DARKNESS
	relevant_inherent_trait = TRAIT_MAGE
	must_have_relevant_trait = TRUE
	minimum = MAGE_MIN_ARETE
	maximum = MAGE_MAX_ARETE
	step = 1

/datum/preference/numeric/mage_arete/create_default_value()
	return MAGE_DEFAULT_ARETE

/datum/preference/numeric/mage_arete/deserialize(input, datum/preferences/preferences)
	if(isnull(input) || input == "")
		return MAGE_DEFAULT_ARETE
	return ..()

/datum/preference/numeric/mage_arete/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	get_mage_splat(target)?.set_arete(value)
