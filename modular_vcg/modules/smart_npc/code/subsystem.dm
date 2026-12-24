SUBSYSTEM_DEF(smartnpc)
	name = "Smart NPC"
	wait = 1 SECONDS
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME
	ss_flags = SS_BACKGROUND

	var/list/pending_requests = list()
	var/list/conversation_memory = list()
	var/list/rate_stamps = list()
	var/list/active_speakers = list()

/datum/controller/subsystem/smartnpc/Initialize()
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_LOGGED_IN, PROC_REF(on_mob_login))
	return SS_INIT_SUCCESS

/datum/controller/subsystem/smartnpc/fire(resumed)
	poll_requests()
	smart_npc_tick_visibility_and_yield()

/datum/controller/subsystem/smartnpc/stat_entry(msg)
	msg = "Talk:[length(pending_requests)] Mem:[length(conversation_memory)]"
	return ..()

/datum/controller/subsystem/smartnpc/proc/on_mob_login(datum/source, mob/new_login)
	SIGNAL_HANDLER
	if(!ishuman(new_login) || !new_login.client)
		return
	RegisterSignal(new_login, COMSIG_MOB_SAY, PROC_REF(on_player_say), TRUE)
	if(ishuman(new_login))
		var/mob/living/carbon/human/human_login = new_login
		human_login.smart_npc_grant_talk_verb()

/datum/controller/subsystem/smartnpc/proc/on_player_say(mob/living/speaker, list/speech_args)
	SIGNAL_HANDLER
	if(!ishuman(speaker) || !speaker.client)
		return
	var/message = speech_args[SPEECH_MESSAGE]
	if(!istext(message) || !length(message))
		return
	if(speech_args[SPEECH_MODS] && speech_args[SPEECH_MODS][WHISPER_MODE] == MODE_WHISPER)
		return
	var/mob/living/carbon/human/npc/closest
	var/closest_dist = SMART_NPC_TALK_RANGE + 1
	for(var/mob/living/carbon/human/npc/candidate in oview(SMART_NPC_TALK_RANGE, speaker))
		if(!smart_npc_is_named(candidate) || candidate.stat != STABLE)
			continue
		var/dist = get_dist(speaker, candidate)
		if(dist < closest_dist)
			closest_dist = dist
			closest = candidate
	if(!closest)
		return
	INVOKE_ASYNC(src, PROC_REF(begin_conversation), closest, speaker, message)
