/datum/splat/kuei_jin/proc/adjust_po(amount)
	po_rating = clamp(po_rating + amount, 1, 10)
	if(po_rating >= hun_rating + 3)
		owner?.trigger_po_frenzy(owner, "The P'o rises")

/datum/splat/kuei_jin/proc/calm_po(amount = 1)
	hun_rating = clamp(hun_rating + amount, 1, 10)
	po_rating = clamp(po_rating - amount, 1, 10)
	if(owner && HAS_TRAIT(owner, TRAIT_IN_FRENZY) && hun_rating >= po_rating)
		owner.exit_frenzy_mode()
		to_chat(owner, span_nicegreen("Your Hun reasserts itself. The P'o recedes."))

/mob/living/proc/trigger_po_frenzy(atom/target, flavor_text = "The P'o")
	if(IS_UNCONSCIOUS(src))
		return
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(src)
	if(!kuei_jin)
		return
	if(HAS_TRAIT(src, TRAIT_IN_FRENZY))
		return

	var/datum/storyteller_roll/frenzy/po_roll = new()
	po_roll.applicable_stats = list(STAT_SELF_CONTROL)
	po_roll.difficulty = clamp(4 + kuei_jin.po_rating - kuei_jin.hun_rating, 3, 9)
	var/frenzy_result = po_roll.st_roll(src, target)
	if(frenzy_result <= 0)
		to_chat(src, span_userdanger("[flavor_text] overwhelms your Hun!"))
		var/victim = target
		if(!victim)
			victim = get_closest_atom(/atom, get_frenzy_victims(), src) || src
		enter_frenzy_mode(victim, source = "P'o")
		kuei_jin.adjust_po(1)
		return

	to_chat(src, span_green("[flavor_text] claws at your soul, but your Hun holds."))

/datum/storyteller_roll/frenzy/po
	bumper_text = "P'o"
	applicable_stats = list(STAT_SELF_CONTROL)

/datum/action/cooldown/kuei_jin_hun
	name = "Hun's Rebuke"
	desc = "Spend a moment of stillness to strengthen the Hun and force the P'o down."
	button_icon = 'modular_darkpack/modules/powers/icons/actions.dmi'
	button_icon_state = "presence"
	cooldown_time = 30 SECONDS
	check_flags = AB_CHECK_CONSCIOUS

/datum/action/cooldown/kuei_jin_hun/Activate(atom/target)
	. = ..()
	var/mob/living/carbon/human/user = owner
	if(!istype(user))
		return FALSE
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(user)
	if(!kuei_jin)
		return FALSE
	if(kuei_jin.get_total_chi() < 1)
		to_chat(user, span_warning("You need at least 1 Chi to calm the P'o."))
		return FALSE
	kuei_jin.spend_chi(1, CHI_ASPECT_MIXED)
	kuei_jin.calm_po(2)
	to_chat(user, span_nicegreen("You speak inwardly to the P'o. Hun [kuei_jin.hun_rating], P'o [kuei_jin.po_rating]."))
	return TRUE
