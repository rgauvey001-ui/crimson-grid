/datum/discipline/mage/matter
	name = "Matter"
	desc = {"The Sphere of objects, structures, and substance.
● Matter Sense: read an object's condition
●● Shape Matter: repair or weaken an object
●●● Unmake the Lock: open a sealed door or container"}
	id = SPHERE_MATTER
	icon_state = "auspex"
	power_type = /datum/discipline_power/mage/matter
	sphere_id = SPHERE_MATTER

/datum/discipline_power/mage/matter
	sphere_id = SPHERE_MATTER

/datum/discipline_power/mage/matter/matter_sense
	name = "Matter Sense"
	desc = "Read the condition of a nearby object."
	level = 1
	vitae_cost = 1
	target_type = TARGET_OBJ
	range = 5
	cooldown_length = 6 SECONDS

/datum/discipline_power/mage/matter/matter_sense/activate(obj/target)
	. = ..()
	to_chat(owner, span_notice("[target] is [target.density ? "solid" : "insubstantial"], integrity [target.get_integrity()]/[target.max_integrity]."))

/datum/discipline_power/mage/matter/shape_matter
	name = "Shape Matter"
	desc = "Repair a damaged object, or worry its pattern if you mean harm."
	level = 2
	vitae_cost = 1
	target_type = TARGET_OBJ
	range = 1
	cooldown_length = 10 SECONDS

/datum/discipline_power/mage/matter/shape_matter/activate(obj/target)
	. = ..()
	if(target.uses_integrity && target.get_integrity() < target.max_integrity)
		target.update_integrity(min(target.max_integrity, target.get_integrity() + 40))
		to_chat(owner, span_nicegreen("You coax [target] back toward a whole pattern."))
	else
		target.take_damage(25)
		to_chat(owner, span_notice("You worry [target]'s pattern."))

/datum/discipline_power/mage/matter/unmake_lock
	name = "Unmake the Lock"
	desc = "Convince a lock that it was never fastened."
	level = 3
	vitae_cost = 2
	target_type = TARGET_OBJ
	range = 1
	cooldown_length = 12 SECONDS

/datum/discipline_power/mage/matter/unmake_lock/activate(obj/target)
	. = ..()
	if(istype(target, /obj/structure/vampdoor))
		var/obj/structure/vampdoor/door = target
		door.locked = FALSE
		door.proc_unlock("mage")
		to_chat(owner, span_nicegreen("[door] forgets that it was locked."))
		return
	if(istype(target, /obj/machinery/door))
		var/obj/machinery/door/door = target
		door.unlock()
		door.open()
		to_chat(owner, span_nicegreen("[door] opens as if it had never been sealed."))
		return
	if(istype(target, /obj/structure/closet))
		var/obj/structure/closet/closet = target
		closet.locked = FALSE
		closet.open(owner)
		to_chat(owner, span_nicegreen("[closet] yields."))
		return
	to_chat(owner, span_warning("[target] has no lock worth unmaking."))
