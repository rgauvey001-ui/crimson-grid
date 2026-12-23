/datum/subsplat/dharma/proc/virtue_text()
	return "Balance Hun and P'o, and keep Yin and Yang from devouring each other."

/datum/subsplat/dharma/proc/sin_text()
	return "Betraying the Dharma's road."

/datum/subsplat/dharma/devil_tiger/virtue_text()
	return "Punish the wicked, endure pain without becoming it, and keep the P'o as a blade rather than a master."

/datum/subsplat/dharma/devil_tiger/sin_text()
	return "Sparing a proven predator, cruelty without purpose, or letting terror become sport."

/datum/subsplat/dharma/song_of_the_shadow/virtue_text()
	return "Honor the dead, keep funerary duty, and accept that you are already gone."

/datum/subsplat/dharma/song_of_the_shadow/sin_text()
	return "Clinging to living vanity, desecrating a corpse without duty, or fleeing a grave that needed a witness."

/datum/subsplat/dharma/thousand_whispers/virtue_text()
	return "Wear many faces, gather secrets, and never let one mask become a prison."

/datum/subsplat/dharma/thousand_whispers/sin_text()
	return "Breaking a useful mask for spite, refusing a needed secret, or betraying a mortal tie that still teaches you."

/datum/subsplat/dharma/thrashing_dragon/virtue_text()
	return "Chase worthy struggle, keep moving, and spend Yang on life rather than stagnation."

/datum/subsplat/dharma/thrashing_dragon/sin_text()
	return "Cowardice before a worthy fight, rotting in safety, or wasting Yang on empty cruelty."

/datum/subsplat/dharma/resplendent_crane/virtue_text()
	return "Keep oaths, measure Chi, and repay every debt the night writes down."

/datum/subsplat/dharma/resplendent_crane/sin_text()
	return "Breaking a sworn word, leaving a debt unpaid, or letting Yin and Yang fall into open war."

/datum/splat/kuei_jin/proc/dharma_rank_title()
	switch(dharma_rank)
		if(1)
			return "Disciple"
		if(2)
			return "Disciple of the Second Breath"
		if(3)
			return "Jina of the Local Night"
		if(4)
			return "Mandarin-aspirant"
		if(5)
			return "Ancestor-in-Waiting"
	return "Unranked Dead"

/datum/splat/kuei_jin/proc/adjust_dharma_standing(amount, reason)
	if(!amount)
		return
	dharma_standing = clamp(dharma_standing + amount, 0, DHARMA_STANDING_MAX)
	if(owner && reason)
		if(amount > 0)
			to_chat(owner, span_nicegreen("Dharma standing rises to [dharma_standing]: [reason]"))
		else
			to_chat(owner, span_warning("Dharma standing falls to [dharma_standing]: [reason]"))

/datum/splat/kuei_jin/proc/record_dharma_sin(reason, standing_cost = 8)
	if(!reason)
		reason = dharma?.sin_text() || "A lapse of Dharma"
	dharma_sins += reason
	adjust_dharma_standing(-standing_cost, reason)
	adjust_po(1)
	adjust_court_standing(-1, "The wu hears of a Dharma lapse.")
	if(owner)
		SEND_SIGNAL(owner, COMSIG_PATH_HIT, -1, 0, FALSE, 6)

/datum/splat/kuei_jin/proc/record_dharma_virtue(reason, standing_gain = 6)
	if(!reason)
		reason = dharma?.virtue_text() || "A step on the Dharma"
	adjust_dharma_standing(standing_gain, reason)
	calm_po(1)
	adjust_court_standing(1, "The court notices a kept virtue.")

/datum/splat/kuei_jin/proc/can_advance_dharma()
	if(dharma_rank >= DHARMA_RANK_MAX)
		return FALSE
	var/needed_standing = dharma_rank * 15
	var/needed_morality = 3 + dharma_rank
	if(dharma_standing < needed_standing)
		return FALSE
	if(owner && owner.st_get_stat(STAT_MORALITY) < needed_morality)
		return FALSE
	return TRUE

