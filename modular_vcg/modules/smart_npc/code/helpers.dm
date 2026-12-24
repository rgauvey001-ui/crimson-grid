/// TRUE when this human NPC should run the smart AI controller.
/proc/smart_npc_should_control(mob/living/carbon/human/npc/subject)
	if(!istype(subject) || subject.client || subject.mind)
		return FALSE
	return TRUE

/// TRUE when the smart controller is awake and should own movement/combat.
/proc/smart_npc_ai_awake(mob/living/carbon/human/npc/subject)
	if(!istype(subject) || !istype(subject.ai_controller, /datum/ai_controller/smart_npc))
		return FALSE
	var/datum/ai_controller/controller = subject.ai_controller
	return controller.ai_status == AI_STATUS_ON || controller.ai_status == AI_STATUS_ON_LOW

/// Role bucket used by combat, surrender, and conversation.
/proc/smart_npc_role_for(mob/living/carbon/human/npc/subject)
	if(!istype(subject))
		return SMART_NPC_ROLE_STREET
	if(istype(subject, /mob/living/carbon/human/npc/single_player_hostile/gang/leader) \
		|| istype(subject, /mob/living/carbon/human/npc/single_player_hostile/hunter/leader) \
		|| istype(subject, /mob/living/carbon/human/npc/single_player_hostile/sabbat/leader) \
		|| istype(subject, /mob/living/carbon/human/npc/single_player_hostile/triad/leader) \
		|| istype(subject, /mob/living/carbon/human/npc/single_player_hostile/pentex/leader) \
		|| istype(subject, /mob/living/carbon/human/npc/night_campaign/silas_venn))
		return SMART_NPC_ROLE_BOSS
	if(istype(subject, /mob/living/carbon/human/npc/solo_campaign_ghoul) || istype(subject, /mob/living/carbon/human/npc/solo_campaign_vessel))
		return SMART_NPC_ROLE_FRIENDLY
	if(istype(subject, /mob/living/carbon/human/npc/single_player_hostile) \
		|| istype(subject, /mob/living/carbon/human/npc/city_night_warparty) \
		|| istype(subject, /mob/living/carbon/human/npc/solo_campaign_raider))
		return SMART_NPC_ROLE_HOSTILE
	if(istype(subject, /mob/living/carbon/human/npc/city_night_patrol) || istype(subject, /mob/living/carbon/human/npc/city_night_investigator))
		if(single_player_heat_crackdowns())
			return SMART_NPC_ROLE_HOSTILE
		return SMART_NPC_ROLE_STREET
	if(smart_npc_is_named(subject))
		return SMART_NPC_ROLE_FRIENDLY
	return SMART_NPC_ROLE_STREET

/// Named story, campaign, and street faces the player can converse with.
/proc/smart_npc_is_named(mob/living/carbon/human/npc/subject)
	if(!istype(subject))
		return FALSE
	if(istype(subject, /mob/living/carbon/human/npc/single_player_contact))
		return TRUE
	if(istype(subject, /mob/living/carbon/human/npc/single_player_fixer))
		return TRUE
	if(istype(subject, /mob/living/carbon/human/npc/single_player_clinic_aide))
		return TRUE
	if(istype(subject, /mob/living/carbon/human/npc/night_campaign))
		return TRUE
	if(istype(subject, /mob/living/carbon/human/npc/solo_campaign_broker))
		return TRUE
	return FALSE

/// Stable conversation/memory key for a named NPC.
/proc/smart_npc_talk_key(mob/living/carbon/human/npc/subject)
	if(!istype(subject))
		return null
	if(istype(subject, /mob/living/carbon/human/npc/single_player_fixer))
		return "moth"
	if(istype(subject, /mob/living/carbon/human/npc/single_player_clinic_aide))
		return "rook"
	if(istype(subject, /mob/living/carbon/human/npc/solo_campaign_broker))
		return "keys"
	if(istype(subject, /mob/living/carbon/human/npc/night_campaign/xue_lan))
		return "xue"
	if(istype(subject, /mob/living/carbon/human/npc/night_campaign/silas_venn))
		return "silas"
	if(istype(subject, /mob/living/carbon/human/npc/single_player_contact))
		var/mob/living/carbon/human/npc/single_player_contact/contact = subject
		if(contact.persona?.persona_id)
			return contact.persona.persona_id
	if(istype(subject, /mob/living/carbon/human/npc/night_campaign))
		var/mob/living/carbon/human/npc/night_campaign/story_npc = subject
		return story_npc.story_id || "story"
	return ckey(subject.real_name || subject.name)

