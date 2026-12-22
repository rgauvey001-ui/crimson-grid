/datum/splat/kuei_jin/proc/get_total_chi()
	return yin_chi + yang_chi

/datum/splat/kuei_jin/proc/get_max_total_chi()
	return max_yin_chi + max_yang_chi

/datum/splat/kuei_jin/proc/sync_bloodpool()
	if(!owner)
		return
	owner.maxbloodpool = get_max_total_chi()
	owner.bloodpool = clamp(get_total_chi(), 0, owner.maxbloodpool)
	owner.update_blood_hud()
	update_relevent_huds()

/datum/splat/kuei_jin/proc/sync_chi_from_bloodpool()
	if(!owner)
		return
	var/target_total = clamp(owner.bloodpool, 0, get_max_total_chi())
	var/current_total = get_total_chi()
	if(target_total == current_total)
		update_relevent_huds()
		return

	if(target_total > current_total)
		adjust_chi(target_total - current_total, preferred_gain_aspect(), FALSE)
	else
		spend_chi(current_total - target_total, CHI_ASPECT_MIXED, FALSE)
	update_relevent_huds()

/datum/splat/kuei_jin/proc/preferred_gain_aspect()
	if(dharma?.chi_affinity)
		return dharma.chi_affinity
	return CHI_ASPECT_MIXED

/datum/splat/kuei_jin/proc/adjust_chi(amount, aspect = CHI_ASPECT_MIXED, sync = TRUE)
	if(!amount)
		return 0

	var/gained = 0
	if(amount > 0)
		gained = gain_chi(amount, aspect)
	else
		gained = -spend_chi(-amount, aspect, FALSE)

	if(sync)
		sync_bloodpool()
	apply_imbalance_effects()
	return gained

/datum/splat/kuei_jin/proc/gain_chi(amount, aspect = CHI_ASPECT_MIXED)
	var/remaining = amount
	switch(aspect)
		if(CHI_ASPECT_YIN)
			var/yin_gain = min(remaining, max_yin_chi - yin_chi)
			yin_chi += yin_gain
			remaining -= yin_gain
			var/yang_spill = min(remaining, max_yang_chi - yang_chi)
			yang_chi += yang_spill
			remaining -= yang_spill
		if(CHI_ASPECT_YANG)
			var/yang_gain = min(remaining, max_yang_chi - yang_chi)
			yang_chi += yang_gain
			remaining -= yang_gain
			var/yin_spill = min(remaining, max_yin_chi - yin_chi)
			yin_chi += yin_spill
			remaining -= yin_spill
		else
			while(remaining > 0 && (yin_chi < max_yin_chi || yang_chi < max_yang_chi))
				if(yin_chi <= yang_chi && yin_chi < max_yin_chi)
					yin_chi++
					remaining--
				else if(yang_chi < max_yang_chi)
					yang_chi++
					remaining--
				else if(yin_chi < max_yin_chi)
					yin_chi++
					remaining--
				else
					break
	return amount - remaining

/datum/splat/kuei_jin/proc/spend_chi(amount, aspect = CHI_ASPECT_MIXED, sync = TRUE)
	if(amount <= 0)
		return 0
	if(get_available_chi(aspect) < amount)
		return 0

	var/remaining = amount
	switch(aspect)
		if(CHI_ASPECT_YIN)
			var/yin_spend = min(remaining, yin_chi)
			yin_chi -= yin_spend
			remaining -= yin_spend
			var/yang_spend = min(remaining, yang_chi)
			yang_chi -= yang_spend
			remaining -= yang_spend
		if(CHI_ASPECT_YANG)
			var/yang_spend = min(remaining, yang_chi)
			yang_chi -= yang_spend
			remaining -= yang_spend
			var/yin_spend = min(remaining, yin_chi)
			yin_chi -= yin_spend
			remaining -= yin_spend
		else
			while(remaining > 0 && (yin_chi > 0 || yang_chi > 0))
				if(yin_chi >= yang_chi && yin_chi > 0)
					yin_chi--
					remaining--
				else if(yang_chi > 0)
					yang_chi--
					remaining--
				else if(yin_chi > 0)
					yin_chi--
					remaining--
				else
					break

	if(sync)
		sync_bloodpool()
	apply_imbalance_effects()
	if(get_total_chi() <= 0)
		owner?.trigger_po_frenzy(owner, "Empty Chi reserves")
	return amount - remaining

/datum/splat/kuei_jin/proc/get_available_chi(aspect = CHI_ASPECT_MIXED)
	switch(aspect)
		if(CHI_ASPECT_YIN)
			return yin_chi
		if(CHI_ASPECT_YANG)
			return yang_chi
	return get_total_chi()

/datum/splat/kuei_jin/proc/balance_chi()
	var/total = get_total_chi()
	yin_chi = round(total / 2)
	yang_chi = total - yin_chi
	yin_chi = clamp(yin_chi, 0, max_yin_chi)
	yang_chi = clamp(yang_chi, 0, max_yang_chi)
	sync_bloodpool()
	apply_imbalance_effects()

/datum/splat/kuei_jin/proc/apply_dharma_affinity()
	if(!dharma)
		return
	max_yin_chi = KUEI_JIN_MAX_CHI
	max_yang_chi = KUEI_JIN_MAX_CHI
	yin_chi = clamp(dharma.starting_yin, 0, max_yin_chi)
	yang_chi = clamp(dharma.starting_yang, 0, max_yang_chi)
	sync_bloodpool()
	apply_imbalance_effects()

/datum/splat/kuei_jin/proc/get_imbalance()
	if(yin_chi >= yang_chi + KUEI_JIN_IMBALANCE_THRESHOLD)
		return CHI_ASPECT_YIN
	if(yang_chi >= yin_chi + KUEI_JIN_IMBALANCE_THRESHOLD)
		return CHI_ASPECT_YANG
	return null

/datum/splat/kuei_jin/proc/apply_imbalance_effects()
	if(!owner)
		return

	var/new_imbalance = get_imbalance()
	if(new_imbalance == imbalance_state)
		return

	clear_imbalance_effects()
	imbalance_state = new_imbalance
	if(!imbalance_state)
		to_chat(owner, span_notice("Your Yin and Yang settle back toward balance."))
		return

	if(imbalance_state == CHI_ASPECT_YIN)
		owner.add_movespeed_modifier(/datum/movespeed_modifier/kuei_jin_yin)
		ADD_TRAIT(owner, TRAIT_PALE_AURA, KUEI_JIN_TRAIT)
		to_chat(owner, span_warning("Yin floods your veins. Your flesh grows cold and corpse-still."))
	else
		owner.add_movespeed_modifier(/datum/movespeed_modifier/kuei_jin_yang)
		ADD_TRAIT(owner, TRAIT_FRENETIC_AURA, KUEI_JIN_TRAIT)
		to_chat(owner, span_warning("Yang burns through you. Your pulse of stolen life becomes fever-hot."))

/datum/splat/kuei_jin/proc/clear_imbalance_effects()
	if(!owner)
		return
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/kuei_jin_yin)
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/kuei_jin_yang)
	REMOVE_TRAIT(owner, TRAIT_PALE_AURA, KUEI_JIN_TRAIT)
	REMOVE_TRAIT(owner, TRAIT_FRENETIC_AURA, KUEI_JIN_TRAIT)
	imbalance_state = null

/datum/movespeed_modifier/kuei_jin_yin
	multiplicative_slowdown = 0.25

/datum/movespeed_modifier/kuei_jin_yang
	multiplicative_slowdown = -0.15
