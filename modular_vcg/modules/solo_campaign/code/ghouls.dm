/datum/solo_campaign_ghoul
	var/id
	var/name
	var/personality
	var/loyalty = 55
	var/vitae = 3
	var/order = SOLO_CAMPAIGN_ORDER_FOLLOW
	var/alive = TRUE
	var/owner_ckey
	var/mob/living/carbon/human/npc/solo_campaign_ghoul/body

/datum/solo_campaign_ghoul/proc/to_list()
	return list(
		"id" = id,
		"name" = name,
		"personality" = personality,
		"loyalty" = loyalty,
		"vitae" = vitae,
		"order" = order,
		"alive" = alive,
	)

/datum/solo_campaign_ghoul/proc/from_list(list/data)
	if(!islist(data))
		return
	id = data["id"] || id
	name = data["name"] || name
	personality = data["personality"] || personality
	loyalty = solo_campaign_sanitize_number(data["loyalty"], loyalty)
	vitae = solo_campaign_sanitize_number(data["vitae"], vitae)
	order = data["order"] || order
	alive = data["alive"]
	if(isnull(alive))
		alive = TRUE

/mob/living/carbon/human/npc/solo_campaign_ghoul
	name = "ghoul retainer"
	staying = FALSE
	hostile = TRUE
	aggressive = TRUE
	var/datum/solo_campaign_ghoul/record
	var/datum/weakref/domitor_ref
	COOLDOWN_DECLARE(order_cooldown)
	COOLDOWN_DECLARE(bark_cooldown)

/mob/living/carbon/human/npc/solo_campaign_ghoul/Initialize(mapload, datum/solo_campaign_ghoul/ghoul_record, mob/living/carbon/human/domitor)
	. = ..()
	record = ghoul_record
	if(record)
		record.body = src
		fully_replace_character_name(record.name)
		name = record.name
		real_name = record.name
	if(domitor)
		domitor_ref = WEAKREF(domitor)
		make_ghoul(domitor)
	AssignSocialRole(/datum/socialrole/guard)
	my_weapon_type = /obj/item/knife/vamp
	staying = (record?.order == SOLO_CAMPAIGN_ORDER_STAY || record?.order == SOLO_CAMPAIGN_ORDER_GUARD)

/mob/living/carbon/human/npc/solo_campaign_ghoul/Destroy()
	if(record)
		record.body = null
	return ..()

/mob/living/carbon/human/npc/solo_campaign_ghoul/examine(mob/user)
	. = ..()
	if(!record)
		return
	. += span_notice("Ghoul retainer. Loyalty [record.loyalty], vitae hunger [SOLO_CAMPAIGN_GHOUL_VITAE_MAX - record.vitae]/[SOLO_CAMPAIGN_GHOUL_VITAE_MAX].")
	. += span_info("[record.personality] Order: [record.order].")

/mob/living/carbon/human/npc/solo_campaign_ghoul/attack_hand(mob/living/user, list/modifiers)
	if(!solo_campaign_enabled() || !ishuman(user) || !record)
		return ..()
	if(user.ckey != record.owner_ckey)
		to_chat(user, span_warning("[src] only takes orders from their domitor."))
		return TRUE
	SSsolo_campaign.talk_to_ghoul(user, src)
	return TRUE

/mob/living/carbon/human/npc/solo_campaign_ghoul/ghoulificate(mob/owner)
	return TRUE

/mob/living/carbon/human/npc/solo_campaign_ghoul/Life(seconds_per_tick, times_fired)
	. = ..()
	if(!record || stat == DEAD || !solo_campaign_enabled())
		return
	handle_order()
	if(COOLDOWN_FINISHED(src, bark_cooldown) && prob(6))
		COOLDOWN_START(src, bark_cooldown, 30 SECONDS)
		realistic_say(solo_campaign_ghoul_bark(record))

/mob/living/carbon/human/npc/solo_campaign_ghoul/proc/domitor()
	return domitor_ref?.resolve()

