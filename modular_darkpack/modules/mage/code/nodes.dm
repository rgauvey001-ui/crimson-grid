GLOBAL_LIST_EMPTY(mage_list)
GLOBAL_LIST_EMPTY(mage_nodes)

/obj/structure/mage_node
	name = "quiet Node"
	desc = "A place where Quintessence beads in the air. Sleepers feel only a strange hush."
	icon = 'icons/obj/antags/cult/rune.dmi'
	icon_state = "1"
	anchored = TRUE
	density = FALSE
	var/quintessence_left = 12
	var/max_quintessence = 12

/obj/structure/mage_node/Initialize(mapload)
	. = ..()
	GLOB.mage_nodes += src

/obj/structure/mage_node/Destroy()
	GLOB.mage_nodes -= src
	return ..()

/obj/structure/mage_node/examine(mob/user)
	. = ..()
	if(ismage(user))
		. += span_notice("Quintessence remaining: [quintessence_left]/[max_quintessence]. Meditate nearby or touch it to draw.")

/obj/structure/mage_node/attack_hand(mob/living/user, list/modifiers)
	. = ..()
	var/datum/splat/mage/mage = get_mage_splat(user)
	if(!mage)
		to_chat(user, span_notice("The air feels oddly still, then ordinary again."))
		return
	mage.regain_from_node(src)

/obj/structure/mage_node/proc/draw(datum/splat/mage/mage)
	if(quintessence_left <= 0)
		return 0
	var/gain = min(2, quintessence_left)
	quintessence_left -= gain
	if(quintessence_left <= 0)
		name = "spent Node"
		desc = "The wonder has gone out of this place, at least for tonight."
	return gain

/obj/structure/mage_node/chantry
	name = "chantry Node"
	quintessence_left = 18
	max_quintessence = 18

/proc/ensure_mage_nodes()
	if(length(GLOB.mage_nodes) >= 3)
		return
	var/spawned = 0
	for(var/area/city_area as anything in GLOB.areas)
		if(spawned >= 3)
			break
		if(!city_area)
			continue
		var/area_name = LOWER_TEXT("[city_area.name]")
		if(!findtext(area_name, "park") && !findtext(area_name, "church") && !findtext(area_name, "library") && !findtext(area_name, "garden") && !findtext(area_name, "grave"))
			continue
		for(var/turf/open/candidate as anything in city_area)
			if(!isopenturf(candidate) || candidate.density)
				continue
			if(locate(/obj/structure/mage_node) in candidate)
				continue
			new /obj/structure/mage_node(candidate)
			spawned++
			break
	// Fallback so a solo night always has at least one Node somewhere walkable.
	if(!spawned)
		for(var/area/city_area as anything in GLOB.areas)
			if(spawned >= 2)
				break
			for(var/turf/open/candidate as anything in city_area)
				if(!isopenturf(candidate) || candidate.density)
					continue
				new /obj/structure/mage_node(candidate)
				spawned++
				break
