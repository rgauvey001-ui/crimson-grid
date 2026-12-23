SUBSYSTEM_DEF(citynight)
	name = "City Night"
	wait = 5 SECONDS
	runlevels = RUNLEVEL_GAME
	ss_flags = SS_BACKGROUND

	var/initialized_night = FALSE
	var/list/factions = list()
	var/list/districts = list()
	var/list/reputation = list()
	var/list/heat = list()
	var/list/allegiance = list()
	var/list/memories = list()
	var/list/campaign_flags = list()
	var/list/active_events = list()
	var/list/ui_by_user = list()
	var/next_event = 0
	var/next_rumor = 0
	var/next_schedule = 0
	var/next_skirmish = 0
	var/next_patrol_refresh = 0
	var/next_crackdown = 0
	var/next_purge = 0
	var/next_manhunt = 0
	var/last_phase
	var/active_skirmish_district
	var/active_skirmish_a
	var/active_skirmish_b

/datum/controller/subsystem/citynight/Initialize()
	RegisterSignal(SSticker, COMSIG_TICKER_ROUND_STARTING, PROC_REF(on_round_start))
	RegisterSignal(SSdcs, COMSIG_GLOB_REPORT_CRIME, PROC_REF(on_crime_reported))
	build_factions()
	build_districts()
	return SS_INIT_SUCCESS

/datum/controller/subsystem/citynight/fire(resumed)
	if(!city_night_mode() || !initialized_night)
		return
	decay_heat()
	process_schedules()
	spread_rumors()
	process_events()
	process_heat_responses()
	maybe_city_event()
	maybe_skirmish()
	refresh_patrols()
	sync_strongholds()
	refresh_city_contracts()

/datum/controller/subsystem/citynight/proc/on_round_start()
	SIGNAL_HANDLER
	if(!city_night_mode() || initialized_night)
		return
	INVOKE_ASYNC(src, PROC_REF(setup_night))

/datum/controller/subsystem/citynight/proc/setup_night()
	if(initialized_night)
		return
	initialized_night = TRUE
	build_factions()
	build_districts()
	anchor_districts()
	spawn_all_patrols()
	setup_named_schedules()
	register_existing_npcs()
	register_shops()
	addtimer(CALLBACK(src, PROC_REF(late_bind_solo)), 8 SECONDS)
	next_event = world.time + 70 SECONDS
	next_skirmish = world.time + 95 SECONDS
	SSsolo_campaign?.restore_loaded_city_state()
	for(var/mob/living/player as anything in GLOB.player_list)
		to_chat(player, span_boldnotice("The city is carved into hunting grounds. Use City Status to read turf, heat, and who hates you."))
		to_chat(player, span_notice("Clear strongholds, lean on patrols, run Night Contracts, and collect tribute from blocks you can hold."))

/datum/controller/subsystem/citynight/proc/late_bind_solo()
	if(!city_night_mode())
		return
	setup_named_schedules()
	inject_contracts()
	sync_strongholds()

/datum/controller/subsystem/citynight/proc/build_factions()
	factions.Cut()
	for(var/faction_id in GLOB.city_night_faction_ids)
		var/datum/city_night_faction/faction = new()
		faction.setup(faction_id)
		factions[faction_id] = faction