/mob/living/carbon/human/npc/solo_campaign_ghoul/proc/handle_order()
	if(!COOLDOWN_FINISHED(src, order_cooldown))
		return
	COOLDOWN_START(src, order_cooldown, 2 SECONDS)
	var/mob/living/carbon/human/master = domitor()
	var/datum/solo_campaign_haven/haven = master ? SSsolo_campaign.get_primary_haven(master) : null
	switch(record.order)
		if(SOLO_CAMPAIGN_ORDER_FOLLOW)
			staying = FALSE
			if(master && get_dist(src, master) > 2)
				walktarget = get_turf(master)
		if(SOLO_CAMPAIGN_ORDER_GUARD)
			staying = TRUE
			if(haven?.center && get_dist(src, haven.center) > 3)
				staying = FALSE
				walktarget = haven.center
			for(var/mob/living/carbon/human/npc/intruder in oviewers(6, src))
				if(intruder == src || istype(intruder, /mob/living/carbon/human/npc/solo_campaign_ghoul))
					continue
				if(istype(intruder, /mob/living/carbon/human/npc/single_player_hostile) || istype(intruder, /mob/living/carbon/human/npc/bandit) || istype(intruder, /mob/living/carbon/human/npc/solo_campaign_raider))
					Aggro(intruder, FALSE)
					break
		if(SOLO_CAMPAIGN_ORDER_FIGHT)
			staying = FALSE
			for(var/mob/living/carbon/human/npc/foe in oviewers(7, src))
				if(foe == src || foe.ckey)
					continue
				if(istype(foe, /mob/living/carbon/human/npc/solo_campaign_ghoul) || istype(foe, /mob/living/carbon/human/npc/solo_campaign_vessel))
					continue
				if(foe.hostile || istype(foe, /mob/living/carbon/human/npc/single_player_hostile) || istype(foe, /mob/living/carbon/human/npc/bandit))
					Aggro(foe, FALSE)
					break
		if(SOLO_CAMPAIGN_ORDER_FETCH)
			staying = FALSE
			handle_fetch(master, haven)
		if(SOLO_CAMPAIGN_ORDER_STAY)
			staying = TRUE

/mob/living/carbon/human/npc/solo_campaign_ghoul/proc/handle_fetch(mob/living/carbon/human/master, datum/solo_campaign_haven/haven)
	if(!master)
		return
	if(haven?.blood_vault && haven.blood_vault.blood_units > 0 && get_dist(src, haven.blood_vault) > 1)
		walktarget = get_turf(haven.blood_vault)
		return
	if(haven?.blood_vault && get_dist(src, haven.blood_vault) <= 1 && haven.blood_vault.blood_units > 0)
		haven.blood_vault.blood_units--
		haven.blood_units = haven.blood_vault.blood_units
		var/obj/item/reagent_containers/blood/pack = new(src)
		put_in_hands(pack)
		record.order = SOLO_CAMPAIGN_ORDER_FOLLOW
		realistic_say("Blood from the vault. Don't make me beg for a sip.")
		return
	if(get_dist(src, master) > 1)
		walktarget = get_turf(master)
		return
	var/obj/item/held = get_active_held_item()
	if(held)
		dropItemToGround(held)
		master.put_in_hands(held)
		realistic_say("Here. Next time, say please.")
	record.order = SOLO_CAMPAIGN_ORDER_FOLLOW

/mob/living/carbon/human/npc/solo_campaign_ghoul/death(gibbed)
	. = ..()
	if(record)
		record.alive = FALSE
		record.loyalty = max(0, record.loyalty - 20)
		var/mob/living/carbon/human/master = domitor()
		if(master)
			to_chat(master, span_danger("[record.name] falls. A retainer's death is a debt the night remembers."))
			SSsolo_campaign.persist_player(master)

/datum/controller/subsystem/solo_campaign/proc/try_recruit_ghoul(mob/living/carbon/human/user, mob/living/carbon/human/npc/recruit, from_vitae = FALSE)
	if(!solo_campaign_enabled() || !istype(user) || !istype(recruit))
		return FALSE
	if(!solo_campaign_is_predator(user))
		to_chat(user, span_warning("Only Kindred and Kuei-Jin can bind a retainer with blood."))
		return FALSE
	if(istype(recruit, /mob/living/carbon/human/npc/solo_campaign_ghoul) || istype(recruit, /mob/living/carbon/human/npc/single_player_fixer) || istype(recruit, /mob/living/carbon/human/npc/single_player_clinic_aide))
		return FALSE
	if(istype(recruit, /mob/living/carbon/human/npc/single_player_hostile) || istype(recruit, /mob/living/carbon/human/npc/police))
		to_chat(user, span_warning("That one will not kneel. Find a mortal with something left to lose."))
		return FALSE
	var/datum/solo_campaign_record/record = load_record(user)
	if(!record)
		return FALSE
	if(living_ghoul_count(user) >= record.max_ghouls())
		to_chat(user, span_warning("You already keep as many ghouls as your blood can hold."))
		return FALSE
	if(!from_vitae)
		if(user.bloodpool < 2)
			to_chat(user, span_warning("You need vitae to spare."))
			return FALSE
		user.adjust_blood_pool(-1)
	var/datum/solo_campaign_ghoul/ghoul = new()
	ghoul.id = "G[world.time]-[rand(100, 999)]"
	ghoul.name = recruit.real_name || recruit.name || pick(solo_campaign_ghoul_names())
	ghoul.personality = pick(solo_campaign_ghoul_personalities())
	ghoul.loyalty = 50 + rand(0, 15)
	ghoul.vitae = 4
	ghoul.order = SOLO_CAMPAIGN_ORDER_FOLLOW
	ghoul.owner_ckey = user.ckey
	ghoul.alive = TRUE
	var/turf/spawn_turf = get_turf(recruit) || get_turf(user)
	qdel(recruit)
	var/mob/living/carbon/human/npc/solo_campaign_ghoul/body = new(spawn_turf, ghoul, user)
	ghoul.body = body
	live_ghouls += ghoul
	snapshot_ghouls(record)
	record.add_xp(10, "bound [ghoul.name]")
	save_record(record, TRUE)
	to_chat(user, span_greenannounce("[ghoul.name] drinks and does not look away. [ghoul.personality] They will need vitae, or they will remember they were free."))
	if(get_kuei_jin_splat(user))
		to_chat(user, span_notice("You bind them with stolen blood and a thread of Hun. They are not Wan Kuei. They are still yours to keep alive."))
	return TRUE

