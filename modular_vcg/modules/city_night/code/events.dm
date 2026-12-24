/datum/city_night_event
	var/id
	var/name
	var/desc
	var/district_id
	var/ends_at = 0
	var/list/spawned = list()

/datum/controller/subsystem/citynight/proc/maybe_city_event()
	if(world.time < next_event)
		return
	next_event = world.time + rand(110 SECONDS, 180 SECONDS)
	if(length(active_events) >= 2)
		return
	fire_random_event()

/// TRUE when this city event would spawn a squad that can jump the player.
/proc/city_night_event_is_ambush(roll)
	return roll == 1 || roll == 3 || roll == 5 || roll == 6 || roll == 9

/datum/controller/subsystem/citynight/proc/fire_random_event()
	var/datum/city_night_district/district = pick(districts)
	var/roll = rand(1, 10)
	if(city_night_event_is_ambush(roll) && !single_player_random_attacks())
		roll = pick(2, 4, 7, 8, 10)
	switch(roll)
		if(1)
			event_gang_war(district)
		if(2)
			event_blackout(district)
		if(3)
			event_garou_rampage()
		if(4)
			event_princes_decree()
		if(5)
			event_hunter_sweep(district)
		if(6)
			event_sabbat_raid(district)
		if(7)
			event_triad_collection()
		if(8)
			event_fog_of_witnesses()
		if(9)
			event_police_checkpoint(district)
		else
			event_blood_moon()

/datum/controller/subsystem/citynight/proc/announce_event(text)
	for(var/mob/living/player as anything in GLOB.player_list)
		to_chat(player, span_boldannounce("[text]"))

/datum/controller/subsystem/citynight/proc/start_event(event_id, event_name, event_desc, district_id, duration)
	var/datum/city_night_event/city_event = new()
	city_event.id = event_id
	city_event.name = event_name
	city_event.desc = event_desc
	city_event.district_id = district_id
	city_event.ends_at = world.time + duration
	active_events += city_event
	announce_event("[event_name]: [event_desc]")
	return city_event

/datum/controller/subsystem/citynight/proc/event_gang_war(datum/city_night_district/district)
	var/datum/city_night_event/city_event = start_event("gang_war", "Gang war", "[city_night_faction_name(district.controlling_faction)] and a rival crew are shooting over [district.name].", district.id, 3 MINUTES)
	spawn_skirmish(district, district.controlling_faction, pick(get_faction(district.controlling_faction)?.rivals || list(CITY_NIGHT_FACTION_GANGS)), city_event)
	district.adjust_influence(district.controlling_faction, -6)

/datum/controller/subsystem/citynight/proc/event_blackout(datum/city_night_district/district)
	start_event("blackout", "Blackout", "The lights die over [district.name]. Witnesses go blind, and every hungry thing notices.", district.id, 2 MINUTES)
	for(var/mob/living/player as anything in GLOB.player_list)
		if(city_night_district_id_for(player) == district.id)
			adjust_heat(player, -4, "blackout cover")
			to_chat(player, span_notice("The dark is a gift. Heat slips while the block is blind."))

/datum/controller/subsystem/citynight/proc/event_garou_rampage()
	var/datum/city_night_district/district = get_district(CITY_NIGHT_DISTRICT_PARK) || pick(districts)
	var/datum/city_night_event/city_event = start_event("garou", "Garou rampage", "Something huge is tearing through [district.name]. Pentex contractors are already moving.", district.id, 3 MINUTES)
	var/turf/spot = city_night_find_turf(district.id, null, 0)
	if(spot)
		var/mob/living/basic/crinos_beast/beast = new(spot)
		city_event.spawned += beast
		new /mob/living/carbon/human/npc/city_night_patrol(single_player_nearby_turf(spot, 3) || spot, CITY_NIGHT_FACTION_PENTEX, district.id)
	district.adjust_influence(CITY_NIGHT_FACTION_GAROU, 10)
	district.adjust_influence(CITY_NIGHT_FACTION_PENTEX, 6)

