/datum/solo_campaign_vessel
	var/id
	var/name
	var/personality
	var/blood = SOLO_CAMPAIGN_HERD_BLOOD_MAX
	var/trust = 40
	var/alive = TRUE
	var/overfed = FALSE
	var/owner_ckey
	var/mob/living/carbon/human/npc/solo_campaign_vessel/body

/datum/solo_campaign_vessel/proc/to_list()
	return list(
		"id" = id,
		"name" = name,
		"personality" = personality,
		"blood" = blood,
		"trust" = trust,
		"alive" = alive,
		"overfed" = overfed,
	)

/datum/solo_campaign_vessel/proc/from_list(list/data)
	if(!islist(data))
		return
	id = data["id"] || id
	name = data["name"] || name
	personality = data["personality"] || personality
	blood = solo_campaign_sanitize_number(data["blood"], blood)
	trust = solo_campaign_sanitize_number(data["trust"], trust)
	alive = data["alive"]
	if(isnull(alive))
		alive = TRUE
	overfed = data["overfed"]

/mob/living/carbon/human/npc/solo_campaign_vessel
	name = "herd vessel"
	staying = TRUE
	hostile = FALSE
	var/datum/solo_campaign_vessel/record
	COOLDOWN_DECLARE(bark_cooldown)

/mob/living/carbon/human/npc/solo_campaign_vessel/Initialize(mapload, datum/solo_campaign_vessel/vessel_record)
	. = ..()
	record = vessel_record
	if(record)
		record.body = src
		fully_replace_character_name(record.name)
		name = record.name
		real_name = record.name
		bloodpool = max(1, record.blood)
		maxbloodpool = SOLO_CAMPAIGN_HERD_BLOOD_MAX
	AssignSocialRole(pick(/datum/socialrole/usualmale, /datum/socialrole/usualfemale))

/mob/living/carbon/human/npc/solo_campaign_vessel/Destroy()
	if(record)
		record.body = null
	return ..()

/mob/living/carbon/human/npc/solo_campaign_vessel/examine(mob/user)
	. = ..()
	if(!record)
		return
	. += span_notice("Herd vessel. Blood [record.blood]/[SOLO_CAMPAIGN_HERD_BLOOD_MAX], trust [record.trust].")
	. += span_info(record.personality)
	if(record.overfed)
		. += span_warning("They look grey and unsteady. Feeding again could kill them.")

/mob/living/carbon/human/npc/solo_campaign_vessel/attack_hand(mob/living/user, list/modifiers)
	if(!solo_campaign_enabled() || !ishuman(user) || !record)
		return ..()
	if(user.ckey != record.owner_ckey)
		realistic_say("Do I know you?")
		return TRUE
	SSsolo_campaign.talk_to_vessel(user, src)
	return TRUE

/mob/living/carbon/human/npc/solo_campaign_vessel/Life(seconds_per_tick, times_fired)
	. = ..()
	if(!record || !solo_campaign_enabled())
		return
	if(COOLDOWN_FINISHED(src, bark_cooldown) && prob(5))
		COOLDOWN_START(src, bark_cooldown, 35 SECONDS)
		realistic_say(pick("You said I'd be safe.", "Just don't take too much.", "I can keep a secret. I have to."))

/mob/living/carbon/human/npc/solo_campaign_vessel/death(gibbed)
	. = ..()
	if(record)
		record.alive = FALSE
		var/mob/living/carbon/human/owner_mob = SSsolo_campaign.find_owner_mob(record.owner_ckey)
		if(owner_mob)
			to_chat(owner_mob, span_danger("[record.name] is dead. A herd that dies in public is a Masquerade wound."))
			var/datum/solo_campaign_record/campaign = SSsolo_campaign.load_record(owner_mob)
			campaign.adjust_heat(12)
			campaign.adjust_reputation(SOLO_CAMPAIGN_FACTION_STREET, -3)
			SSsolo_campaign.save_record(campaign, TRUE)