/// Side tag so backup calls stay inside a crew.
/proc/smart_npc_side_id(mob/living/carbon/human/npc/subject)
	if(!istype(subject))
		return "street"
	if(istype(subject, /mob/living/carbon/human/npc/city_night_patrol))
		var/mob/living/carbon/human/npc/city_night_patrol/patrol = subject
		return "patrol_[patrol.faction_id]"
	if(istype(subject, /mob/living/carbon/human/npc/single_player_hostile/gang) || istype(subject, /mob/living/carbon/human/npc/single_player_hostile/gang/leader))
		return "tenderloin"
	if(istype(subject, /mob/living/carbon/human/npc/single_player_hostile/hunter) || istype(subject, /mob/living/carbon/human/npc/single_player_hostile/hunter/leader))
		return "hunters"
	if(istype(subject, /mob/living/carbon/human/npc/single_player_hostile/sabbat) || istype(subject, /mob/living/carbon/human/npc/single_player_hostile/sabbat/leader) || istype(subject, /mob/living/carbon/human/npc/city_night_warparty))
		return "sabbat"
	if(istype(subject, /mob/living/carbon/human/npc/single_player_hostile/triad) || istype(subject, /mob/living/carbon/human/npc/single_player_hostile/triad/leader))
		return "triad"
	if(istype(subject, /mob/living/carbon/human/npc/single_player_hostile/pentex) || istype(subject, /mob/living/carbon/human/npc/single_player_hostile/pentex/leader))
		return "pentex"
	if(istype(subject, /mob/living/carbon/human/npc/police) || istype(subject, /mob/living/carbon/human/npc/city_night_investigator))
		return "sfpd"
	if(istype(subject, /mob/living/carbon/human/npc/bandit))
		return "bandit"
	if(istype(subject, /mob/living/carbon/human/npc/night_campaign/silas_venn))
		return "silas"
	return "street_[subject.socialrole?.type || "none"]"

/// TRUE when two NPCs should treat each other as allies.
/proc/smart_npc_allied(mob/living/carbon/human/npc/first, mob/living/carbon/human/npc/second)
	if(!istype(first) || !istype(second) || first == second)
		return FALSE
	if(!smart_npc_is_crew(first) || !smart_npc_is_crew(second))
		return FALSE
	return smart_npc_side_id(first) == smart_npc_side_id(second)

/// Mortal crews can surrender or bargain. Fanatics and bosses usually will not.
/proc/smart_npc_can_surrender(mob/living/carbon/human/npc/subject)
	if(!istype(subject))
		return FALSE
	var/role = smart_npc_role_for(subject)
	if(role == SMART_NPC_ROLE_BOSS)
		return FALSE
	if(istype(subject, /mob/living/carbon/human/npc/single_player_hostile/sabbat) || istype(subject, /mob/living/carbon/human/npc/city_night_warparty))
		return FALSE
	if(istype(subject, /mob/living/carbon/human/npc/single_player_hostile/hunter))
		return FALSE
	if(role == SMART_NPC_ROLE_HOSTILE || istype(subject, /mob/living/carbon/human/npc/police) || istype(subject, /mob/living/carbon/human/npc/bandit))
		return TRUE
	return FALSE

/// Player-facing splat label for prompts and greetings.
/proc/smart_npc_player_splat(mob/living/carbon/human/user)
	if(!istype(user))
		return "unknown"
	if(get_kindred_splat(user))
		return "Kindred"
	if(get_kuei_jin_splat(user))
		return "Kuei-Jin"
	if(get_mage_splat(user))
		return "Mage"
	if(get_vampire_splat(user))
		return "vampire"
	return "mortal"

/// TRUE when the NPC cannot currently perceive this target because of obfuscation or invisibility.
/proc/smart_npc_cannot_see(mob/living/seer, atom/target)
	if(!seer || !target)
		return TRUE
	if(target.invisibility > seer.see_invisible)
		return TRUE
	if(isliving(target) && HAS_TRAIT(target, TRAIT_OBFUSCATED))
		return TRUE
	return FALSE

/// Nearby fire the NPC should flee.
/proc/smart_npc_nearby_fire(mob/living/carbon/human/npc/subject, range = 6)
	if(!istype(subject))
		return null
	for(var/obj/effect/abstract/turf_fire/fire as anything in SSturf_fire.processing)
		if(fire.z != subject.z || get_dist(subject, fire) > range)
			continue
		if(locate(/obj/effect/abstract/turf_fire) in view(range, subject))
			return fire
	if(subject.fire_stacks >= 1 || subject.on_fire)
		return subject
	return null

