/datum/discipline/mage/correspondence
	name = "Correspondence"
	desc = {"The Sphere of space, connection, and distance.
● Spatial Sense: read nearby patterns
●● Short Blink: step across a short gap
●●● Scry: look along a connection to a distant person"}
	id = SPHERE_CORRESPONDENCE
	icon_state = "auspex"
	power_type = /datum/discipline_power/mage/correspondence
	sphere_id = SPHERE_CORRESPONDENCE

/datum/discipline_power/mage/correspondence
	sphere_id = SPHERE_CORRESPONDENCE

/datum/discipline_power/mage/correspondence/spatial_sense
	name = "Spatial Sense"
	desc = "Feel the layout of nearby space and the living patterns in it."
	level = 1
	vitae_cost = 1
	cooldown_length = 8 SECONDS

/datum/discipline_power/mage/correspondence/spatial_sense/activate()
	. = ..()
	report_nearby_mobs(7)
	to_chat(owner, span_notice("You are in [get_area_name(owner, TRUE)]."))

/datum/discipline_power/mage/correspondence/short_blink
	name = "Short Blink"
	desc = "Fold a short distance and step to a nearby open tile."
	level = 2
	vitae_cost = 2
	vulgar = TRUE
	target_type = TARGET_TURF
	range = 6
	cooldown_length = 12 SECONDS
	violates_masquerade = TRUE

/datum/discipline_power/mage/correspondence/short_blink/activate(turf/target)
	. = ..()
	var/turf/destination = get_turf(target)
	if(!destination || destination.density)
		to_chat(owner, span_warning("That space will not take you."))
		return
	do_teleport(owner, destination, channel = TELEPORT_CHANNEL_MAGIC, no_effects = FALSE)
	to_chat(owner, span_notice("Space creases, and you are elsewhere."))

/datum/discipline_power/mage/correspondence/scry
	name = "Scry"
	desc = "Follow a connection to another living person and learn where they stand."
	level = 3
	vitae_cost = 2
	target_type = TARGET_LIVING
	range = 40
	cooldown_length = 15 SECONDS

/datum/discipline_power/mage/correspondence/scry/activate(mob/living/target)
	. = ..()
	to_chat(owner, span_notice("[target] is at [get_area_name(target, TRUE)], about [get_dist(owner, target)] paces away."))
	if(target.client)
		to_chat(target, span_warning("You feel watched, as if distance itself had thinned."))
