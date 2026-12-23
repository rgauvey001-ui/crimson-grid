/// One in-flight LLM conversation. Polled by SSsmartnpc so the world never sleeps on HTTP.
/datum/smart_npc_request
	var/datum/http_request/request
	var/datum/weakref/npc_ref
	var/datum/weakref/player_ref
	var/started_at = 0
	var/timeout_at = 0
	var/fallback_line
	var/player_line
	var/npc_key

/datum/smart_npc_request/proc/npc()
	return npc_ref?.resolve()

/datum/smart_npc_request/proc/player()
	return player_ref?.resolve()

/datum/controller/subsystem/smartnpc/proc/conversation_key(mob/living/carbon/human/npc/speaker, mob/living/carbon/human/listener)
	if(!speaker || !listener?.ckey)
		return null
	return "[listener.ckey]:[smart_npc_talk_key(speaker)]"

/datum/controller/subsystem/smartnpc/proc/get_memory_log(mob/living/carbon/human/npc/speaker, mob/living/carbon/human/listener)
	var/key = conversation_key(speaker, listener)
	if(!key)
		return list()
	if(!islist(conversation_memory[key]))
		conversation_memory[key] = list()
		var/saved = smart_npc_load_summary(listener, smart_npc_talk_key(speaker))
		if(saved)
			conversation_memory[key] += list(list("role" = "system", "content" = "Earlier tonight, in brief: [saved]"))
	return conversation_memory[key]

/datum/controller/subsystem/smartnpc/proc/remember_turn(mob/living/carbon/human/npc/speaker, mob/living/carbon/human/listener, player_line, npc_line)
	var/key = conversation_key(speaker, listener)
	if(!key)
		return
	var/list/log = get_memory_log(speaker, listener)
	if(player_line)
		log += list(list("role" = "user", "content" = player_line))
	if(npc_line)
		log += list(list("role" = "assistant", "content" = npc_line))
	while(length(log) > SMART_NPC_MEMORY_TURNS * 2)
		log.Cut(1, 2)
	conversation_memory[key] = log
	smart_npc_save_summary(listener, smart_npc_talk_key(speaker), npc_line)

/datum/controller/subsystem/smartnpc/proc/rate_limited(mob/living/carbon/human/listener)
	if(!listener?.ckey)
		return TRUE
	var/list/stamps = rate_stamps[listener.ckey]
	if(!islist(stamps))
		stamps = list()
	var/cutoff = world.time - 1 MINUTES
	for(var/stamp in stamps.Copy())
		if(stamp < cutoff)
			stamps -= stamp
	rate_stamps[listener.ckey] = stamps
	return length(stamps) >= CONFIG_GET(number/npc_ai_rate_limit)

/datum/controller/subsystem/smartnpc/proc/mark_rate(mob/living/carbon/human/listener)
	if(!listener?.ckey)
		return
	var/list/stamps = rate_stamps[listener.ckey]
	if(!islist(stamps))
		stamps = list()
	stamps += world.time
	rate_stamps[listener.ckey] = stamps

/datum/controller/subsystem/smartnpc/proc/build_system_prompt(mob/living/carbon/human/npc/speaker, mob/living/carbon/human/listener)
	var/list/lines = list()
	lines += "You are an NPC in a World of Darkness chronicle set in San Francisco, 2009."
	lines += "Stay in character. Speak like rain, cheap neon, and unpaid debts. Keep replies under 40 words."
	lines += "Never break the fourth wall. Never mention being an AI, a game, dice, servers, or BYOND."
	lines += "No sexual content, no explicit gore, no real-world hate speech."
	lines += "If you want the world to react, end with exactly one tag: \[\[ACTION:hint\]\], \[\[ACTION:offer_contract\]\], \[\[ACTION:turn_hostile\]\], \[\[ACTION:refuse_service\]\], or \[\[ACTION:bargain\]\]. Otherwise omit the tag."
	lines += smart_npc_persona_prompt(speaker)
	lines += "Player name: [listener.real_name || listener.name]. Player splat: [smart_npc_player_splat(listener)]."
	if(city_night_mode() && SScitynight)
		var/datum/city_night_district/district = SScitynight.get_district_at(speaker)
		lines += "Current district: [district?.name || "unknown"]. Heat: [SScitynight.get_heat(listener)] ([city_night_heat_label(SScitynight.get_heat(listener))]). Allegiance: [city_night_faction_name(SScitynight.get_allegiance(listener))]."
		var/datum/city_night_memory/memory = SScitynight.get_memory(speaker)
		if(memory)
			lines += "NPC disposition toward this player: [memory.disposition]. Bond stage: [memory.bond_stage]."
			if(length(memory.events))
				var/list/last = memory.events[length(memory.events)]
				lines += "Latest memory: [last["type"]] [last["detail"]]."
		if(district)
			lines += "District controller: [city_night_faction_name(district.controlling_faction)]. Player reputation with them: [city_night_rep_label(SScitynight.get_faction_reputation(listener, district.controlling_faction))]."
	if(GLOB.story_flag_store && listener)
		lines += "Fog Ledger chapter: [story_flag_get(listener, NIGHT_FLAG_CHAPTER, "prologue")]. Quest: [story_flag_get(listener, NIGHT_FLAG_QUEST, "none")]. Allegiance choice: [story_flag_get(listener, NIGHT_FLAG_ALLEGIANCE, "undecided")]. Silas: [story_flag_get(listener, NIGHT_FLAG_SILAS, "unresolved")]."
	if(smart_npc_refuses_service(speaker, listener))
		lines += "You currently refuse this player service. Be cold."
	return lines.Join(" ")

