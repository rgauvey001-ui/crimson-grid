/mob/living/proc/try_solo_untorpor(force_now = FALSE)
	if(!single_player_mode() || !HAS_TRAIT(src, TRAIT_TORPOR))
		return FALSE
	if(stat == DEAD)
		return FALSE

	if(HAS_TRAIT(src, TRAIT_STAKED))
		if(!force_now)
			return FALSE
		if(iscarbon(src))
			var/mob/living/carbon/carbon_sleeper = src
			carbon_sleeper.remove_all_embedded_objects()
		REMOVE_TRAIT(src, TRAIT_STAKED, STAKE_TRAIT)

	if(bloodpool <= 0)
		adjust_blood_pool(1)

	if(get_kindred_splat(src))
		untorpor()
	else
		cure_torpor(DAMAGE_TRAIT, TRUE)
		cure_torpor(STAKE_TRAIT, TRUE)
	return TRUE

/datum/controller/subsystem/singleplayer/proc/process_softlocks()
	for(var/mob/living/carbon/human/sleeper as anything in GLOB.player_list)
		if(!istype(sleeper) || !sleeper.client)
			continue
		if(!HAS_TRAIT(sleeper, TRAIT_TORPOR))
			continue

		var/datum/splat/vampire/kindred/vampirism = get_kindred_splat(sleeper)
		if(HAS_TRAIT(sleeper, TRAIT_STAKED))
			if(!LAZYACCESS(stake_recovery, sleeper))
				stake_recovery[sleeper] = world.time + 90 SECONDS
				to_chat(sleeper, span_purple("Single-player mercy: the stake will work itself loose in about 90 seconds if no one else can help."))
			else if(world.time >= stake_recovery[sleeper])
				sleeper.try_solo_untorpor(TRUE)
				stake_recovery -= sleeper
			continue

		if(vampirism && COOLDOWN_FINISHED(vampirism, torpor_timer))
			if(sleeper.bloodpool <= 0)
				sleeper.adjust_blood_pool(1)
				to_chat(sleeper, span_notice("A last reserve of vitae stirs. You can attempt to awaken."))
			sleeper.untorpor()
