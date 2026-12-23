SUBSYSTEM_DEF(solo_campaign)
	name = "Solo Campaign"
	wait = 10 SECONDS
	runlevels = RUNLEVEL_GAME
	ss_flags = SS_BACKGROUND

	var/initialized_campaign = FALSE
	var/list/records = list()
	/// ckey -> currently loaded character slot
	var/list/active_slots = list()
	var/datum/story_flag_backend/solo_campaign/story_backend
	var/list/havens = list()
	var/list/live_ghouls = list()
	var/list/live_herd = list()
	var/list/ui_by_user = list()
	var/next_raid_check = 0
	var/next_upkeep = 0

/datum/controller/subsystem/solo_campaign/Initialize()
	RegisterSignal(SSticker, COMSIG_TICKER_ROUND_STARTING, PROC_REF(on_round_start))
	RegisterSignal(SSticker, COMSIG_TICKER_ROUND_ENDED, PROC_REF(on_round_end))
	RegisterSignal(SSdcs, COMSIG_GLOB_CREWMEMBER_JOINED, PROC_REF(on_crew_joined))
	bind_story_backend()
	return SS_INIT_SUCCESS

/datum/controller/subsystem/solo_campaign/fire(resumed)
	if(!solo_campaign_enabled() || !initialized_campaign)
		return
	process_raids()
	process_heat()
	if(world.time >= next_upkeep)
		process_ghouls()
		process_herd()
		next_upkeep = world.time + 45 SECONDS
		save_all()
	for(var/mob/living/carbon/human/player as anything in GLOB.player_list)
		if(player.client && player_in_owned_haven(player))
			player.apply_status_effect(/datum/status_effect/solo_campaign_haven_shelter)

/datum/controller/subsystem/solo_campaign/proc/on_round_start()
	SIGNAL_HANDLER
	if(!solo_campaign_enabled() || initialized_campaign)
		return
	INVOKE_ASYNC(src, PROC_REF(setup_campaign))

/datum/controller/subsystem/solo_campaign/proc/on_round_end()
	SIGNAL_HANDLER
	if(!solo_campaign_enabled())
		return
	save_all()

/datum/controller/subsystem/solo_campaign/proc/on_crew_joined(datum/source, mob/living/joined)
	SIGNAL_HANDLER
	if(!solo_campaign_enabled() || !ishuman(joined))
		return
	INVOKE_ASYNC(src, PROC_REF(on_player_ready), joined)

/datum/controller/subsystem/solo_campaign/proc/setup_campaign()
	initialized_campaign = TRUE
	spawn_haven_sites()
	spawn_broker()
	next_raid_check = world.time + 2 MINUTES
	next_upkeep = world.time + 45 SECONDS
	for(var/mob/living/carbon/human/player as anything in GLOB.player_list)
		on_player_ready(player)
	for(var/mob/living/player as anything in GLOB.player_list)
		to_chat(player, span_boldnotice("Solo campaign: progress, havens, ghouls, and herd persist between nights. Open Campaign Ledger."))

/datum/controller/subsystem/solo_campaign/proc/spawn_broker()
	var/turf/hub = SSsingleplayer?.hub_turf
	if(!hub)
		hub = single_player_find_turf(list(/area/vtm/outside), null, 0)
	if(!hub)
		return
	var/turf/spot = single_player_nearby_turf(hub, 3) || hub
	new /mob/living/carbon/human/npc/solo_campaign_broker(spot)

/datum/controller/subsystem/solo_campaign/proc/on_player_ready(mob/living/carbon/human/user)
	if(!solo_campaign_enabled() || !istype(user) || !user.ckey)
		return
	add_verb(user, /mob/living/carbon/human/proc/solo_campaign_ledger)
	add_verb(user, /mob/living/carbon/human/proc/solo_campaign_haven_rest)
	add_verb(user, /mob/living/carbon/human/proc/solo_campaign_wipe_verb)
	if(!initialized_campaign)
		return
	restore_player_havens(user)
	grant_login_kit(user)
	restore_ghouls(user)
	restore_herd(user)
	var/datum/solo_campaign_record/record = load_record(user)
	if(record && !record.get_flag("nights_counted_[GLOB.round_id]"))
		record.nights_survived++
		record.set_flag("nights_counted_[GLOB.round_id]", TRUE)
		save_record(record, TRUE)

/datum/controller/subsystem/solo_campaign/proc/on_player_logout(mob/living/carbon/human/user)
	if(!istype(user))
		return
	persist_player(user)

/datum/controller/subsystem/solo_campaign/proc/persist_player(mob/living/carbon/human/user)
	var/datum/solo_campaign_record/record = load_record(user)
	if(!record)
		return
	save_record(record, TRUE)

/datum/controller/subsystem/solo_campaign/proc/cleanup_live_assets(owner_ckey, slot)
	for(var/datum/solo_campaign_haven/haven as anything in havens)
		if(haven.owner_ckey == owner_ckey)
			haven.owner_ckey = null
			haven.owner_slot = 0
			haven.tier = 0
			haven.storage_items = list()
			haven.blood_units = 0
	for(var/datum/solo_campaign_ghoul/ghoul as anything in live_ghouls)
		if(ghoul.owner_ckey == owner_ckey)
			if(ghoul.body)
				qdel(ghoul.body)
			live_ghouls -= ghoul
	for(var/datum/solo_campaign_vessel/vessel as anything in live_herd)
		if(vessel.owner_ckey == owner_ckey)
			if(vessel.body)
				qdel(vessel.body)
			live_herd -= vessel

/mob/living/carbon/human/npc/solo_campaign_broker
	name = "Lenore \"Keys\" Voss"
	real_name = "Lenore \"Keys\" Voss"
	staying = TRUE
	hostile = TRUE

/mob/living/carbon/human/npc/solo_campaign_broker/Initialize(mapload)
	. = ..()
	AssignSocialRole(/datum/socialrole/shop/illegal)
	fully_replace_character_name(real_name)

/mob/living/carbon/human/npc/solo_campaign_broker/examine(mob/user)
	. = ..()
	if(solo_campaign_enabled())
		. += span_notice("Haven broker. She sells doors that lock from the inside and does not ask what you keep behind them.")

/mob/living/carbon/human/npc/solo_campaign_broker/attack_hand(mob/living/user, list/modifiers)
	if(!solo_campaign_enabled() || !ishuman(user))
		return ..()
	var/choice = tgui_alert(user, "Keys taps a ring of unlabeled brass. \"Rooms, rumors, or are you here to waste my night?\"", "Haven Broker", list("Haven list", "Campaign ledger", "Leave"))
	switch(choice)
		if("Haven list")
			SSsolo_campaign.show_haven_list(user)
		if("Campaign ledger")
			SSsolo_campaign.open_ledger(user)
	return TRUE

/datum/controller/subsystem/solo_campaign/proc/show_haven_list(mob/living/carbon/human/user)
	to_chat(user, span_boldnotice("Havens on the night market"))
	for(var/datum/solo_campaign_haven/haven as anything in havens)
		var/status = haven.owner_ckey ? (haven.can_access(user) ? "yours" : "claimed") : "for sale ($[haven.claim_cost()])"
		to_chat(user, span_notice("- [haven.site_name] ([haven.district]): [status]. [single_player_direction_hint(user, haven.center)]"))
