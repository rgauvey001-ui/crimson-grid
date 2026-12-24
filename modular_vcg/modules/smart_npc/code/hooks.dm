/mob/living/carbon/human/npc
	ai_controller = /datum/ai_controller/smart_npc

/mob/living/carbon/human/npc/Initialize(mapload)
	. = ..()
	if(smart_npc_should_control(src) && !ai_controller)
		ai_controller = new /datum/ai_controller/smart_npc(src)
	smart_npc_restore_appearance(src)

/mob/living/carbon/human/npc/handle_attacked(datum/source, atom/attacker, attack_flags)
	if(!(attack_flags & (ATTACKER_STAMINA_ATTACK|ATTACKER_SHOVING)))
		SEND_SIGNAL(SSdcs, COMSIG_GLOB_REPORT_CRIME, CRIME_FIREFIGHT, get_turf(src))
		if(isliving(attacker))
			smart_npc_alert_allies(src, attacker)
	Aggro(attacker, TRUE)

/mob/living/carbon/human/npc/handle_bumped(mob/living/carbon/human/npc/source, mob/living/bumping)
	SIGNAL_HANDLER
	if(smart_npc_should_yield(source) && isliving(bumping))
		smart_npc_yield_from(source, bumping)
		return
	if(bumping.can_mobswap_with(source))
		return
	source.Annoy(bumping)

/mob/living/carbon/human/npc/examine(mob/user)
	. = ..()
	if(smart_npc_is_named(src))
		. += span_notice("You can talk to them: say something nearby, or use Talk.")

/mob/living/carbon/human/npc/handle_automated_movement()
	if(smart_npc_ai_awake(src))
		if(danger_source && !ai_controller.blackboard[BB_CURRENT_TARGET] && !smart_npc_cannot_see(src, danger_source) && smart_npc_valid_combat_target(src, danger_source))
			ai_controller.set_blackboard_key(BB_CURRENT_TARGET, danger_source)
		return
	return ..()

/mob/living/carbon/human/npc/Life(seconds_per_tick, times_fired)
	. = ..()
	smart_npc_restore_appearance(src)
	if(!smart_npc_ai_awake(src) || IS_UNCONSCIOUS_OR_CRIT(src))
		return
	if(danger_source && ai_controller && !ai_controller.blackboard[BB_CURRENT_TARGET] && !smart_npc_cannot_see(src, danger_source) && smart_npc_valid_combat_target(src, danger_source))
		ai_controller.set_blackboard_key(BB_CURRENT_TARGET, danger_source)

/mob/living/carbon/human/proc/smart_npc_grant_talk_verb()
	add_verb(src, /mob/living/carbon/human/proc/smart_npc_talk)

/mob/living/carbon/human/proc/smart_npc_talk()
	set name = "Talk"
	set category = "IC"
	set desc = "Talk to a nearby named NPC."

	var/list/nearby = list()
	for(var/mob/living/carbon/human/npc/candidate in oview(SMART_NPC_TALK_RANGE, src))
		if(smart_npc_is_named(candidate) && candidate.stat == STABLE)
			nearby += candidate
	if(!length(nearby))
		to_chat(src, span_warning("No one nearby wants a conversation."))
		return
	var/mob/living/carbon/human/npc/chosen = nearby[1]
	if(length(nearby) > 1)
		chosen = tgui_input_list(src, "Who are you talking to?", "Talk", nearby)
	if(!chosen)
		return
	var/line = tgui_input_text(src, "What do you say to [chosen.real_name || chosen.name]?", "Talk", max_length = SMART_NPC_PLAYER_LINE_CAP)
	if(!line)
		return
	SSsmartnpc.begin_conversation(chosen, src, line)

/mob/living/carbon/human/npc/verb/smart_npc_talk_to()
	set name = "Talk"
	set category = "NPC"
	set src in oview(SMART_NPC_TALK_RANGE)
	set desc = "Talk to this NPC."

	if(!usr || !ishuman(usr) || !smart_npc_is_named(src))
		return
	var/mob/living/carbon/human/visitor = usr
	var/line = tgui_input_text(visitor, "What do you say to [real_name || name]?", "Talk", max_length = SMART_NPC_PLAYER_LINE_CAP)
	if(!line)
		return
	SSsmartnpc.begin_conversation(src, visitor, line)

/mob/living/carbon/human/npc/single_player_contact/talk_to(mob/living/carbon/human/visitor)
	if(smart_npc_refuses_service(src, visitor))
		realistic_say(smart_npc_social_line(src, visitor))
		return
	if(city_night_mode() && SScitynight)
		var/datum/city_night_memory/memory = SScitynight.get_memory(src)
		if(memory && (memory.disposition >= 15 || length(memory.events)))
			realistic_say(smart_npc_social_line(src, visitor))
	return ..()

/mob/living/carbon/human/npc/single_player_fixer/attack_hand(mob/living/user, list/modifiers)
	if(single_player_mode() && ishuman(user) && smart_npc_refuses_service(src, user))
		realistic_say(smart_npc_social_line(src, user))
		return TRUE
	return ..()

/mob/living/carbon/human/npc/single_player_clinic_aide/attack_hand(mob/living/user, list/modifiers)
	if(single_player_mode() && ishuman(user) && smart_npc_refuses_service(src, user))
		realistic_say(smart_npc_social_line(src, user))
		return TRUE
	return ..()

/mob/living/carbon/human/npc/solo_campaign_broker/attack_hand(mob/living/user, list/modifiers)
	if(solo_campaign_enabled() && ishuman(user) && smart_npc_refuses_service(src, user))
		realistic_say(smart_npc_social_line(src, user))
		return TRUE
	return ..()

/mob/living/carbon/human/npc/single_player_hostile/Life(seconds_per_tick, times_fired)
	. = ..()
	if(!smart_npc_ai_awake(src) || !danger_source)
		return
	ai_controller?.set_blackboard_key(BB_CURRENT_TARGET, danger_source)

/mob/living/carbon/human/npc/city_night_patrol/Life(seconds_per_tick, times_fired)
	. = ..()
	if(!smart_npc_ai_awake(src) || !danger_source)
		return
	ai_controller?.set_blackboard_key(BB_CURRENT_TARGET, danger_source)
