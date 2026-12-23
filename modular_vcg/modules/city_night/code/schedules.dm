/datum/controller/subsystem/citynight/proc/setup_named_schedules()
	if(!SSsingleplayer)
		return
	for(var/mob/living/carbon/human/npc/contact as anything in SSsingleplayer.contacts)
		bind_schedule(contact)
	for(var/mob/living/carbon/human/npc/npc_mob in GLOB.alive_npc_list)
		if(istype(npc_mob, /mob/living/carbon/human/npc/single_player_fixer) || istype(npc_mob, /mob/living/carbon/human/npc/single_player_clinic_aide))
			bind_schedule(npc_mob)

/datum/controller/subsystem/citynight/proc/bind_schedule(mob/living/carbon/human/npc/subject)
	if(!istype(subject))
		return
	var/datum/city_night_memory/memory = get_memory(subject)
	memory.work_turf = get_turf(subject)
	memory.home_turf = city_night_find_turf(city_night_district_id_for(subject), subject, 6) || memory.work_turf
	memory.bar_turf = city_night_find_turf(pick(CITY_NIGHT_DISTRICT_NORTHBEACH, CITY_NIGHT_DISTRICT_WHARF, CITY_NIGHT_DISTRICT_GHETTO), subject, 4) || memory.work_turf
	memory.schedule_role = schedule_role_for(subject)
	memory.npc_name = subject.real_name || subject.name

/datum/controller/subsystem/citynight/proc/schedule_role_for(mob/living/carbon/human/npc/subject)
	if(istype(subject, /mob/living/carbon/human/npc/single_player_clinic_aide))
		return "clinic"
	if(istype(subject, /mob/living/carbon/human/npc/single_player_fixer))
		return "fixer"
	if(istype(subject, /mob/living/carbon/human/npc/single_player_contact))
		var/mob/living/carbon/human/npc/single_player_contact/contact = subject
		switch(contact.persona?.persona_id)
			if("club")
				return "nightlife"
			if("cop")
				return "patrol"
			if("dock")
				return "work"
			if("hunter")
				return "patrol"
			if("dealer", "informant")
				return "street"
			if("kindred")
				return "nightlife"
	if(istype(subject, /mob/living/carbon/human/npc/police))
		return "patrol"
	if(istype(subject, /mob/living/carbon/human/npc/business))
		return "work"
	if(istype(subject, /mob/living/carbon/human/npc/hobo))
		return "street"
	return "resident"

/datum/controller/subsystem/citynight/proc/process_schedules()
	var/phase = city_night_phase()
	if(phase == last_phase && world.time < next_schedule)
		return
	last_phase = phase
	next_schedule = world.time + 45 SECONDS
	setup_named_schedules()
	for(var/mob/living/carbon/human/npc/subject in GLOB.alive_npc_list)
		if(QDELETED(subject) || subject.stat == DEAD)
			continue
		if(subject.danger_source)
			continue
		var/datum/city_night_memory/memory = get_memory(subject)
		if(!memory.work_turf)
			bind_schedule(subject)
		var/turf/destination = schedule_destination(memory, phase)
		if(!destination || get_turf(subject) == destination)
			continue
		if(get_dist(subject, destination) > 40)
			continue
		subject.staying = FALSE
		subject.walktarget = destination
		if(get_dist(subject, destination) > 18 && prob(40))
			subject.forceMove(destination)

/datum/controller/subsystem/citynight/proc/schedule_destination(datum/city_night_memory/memory, phase)
	switch(memory.schedule_role)
		if("clinic")
			return memory.work_turf
		if("fixer")
			if(phase == CITY_NIGHT_PHASE_PREDAWN)
				return memory.home_turf
			return memory.work_turf
		if("nightlife")
			if(phase == CITY_NIGHT_PHASE_EARLY || phase == CITY_NIGHT_PHASE_MIDNIGHT)
				return memory.bar_turf || memory.work_turf
			return memory.home_turf
		if("patrol")
			if(phase == CITY_NIGHT_PHASE_PREDAWN)
				return memory.home_turf
			return memory.work_turf
		if("work")
			if(phase == CITY_NIGHT_PHASE_LATE || phase == CITY_NIGHT_PHASE_PREDAWN)
				return memory.home_turf
			return memory.work_turf
		if("street")
			if(phase == CITY_NIGHT_PHASE_MIDNIGHT)
				return memory.bar_turf || memory.work_turf
			return memory.work_turf
	if(phase == CITY_NIGHT_PHASE_PREDAWN)
		return memory.home_turf
	if(phase == CITY_NIGHT_PHASE_MIDNIGHT)
		return memory.bar_turf || memory.work_turf
	return memory.work_turf

/datum/controller/subsystem/citynight/proc/spread_rumors()
	if(world.time < next_rumor)
		return
	next_rumor = world.time + 40 SECONDS
	var/list/alive = list()
	for(var/mob/living/carbon/human/npc/speaker in GLOB.alive_npc_list)
		if(speaker.stat != DEAD)
			alive += speaker
	if(length(alive) < 2)
		return
	var/mob/living/carbon/human/npc/a = pick(alive)
	var/mob/living/carbon/human/npc/b = pick(alive)
	if(a == b || get_dist(a, b) > 6)
		return
	var/datum/city_night_memory/mem_a = get_memory(a)
	var/datum/city_night_memory/mem_b = get_memory(b)
	if(length(mem_a.known_rumors))
		mem_b.known_rumors |= pick(mem_a.known_rumors)
	if(mem_a.disposition <= -30)
		mem_b.disposition = min(mem_b.disposition, mem_a.disposition + 10)
		mem_b.remember(CITY_NIGHT_MEMORY_KILLED_FRIEND, "[a.real_name] warned me about a dangerous face.", 1)
