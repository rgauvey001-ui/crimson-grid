/datum/subsplat/mage_affiliation
	abstract_type = /datum/subsplat/mage_affiliation

	/// Sphere type this affiliation favors
	var/affinity_sphere
	/// Short paradigm / focus flavor
	var/paradigm = "Will and belief"
	/// Avatar essence shown on examine and status
	var/avatar_essence = "Questing"
	/// Resonance flavor
	var/resonance = "Dynamic"
	/// Starting focus item
	var/focus_type = /obj/item/mage_focus

/datum/subsplat/mage_affiliation/on_gain(mob/living/carbon/human/gaining_mob, datum/splat/gaining_splat, joining_round)
	. = ..()

	var/datum/splat/mage/mage = get_mage_splat(gaining_mob)
	if(!mage)
		return
	mage.apply_affiliation()

/datum/subsplat/mage_affiliation/show_lore(mob/user)
	. = ..()
	to_chat(user, span_notice("<br>PARADIGM: [paradigm]"))
	to_chat(user, span_notice("AVATAR: [avatar_essence] | RESONANCE: [resonance]"))
	if(affinity_sphere)
		var/datum/discipline/sphere = affinity_sphere
		to_chat(user, span_notice("AFFINITY SPHERE: [initial(sphere.name)]"))