/datum/controller/subsystem/citynight/proc/build_districts()
	districts.Cut()
	add_district(CITY_NIGHT_DISTRICT_FINANCIAL, "Financial District", CITY_NIGHT_FACTION_CAMARILLA, 70, "pentex", "Glass towers, old money, and a Prince who still believes in ledgers.")
	add_district(CITY_NIGHT_DISTRICT_GHETTO, "Tenderloin / Ghetto", CITY_NIGHT_FACTION_GANGS, 35, "tenderloin", "Cheap rooms, loud corners, and crews that collect in cash and bruises.")
	add_district(CITY_NIGHT_DISTRICT_CHINATOWN, "Chinatown", CITY_NIGHT_FACTION_KUEI_JIN, 65, "triad", "Family names over shopfronts. Older hungers under the neon.")
	add_district(CITY_NIGHT_DISTRICT_WHARF, "Fisherman's Wharf", CITY_NIGHT_FACTION_ANARCHS, 45, null, "Salt, tourists who stayed too late, and Anarchs who like a loud night.")
	add_district(CITY_NIGHT_DISTRICT_NORTHBEACH, "North Beach", CITY_NIGHT_FACTION_ANARCHS, 50, "hunters", "Clubs, poets, and hunters who pretend they are only watching.")
	add_district(CITY_NIGHT_DISTRICT_HEIGHTS, "Pacific Heights", CITY_NIGHT_FACTION_CAMARILLA, 60, "hunters", "Quiet money. Quiet teeth. Quiet people who notice everything.")
	add_district(CITY_NIGHT_DISTRICT_INDUSTRIAL, "Industrial Cut", CITY_NIGHT_FACTION_SABBAT, 40, "sabbat", "Warehouses, fog, and packs that treat the Masquerade as kindling.")
	add_district(CITY_NIGHT_DISTRICT_PARK, "Park", CITY_NIGHT_FACTION_GAROU, 25, null, "Green dark. Not Kindred ground unless you are ready to bleed for it.")
	add_district(CITY_NIGHT_DISTRICT_UNION, "Union Square", CITY_NIGHT_FACTION_CAMARILLA, 55, null, "Crowds, cameras, and a Tower smile stretched over a locked jaw.")
	add_district(CITY_NIGHT_DISTRICT_BAYWALK, "Baywalk", CITY_NIGHT_FACTION_SFPD, 40, null, "Wind, water, and a night beat that still thinks the city is simple.")
	add_district(CITY_NIGHT_DISTRICT_FOREST, "Forest Outskirts", CITY_NIGHT_FACTION_GAROU, 20, null, "Where the streetlights give up.")

/datum/controller/subsystem/citynight/proc/add_district(district_id, district_name, start_faction, tribute, hold_id, flavor)
	var/datum/city_night_district/district = new()
	district.setup(district_id, district_name, start_faction, tribute, hold_id, flavor)
	districts += district

/datum/controller/subsystem/citynight/proc/get_faction(faction_id)
	return factions[faction_id]

/datum/controller/subsystem/citynight/proc/get_district(district_id)
	for(var/datum/city_night_district/district as anything in districts)
		if(district.id == district_id)
			return district
	return null

/datum/controller/subsystem/citynight/proc/get_district_at(atom/location)
	return get_district(city_night_district_id_for(location))

/datum/controller/subsystem/citynight/proc/anchor_districts()
	for(var/datum/city_night_district/district as anything in districts)
		district.anchor = city_night_find_turf(district.id, null, 0)

/// --- Persistence-friendly getters / setters ---

/datum/controller/subsystem/citynight/proc/player_key(mob/user)
	if(user?.ckey)
		return user.ckey
	return null

/datum/controller/subsystem/citynight/proc/get_faction_reputation(mob/user, faction_id)
	var/key = player_key(user)
	if(!key)
		return 0
	var/list/by_faction = reputation[key]
	if(!islist(by_faction))
		return get_faction(faction_id)?.starting_rep || 0
	if(isnull(by_faction[faction_id]))
		return get_faction(faction_id)?.starting_rep || 0
	return by_faction[faction_id]

/datum/controller/subsystem/citynight/proc/set_faction_reputation(mob/user, faction_id, amount)
	var/key = player_key(user)
	if(!key || !faction_id)
		return
	if(!islist(reputation[key]))
		reputation[key] = list()
	var/list/by_faction = reputation[key]
	by_faction[faction_id] = clamp(amount, -100, 100)

/datum/controller/subsystem/citynight/proc/adjust_faction_reputation(mob/user, faction_id, amount)
	set_faction_reputation(user, faction_id, get_faction_reputation(user, faction_id) + amount)

/datum/controller/subsystem/citynight/proc/get_heat(mob/user)
	var/key = player_key(user)
	if(!key)
		return 0
	return heat[key] || 0

/datum/controller/subsystem/citynight/proc/set_heat(mob/user, amount)
	var/key = player_key(user)
	if(!key)
		return
	heat[key] = clamp(amount, 0, CITY_NIGHT_HEAT_MAX)

/datum/controller/subsystem/citynight/proc/adjust_heat(mob/user, amount, reason)
	if(!city_night_mode() || !user)
		return
	var/old = get_heat(user)
	set_heat(user, old + amount)
	var/now = get_heat(user)
	if(amount > 0 && now != old)
		to_chat(user, span_warning("Heat [now]/[CITY_NIGHT_HEAT_MAX] ([city_night_heat_label(now)]) - [reason]."))
	if(old < CITY_NIGHT_HEAT_CRACKDOWN && now >= CITY_NIGHT_HEAT_CRACKDOWN)
		to_chat(user, span_userdanger("The city has your scent. Expect crackdowns."))

