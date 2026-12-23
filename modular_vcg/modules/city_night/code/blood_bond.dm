/datum/controller/subsystem/citynight/proc/on_vitae_drunk(mob/living/carbon/human/npc/drinker, mob/living/carbon/human/regnant)
	if(!city_night_mode() || !istype(drinker) || !istype(regnant) || !regnant.ckey)
		return
	var/datum/city_night_memory/memory = get_memory(drinker)
	if(memory.bond_regnant_ckey && memory.bond_regnant_ckey != regnant.ckey)
		memory.remember(CITY_NIGHT_MEMORY_THREATENED, "Someone else's blood is already in me.", 1)
		to_chat(regnant, span_warning("[drinker.real_name] already carries another Kindred's bond."))
		return
	memory.bond_regnant_ckey = regnant.ckey
	memory.bond_stage = min(CITY_NIGHT_BOND_FULL, memory.bond_stage + 1)
	memory.remember(CITY_NIGHT_MEMORY_BONDED, "I drank [regnant.real_name]'s blood.", memory.bond_stage)
	adjust_faction_reputation(regnant, CITY_NIGHT_FACTION_INDEPENDENT, 0)
	switch(memory.bond_stage)
		if(CITY_NIGHT_BOND_FIRST)
			to_chat(regnant, span_notice("[drinker.real_name] swallows your vitae. A first-stage bond: fascination, not yet chains."))
			drinker.realistic_say("That... I shouldn't want more of that.")
		if(CITY_NIGHT_BOND_SECOND)
			to_chat(regnant, span_notice("[drinker.real_name] is in the second stage. Loyalty is becoming a habit."))
			drinker.realistic_say("If you need a door opened, ask.")
		if(CITY_NIGHT_BOND_FULL)
			to_chat(regnant, span_boldnotice("[drinker.real_name] is fully bound. They will lie for you, hide you, and bleed for you."))
			drinker.realistic_say("Tell me what you need. I'll make it true.")
			memory.disposition = max(memory.disposition, 60)

/datum/controller/subsystem/citynight/proc/npc_is_bound_to(mob/living/carbon/human/npc/subject, mob/living/carbon/human/player)
	if(!istype(subject) || !player?.ckey)
		return FALSE
	var/datum/city_night_memory/memory = get_memory(subject)
	return memory.bond_stage >= CITY_NIGHT_BOND_FULL && memory.bond_regnant_ckey == player.ckey

/datum/controller/subsystem/citynight/proc/bond_stage_of(mob/living/carbon/human/npc/subject)
	return get_memory(subject)?.bond_stage || 0
