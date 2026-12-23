/datum/city_night_memory
	var/npc_key
	var/npc_name
	var/list/events = list()
	var/disposition = 0
	var/bond_stage = CITY_NIGHT_BOND_NONE
	var/bond_regnant_ckey
	var/last_seen_district
	var/schedule_role = "resident"
	var/turf/home_turf
	var/turf/work_turf
	var/turf/bar_turf
	var/list/known_rumors = list()
	var/last_feed_react = 0

/datum/city_night_memory/proc/remember(memory_type, detail, weight = 1)
	events += list(list(
		"type" = memory_type,
		"detail" = detail,
		"time" = world.time,
		"weight" = weight,
	))
	if(length(events) > 16)
		events.Cut(1, 2)
	switch(memory_type)
		if(CITY_NIGHT_MEMORY_HELPED, CITY_NIGHT_MEMORY_BRIBED)
			disposition += 8 * weight
		if(CITY_NIGHT_MEMORY_BONDED)
			disposition += 12 * weight
		if(CITY_NIGHT_MEMORY_FED_ON)
			disposition -= 6 * weight
		if(CITY_NIGHT_MEMORY_THREATENED, CITY_NIGHT_MEMORY_ROBBED)
			disposition -= 10 * weight
		if(CITY_NIGHT_MEMORY_ATTACKED)
			disposition -= 14 * weight
		if(CITY_NIGHT_MEMORY_KILLED_FRIEND)
			disposition -= 18 * weight
	disposition = clamp(disposition, -100, 100)
	if(detail)
		known_rumors |= detail

/datum/city_night_memory/proc/has_memory(memory_type)
	for(var/list/entry as anything in events)
		if(entry["type"] == memory_type)
			return TRUE
	return FALSE

/datum/city_night_memory/proc/mood_line()
	if(bond_stage >= CITY_NIGHT_BOND_FULL)
		return "Their eyes soften when they see you. The bond has them."
	if(bond_stage >= CITY_NIGHT_BOND_SECOND)
		return "They watch you like a secret they cannot put down."
	if(disposition <= -40)
		return "They remember what you did. It sits behind their teeth."
	if(disposition <= -15)
		return "They keep a careful distance."
	if(disposition >= 30)
		return "They look almost glad you came back."
	if(has_memory(CITY_NIGHT_MEMORY_FED_ON))
		return "They touch their neck without thinking."
	return "They size you up the way this city sizes everyone up."

/datum/city_night_memory/proc/export_data()
	return list(
		"npc_key" = npc_key,
		"npc_name" = npc_name,
		"disposition" = disposition,
		"bond_stage" = bond_stage,
		"bond_regnant_ckey" = bond_regnant_ckey,
		"events" = events.Copy(),
		"rumors" = known_rumors.Copy(),
	)

/datum/city_night_memory/proc/import_data(list/data)
	if(!islist(data))
		return
	disposition = data["disposition"] || 0
	bond_stage = data["bond_stage"] || 0
	bond_regnant_ckey = data["bond_regnant_ckey"]
	if(islist(data["events"]))
		events = data["events"]
	if(islist(data["rumors"]))
		known_rumors = data["rumors"]