/datum/controller/subsystem/citynight/proc/decay_heat()
	for(var/key in heat)
		heat[key] = max(0, heat[key] - 1)

/datum/controller/subsystem/citynight/proc/get_allegiance(mob/user)
	var/key = player_key(user)
	if(!key)
		return CITY_NIGHT_FACTION_INDEPENDENT
	return allegiance[key] || CITY_NIGHT_FACTION_INDEPENDENT

/datum/controller/subsystem/citynight/proc/set_allegiance(mob/user, faction_id)
	var/key = player_key(user)
	if(!key)
		return
	allegiance[key] = faction_id || CITY_NIGHT_FACTION_INDEPENDENT

/datum/controller/subsystem/citynight/proc/get_district_control(district_id)
	return get_district(district_id)?.controlling_faction

/datum/controller/subsystem/citynight/proc/set_district_control(district_id, faction_id)
	var/datum/city_night_district/district = get_district(district_id)
	if(!district || !faction_id)
		return
	district.controlling_faction = faction_id
	district.set_influence(faction_id, max(district.get_influence(faction_id), CITY_NIGHT_INFLUENCE_CLAIM))

/datum/controller/subsystem/citynight/proc/get_district_influence(district_id, faction_id)
	return get_district(district_id)?.get_influence(faction_id) || 0

/datum/controller/subsystem/citynight/proc/set_district_influence(district_id, faction_id, amount)
	get_district(district_id)?.set_influence(faction_id, amount)

/datum/controller/subsystem/citynight/proc/get_campaign_flag(mob/user, flag_id)
	var/key = player_key(user)
	if(!key)
		return FALSE
	var/list/flags = campaign_flags[key]
	if(!islist(flags))
		return FALSE
	return !!flags[flag_id]

/datum/controller/subsystem/citynight/proc/set_campaign_flag(mob/user, flag_id, value = TRUE)
	var/key = player_key(user)
	if(!key || !flag_id)
		return
	if(!islist(campaign_flags[key]))
		campaign_flags[key] = list()
	var/list/flags = campaign_flags[key]
	flags[flag_id] = value

/datum/controller/subsystem/citynight/proc/export_campaign_state()
	var/list/district_state = list()
	for(var/datum/city_night_district/district as anything in districts)
		district_state[district.id] = list(
			"controlling_faction" = district.controlling_faction,
			"influence" = district.influence.Copy(),
			"player_claimed" = district.player_claimed,
			"contested" = district.contested,
		)
	var/list/memory_state = list()
	for(var/npc_key in memories)
		var/datum/city_night_memory/memory = memories[npc_key]
		memory_state[npc_key] = memory.export_data()
	return list(
		"reputation" = reputation.Copy(),
		"heat" = heat.Copy(),
		"allegiance" = allegiance.Copy(),
		"campaign_flags" = campaign_flags.Copy(),
		"districts" = district_state,
		"memories" = memory_state,
	)

/datum/controller/subsystem/citynight/proc/import_campaign_state(list/state)
	if(!islist(state))
		return FALSE
	if(islist(state["reputation"]))
		reputation = state["reputation"]
	if(islist(state["heat"]))
		heat = state["heat"]
	if(islist(state["allegiance"]))
		allegiance = state["allegiance"]
	if(islist(state["campaign_flags"]))
		campaign_flags = state["campaign_flags"]
	if(islist(state["districts"]))
		for(var/district_id in state["districts"])
			var/datum/city_night_district/district = get_district(district_id)
			var/list/saved = state["districts"][district_id]
			if(!district || !islist(saved))
				continue
			if(islist(saved["influence"]))
				district.influence = saved["influence"]
			district.player_claimed = saved["player_claimed"]
			district.recalc_control()
			if(saved["controlling_faction"])
				district.controlling_faction = saved["controlling_faction"]
	if(islist(state["memories"]))
		for(var/npc_key in state["memories"])
			var/datum/city_night_memory/memory = memories[npc_key]
			if(!memory)
				memory = new()
				memory.npc_key = npc_key
				memories[npc_key] = memory
			memory.import_data(state["memories"][npc_key])
	return TRUE

/// --- Memory ---