/datum/controller/subsystem/solo_campaign/proc/try_recruit_vessel(mob/living/carbon/human/user, mob/living/carbon/human/npc/recruit)
	if(!solo_campaign_is_predator(user))
		to_chat(user, span_warning("The herd is for those who feed."))
		return FALSE
	if(!istype(recruit) || istype(recruit, /mob/living/carbon/human/npc/solo_campaign_vessel) || istype(recruit, /mob/living/carbon/human/npc/solo_campaign_ghoul))
		return FALSE
	if(istype(recruit, /mob/living/carbon/human/npc/single_player_hostile) || istype(recruit, /mob/living/carbon/human/npc/police) || istype(recruit, /mob/living/carbon/human/npc/single_player_fixer))
		to_chat(user, span_warning("That one will not become quiet livestock."))
		return FALSE
	var/datum/solo_campaign_record/record = load_record(user)
	if(living_herd_count(user) >= record.max_herd())
		to_chat(user, span_warning("Your herd is already as large as you can hide."))
		return FALSE
	if(!solo_campaign_charge(user, 25, "herd gift"))
		return FALSE
	var/datum/solo_campaign_vessel/vessel = new()
	vessel.id = "H[world.time]-[rand(100, 999)]"
	vessel.name = recruit.real_name || recruit.name || pick(solo_campaign_vessel_names())
	vessel.personality = pick(solo_campaign_vessel_personalities())
	vessel.blood = SOLO_CAMPAIGN_HERD_BLOOD_MAX
	vessel.trust = 35 + rand(0, 20)
	vessel.owner_ckey = user.ckey
	vessel.alive = TRUE
	var/turf/spawn_turf = get_turf(recruit) || get_turf(user)
	qdel(recruit)
	var/mob/living/carbon/human/npc/solo_campaign_vessel/body = new(spawn_turf, vessel)
	vessel.body = body
	live_herd += vessel
	snapshot_herd(record)
	record.add_xp(6, "recruited [vessel.name]")
	record.adjust_reputation(SOLO_CAMPAIGN_FACTION_STREET, 1)
	save_record(record, TRUE)
	to_chat(user, span_greenannounce("[vessel.name] agrees to be kept. Feed them carefully. The Masquerade notices empty people."))
	return TRUE

/datum/controller/subsystem/solo_campaign/proc/living_herd_count(mob/living/carbon/human/user)
	var/count = 0
	for(var/datum/solo_campaign_vessel/vessel as anything in live_herd)
		if(vessel.owner_ckey == user.ckey && vessel.alive)
			count++
	return count

/datum/controller/subsystem/solo_campaign/proc/talk_to_vessel(mob/living/carbon/human/user, mob/living/carbon/human/npc/solo_campaign_vessel/vessel)
	var/feed_word = get_kuei_jin_splat(user) ? "Draw Chi" : "Feed"
	var/list/options = list(feed_word, "Reassure", "Leave")
	var/choice = tgui_input_list(user, "[vessel.record.name] — blood [vessel.record.blood]/[SOLO_CAMPAIGN_HERD_BLOOD_MAX], trust [vessel.record.trust].", vessel.record.name, options)
	switch(choice)
		if("Feed", "Draw Chi")
			feed_from_vessel(user, vessel, 1)
		if("Reassure")
			vessel.record.trust = min(100, vessel.record.trust + 4)
			vessel.realistic_say("Okay. Okay. I can do another night.")
			persist_player(user)

/datum/controller/subsystem/solo_campaign/proc/feed_from_vessel(mob/living/carbon/human/user, mob/living/carbon/human/npc/solo_campaign_vessel/vessel, amount = 1)
	if(!vessel?.record || !vessel.record.alive)
		return
	if(vessel.record.blood <= 0)
		to_chat(user, span_warning("[vessel.record.name] has nothing left to give. Let them recover."))
		return
	if(vessel.record.blood <= 1 || vessel.record.overfed)
		var/choice = tgui_alert(user, "[vessel.record.name] is already drained. Feeding now risks killing them and cracking the Masquerade.", "Overfeed?", list("Stop", "Feed anyway"))
		if(choice != "Feed anyway")
			return
		vessel.record.overfed = TRUE
		vessel.record.trust = max(0, vessel.record.trust - 15)
		var/datum/solo_campaign_record/record = load_record(user)
		record.adjust_heat(10)
		to_chat(user, span_danger("You take too much. [vessel.record.name] sags. Someone nearby could notice."))
		SSmasquerade?.masquerade_breach(vessel, user)
		if(vessel.record.blood <= 0 || prob(40))
			vessel.adjust_brute_loss(80)
			if(vessel.health <= 0)
				vessel.death()
				return
	vessel.record.blood = max(0, vessel.record.blood - amount)
	vessel.bloodpool = vessel.record.blood
	user.adjust_blood_pool(amount)
	if(get_kuei_jin_splat(user))
		var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(user)
		to_chat(user, span_notice("You draw Chi from [vessel.record.name]. Yin [kuei_jin.yin_chi]/[kuei_jin.max_yin_chi], Yang [kuei_jin.yang_chi]/[kuei_jin.max_yang_chi]."))
	else
		to_chat(user, span_notice("You feed from [vessel.record.name]. They will recover if you let them."))
	if(vessel.record.trust < 25)
		vessel.realistic_say("No more. Please.")
	persist_player(user)

