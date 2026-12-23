/datum/solo_campaign_haven
	var/id
	var/site_name
	var/district
	var/owner_ckey
	var/owner_slot = 0
	var/tier = 0
	var/list/upgrades = list()
	var/list/storage_items = list()
	var/blood_units = 0
	var/raid_damage = 0
	var/turf/center
	var/obj/structure/solo_campaign_haven_plaque/plaque
	var/obj/structure/closet/solo_campaign_haven_storage/storage
	var/obj/structure/closet/crate/freezer/solo_campaign_blood_vault/blood_vault
	var/obj/structure/closet/crate/coffin/solo_campaign_haven_coffin/coffin
	var/obj/structure/bed/solo_campaign_haven_cot/cot
	var/obj/structure/table/solo_campaign_haven_workshop/workshop
	var/list/area_types = list()

/datum/solo_campaign_haven/proc/tier_name()
	switch(tier)
		if(SOLO_CAMPAIGN_HAVEN_SQUAT)
			return "claimed squat"
		if(SOLO_CAMPAIGN_HAVEN_APARTMENT)
			return "night apartment"
		if(SOLO_CAMPAIGN_HAVEN_TOWNHOUSE)
			return "townhouse haven"
		if(SOLO_CAMPAIGN_HAVEN_ESTATE)
			return "warded estate"
		if(SOLO_CAMPAIGN_HAVEN_SANCTUM)
			return "inner sanctum"
	return "unclaimed rooms"

/datum/solo_campaign_haven/proc/claim_cost()
	switch(id)
		if("tenderloin")
			return 120
		if("chinatown")
			return 180
		if("northbeach")
			return 220
		if("wharf")
			return 200
		if("industrial")
			return 160
		if("heights")
			return 400
		if("financial")
			return 480
		if("oakland")
			return 150
	return 200

/datum/solo_campaign_haven/proc/upgrade_level(upgrade_id)
	return upgrades[upgrade_id] || 0

/datum/solo_campaign_haven/proc/upgrade_cost(upgrade_id)
	var/level = upgrade_level(upgrade_id) + 1
	var/base = 80
	switch(upgrade_id)
		if(SOLO_CAMPAIGN_UPGRADE_SECURITY)
			base = 90
		if(SOLO_CAMPAIGN_UPGRADE_STORAGE)
			base = 70
		if(SOLO_CAMPAIGN_UPGRADE_BLOOD)
			base = 85
		if(SOLO_CAMPAIGN_UPGRADE_COFFIN)
			base = 75
		if(SOLO_CAMPAIGN_UPGRADE_WORKSHOP)
			base = 95
	return round(base * level)

/datum/solo_campaign_haven/proc/can_access(mob/living/user)
	if(!owner_ckey)
		return FALSE
	if(!user?.ckey)
		return FALSE
	return user.ckey == owner_ckey

/datum/solo_campaign_haven/proc/to_list()
	return list(
		"id" = id,
		"site_name" = site_name,
		"district" = district,
		"tier" = tier,
		"upgrades" = upgrades.Copy(),
		"storage_items" = storage_items.Copy(),
		"blood_units" = blood_units,
		"raid_damage" = raid_damage,
	)

/datum/solo_campaign_haven/proc/from_list(list/data)
	if(!islist(data))
		return
	tier = solo_campaign_sanitize_number(data["tier"], tier)
	if(islist(data["upgrades"]))
		upgrades = data["upgrades"].Copy()
	if(islist(data["storage_items"]))
		storage_items = data["storage_items"].Copy()
	blood_units = solo_campaign_sanitize_number(data["blood_units"], 0)
	raid_damage = solo_campaign_sanitize_number(data["raid_damage"], 0)

/datum/solo_campaign_haven/proc/interact_plaque(mob/living/carbon/human/user)
	if(!owner_ckey)
		var/choice = tgui_alert(user, "[site_name] is empty, damp, and for sale. Claim it for $[claim_cost()]?", "Haven Claim", list("Claim", "Leave"))
		if(choice == "Claim")
			SSsolo_campaign.claim_haven(user, src)
		return
	if(!can_access(user))
		to_chat(user, span_warning("Someone else's locks. Someone else's problem."))
		return
	SSsolo_campaign.open_haven_menu(user, src)

