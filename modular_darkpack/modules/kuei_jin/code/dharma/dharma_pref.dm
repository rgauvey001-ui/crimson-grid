/datum/preference/choiced/subsplat/dharma
	savefile_key = "kuei_jin_dharma"
	main_feature_name = "Dharma"
	relevant_inherent_trait = TRAIT_DHARMA

/datum/preference/choiced/subsplat/dharma/init_possible_values()
	return assoc_to_keys(GLOB.dharma_list)

/datum/preference/choiced/subsplat/dharma/create_default_value()
	return "Resplendent Crane"

/datum/preference/choiced/subsplat/dharma/icon_for(value)
	var/datum/subsplat/dharma/dharma = get_dharma_datum(value)
	return uni_icon('modular_darkpack/modules/powers/icons/actions.dmi', dharma?.icon || "auspex")

/datum/preference/choiced/subsplat/dharma/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	var/joining_round = !isdummy(target)
	target.set_dharma(value, joining_round)

/datum/preference/choiced/subsplat/dharma/post_set_preference(mob/user, value)
	var/datum/subsplat/dharma/dharma = get_dharma_datum(value)
	dharma?.show_lore(user)

/mob/living/carbon/human/proc/set_dharma(setting_dharma, joining_round)
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(src)
	if(!kuei_jin)
		return

	var/datum/subsplat/dharma/previous_dharma = kuei_jin.dharma
	var/datum/subsplat/dharma/new_dharma = get_dharma_datum(setting_dharma)

	previous_dharma?.on_lose(src)
	kuei_jin.dharma = new_dharma
	if(!new_dharma)
		return

	new_dharma.on_gain(src, kuei_jin, joining_round)

	var/datum/st_stat/morality_path/morality/stat_morality = storyteller_stats?[STAT_MORALITY]
	if(stat_morality)
		stat_morality.morality_path = new /datum/morality/dharma(src, new_dharma)
