/// Scan for a player target, preferring the wounded, and keep danger_source in sync.
/datum/bt_node/ai_behavior/smart_npc_acquire_target
	time_between_perform = 0.8 SECONDS

/datum/bt_node/ai_behavior/smart_npc_acquire_target/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/carbon/human/npc/subject = controller.pawn
	if(!istype(subject))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	var/datum/targeting_strategy/smart_npc/strategy = GET_TARGETING_STRATEGY(/datum/targeting_strategy/smart_npc)
	if(!strategy)
		strategy = new()
	var/mob/living/current = controller.blackboard[BB_CURRENT_TARGET]
	if(isliving(current) && strategy.is_valid_target(subject, current, SMART_NPC_VISION_RANGE + 2, controller))
		subject.danger_source = current
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED
	if(isliving(current))
		controller.clear_blackboard_key(BB_CURRENT_TARGET)
		if(subject.danger_source == current)
			subject.end_combat()
	var/role = controller.blackboard[BB_SMART_NPC_ROLE] || smart_npc_role_for(subject)
	if(role == SMART_NPC_ROLE_FRIENDLY && !subject.danger_source)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	var/mob/living/picked = strategy.pick_target(subject, SMART_NPC_VISION_RANGE)
	if(!picked && subject.danger_source && strategy.is_valid_target(subject, subject.danger_source, SMART_NPC_VISION_RANGE + 3, controller))
		picked = subject.danger_source
	if(!picked)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	if(role == SMART_NPC_ROLE_STREET && !subject.aggressive && subject.danger_source != picked && subject.last_attacker != picked)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	if(role == SMART_NPC_ROLE_FRIENDLY && subject.danger_source != picked && subject.last_attacker != picked)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	if(istype(subject, /mob/living/carbon/human/npc/city_night_patrol) && picked.client && city_night_mode() && SScitynight)
		var/mob/living/carbon/human/npc/city_night_patrol/patrol = subject
		if(ishuman(picked) && !SScitynight.patrol_is_hostile_to(patrol, picked) && subject.last_attacker != picked)
			return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	controller.set_blackboard_key(BB_CURRENT_TARGET, picked)
	if(picked.client)
		subject.Aggro(picked, FALSE)
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

/// Flee fire, drop, and scream if needed.
/datum/bt_node/ai_behavior/smart_npc_flee_fire

/datum/bt_node/ai_behavior/smart_npc_flee_fire/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/carbon/human/npc/subject = controller.pawn
	if(!istype(subject))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	var/atom/fire = smart_npc_nearby_fire(subject)
	if(!fire)
		controller.clear_blackboard_key(BB_SMART_NPC_FLEE_FROM)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	controller.set_blackboard_key(BB_SMART_NPC_FLEE_FROM, fire)
	if(subject.on_fire || subject.fire_stacks >= 1)
		subject.execute_resist()
	if(prob(20))
		subject.emote("scream")
	controller.ai_movement.start_moving_towards(controller, get_step_away(subject, fire, 8) || fire, 0)
	var/turf/away = get_step_away(subject, fire, 6)
	if(away)
		controller.ai_movement.start_moving_towards(controller, away, 0)
	return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED

/// Break off, take cover, and recover a little health.
/datum/bt_node/ai_behavior/smart_npc_retreat_heal

/datum/bt_node/ai_behavior/smart_npc_retreat_heal/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/carbon/human/npc/subject = controller.pawn
	if(!istype(subject))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	var/atom/threat = controller.blackboard[BB_CURRENT_TARGET] || subject.danger_source
	var/turf/cover = smart_npc_find_cover(subject, threat)
	if(cover)
		controller.set_blackboard_key(BB_SMART_NPC_COVER, cover)
		controller.ai_movement.start_moving_towards(controller, cover, 0)
	else if(threat)
		var/turf/away = get_step_away(subject, threat, 7)
		if(away)
			controller.ai_movement.start_moving_towards(controller, away, 0)
	subject.heal_overall_damage(brute = 3, burn = 2)
	controller.set_blackboard_key(BB_SMART_NPC_HEALING, TRUE)
	if(prob(25))
		subject.realistic_say(pick("I'm hit!", "Need a second!", "Cover me!"))
	if(subject.health > subject.maxHealth * 0.55)
		controller.clear_blackboard_key(BB_SMART_NPC_HEALING)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED
	return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED

/// Drop the fight and bargain if the NPC is a mortal at death's door.
/datum/bt_node/ai_behavior/smart_npc_surrender

/datum/bt_node/ai_behavior/smart_npc_surrender/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/carbon/human/npc/subject = controller.pawn
	if(!istype(subject))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	controller.set_blackboard_key(BB_SMART_NPC_SURRENDERED, TRUE)
	subject.set_combat_mode(FALSE)
	subject.end_combat()
	controller.clear_blackboard_key(BB_CURRENT_TARGET)
	subject.realistic_say(pick(
		"Alright! I'm done. You want cash, a name, or just to walk away?",
		"Don't shoot. I'll talk. Just keep that thing pointed somewhere else.",
		"I yield. There's no paycheck worth dying in this fog.",
	))
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

/// Call nearby allies into the fight.
/datum/bt_node/ai_behavior/smart_npc_call_backup
	time_between_perform = 6 SECONDS

/datum/bt_node/ai_behavior/smart_npc_call_backup/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/carbon/human/npc/subject = controller.pawn
	var/mob/living/target = controller.blackboard[BB_CURRENT_TARGET]
	if(!istype(subject) || !isliving(target))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	var/last_backup = controller.blackboard[BB_SMART_NPC_LAST_BACKUP] || 0
	if(world.time < last_backup + 8 SECONDS)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	controller.set_blackboard_key(BB_SMART_NPC_LAST_BACKUP, world.time)
	subject.realistic_say(pick("On me!", "We've got company!", "Backup, now!"))
	smart_npc_alert_allies(subject, target)
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

/// Take cover, flank, then shoot or close to melee.
/datum/bt_node/ai_behavior/smart_npc_combat

/datum/bt_node/ai_behavior/smart_npc_combat/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/carbon/human/npc/subject = controller.pawn
	var/mob/living/target = controller.blackboard[BB_CURRENT_TARGET]
	if(!istype(subject) || !isliving(target) || QDELETED(target))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	if(smart_npc_cannot_see(subject, target) && get_dist(subject, target) > 1)
		controller.clear_blackboard_key(BB_CURRENT_TARGET)
		subject.realistic_say(pick("Where'd they go?", "I lost them in the fog."))
		controller.set_blackboard_key(BB_SMART_NPC_INVESTIGATE, get_turf(target))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED

	smart_npc_update_boss_phase(controller, subject)

	var/use_gun = smart_npc_has_gun(subject)
	smart_npc_ready_weapon(subject, use_gun)
	subject.face_atom(target)

	var/distance = get_dist(subject, target)
	if(use_gun)
		if(distance <= 2)
			var/turf/flank = smart_npc_find_flank(subject, target)
			if(flank)
				controller.set_blackboard_key(BB_SMART_NPC_FLANK, flank)
				controller.ai_movement.start_moving_towards(controller, flank, 0)
		else if(distance >= 6)
			controller.ai_movement.start_moving_towards(controller, target, 4)
		else
			var/turf/cover = smart_npc_find_cover(subject, target)
			if(cover && get_dist(subject, cover) > 0)
				controller.set_blackboard_key(BB_SMART_NPC_COVER, cover)
				controller.ai_movement.start_moving_towards(controller, cover, 0)
		if(can_see(subject, target, 9))
			subject.ClickOn(target)
	else
		if(distance > 1)
			var/turf/flank = smart_npc_find_flank(subject, target)
			if(flank && distance > 2)
				controller.ai_movement.start_moving_towards(controller, flank, 0)
			else
				controller.ai_movement.start_moving_towards(controller, target, 1)
		else
			subject.ClickOn(target)

	if(IS_UNCONSCIOUS_OR_CRIT(target))
		controller.clear_blackboard_key(BB_CURRENT_TARGET)
		subject.end_combat()
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED
	return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED

