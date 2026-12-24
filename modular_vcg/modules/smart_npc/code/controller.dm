/// Human NPC controller. Sleeps through the existing AI idle rules when no player is nearby.
/datum/ai_controller/smart_npc
	ai_movement = /datum/ai_movement/basic_avoidance
	movement_delay = 0.4 SECONDS
	max_target_distance = 12
	interesting_dist = 10
	blackboard = list(
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/smart_npc,
		BB_VISION_RANGE = SMART_NPC_VISION_RANGE,
		BB_TARGET_MINIMUM_STAT = HARD_CRIT,
		BB_SMART_NPC_PHASE = SMART_NPC_PHASE_OPENING,
	)
	behavior_nodes = list(
		/datum/bt_node/subtree/smart_npc_root,
	)

/datum/ai_controller/smart_npc/TryPossessPawn(atom/new_pawn)
	if(!ishuman(new_pawn))
		return AI_CONTROLLER_INCOMPATIBLE
	var/mob/living/carbon/human/human_pawn = new_pawn
	movement_delay = human_pawn.cached_multiplicative_slowdown || 0.4 SECONDS
	RegisterSignal(human_pawn, COMSIG_MOB_INCAPACITATE_CHANGED, PROC_REF(update_able_to_run))
	RegisterSignal(human_pawn, COMSIG_ATOM_WAS_ATTACKED, PROC_REF(on_pawn_attacked))
	return ..()

/datum/ai_controller/smart_npc/setup_able_to_run()
	. = ..()
	RegisterSignal(pawn, COMSIG_MOB_INCAPACITATE_CHANGED, PROC_REF(update_able_to_run))

/datum/ai_controller/smart_npc/clear_able_to_run()
	UnregisterSignal(pawn, list(COMSIG_MOB_INCAPACITATE_CHANGED, COMSIG_ATOM_WAS_ATTACKED))
	return ..()

/datum/ai_controller/smart_npc/get_able_to_run()
	. = ..()
	if(. & AI_UNABLE_TO_RUN)
		return .
	var/mob/living/living_pawn = pawn
	if(!isliving(living_pawn) || IS_UNCONSCIOUS_OR_CRIT(living_pawn))
		return AI_UNABLE_TO_RUN
	if(living_pawn.IsIncapacitated())
		return AI_UNABLE_TO_RUN

/datum/ai_controller/smart_npc/PossessPawn(atom/new_pawn)
	. = ..()
	if(!ishuman(pawn))
		return
	var/mob/living/carbon/human/npc/npc_pawn = pawn
	set_blackboard_key(BB_SMART_NPC_ROLE, smart_npc_role_for(npc_pawn))
	set_blackboard_key(BB_SMART_NPC_HOME, get_turf(npc_pawn))
	set_blackboard_key(BB_SMART_NPC_PHASE, SMART_NPC_PHASE_OPENING)

/datum/ai_controller/smart_npc/proc/on_pawn_attacked(datum/source, atom/attacker, attack_flags)
	SIGNAL_HANDLER
	if(!isliving(attacker) || attacker == pawn)
		return
	var/mob/living/living_attacker = attacker
	if(smart_npc_cannot_see(pawn, living_attacker) && !(attack_flags & ATTACKER_DAMAGING_ATTACK))
		return
	set_blackboard_key(BB_CURRENT_TARGET, living_attacker)
	var/mob/living/carbon/human/npc/npc_pawn = pawn
	if(istype(npc_pawn) && living_attacker.client)
		npc_pawn.Aggro(living_attacker, TRUE)
	smart_npc_alert_allies(npc_pawn, living_attacker)

/// Nearby same-crew NPCs pick up a fight they witnessed. Unrelated bystanders stay out.
/proc/smart_npc_alert_allies(mob/living/carbon/human/npc/source, mob/living/threat)
	if(!istype(source) || !isliving(threat) || threat.stat == DEAD)
		return
	if(!smart_npc_is_crew(source))
		return
	for(var/mob/living/carbon/human/npc/ally in oview(SMART_NPC_BACKUP_RANGE, source))
		if(!smart_npc_should_join_fight(ally, source, threat))
			continue
		if(!istype(ally.ai_controller, /datum/ai_controller/smart_npc))
			continue
		ally.ai_controller.set_blackboard_key(BB_CURRENT_TARGET, threat)
		ally.ai_controller.set_blackboard_key(BB_SMART_NPC_INVESTIGATE, get_turf(threat))
		if(threat.client)
			ally.Aggro(threat, FALSE)
