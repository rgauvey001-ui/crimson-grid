SUBSYSTEM_DEF(singleplayer)
	name = "Single Player"
	wait = 5 SECONDS
	runlevels = RUNLEVEL_GAME
	ss_flags = SS_BACKGROUND

	var/initialized_night = FALSE
	var/list/available_contracts = list()
	var/list/active_contracts = list()
	var/list/strongholds = list()
	var/list/contacts = list()
	var/list/reputation = list()
	var/list/stake_recovery = list()
	var/list/ui_by_user = list()
	var/contract_counter = 0
	var/next_roam = 0
	var/turf/hub_turf

/datum/controller/subsystem/singleplayer/Initialize()
	RegisterSignal(SSticker, COMSIG_TICKER_ROUND_STARTING, PROC_REF(on_round_start))
	return SS_INIT_SUCCESS

/datum/controller/subsystem/singleplayer/fire(resumed)
	if(!single_player_mode() || !initialized_night)
		return
	process_softlocks()
	refresh_all_contracts()
	if(single_player_random_attacks() && world.time >= next_roam)
		spawn_roaming_threat()
		next_roam = world.time + rand(90 SECONDS, 150 SECONDS)

/datum/controller/subsystem/singleplayer/proc/on_round_start()
	SIGNAL_HANDLER
	if(!single_player_mode() || initialized_night)
		return
	INVOKE_ASYNC(src, PROC_REF(setup_night))

/datum/controller/subsystem/singleplayer/proc/setup_night()
	initialized_night = TRUE
	hub_turf = find_hub_turf()
	spawn_hub()
	unlock_shops()
	spawn_contacts()
	spawn_strongholds()
	seed_contracts()
	spawn_extra_street_life()
	next_roam = world.time + 60 SECONDS
	for(var/mob/living/player as anything in GLOB.player_list)
		to_chat(player, span_boldnotice("Single-player night: find the Night Fixer, use Night Contracts, and follow leads to enemy strongholds."))
		to_chat(player, span_notice("The fog is thick, the clubs are loud, and nobody is coming to pull a stake out of your chest."))

/datum/controller/subsystem/singleplayer/proc/find_hub_turf()
	if(length(SSjob.latejoin_trackers))
		var/turf/late = get_turf(pick(SSjob.latejoin_trackers))
		if(late)
			return late
	for(var/mob/living/player as anything in GLOB.player_list)
		var/turf/player_turf = get_turf(player)
		if(player_turf)
			return player_turf
	return single_player_find_turf(list(/area/vtm/outside), null, 0)

/datum/controller/subsystem/singleplayer/proc/spawn_hub()
	if(!hub_turf)
		return
	var/turf/fixer_turf = single_player_nearby_turf(hub_turf, 2) || hub_turf
	var/turf/clinic_turf = single_player_nearby_turf(hub_turf, 3) || hub_turf
	var/turf/board_turf = single_player_nearby_turf(hub_turf, 2) || hub_turf
	new /mob/living/carbon/human/npc/single_player_fixer(fixer_turf)
	new /mob/living/carbon/human/npc/single_player_clinic_aide(clinic_turf)
	new /obj/structure/single_player_clinic(clinic_turf)
	new /obj/structure/single_player_contract_board(board_turf)

/datum/controller/subsystem/singleplayer/proc/unlock_shops()
	for(var/obj/structure/retail/shop in world)
		shop.owner_needed = FALSE

/datum/controller/subsystem/singleplayer/proc/spawn_contacts()
	var/list/ids = list("club", "informant", "dealer", "kindred", "hunter", "dock", "cop")
	var/list/area_types = list(
		/area/vtm/outside/ghetto,
		/area/vtm/outside/chinatown,
		/area/vtm/outside/fishermanswharf,
		/area/vtm/outside/northbeach,
		/area/vtm/outside/financialdistrict,
		/area/vtm/outside/pacificheights/industrial,
		/area/vtm/outside,
	)
	for(var/persona_id in ids)
		var/turf/spot = single_player_find_turf(area_types, hub_turf, 12)
		if(!spot)
			spot = single_player_nearby_turf(hub_turf, 6) || hub_turf
		if(!spot)
			continue
		new /mob/living/carbon/human/npc/single_player_contact(spot, persona_id)