/datum/controller/subsystem/citynight/proc/event_princes_decree()
	var/datum/city_night_district/district = get_district(CITY_NIGHT_DISTRICT_FINANCIAL)
	start_event("decree", "Prince's decree", "A quiet order runs through the Tower: keep the Masquerade, punish the loud, and remember who owns the night.", district.id, 3 MINUTES)
	for(var/mob/living/carbon/human/player as anything in GLOB.player_list)
		if(!player.client)
			continue
		if(get_faction_reputation(player, CITY_NIGHT_FACTION_CAMARILLA) >= CITY_NIGHT_REP_KNOWN)
			adjust_faction_reputation(player, CITY_NIGHT_FACTION_CAMARILLA, 3)
			single_player_pay(player, 40, "Prince's favor")
			to_chat(player, span_notice("A courier finds you with a thin envelope. The Tower pays those who stay useful."))
		else
			adjust_heat(player, 3, "decree scrutiny")

/datum/controller/subsystem/citynight/proc/event_hunter_sweep(datum/city_night_district/district)
	var/datum/city_night_event/city_event = start_event("hunters", "Hunter sweep", "A cell is walking [district.name] with stakes and cheap prayers.", district.id, 3 MINUTES)
	for(var/i in 1 to 3)
		var/turf/spot = city_night_find_turf(district.id, null, 0)
		if(!spot)
			continue
		var/mob/living/carbon/human/npc/city_night_patrol/hunter = new(spot, CITY_NIGHT_FACTION_HUNTERS, district.id)
		city_event.spawned += hunter

/datum/controller/subsystem/citynight/proc/event_sabbat_raid(datum/city_night_district/district)
	var/datum/city_night_event/city_event = start_event("sabbat", "Sabbat war party", "Shovelheads hit [district.name] like a dare.", district.id, 3 MINUTES)
	for(var/i in 1 to 3)
		var/turf/spot = city_night_find_turf(district.id, null, 0)
		if(spot)
			city_event.spawned += new /mob/living/carbon/human/npc/city_night_warparty(spot)
	district.adjust_influence(CITY_NIGHT_FACTION_SABBAT, 8)

/datum/controller/subsystem/citynight/proc/event_triad_collection()
	var/datum/city_night_district/district = get_district(CITY_NIGHT_DISTRICT_CHINATOWN)
	start_event("triad", "Triad collection night", "Red envelopes and quieter threats move through Chinatown. Pay, hide, or take a side.", district.id, 3 MINUTES)
	district.adjust_influence(CITY_NIGHT_FACTION_KUEI_JIN, 5)
	spawn_patrols_for(district)

/datum/controller/subsystem/citynight/proc/event_fog_of_witnesses()
	start_event("fog", "Harbor fog", "The fog comes in thick enough to hide a body and a lie.", null, 2 MINUTES)
	for(var/mob/living/player as anything in GLOB.player_list)
		adjust_heat(player, -8, "fog")

/datum/controller/subsystem/citynight/proc/event_police_checkpoint(datum/city_night_district/district)
	var/datum/city_night_event/city_event = start_event("checkpoint", "SFPD checkpoint", "Night beat sets a lazy checkpoint in [district.name]. Heat makes you interesting.", district.id, 3 MINUTES)
	for(var/i in 1 to 2)
		var/turf/spot = city_night_find_turf(district.id, null, 0)
		if(spot)
			city_event.spawned += new /mob/living/carbon/human/npc/city_night_patrol(spot, CITY_NIGHT_FACTION_SFPD, district.id)

/datum/controller/subsystem/citynight/proc/event_blood_moon()
	start_event("blood_moon", "Hungry night", "The Beast sits closer to the skin. Feeding is easier. So is frenzy, if you let it.", null, 2 MINUTES)
	for(var/mob/living/carbon/human/player as anything in GLOB.player_list)
		if(player.client && player.bloodpool < player.maxbloodpool)
			to_chat(player, span_warning("Every pulse on the street sounds like an invitation."))

