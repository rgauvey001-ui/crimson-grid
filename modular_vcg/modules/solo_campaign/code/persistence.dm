/// Story-flag backend that writes Fog Ledger progress into the solo campaign save.
/datum/story_flag_backend/solo_campaign
	var/loading = FALSE

/datum/story_flag_backend/solo_campaign/proc/record_for_ckey(ckey)
	if(!ckey || !SSsolo_campaign)
		return null
	var/mob/living/carbon/human/user = solo_campaign_human_for_ckey(ckey)
	if(user)
		return SSsolo_campaign.load_record(user)
	var/slot = SSsolo_campaign.active_slots[ckey] || 1
	return SSsolo_campaign.records["[ckey]:[slot]"]

/datum/story_flag_backend/solo_campaign/read_flags(ckey)
	if(loading)
		return list()
	var/datum/solo_campaign_record/record = record_for_ckey(ckey)
	if(!record)
		return list()
	return islist(record.story_flags) ? record.story_flags.Copy() : list()

/datum/story_flag_backend/solo_campaign/write_flags(ckey, list/flags)
	if(loading || !ckey || !islist(flags))
		return FALSE
	var/datum/solo_campaign_record/record = record_for_ckey(ckey)
	if(!record)
		return FALSE
	record.story_flags = flags.Copy()
	record.mark_dirty()
	SSsolo_campaign.save_record(record)
	return TRUE

/proc/solo_campaign_human_for_ckey(ckey)
	if(!ckey)
		return null
	for(var/mob/living/carbon/human/player as anything in GLOB.player_list)
		if(player.ckey == ckey)
			return player
	return null

/datum/controller/subsystem/solo_campaign/proc/bind_story_backend()
	if(!GLOB.story_flag_store)
		return
	if(!story_backend)
		story_backend = new()
	GLOB.story_flag_store.bind_backend(story_backend)

/datum/controller/subsystem/solo_campaign/proc/apply_loaded_world_state(datum/solo_campaign_record/record)
	if(!record)
		return
	active_slots[record.ckey] = record.slot
	if(story_backend)
		story_backend.loading = TRUE
	if(GLOB.story_flag_store)
		GLOB.story_flag_store.import_flags(record.ckey, record.story_flags || list(), FALSE)
	if(story_backend)
		story_backend.loading = FALSE
	if(SScitynight && SScitynight.initialized_night && length(record.city_state) && !record.city_state_applied)
		SScitynight.import_campaign_state(record.city_state)
		record.city_state_applied = TRUE
	var/mob/living/carbon/human/user = record.owner()
	if(istype(user))
		apply_mage_state(user, record)

/datum/controller/subsystem/solo_campaign/proc/restore_loaded_city_state()
	if(!SScitynight?.initialized_night)
		return
	for(var/cache_key in records)
		var/datum/solo_campaign_record/record = records[cache_key]
		if(!record?.loaded || record.city_state_applied || !length(record.city_state))
			continue
		SScitynight.import_campaign_state(record.city_state)
		record.city_state_applied = TRUE

/datum/controller/subsystem/solo_campaign/proc/snapshot_integrated_state(datum/solo_campaign_record/record)
	if(!record)
		return
	if(SScitynight?.initialized_night)
		record.city_state = SScitynight.export_campaign_state()
	if(GLOB.story_flag_store && record.ckey)
		record.story_flags = GLOB.story_flag_store.export_flags(record.ckey)
	var/mob/living/carbon/human/user = record.owner()
	if(istype(user))
		snapshot_mage_state(user, record)

/datum/controller/subsystem/solo_campaign/proc/snapshot_mage_state(mob/living/carbon/human/user, datum/solo_campaign_record/record)
	var/datum/splat/mage/mage = get_mage_splat(user)
	if(!mage || !record)
		return
	record.mage_state = list(
		"quintessence" = mage.quintessence,
		"paradox" = mage.paradox,
	)

/datum/controller/subsystem/solo_campaign/proc/apply_mage_state(mob/living/carbon/human/user, datum/solo_campaign_record/record)
	var/datum/splat/mage/mage = get_mage_splat(user)
	if(!mage || !record || !length(record.mage_state))
		return
	if(!isnull(record.mage_state["quintessence"]))
		mage.quintessence = clamp(solo_campaign_sanitize_number(record.mage_state["quintessence"], mage.quintessence), 0, mage.max_quintessence)
	if(!isnull(record.mage_state["paradox"]))
		mage.paradox = max(0, solo_campaign_sanitize_number(record.mage_state["paradox"], mage.paradox))
	mage.sync_quintessence_hud()
	mage.update_relevent_huds()

/datum/controller/subsystem/solo_campaign/proc/persist_contract_completion(mob/living/carbon/human/hunter, datum/single_player_contract/contract, paid_cash)
	if(!solo_campaign_enabled() || !hunter || !contract)
		return
	var/datum/solo_campaign_record/record = solo_campaign_get(hunter)
	if(!record)
		return
	record.adjust_cash(paid_cash)
	record.adjust_reputation(SOLO_CAMPAIGN_FACTION_FIXER, contract.reward_reputation)
	record.adjust_reputation(SOLO_CAMPAIGN_FACTION_STREET, 1)
	record.add_xp(12 + contract.reward_reputation * 6, contract.title)
	if(!(contract.title in record.completed_contracts))
		record.completed_contracts += contract.title
	record.set_flag("last_contract", contract.title)
	record.set_flag("contracts_completed_count", length(record.completed_contracts))
	SEND_SIGNAL(record, COMSIG_SOLO_CAMPAIGN_CONTRACT_COMPLETED, contract.title, paid_cash, contract.reward_reputation)
	SEND_SIGNAL(SSdcs, COMSIG_SOLO_CAMPAIGN_CONTRACT_COMPLETED, hunter, contract.title, paid_cash, contract.reward_reputation)
	save_record(record, TRUE)
