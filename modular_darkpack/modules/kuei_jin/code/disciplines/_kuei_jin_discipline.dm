/datum/discipline/kuei_jin
	selectable = FALSE
	max_selectable_level = 3

/datum/discipline_power/kuei_jin
	/// Which Chi pool this art prefers to spend
	var/chi_aspect = CHI_ASPECT_MIXED
	magic_type = MAGIC_TYPE_BLOOD

/datum/discipline_power/kuei_jin/can_afford()
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(owner)
	if(!kuei_jin)
		return FALSE
	if(vitae_cost && kuei_jin.get_available_chi(chi_aspect) < vitae_cost)
		return FALSE
	if(willpower_cost && owner.st_get_stat(STAT_TEMPORARY_WILLPOWER) < willpower_cost)
		return FALSE
	return TRUE

/datum/discipline_power/kuei_jin/spend_resources()
	if(!can_afford())
		return FALSE
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(owner)
	if(vitae_cost)
		kuei_jin.spend_chi(vitae_cost, chi_aspect)
	if(willpower_cost)
		owner.st_set_stat(STAT_TEMPORARY_WILLPOWER, owner.st_get_stat(STAT_TEMPORARY_WILLPOWER) - willpower_cost)
	owner.update_action_buttons()
	return TRUE

/datum/discipline_power/kuei_jin/do_afford_alert()
	if(vitae_cost && willpower_cost)
		to_chat(owner, span_warning("You do not have enough Chi and or willpower to use [src]!"))
	else if(vitae_cost)
		to_chat(owner, span_warning("You do not have enough Chi to use [src]!"))
	else if(willpower_cost)
		to_chat(owner, span_warning("You do not have enough willpower to use [src]!"))

/datum/discipline_power/kuei_jin/refresh(atom/target)
	if(!active || !owner)
		return
	if(!do_refresh_checks(target))
		return
	if(spend_resources())
		if(vitae_cost > 0)
			to_chat(owner, span_warning("[src] consumes your Chi to stay active."))
		if(willpower_cost > 0)
			to_chat(owner, span_warning("[src] consumes your willpower to stay active."))
		if(!duration_override)
			do_duration(target)
	else
		to_chat(owner, span_warning("You don't have enough Chi to keep [src] active!"))
		try_deactivate(target)
	if(active)
		do_masquerade_violation(target)
	owner.update_mob_action_buttons()