/// Adjacent cover turf that puts a dense object or wall between the NPC and a threat.
/proc/smart_npc_find_cover(mob/living/carbon/human/npc/subject, atom/threat)
	if(!istype(subject) || !threat)
		return null
	var/turf/best
	var/best_score = -100
	for(var/turf/candidate in range(3, subject))
		if(!isopenturf(candidate) || candidate.is_blocked_turf(exclude_mobs = TRUE))
			continue
		var/score = 0
		if(candidate.density)
			continue
		for(var/obj/blocker in candidate)
			if(blocker.density)
				score += 3
				break
		for(var/turf/adjacent as anything in orange(1, candidate))
			if(iswallturf(adjacent) || adjacent.density)
				score += 1
		score -= get_dist(candidate, subject)
		if(get_dist(candidate, threat) < 2)
			score -= 4
		if(score > best_score)
			best_score = score
			best = candidate
	if(best_score < 1)
		return null
	return best

/// Flank turf to the side of a target.
/proc/smart_npc_find_flank(mob/living/carbon/human/npc/subject, atom/target)
	if(!istype(subject) || !target)
		return null
	var/dir_to = get_dir(subject, target)
	var/list/sides = list(turn(dir_to, 90), turn(dir_to, -90), turn(dir_to, 45), turn(dir_to, -45))
	for(var/side in sides)
		var/turf/step = get_step(target, side)
		if(!step || !isopenturf(step) || step.is_blocked_turf(exclude_mobs = TRUE))
			continue
		return step
	return null

/// Draws the NPC's gun or backup weapon when combat starts.
/proc/smart_npc_ready_weapon(mob/living/carbon/human/npc/subject, prefer_ranged = TRUE)
	if(!istype(subject))
		return
	subject.set_combat_mode(TRUE)
	if(prefer_ranged && subject.my_weapon && istype(subject.my_weapon, /obj/item/gun))
		if(subject.get_active_held_item() != subject.my_weapon)
			subject.npc_draw_weapon()
		return
	if(subject.my_backup_weapon && subject.get_active_held_item() != subject.my_backup_weapon)
		subject.npc_draw_backup_weapon()
		return
	if(subject.my_weapon && subject.get_active_held_item() != subject.my_weapon)
		subject.npc_draw_weapon()

/// TRUE when the NPC currently has a usable gun in hand or inventory.
/proc/smart_npc_has_gun(mob/living/carbon/human/npc/subject)
	if(!istype(subject))
		return FALSE
	if(istype(subject.get_active_held_item(), /obj/item/gun))
		return TRUE
	return istype(subject.my_weapon, /obj/item/gun)

/// City Night or campaign standing that should make a named NPC refuse service.
/proc/smart_npc_refuses_service(mob/living/carbon/human/npc/subject, mob/living/carbon/human/visitor)
	if(!istype(subject) || !istype(visitor))
		return FALSE
	if(city_night_mode() && SScitynight)
		var/datum/city_night_memory/memory = SScitynight.get_memory(subject)
		if(memory && memory.disposition <= -50 && memory.bond_stage < CITY_NIGHT_BOND_SECOND)
			return TRUE
		var/datum/city_night_district/district = SScitynight.get_district_at(subject)
		if(district && SScitynight.get_faction_reputation(visitor, district.controlling_faction) <= CITY_NIGHT_REP_HOSTILE)
			return TRUE
		if(SScitynight.get_heat(visitor) >= CITY_NIGHT_HEAT_MANHUNT && istype(subject, /mob/living/carbon/human/npc/police))
			return TRUE
	return FALSE

/// Greeting line that uses memory, heat, and reputation.
/proc/smart_npc_social_line(mob/living/carbon/human/npc/subject, mob/living/carbon/human/visitor)
	if(!istype(subject) || !istype(visitor))
		return "Keep walking."
	var/player_name = visitor.real_name || visitor.name
	if(smart_npc_refuses_service(subject, visitor))
		return "We're done, [player_name]. I remember."
	if(city_night_mode() && SScitynight)
		var/datum/city_night_memory/memory = SScitynight.get_memory(subject)
		var/heat = SScitynight.get_heat(visitor)
		if(memory?.disposition >= 30)
			return "[player_name]. You came back. What do you need?"
		if(memory?.has_memory(CITY_NIGHT_MEMORY_HELPED) || memory?.has_memory(CITY_NIGHT_MEMORY_BRIBED))
			return "I remember you, [player_name]. Make it quick."
		if(heat >= CITY_NIGHT_HEAT_CRACKDOWN)
			return "Half the city is looking for you, [player_name]. Don't bleed on my stoop."
		if(memory && length(memory.events))
			return "[player_name]. Fog's thick tonight."
	return "You looking for someone?"