/datum/controller/subsystem/solo_campaign/proc/spawn_haven_sites()
	if(length(havens))
		return
	spawn_one_haven_site("tenderloin", "Tenderloin Walk-up", "Tenderloin", list(/area/vtm/interior/house, /area/vtm/outside/ghetto, /area/vtm/outside))
	spawn_one_haven_site("chinatown", "Chinatown Basement", "Chinatown", list(/area/vtm/interior, /area/vtm/outside/chinatown, /area/vtm/outside))
	spawn_one_haven_site("northbeach", "North Beach Flat", "North Beach", list(/area/vtm/interior/house, /area/vtm/outside/northbeach, /area/vtm/outside))
	spawn_one_haven_site("wharf", "Wharf Loft", "Fisherman's Wharf", list(/area/vtm/interior, /area/vtm/outside/fishermanswharf, /area/vtm/outside))
	spawn_one_haven_site("industrial", "Industrial Cut Warehouse", "Industrial", list(/area/vtm/outside/pacificheights/industrial, /area/vtm/outside))
	spawn_one_haven_site("heights", "Pacific Heights Townhouse", "Pacific Heights", list(/area/vtm/interior/house, /area/vtm/outside/pacificheights, /area/vtm/outside))
	spawn_one_haven_site("financial", "Financial District Suite", "Financial District", list(/area/vtm/interior, /area/vtm/outside/financialdistrict, /area/vtm/outside))
	spawn_one_haven_site("oakland", "Oakland Bolt-hole", "Oakland", list(/area/vtm/interior/house/oakland, /area/vtm/interior/house, /area/vtm/outside))

/datum/controller/subsystem/solo_campaign/proc/spawn_one_haven_site(site_id, site_name, district, list/area_types)
	var/turf/spot = solo_campaign_find_haven_turf(area_types)
	if(!spot)
		spot = single_player_find_turf(list(/area/vtm/outside), null, 0)
	if(!spot)
		return
	var/datum/solo_campaign_haven/haven = new()
	haven.id = site_id
	haven.site_name = site_name
	haven.district = district
	haven.area_types = area_types
	haven.center = spot
	haven.upgrades = list(
		SOLO_CAMPAIGN_UPGRADE_SECURITY = 0,
		SOLO_CAMPAIGN_UPGRADE_STORAGE = 0,
		SOLO_CAMPAIGN_UPGRADE_BLOOD = 0,
		SOLO_CAMPAIGN_UPGRADE_COFFIN = 0,
		SOLO_CAMPAIGN_UPGRADE_WORKSHOP = 0,
	)
	havens += haven
	build_haven_shell(haven)

/proc/solo_campaign_find_haven_turf(list/area_types)
	for(var/area_type in area_types)
		for(var/area/city_area as anything in GLOB.areas)
			if(!istype(city_area, area_type))
				continue
			if(city_area.outdoors && area_type != area_types[length(area_types)])
				continue
			for(var/turf/open/candidate as anything in city_area)
				if(!isopenturf(candidate) || candidate.density)
					continue
				var/blocked = FALSE
				for(var/obj/structure/blocker in candidate)
					if(blocker.density)
						blocked = TRUE
						break
				if(blocked)
					continue
				return candidate
	return single_player_find_turf(area_types, null, 0)

/datum/controller/subsystem/solo_campaign/proc/build_haven_shell(datum/solo_campaign_haven/haven)
	if(!haven?.center)
		return
	var/turf/plaque_turf = haven.center
	haven.plaque = new(plaque_turf)
	haven.plaque.haven = haven
	haven.plaque.name = "[haven.site_name] plaque"

	var/turf/storage_turf = single_player_nearby_turf(haven.center, 1) || haven.center
	haven.storage = new(storage_turf)
	haven.storage.haven = haven
	haven.storage.name = "[haven.site_name] cache"

	var/turf/cot_turf = single_player_nearby_turf(haven.center, 1) || haven.center
	haven.cot = new(cot_turf)
	haven.cot.haven = haven

