/datum/discipline/kuei_jin/demon_shintai
	name = "Demon Shintai"
	desc = {"Let the P'o wear the flesh.
● Demon Chi: claws and a killer's poise
●● Demon Armor: harden the corpse against harm
●●● Demon Form: fully manifest the P'o's weapons"}
	id = DISCIPLINE_DEMON_SHINTAI
	icon_state = "protean"
	power_type = /datum/discipline_power/kuei_jin/demon_shintai
	selectable = TRUE

/datum/discipline_power/kuei_jin/demon_shintai
	chi_aspect = CHI_ASPECT_YANG
	activate_sound = 'modular_darkpack/modules/deprecated/sounds/protean_activate.ogg'
	deactivate_sound = 'modular_darkpack/modules/deprecated/sounds/protean_deactivate.ogg'
	violates_masquerade = TRUE

/obj/item/kuei_jin_claws
	name = "demon claws"
	desc = "Black talons shaped by the P'o."
	icon_state = "gangrel"
	icon = 'modular_darkpack/modules/weapons/icons/weapons.dmi'
	lefthand_file = 'modular_darkpack/modules/deprecated/icons/lefthand.dmi'
	righthand_file = 'modular_darkpack/modules/deprecated/icons/righthand.dmi'
	hitsound = 'sound/items/weapons/slash.ogg'
	force = 1 LETHAL_TTRPG_DAMAGE
	damtype = AGGRAVATED
	sharpness = SHARP_POINTY
	item_flags = DROPDEL
	masquerade_violating = TRUE
	obj_flags = NONE
	st_attack_attribute = STAT_BRAWL

/obj/item/kuei_jin_claws/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_NATURAL, INNATE_TRAIT)

/datum/discipline_power/kuei_jin/demon_shintai/demon_chi
	name = "Demon Chi"
	desc = "Grow the P'o's claws and strike with demonic force."
	level = 1
	vitae_cost = 1
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CAPABLE | DISC_CHECK_FREE_HAND

/datum/discipline_power/kuei_jin/demon_shintai/demon_chi/activate()
	. = ..()
	var/obj/item/kuei_jin_claws/left_claw = new(owner)
	var/obj/item/kuei_jin_claws/right_claw = new(owner)
	owner.put_in_hands(left_claw)
	owner.put_in_hands(right_claw)
	owner.visible_message(span_warning("[owner]'s nails blacken into hooked claws!"), span_warning("The P'o pushes claws through your fingers."))

/datum/discipline_power/kuei_jin/demon_shintai/demon_chi/deactivate()
	. = ..()
	for(var/obj/item/kuei_jin_claws/claw in owner.held_items)
		qdel(claw)
	for(var/obj/item/kuei_jin_claws/claw in owner.contents)
		qdel(claw)

/datum/discipline_power/kuei_jin/demon_shintai/demon_armor
	name = "Demon Armor"
	desc = "The P'o plates your flesh against blades and bullets."
	level = 2
	vitae_cost = 1
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CONSCIOUS

/datum/discipline_power/kuei_jin/demon_shintai/demon_armor/activate()
	. = ..()
	owner.apply_status_effect(/datum/status_effect/fortitude/two)
	ADD_TRAIT(owner, TRAIT_TOUGH_FLESH, DEMON_SHINTAI_TRAIT)
	to_chat(owner, span_warning("Your skin hardens like lacquered bone."))

/datum/discipline_power/kuei_jin/demon_shintai/demon_armor/deactivate()
	. = ..()
	owner.remove_status_effect(/datum/status_effect/fortitude/two)
	REMOVE_TRAIT(owner, TRAIT_TOUGH_FLESH, DEMON_SHINTAI_TRAIT)

/datum/discipline_power/kuei_jin/demon_shintai/demon_form
	name = "Demon Form"
	desc = "Fully manifest the P'o: claws, armor, and a predator's strength."
	level = 3
	vitae_cost = 2
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CAPABLE | DISC_CHECK_FREE_HAND
	grouped_powers = list(
		/datum/discipline_power/kuei_jin/demon_shintai/demon_chi,
		/datum/discipline_power/kuei_jin/demon_shintai/demon_armor,
	)

/datum/discipline_power/kuei_jin/demon_shintai/demon_form/activate()
	. = ..()
	var/obj/item/kuei_jin_claws/left_claw = new(owner)
	var/obj/item/kuei_jin_claws/right_claw = new(owner)
	owner.put_in_hands(left_claw)
	owner.put_in_hands(right_claw)
	owner.apply_status_effect(/datum/status_effect/fortitude/three)
	owner.apply_status_effect(/datum/status_effect/potence, 2)
	ADD_TRAIT(owner, TRAIT_TOUGH_FLESH, DEMON_SHINTAI_TRAIT)
	ADD_TRAIT(owner, TRAIT_MASQUERADE_VIOLATING_FACE, DEMON_SHINTAI_TRAIT)
	owner.visible_message(span_danger("[owner] twists into a demonic war-shape!"), span_userdanger("The P'o wears your body like a weapon."))

/datum/discipline_power/kuei_jin/demon_shintai/demon_form/deactivate()
	. = ..()
	for(var/obj/item/kuei_jin_claws/claw in owner.held_items)
		qdel(claw)
	for(var/obj/item/kuei_jin_claws/claw in owner.contents)
		qdel(claw)
	owner.remove_status_effect(/datum/status_effect/fortitude/three)
	owner.remove_status_effect(/datum/status_effect/potence)
	REMOVE_TRAIT(owner, TRAIT_TOUGH_FLESH, DEMON_SHINTAI_TRAIT)
	REMOVE_TRAIT(owner, TRAIT_MASQUERADE_VIOLATING_FACE, DEMON_SHINTAI_TRAIT)
