/// Passes when nearby fire or burning should force a retreat.
/datum/bt_node/decorator/smart_npc_sees_fire
	polling_rate = 1 SECONDS

/datum/bt_node/decorator/smart_npc_sees_fire/check_condition(datum/ai_controller/controller)
	var/mob/living/carbon/human/npc/subject = controller.pawn
	return istype(subject) && !!smart_npc_nearby_fire(subject)

/// Passes when a human NPC is hurt enough to break off and recover.
/datum/bt_node/decorator/smart_npc_should_retreat
	polling_rate = 0.5 SECONDS

/datum/bt_node/decorator/smart_npc_should_retreat/check_condition(datum/ai_controller/controller)
	var/mob/living/carbon/human/npc/subject = controller.pawn
	if(!istype(subject) || controller.blackboard[BB_SMART_NPC_SURRENDERED])
		return FALSE
	if(smart_npc_role_for(subject) == SMART_NPC_ROLE_BOSS && subject.health > subject.maxHealth * 0.2)
		return FALSE
	return subject.health <= subject.maxHealth * 0.35

/// Passes when a mortal fighter should drop weapons and bargain.
/datum/bt_node/decorator/smart_npc_should_surrender
	polling_rate = 0.5 SECONDS

/datum/bt_node/decorator/smart_npc_should_surrender/check_condition(datum/ai_controller/controller)
	var/mob/living/carbon/human/npc/subject = controller.pawn
	if(!istype(subject) || !smart_npc_can_surrender(subject))
		return FALSE
	if(controller.blackboard[BB_SMART_NPC_SURRENDERED])
		return TRUE
	return subject.health <= subject.maxHealth * 0.22 && controller.blackboard[BB_CURRENT_TARGET]

/// Passes when a combat target is currently valid.
/datum/bt_node/decorator/smart_npc_has_target
	observer_abort = BT_ABORT_BOTH

/datum/bt_node/decorator/smart_npc_has_target/register_observe_signals(atom/pawn)
	RegisterSignals(pawn, list(COMSIG_AI_BLACKBOARD_KEY_SET(BB_CURRENT_TARGET), COMSIG_AI_BLACKBOARD_KEY_CLEARED(BB_CURRENT_TARGET)), PROC_REF(on_signal_changed))
	return TRUE

/datum/bt_node/decorator/smart_npc_has_target/unregister_observe_signals(atom/pawn)
	UnregisterSignal(pawn, list(COMSIG_AI_BLACKBOARD_KEY_SET(BB_CURRENT_TARGET), COMSIG_AI_BLACKBOARD_KEY_CLEARED(BB_CURRENT_TARGET)))

/datum/bt_node/decorator/smart_npc_has_target/check_condition(datum/ai_controller/controller)
	var/mob/living/target = controller.blackboard[BB_CURRENT_TARGET]
	if(!isliving(target) || QDELETED(target) || target.stat == DEAD)
		return FALSE
	if(smart_npc_cannot_see(controller.pawn, target) && get_dist(controller.pawn, target) > 1)
		return FALSE
	return TRUE

/// Passes when something nearby is worth investigating.
/datum/bt_node/decorator/smart_npc_has_investigate
	observer_abort = BT_ABORT_SELF

/datum/bt_node/decorator/smart_npc_has_investigate/register_observe_signals(atom/pawn)
	RegisterSignals(pawn, list(COMSIG_AI_BLACKBOARD_KEY_SET(BB_SMART_NPC_INVESTIGATE), COMSIG_AI_BLACKBOARD_KEY_CLEARED(BB_SMART_NPC_INVESTIGATE)), PROC_REF(on_signal_changed))
	return TRUE

/datum/bt_node/decorator/smart_npc_has_investigate/unregister_observe_signals(atom/pawn)
	UnregisterSignal(pawn, list(COMSIG_AI_BLACKBOARD_KEY_SET(BB_SMART_NPC_INVESTIGATE), COMSIG_AI_BLACKBOARD_KEY_CLEARED(BB_SMART_NPC_INVESTIGATE)))

/datum/bt_node/decorator/smart_npc_has_investigate/check_condition(datum/ai_controller/controller)
	return !!controller.blackboard[BB_SMART_NPC_INVESTIGATE]
