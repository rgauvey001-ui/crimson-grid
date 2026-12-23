/datum/discipline/mage/life
	name = "Life"
	desc = {"The Sphere of living patterns.
● Life Sense: diagnose a body
●● Knit Pattern: heal wounds
●●● Better Body: briefly strengthen flesh"}
	id = SPHERE_LIFE
	icon_state = "bloodheal"
	power_type = /datum/discipline_power/mage/life
	sphere_id = SPHERE_LIFE

/datum/discipline_power/mage/life
	sphere_id = SPHERE_LIFE

/datum/discipline_power/mage/life/life_sense
	name = "Life Sense"
	desc = "Read the health of a living body."
	level = 1
	vitae_cost = 1
	target_type = TARGET_LIVING | TARGET_SELF
	range = 5
	cooldown_length = 6 SECONDS

/datum/discipline_power/mage/life/life_sense/activate(mob/living/target)
	. = ..()
	if(!target)
		target = owner
	to_chat(owner, span_notice("[target] is at [round(target.health)]/[target.maxHealth] health. Brute [round(target.bruteloss)], burn [round(target.fireloss)]."))

/datum/discipline_power/mage/life/knit_pattern
	name = "Knit Pattern"
	desc = "Encourage a living pattern to remember being whole."
	level = 2
	vitae_cost = 2
	target_type = TARGET_LIVING | TARGET_SELF
	range = 1
	cooldown_length = 12 SECONDS

/datum/discipline_power/mage/life/knit_pattern/activate(mob/living/target)
	. = ..()
	if(!target)
		target = owner
	target.heal_ordered_damage(35, list(BRUTE, BURN))
	to_chat(owner, span_nicegreen("You knit [target == owner ? "your" : "[target]'s"] wounds closed."))
	if(target != owner)
		to_chat(target, span_nicegreen("Warmth floods your injuries and they ease."))

/datum/discipline_power/mage/life/better_body
	name = "Better Body"
	desc = "Tune a living body toward strength and endurance for a short time."
	level = 3
	vitae_cost = 2
	toggled = TRUE
	duration_length = 15 SECONDS
	cooldown_length = 25 SECONDS

/datum/discipline_power/mage/life/better_body/activate()
	. = ..()
	owner.apply_status_effect(/datum/status_effect/potence, 2)
	owner.heal_ordered_damage(15, list(BRUTE, BURN, STAMINA))
	to_chat(owner, span_nicegreen("Your body answers like a better draft of itself."))

/datum/discipline_power/mage/life/better_body/deactivate()
	. = ..()
	owner.remove_status_effect(/datum/status_effect/potence)