/datum/controller/subsystem/solo_campaign/proc/on_fed_from(mob/living/carbon/human/feeder, mob/living/victim)
	if(!istype(victim, /mob/living/carbon/human/npc/solo_campaign_vessel))
		return
	var/mob/living/carbon/human/npc/solo_campaign_vessel/vessel = victim
	if(!vessel.record)
		return
	vessel.record.blood = max(0, vessel.bloodpool)
	if(vessel.record.blood <= 1)
		vessel.record.overfed = TRUE
		var/datum/solo_campaign_record/record = load_record(feeder)
		if(record)
			record.adjust_heat(6)
			save_record(record)
		to_chat(feeder, span_warning("[vessel.record.name] is running dry. Let the herd recover or risk a corpse and a witness."))

/datum/controller/subsystem/solo_campaign/proc/process_herd()
	for(var/datum/solo_campaign_vessel/vessel as anything in live_herd)
		if(!vessel.alive)
			continue
		if(vessel.blood < SOLO_CAMPAIGN_HERD_BLOOD_MAX)
			vessel.blood = min(SOLO_CAMPAIGN_HERD_BLOOD_MAX, vessel.blood + 1)
		if(vessel.blood >= 3)
			vessel.overfed = FALSE
		if(vessel.body)
			vessel.body.bloodpool = vessel.blood
			vessel.body.maxbloodpool = SOLO_CAMPAIGN_HERD_BLOOD_MAX
			if(vessel.body.stat != DEAD)
				vessel.body.adjust_brute_loss(-4)

/datum/controller/subsystem/solo_campaign/proc/restore_herd(mob/living/carbon/human/user)
	var/datum/solo_campaign_record/record = load_record(user)
	if(!record)
		return
	var/datum/solo_campaign_haven/haven = get_primary_haven(user)
	var/turf/spawn_turf = haven?.center || get_turf(user)
	for(var/list/saved as anything in record.herd)
		if(!islist(saved) || !saved["alive"])
			continue
		var/already = FALSE
		for(var/datum/solo_campaign_vessel/existing as anything in live_herd)
			if(existing.id == saved["id"] && existing.body)
				already = TRUE
				break
		if(already)
			continue
		var/datum/solo_campaign_vessel/vessel = new()
		vessel.from_list(saved)
		vessel.owner_ckey = user.ckey
		var/turf/spot = single_player_nearby_turf(spawn_turf, 3) || spawn_turf
		var/mob/living/carbon/human/npc/solo_campaign_vessel/body = new(spot, vessel)
		vessel.body = body
		live_herd += vessel

/datum/controller/subsystem/solo_campaign/proc/snapshot_herd(datum/solo_campaign_record/record)
	if(!record)
		return
	record.herd = list()
	for(var/datum/solo_campaign_vessel/vessel as anything in live_herd)
		if(vessel.owner_ckey != record.ckey)
			continue
		if(vessel.body)
			vessel.blood = vessel.body.bloodpool
		record.herd += list(vessel.to_list())
	record.mark_dirty()

/proc/solo_campaign_vessel_names()
	return list("Lila Moss", "Kenji Ward", "Rosa Nguyen", "Theo Brandt", "Amira Sol", "Chris Pell", "June Park", "Mateo Ruiz", "Ivy Chen", "Noah Briggs")

/proc/solo_campaign_vessel_personalities()
	return list(
		"A night-shift clerk who wants rent more than answers.",
		"A club regular who thinks this is a dangerous romance.",
		"A dock worker who has seen worse and still flinches.",
		"A student who should have gone home hours ago.",
		"A quiet neighbor who believes you when you say it won't hurt.",
	)