/datum/controller/subsystem/citynight/proc/spawn_skirmish(datum/city_night_district/district, faction_a, faction_b, datum/city_night_event/city_event)
	if(!faction_b)
		faction_b = CITY_NIGHT_FACTION_GANGS
	for(var/i in 1 to 2)
		var/turf/spot_a = city_night_find_turf(district.id, null, 0)
		var/turf/spot_b = city_night_find_turf(district.id, null, 0)
		if(spot_a)
			var/mob/living/carbon/human/npc/city_night_patrol/a = new(spot_a, faction_a, district.id)
			if(city_event)
				city_event.spawned += a
		if(spot_b)
			var/mob/living/carbon/human/npc/city_night_patrol/b = new(spot_b, faction_b, district.id)
			if(city_event)
				city_event.spawned += b
	active_skirmish_district = district.id
	active_skirmish_a = faction_a
	active_skirmish_b = faction_b

/datum/controller/subsystem/citynight/proc/process_events()
	for(var/datum/city_night_event/city_event as anything in active_events)
		if(world.time < city_event.ends_at)
			continue
		announce_event("[city_event.name] burns itself out.")
		active_events -= city_event
		if(city_event.id == "gang_war" || city_event.id == "sabbat")
			for(var/mob/living/player as anything in GLOB.player_list)
				if(player.client)
					set_campaign_flag(player, "skirmish_won", TRUE)

/datum/controller/subsystem/citynight/proc/process_heat_responses()
	if(!single_player_heat_crackdowns())
		return
	for(var/mob/living/carbon/human/player as anything in GLOB.player_list)
		if(!player.client)
			continue
		var/heat = get_heat(player)
		if(heat >= CITY_NIGHT_HEAT_MANHUNT && world.time >= next_manhunt)
			next_manhunt = world.time + 90 SECONDS
			respond_manhunt(player)
		else if(heat >= CITY_NIGHT_HEAT_PURGE && world.time >= next_purge)
			next_purge = world.time + 100 SECONDS
			respond_purge(player)
		else if(heat >= CITY_NIGHT_HEAT_CRACKDOWN && world.time >= next_crackdown)
			next_crackdown = world.time + 110 SECONDS
			respond_crackdown(player)
		else if(heat >= CITY_NIGHT_HEAT_UNEASY && prob(8))
			to_chat(player, span_warning("Sirens somewhere. The city is starting to notice you."))

/datum/controller/subsystem/citynight/proc/respond_crackdown(mob/living/carbon/human/player)
	to_chat(player, span_userdanger("SFPD crackdown: night units are sweeping your last known block."))
	var/turf/spot = single_player_nearby_turf(player, 8) || get_turf(player)
	if(spot)
		new /mob/living/carbon/human/npc/city_night_patrol(spot, CITY_NIGHT_FACTION_SFPD, city_night_district_id_for(player))
		new /mob/living/carbon/human/npc/city_night_investigator(single_player_nearby_turf(spot, 2) || spot)

/datum/controller/subsystem/citynight/proc/respond_purge(mob/living/carbon/human/player)
	to_chat(player, span_userdanger("Hunter purge: someone sold your hunting grounds."))
	var/turf/spot = single_player_nearby_turf(player, 7) || get_turf(player)
	if(spot)
		new /mob/living/carbon/human/npc/city_night_patrol(spot, CITY_NIGHT_FACTION_HUNTERS, city_night_district_id_for(player))
		new /mob/living/carbon/human/npc/city_night_patrol(single_player_nearby_turf(spot, 2) || spot, CITY_NIGHT_FACTION_HUNTERS, city_night_district_id_for(player))

/datum/controller/subsystem/citynight/proc/respond_manhunt(mob/living/carbon/human/player)
	to_chat(player, span_userdanger("Manhunt: police, hunters, and a Sabbat war party all smell blood in the water."))
	respond_crackdown(player)
	respond_purge(player)
	var/turf/spot = single_player_nearby_turf(player, 9) || get_turf(player)
	if(spot)
		new /mob/living/carbon/human/npc/city_night_warparty(spot)
