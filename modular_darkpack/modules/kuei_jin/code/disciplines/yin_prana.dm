/datum/discipline/kuei_jin/yin_prana
	name = "Yin Prana"
	desc = {"Shape the cold breath of death.
● Chill of the Grave: a deathly touch
●● Ghost Soul Walk: fade from living eyes
●●● Yin Body: wear the corpse's resilience"}
	id = DISCIPLINE_YIN_PRANA
	icon_state = "obfuscate"
	power_type = /datum/discipline_power/kuei_jin/yin_prana
	selectable = TRUE

/datum/discipline_power/kuei_jin/yin_prana
	chi_aspect = CHI_ASPECT_YIN
	activate_sound = 'modular_darkpack/modules/deprecated/sounds/obfuscate_activate.ogg'
	deactivate_sound = 'modular_darkpack/modules/deprecated/sounds/obfuscate_deactivate.ogg'

/datum/discipline_power/kuei_jin/yin_prana/chill_of_the_grave
	name = "Chill of the Grave"
	desc = "Lay a hand on a victim and pour grave-cold Yin into their flesh."
	level = 1
	vitae_cost = 1
	target_type = TARGET_LIVING
	range = 1
	hostile = TRUE
	aggravating = TRUE
	cooldown_length = 8 SECONDS
	check_flags = DISC_CHECK_CAPABLE | DISC_CHECK_FREE_HAND

/datum/discipline_power/kuei_jin/yin_prana/chill_of_the_grave/activate(mob/living/target)
	. = ..()
	target.apply_damage(20, BURN)
	target.adjust_bodytemperature(-40)
	target.visible_message(span_danger("[owner] touches [target] and frost races across [target.p_their()] skin!"), span_userdanger("A deathly cold punches through you!"))

/datum/discipline_power/kuei_jin/yin_prana/ghost_soul_walk
	name = "Ghost Soul Walk"
	desc = "Thin your Hun until living eyes slide off you."
	level = 2
	vitae_cost = 1
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CAPABLE
	frenzy_usable = FALSE

/datum/discipline_power/kuei_jin/yin_prana/ghost_soul_walk/activate()
	. = ..()
	ADD_TRAIT(owner, TRAIT_OBFUSCATED, YIN_PRANA_TRAIT)
	to_chat(owner, span_notice("You step half a pace into the Yin World and vanish from casual sight."))

/datum/discipline_power/kuei_jin/yin_prana/ghost_soul_walk/deactivate()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_OBFUSCATED, YIN_PRANA_TRAIT)
	to_chat(owner, span_warning("You settle fully back into the Middle Kingdom."))

/datum/discipline_power/kuei_jin/yin_prana/yin_body
	name = "Yin Body"
	desc = "Let the corpse remember it is already dead. Ignore pain and soak punishment."
	level = 3
	vitae_cost = 2
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CONSCIOUS

/datum/discipline_power/kuei_jin/yin_prana/yin_body/activate()
	. = ..()
	ADD_TRAIT(owner, TRAIT_NOSOFTCRIT, YIN_PRANA_TRAIT)
	ADD_TRAIT(owner, TRAIT_ANALGESIA, YIN_PRANA_TRAIT)
	owner.apply_status_effect(/datum/status_effect/fortitude/three)
	to_chat(owner, span_warning("Your body goes corpse-cold and distant from pain."))

/datum/discipline_power/kuei_jin/yin_prana/yin_body/deactivate()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_NOSOFTCRIT, YIN_PRANA_TRAIT)
	REMOVE_TRAIT(owner, TRAIT_ANALGESIA, YIN_PRANA_TRAIT)
	owner.remove_status_effect(/datum/status_effect/fortitude/three)
