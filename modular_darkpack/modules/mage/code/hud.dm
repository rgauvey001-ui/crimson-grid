#define UI_LIVING_QUINTESSENCE "EAST-2:29,CENTER-3:4"
#define UI_LIVING_PARADOX "EAST-2:29,CENTER-2:4"

/datum/splat/mage/add_relevent_huds(datum/hud/hud_used)
	hud_used.add_screen_object(/atom/movable/screen/mage_quintessence, HUD_MOB_QUINTESSENCE, HUD_GROUP_INFO)
	hud_used.add_screen_object(/atom/movable/screen/mage_paradox, HUD_MOB_PARADOX, HUD_GROUP_INFO)

/datum/splat/mage/update_relevent_huds()
	if(!owner?.hud_used)
		return
	owner.hud_used.screen_objects[HUD_MOB_QUINTESSENCE]?.update_icon()
	owner.hud_used.screen_objects[HUD_MOB_PARADOX]?.update_icon()

/atom/movable/screen/mage_quintessence
	name = "quintessence"
	icon = 'modular_darkpack/modules/werewolf_the_apocalypse/icons/hud_meters.dmi'
	icon_state = "gnosis0"
	screen_loc = UI_LIVING_QUINTESSENCE
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/mage_quintessence/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	update_icon()
	register_context()

/atom/movable/screen/mage_quintessence/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	context[SCREENTIP_CONTEXT_LMB] = "Check Quintessence"
	return CONTEXTUAL_SCREENTIP_SET

/atom/movable/screen/mage_quintessence/Click(location, control, params)
	. = ..()
	var/datum/splat/mage/mage = get_mage_splat(usr)
	if(!mage)
		return
	to_chat(usr, span_notice("Quintessence: [mage.quintessence]/[mage.max_quintessence] | Arete: [mage.arete] | Paradox: [mage.paradox]/[MAGE_MAX_PARADOX]"))

/atom/movable/screen/mage_quintessence/update_icon_state()
	var/datum/splat/mage/mage = get_mage_splat(hud?.mymob)
	if(!mage)
		icon_state = null
		return
	icon_state = "gnosis[clamp(round(mage.quintessence / 2), 0, 10)]"
	return ..()

/atom/movable/screen/mage_paradox
	name = "paradox"
	icon = 'modular_darkpack/modules/werewolf_the_apocalypse/icons/hud_meters.dmi'
	icon_state = "rage0"
	screen_loc = UI_LIVING_PARADOX
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/mage_paradox/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	update_icon()
	register_context()

/atom/movable/screen/mage_paradox/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	context[SCREENTIP_CONTEXT_LMB] = "Check Paradox"
	return CONTEXTUAL_SCREENTIP_SET

/atom/movable/screen/mage_paradox/Click(location, control, params)
	. = ..()
	var/datum/splat/mage/mage = get_mage_splat(usr)
	if(!mage)
		return
	to_chat(usr, span_notice("Paradox: [mage.paradox]/[MAGE_MAX_PARADOX] | Resonance: [mage.resonance] | Avatar: [mage.avatar_essence]"))

/atom/movable/screen/mage_paradox/update_icon_state()
	var/datum/splat/mage/mage = get_mage_splat(hud?.mymob)
	if(!mage)
		icon_state = null
		return
	icon_state = "rage[clamp(mage.paradox, 0, 10)]"
	return ..()

#undef UI_LIVING_QUINTESSENCE
#undef UI_LIVING_PARADOX