/datum/controller/subsystem/citynight/proc/get_memory(mob/living/carbon/human/npc/subject)
	var/npc_key = city_night_npc_key(subject)
	if(!npc_key)
		return null
	var/datum/city_night_memory/memory = memories[npc_key]
	if(!memory)
		memory = new()
		memory.npc_key = npc_key
		memory.npc_name = subject.real_name || subject.name
		memories[npc_key] = memory
	return memory

/datum/controller/subsystem/citynight/proc/remember_npc(mob/living/carbon/human/npc/subject, memory_type, detail, weight = 1)
	if(!city_night_mode() || !istype(subject))
		return
	get_memory(subject).remember(memory_type, detail, weight)

/// --- Patrols, shops, NPCs ---

/datum/controller/subsystem/citynight/proc/register_existing_npcs()
	for(var/mob/living/carbon/human/npc/subject in GLOB.npc_list)
		register_npc(subject)

/datum/controller/subsystem/citynight/proc/register_npc(mob/living/carbon/human/npc/subject)
	if(!istype(subject) || !city_night_mode())
		return
	get_memory(subject)
	RegisterSignal(subject, COMSIG_LIVING_DEATH, PROC_REF(on_npc_died), TRUE)
	RegisterSignal(subject, COMSIG_ATOM_WAS_ATTACKED, PROC_REF(on_npc_attacked), TRUE)
	RegisterSignal(subject, COMSIG_CARBON_HELP_ACT, PROC_REF(on_npc_helped), TRUE)

/datum/controller/subsystem/citynight/proc/register_patrol(mob/living/carbon/human/npc/city_night_patrol/patrol)
	var/datum/city_night_district/district = get_district(patrol.district_id)
	if(district)
		district.patrols |= patrol

/datum/controller/subsystem/citynight/proc/unregister_patrol(mob/living/carbon/human/npc/city_night_patrol/patrol)
	for(var/datum/city_night_district/district as anything in districts)
		district.patrols -= patrol

/datum/controller/subsystem/citynight/proc/spawn_all_patrols()
	for(var/datum/city_night_district/district as anything in districts)
		spawn_patrols_for(district)

/datum/controller/subsystem/citynight/proc/spawn_patrols_for(datum/city_night_district/district)
	if(!district)
		return
	var/living = length(district.living_patrols())
	for(var/i in living + 1 to CITY_NIGHT_PATROLS_PER_DISTRICT)
		var/turf/spot = district.anchor || city_night_find_turf(district.id, null, 0)
		if(!spot)
			continue
		spot = single_player_nearby_turf(spot, 4) || spot
		new /mob/living/carbon/human/npc/city_night_patrol(spot, district.controlling_faction, district.id)

/datum/controller/subsystem/citynight/proc/refresh_patrols()
	if(world.time < next_patrol_refresh)
		return
	next_patrol_refresh = world.time + 80 SECONDS
	for(var/datum/city_night_district/district as anything in districts)
		spawn_patrols_for(district)

/datum/controller/subsystem/citynight/proc/patrol_is_hostile_to(mob/living/carbon/human/npc/city_night_patrol/patrol, mob/living/carbon/human/player)
	if(npc_is_bound_to(patrol, player))
		return FALSE
	var/rep = get_faction_reputation(player, patrol.faction_id)
	if(get_allegiance(player) == patrol.faction_id && rep >= CITY_NIGHT_REP_WARY)
		return FALSE
	if(rep <= CITY_NIGHT_REP_HOSTILE)
		return TRUE
	var/datum/city_night_faction/faction = get_faction(patrol.faction_id)
	if(faction?.hostile_to_kindred && (get_kindred_splat(player) || get_vampire_splat(player) || get_kuei_jin_splat(player)))
		if(rep < CITY_NIGHT_REP_KNOWN)
			return TRUE
	if(get_heat(player) >= CITY_NIGHT_HEAT_CRACKDOWN && patrol.faction_id == CITY_NIGHT_FACTION_SFPD)
		return TRUE
	if(rep <= CITY_NIGHT_REP_WARY)
		return TRUE
	return FALSE

/datum/controller/subsystem/citynight/proc/patrol_should_ignore(mob/living/carbon/human/npc/city_night_patrol/patrol, mob/living/carbon/human/player)
	if(npc_is_bound_to(patrol, player))
		return TRUE
	if(get_allegiance(player) == patrol.faction_id && get_faction_reputation(player, patrol.faction_id) >= CITY_NIGHT_REP_KNOWN)
		return TRUE
	return FALSE

