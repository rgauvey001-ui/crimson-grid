/datum/splat/kuei_jin
	name = "Kuei-Jin"
	desc = "Wan Kuei who clawed their way back from Yomi. They cultivate Dharma, balance Yin and Yang Chi, and struggle against the P'o."
	id = SPLAT_KUEIJIN

	splat_priority = SPLAT_PRIO_KUEIJIN
	power_type = /datum/discipline

	splat_traits = list(
		TRAIT_LIMBATTACHMENT,
		TRAIT_NOHUNGER,
		TRAIT_NOBREATH,
		TRAIT_NOCRITDAMAGE,
		TRAIT_LIVERLESS_METABOLISM,
		TRAIT_RADIMMUNE,
		TRAIT_CAN_ENTER_TORPOR,
		TRAIT_DHARMA,
		TRAIT_KUEI_JIN,
		TRAIT_UNAGING,
		TRAIT_DRINKS_BLOOD,
		TRAIT_SCARRING_RESISTANT,
		TRAIT_NODROWN,
		TRAIT_NO_OXYLOSS_PASSOUT,
	)
	splat_actions = list(
		/datum/action/cooldown/kuei_jin_feed,
		/datum/action/cooldown/kuei_jin_meditate,
		/datum/action/cooldown/kuei_jin_hun,
	)
	splat_biotypes = MOB_UNDEAD
	tooth_fingerprint = TRUE
	can_frenzy = TRUE

	incompatible_splats = list(
		/datum/splat/vampire/kindred,
		/datum/splat/vampire/ghoul,
		/datum/splat/werewolf,
	)

	/// Yin Chi, the cold breath of death and stillness
	var/yin_chi = KUEI_JIN_STARTING_CHI
	/// Yang Chi, the hot breath of life and motion
	var/yang_chi = KUEI_JIN_STARTING_CHI
	var/max_yin_chi = KUEI_JIN_MAX_CHI
	var/max_yang_chi = KUEI_JIN_MAX_CHI
	/// Current Dharma singleton
	var/datum/subsplat/dharma/dharma
	/// Hun rating, the higher soul
	var/hun_rating = 5
	/// P'o rating, the demon soul
	var/po_rating = 4
	/// Current Yin or Yang imbalance, or null if balanced
	var/imbalance_state
	/// Court affiliation id
	var/court_id
	/// Display name of the sworn court
	var/court_name
	/// Small wu / group identity
	var/wu_name
	/// Standing with the sworn court
	var/court_standing = 0
	/// Dharma enlightenment rank, 1-5 for this chronicle
	var/dharma_rank = 1
	/// Accumulated Dharma standing used for rank advancement
	var/dharma_standing = 0
	/// Recorded Dharma lapses
	var/list/dharma_sins = list()
	/// TRUE after the first court/wu prompt
	var/court_prompted = FALSE

	COOLDOWN_DECLARE(torpor_timer)
	COOLDOWN_DECLARE(po_check_cooldown)
	COOLDOWN_DECLARE(passive_chi_drain_cooldown)

/datum/splat/kuei_jin/on_gain()
	if(!isdummy(owner))
		GLOB.kuei_jin_list |= owner

	owner.give_st_power(/datum/discipline/kuei_jin/chi_mend, 1)

	RegisterSignal(owner, COMSIG_MOB_STATCHANGE, PROC_REF(handle_enter_critical_condition))
	RegisterSignal(owner, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS, PROC_REF(damage_resistance))
	RegisterSignal(owner, COMSIG_HUMAN_ON_HANDLE_BLOOD, PROC_REF(kuei_jin_blood))
	RegisterSignal(owner, COMSIG_PATH_HIT, PROC_REF(adjust_dharma))
	RegisterSignal(owner, COMSIG_LIVING_DEATH, PROC_REF(on_kuei_jin_death))
	RegisterSignal(owner, COMSIG_CARBON_LOSE_ORGAN, PROC_REF(handle_lose_organ))
	RegisterSignal(owner, COMSIG_MOB_LOGIN, PROC_REF(on_kuei_jin_login))

	owner.set_blood_type(/datum/blood_type/kindred)
	owner.dna.species.bodytemp_normal = T0C + 10
	owner.dna.species.bodytemp_heat_damage_limit = (T20C + 40)
	owner.dna.species.bodytemp_cold_damage_limit = (T20C - 50)
	MODIFY_PHYSIOLOGY(owner, PHYS_COEFF_HEAT, 1.5)
	MODIFY_PHYSIOLOGY(owner, PHYS_COEFF_COLD, 0.25)

	if(!dharma)
		set_default_dharma()
	else
		apply_dharma_affinity()

	sync_bloodpool()
	if(!isdummy(owner))
		grant_kuei_jin_verbs()
		if(!court_prompted)
			court_prompted = TRUE
			INVOKE_ASYNC(src, PROC_REF(prompt_court_and_wu))

