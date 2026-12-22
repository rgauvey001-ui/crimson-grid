/datum/action/cooldown/kuei_jin_feed
	name = "Draw Chi"
	desc = "Tear Chi from a grabbed victim's blood and breath."
	button_icon = 'modular_darkpack/modules/powers/icons/actions.dmi'
	button_icon_state = "bloodheal"
	cooldown_time = 3 SECONDS
	check_flags = AB_CHECK_HANDS_BLOCKED | AB_CHECK_IMMOBILE | AB_CHECK_CONSCIOUS

/datum/action/cooldown/kuei_jin_feed/Activate(atom/target)
	. = ..()
	var/mob/living/carbon/human/user = owner
	if(!istype(user))
		return FALSE
	if(!get_kuei_jin_splat(user))
		return FALSE
	user.vamp_bite()
	return TRUE

/datum/action/cooldown/kuei_jin_meditate
	name = "Meditate"
	desc = "Still the Hun, absorb ambient Chi, and quiet the P'o."
	button_icon = 'modular_darkpack/modules/powers/icons/actions.dmi'
	button_icon_state = "auspex"
	cooldown_time = 20 SECONDS
	check_flags = AB_CHECK_IMMOBILE | AB_CHECK_CONSCIOUS

/datum/action/cooldown/kuei_jin_meditate/Activate(atom/target)
	. = ..()
	var/mob/living/carbon/human/user = owner
	if(!istype(user))
		return FALSE
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(user)
	if(!kuei_jin)
		return FALSE

	to_chat(user, span_notice("You settle into meditation and listen for the breath of the Middle Kingdom."))
	if(!do_after(user, 6 SECONDS, target = user, timed_action_flags = IGNORE_HELD_ITEM))
		to_chat(user, span_warning("Your meditation is broken."))
		return FALSE

	var/yin_gain = 1
	var/yang_gain = 1
	var/turf/current_turf = get_turf(user)
	var/area/current_area = get_area(user)
	if(current_area?.outdoors && !SScity_time.daytime_started)
		yin_gain += 1
	if(SScity_time.daytime_started && current_turf && user.visible_to_sky())
		yang_gain += 1
	if(locate(/obj/structure/closet/crate/coffin) in range(1, user))
		yin_gain += 1

	kuei_jin.adjust_chi(yin_gain, CHI_ASPECT_YIN)
	kuei_jin.adjust_chi(yang_gain, CHI_ASPECT_YANG)
	kuei_jin.calm_po(1)
	to_chat(user, span_nicegreen("Ambient Chi settles into your Hun. Yin [kuei_jin.yin_chi]/[kuei_jin.max_yin_chi], Yang [kuei_jin.yang_chi]/[kuei_jin.max_yang_chi]."))
	return TRUE

/datum/splat/kuei_jin/proc/handle_chi_feeding(amount)
	if(amount <= 0)
		return
	adjust_chi(amount, preferred_gain_aspect())
	if(owner)
		to_chat(owner, span_warning("You drink stolen Chi. Yin [yin_chi]/[max_yin_chi], Yang [yang_chi]/[max_yang_chi]."))