/datum/controller/subsystem/singleplayer/proc/spawn_extra_street_life()
	var/list/area_types = list(/area/vtm/outside, /area/vtm/outside/ghetto, /area/vtm/outside/chinatown)
	for(var/i in 1 to 10)
		var/turf/spot = single_player_find_turf(area_types, null, 0)
		if(!spot)
			continue
		var/mob_type = pick(
			/mob/living/carbon/human/npc/walkby,
			/mob/living/carbon/human/npc/hobo,
			/mob/living/carbon/human/npc/business,
		)
		new mob_type(spot)

/datum/controller/subsystem/singleplayer/proc/spawn_strongholds()
	spawn_one_stronghold("tenderloin", "Tenderloin Crew House", "street gang", /mob/living/carbon/human/npc/single_player_hostile/gang, /mob/living/carbon/human/npc/single_player_hostile/gang/leader, list(/area/vtm/outside/ghetto, /area/vtm/outside/fishermanswharf/ghetto), list(/obj/item/gun/ballistic/revolver/darkpack/snub))
	spawn_one_stronghold("hunters", "Hunter Cell Safehouse", "hunter cell", /mob/living/carbon/human/npc/single_player_hostile/hunter, /mob/living/carbon/human/npc/single_player_hostile/hunter/leader, list(/area/vtm/outside/pacificheights, /area/vtm/outside/northbeach), list(/obj/item/vampire_stake, /obj/item/gun/ballistic/automatic/pistol/darkpack/m1911))
	spawn_one_stronghold("sabbat", "Sabbat Warren", "Sabbat pack", /mob/living/carbon/human/npc/single_player_hostile/sabbat, /mob/living/carbon/human/npc/single_player_hostile/sabbat/leader, list(/area/vtm/outside/pacificheights/industrial, /area/vtm/outside/ghetto), list(/obj/item/melee/baseball_bat/vamp))
	spawn_one_stronghold("triad", "Triad Counting Room", "triad crew", /mob/living/carbon/human/npc/single_player_hostile/triad, /mob/living/carbon/human/npc/single_player_hostile/triad/leader, list(/area/vtm/outside/chinatown), list(/obj/item/gun/ballistic/automatic/pistol/darkpack/m1911))
	spawn_one_stronghold("pentex", "Pentex Night Site", "Pentex contractors", /mob/living/carbon/human/npc/single_player_hostile/pentex, /mob/living/carbon/human/npc/single_player_hostile/pentex/leader, list(/area/vtm/outside/financialdistrict, /area/vtm/outside/pacificheights/industrial), list(/obj/item/gun/ballistic/automatic/darkpack/ar15))

/datum/controller/subsystem/singleplayer/proc/spawn_one_stronghold(id, hold_name, faction_label, guard_type, leader_type, list/area_types, list/loot)
	var/turf/center = single_player_find_turf(area_types, hub_turf, 20)
	if(!center)
		center = single_player_find_turf(list(/area/vtm/outside), hub_turf, 15)
	if(!center)
		return

	var/datum/single_player_stronghold/hold = new()
	hold.id = id
	hold.name = hold_name
	hold.faction_label = faction_label
	hold.center = center
	strongholds += hold

	var/mob/living/carbon/human/npc/single_player_hostile/leader = new leader_type(center)
	leader.hold = hold
	leader.is_leader = TRUE
	hold.leader = leader
	hold.guards += leader

	for(var/i in 1 to 3)
		var/turf/guard_turf = single_player_nearby_turf(center, 2) || center
		var/mob/living/carbon/human/npc/single_player_hostile/guard = new guard_type(guard_turf)
		guard.hold = hold
		hold.guards += guard

	if(id == "sabbat" || id == "pentex")
		new /mob/living/basic/szlachta(single_player_nearby_turf(center, 2) || center)

	var/obj/structure/closet/crate/single_player_cache/cache = new(single_player_nearby_turf(center, 1) || center)
	cache.hold = hold
	cache.name = "[hold_name] cache"
	cache.fill_loot(loot)
	hold.cache = cache

	var/obj/item/paper/note = new(center)
	note.name = "rain-soaked warning"
	note.add_raw_text("<b>[hold_name]</b><br>[faction_label] hold this ground. The cache stays sealed until the leader and crew are down.")