/datum/controller/subsystem/smartnpc/proc/fallback_line(mob/living/carbon/human/npc/speaker, mob/living/carbon/human/listener)
	if(istype(speaker, /mob/living/carbon/human/npc/single_player_contact))
		var/mob/living/carbon/human/npc/single_player_contact/contact = speaker
		if(length(contact.persona?.barks))
			return pick(contact.persona.barks)
	if(istype(speaker, /mob/living/carbon/human/npc/night_campaign))
		var/mob/living/carbon/human/npc/night_campaign/story_npc = speaker
		if(story_npc.talk_line)
			return story_npc.talk_line
	return smart_npc_social_line(speaker, listener)

/datum/controller/subsystem/smartnpc/proc/begin_conversation(mob/living/carbon/human/npc/speaker, mob/living/carbon/human/listener, raw_line)
	if(!istype(speaker) || !istype(listener) || !listener.client)
		return FALSE
	if(speaker.stat != STABLE || listener.stat == DEAD)
		return FALSE
	if(get_dist(speaker, listener) > SMART_NPC_TALK_RANGE)
		to_chat(listener, span_warning("You need to get closer to talk."))
		return FALSE
	if(speaker.is_talking || active_speakers[speaker])
		to_chat(listener, span_notice("[speaker] is already talking."))
		return FALSE

	var/player_line = smart_npc_sanitize_player_line(raw_line)
	if(!length(player_line))
		player_line = "..."

	speaker.face_atom(listener)
	listener.face_atom(speaker)

	if(smart_npc_refuses_service(speaker, listener))
		speaker.realistic_say(smart_npc_social_line(speaker, listener))
		return TRUE

	if(!npc_ai_enabled() || rate_limited(listener))
		speaker.realistic_say(fallback_line(speaker, listener))
		return TRUE

	var/list/messages = list()
	messages += list(list("role" = "system", "content" = build_system_prompt(speaker, listener)))
	for(var/list/turn as anything in get_memory_log(speaker, listener))
		if(islist(turn) && turn["role"] && turn["content"])
			messages += list(turn)
	messages += list(list("role" = "user", "content" = player_line))

	var/list/payload = list(
		"model" = CONFIG_GET(string/npc_ai_model),
		"messages" = messages,
		"max_tokens" = CONFIG_GET(number/npc_ai_max_tokens),
		"temperature" = 0.8,
		"stream" = FALSE,
	)
	var/list/headers = list("Content-Type" = "application/json")
	var/api_key = CONFIG_GET(string/npc_ai_api_key)
	if(length(api_key))
		headers["Authorization"] = "Bearer [api_key]"

	var/datum/http_request/http = new()
	http.prepare("POST", CONFIG_GET(string/npc_ai_endpoint), json_encode(payload), headers, timeout_seconds = CONFIG_GET(number/npc_ai_timeout))
	http.begin_async()

	var/datum/smart_npc_request/pending = new()
	pending.request = http
	pending.npc_ref = WEAKREF(speaker)
	pending.player_ref = WEAKREF(listener)
	pending.started_at = world.time
	pending.timeout_at = world.time + CONFIG_GET(number/npc_ai_timeout) SECONDS
	pending.fallback_line = fallback_line(speaker, listener)
	pending.player_line = player_line
	pending.npc_key = smart_npc_talk_key(speaker)
	pending_requests += pending
	active_speakers[speaker] = TRUE
	mark_rate(listener)

	speaker.is_talking = TRUE
	ADD_TRAIT(speaker, TRAIT_THINKING_IN_CHARACTER, CURRENTLY_TYPING_TRAIT)
	speaker.create_typing_indicator()
	return TRUE