/datum/controller/subsystem/citynight/proc/on_patrol_killed(mob/living/carbon/human/npc/city_night_patrol/patrol)
	var/datum/city_night_district/district = get_district(patrol.district_id)
	if(!district)
		return
	district.adjust_influence(patrol.faction_id, -8)
	for(var/mob/living/carbon/human/player as anything in GLOB.player_list)
		if(!player.client)
			continue
		if(get_dist(player, patrol) > 10)
			continue
		adjust_faction_reputation(player, patrol.faction_id, -6)
		adjust_heat(player, 4 + city_night_witness_count(patrol, player), "patrol killed")
		var/ally = get_allegiance(player)
		if(ally != CITY_NIGHT_FACTION_INDEPENDENT && ally != patrol.faction_id)
			district.adjust_influence(ally, 5)

/datum/controller/subsystem/citynight/proc/register_shops()
	for(var/obj/structure/retail/shop in world)
		RegisterSignal(shop, COMSIG_RETAIL_PURCHASE, PROC_REF(on_shop_purchase), TRUE)

/datum/controller/subsystem/citynight/proc/price_multiplier(mob/user, atom/shop)
	if(!city_night_mode() || !ishuman(user))
		return 1
	var/datum/city_night_district/district = get_district_at(shop || user)
	if(!district)
		return 1
	var/rep = get_faction_reputation(user, district.controlling_faction)
	var/mult = 1
	if(rep >= CITY_NIGHT_REP_TRUSTED)
		mult -= 0.15
	else if(rep >= CITY_NIGHT_REP_KNOWN)
		mult -= 0.08
	else if(rep <= CITY_NIGHT_REP_HOSTILE)
		mult += 0.25
	else if(rep <= CITY_NIGHT_REP_WARY)
		mult += 0.1
	if(district.player_claimed)
		mult -= 0.1
	if(get_heat(user) >= CITY_NIGHT_HEAT_CRACKDOWN)
		mult += 0.1
	return clamp(mult, 0.7, 1.4)

/datum/controller/subsystem/citynight/proc/on_shop_purchase(obj/structure/retail/shop, item_name, price)
	SIGNAL_HANDLER
	if(!city_night_mode() || !ishuman(usr) || price <= 0)
		return
	var/mob/living/carbon/human/buyer = usr
	var/mult = price_multiplier(buyer, shop)
	var/delta = round(price * (mult - 1))
	if(delta > 0)
		if(!SSsingleplayer.charge_patient(buyer, delta))
			to_chat(buyer, span_warning("The block charges you extra for being unwelcome, but you could not cover the surcharge."))
		else
			to_chat(buyer, span_warning("Unfriendly turf: extra $[delta] on [item_name]."))
	else if(delta < 0)
		single_player_pay(buyer, -delta, "faction discount")
		to_chat(buyer, span_notice("Friendly turf: $[abs(delta)] kicked back on [item_name]."))

/// --- Player actions ---

/datum/controller/subsystem/citynight/proc/claim_turf(mob/living/carbon/human/user)
	if(!city_night_mode() || !istype(user))
		return
	var/datum/city_night_district/district = get_district_at(user)
	if(!district)
		to_chat(user, span_warning("This ground is not a mapped district."))
		return
	var/ally = get_allegiance(user)
	if(ally == CITY_NIGHT_FACTION_INDEPENDENT)
		to_chat(user, span_warning("Swear to a faction in City Status before you claim turf."))
		return
	if(length(district.living_patrols()) > 1 && district.controlling_faction != ally)
		to_chat(user, span_warning("Patrols still hold [district.name]. Thin them out first."))
		return
	district.player_claimed = TRUE
	district.adjust_influence(ally, 18)
	district.adjust_influence(district.controlling_faction, -10)
	adjust_faction_reputation(user, ally, 8)
	adjust_heat(user, 5, "claiming turf")
	set_campaign_flag(user, "claimed_[district.id]", TRUE)
	to_chat(user, span_greenannounce("You claim [district.name] for [city_night_faction_name(ally)]."))

