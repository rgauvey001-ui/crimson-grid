/datum/discipline/kuei_jin/equilibrium
	name = "Chi'iu Muh"
	desc = {"The Equilibrium art of sensing and balancing Chi.
● Chi Sense: read supernatural auras
●● Adjust Balance: equalize Yin and Yang
●●● Hun's Lesson: calm the P'o and end frenzy"}
	id = DISCIPLINE_EQUILIBRIUM
	icon_state = "auspex"
	power_type = /datum/discipline_power/kuei_jin/equilibrium
	selectable = TRUE

/datum/discipline_power/kuei_jin/equilibrium
	chi_aspect = CHI_ASPECT_MIXED
	activate_sound = 'modular_darkpack/modules/powers/sounds/auspex/auspex.ogg'
	deactivate_sound = 'modular_darkpack/modules/powers/sounds/auspex/auspex_deactivate.ogg'

/datum/discipline_power/kuei_jin/equilibrium/chi_sense
	name = "Chi Sense"
	desc = "Open your senses to Chi, undeath, and other supernatural stains nearby."
	level = 1
	vitae_cost = 1
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CONSCIOUS | DISC_CHECK_SEE

/datum/discipline_power/kuei_jin/equilibrium/chi_sense/activate()
	. = ..()
	ADD_TRAIT(owner, TRAIT_THERMAL_VISION, type)
	report_auras()

/datum/discipline_power/kuei_jin/equilibrium/chi_sense/deactivate()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_THERMAL_VISION, type)

/datum/discipline_power/kuei_jin/equilibrium/chi_sense/proc/report_auras()
	var/found = FALSE
	for(var/mob/living/nearby in view(7, owner))
		if(nearby == owner)
			continue
		var/aura_text
		if(get_kuei_jin_splat(nearby))
			var/datum/splat/kuei_jin/other = get_kuei_jin_splat(nearby)
			aura_text = "Wan Kuei, Yin [other.yin_chi], Yang [other.yang_chi]"
		else if(get_kindred_splat(nearby))
			aura_text = "Kindred vitae"
		else if(get_garou_splat(nearby) || get_corax_splat(nearby))
			aura_text = "shifting spirit"
		else if(issupernatural(nearby))
			aura_text = "a supernatural stain"
		else if(nearby.stat != DEAD)
			aura_text = "living Chi"
		if(!aura_text)
			continue
		found = TRUE
		to_chat(owner, span_notice("[nearby] carries [aura_text]."))
	if(!found)
		to_chat(owner, span_notice("You sense no notable Chi nearby."))

/datum/discipline_power/kuei_jin/equilibrium/adjust_balance
	name = "Adjust Balance"
	desc = "Shift Yin and Yang until the two breaths sit even."
	level = 2
	vitae_cost = 1
	cooldown_length = 15 SECONDS
	check_flags = DISC_CHECK_CONSCIOUS

/datum/discipline_power/kuei_jin/equilibrium/adjust_balance/activate()
	. = ..()
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(owner)
	kuei_jin?.balance_chi()
	to_chat(owner, span_nicegreen("You force Yin and Yang back toward the Middle."))

/datum/discipline_power/kuei_jin/equilibrium/huns_lesson
	name = "Hun's Lesson"
	desc = "Spend balanced Chi to strengthen the Hun and end a P'o frenzy."
	level = 3
	vitae_cost = 2
	cooldown_length = 20 SECONDS
	check_flags = DISC_CHECK_CONSCIOUS
	frenzy_usable = TRUE

/datum/discipline_power/kuei_jin/equilibrium/huns_lesson/activate()
	. = ..()
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(owner)
	kuei_jin?.calm_po(3)
	to_chat(owner, span_nicegreen("Your Hun speaks with the authority of Dharma. The P'o kneels."))
