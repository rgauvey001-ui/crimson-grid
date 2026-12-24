/// TRUE when this NPC is allowed to start a fight without being attacked first.
/proc/smart_npc_may_initiate(mob/living/carbon/human/npc/subject, mob/living/target)
	if(!istype(subject) || !isliving(target))
		return FALSE
	if(subject.last_attacker == target || subject.danger_source == target)
		return TRUE
	if(istype(subject, /mob/living/carbon/human/npc/solo_campaign_ghoul) || istype(subject, /mob/living/carbon/human/npc/solo_campaign_vessel))
		return FALSE
	if(istype(subject, /mob/living/carbon/human/npc/single_player_hostile) || istype(subject, /mob/living/carbon/human/npc/night_campaign/silas_venn) || istype(subject, /mob/living/carbon/human/npc/city_night_warparty) || istype(subject, /mob/living/carbon/human/npc/solo_campaign_raider))
		return TRUE
	if(istype(subject, /mob/living/carbon/human/npc/city_night_patrol) && ishuman(target) && city_night_mode() && SScitynight)
		var/mob/living/carbon/human/npc/city_night_patrol/patrol = subject
		var/mob/living/carbon/human/player = target
		if(single_player_heat_crackdowns() && SScitynight.patrol_is_hostile_to(patrol, player))
			return TRUE
		return FALSE
	if(istype(subject, /mob/living/carbon/human/npc/city_night_investigator) && ishuman(target) && city_night_mode() && SScitynight)
		var/mob/living/carbon/human/player = target
		return single_player_heat_crackdowns() && SScitynight.get_heat(player) >= CITY_NIGHT_HEAT_CRACKDOWN
	if(istype(subject, /mob/living/carbon/human/npc/police) && ishuman(target))
		var/mob/living/carbon/human/player = target
		return !!player.warrant
	return FALSE

/// TRUE when this NPC belongs to a crew that may answer a witnessed attack.
/proc/smart_npc_is_crew(mob/living/carbon/human/npc/subject)
	if(!istype(subject))
		return FALSE
	var/side = smart_npc_side_id(subject)
	if(!side || side == "street")
		return FALSE
	if(findtext(side, "street_") == 1)
		return FALSE
	return TRUE

/// TRUE when nearby crew should join a fight they can see.
/proc/smart_npc_should_join_fight(mob/living/carbon/human/npc/ally, mob/living/carbon/human/npc/source, mob/living/threat)
	if(!istype(ally) || !istype(source) || !isliving(threat))
		return FALSE
	if(ally == source || ally.stat != STABLE)
		return FALSE
	if(!smart_npc_allied(source, ally) || !smart_npc_is_crew(ally))
		return FALSE
	if(smart_npc_cannot_see(ally, threat) && get_dist(ally, threat) > 1)
		return FALSE
	return TRUE

/// Street and named NPCs only keep a target they were attacked by, unless they may initiate.
/proc/smart_npc_valid_combat_target(mob/living/carbon/human/npc/subject, mob/living/picked)
	if(!istype(subject) || !isliving(picked))
		return FALSE
	if(subject.last_attacker == picked || subject.danger_source == picked)
		return TRUE
	return smart_npc_may_initiate(subject, picked)

/// Non-hostile NPCs yield so they cannot pin a player in a doorway or corner.
/proc/smart_npc_should_yield(mob/living/carbon/human/npc/subject)
	if(!istype(subject) || subject.stat != STABLE)
		return FALSE
	if(subject.client || subject.mind)
		return FALSE
	if(istype(subject, /mob/living/carbon/human/npc/solo_campaign_ghoul))
		return TRUE
	if(subject.danger_source || subject.combat_mode)
		return FALSE
	var/role = smart_npc_role_for(subject)
	if(role == SMART_NPC_ROLE_HOSTILE || role == SMART_NPC_ROLE_BOSS)
		return FALSE
	return TRUE

/// Step a yielding NPC off a tile the player needs.
/proc/smart_npc_yield_from(mob/living/carbon/human/npc/subject, mob/living/blocker)
	if(!smart_npc_should_yield(subject) || !isliving(blocker))
		return FALSE
	if(subject.can_mobswap_with(blocker) || blocker.can_mobswap_with(subject))
		var/turf/npc_turf = get_turf(subject)
		var/turf/other_turf = get_turf(blocker)
		if(npc_turf && other_turf && npc_turf.Adjacent(other_turf))
			subject.forceMove(other_turf)
			blocker.forceMove(npc_turf)
			return TRUE
	for(var/turf/open/step_turf as anything in orange(1, subject))
		if(step_turf == get_turf(blocker))
			continue
		if(step_turf.is_blocked_turf(exclude_mobs = FALSE))
			continue
		if(subject.Move(step_turf))
			return TRUE
	return FALSE

/// TRUE when every adjacent step is blocked by a dense mob or closed turf.
/proc/smart_npc_player_boxed_in(mob/living/player)
	if(!isliving(player) || !isturf(player.loc))
		return FALSE
	var/open_exits = 0
	for(var/direction in GLOB.cardinals)
		var/turf/step_turf = get_step(player, direction)
		if(!step_turf || step_turf.density)
			continue
		var/blocked = FALSE
		for(var/atom/movable/blocker in step_turf)
			if(blocker == player)
				continue
			if(blocker.density)
				blocked = TRUE
				break
		if(!blocked)
			open_exits++
	return open_exits <= 0

/// If the player is fully boxed in, nearby yielding NPCs step aside.
/proc/smart_npc_free_boxed_player(mob/living/player)
	if(!smart_npc_player_boxed_in(player))
		return FALSE
	var/moved = FALSE
	for(var/mob/living/carbon/human/npc/nearby in orange(SMART_NPC_YIELD_RANGE, player))
		if(smart_npc_yield_from(nearby, player))
			moved = TRUE
	return moved