/datum/controller/subsystem/singleplayer/proc/seed_contracts()
	available_contracts.Cut()
	for(var/i in 1 to SINGLE_PLAYER_BOARD_SIZE)
		available_contracts += make_contract()

/datum/controller/subsystem/singleplayer/proc/make_contract()
	contract_counter++
	var/datum/single_player_contract/contract = new()
	contract.id = "C[contract_counter]"
	var/roll = rand(1, 6)
	switch(roll)
		if(1)
			build_bounty_contract(contract)
		if(2)
			build_stronghold_contract(contract)
		if(3)
			build_retrieval_contract(contract)
		if(4)
			build_hunt_contract(contract)
		if(5)
			build_delivery_contract(contract)
		else
			build_feeding_contract(contract)
	return contract

/datum/controller/subsystem/singleplayer/proc/build_bounty_contract(datum/single_player_contract/contract)
	var/turf/spot = single_player_find_turf(list(/area/vtm/outside/ghetto, /area/vtm/outside), hub_turf, 10) || hub_turf
	var/mark_name = pick("Razor", "Needle", "Crowbar", "Saintless")
	contract.category = SINGLE_PLAYER_CONTRACT_BOUNTY
	contract.title = "Bounty: [mark_name]"
	contract.description = "A street shooter has been making noise for the wrong people. Put them down. Last seen [single_player_direction_hint(hub_turf, spot)]."
	contract.pending_target_type = /mob/living/carbon/human/npc/single_player_hostile/gang
	contract.pending_target_turf = spot
	contract.pending_target_name = mark_name
	contract.target = null
	contract.reward_cash = rand(160, 240)
	contract.reward_reputation = 1
	contract.reward_items = list(/obj/item/storage/medkit/darkpack/ifak)

/datum/controller/subsystem/singleplayer/proc/build_stronghold_contract(datum/single_player_contract/contract)
	var/datum/single_player_stronghold/hold = pick_uncleared_stronghold()
	if(!hold)
		build_bounty_contract(contract)
		return
	contract.category = SINGLE_PLAYER_CONTRACT_STRONGHOLD
	contract.title = "Raid: [hold.name]"
	contract.description = "[hold.faction_label] are dug in. Clear the leader and crew, then crack the cache. [single_player_direction_hint(hub_turf, hold.center)]."
	contract.target = hold
	contract.reward_cash = rand(250, 400)
	contract.reward_reputation = 2
	contract.reward_items = list(/obj/item/reagent_containers/blood, /obj/item/storage/medkit/darkpack/standard)

/datum/controller/subsystem/singleplayer/proc/build_retrieval_contract(datum/single_player_contract/contract)
	var/turf/spot = single_player_find_turf(list(/area/vtm/outside, /area/vtm/outside/chinatown, /area/vtm/outside/financialdistrict), hub_turf, 8) || hub_turf
	var/obj/item/single_player_intel/intel = new(spot)
	contract.category = SINGLE_PLAYER_CONTRACT_RETRIEVAL
	contract.title = "Retrieve a sealed packet"
	contract.description = "Somebody left Masquerade trouble in paper form. Recover it from [single_player_direction_hint(hub_turf, intel)] and bring it back unread if you can stand it."
	contract.needed_item = intel
	contract.target = intel
	contract.reward_cash = rand(140, 220)
	contract.reward_reputation = 1
	contract.reward_items = list(/obj/item/stack/dollar/fifty)

