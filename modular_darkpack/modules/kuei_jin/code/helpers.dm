/proc/get_kuei_jin_splat(mob/character)
	RETURN_TYPE(/datum/splat/kuei_jin)

	if(!character)
		return
	return character.get_splat(/datum/splat/kuei_jin)

/// Legacy helper used by older Kindred of the East checks.
/proc/iscathayan(mob/character)
	return !!get_kuei_jin_splat(character)

/proc/get_dharma(mob/character)
	RETURN_TYPE(/datum/subsplat/dharma)

	return get_kuei_jin_splat(character)?.dharma

/mob/living/proc/get_dharma()
	RETURN_TYPE(/datum/subsplat/dharma)

	return get_kuei_jin_splat(src)?.dharma
