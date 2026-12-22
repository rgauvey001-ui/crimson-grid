#define UI_LIVING_YIN_CHI "EAST-2:29,CENTER-3:4"
#define UI_LIVING_YANG_CHI "EAST-2:29,CENTER-2:4"

/datum/splat/kuei_jin/add_relevent_huds(datum/hud/hud_used)
	hud_used.add_screen_object(/atom/movable/screen/yin_chi, HUD_MOB_YIN_CHI, HUD_GROUP_INFO)
	hud_used.add_screen_object(/atom/movable/screen/yang_chi, HUD_MOB_YANG_CHI, HUD_GROUP_INFO)

/datum/splat/kuei_jin/update_relevent_huds()
	if(!owner?.hud_used)
		return
	owner.hud_used.screen_objects[HUD_MOB_YIN_CHI]?.update_icon()
	owner.hud_used.screen_objects[HUD_MOB_YANG_CHI]?.update_icon()

/atom/movable/screen/yin_chi
	name = "yin chi"
	icon = 'modular_darkpack/modules/werewolf_the_apocalypse/icons/hud_meters.dmi'
	icon_state = "gnosis0"
	screen_loc = UI_LIVING_YIN_CHI
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/yin_chi/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	update_icon()
	register_context()

/atom/movable/screen/yin_chi/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	context[SCREENTIP_CONTEXT_LMB] = "Check Yin Chi"
	return CONTEXTUAL_SCREENTIP_SET

/atom/movable/screen/yin_chi/Click(location, control, params)
	. = ..()
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(usr)
	if(!kuei_jin)
		return
	to_chat(usr, span_notice("Yin Chi: [kuei_jin.yin_chi]/[kuei_jin.max_yin_chi] | Yang Chi: [kuei_jin.yang_chi]/[kuei_jin.max_yang_chi] | P'o: [kuei_jin.po_rating] | Hun: [kuei_jin.hun_rating]"))

/atom/movable/screen/yin_chi/update_icon_state()
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(hud?.mymob)
	if(!kuei_jin)
		icon_state = null
		return
	icon_state = "gnosis[clamp(kuei_jin.yin_chi, 0, 10)]"
	return ..()

/atom/movable/screen/yang_chi
	name = "yang chi"
	icon = 'modular_darkpack/modules/werewolf_the_apocalypse/icons/hud_meters.dmi'
	icon_state = "rage0"
	screen_loc = UI_LIVING_YANG_CHI
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/yang_chi/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	update_icon()
	register_context()

/atom/movable/screen/yang_chi/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	context[SCREENTIP_CONTEXT_LMB] = "Check Yang Chi"
	return CONTEXTUAL_SCREENTIP_SET

/atom/movable/screen/yang_chi/Click(location, control, params)
	. = ..()
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(usr)
	if(!kuei_jin)
		return
	to_chat(usr, span_notice("Yang Chi: [kuei_jin.yang_chi]/[kuei_jin.max_yang_chi] | Yin Chi: [kuei_jin.yin_chi]/[kuei_jin.max_yin_chi] | Imbalance: [kuei_jin.get_imbalance() || "balanced"]"))

/atom/movable/screen/yang_chi/update_icon_state()
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(hud?.mymob)
	if(!kuei_jin)
		icon_state = null
		return
	icon_state = "rage[clamp(kuei_jin.yang_chi, 0, 10)]"
	return ..()

#undef UI_LIVING_YIN_CHI
#undef UI_LIVING_YANG_CHI