/datum/controller/subsystem/solo_campaign/proc/living_ghoul_count(mob/living/carbon/human/user)
	var/count = 0
	for(var/datum/solo_campaign_ghoul/ghoul as anything in live_ghouls)
		if(ghoul.owner_ckey == user.ckey && ghoul.alive)
			count++
	return count

/datum/controller/subsystem/solo_campaign/proc/talk_to_ghoul(mob/living/carbon/human/user, mob/living/carbon/human/npc/solo_campaign_ghoul/ghoul)
	var/list/options = list("Follow", "Guard haven", "Fetch", "Fight", "Stay", "Give vitae", "Leave")
	var/choice = tgui_input_list(user, "[ghoul.record.name] waits. Loyalty [ghoul.record.loyalty]. Vitae [ghoul.record.vitae]/[SOLO_CAMPAIGN_GHOUL_VITAE_MAX].", ghoul.record.name, options)
	switch(choice)
		if("Follow")
			set_ghoul_order(user, ghoul, SOLO_CAMPAIGN_ORDER_FOLLOW)
		if("Guard haven")
			set_ghoul_order(user, ghoul, SOLO_CAMPAIGN_ORDER_GUARD)
		if("Fetch")
			set_ghoul_order(user, ghoul, SOLO_CAMPAIGN_ORDER_FETCH)
		if("Fight")
			set_ghoul_order(user, ghoul, SOLO_CAMPAIGN_ORDER_FIGHT)
		if("Stay")
			set_ghoul_order(user, ghoul, SOLO_CAMPAIGN_ORDER_STAY)
		if("Give vitae")
			feed_ghoul(user, ghoul)

/datum/controller/subsystem/solo_campaign/proc/set_ghoul_order(mob/living/carbon/human/user, mob/living/carbon/human/npc/solo_campaign_ghoul/ghoul, order)
	if(!ghoul?.record || ghoul.record.owner_ckey != user.ckey)
		return
	ghoul.record.order = order
	ghoul.staying = (order == SOLO_CAMPAIGN_ORDER_STAY || order == SOLO_CAMPAIGN_ORDER_GUARD)
	ghoul.realistic_say(solo_campaign_ghoul_order_reply(ghoul.record, order))
	persist_player(user)

/datum/controller/subsystem/solo_campaign/proc/feed_ghoul(mob/living/carbon/human/user, mob/living/carbon/human/npc/solo_campaign_ghoul/ghoul)
	if(user.bloodpool < 2)
		to_chat(user, span_warning("You do not have vitae to spare."))
		return
	user.adjust_blood_pool(-1)
	ghoul.record.vitae = min(SOLO_CAMPAIGN_GHOUL_VITAE_MAX, ghoul.record.vitae + 2)
	ghoul.record.loyalty = min(100, ghoul.record.loyalty + 8)
	ghoul.adjust_brute_loss(-15)
	ghoul.realistic_say("Again. Please. I can still be useful.")
	to_chat(user, span_notice("[ghoul.record.name] drinks. Loyalty [ghoul.record.loyalty]."))
	persist_player(user)

/datum/controller/subsystem/solo_campaign/proc/process_ghouls()
	for(var/datum/solo_campaign_ghoul/ghoul as anything in live_ghouls)
		if(!ghoul.alive)
			continue
		ghoul.vitae = max(0, ghoul.vitae - 1)
		if(ghoul.vitae <= 1)
			ghoul.loyalty = max(0, ghoul.loyalty - 8)
			if(ghoul.body)
				ghoul.body.realistic_say("The hunger is a leash. Feed me, or I start remembering my own name.")
		if(ghoul.vitae <= 0)
			ghoul.loyalty = max(0, ghoul.loyalty - 12)
			if(ghoul.body && ghoul.loyalty < 25)
				ghoul_break(ghoul)
		if(ghoul.body && ghoul.vitae <= 0)
			ghoul.body.adjust_brute_loss(8)

