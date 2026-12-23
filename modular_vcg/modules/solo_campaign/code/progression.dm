/datum/controller/subsystem/solo_campaign/proc/grant_login_kit(mob/living/carbon/human/user)
	var/datum/solo_campaign_record/record = load_record(user)
	if(!record)
		return
	if(record.get_flag("login_kit_[GLOB.round_id]"))
		return
	record.set_flag("login_kit_[GLOB.round_id]", TRUE)

	if(record.cash > 0)
		single_player_give_item(user, new /obj/item/stack/dollar(user, record.cash))
		to_chat(user, span_notice("Campaign wallet restored: $[record.cash]."))

	for(var/list/gear_entry as anything in record.key_gear)
		if(!islist(gear_entry))
			continue
		var/gear_path = text2path(gear_entry["type"])
		if(!ispath(gear_path, /obj/item))
			continue
		var/already = FALSE
		for(var/obj/item/held in user.get_all_contents())
			if(held.type == gear_path)
				already = TRUE
				break
		if(already)
			continue
		var/obj/item/restored = new gear_path(user)
		if(gear_entry["name"])
			restored.name = gear_entry["name"]
		single_player_give_item(user, restored)

	if(SSsingleplayer)
		SSsingleplayer.reputation[user.ckey] = record.get_reputation(SOLO_CAMPAIGN_FACTION_FIXER)

	to_chat(user, span_boldnotice("Solo campaign loaded. Level [record.level], [record.unspent_xp] unspent XP, [length(record.completed_contracts)] contracts finished."))
	to_chat(user, span_notice("Use Campaign Ledger for havens, ghouls, herd, perks, and a campaign wipe."))
	save_record(record)

/datum/controller/subsystem/solo_campaign/proc/snapshot_live_state(datum/solo_campaign_record/record)
	if(!record)
		return
	var/mob/living/carbon/human/user = record.owner()
	if(istype(user))
		record.character_name = user.real_name || record.character_name
		record.key_gear = list()
		for(var/obj/item/gear in user.get_all_contents())
			if(!solo_campaign_is_key_gear(gear))
				continue
			record.key_gear += list(list("type" = "[gear.type]", "name" = gear.name))
			if(length(record.key_gear) >= 16)
				break
		if(SSsingleplayer)
			record.reputation[SOLO_CAMPAIGN_FACTION_FIXER] = SSsingleplayer.get_reputation(user)

	snapshot_havens(record)
	snapshot_ghouls(record)
	snapshot_herd(record)
	snapshot_integrated_state(record)
	record.mark_dirty()

/datum/controller/subsystem/solo_campaign/proc/try_buy_perk(mob/living/carbon/human/user, perk_id)
	var/datum/solo_campaign_record/record = load_record(user)
	if(!record)
		return
	if(perk_id in record.perks)
		to_chat(user, span_warning("You already carry that lesson."))
		return
	var/cost = solo_campaign_perk_cost(perk_id)
	if(record.unspent_xp < cost)
		to_chat(user, span_warning("You need [cost] unspent campaign XP."))
		return
	record.unspent_xp -= cost
	record.perks += perk_id
	record.mark_dirty()
	save_record(record, TRUE)
	to_chat(user, span_greenannounce("Perk learned: [solo_campaign_perk_name(perk_id)]."))

/proc/solo_campaign_perk_cost(perk_id)
	switch(perk_id)
		if(SOLO_CAMPAIGN_PERK_STREETWISE)
			return 30
		if(SOLO_CAMPAIGN_PERK_HAVEN_LORD)
			return 35
		if(SOLO_CAMPAIGN_PERK_DOMITOR)
			return 40
		if(SOLO_CAMPAIGN_PERK_HERDMASTER)
			return 40
		if(SOLO_CAMPAIGN_PERK_NIGHT_SCHOLAR)
			return 25
		if(SOLO_CAMPAIGN_PERK_IRON_COFFIN)
			return 30
	return 50

/proc/solo_campaign_perk_name(perk_id)
	switch(perk_id)
		if(SOLO_CAMPAIGN_PERK_STREETWISE)
			return "Streetwise"
		if(SOLO_CAMPAIGN_PERK_HAVEN_LORD)
			return "Haven Lord"
		if(SOLO_CAMPAIGN_PERK_DOMITOR)
			return "Domitor"
		if(SOLO_CAMPAIGN_PERK_HERDMASTER)
			return "Herdmaster"
		if(SOLO_CAMPAIGN_PERK_NIGHT_SCHOLAR)
			return "Night Scholar"
		if(SOLO_CAMPAIGN_PERK_IRON_COFFIN)
			return "Iron Coffin"
	return perk_id

/proc/solo_campaign_perk_desc(perk_id)
	switch(perk_id)
		if(SOLO_CAMPAIGN_PERK_STREETWISE)
			return "Night Contract cash payouts are richer."
		if(SOLO_CAMPAIGN_PERK_HAVEN_LORD)
			return "Haven claims and upgrades cost less."
		if(SOLO_CAMPAIGN_PERK_DOMITOR)
			return "Keep one extra ghoul retainer."
		if(SOLO_CAMPAIGN_PERK_HERDMASTER)
			return "Keep two extra herd vessels."
		if(SOLO_CAMPAIGN_PERK_NIGHT_SCHOLAR)
			return "Gain more campaign XP from night work."
		if(SOLO_CAMPAIGN_PERK_IRON_COFFIN)
			return "Haven rest heals more and quiets the Beast faster."
	return "A hard-earned night lesson."