/datum/controller/subsystem/solo_campaign/proc/claim_haven(mob/living/carbon/human/user, datum/solo_campaign_haven/haven)
	if(!haven || haven.owner_ckey)
		to_chat(user, span_warning("That haven is already claimed."))
		return
	var/datum/solo_campaign_record/record = load_record(user)
	if(!record)
		return
	if(owned_haven_count(user) >= 2)
		to_chat(user, span_warning("Two havens is already a Masquerade risk. Sell or keep what you have."))
		return
	var/cost = round(haven.claim_cost() * record.haven_discount())
	if(!solo_campaign_charge(user, cost, "haven claim"))
		return
	haven.owner_ckey = user.ckey
	haven.owner_slot = record.slot
	haven.tier = SOLO_CAMPAIGN_HAVEN_SQUAT
	haven.upgrades[SOLO_CAMPAIGN_UPGRADE_STORAGE] = 1
	haven.upgrades[SOLO_CAMPAIGN_UPGRADE_COFFIN] = 1
	apply_haven_upgrades(haven)
	sync_record_havens(record, user)
	record.add_xp(15, "claimed [haven.site_name]")
	record.adjust_reputation(SOLO_CAMPAIGN_FACTION_STREET, 1)
	save_record(record, TRUE)
	to_chat(user, span_greenannounce("You claim [haven.site_name]. A cache and a coffin are yours. Upgrade the rest before dawn makes promises."))

/datum/controller/subsystem/solo_campaign/proc/owned_haven_count(mob/living/carbon/human/user)
	var/count = 0
	for(var/datum/solo_campaign_haven/haven as anything in havens)
		if(haven.owner_ckey == user.ckey)
			count++
	return count

/datum/controller/subsystem/solo_campaign/proc/get_primary_haven(mob/living/carbon/human/user)
	for(var/datum/solo_campaign_haven/haven as anything in havens)
		if(haven.owner_ckey == user?.ckey)
			return haven
	return null

/datum/controller/subsystem/solo_campaign/proc/restore_player_havens(mob/living/carbon/human/user)
	var/datum/solo_campaign_record/record = load_record(user)
	if(!record)
		return
	for(var/list/saved as anything in record.havens)
		if(!islist(saved))
			continue
		var/datum/solo_campaign_haven/haven = find_haven(saved["id"])
		if(!haven)
			continue
		if(haven.owner_ckey && haven.owner_ckey != user.ckey)
			continue
		haven.owner_ckey = user.ckey
		haven.owner_slot = record.slot
		haven.from_list(saved)
		apply_haven_upgrades(haven)
		restore_haven_storage(haven)

/datum/controller/subsystem/solo_campaign/proc/find_haven(haven_id)
	for(var/datum/solo_campaign_haven/haven as anything in havens)
		if(haven.id == haven_id)
			return haven
	return null

/datum/controller/subsystem/solo_campaign/proc/apply_haven_upgrades(datum/solo_campaign_haven/haven)
	if(!haven?.center)
		return
	if(haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_COFFIN) >= 1 && !haven.coffin)
		var/turf/coffin_turf = single_player_nearby_turf(haven.center, 1) || haven.center
		haven.coffin = new(coffin_turf)
		haven.coffin.haven = haven
		haven.coffin.name = "[haven.site_name] coffin"
	if(haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_BLOOD) >= 1 && !haven.blood_vault)
		var/turf/vault_turf = single_player_nearby_turf(haven.center, 1) || haven.center
		haven.blood_vault = new(vault_turf)
		haven.blood_vault.haven = haven
		haven.blood_vault.blood_capacity = 3 + haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_BLOOD) * 2
		haven.blood_vault.blood_units = haven.blood_units
	else if(haven.blood_vault)
		haven.blood_vault.blood_capacity = 3 + haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_BLOOD) * 2
		haven.blood_vault.blood_units = haven.blood_units
	if(haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_WORKSHOP) >= 1 && !haven.workshop)
		var/turf/shop_turf = single_player_nearby_turf(haven.center, 1) || haven.center
		haven.workshop = new(shop_turf)
		haven.workshop.haven = haven
	if(haven.storage)
		haven.storage.storage_capacity = 20 + haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_STORAGE) * 10
		if(haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_SECURITY) >= 2)
			haven.storage.locked = FALSE
	if(haven.tier < SOLO_CAMPAIGN_HAVEN_APARTMENT && haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_SECURITY) >= 1)
		haven.tier = SOLO_CAMPAIGN_HAVEN_APARTMENT
	if(haven.tier < SOLO_CAMPAIGN_HAVEN_TOWNHOUSE && haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_STORAGE) >= 2 && haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_BLOOD) >= 1)
		haven.tier = SOLO_CAMPAIGN_HAVEN_TOWNHOUSE
	if(haven.tier < SOLO_CAMPAIGN_HAVEN_ESTATE && haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_SECURITY) >= 3)
		haven.tier = SOLO_CAMPAIGN_HAVEN_ESTATE
	if(haven.tier < SOLO_CAMPAIGN_HAVEN_SANCTUM && haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_WORKSHOP) >= 3 && haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_COFFIN) >= 3)
		haven.tier = SOLO_CAMPAIGN_HAVEN_SANCTUM