/datum/splat/kuei_jin/proc/seek_dharma_advancement()
	if(!owner)
		return FALSE
	if(dharma_rank >= DHARMA_RANK_MAX)
		to_chat(owner, span_notice("You already stand at [dharma_rank_title()]. Further enlightenment is a longer road than one night."))
		return FALSE
	var/needed_standing = dharma_rank * 15
	var/needed_morality = 3 + dharma_rank
	if(!can_advance_dharma())
		to_chat(owner, span_warning("The Dharma does not open. Need standing [needed_standing] (you have [dharma_standing]) and Dharma [needed_morality] (you have [owner.st_get_stat(STAT_MORALITY)])."))
		to_chat(owner, span_notice("Virtues: [dharma?.virtue_text()]"))
		to_chat(owner, span_notice("Sins: [dharma?.sin_text()]"))
		return FALSE
	if(!do_after(owner, 8 SECONDS, target = owner, timed_action_flags = IGNORE_HELD_ITEM))
		to_chat(owner, span_warning("The meditation breaks. The P'o is pleased."))
		return FALSE
	dharma_rank++
	apply_dharma_rank_reward()
	to_chat(owner, span_boldnicegreen("DHARMA ADVANCES: [dharma_rank_title()]"))
	return TRUE

/datum/splat/kuei_jin/proc/apply_dharma_rank_reward()
	if(!owner)
		return
	switch(dharma_rank)
		if(2)
			hun_rating = clamp(hun_rating + 1, 1, 10)
			calm_po(1)
			to_chat(owner, span_nicegreen("Reward: the Hun sits heavier. Hun [hun_rating]."))
		if(3)
			max_yin_chi = min(max_yin_chi + 1, KUEI_JIN_MAX_CHI + 2)
			max_yang_chi = min(max_yang_chi + 1, KUEI_JIN_MAX_CHI + 2)
			adjust_chi(1, CHI_ASPECT_MIXED)
			to_chat(owner, span_nicegreen("Reward: your Chi wells deepen. Yin [yin_chi]/[max_yin_chi], Yang [yang_chi]/[max_yang_chi]."))
		if(4)
			var/reward_art = /datum/discipline/kuei_jin/equilibrium
			if(length(dharma?.dharma_disciplines))
				reward_art = dharma.dharma_disciplines[1]
			var/current = get_discipline_dots(reward_art)
			if(current <= 0)
				owner.give_st_power(reward_art, 1)
			else if(current < 3)
				owner.change_st_power_level(reward_art, current + 1)
			to_chat(owner, span_nicegreen("Reward: a Dharma art deepens in your stolen flesh."))
		if(5)
			calm_po(2)
			adjust_court_standing(5, "A higher Dharma is a louder name.")
			to_chat(owner, span_nicegreen("Reward: the P'o kneels, and the court remembers your wu."))
	sync_bloodpool()

/datum/splat/kuei_jin/proc/show_dharma_path()
	if(!owner)
		return
	to_chat(owner, span_boldnotice("[dharma?.name || "No Dharma"] - [dharma_rank_title()]"))
	to_chat(owner, span_notice("Rank [dharma_rank]/[DHARMA_RANK_MAX] | Standing [dharma_standing]/[DHARMA_STANDING_MAX] | Dharma [owner.st_get_stat(STAT_MORALITY)]"))
	to_chat(owner, span_notice("Virtues: [dharma?.virtue_text()]"))
	to_chat(owner, span_notice("Sins: [dharma?.sin_text()]"))
	if(length(dharma_sins))
		to_chat(owner, span_warning("Recorded lapses: [dharma_sins.Join("; ")]"))
	if(dharma_rank < DHARMA_RANK_MAX)
		to_chat(owner, span_notice("Next rank asks for standing [dharma_rank * 15] and Dharma [3 + dharma_rank]. Use Seek Dharma when ready."))

/mob/living/carbon/human/proc/kuei_jin_dharma_path()
	set name = "Dharma Path"
	set category = "Kuei-Jin"
	set desc = "Review Dharma rank, virtues, sins, and standing."

	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(src)
	if(!kuei_jin)
		return
	kuei_jin.show_dharma_path()

/mob/living/carbon/human/proc/kuei_jin_seek_dharma()
	set name = "Seek Dharma"
	set category = "Kuei-Jin"
	set desc = "Meditate toward the next Dharma rank if your standing and virtues allow it."

	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(src)
	if(!kuei_jin)
		return
	kuei_jin.seek_dharma_advancement()