/datum/controller/subsystem/solo_campaign/proc/ghoul_break(datum/solo_campaign_ghoul/ghoul)
	var/mob/living/carbon/human/master = find_owner_mob(ghoul.owner_ckey)
	if(master)
		to_chat(master, span_userdanger("[ghoul.name] breaks the bond. Neglected ghouls do not stay furniture."))
	if(ghoul.body)
		ghoul.body.realistic_say("I was a person before your blood.")
		if(master)
			ghoul.body.Aggro(master, TRUE)
		ghoul.body.staying = FALSE
	ghoul.alive = FALSE
	ghoul.order = SOLO_CAMPAIGN_ORDER_STAY
	if(master)
		var/datum/solo_campaign_record/record = load_record(master)
		record.adjust_heat(6)
		record.adjust_reputation(SOLO_CAMPAIGN_FACTION_STREET, -2)
		save_record(record, TRUE)

/datum/controller/subsystem/solo_campaign/proc/restore_ghouls(mob/living/carbon/human/user)
	var/datum/solo_campaign_record/record = load_record(user)
	if(!record)
		return
	var/datum/solo_campaign_haven/haven = get_primary_haven(user)
	var/turf/spawn_turf = haven?.center || get_turf(user)
	for(var/list/saved as anything in record.ghouls)
		if(!islist(saved) || !saved["alive"])
			continue
		var/already = FALSE
		for(var/datum/solo_campaign_ghoul/existing as anything in live_ghouls)
			if(existing.id == saved["id"] && existing.body)
				already = TRUE
				break
		if(already)
			continue
		var/datum/solo_campaign_ghoul/ghoul = new()
		ghoul.from_list(saved)
		ghoul.owner_ckey = user.ckey
		var/turf/spot = single_player_nearby_turf(spawn_turf, 2) || spawn_turf
		var/mob/living/carbon/human/npc/solo_campaign_ghoul/body = new(spot, ghoul, user)
		ghoul.body = body
		live_ghouls += ghoul

/datum/controller/subsystem/solo_campaign/proc/snapshot_ghouls(datum/solo_campaign_record/record)
	if(!record)
		return
	record.ghouls = list()
	for(var/datum/solo_campaign_ghoul/ghoul as anything in live_ghouls)
		if(ghoul.owner_ckey != record.ckey)
			continue
		if(ghoul.body && QDELETED(ghoul.body))
			ghoul.alive = FALSE
		record.ghouls += list(ghoul.to_list())
	record.mark_dirty()

/proc/solo_campaign_ghoul_names()
	return list("Mara Voss", "Jules Renner", "Hana Pell", "Owen Dusk", "Priya Shah", "Nico Hale", "Ruthie Calder", "Samir Holt", "Elena Cho", "Vic Romero")

/proc/solo_campaign_ghoul_personalities()
	return list(
		"Quiet, watchful, and already counting exits.",
		"Talks too much when nervous, which is always.",
		"Loyal in the way of someone who has nowhere else to go.",
		"Smiles like a locked door.",
		"Keeps a notebook of your enemies and your moods.",
		"Half in love with the blood, half ashamed of it.",
	)

/proc/solo_campaign_ghoul_bark(datum/solo_campaign_ghoul/ghoul)
	if(ghoul.vitae <= 1)
		return pick("Please. Just a mouthful.", "I can hear my own pulse. I hate that I miss yours.")
	if(ghoul.loyalty >= 75)
		return pick("I'm here.", "Point me.", "The haven is quiet. I checked twice.")
	return pick("You called?", "Don't wander off.", "This city eats the careless.")

/proc/solo_campaign_ghoul_order_reply(datum/solo_campaign_ghoul/ghoul, order)
	switch(order)
		if(SOLO_CAMPAIGN_ORDER_FOLLOW)
			return "At your shoulder."
		if(SOLO_CAMPAIGN_ORDER_GUARD)
			return "I'll keep the door. Nobody walks in breathing."
		if(SOLO_CAMPAIGN_ORDER_FETCH)
			return "I'll bring what the haven can spare."
		if(SOLO_CAMPAIGN_ORDER_FIGHT)
			return "Then we stop being polite."
		if(SOLO_CAMPAIGN_ORDER_STAY)
			return "I'll wait. Don't take too long."
	return "As you say."