/datum/controller/subsystem/solo_campaign/proc/open_haven_menu(mob/living/carbon/human/user, datum/solo_campaign_haven/haven)
	var/list/options = list(
		"Upgrade security ($[haven.upgrade_cost(SOLO_CAMPAIGN_UPGRADE_SECURITY)])",
		"Upgrade storage ($[haven.upgrade_cost(SOLO_CAMPAIGN_UPGRADE_STORAGE)])",
		"Upgrade blood vault ($[haven.upgrade_cost(SOLO_CAMPAIGN_UPGRADE_BLOOD)])",
		"Upgrade coffin ($[haven.upgrade_cost(SOLO_CAMPAIGN_UPGRADE_COFFIN)])",
		"Upgrade workshop ($[haven.upgrade_cost(SOLO_CAMPAIGN_UPGRADE_WORKSHOP)])",
		"Rest here",
		"Leave",
	)
	var/choice = tgui_input_list(user, "[haven.site_name] — [haven.tier_name()]. Security [haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_SECURITY)].", "Haven", options)
	if(findtext(choice, "Upgrade security"))
		buy_haven_upgrade(user, haven, SOLO_CAMPAIGN_UPGRADE_SECURITY)
	else if(findtext(choice, "Upgrade storage"))
		buy_haven_upgrade(user, haven, SOLO_CAMPAIGN_UPGRADE_STORAGE)
	else if(findtext(choice, "Upgrade blood vault"))
		buy_haven_upgrade(user, haven, SOLO_CAMPAIGN_UPGRADE_BLOOD)
	else if(findtext(choice, "Upgrade coffin"))
		buy_haven_upgrade(user, haven, SOLO_CAMPAIGN_UPGRADE_COFFIN)
	else if(findtext(choice, "Upgrade workshop"))
		buy_haven_upgrade(user, haven, SOLO_CAMPAIGN_UPGRADE_WORKSHOP)
	else if(choice == "Rest here")
		rest_in_haven(user, haven, FALSE)

/datum/controller/subsystem/solo_campaign/proc/buy_haven_upgrade(mob/living/carbon/human/user, datum/solo_campaign_haven/haven, upgrade_id)
	if(!haven?.can_access(user))
		return
	if(haven.upgrade_level(upgrade_id) >= 3)
		to_chat(user, span_warning("That upgrade is already at its night-work limit."))
		return
	var/datum/solo_campaign_record/record = load_record(user)
	var/cost = round(haven.upgrade_cost(upgrade_id) * record.haven_discount())
	if(!solo_campaign_charge(user, cost, "haven upgrade"))
		return
	haven.upgrades[upgrade_id] = haven.upgrade_level(upgrade_id) + 1
	apply_haven_upgrades(haven)
	sync_record_havens(record, user)
	record.add_xp(8, "haven upgrade")
	save_record(record, TRUE)
	to_chat(user, span_notice("[haven.site_name] [upgrade_id] is now rank [haven.upgrade_level(upgrade_id)]."))

/datum/controller/subsystem/solo_campaign/proc/save_haven_storage(datum/solo_campaign_haven/haven)
	if(!haven?.storage)
		return
	haven.storage_items = list()
	for(var/obj/item/stored in haven.storage)
		haven.storage_items += list(list("type" = "[stored.type]", "name" = stored.name))
		if(length(haven.storage_items) >= haven.storage.storage_capacity)
			break
	var/mob/living/carbon/human/owner_mob = find_owner_mob(haven.owner_ckey)
	if(owner_mob)
		var/datum/solo_campaign_record/record = load_record(owner_mob)
		if(record)
			record.havens = list()
			for(var/datum/solo_campaign_haven/owned as anything in havens)
				if(owned.owner_ckey != owner_mob.ckey)
					continue
				if(owned.blood_vault)
					owned.blood_units = owned.blood_vault.blood_units
				record.havens += list(owned.to_list())
			record.mark_dirty()
			save_record(record)

