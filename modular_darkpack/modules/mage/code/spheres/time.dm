/datum/discipline/mage/time
	name = "Time"
	desc = {"The Sphere of moments, sequence, and haste.
● Time Sense: know the hour and recent traces
●● Precognition: feel incoming danger
●●● Haste: steal a few extra moments"}
	id = SPHERE_TIME
	icon_state = "celerity"
	power_type = /datum/discipline_power/mage/time
	sphere_id = SPHERE_TIME

/datum/discipline_power/mage/time
	sphere_id = SPHERE_TIME

/datum/discipline_power/mage/time/time_sense
	name = "Time Sense"
	desc = "Know the hour and whether this place has seen recent violence."
	level = 1
	vitae_cost = 1
	cooldown_length = 8 SECONDS

/datum/discipline_power/mage/time/time_sense/activate()
	. = ..()
	to_chat(owner, span_notice("The hour is [round_timestamp("hh:mm")]."))
	var/traces = 0
	for(var/obj/effect/decal/cleanable/blood/blood in range(5, owner))
		traces++
	to_chat(owner, span_notice(traces ? "You feel [traces] recent blood traces nearby." : "This place feels quiet in the last little while."))

/datum/discipline_power/mage/time/precognition
	name = "Precognition"
	desc = "Feel a moment ahead and brace for nearby danger."
	level = 2
	vitae_cost = 1
	cooldown_length = 12 SECONDS

/datum/discipline_power/mage/time/precognition/activate()
	. = ..()
	var/danger = FALSE
	for(var/mob/living/nearby in range(6, owner))
		if(nearby == owner)
			continue
		if(nearby.combat_mode)
			to_chat(owner, span_warning("[nearby] is about to become a problem."))
			danger = TRUE
	if(!danger)
		to_chat(owner, span_notice("The next few moments look ordinary."))
	owner.apply_status_effect(/datum/status_effect/fortitude/two)
	addtimer(CALLBACK(owner, TYPE_PROC_REF(/mob/living, remove_status_effect), /datum/status_effect/fortitude/two), 6 SECONDS)

/datum/discipline_power/mage/time/haste
	name = "Haste"
	desc = "Steal a handful of extra moments and move faster."
	level = 3
	vitae_cost = 2
	vulgar = TRUE
	toggled = TRUE
	duration_length = 12 SECONDS
	cooldown_length = 22 SECONDS
	violates_masquerade = TRUE

/datum/discipline_power/mage/time/haste/activate()
	. = ..()
	owner.add_movespeed_modifier(/datum/movespeed_modifier/mage_haste)
	to_chat(owner, span_nicegreen("The world lags half a step behind you."))

/datum/discipline_power/mage/time/haste/deactivate()
	. = ..()
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/mage_haste)

/datum/movespeed_modifier/mage_haste
	multiplicative_slowdown = -0.4
