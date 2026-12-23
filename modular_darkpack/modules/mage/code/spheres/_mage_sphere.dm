/datum/discipline/mage
	selectable = TRUE
	max_selectable_level = 3
	icon = 'modular_darkpack/modules/powers/icons/actions.dmi'
	/// Sphere id used for Paradox lockouts
	var/sphere_id

/datum/discipline_power/mage
	vitae_cost = 1
	magic_type = MAGIC_TYPE_SPIRIT
	activate_sound = 'modular_darkpack/modules/deprecated/sounds/obfuscate_activate.ogg'
	/// Sphere this rote belongs to
	var/sphere_id
	/// Vulgar workings anger the Consensus when witnessed
	var/vulgar = FALSE

/datum/discipline_power/mage/proc/get_quintessence_cost()
	var/datum/splat/mage/mage = get_mage_splat(owner)
	var/cost = vitae_cost
	if(!vulgar)
		cost = max(0, cost - 1)
	if(mage?.has_focus())
		cost = max(0, cost - 1)
	return cost

/datum/discipline_power/mage/proc/is_coincidental()
	var/datum/splat/mage/mage = get_mage_splat(owner)
	if(!vulgar)
		return TRUE
	if(mage?.has_focus())
		return TRUE
	return FALSE

/datum/discipline_power/mage/can_afford()
	var/datum/splat/mage/mage = get_mage_splat(owner)
	if(!mage)
		return FALSE
	if(mage.quintessence < get_quintessence_cost())
		return FALSE
	if(willpower_cost && owner.st_get_stat(STAT_TEMPORARY_WILLPOWER) < willpower_cost)
		return FALSE
	return TRUE

/datum/discipline_power/mage/spend_resources()
	if(!can_afford())
		return FALSE
	var/datum/splat/mage/mage = get_mage_splat(owner)
	var/cost = get_quintessence_cost()
	if(cost)
		mage.spend_quintessence(cost)
	if(willpower_cost)
		owner.st_set_stat(STAT_TEMPORARY_WILLPOWER, owner.st_get_stat(STAT_TEMPORARY_WILLPOWER) - willpower_cost)
	owner.update_action_buttons()
	return TRUE

/datum/discipline_power/mage/do_afford_alert()
	if(willpower_cost)
		to_chat(owner, span_warning("You do not have enough Quintessence and or willpower to work [src]!"))
	else
		to_chat(owner, span_warning("You do not have enough Quintessence to work [src]!"))

/datum/discipline_power/mage/can_activate_untargeted(alert = FALSE)
	. = ..()
	if(!.)
		return
	var/datum/splat/mage/mage = get_mage_splat(owner)
	if(mage?.sphere_locked(sphere_id))
		if(alert)
			to_chat(owner, span_warning("Paradox has locked your [sphere_id] Sphere!"))
		return FALSE

/datum/discipline_power/mage/activate(atom/target)
	. = ..()
	var/datum/splat/mage/mage = get_mage_splat(owner)
	mage?.handle_casting_paradox(src)

/datum/discipline_power/mage/refresh(atom/target)
	if(!active || !owner)
		return
	if(!do_refresh_checks(target))
		return
	if(spend_resources())
		if(get_quintessence_cost() > 0)
			to_chat(owner, span_warning("[src] drinks Quintessence to stay active."))
		if(!duration_override)
			do_duration(target)
	else
		to_chat(owner, span_warning("You don't have enough Quintessence to keep [src] active!"))
		try_deactivate(target)
	owner.update_mob_action_buttons()

/datum/discipline_power/mage/proc/report_nearby_mobs(range = 7)
	var/list/names = list()
	for(var/mob/living/nearby in range(range, owner))
		if(nearby == owner)
			continue
		names += "[nearby.name] ([get_dist(owner, nearby)] paces)"
	if(!length(names))
		to_chat(owner, span_notice("You sense no living patterns nearby."))
		return
	to_chat(owner, span_notice("Living patterns: [names.Join(", ")]"))
