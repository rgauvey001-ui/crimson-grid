/datum/discipline/kuei_jin/chi_mend
	name = "Chi Mend"
	desc = {"Spend Chi to knit dead flesh.
● Chi Mend: Stamina + Survival"}
	id = DISCIPLINE_CHI_MEND
	icon_state = "bloodheal"
	power_type = /datum/discipline_power/kuei_jin/chi_mend
	selectable = FALSE
	max_selectable_level = 1

/datum/discipline_power/kuei_jin/chi_mend
	name = "Chi Mend"
	desc = "Force Yin and Yang through broken flesh and close your wounds."
	level = 1
	check_flags = DISC_CHECK_TORPORED
	vitae_cost = 1
	chi_aspect = CHI_ASPECT_MIXED
	cooldown_length = 1 TURNS
	activate_sound = 'modular_darkpack/modules/vampire_the_masquerade/sounds/bloodhealing.ogg'

/datum/discipline_power/kuei_jin/chi_mend/activate()
	. = ..()
	owner.heal_ordered_damage(30, list(BRUTE, BURN))
	to_chat(owner, span_nicegreen("Stolen Chi stitches your dead flesh together."))
