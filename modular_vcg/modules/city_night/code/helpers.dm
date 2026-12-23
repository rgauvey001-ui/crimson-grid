/// TRUE when city-night simulation should run. Multiplayer stays untouched.
/proc/city_night_mode()
	return single_player_mode()

/// Maps a turf or area to a city-night district id.
/proc/city_night_district_id_for(atom/location)
	var/area/city_area = isarea(location) ? location : get_area(location)
	if(!city_area)
		return CITY_NIGHT_DISTRICT_GHETTO
	if(istype(city_area, /area/vtm/outside/chinatown))
		return CITY_NIGHT_DISTRICT_CHINATOWN
	if(istype(city_area, /area/vtm/outside/financialdistrict))
		return CITY_NIGHT_DISTRICT_FINANCIAL
	if(istype(city_area, /area/vtm/outside/pacificheights/industrial) || istype(city_area, /area/vtm/outside/fishermanswharf/industrial))
		return CITY_NIGHT_DISTRICT_INDUSTRIAL
	if(istype(city_area, /area/vtm/outside/pacificheights/forest) || istype(city_area, /area/vtm/outside/forest))
		return CITY_NIGHT_DISTRICT_FOREST
	if(istype(city_area, /area/vtm/outside/pacificheights))
		return CITY_NIGHT_DISTRICT_HEIGHTS
	if(istype(city_area, /area/vtm/outside/fishermanswharf))
		return CITY_NIGHT_DISTRICT_WHARF
	if(istype(city_area, /area/vtm/outside/northbeach))
		return CITY_NIGHT_DISTRICT_NORTHBEACH
	if(istype(city_area, /area/vtm/outside/unionsquare) || istype(city_area, /area/vtm/outside/culture))
		return CITY_NIGHT_DISTRICT_UNION
	if(istype(city_area, /area/vtm/outside/baywalk))
		return CITY_NIGHT_DISTRICT_BAYWALK
	if(istype(city_area, /area/vtm/outside/park))
		return CITY_NIGHT_DISTRICT_PARK
	if(istype(city_area, /area/vtm/outside/ghetto) || istype(city_area, /area/vtm/outside/fishermanswharf/ghetto))
		return CITY_NIGHT_DISTRICT_GHETTO
	return CITY_NIGHT_DISTRICT_GHETTO

/// Current night phase used by NPC schedules.
/proc/city_night_phase()
	var/passed = 0
	if(SSticker?.round_start_time)
		passed = city_time_passed()
	if(passed < 90 MINUTES)
		return CITY_NIGHT_PHASE_EARLY
	if(passed < 180 MINUTES)
		return CITY_NIGHT_PHASE_MIDNIGHT
	if(passed < 270 MINUTES)
		return CITY_NIGHT_PHASE_LATE
	return CITY_NIGHT_PHASE_PREDAWN

/// Stable memory key for a named or common NPC.
/proc/city_night_npc_key(mob/living/carbon/human/npc/subject)
	if(!istype(subject))
		return null
	if(istype(subject, /mob/living/carbon/human/npc/single_player_fixer))
		return "named_moth"
	if(istype(subject, /mob/living/carbon/human/npc/single_player_clinic_aide))
		return "named_rook"
	if(istype(subject, /mob/living/carbon/human/npc/single_player_contact))
		var/mob/living/carbon/human/npc/single_player_contact/contact = subject
		if(contact.persona?.persona_id)
			return "named_[contact.persona.persona_id]"
	if(istype(subject, /mob/living/carbon/human/npc/city_night_patrol))
		var/mob/living/carbon/human/npc/city_night_patrol/patrol = subject
		return "patrol_[patrol.faction_id]_[patrol.district_id]_[REF(patrol)]"
	return "npc_[REF(subject)]"