/datum/splat/kuei_jin/proc/set_default_dharma()
	owner.set_dharma("Resplendent Crane", !isdummy(owner))

/datum/splat/kuei_jin/on_lose()
	dharma?.on_lose(owner)
	dharma = null

	UnregisterSignal(owner, list(
		COMSIG_MOB_STATCHANGE,
		COMSIG_MOB_APPLY_DAMAGE_MODIFIERS,
		COMSIG_HUMAN_ON_HANDLE_BLOOD,
		COMSIG_PATH_HIT,
		COMSIG_LIVING_DEATH,
		COMSIG_CARBON_LOSE_ORGAN,
		COMSIG_MOB_LOGIN,
	))
	remove_kuei_jin_verbs()

	clear_imbalance_effects()
	owner.set_blood_type()
	owner.dna.species.bodytemp_normal = initial(owner.dna.species.bodytemp_normal)
	owner.dna.species.bodytemp_heat_damage_limit = initial(owner.dna.species.bodytemp_heat_damage_limit)
	owner.dna.species.bodytemp_cold_damage_limit = initial(owner.dna.species.bodytemp_cold_damage_limit)
	MODIFY_PHYSIOLOGY(owner, PHYS_COEFF_HEAT, 1 / 1.5)
	MODIFY_PHYSIOLOGY(owner, PHYS_COEFF_COLD, 4)
	owner.maxbloodpool = initial(owner.maxbloodpool)
	owner.bloodpool = initial(owner.bloodpool)

/datum/splat/kuei_jin/on_lose_or_destroy()
	if(isdummy(owner))
		return
	GLOB.kuei_jin_list -= owner

/datum/splat/kuei_jin/splat_life(seconds_per_tick)
	if(COOLDOWN_FINISHED(src, passive_chi_drain_cooldown))
		if(get_total_chi() > 0)
			spend_chi(1, CHI_ASPECT_MIXED)
		COOLDOWN_START(src, passive_chi_drain_cooldown, 8 MINUTES)

	if(COOLDOWN_FINISHED(src, po_check_cooldown))
		var/list/seen = view(DEFAULT_SIGHT_DISTANCE, owner)
		var/atom/nearby_fire = get_closest_atom(/atom, owner.get_fire_frenzy_targets(seen), owner)
		if(nearby_fire)
			owner.trigger_po_frenzy(nearby_fire, "Fire")
		else if(get_total_chi() <= 2)
			owner.trigger_po_frenzy(owner, "Starved Chi")
		COOLDOWN_START(src, po_check_cooldown, 1 SCENES)

	if(HAS_TRAIT(owner, TRAIT_MASQUERADE_VIOLATING_FACE) && !(owner.obscured_slots & HIDEFACE))
		SEND_SIGNAL(owner, COMSIG_MASQUERADE_VIOLATION)
	if(HAS_TRAIT(owner, TRAIT_MASQUERADE_VIOLATING_EYES) && !owner.is_eyes_covered())
		SEND_SIGNAL(owner, COMSIG_MASQUERADE_VIOLATION)

/datum/splat/kuei_jin/proc/get_discipline_power(datum/discipline_power/discipline_power_type)
	RETURN_TYPE(/datum/discipline_power)
	return get_discipline(discipline_power_type::discipline)?.get_power(discipline_power_type)

/datum/splat/kuei_jin/get_discipline(discipline_type)
	RETURN_TYPE(/datum/discipline)
	return get_power(discipline_type)?.discipline

/datum/splat/kuei_jin/get_discipline_dots(discipline_type)
	var/datum/discipline/discipline = get_discipline(discipline_type)
	if(!discipline)
		return 0
	return discipline.level

/datum/splat/kuei_jin/get_power(power_type)
	RETURN_TYPE(/datum/action/discipline)

	for(var/datum/action/discipline/found_action as anything in powers)
		if(!istype(found_action.discipline, power_type))
			continue
		return found_action

/datum/splat/kuei_jin/add_power(power_type, level)
	if(get_power(power_type))
		return FALSE
	var/datum/discipline/new_discipline = new power_type(level)
	var/datum/action/discipline/adding_action = new new_discipline.action_type(owner, new_discipline)
	adding_action.Grant(owner)
	LAZYADD(powers, adding_action)
	return TRUE

/datum/splat/kuei_jin/remove_power(power_type)
	var/datum/action/discipline/found_action = get_power(power_type)
	if(!found_action)
		return FALSE
	LAZYREMOVE(powers, found_action)
	qdel(found_action)
	return TRUE

/datum/splat/kuei_jin/change_power_level(power_type, new_level)
	var/datum/action/discipline/found_action = get_power(power_type)
	if(!found_action)
		return FALSE
	found_action.discipline.set_level(new_level)
	found_action.refresh_power_display()
	return TRUE

