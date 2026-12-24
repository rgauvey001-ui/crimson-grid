/// Targeting for human NPCs. Respects obfuscation, invisibility, death, and wounded priority.
/datum/targeting_strategy/smart_npc

/datum/targeting_strategy/smart_npc/is_valid_target(mob/living/living_mob, atom/the_target, vision_range, datum/ai_controller/controller = null)
	if(!isliving(the_target) || the_target == living_mob)
		return FALSE
	var/mob/living/living_target = the_target
	if(living_target.stat == DEAD || HAS_TRAIT(living_target, TRAIT_GODMODE))
		return FALSE
	if(smart_npc_cannot_see(living_mob, living_target))
		return FALSE
	if(vision_range && get_dist(living_mob, living_target) > vision_range)
		return FALSE
	if(!can_see(living_mob, living_target, vision_range || SMART_NPC_VISION_RANGE))
		return FALSE
	if(isnpc(living_target))
		var/mob/living/carbon/human/npc/self_npc = living_mob
		var/mob/living/carbon/human/npc/other_npc = living_target
		if(istype(self_npc) && istype(other_npc) && smart_npc_allied(self_npc, other_npc))
			return FALSE
		if(!living_target.client)
			return FALSE
	if(!living_target.client && !living_target.mind)
		return FALSE
	return TRUE

/// Picks the best visible player: wounded first, then closest.
/datum/targeting_strategy/smart_npc/proc/pick_target(mob/living/carbon/human/npc/subject, range = SMART_NPC_VISION_RANGE)
	var/mob/living/best
	var/best_score = -1000
	for(var/mob/living/candidate in oview(range, subject))
		if(!is_valid_target(subject, candidate, range, subject.ai_controller))
			continue
		var/score = 20 - get_dist(subject, candidate)
		if(candidate.health < candidate.maxHealth)
			score += 12
		if(candidate.health <= candidate.maxHealth * 0.4)
			score += 10
		if(subject.danger_source == candidate || subject.last_attacker == candidate)
			score += 8
		if(!smart_npc_valid_combat_target(subject, candidate))
			continue
		if(score > best_score)
			best_score = score
			best = candidate
	return best
