/datum/city_night_district
	var/id
	var/name
	var/desc
	var/controlling_faction
	var/list/influence = list()
	var/contested = FALSE
	var/tribute_base = 40
	var/last_tribute = 0
	var/player_claimed = FALSE
	var/list/patrols = list()
	var/stronghold_id
	var/turf/anchor

/datum/city_night_district/proc/setup(district_id, district_name, start_faction, tribute, hold_id, flavor)
	id = district_id
	name = district_name
	controlling_faction = start_faction
	tribute_base = tribute
	stronghold_id = hold_id
	desc = flavor
	influence = list()
	influence[start_faction] = 70
	for(var/faction_id in GLOB.city_night_faction_ids)
		if(isnull(influence[faction_id]))
			influence[faction_id] = rand(2, 12)
	recalc_control()

/datum/city_night_district/proc/get_influence(faction_id)
	return influence[faction_id] || 0

/datum/city_night_district/proc/set_influence(faction_id, amount)
	if(!faction_id)
		return
	influence[faction_id] = clamp(amount, 0, 100)
	recalc_control()

/datum/city_night_district/proc/adjust_influence(faction_id, amount)
	set_influence(faction_id, get_influence(faction_id) + amount)

/datum/city_night_district/proc/recalc_control()
	var/best_id = controlling_faction
	var/best_score = -1
	var/second = -1
	for(var/faction_id in influence)
		var/score = influence[faction_id]
		if(score > best_score)
			second = best_score
			best_score = score
			best_id = faction_id
		else if(score > second)
			second = score
	controlling_faction = best_id
	contested = (best_score - second) < 15

/datum/city_night_district/proc/control_line()
	var/flag = city_night_faction_name(controlling_faction)
	if(player_claimed)
		flag = "your claim under [flag]"
	if(contested)
		return "[name]: [flag] ([get_influence(controlling_faction)] influence, contested)"
	return "[name]: [flag] ([get_influence(controlling_faction)] influence)"

/datum/city_night_district/proc/living_patrols()
	var/list/alive = list()
	for(var/mob/living/carbon/human/npc/city_night_patrol/patrol as anything in patrols)
		if(patrol && !QDELETED(patrol) && patrol.stat != DEAD)
			alive += patrol
	patrols = alive
	return alive

GLOBAL_LIST_INIT(city_night_faction_ids, list(
	CITY_NIGHT_FACTION_CAMARILLA,
	CITY_NIGHT_FACTION_ANARCHS,
	CITY_NIGHT_FACTION_SABBAT,
	CITY_NIGHT_FACTION_KUEI_JIN,
	CITY_NIGHT_FACTION_HUNTERS,
	CITY_NIGHT_FACTION_GAROU,
	CITY_NIGHT_FACTION_SFPD,
	CITY_NIGHT_FACTION_GANGS,
	CITY_NIGHT_FACTION_PENTEX,
))