/datum/controller/subsystem/citynight/proc/collect_tribute(mob/living/carbon/human/user)
	if(!city_night_mode() || !istype(user))
		return
	var/datum/city_night_district/district = get_district_at(user)
	if(!district)
		return
	if(world.time < district.last_tribute + 3 MINUTES)
		to_chat(user, span_warning("[district.name] has already paid recently."))
		return
	var/ally = get_allegiance(user)
	var/rep = get_faction_reputation(user, district.controlling_faction)
	if(!district.player_claimed && ally != district.controlling_faction && rep < CITY_NIGHT_REP_KNOWN)
		to_chat(user, span_warning("This block does not pay you. Claim it, swear to its masters, or earn their regard."))
		return
	var/datum/city_night_faction/faction = get_faction(district.controlling_faction)
	var/payout = round(district.tribute_base * (faction?.tribute_mod || 1) * (district.player_claimed ? 1.25 : 1))
	district.last_tribute = world.time
	single_player_pay(user, payout, "district tribute")
	set_campaign_flag(user, "tribute_[district.id]", TRUE)
	adjust_heat(user, 2, "collecting tribute")
	to_chat(user, span_greenannounce("[district.name] pays $[payout] tribute."))

/datum/controller/subsystem/citynight/proc/intimidate_district(mob/living/carbon/human/user)
	if(!city_night_mode() || !istype(user))
		return
	var/datum/city_night_district/district = get_district_at(user)
	if(!district)
		return
	var/threat = 1
	if(user.get_active_held_item())
		threat += 1
	if(user.combat_mode)
		threat += 1
	if(get_heat(user) >= CITY_NIGHT_HEAT_UNEASY)
		threat += 1
	if(threat < 2)
		to_chat(user, span_warning("Nobody on this block believes you yet. Draw steel or bring a worse reputation."))
		return
	var/ally = get_allegiance(user)
	district.adjust_influence(district.controlling_faction, -7)
	if(ally != CITY_NIGHT_FACTION_INDEPENDENT)
		district.adjust_influence(ally, 6)
	adjust_heat(user, 4, "intimidation")
	set_campaign_flag(user, "intimidated_[district.id]", TRUE)
	for(var/mob/living/carbon/human/npc/witness in oviewers(6, user))
		remember_npc(witness, CITY_NIGHT_MEMORY_THREATENED, "[user.real_name] leaned on [district.name].", 1)
	to_chat(user, span_notice("You lean on [district.name]. Influence shifts. People remember."))

/datum/controller/subsystem/citynight/proc/swear_allegiance(mob/living/carbon/human/user)
	var/list/options = list("Independent")
	for(var/faction_id in GLOB.city_night_faction_ids)
		options += city_night_faction_name(faction_id)
	var/choice = tgui_input_list(user, "Who do you run with tonight?", "Allegiance", options)
	if(!choice)
		return
	if(choice == "Independent")
		set_allegiance(user, CITY_NIGHT_FACTION_INDEPENDENT)
		to_chat(user, span_notice("You fly no flag."))
		return
	for(var/faction_id in GLOB.city_night_faction_ids)
		if(city_night_faction_name(faction_id) == choice)
			set_allegiance(user, faction_id)
			adjust_faction_reputation(user, faction_id, 5)
			to_chat(user, span_notice("You run with [choice]. Their enemies will notice."))
			return

/datum/controller/subsystem/citynight/proc/bribe_heat(mob/living/carbon/human/user)
	var/cost = 50 + get_heat(user)
	if(!SSsingleplayer.charge_patient(user, cost))
		return
	adjust_heat(user, -18, "bribe")
	adjust_faction_reputation(user, CITY_NIGHT_FACTION_SFPD, 4)
	to_chat(user, span_notice("Cash changes hands. Radios get quieter. Heat is now [get_heat(user)]."))

/// --- Hooks from the world ---

/datum/controller/subsystem/citynight/proc/on_crime_reported(datum/source, crime, turf/location)
	SIGNAL_HANDLER
	if(!city_night_mode())
		return
	for(var/mob/living/carbon/human/player as anything in GLOB.player_list)
		if(!player.client)
			continue
		if(location && get_dist(player, location) > 12)
			continue
		var/add = 3
		if(crime == CRIME_MURDER)
			add = 10
		else if(crime == CRIME_FIREFIGHT || crime == CRIME_GUNSHOTS)
			add = 6
		adjust_heat(player, add, crime)

