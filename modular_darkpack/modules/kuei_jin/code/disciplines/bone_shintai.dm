/datum/discipline/kuei_jin/bone_shintai
	name = "Bone Shintai"
	desc = {"Teach the skeleton to remember the grave.
● Corpse Skin: Yin hardens dead flesh
●● White Tiger Corpse: fade like a chill in the fog
●●● Bone Obedience: grow talons and armor from your own bones"}
	id = DISCIPLINE_BONE_SHINTAI
	icon_state = "protean"
	power_type = /datum/discipline_power/kuei_jin/bone_shintai
	selectable = TRUE

/datum/discipline_power/kuei_jin/bone_shintai
	chi_aspect = CHI_ASPECT_YIN
	activate_sound = 'modular_darkpack/modules/deprecated/sounds/protean_activate.ogg'
	deactivate_sound = 'modular_darkpack/modules/deprecated/sounds/protean_deactivate.ogg'

/obj/item/kuei_jin_bone_talons
	name = "bone talons"
	desc = "Calcified claws grown from a Hungry Dead skeleton."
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

/obj/item/kuei_jin_bone_talons/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_NATURAL, INNATE_TRAIT)

/datum/discipline_power/kuei_jin/bone_shintai/corpse_skin
	name = "Corpse Skin"
	desc = "Pour Yin through the flesh until it hangs like a drowned corpse and soaks punishment."
	level = 1
	vitae_cost = 1
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CONSCIOUS

/datum/discipline_power/kuei_jin/bone_shintai/corpse_skin/activate()
	. = ..()
	owner.apply_status_effect(/datum/status_effect/fortitude/one)
	ADD_TRAIT(owner, TRAIT_TOUGH_FLESH, BONE_SHINTAI_TRAIT)
	ADD_TRAIT(owner, TRAIT_PALE_AURA, BONE_SHINTAI_TRAIT)
	to_chat(owner, span_warning("Your skin goes corpse-white. Pain arrives late."))

/datum/discipline_power/kuei_jin/bone_shintai/corpse_skin/deactivate()
	. = ..()
	owner.remove_status_effect(/datum/status_effect/fortitude/one)
	REMOVE_TRAIT(owner, TRAIT_TOUGH_FLESH, BONE_SHINTAI_TRAIT)
	REMOVE_TRAIT(owner, TRAIT_PALE_AURA, BONE_SHINTAI_TRAIT)

/datum/discipline_power/kuei_jin/bone_shintai/white_tiger_corpse
	name = "White Tiger Corpse"
	desc = "Force Yin into skin and marrow until living eyes slide off a walking chill."
	level = 2
	vitae_cost = 1
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CAPABLE
	frenzy_usable = FALSE

/datum/discipline_power/kuei_jin/bone_shintai/white_tiger_corpse/activate()
	. = ..()
	ADD_TRAIT(owner, TRAIT_OBFUSCATED, BONE_SHINTAI_TRAIT)
	to_chat(owner, span_notice("You thin into a grave-cold outline. Only the chill remains."))

/datum/discipline_power/kuei_jin/bone_shintai/white_tiger_corpse/deactivate()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_OBFUSCATED, BONE_SHINTAI_TRAIT)
	to_chat(owner, span_warning("Your bones settle back into the visible world."))

/datum/discipline_power/kuei_jin/bone_shintai/bone_obedience
	name = "Bone Obedience"
	desc = "Command the skeleton to grow talons and a cage of bone armor."
	level = 3
	vitae_cost = 2
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CAPABLE | DISC_CHECK_FREE_HAND
	violates_masquerade = TRUE

/datum/discipline_power/kuei_jin/bone_shintai/bone_obedience/activate()
	. = ..()
	var/obj/item/kuei_jin_bone_talons/left_talon = new(owner)
	var/obj/item/kuei_jin_bone_talons/right_talon = new(owner)
	owner.put_in_hands(left_talon)
	owner.put_in_hands(right_talon)
	owner.apply_status_effect(/datum/status_effect/fortitude/two)
	ADD_TRAIT(owner, TRAIT_TOUGH_FLESH, BONE_SHINTAI_TRAIT)
	ADD_TRAIT(owner, TRAIT_MASQUERADE_VIOLATING_FACE, BONE_SHINTAI_TRAIT)
	owner.visible_message(span_danger("[owner]'s bones crack outward into ivory armor and talons!"), span_warning("Your skeleton obeys. Talons and armor bloom from the grave."))

/datum/discipline_power/kuei_jin/bone_shintai/bone_obedience/deactivate()
	. = ..()
	for(var/obj/item/kuei_jin_bone_talons/talon in owner.held_items)
		qdel(talon)
	for(var/obj/item/kuei_jin_bone_talons/talon in owner.contents)
		qdel(talon)
	owner.remove_status_effect(/datum/status_effect/fortitude/two)
	REMOVE_TRAIT(owner, TRAIT_TOUGH_FLESH, BONE_SHINTAI_TRAIT)
	REMOVE_TRAIT(owner, TRAIT_MASQUERADE_VIOLATING_FACE, BONE_SHINTAI_TRAIT)
