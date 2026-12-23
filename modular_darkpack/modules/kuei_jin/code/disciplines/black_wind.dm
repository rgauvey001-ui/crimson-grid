/datum/discipline/kuei_jin/black_wind
	name = "Black Wind"
	desc = {"Let the P'o ride the storm of violence.
● Black Wind: speed and a killer's edge
●● Rising Gale: faster, harder, hungrier
●●● Devil Typhoon: the P'o takes the wheel"}
	id = DISCIPLINE_BLACK_WIND
	icon_state = "celerity"
	power_type = /datum/discipline_power/kuei_jin/black_wind
	selectable = TRUE

/datum/discipline_power/kuei_jin/black_wind
	chi_aspect = CHI_ASPECT_YANG
	activate_sound = 'modular_darkpack/modules/powers/sounds/celerity_activate.ogg'
	deactivate_sound = 'modular_darkpack/modules/powers/sounds/celerity_deactivate.ogg'
	violates_masquerade = TRUE

/datum/discipline_power/kuei_jin/black_wind/black_wind
	name = "Black Wind"
	desc = "Spend Demon Chi to move like a knife in the fog and hit with the P'o's joy."
	level = 1
	vitae_cost = 1
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CAPABLE
	hostile = TRUE

/datum/discipline_power/kuei_jin/black_wind/black_wind/activate()
	. = ..()
	owner.apply_status_effect(/datum/status_effect/celerity/one)
	owner.apply_status_effect(/datum/status_effect/potence, 1)
	to_chat(owner, span_warning("The Black Wind fills your dead lungs. Every motion wants a throat."))

/datum/discipline_power/kuei_jin/black_wind/black_wind/deactivate()
	. = ..()
	owner.remove_status_effect(/datum/status_effect/celerity/one)
	owner.remove_status_effect(/datum/status_effect/potence)

/datum/discipline_power/kuei_jin/black_wind/rising_gale
	name = "Rising Gale"
	desc = "Ride the wind harder. Speed and striking power climb, and so does the P'o."
	level = 2
	vitae_cost = 1
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CAPABLE
	hostile = TRUE

/datum/discipline_power/kuei_jin/black_wind/rising_gale/activate()
	. = ..()
	owner.apply_status_effect(/datum/status_effect/celerity/two)
	owner.apply_status_effect(/datum/status_effect/potence, 2)
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(owner)
	kuei_jin?.adjust_po(1)
	owner.visible_message(span_danger("[owner] blurs, coat snapping like a storm flag!"), span_warning("The gale takes you. The P'o laughs."))

/datum/discipline_power/kuei_jin/black_wind/rising_gale/deactivate()
	. = ..()
	owner.remove_status_effect(/datum/status_effect/celerity/two)
	owner.remove_status_effect(/datum/status_effect/potence)

/datum/discipline_power/kuei_jin/black_wind/devil_typhoon
	name = "Devil Typhoon"
	desc = "Give the P'o the wheel. Terrible speed, terrible strength, and a soul that wants blood."
	level = 3
	vitae_cost = 2
	toggled = TRUE
	duration_length = 15 SECONDS
	check_flags = DISC_CHECK_CAPABLE
	hostile = TRUE

/datum/discipline_power/kuei_jin/black_wind/devil_typhoon/activate()
	. = ..()
	owner.apply_status_effect(/datum/status_effect/celerity/three)
	owner.apply_status_effect(/datum/status_effect/potence, 3)
	ADD_TRAIT(owner, TRAIT_MASQUERADE_VIOLATING_EYES, BLACK_WIND_TRAIT)
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(owner)
	kuei_jin?.adjust_po(1)
	owner.visible_message(span_userdanger("[owner] becomes a black wind with teeth!"), span_userdanger("The P'o howls through your bones. Hold the Hun, or drown."))

/datum/discipline_power/kuei_jin/black_wind/devil_typhoon/deactivate()
	. = ..()
	owner.remove_status_effect(/datum/status_effect/celerity/three)
	owner.remove_status_effect(/datum/status_effect/potence)
	REMOVE_TRAIT(owner, TRAIT_MASQUERADE_VIOLATING_EYES, BLACK_WIND_TRAIT)
