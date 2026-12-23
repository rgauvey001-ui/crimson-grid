/// Builds the save path for a ckey and character slot.
/proc/solo_campaign_save_path(owner_ckey, slot)
	if(!owner_ckey)
		return null
	slot = max(1, slot || 1)
	return "[SOLO_CAMPAIGN_SAVE_DIR]/[owner_ckey]_slot[slot].json"

/proc/solo_campaign_backup_path(owner_ckey, slot)
	var/path = solo_campaign_save_path(owner_ckey, slot)
	if(!path)
		return null
	return "[path].bak"

/proc/solo_campaign_sanitize_number(value, fallback = 0)
	if(isnum(value))
		return value
	if(istext(value))
		var/parsed = text2num(value)
		if(!isnull(parsed))
			return parsed
	return fallback

/// Migrates older save dictionaries up to SOLO_CAMPAIGN_SAVE_VERSION.
/proc/solo_campaign_migrate(list/data)
	if(!islist(data))
		return null
	var/version = solo_campaign_sanitize_number(data["version"], 0)
	if(version <= 0)
		data["version"] = 1
		version = 1
	if(version > SOLO_CAMPAIGN_SAVE_VERSION)
		log_game("Solo campaign save version [version] is newer than supported [SOLO_CAMPAIGN_SAVE_VERSION]. Loading anyway.")
	if(version < 1)
		data["version"] = 1
		version = 1
	if(version < 2)
		if(!islist(data["city_state"]))
			data["city_state"] = list()
		if(!islist(data["story_flags"]))
			data["story_flags"] = list()
		if(!islist(data["mage_state"]))
			data["mage_state"] = list()
		data["version"] = 2
		version = 2
	data["version"] = SOLO_CAMPAIGN_SAVE_VERSION
	return data

/proc/solo_campaign_read_file(path)
	if(!path || !fexists(path))
		return null
	var/raw = file2text(path)
	if(!raw)
		return null
	return safe_json_decode(raw)

/proc/solo_campaign_write_file(path, list/data)
	if(!path || !islist(data))
		return FALSE
	var/encoded = json_encode(data, JSON_PRETTY_PRINT)
	if(!encoded)
		return FALSE
	if(fexists(path))
		var/backup = "[path].bak"
		rustg_file_write(file2text(path), backup)
	rustg_file_write(encoded, path)
	if(isnull(safe_json_decode(file2text(path))))
		log_game("Solo campaign save wrote invalid JSON to [path]. Backup preserved.")
		return FALSE
	if(fexists("[path].bak") && !isnull(safe_json_decode(file2text(path))))
		fdel("[path].bak")
	return TRUE

/datum/controller/subsystem/solo_campaign/proc/load_record(mob/living/carbon/human/user)
	if(!istype(user) || !user.ckey)
		return null
	var/slot = solo_campaign_slot_for(user)
	var/cache_key = "[user.ckey]:[slot]"
	var/datum/solo_campaign_record/record = records[cache_key]
	if(record?.loaded)
		record.bind_owner(user)
		apply_mage_state(user, record)
		return record

	record = new(user.ckey, slot)
	record.bind_owner(user)
	var/path = solo_campaign_save_path(user.ckey, slot)
	var/list/data = solo_campaign_read_file(path)
	if(!data)
		data = solo_campaign_read_file(solo_campaign_backup_path(user.ckey, slot))
		if(data)
			log_game("Solo campaign restored [user.ckey] slot [slot] from backup.")
	if(data)
		data = solo_campaign_migrate(data)
		record.from_list(data)
	else
		record.loaded = TRUE
		record.cash = 80
		record.set_flag("campaign_started", TRUE)
	records[cache_key] = record
	apply_loaded_world_state(record)
	SEND_SIGNAL(record, COMSIG_SOLO_CAMPAIGN_LOADED, record, user)
	SEND_SIGNAL(SSdcs, COMSIG_SOLO_CAMPAIGN_LOADED, record, user)
	return record

/datum/controller/subsystem/solo_campaign/proc/save_record(datum/solo_campaign_record/record, force = FALSE)
	if(!record?.ckey)
		return FALSE
	if(!force && !record.dirty)
		return TRUE
	snapshot_live_state(record)
	var/path = solo_campaign_save_path(record.ckey, record.slot)
	if(!solo_campaign_write_file(path, record.to_list()))
		return FALSE
	record.dirty = FALSE
	record.last_saved = world.realtime
	SEND_SIGNAL(record, COMSIG_SOLO_CAMPAIGN_SAVED, record)
	SEND_SIGNAL(SSdcs, COMSIG_SOLO_CAMPAIGN_SAVED, record)
	return TRUE

/datum/controller/subsystem/solo_campaign/proc/save_all()
	for(var/cache_key in records)
		save_record(records[cache_key], TRUE)

/datum/controller/subsystem/solo_campaign/proc/wipe_record(owner_ckey, slot)
	if(!owner_ckey)
		return FALSE
	slot = max(1, slot || 1)
	var/cache_key = "[owner_ckey]:[slot]"
	var/datum/solo_campaign_record/record = records[cache_key]
	if(record)
		records -= cache_key
		qdel(record)
	active_slots -= owner_ckey
	if(GLOB.story_flag_store)
		GLOB.story_flag_store.import_flags(owner_ckey, list(), FALSE)
	var/path = solo_campaign_save_path(owner_ckey, slot)
	if(path && fexists(path))
		fdel(path)
	var/backup = solo_campaign_backup_path(owner_ckey, slot)
	if(backup && fexists(backup))
		fdel(backup)
	cleanup_live_assets(owner_ckey, slot)
	return TRUE

/proc/solo_campaign_slot_for(mob/living/carbon/human/user)
	if(user?.mind?.original_character_slot_index)
		return user.mind.original_character_slot_index
	if(user?.client?.prefs?.default_slot)
		return user.client.prefs.default_slot
	return 1
