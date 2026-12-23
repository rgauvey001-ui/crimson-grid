/datum/discipline/mage/mind
	name = "Mind"
	desc = {"The Sphere of thought, emotion, and will.
● Empathy: read surface mood
●● Surface Read: glimpse a thought
●●● Suggestion: plant a brief, simple urge"}
	id = SPHERE_MIND
	icon_state = "dominate"
	power_type = /datum/discipline_power/mage/mind
	sphere_id = SPHERE_MIND

/datum/discipline_power/mage/mind
	sphere_id = SPHERE_MIND

/datum/discipline_power/mage/mind/proc/check_mind_target(mob/living/target)
	if(mage_mind_protected(target))
		to_chat(owner, span_warning("[target]'s mind is shielded."))
		return FALSE
	if(target.st_get_stat(STAT_TEMPORARY_WILLPOWER) > owner.st_get_stat(STAT_TEMPORARY_WILLPOWER) + 2)
		to_chat(owner, span_warning("[target]'s will turns your working aside."))
		return FALSE
	return TRUE

/datum/discipline_power/mage/mind/empathy
	name = "Empathy"
	desc = "Read the surface mood of a nearby mind."
	level = 1
	vitae_cost = 1
	target_type = TARGET_LIVING
	range = 6
	cooldown_length = 6 SECONDS

/datum/discipline_power/mage/mind/empathy/activate(mob/living/target)
	. = ..()
	if(!check_mind_target(target))
		return
	var/mood = "guarded"
	if(target.stat != STABLE)
		mood = "distant"
	else if(target.health < target.maxHealth * 0.5)
		mood = "pained"
	else if(target.combat_mode)
		mood = "aggressive"
	to_chat(owner, span_notice("[target] feels [mood]."))

/datum/discipline_power/mage/mind/surface_read
	name = "Surface Read"
	desc = "Catch a surface thought: intent, fear, or immediate concern."
	level = 2
	vitae_cost = 1
	target_type = TARGET_LIVING
	range = 5
	cooldown_length = 10 SECONDS

/datum/discipline_power/mage/mind/surface_read/activate(mob/living/target)
	. = ..()
	if(!check_mind_target(target))
		return
	var/thought = "keeping their own counsel"
	if(target.combat_mode)
		thought = "ready for violence"
	else if(target.health < target.maxHealth * 0.5)
		thought = "thinking about their injuries"
	else if(target.pulling)
		thought = "focused on what they are holding onto"
	to_chat(owner, span_notice("[target] is [thought]."))
	if(target.client)
		to_chat(target, span_warning("A stray thought feels overheard."))

/datum/discipline_power/mage/mind/suggestion
	name = "Suggestion"
	desc = "Plant a brief urge to stop fighting and stand down."
	level = 3
	vitae_cost = 2
	target_type = TARGET_LIVING
	range = 5
	cooldown_length = 18 SECONDS

/datum/discipline_power/mage/mind/suggestion/activate(mob/living/target)
	. = ..()
	if(!check_mind_target(target))
		return
	target.set_combat_mode(FALSE)
	ADD_TRAIT(target, TRAIT_PACIFISM, MAGE_TRAIT)
	addtimer(TRAIT_CALLBACK_REMOVE(target, TRAIT_PACIFISM, MAGE_TRAIT), 8 SECONDS)
	to_chat(owner, span_notice("You suggest that [target] stand down."))
	to_chat(target, span_warning("A calm, foreign urge tells you to stop fighting."))