/datum/controller/subsystem/solo_campaign/proc/restore_haven_storage(datum/solo_campaign_haven/haven)
	if(!haven?.storage || !length(haven.storage_items))
		return
	if(length(haven.storage.contents))
		return
	haven.storage.open(null, TRUE, FALSE)
	for(var/list/entry as anything in haven.storage_items)
		if(!islist(entry))
			continue
		var/item_path = text2path(entry["type"])
		if(!ispath(item_path, /obj/item))
			continue
		var/obj/item/spawned = new item_path(haven.storage)
		if(entry["name"])
			spawned.name = entry["name"]
	haven.storage.close()

/datum/controller/subsystem/solo_campaign/proc/sync_record_havens(datum/solo_campaign_record/record, mob/living/carbon/human/user)
	if(!record)
		return
	record.havens = list()
	for(var/datum/solo_campaign_haven/haven as anything in havens)
		if(haven.owner_ckey != (user?.ckey || record.ckey))
			continue
		if(haven.blood_vault)
			haven.blood_units = haven.blood_vault.blood_units
		save_haven_storage(haven)
		record.havens += list(haven.to_list())
	record.mark_dirty()

/datum/controller/subsystem/solo_campaign/proc/snapshot_havens(datum/solo_campaign_record/record)
	var/mob/living/carbon/human/user = record.owner()
	sync_record_havens(record, user)

/datum/controller/subsystem/solo_campaign/proc/find_owner_mob(owner_ckey)
	for(var/mob/living/carbon/human/player as anything in GLOB.player_list)
		if(player.ckey == owner_ckey)
			return player
	return null

/datum/controller/subsystem/solo_campaign/proc/rest_in_haven(mob/living/carbon/human/user, datum/solo_campaign_haven/haven, in_coffin)
	if(!istype(user) || !haven?.can_access(user))
		return
	var/datum/solo_campaign_record/record = load_record(user)
	var/heal = in_coffin ? 20 : 10
	if(record?.has_perk(SOLO_CAMPAIGN_PERK_IRON_COFFIN))
		heal += 10
	if(haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_COFFIN) >= 2)
		heal += 8
	user.adjust_brute_loss(-heal)
	user.adjust_fire_loss(-heal)
	if(solo_campaign_is_predator(user) && user.bloodpool < user.maxbloodpool && haven.blood_units > 0 && in_coffin)
		haven.blood_units--
		if(haven.blood_vault)
			haven.blood_vault.blood_units = haven.blood_units
		user.adjust_blood_pool(1)
	user.apply_status_effect(/datum/status_effect/solo_campaign_haven_shelter)
	if(SScity_time?.daytime_started)
		user.remove_status_effect(/datum/status_effect/sunlight_burning)
		to_chat(user, span_notice("The haven holds the sun at the threshold. You can rest."))
	else
		to_chat(user, span_notice("You rest in [haven.site_name]. The night loosens its grip."))
	persist_player(user)

/datum/controller/subsystem/solo_campaign/proc/player_in_owned_haven(mob/living/carbon/human/user)
	if(!user)
		return FALSE
	for(var/datum/solo_campaign_haven/haven as anything in havens)
		if(!haven.can_access(user) || !haven.center)
			continue
		if(get_dist(user, haven.center) <= 4)
			return TRUE
	return FALSE

/datum/status_effect/solo_campaign_haven_shelter
	id = "solo_campaign_haven_shelter"
	duration = 45 SECONDS
	tick_interval = 2 SECONDS
	alert_type = null

/datum/status_effect/solo_campaign_haven_shelter/tick(seconds_per_tick)
	if(!SSsolo_campaign?.player_in_owned_haven(owner) && !istype(owner.loc, /obj/structure/closet/crate/coffin))
		qdel(src)
		return
	owner.remove_status_effect(/datum/status_effect/sunlight_burning)
