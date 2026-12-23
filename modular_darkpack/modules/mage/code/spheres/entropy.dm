/datum/discipline/mage/entropy
	name = "Entropy"
	desc = {"The Sphere of chance, fate, and decay.
● Luck Sense: read fortune and weakness
●● Fortunate Step: tilt chance in your favor
●●● Decay: hasten the end of a pattern"}
	id = SPHERE_ENTROPY
	icon_state = "obfuscate"
	power_type = /datum/discipline_power/mage/entropy
	sphere_id = SPHERE_ENTROPY

/datum/discipline_power/mage/entropy
	sphere_id = SPHERE_ENTROPY

/datum/discipline_power/mage/entropy/luck_sense
	name = "Luck Sense"
	desc = "Read who nearby is favored, wounded, or close to breaking."
	level = 1
	vitae_cost = 1
	cooldown_length = 8 SECONDS

/datum/discipline_power/mage/entropy/luck_sense/activate()
	. = ..()
	for(var/mob/living/nearby in range(6, owner))
		if(nearby == owner)
			continue
		var/fortune = "steady"
		if(nearby.health < nearby.maxHealth * 0.4)
			fortune = "fraying"
		else if(nearby.health >= nearby.maxHealth)
			fortune = "favored"
		to_chat(owner, span_notice("[nearby.name] feels [fortune]."))

/datum/discipline_power/mage/entropy/fortunate_step
	name = "Fortunate Step"
	desc = "Nudge chance so blows and stumbles miss you for a short time."
	level = 2
	vitae_cost = 1
	toggled = TRUE
	duration_length = 12 SECONDS
	cooldown_length = 20 SECONDS

/datum/discipline_power/mage/entropy/fortunate_step/activate()
	. = ..()
	owner.apply_status_effect(/datum/status_effect/fortitude/two)
	to_chat(owner, span_nicegreen("Chance leans your way."))

/datum/discipline_power/mage/entropy/fortunate_step/deactivate()
	. = ..()
	owner.remove_status_effect(/datum/status_effect/fortitude/two)

/datum/discipline_power/mage/entropy/decay
	name = "Decay"
	desc = "Hasten entropy in a target, wounding flesh or weakening an object."
	level = 3
	vitae_cost = 2
	vulgar = TRUE
	hostile = TRUE
	target_type = TARGET_LIVING | TARGET_OBJ
	range = 5
	cooldown_length = 12 SECONDS
	violates_masquerade = TRUE

/datum/discipline_power/mage/entropy/decay/activate(atom/target)
	. = ..()
	if(isliving(target))
		var/mob/living/living_target = target
		living_target.apply_damage(22, BRUTE)
		living_target.visible_message(span_danger("[living_target] stumbles as if luck itself abandoned them!"), span_userdanger("Your body feels suddenly old and unlucky!"))
	else if(isobj(target))
		var/obj/object_target = target
		object_target.take_damage(40)
		to_chat(owner, span_notice("[object_target] sags as its pattern frays."))