/datum/controller/subsystem/singleplayer/proc/build_hunt_contract(datum/single_player_contract/contract)
	var/turf/spot = single_player_find_turf(list(/area/vtm/outside/forest, /area/vtm/outside/pacificheights/forest, /area/vtm/outside), hub_turf, 12) || hub_turf
	var/beast_type = pick(/mob/living/basic/szlachta, /mob/living/basic/zombie/darkpack)
	contract.category = SINGLE_PLAYER_CONTRACT_HUNT
	contract.title = "Hunt: unmarked beast"
	contract.description = "Something that should not be walking the city is walking it anyway. Kill it. Last sign [single_player_direction_hint(hub_turf, spot)]."
	contract.pending_target_type = beast_type
	contract.pending_target_turf = spot
	contract.target = null
	contract.reward_cash = rand(150, 230)
	contract.reward_reputation = 1
	contract.reward_items = list(/obj/item/reagent_containers/blood)

/datum/controller/subsystem/singleplayer/proc/build_delivery_contract(datum/single_player_contract/contract)
	var/turf/drop_turf = single_player_find_turf(list(/area/vtm/outside, /area/vtm/outside/fishermanswharf), hub_turf, 10) || hub_turf
	var/obj/effect/landmark/single_player_drop/drop = new(drop_turf)
	var/obj/item/single_player_package/package = new(hub_turf)
	contract.category = SINGLE_PLAYER_CONTRACT_DELIVERY
	contract.title = "Dead drop on the waterfront"
	contract.description = "Take Moth's parcel to a quiet drop. No questions, no opening it. Drop is [single_player_direction_hint(hub_turf, drop)]."
	contract.needed_item = package
	contract.turn_in = drop
	contract.target = drop
	contract.reward_cash = rand(120, 180)
	contract.reward_reputation = 1

/datum/controller/subsystem/singleplayer/proc/build_feeding_contract(datum/single_player_contract/contract)
	contract.category = SINGLE_PLAYER_CONTRACT_FEEDING
	contract.title = "Quiet the Beast"
	contract.description = "The Fixer wants you functional, not frenzying in a club doorway. Feed until your blood pool is at least 4, then come back."
	contract.reward_cash = rand(90, 140)
	contract.reward_reputation = 1
	contract.reward_items = list(/obj/item/reagent_containers/blood)

/datum/controller/subsystem/singleplayer/proc/open_contracts(mob/living/carbon/human/user)
	if(!single_player_mode() || !istype(user))
		return
	var/datum/single_player_contract_ui/ui = ui_by_user[user]
	if(!ui)
		ui = new(user)
		ui_by_user[user] = ui
	ui.show()

/datum/controller/subsystem/singleplayer/proc/accept_contract(mob/living/carbon/human/user, contract_id)
	if(count_active(user) >= SINGLE_PLAYER_MAX_ACTIVE_CONTRACTS)
		to_chat(user, span_warning("You already have enough night work."))
		return
	var/datum/single_player_contract/contract = find_contract(contract_id)
	if(!contract || contract.status != SINGLE_PLAYER_CONTRACT_AVAILABLE)
		return
	available_contracts -= contract
	active_contracts += contract
	contract.assign_to(user)
	if(contract.category == SINGLE_PLAYER_CONTRACT_DELIVERY && contract.needed_item)
		single_player_give_item(user, contract.needed_item)
	to_chat(user, span_notice("Accepted: [contract.title]. [contract.description]"))
	announce_tracking(user)

/datum/controller/subsystem/singleplayer/proc/turn_in_contract(mob/living/carbon/human/user, contract_id)
	var/datum/single_player_contract/contract = find_contract(contract_id)
	if(!contract || contract.owner() != user)
		return
	contract.complete_for(user)

