/datum/action/cooldown/mage_meditate
	name = "Meditate"
	desc = "Still the mind, listen to the Avatar, and draw a little Quintessence from the world."
	button_icon = 'modular_darkpack/modules/powers/icons/actions.dmi'
	button_icon_state = "auspex"
	cooldown_time = 25 SECONDS
	check_flags = AB_CHECK_IMMOBILE | AB_CHECK_CONSCIOUS

/datum/action/cooldown/mage_meditate/Activate(atom/target)
	. = ..()
	var/mob/living/carbon/human/user = owner
	if(!istype(user))
		return FALSE
	var/datum/splat/mage/mage = get_mage_splat(user)
	if(!mage)
		return FALSE

	to_chat(user, span_notice("You settle into meditation and listen for your Avatar."))
	if(!do_after(user, 6 SECONDS, target = user, timed_action_flags = IGNORE_HELD_ITEM))
		to_chat(user, span_warning("Your meditation is broken."))
		return FALSE

	var/gain = 1
	if(mage.has_focus())
		gain += 1
	var/obj/structure/mage_node/nearby_node = locate() in range(2, user)
	if(nearby_node)
		gain += nearby_node.draw(mage)
	mage.adjust_quintessence(gain)
	if(mage.paradox > 0 && mage.has_focus())
		mage.adjust_paradox(-1)
	to_chat(user, span_nicegreen("Quintessence settles into you. [mage.quintessence]/[mage.max_quintessence]. Paradox [mage.paradox]."))
	return TRUE

/datum/action/cooldown/mage_status
	name = "Avatar"
	desc = "Recall Arete, Quintessence, Paradox, affiliation, Avatar essence, and Resonance."
	button_icon = 'modular_darkpack/modules/powers/icons/actions.dmi'
	button_icon_state = "presence"
	cooldown_time = 2 SECONDS
	check_flags = NONE

/datum/action/cooldown/mage_status/Activate(atom/target)
	. = ..()
	var/datum/splat/mage/mage = get_mage_splat(owner)
	if(!mage)
		return FALSE
	to_chat(owner, span_notice("Affiliation: [mage.affiliation?.name || "Unaffiliated"] | Arete: [mage.arete] | Quintessence: [mage.quintessence]/[mage.max_quintessence] | Paradox: [mage.paradox]/[MAGE_MAX_PARADOX]"))
	to_chat(owner, span_notice("Avatar: [mage.avatar_essence] | Resonance: [mage.resonance] | Focus: [mage.has_focus() ? "ready" : "missing"]"))
	if(length(mage.locked_spheres))
		to_chat(owner, span_warning("Locked Spheres: [mage.locked_spheres.Join(", ")]"))
	return TRUE
