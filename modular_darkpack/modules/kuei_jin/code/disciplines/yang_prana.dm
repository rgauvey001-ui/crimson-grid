/datum/discipline/kuei_jin/yang_prana
	name = "Yang Prana"
	desc = {"Shape the hot breath of stolen life.
● Yang Surge: a burst of vitality
●● Dragon Breath Healing: rapid Chi healing
●●● Semblance of the Scarlet Phoenix: a solar-charged strike"}
	id = DISCIPLINE_YANG_PRANA
	icon_state = "celerity"
	power_type = /datum/discipline_power/kuei_jin/yang_prana
	selectable = TRUE

/datum/discipline_power/kuei_jin/yang_prana
	chi_aspect = CHI_ASPECT_YANG
	activate_sound = 'modular_darkpack/modules/vampire_the_masquerade/sounds/bloodhealing.ogg'

/datum/discipline_power/kuei_jin/yang_prana/yang_surge
	name = "Yang Surge"
	desc = "Flood your limbs with Yang and recover a burst of stamina and minor wounds."
	level = 1
	vitae_cost = 1
	cooldown_length = 10 SECONDS
	check_flags = DISC_CHECK_CONSCIOUS

/datum/discipline_power/kuei_jin/yang_prana/yang_surge/activate()
	. = ..()
	owner.heal_ordered_damage(15, list(BRUTE, BURN, STAMINA))
	owner.adjust_stamina_loss(-25)
	to_chat(owner, span_nicegreen("Yang races through your dead muscles."))

/datum/discipline_power/kuei_jin/yang_prana/dragon_healing
	name = "Dragon Breath Healing"
	desc = "Spend Yang to close wounds quickly, even in the middle of a fight."
	level = 2
	vitae_cost = 2
	cooldown_length = 12 SECONDS
	check_flags = DISC_CHECK_TORPORED

/datum/discipline_power/kuei_jin/yang_prana/dragon_healing/activate()
	. = ..()
	owner.heal_ordered_damage(40, list(BRUTE, BURN))
	to_chat(owner, span_nicegreen("Stolen life knits your injuries shut."))

/datum/discipline_power/kuei_jin/yang_prana/scarlet_phoenix
	name = "Semblance of the Scarlet Phoenix"
	desc = "Charge a strike with solar Yang. The next moments of violence burn hotter."
	level = 3
	vitae_cost = 2
	toggled = TRUE
	duration_length = 15 SECONDS
	hostile = TRUE
	violates_masquerade = TRUE
	check_flags = DISC_CHECK_CAPABLE

/datum/discipline_power/kuei_jin/yang_prana/scarlet_phoenix/activate()
	. = ..()
	owner.apply_status_effect(/datum/status_effect/potence, 3)
	ADD_TRAIT(owner, TRAIT_MASQUERADE_VIOLATING_EYES, YANG_PRANA_TRAIT)
	owner.set_light(3, 2, "#ffcc66")
	owner.visible_message(span_danger("[owner]'s eyes flare like noon sun!"), span_warning("Yang fire crowns your hands and gaze."))

/datum/discipline_power/kuei_jin/yang_prana/scarlet_phoenix/deactivate()
	. = ..()
	owner.remove_status_effect(/datum/status_effect/potence)
	REMOVE_TRAIT(owner, TRAIT_MASQUERADE_VIOLATING_EYES, YANG_PRANA_TRAIT)
	owner.set_light(0)