/// Display name for a faction id.
/proc/city_night_faction_name(faction_id)
	switch(faction_id)
		if(CITY_NIGHT_FACTION_CAMARILLA)
			return "Camarilla"
		if(CITY_NIGHT_FACTION_ANARCHS)
			return "Anarchs"
		if(CITY_NIGHT_FACTION_SABBAT)
			return "Sabbat"
		if(CITY_NIGHT_FACTION_KUEI_JIN)
			return "Triads / Kuei-Jin"
		if(CITY_NIGHT_FACTION_HUNTERS)
			return "Hunters"
		if(CITY_NIGHT_FACTION_GAROU)
			return "Garou"
		if(CITY_NIGHT_FACTION_SFPD)
			return "SFPD"
		if(CITY_NIGHT_FACTION_GANGS)
			return "Street gangs"
		if(CITY_NIGHT_FACTION_PENTEX)
			return "Pentex"
		if(CITY_NIGHT_FACTION_INDEPENDENT)
			return "Independent"
	return faction_id || "Unknown"

/// Short reputation label.
/proc/city_night_rep_label(score)
	if(score <= CITY_NIGHT_REP_HOSTILE)
		return "hunted"
	if(score <= CITY_NIGHT_REP_WARY)
		return "hostile"
	if(score < CITY_NIGHT_REP_KNOWN)
		return "unknown"
	if(score < CITY_NIGHT_REP_TRUSTED)
		return "known"
	if(score < CITY_NIGHT_REP_INNER)
		return "trusted"
	return "inner circle"

/// Heat label for UI and rumors.
/proc/city_night_heat_label(heat)
	if(heat >= CITY_NIGHT_HEAT_MANHUNT)
		return "manhunt"
	if(heat >= CITY_NIGHT_HEAT_PURGE)
		return "purge"
	if(heat >= CITY_NIGHT_HEAT_CRACKDOWN)
		return "crackdown"
	if(heat >= CITY_NIGHT_HEAT_UNEASY)
		return "uneasy"
	return "quiet"

/// Area types that belong to a district, used when spawning patrols and events.
/proc/city_night_area_types(district_id)
	switch(district_id)
		if(CITY_NIGHT_DISTRICT_FINANCIAL)
			return list(/area/vtm/outside/financialdistrict)
		if(CITY_NIGHT_DISTRICT_GHETTO)
			return list(/area/vtm/outside/ghetto, /area/vtm/outside/fishermanswharf/ghetto)
		if(CITY_NIGHT_DISTRICT_CHINATOWN)
			return list(/area/vtm/outside/chinatown)
		if(CITY_NIGHT_DISTRICT_WHARF)
			return list(/area/vtm/outside/fishermanswharf)
		if(CITY_NIGHT_DISTRICT_NORTHBEACH)
			return list(/area/vtm/outside/northbeach)
		if(CITY_NIGHT_DISTRICT_HEIGHTS)
			return list(/area/vtm/outside/pacificheights)
		if(CITY_NIGHT_DISTRICT_INDUSTRIAL)
			return list(/area/vtm/outside/pacificheights/industrial, /area/vtm/outside/fishermanswharf/industrial)
		if(CITY_NIGHT_DISTRICT_PARK)
			return list(/area/vtm/outside/park)
		if(CITY_NIGHT_DISTRICT_UNION)
			return list(/area/vtm/outside/unionsquare, /area/vtm/outside/culture)
		if(CITY_NIGHT_DISTRICT_BAYWALK)
			return list(/area/vtm/outside/baywalk)
		if(CITY_NIGHT_DISTRICT_FOREST)
			return list(/area/vtm/outside/forest, /area/vtm/outside/pacificheights/forest)
	return list(/area/vtm/outside)

/// Finds a walkable turf in a district.
/proc/city_night_find_turf(district_id, atom/away_from, min_distance = 0)
	return single_player_find_turf(city_night_area_types(district_id), away_from, min_distance)

/// Counts living human witnesses who can see a turf.
/proc/city_night_witness_count(atom/location, mob/ignore)
	var/count = 0
	for(var/mob/living/carbon/human/witness in viewers(7, location))
		if(witness == ignore || witness.stat == DEAD)
			continue
		count++
	return count