/// Bosses change tactics as they lose health.
/proc/smart_npc_update_boss_phase(datum/ai_controller/controller, mob/living/carbon/human/npc/subject)
	if(!istype(controller) || !istype(subject))
		return
	if(smart_npc_role_for(subject) != SMART_NPC_ROLE_BOSS)
		return
	var/old_phase = controller.blackboard[BB_SMART_NPC_PHASE] || SMART_NPC_PHASE_OPENING
	var/new_phase = SMART_NPC_PHASE_OPENING
	if(subject.health <= subject.maxHealth * 0.3)
		new_phase = SMART_NPC_PHASE_LAST_STAND
	else if(subject.health <= subject.maxHealth * 0.6)
		new_phase = SMART_NPC_PHASE_PRESSURE
	if(new_phase == old_phase)
		return
	controller.set_blackboard_key(BB_SMART_NPC_PHASE, new_phase)
	switch(new_phase)
		if(SMART_NPC_PHASE_PRESSURE)
			subject.realistic_say("You wanted a war. You've got one.")
			smart_npc_alert_allies(subject, controller.blackboard[BB_CURRENT_TARGET])
		if(SMART_NPC_PHASE_LAST_STAND)
			subject.realistic_say("No more games. Finish it or die trying.")
			subject.maxHealth += 0
			subject.heal_overall_damage(brute = 8)

/// Look for noises, bodies, and last known positions.
/datum/bt_node/ai_behavior/smart_npc_scan_world
	time_between_perform = 1.5 SECONDS

/datum/bt_node/ai_behavior/smart_npc_scan_world/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/carbon/human/npc/subject = controller.pawn
	if(!istype(subject) || controller.blackboard[BB_CURRENT_TARGET])
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	for(var/mob/living/carbon/human/body in oview(6, subject))
		if(body.stat != DEAD)
			continue
		if(body in subject.spotted_bodies)
			continue
		subject.spotted_bodies += body
		controller.set_blackboard_key(BB_SMART_NPC_INVESTIGATE, get_turf(body))
		subject.realistic_say(pick("That's a body.", "Somebody call it in.", "Don't touch that."))
		smart_npc_alert_allies(subject, body)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED

/// Walk to the investigation point, look around, then clear it.
/datum/bt_node/ai_behavior/smart_npc_investigate

/datum/bt_node/ai_behavior/smart_npc_investigate/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/carbon/human/npc/subject = controller.pawn
	var/atom/spot = controller.blackboard[BB_SMART_NPC_INVESTIGATE]
	if(!istype(subject) || QDELETED(spot))
		controller.clear_blackboard_key(BB_SMART_NPC_INVESTIGATE)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	if(get_dist(subject, spot) > 1)
		controller.ai_movement.start_moving_towards(controller, spot, 1)
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED
	subject.face_atom(spot)
	controller.clear_blackboard_key(BB_SMART_NPC_INVESTIGATE)
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

/// Friendly named NPCs greet a remembered player who walks up.
/datum/bt_node/ai_behavior/smart_npc_friendly_social
	time_between_perform = 8 SECONDS

/datum/bt_node/ai_behavior/smart_npc_friendly_social/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/carbon/human/npc/subject = controller.pawn
	if(!istype(subject) || !smart_npc_is_named(subject))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	var/last_greet = controller.blackboard[BB_SMART_NPC_LAST_GREET] || 0
	if(world.time < last_greet + 20 SECONDS)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	for(var/mob/living/carbon/human/visitor in oview(4, subject))
		if(!visitor.client)
			continue
		controller.set_blackboard_key(BB_SMART_NPC_LAST_GREET, world.time)
		subject.face_atom(visitor)
		subject.realistic_say(smart_npc_social_line(subject, visitor))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED

/// Idle patrol around home or the current City Night schedule turf.
/datum/bt_node/ai_behavior/smart_npc_patrol
	time_between_perform = 2 SECONDS

/datum/bt_node/ai_behavior/smart_npc_patrol/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/carbon/human/npc/subject = controller.pawn
	if(!istype(subject) || subject.staying)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	var/turf/home = controller.blackboard[BB_SMART_NPC_HOME] || get_turf(subject)
	if(city_night_mode() && SScitynight)
		var/datum/city_night_memory/memory = SScitynight.get_memory(subject)
		var/turf/scheduled = SScitynight.schedule_destination(memory, city_night_phase())
		if(scheduled)
			home = scheduled
			controller.set_blackboard_key(BB_SMART_NPC_HOME, home)
	if(!home)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	if(get_dist(subject, home) > 2)
		controller.ai_movement.start_moving_towards(controller, home, 1)
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED
	if(prob(35))
		var/turf/wander = get_step(subject, pick(GLOB.alldirs))
		if(wander && isopenturf(wander) && !wander.is_blocked_turf(exclude_mobs = TRUE))
			controller.ai_movement.start_moving_towards(controller, wander, 0)
	return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED
