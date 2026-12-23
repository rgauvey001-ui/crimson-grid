/datum/subsplat/dharma
	abstract_type = /datum/subsplat/dharma

	/// Starting Yin Chi after the Second Breath
	var/starting_yin = KUEI_JIN_STARTING_CHI
	/// Starting Yang Chi after the Second Breath
	var/starting_yang = KUEI_JIN_STARTING_CHI
	/// Disciplines granted at 1 dot if the character assigned none
	var/list/dharma_disciplines = list()
	/// Preferred Chi aspect for this Dharma
	var/chi_affinity = CHI_ASPECT_MIXED
	/// Short P'o archetype used by Sense the Sin and similar powers
	var/po_archetype = "Demon"
	/// Icon state used in the Dharma preference picker
	var/icon = "auspex"

/datum/subsplat/dharma/on_gain(mob/living/carbon/human/gaining_mob, datum/splat/gaining_splat, joining_round)
	. = ..()

	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(gaining_mob)
	if(!kuei_jin)
		return

	kuei_jin.apply_dharma_affinity()

/datum/subsplat/dharma/show_lore(mob/user)
	. = ..()
	to_chat(user, span_notice("<br>CHI AFFINITY: [chi_affinity]"))
	to_chat(user, span_notice("VIRTUES: [virtue_text()]"))
	to_chat(user, span_notice("SINS: [sin_text()]"))
	if(length(dharma_disciplines))
		var/list/discipline_names = list()
		for(var/discipline_type in dharma_disciplines)
			var/datum/discipline/discipline = discipline_type
			discipline_names += initial(discipline.name)
		to_chat(user, span_notice("STARTING ARTS: [discipline_names.Join(", ")]"))
