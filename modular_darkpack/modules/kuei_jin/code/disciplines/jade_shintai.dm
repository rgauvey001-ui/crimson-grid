/datum/discipline/kuei_jin/jade_shintai
	name = "Jade Shintai"
	desc = {"Listen to the Dragon Lines under San Francisco.
● Stand Upon the Dragon's Back: root yourself to the earth
●● Tread the Thrashing Dragon's Tail: move light as rain
●●● Placate the Earth Dragon: pass through a wall as if it were mist"}
	id = DISCIPLINE_JADE_SHINTAI
	icon_state = "visceratika"
	power_type = /datum/discipline_power/kuei_jin/jade_shintai
	selectable = TRUE

/datum/discipline_power/kuei_jin/jade_shintai
	chi_aspect = CHI_ASPECT_MIXED
	activate_sound = 'modular_darkpack/modules/powers/sounds/visceratika.ogg'
	deactivate_sound = 'modular_darkpack/modules/powers/sounds/auspex/auspex_deactivate.ogg'

/datum/discipline_power/kuei_jin/jade_shintai/stand_upon_dragon
	name = "Stand Upon the Dragon's Back"
	desc = "Root your Chi to the ground. You cannot be knocked down while the earth holds you."
	level = 1
	vitae_cost = 1
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CONSCIOUS

/datum/discipline_power/kuei_jin/jade_shintai/stand_upon_dragon/activate()
	. = ..()
	ADD_TRAIT(owner, TRAIT_STUNIMMUNE, JADE_SHINTAI_TRAIT)
	owner.apply_status_effect(/datum/status_effect/fortitude/one)
	to_chat(owner, span_notice("The pavement answers. Your stance becomes a locked gate."))

/datum/discipline_power/kuei_jin/jade_shintai/stand_upon_dragon/deactivate()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_STUNIMMUNE, JADE_SHINTAI_TRAIT)
	owner.remove_status_effect(/datum/status_effect/fortitude/one)

/datum/discipline_power/kuei_jin/jade_shintai/tread_dragon_tail
	name = "Tread the Thrashing Dragon's Tail"
	desc = "Polarize your Chi until you move light, fast, and sure across broken ground."
	level = 2
	vitae_cost = 1
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CAPABLE

/datum/discipline_power/kuei_jin/jade_shintai/tread_dragon_tail/activate()
	. = ..()
	owner.apply_status_effect(/datum/status_effect/celerity/two)
	to_chat(owner, span_notice("Your feet barely kiss the street. The city feels thin under you."))

/datum/discipline_power/kuei_jin/jade_shintai/tread_dragon_tail/deactivate()
	. = ..()
	owner.remove_status_effect(/datum/status_effect/celerity/two)

/datum/discipline_power/kuei_jin/jade_shintai/placate_earth
	name = "Placate the Earth Dragon"
	desc = "Sing silently to stone and wood, then step through a wall no thicker than a doorway."
	level = 3
	vitae_cost = 1
	cooldown_length = 12 SECONDS
	check_flags = DISC_CHECK_CAPABLE
	violates_masquerade = TRUE

/datum/discipline_power/kuei_jin/jade_shintai/placate_earth/pre_activation_checks()
	. = ..()
	if(!.)
		return
	var/turf/front = get_step(owner, owner.dir)
	if(!front || !isclosedturf(front))
		to_chat(owner, span_warning("Face a wall, door, or other barrier first."))
		return FALSE
	var/turf/beyond = get_step(front, owner.dir)
	if(!beyond || !isopenturf(beyond) || beyond.density)
		to_chat(owner, span_warning("The earth will not open. There is no clear ground beyond that barrier."))
		return FALSE
	return TRUE

/datum/discipline_power/kuei_jin/jade_shintai/placate_earth/activate()
	. = ..()
	var/turf/front = get_step(owner, owner.dir)
	var/turf/beyond = front ? get_step(front, owner.dir) : null
	if(!beyond)
		return
	owner.visible_message(span_warning("[owner] presses a palm to the barrier and sinks through it like rain into brick."), span_notice("You ask the Earth Dragon for passage."))
	owner.forceMove(beyond)
