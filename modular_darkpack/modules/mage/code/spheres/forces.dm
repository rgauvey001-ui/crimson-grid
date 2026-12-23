/datum/discipline/mage/forces
	name = "Forces"
	desc = {"The Sphere of energy, motion, and the elements.
● Forces Sense: feel heat, current, and motion
●● Kinetic Shield: turn aside incoming force
●●● Forces Bolt: hurl a vulgar burst of energy"}
	id = SPHERE_FORCES
	icon_state = "potence"
	power_type = /datum/discipline_power/mage/forces
	sphere_id = SPHERE_FORCES

/datum/discipline_power/mage/forces
	sphere_id = SPHERE_FORCES

/datum/discipline_power/mage/forces/forces_sense
	name = "Forces Sense"
	desc = "Feel heat, electricity, and motion around you."
	level = 1
	vitae_cost = 1
	cooldown_length = 8 SECONDS

/datum/discipline_power/mage/forces/forces_sense/activate()
	. = ..()
	var/hot = 0
	var/moving = 0
	for(var/mob/living/nearby in range(7, owner))
		if(nearby.bodytemperature > BODYTEMP_HEAT_DAMAGE_LIMIT)
			hot++
		if(nearby.move_force)
			moving++
	to_chat(owner, span_notice("You feel [hot] overheated patterns and [moving] bodies in motion."))
	report_nearby_mobs(5)

/datum/discipline_power/mage/forces/kinetic_shield
	name = "Kinetic Shield"
	desc = "Wrap yourself in a coincidental cushion of redirected force."
	level = 2
	vitae_cost = 2
	toggled = TRUE
	duration_length = 15 SECONDS
	cooldown_length = 20 SECONDS

/datum/discipline_power/mage/forces/kinetic_shield/activate()
	. = ..()
	owner.apply_status_effect(/datum/status_effect/fortitude/three)
	to_chat(owner, span_nicegreen("Incoming force slides off a thin, humming shield."))

/datum/discipline_power/mage/forces/kinetic_shield/deactivate()
	. = ..()
	owner.remove_status_effect(/datum/status_effect/fortitude/three)

/datum/discipline_power/mage/forces/forces_bolt
	name = "Forces Bolt"
	desc = "Hurl a bolt of raw force. Vulgar, loud, and hard to explain."
	level = 3
	vitae_cost = 2
	vulgar = TRUE
	hostile = TRUE
	target_type = TARGET_LIVING
	range = 7
	cooldown_length = 10 SECONDS
	violates_masquerade = TRUE

/datum/discipline_power/mage/forces/forces_bolt/activate(mob/living/target)
	. = ..()
	target.apply_damage(28, BURN)
	target.visible_message(span_danger("A crack of force slams into [target]!"), span_userdanger("A bolt of impossible force hits you!"))
	playsound(target, 'sound/items/weapons/zapbang.ogg', 50, TRUE)
