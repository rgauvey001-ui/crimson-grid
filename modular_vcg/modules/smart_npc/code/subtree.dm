/// Root selector for smart human NPCs. Built in DM so the module does not need compiled BT JSON.
/datum/bt_node/subtree/smart_npc_root

/datum/bt_node/subtree/smart_npc_root/New()
	. = ..()
	var/datum/bt_node/composite/selector/root_selector = new()
	root_selector.children = list(
		smart_npc_wrap_decorator(/datum/bt_node/decorator/smart_npc_sees_fire, smart_npc_leaf(/datum/bt_node/ai_behavior/smart_npc_flee_fire)),
		smart_npc_wrap_decorator(/datum/bt_node/decorator/smart_npc_should_surrender, smart_npc_leaf(/datum/bt_node/ai_behavior/smart_npc_surrender)),
		smart_npc_wrap_decorator(/datum/bt_node/decorator/smart_npc_should_retreat, smart_npc_leaf(/datum/bt_node/ai_behavior/smart_npc_retreat_heal)),
		smart_npc_combat_branch(),
		smart_npc_wrap_decorator(/datum/bt_node/decorator/smart_npc_has_investigate, smart_npc_leaf(/datum/bt_node/ai_behavior/smart_npc_investigate)),
		smart_npc_leaf(/datum/bt_node/ai_behavior/smart_npc_scan_world),
		smart_npc_leaf(/datum/bt_node/ai_behavior/smart_npc_friendly_social),
		smart_npc_leaf(/datum/bt_node/ai_behavior/smart_npc_patrol),
	)
	root = root_selector

/datum/bt_node/subtree/smart_npc_root/proc/smart_npc_leaf(behavior_type)
	return new behavior_type()

/datum/bt_node/subtree/smart_npc_root/proc/smart_npc_wrap_decorator(decorator_type, datum/bt_node/child_node)
	var/datum/bt_node/decorator/gate = new decorator_type()
	gate.child = child_node
	return gate

/datum/bt_node/subtree/smart_npc_root/proc/smart_npc_combat_branch()
	var/datum/bt_node/composite/parallel/combat_parallel = new()
	combat_parallel.failure_policy = BT_PARALLEL_FAILURE_CHILD_ONE
	combat_parallel.success_policy = BT_PARALLEL_SUCCESS_CHILD_ONE
	combat_parallel.repeat_secondary = TRUE
	combat_parallel.finish_on_primary = TRUE

	var/datum/bt_node/composite/selector/fight_selector = new()
	var/datum/bt_node/composite/sequence/fight_sequence = new()
	fight_sequence.children = list(
		smart_npc_leaf(/datum/bt_node/ai_behavior/smart_npc_call_backup),
		smart_npc_leaf(/datum/bt_node/ai_behavior/smart_npc_combat),
	)
	fight_selector.children = list(
		smart_npc_wrap_decorator(/datum/bt_node/decorator/smart_npc_has_target, fight_sequence),
	)

	combat_parallel.children = list(
		fight_selector,
		smart_npc_leaf(/datum/bt_node/ai_behavior/smart_npc_acquire_target),
	)
	return combat_parallel