/datum/controller/subsystem/singleplayer/proc/abandon_contract(mob/living/carbon/human/user, contract_id)
	var/datum/single_player_contract/contract = find_contract(contract_id)
	if(!contract || contract.owner() != user)
		return
	active_contracts -= contract
	contract.clear_spawned_target()
	contract.status = SINGLE_PLAYER_CONTRACT_AVAILABLE
	contract.owner_ref = null
	available_contracts += contract
	to_chat(user, span_warning("You walk away from [contract.title]."))

/datum/controller/subsystem/singleplayer/proc/replace_finished_contract(datum/single_player_contract/finished)
	active_contracts -= finished
	available_contracts += make_contract()

/datum/controller/subsystem/singleplayer/proc/find_contract(contract_id)
	for(var/datum/single_player_contract/contract as anything in available_contracts + active_contracts)
		if(contract.id == contract_id)
			return contract
	return null

/datum/controller/subsystem/singleplayer/proc/count_active(mob/living/carbon/human/user)
	var/count = 0
	for(var/datum/single_player_contract/contract as anything in active_contracts)
		if(contract.owner() == user && contract.status != SINGLE_PLAYER_CONTRACT_DONE)
			count++
	return count

/datum/controller/subsystem/singleplayer/proc/refresh_all_contracts()
	for(var/datum/single_player_contract/contract as anything in active_contracts)
		contract.refresh_progress()
	for(var/datum/single_player_stronghold/hold as anything in strongholds)
		hold.is_cleared()

/datum/controller/subsystem/singleplayer/proc/announce_tracking(mob/living/carbon/human/user)
	refresh_all_contracts()
	to_chat(user, span_boldnotice("Night work tracker"))
	var/any = FALSE
	for(var/datum/single_player_contract/contract as anything in active_contracts)
		if(contract.owner() != user)
			continue
		any = TRUE
		to_chat(user, span_notice("[contract.title]: [contract.progress_text]"))
	if(!any)
		to_chat(user, span_notice("No active contracts. Uncleared strongholds:"))
		for(var/datum/single_player_stronghold/hold as anything in strongholds)
			if(hold.is_cleared())
				continue
			to_chat(user, span_notice("- [hold.name] ([hold.faction_label]): [single_player_direction_hint(user, hold.center)]"))

/datum/controller/subsystem/singleplayer/proc/get_reputation(mob/living/carbon/human/user)
	return reputation[user.ckey] || 0

/datum/controller/subsystem/singleplayer/proc/adjust_reputation(mob/living/carbon/human/user, amount)
	if(!user?.ckey)
		return
	reputation[user.ckey] = get_reputation(user) + amount

/datum/controller/subsystem/singleplayer/proc/pick_uncleared_stronghold()
	var/list/open_holds = list()
	for(var/datum/single_player_stronghold/hold as anything in strongholds)
		if(!hold.is_cleared())
			open_holds += hold
	if(!length(open_holds))
		return null
	return pick(open_holds)

/datum/controller/subsystem/singleplayer/proc/pick_available_contract()
	if(!length(available_contracts))
		return null
	return pick(available_contracts)

/datum/controller/subsystem/singleplayer/proc/spawn_roaming_threat()
	var/turf/spot = single_player_find_turf(list(/area/vtm/outside/ghetto, /area/vtm/outside/pacificheights/industrial, /area/vtm/outside), hub_turf, 18)
	if(!spot)
		return
	if(prob(50))
		var/mob/living/carbon/human/npc/single_player_hostile/gang/thug = new(spot)
		thug.staying = FALSE
		thug.name = "roaming collector"
	else
		new /mob/living/basic/szlachta(spot)
	for(var/mob/living/player as anything in GLOB.player_list)
		if(get_dist(player, spot) < 40)
			to_chat(player, span_warning("Something ugly is moving through the fog near [get_area_name(spot, TRUE)]."))
