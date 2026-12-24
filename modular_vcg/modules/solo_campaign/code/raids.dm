/mob/living/carbon/human/npc/solo_campaign_raider
	name = "haven breaker"
	staying = FALSE
	aggressive = TRUE
	hostile = TRUE
	my_weapon_type = /obj/item/melee/baseball_bat/vamp
	my_backup_weapon_type = /obj/item/knife/vamp
	var/datum/solo_campaign_haven/target_haven

/mob/living/carbon/human/npc/solo_campaign_raider/Initialize(mapload, datum/solo_campaign_haven/haven)
	. = ..()
	target_haven = haven
	AssignSocialRole(/datum/socialrole/bandit)
	name = pick("lockpick crew", "daylight thief", "hunter scout", "hungry ghoul")
	real_name = name

/mob/living/carbon/human/npc/solo_campaign_raider/Life(seconds_per_tick, times_fired)
	. = ..()
	if(!target_haven?.center || stat == DEAD)
		return
	if(get_dist(src, target_haven.center) > 2)
		walktarget = target_haven.center
	if(target_haven.storage && get_dist(src, target_haven.storage) <= 1 && prob(25))
		SSsolo_campaign.raider_loot(src, target_haven)

/datum/controller/subsystem/solo_campaign/proc/process_raids()
	if(!single_player_random_attacks())
		return
	if(world.time < next_raid_check)
		return
	next_raid_check = world.time + rand(90 SECONDS, 150 SECONDS)
	for(var/datum/solo_campaign_haven/haven as anything in havens)
		if(!haven.owner_ckey)
			continue
		var/security = haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_SECURITY)
		var/chance = 18 - security * 5 + haven.raid_damage
		var/mob/living/carbon/human/owner_mob = find_owner_mob(haven.owner_ckey)
		var/datum/solo_campaign_record/record = owner_mob ? load_record(owner_mob) : null
		if(record)
			chance += round(record.masquerade_heat / 10)
		if(!prob(max(3, chance)))
			continue
		start_haven_raid(haven, owner_mob)

/datum/controller/subsystem/solo_campaign/proc/start_haven_raid(datum/solo_campaign_haven/haven, mob/living/carbon/human/owner_mob)
	if(!haven?.center)
		return
	var/raiders = 1 + (haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_SECURITY) < 2 ? 1 : 0)
	for(var/i in 1 to raiders)
		var/turf/spot = single_player_nearby_turf(haven.center, 4) || haven.center
		new /mob/living/carbon/human/npc/solo_campaign_raider(spot, haven)
	haven.raid_damage = min(10, haven.raid_damage + 1)
	if(owner_mob)
		to_chat(owner_mob, span_userdanger("Break-in at [haven.site_name]! Raiders are testing the locks. Security [haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_SECURITY)]."))
		owner_mob.playsound_local(owner_mob, 'sound/machines/airlock/airlock_alien_prying.ogg', 40, FALSE)
	for(var/datum/solo_campaign_ghoul/ghoul as anything in live_ghouls)
		if(ghoul.owner_ckey == haven.owner_ckey && ghoul.record_order_is_guard())
			if(ghoul.body)
				ghoul.body.realistic_say("They're on the door!")

/datum/solo_campaign_ghoul/proc/record_order_is_guard()
	return order == SOLO_CAMPAIGN_ORDER_GUARD || order == SOLO_CAMPAIGN_ORDER_FIGHT

/datum/controller/subsystem/solo_campaign/proc/raider_loot(mob/living/carbon/human/npc/solo_campaign_raider/raider, datum/solo_campaign_haven/haven)
	if(!haven?.storage)
		return
	var/security = haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_SECURITY)
	if(prob(20 + security * 20))
		raider.realistic_say("Locks held. For now.")
		return
	var/list/loot = list()
	for(var/obj/item/stored in haven.storage)
		loot += stored
	if(!length(loot) && haven.blood_vault?.blood_units)
		haven.blood_vault.blood_units--
		haven.blood_units = haven.blood_vault.blood_units
		raider.realistic_say("Blood. Easy night.")
	else if(length(loot))
		var/obj/item/stolen = pick(loot)
		stolen.forceMove(get_turf(raider))
		raider.realistic_say("Mine now.")
	save_haven_storage(haven)
	var/mob/living/carbon/human/owner_mob = find_owner_mob(haven.owner_ckey)
	if(owner_mob)
		to_chat(owner_mob, span_warning("Something was taken from [haven.site_name]."))
		persist_player(owner_mob)

/datum/controller/subsystem/solo_campaign/proc/process_heat()
	for(var/mob/living/carbon/human/player as anything in GLOB.player_list)
		if(!player.client)
			continue
		var/datum/solo_campaign_record/record = load_record(player)
		if(!record)
			continue
		if(record.masquerade_heat > 0)
			record.adjust_heat(-1)
		if(single_player_heat_crackdowns() && record.masquerade_heat >= 40 && prob(12))
			to_chat(player, span_warning("Masquerade heat is high. Hunters and cops are asking quieter questions."))
			var/turf/spot = single_player_find_turf(list(/area/vtm/outside), player, 8)
			if(spot)
				if(record.masquerade_heat >= 70)
					new /mob/living/carbon/human/npc/single_player_hostile/hunter(spot)
				else
					new /mob/living/carbon/human/npc/police(spot)
		save_record(record)