/datum/controller/subsystem/citynight/proc/on_masquerade_breach(mob/living/player)
	if(!city_night_mode() || !player)
		return
	adjust_heat(player, 8 + city_night_witness_count(player, player), "Masquerade breach")
	adjust_faction_reputation(player, CITY_NIGHT_FACTION_CAMARILLA, -4)
	adjust_faction_reputation(player, CITY_NIGHT_FACTION_HUNTERS, -3)

/datum/controller/subsystem/citynight/proc/on_npc_died(mob/living/carbon/human/npc/victim)
	SIGNAL_HANDLER
	if(!city_night_mode() || !istype(victim))
		return
	var/witnesses = city_night_witness_count(victim, victim)
	for(var/mob/living/carbon/human/player as anything in GLOB.player_list)
		if(!player.client)
			continue
		if(victim.last_attacker != player && get_dist(player, victim) > 8)
			continue
		adjust_heat(player, 6 + witnesses, "body on the street")
		for(var/mob/living/carbon/human/npc/witness in viewers(7, victim))
			if(witness == victim)
				continue
			remember_npc(witness, CITY_NIGHT_MEMORY_KILLED_FRIEND, "[player.real_name] left [victim.real_name] dead.", 1)

/datum/controller/subsystem/citynight/proc/on_npc_attacked(mob/living/carbon/human/npc/victim, atom/attacker)
	SIGNAL_HANDLER
	if(!city_night_mode() || !ishuman(attacker))
		return
	var/mob/living/carbon/human/player = attacker
	if(!player.client)
		return
	remember_npc(victim, CITY_NIGHT_MEMORY_ATTACKED, "[player.real_name] put hands on me.", 1)
	adjust_heat(player, 2, "assault")

/datum/controller/subsystem/citynight/proc/on_npc_helped(mob/living/carbon/human/npc/subject, mob/living/helper)
	SIGNAL_HANDLER
	if(!city_night_mode() || !ishuman(helper))
		return
	var/mob/living/carbon/human/player = helper
	if(!player.client)
		return
	remember_npc(subject, CITY_NIGHT_MEMORY_HELPED, "[player.real_name] helped me.", 1)
	adjust_heat(player, -1, "helped a witness")

/datum/controller/subsystem/citynight/proc/on_npc_sucked(mob/living/carbon/human/npc/victim)
	SIGNAL_HANDLER
	if(!city_night_mode())
		return
	var/mob/living/carbon/human/feeder = victim.pulledby
	if(!istype(feeder) || !feeder.client)
		for(var/mob/living/carbon/human/player as anything in GLOB.player_list)
			if(player.client && get_dist(player, victim) <= 1)
				feeder = player
				break
	if(!istype(feeder) || !feeder.client)
		return
	remember_npc(victim, CITY_NIGHT_MEMORY_FED_ON, "[feeder.real_name] fed on me.", 1)
	adjust_heat(feeder, 3 + city_night_witness_count(victim, feeder), "feeding")
	if(bond_stage_of(victim) >= CITY_NIGHT_BOND_SECOND)
		to_chat(feeder, span_warning("[victim.real_name] lets you drink. The bond makes it feel like a gift."))

/datum/controller/subsystem/citynight/proc/on_fed_on(mob/living/carbon/human/feeder, mob/living/carbon/human/npc/victim)
	if(!city_night_mode() || !istype(feeder) || !istype(victim))
		return
	var/datum/city_night_memory/memory = get_memory(victim)
	if(world.time < memory.last_feed_react + 20 SECONDS)
		return
	memory.last_feed_react = world.time
	memory.remember(CITY_NIGHT_MEMORY_FED_ON, "[feeder.real_name] fed on me.", 1)
	adjust_heat(feeder, 3 + city_night_witness_count(victim, feeder), "feeding")
	if(memory.bond_stage >= CITY_NIGHT_BOND_SECOND)
		to_chat(feeder, span_warning("[victim.real_name] lets you drink. The bond makes it feel like a gift."))

/datum/controller/subsystem/citynight/proc/on_stronghold_cleared(datum/single_player_stronghold/hold)
	if(!hold)
		return
	if(get_campaign_flag_global("cleared_[hold.id]"))
		return
	set_campaign_flag_global("cleared_[hold.id]", TRUE)
	var/district_id = city_night_district_id_for(hold.center)
	var/datum/city_night_district/district = get_district(district_id)
	if(!district)
		return
	var/faction_id = stronghold_faction(hold.id)
	district.adjust_influence(faction_id, -25)
	for(var/mob/living/carbon/human/player as anything in GLOB.player_list)
		if(!player.client)
			continue
		adjust_faction_reputation(player, faction_id, -10)
		var/ally = get_allegiance(player)
		if(ally != CITY_NIGHT_FACTION_INDEPENDENT)
			district.adjust_influence(ally, 15)
			adjust_faction_reputation(player, ally, 6)
		to_chat(player, span_notice("[hold.name] falls. [district.name] shifts under new pressure."))