/datum/controller/subsystem/smartnpc/proc/finish_request(datum/smart_npc_request/pending, success, reply_text, action)
	var/mob/living/carbon/human/npc/speaker = pending.npc()
	var/mob/living/carbon/human/listener = pending.player()
	if(speaker)
		speaker.remove_typing_indicator()
		REMOVE_TRAIT(speaker, TRAIT_THINKING_IN_CHARACTER, CURRENTLY_TYPING_TRAIT)
		speaker.is_talking = FALSE
		active_speakers -= speaker
	pending_requests -= pending

	var/spoken = success ? reply_text : pending.fallback_line
	if(!spoken)
		spoken = pending.fallback_line || "..."
	if(speaker && speaker.stat == STABLE)
		speaker.say(spoken)
	if(speaker && listener)
		remember_turn(speaker, listener, pending.player_line, spoken)
		if(success)
			apply_action(speaker, listener, action)
	qdel(pending)

/datum/controller/subsystem/smartnpc/proc/apply_action(mob/living/carbon/human/npc/speaker, mob/living/carbon/human/listener, action)
	if(!istype(speaker) || !istype(listener) || !action || action == SMART_NPC_ACTION_NONE)
		return
	switch(action)
		if(SMART_NPC_ACTION_HINT)
			if(SSsingleplayer)
				var/datum/single_player_stronghold/hold = SSsingleplayer.pick_uncleared_stronghold()
				if(hold)
					to_chat(listener, span_notice("[speaker.real_name] tips you toward [hold.name], [single_player_direction_hint(listener, hold.center)]."))
		if(SMART_NPC_ACTION_OFFER_CONTRACT)
			if(SSsingleplayer && (istype(speaker, /mob/living/carbon/human/npc/single_player_fixer) || istype(speaker, /mob/living/carbon/human/npc/single_player_contact)))
				to_chat(listener, span_notice("[speaker.real_name] is willing to put work in front of you. Use the existing contract or talk menu."))
		if(SMART_NPC_ACTION_TURN_HOSTILE)
			if(speaker.hostile || speaker.aggressive || smart_npc_role_for(speaker) != SMART_NPC_ROLE_FRIENDLY)
				speaker.Aggro(listener, TRUE)
				speaker.ai_controller?.set_blackboard_key(BB_CURRENT_TARGET, listener)
		if(SMART_NPC_ACTION_REFUSE)
			if(city_night_mode() && SScitynight)
				SScitynight.remember_npc(speaker, CITY_NIGHT_MEMORY_THREATENED, "[listener.real_name] pressed too hard.", 1)
		if(SMART_NPC_ACTION_BARGAIN)
			to_chat(listener, span_notice("[speaker.real_name] is willing to bargain. Bribe, lead, or walk."))

/datum/controller/subsystem/smartnpc/proc/poll_requests()
	for(var/datum/smart_npc_request/pending as anything in pending_requests.Copy())
		if(!pending?.request)
			finish_request(pending, FALSE)
			continue
		if(world.time >= pending.timeout_at)
			finish_request(pending, FALSE)
			continue
		if(!pending.request.is_complete())
			continue
		var/datum/http_response/response = pending.request.into_response()
		if(response.errored || response.status_code != 200 || !response.body)
			finish_request(pending, FALSE)
			continue
		var/reply
		try
			var/list/decoded = json_decode(response.body)
			var/list/choices = decoded["choices"]
			if(islist(choices) && length(choices))
				var/list/first = choices[1]
				var/list/message = first["message"]
				reply = message["content"]
		catch
			reply = null
		var/list/parsed = smart_npc_parse_reply(reply)
		if(!parsed[1])
			finish_request(pending, FALSE)
			continue
		finish_request(pending, TRUE, parsed[1], parsed[2])
