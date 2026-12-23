/datum/discipline/kuei_jin/tapestry
	name = "Tapestry"
	desc = {"Read and tug the Chi threads that stitch the Middle Kingdom together.
● Spirit Call: lure the unseen and read nearby souls
●● Chi Ward: thicken the Wall around your flesh
●●● Chi-Shaping: knot luck, heal a wound, or sour an enemy's breath"}
	id = DISCIPLINE_TAPESTRY
	icon_state = "auspex"
	power_type = /datum/discipline_power/kuei_jin/tapestry
	selectable = TRUE

/datum/discipline_power/kuei_jin/tapestry
	chi_aspect = CHI_ASPECT_MIXED
	activate_sound = 'modular_darkpack/modules/powers/sounds/auspex/auspex.ogg'
	deactivate_sound = 'modular_darkpack/modules/powers/sounds/auspex/auspex_deactivate.ogg'

/datum/discipline_power/kuei_jin/tapestry/spirit_call
	name = "Spirit Call"
	desc = "Pluck the Tapestry until nearby spirits and supernatural stains answer."
	level = 1
	vitae_cost = 1
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CONSCIOUS | DISC_CHECK_SEE

/datum/discipline_power/kuei_jin/tapestry/spirit_call/activate()
	. = ..()
	ADD_TRAIT(owner, TRAIT_THERMAL_VISION, TAPESTRY_TRAIT)
	report_threads()

/datum/discipline_power/kuei_jin/tapestry/spirit_call/deactivate()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_THERMAL_VISION, TAPESTRY_TRAIT)

/datum/discipline_power/kuei_jin/tapestry/spirit_call/proc/report_threads()
	var/found = FALSE
	for(var/mob/living/nearby in view(7, owner))
		if(nearby == owner)
			continue
		var/thread
		if(get_kuei_jin_splat(nearby))
			thread = "a Wan Kuei knot"
		else if(get_kindred_splat(nearby))
			thread = "Cainite vitae"
		else if(issupernatural(nearby))
			thread = "a restless spirit-stain"
		else if(nearby.stat != DEAD)
			thread = "living Chi"
		if(!thread)
			continue
		found = TRUE
		to_chat(owner, span_notice("[nearby] is tied to [thread]."))
	if(!found)
		to_chat(owner, span_notice("The Tapestry is quiet here. Even the ghosts have gone elsewhere."))

/datum/discipline_power/kuei_jin/tapestry/chi_ward
	name = "Chi Ward"
	desc = "Thicken the Wall around your body so blades and bullets arrive late."
	level = 2
	vitae_cost = 1
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CONSCIOUS

/datum/discipline_power/kuei_jin/tapestry/chi_ward/activate()
	. = ..()
	owner.apply_status_effect(/datum/status_effect/fortitude/two)
	ADD_TRAIT(owner, TRAIT_TOUGH_FLESH, TAPESTRY_TRAIT)
	to_chat(owner, span_notice("You knot the local Chi into a ward. The night has to push harder to touch you."))

/datum/discipline_power/kuei_jin/tapestry/chi_ward/deactivate()
	. = ..()
	owner.remove_status_effect(/datum/status_effect/fortitude/two)
	REMOVE_TRAIT(owner, TRAIT_TOUGH_FLESH, TAPESTRY_TRAIT)

/datum/discipline_power/kuei_jin/tapestry/chi_shaping
	name = "Chi-Shaping"
	desc = "Knot the Tapestry: mend your flesh, sour a nearby foe, or quiet the P'o."
	level = 3
	vitae_cost = 2
	cooldown_length = 16 SECONDS
	check_flags = DISC_CHECK_CONSCIOUS

/datum/discipline_power/kuei_jin/tapestry/chi_shaping/activate()
	. = ..()
	var/choice = tgui_input_list(owner, "How will you knot the Tapestry?", "Chi-Shaping", list("Mend the body", "Sour a foe", "Quiet the P'o"))
	if(!choice)
		return
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(owner)
	switch(choice)
		if("Mend the body")
			owner.heal_ordered_damage(35, list(BRUTE, BURN))
			to_chat(owner, span_nicegreen("You pull a clean thread through torn flesh."))
		if("Sour a foe")
			var/mob/living/target = null
			for(var/mob/living/nearby in oview(5, owner))
				if(nearby.stat == DEAD)
					continue
				target = nearby
				break
			if(!target)
				to_chat(owner, span_warning("No nearby foe. The knot unravels unused."))
				return
			target.apply_damage(20, STAMINA)
			target.adjust_confusion(5 SECONDS)
			target.visible_message(span_danger("[target] stumbles as the air around them goes sour!"), span_userdanger("Your luck turns rancid."))
		if("Quiet the P'o")
			kuei_jin?.calm_po(2)
			to_chat(owner, span_nicegreen("You stitch the Hun back over the demon soul."))