/datum/controller/subsystem/citynight/proc/stronghold_faction(hold_id)
	switch(hold_id)
		if("tenderloin")
			return CITY_NIGHT_FACTION_GANGS
		if("hunters")
			return CITY_NIGHT_FACTION_HUNTERS
		if("sabbat")
			return CITY_NIGHT_FACTION_SABBAT
		if("triad")
			return CITY_NIGHT_FACTION_KUEI_JIN
		if("pentex")
			return CITY_NIGHT_FACTION_PENTEX
	return CITY_NIGHT_FACTION_GANGS

/datum/controller/subsystem/citynight/proc/sync_strongholds()
	if(!SSsingleplayer)
		return
	for(var/datum/single_player_stronghold/hold as anything in SSsingleplayer.strongholds)
		if(!hold.is_cleared())
			continue
		if(hold.cleared)
			on_stronghold_cleared(hold)

/datum/controller/subsystem/citynight/proc/get_campaign_flag_global(flag_id)
	return !!campaign_flags[flag_id]

/datum/controller/subsystem/citynight/proc/set_campaign_flag_global(flag_id, value = TRUE)
	campaign_flags[flag_id] = value

/datum/controller/subsystem/citynight/proc/on_night_contract_complete(mob/living/carbon/human/hunter, datum/single_player_contract/contract)
	if(!city_night_mode() || !hunter || !contract)
		return
	adjust_heat(hunter, -2, "finished work")
	var/datum/city_night_district/district = get_district_at(hunter)
	if(district)
		adjust_faction_reputation(hunter, district.controlling_faction, 2)
	if(contract.category == SINGLE_PLAYER_CONTRACT_STRONGHOLD)
		sync_strongholds()

/datum/controller/subsystem/citynight/proc/maybe_skirmish()
	if(world.time < next_skirmish)
		return
	next_skirmish = world.time + rand(120 SECONDS, 190 SECONDS)
	var/datum/city_night_district/district = pick(districts)
	var/datum/city_night_faction/faction = get_faction(district.controlling_faction)
	var/rival = pick(faction?.rivals || list(CITY_NIGHT_FACTION_GANGS))
	announce_event("Skirmish in [district.name]: [city_night_faction_name(district.controlling_faction)] against [city_night_faction_name(rival)].")
	spawn_skirmish(district, district.controlling_faction, rival, null)

/datum/controller/subsystem/citynight/proc/refresh_city_contracts()
	if(!SSsingleplayer)
		return
	for(var/datum/single_player_contract/contract as anything in SSsingleplayer.active_contracts)
		contract.refresh_progress()

/datum/controller/subsystem/citynight/proc/talk_memory(mob/living/carbon/human/user, mob/living/carbon/human/npc/subject)
	if(!city_night_mode() || !istype(user) || !istype(subject))
		return
	var/datum/city_night_memory/memory = get_memory(subject)
	to_chat(user, span_notice("[subject.real_name]: [memory.mood_line()]"))
	if(memory.bond_stage)
		to_chat(user, span_info("Blood bond stage [memory.bond_stage]/3."))
	if(length(memory.known_rumors))
		to_chat(user, span_info("They mutter: \"[pick(memory.known_rumors)]\""))
	var/datum/city_night_district/district = get_district_at(subject)
	if(district)
		to_chat(user, span_info("[district.control_line()]. Phase: [city_night_phase()]."))
	if(memory.disposition <= -40 && !npc_is_bound_to(subject, user))
		subject.realistic_say("I remember you. Don't come closer.")
	else if(memory.disposition >= 25 || memory.bond_stage >= CITY_NIGHT_BOND_SECOND)
		subject.realistic_say(pick("You're alright.", "I can get you a quieter door.", "Ask, if it's you."))
		if(prob(50) && length(memory.known_rumors))
			to_chat(user, span_notice("A loyal rumor: [pick(memory.known_rumors)]"))
