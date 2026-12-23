/datum/splat/mage
	name = "Mage"
	desc = "Awakened humans who reshape reality through will, Arete, and the nine Spheres. Their power is limited by Paradox when Sleepers witness the impossible."
	id = SPLAT_MAGE

	splat_priority = SPLAT_PRIO_MAGE
	power_type = /datum/discipline

	splat_traits = list(
		TRAIT_MAGE,
	)
	splat_actions = list(
		/datum/action/cooldown/mage_meditate,
		/datum/action/cooldown/mage_status,
	)
	can_frenzy = FALSE

	incompatible_splats = list(
		/datum/splat/vampire/kindred,
		/datum/splat/vampire/ghoul,
		/datum/splat/kuei_jin,
		/datum/splat/werewolf,
	)

	/// Arete, the measure of enlightened will. Caps Sphere ratings.
	var/arete = MAGE_DEFAULT_ARETE
	/// Quintessence currently held
	var/quintessence = MAGE_STARTING_QUINTESSENCE
	var/max_quintessence = MAGE_MAX_QUINTESSENCE
	/// Accumulated Paradox
	var/paradox = 0
	/// Affiliation singleton
	var/datum/subsplat/mage_affiliation/affiliation
	/// Avatar essence flavor
	var/avatar_essence = "Questing"
	/// Resonance flavor
	var/resonance = "Dynamic"
	/// Sphere ids currently locked by Paradox
	var/list/locked_spheres
	/// Whether starting kit has already been given
	var/kit_given = FALSE

	COOLDOWN_DECLARE(paradox_decay_cooldown)
	COOLDOWN_DECLARE(node_attune_cooldown)

/datum/splat/mage/on_gain()
	if(!isdummy(owner))
		GLOB.mage_list |= owner

	if(!affiliation)
		set_default_affiliation()
	else
		apply_affiliation()

	sync_quintessence_hud()
	ensure_mage_nodes()

/datum/splat/mage/proc/set_default_affiliation()
	owner.set_mage_affiliation("Orphans", !isdummy(owner))

/datum/splat/mage/on_lose()
	affiliation?.on_lose(owner)
	affiliation = null
	clear_paradox_lockouts()

/datum/splat/mage/on_lose_or_destroy()
	if(isdummy(owner))
		return
	GLOB.mage_list -= owner

/datum/splat/mage/splat_life(seconds_per_tick)
	if(COOLDOWN_FINISHED(src, paradox_decay_cooldown))
		if(paradox > 0)
			adjust_paradox(-1)
		COOLDOWN_START(src, paradox_decay_cooldown, 4 MINUTES)

/datum/splat/mage/get_discipline(discipline_type)
	RETURN_TYPE(/datum/discipline)
	return get_power(discipline_type)?.discipline

/datum/splat/mage/get_discipline_dots(discipline_type)
	var/datum/discipline/discipline = get_discipline(discipline_type)
	if(!discipline)
		return 0
	return discipline.level

/datum/splat/mage/get_power(power_type)
	RETURN_TYPE(/datum/action/discipline)

	for(var/datum/action/discipline/found_action as anything in powers)
		if(!istype(found_action.discipline, power_type))
			continue
		return found_action

/datum/splat/mage/add_power(power_type, level)
	if(get_power(power_type))
		return FALSE
	level = min(level, arete)
	var/datum/discipline/new_discipline = new power_type(level)
	var/datum/action/discipline/adding_action = new new_discipline.action_type(owner, new_discipline)
	adding_action.Grant(owner)
	LAZYADD(powers, adding_action)
	return TRUE

/datum/splat/mage/remove_power(power_type)
	var/datum/action/discipline/found_action = get_power(power_type)
	if(!found_action)
		return FALSE
	LAZYREMOVE(powers, found_action)
	qdel(found_action)
	return TRUE

/datum/splat/mage/change_power_level(power_type, new_level)
	var/datum/action/discipline/found_action = get_power(power_type)
	if(!found_action)
		return FALSE
	found_action.discipline.set_level(min(new_level, arete))
	found_action.refresh_power_display()
	return TRUE

/datum/splat/mage/get_selected_power()
	RETURN_TYPE(/datum/action/discipline)
	return selected_power

/datum/splat/mage/set_selected_power(slot)
	if(!slot)
		if(!get_selected_power())
			return FALSE
		get_selected_power().unselect(FALSE)
		return TRUE

	if(length(powers) < slot)
		return FALSE
	get_selected_power()?.unselect()
	selected_power = powers[slot]
	get_selected_power()?.select()
	return TRUE

/datum/splat/mage/proc/set_arete(new_arete)
	arete = clamp(new_arete, MAGE_MIN_ARETE, MAGE_MAX_ARETE)
	max_quintessence = clamp(MAGE_STARTING_QUINTESSENCE + arete * 2, MAGE_MAX_QUINTESSENCE, 30)
	quintessence = clamp(quintessence, 0, max_quintessence)
	for(var/datum/action/discipline/found_action as anything in powers)
		if(found_action.discipline?.level > arete)
			found_action.discipline.set_level(arete)
			found_action.refresh_power_display()
	sync_quintessence_hud()

/datum/splat/mage/proc/apply_affiliation()
	if(!affiliation || !owner)
		return
	avatar_essence = affiliation.avatar_essence
	resonance = affiliation.resonance
	if(!isdummy(owner) && !kit_given)
		give_mage_kit()
		kit_given = TRUE

/datum/splat/mage/proc/give_mage_kit()
	if(!owner || !affiliation)
		return
	var/obj/item/mage_focus/focus = new affiliation.focus_type(owner)
	focus.affiliation_id = affiliation.id
	if(!owner.put_in_hands(focus))
		focus.forceMove(get_turf(owner))
	var/obj/item/mage_tass/tass = new(owner)
	if(!owner.put_in_hands(tass))
		tass.forceMove(get_turf(owner))
	to_chat(owner, span_notice("Your Avatar stirs. You carry [focus] as a focus, and a sliver of Tass."))

/datum/splat/mage/proc/has_focus()
	if(!owner)
		return FALSE
	for(var/obj/item/mage_focus/focus in owner.held_items)
		return TRUE
	if(istype(owner.back, /obj/item/storage/backpack))
		for(var/obj/item/mage_focus/focus in owner.back)
			return TRUE
	return FALSE

/datum/splat/mage/proc/sphere_locked(sphere_id)
	return locked_spheres && (sphere_id in locked_spheres)
