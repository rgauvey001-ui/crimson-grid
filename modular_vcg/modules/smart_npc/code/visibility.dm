/// TRUE when living players cannot currently see this atom.
/proc/smart_npc_unseen_by_players(atom/target)
	if(!target)
		return TRUE
	if(target.invisibility > SEE_INVISIBLE_LIVING)
		return TRUE
	if(target.alpha <= 50)
		return TRUE
	if(isliving(target) && HAS_TRAIT(target, TRAIT_OBFUSCATED))
		return TRUE
	return FALSE

/// Restore a human NPC whose sprite, alpha, or invisibility got stuck.
/proc/smart_npc_restore_appearance(mob/living/carbon/human/npc/subject)
	if(!istype(subject) || subject.client)
		return
	var/needs_redraw = FALSE
	if(HAS_TRAIT(subject, TRAIT_OBFUSCATED))
		REMOVE_TRAIT(subject, TRAIT_OBFUSCATED, OBFUSCATE_TRAIT)
		REMOVE_TRAIT(subject, TRAIT_OBFUSCATED, MAGE_TRAIT)
		REMOVE_TRAIT(subject, TRAIT_OBFUSCATED, BONE_SHINTAI_TRAIT)
		REMOVE_TRAIT(subject, TRAIT_OBFUSCATED, YIN_PRANA_TRAIT)
		needs_redraw = TRUE
	if(subject.invisibility > SEE_INVISIBLE_LIVING)
		subject.invisibility = NONE
		needs_redraw = TRUE
	if(subject.alpha < 255)
		subject.alpha = 255
		needs_redraw = TRUE
	if(!subject.density)
		subject.density = TRUE
	if(!subject.icon)
		subject.icon = 'icons/mob/human/human.dmi'
		needs_redraw = TRUE
	if(needs_redraw)
		subject.update_body()

/// Unseen non-player mobs and leftover landmarks must not stay dense.
/proc/smart_npc_clear_unseen_blockers()
	for(var/mob/living/unseen as anything in GLOB.mob_living_list)
		if(unseen.client)
			continue
		if(!smart_npc_unseen_by_players(unseen))
			if(isnpc(unseen) && !unseen.density)
				unseen.density = TRUE
			continue
		if(isnpc(unseen))
			var/mob/living/carbon/human/npc/npc_mob = unseen
			if(istype(npc_mob))
				smart_npc_restore_appearance(npc_mob)
				continue
		if(unseen.density)
			unseen.density = FALSE
	for(var/obj/effect/landmark/marker in GLOB.landmarks_list)
		if(marker.invisibility > SEE_INVISIBLE_LIVING && marker.density)
			marker.density = FALSE
	for(var/obj/effect/landmark/single_player_drop/drop as anything in GLOB.landmarks_list)
		drop.density = FALSE
	for(var/obj/effect/landmark/night_campaign_drop/story_drop as anything in GLOB.landmarks_list)
		story_drop.density = FALSE

/// Keep NPC sprites visible and stop unseen leftovers from trapping anyone.
/proc/smart_npc_tick_visibility_and_yield()
	smart_npc_clear_unseen_blockers()
	for(var/mob/living/player as anything in GLOB.player_list)
		if(!player.client || player.stat == DEAD)
			continue
		smart_npc_free_boxed_player(player)