/datum/splat/kuei_jin/get_selected_power()
	RETURN_TYPE(/datum/action/discipline)
	return selected_power

/datum/splat/kuei_jin/set_selected_power(slot)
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

/datum/splat/kuei_jin/proc/damage_resistance(datum/source, list/damage_mods, damage_amount, damagetype, def_zone, sharpness, attack_direction, obj/item/attacking_item)
	SIGNAL_HANDLER

	if((damagetype == BRUTE) && (sharpness != SHARP_EDGED))
		damage_mods += 0.5
	if(imbalance_state == CHI_ASPECT_YIN && damagetype == BURN)
		damage_mods += 1.25
	if(imbalance_state == CHI_ASPECT_YANG && damagetype == BRUTE)
		damage_mods += 0.85

/datum/splat/kuei_jin/proc/handle_enter_critical_condition(mob/living/carbon/human/source, new_stat, old_stat)
	SIGNAL_HANDLER
	if(new_stat < SOFT_CRIT)
		return
	to_chat(source, span_warning("Your corpse-body falters. You can feel Yomi pulling you toward torpor..."))
	addtimer(CALLBACK(src, PROC_REF(slip_into_torpor), source), 2 MINUTES)

/datum/splat/kuei_jin/proc/slip_into_torpor(mob/living/carbon/human/kuei_jin)
	if(!kuei_jin || (kuei_jin.stat == DEAD))
		return
	if(!IS_UNCONSCIOUS_OR_CRIT(kuei_jin))
		return
	kuei_jin.torpor(DAMAGE_TRAIT)

/datum/splat/kuei_jin/proc/kuei_jin_blood(mob/living/carbon/human/kuei_jin, seconds_per_tick, times_fired)
	SIGNAL_HANDLER
	if(kuei_jin.stat == DEAD)
		return HANDLE_BLOOD_HANDLED
	return HANDLE_BLOOD_NO_NUTRITION_DRAIN|HANDLE_BLOOD_NO_OXYLOSS

/datum/splat/kuei_jin/proc/handle_lose_organ(mob/living/carbon/human/source, obj/item/organ/organ)
	SIGNAL_HANDLER
	if(!istype(organ, /obj/item/organ/heart))
		return
	if(isdummy(source))
		return
	addtimer(CALLBACK(src, PROC_REF(lose_heart), source, organ), 0.5 SECONDS)

/datum/splat/kuei_jin/proc/lose_heart(mob/living/carbon/human/source, obj/item/organ/heart/heart)
	if(source.get_organ_by_type(/obj/item/organ/heart))
		return
	source.death()

/datum/splat/kuei_jin/proc/on_kuei_jin_death(mob/living/carbon/human/kuei_jin, gibbed)
	SIGNAL_HANDLER
	if(gibbed)
		return
	kuei_jin.ghost()
	ADD_TRAIT(kuei_jin, TRAIT_DECOMPOSED, id)

/datum/splat/kuei_jin/proc/adjust_dharma(mob/living/carbon/human/kuei_jin, value, limit, forced, difficulty = 6)
	SIGNAL_HANDLER

	var/new_score
	var/score_change
	if(value > 0)
		new_score = clamp(kuei_jin.st_get_stat(STAT_MORALITY) + value, 0, limit)
		score_change = new_score - kuei_jin.st_get_stat(STAT_MORALITY)
		if(score_change <= 0)
			return
	else if(value < 0)
		new_score = clamp(kuei_jin.st_get_stat(STAT_MORALITY) + value, limit, 10)
		score_change = new_score - kuei_jin.st_get_stat(STAT_MORALITY)
		if(score_change >= 0)
			return
	else
		return

	if(score_change < 0 && !forced)
		var/datum/storyteller_roll/degeneration_roll = new()
		degeneration_roll.applicable_stats = list(STAT_CONVICTION)
		degeneration_roll.difficulty = difficulty
		degeneration_roll.roll_output_type = ROLL_FLAG_ROLLER|ROLL_FLAG_ADMIN
		if(degeneration_roll.st_roll(kuei_jin) == ROLL_SUCCESS)
			to_chat(kuei_jin, span_green("Your Dharma holds. The P'o does not claim this failure."))
			return
		adjust_po(1)

	kuei_jin.st_set_stat(STAT_MORALITY, kuei_jin.st_get_stat(STAT_MORALITY) + score_change)
	if(score_change > 0)
		calm_po(1)
		adjust_dharma_standing(4, "The Dharma itself approved.")
		to_chat(kuei_jin, span_boldnicegreen("DHARMA INCREASED!"))
	else
		adjust_dharma_standing(-6, "The Dharma recoiled.")
		to_chat(kuei_jin, span_userdanger(span_bold("DHARMA DECREASED!")))
		if(kuei_jin.st_get_stat(STAT_MORALITY) <= 2)
			kuei_jin.trigger_po_frenzy(kuei_jin, "A broken Dharma")
