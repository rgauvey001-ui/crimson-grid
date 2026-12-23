/proc/get_mage_splat(mob/character)
	RETURN_TYPE(/datum/splat/mage)

	if(!character)
		return
	return character.get_splat(/datum/splat/mage)

/proc/ismage(mob/character)
	return !!get_mage_splat(character)

/proc/get_mage_affiliation(mob/character)
	RETURN_TYPE(/datum/subsplat/mage_affiliation)

	return get_mage_splat(character)?.affiliation

/mob/living/proc/get_mage_affiliation()
	RETURN_TYPE(/datum/subsplat/mage_affiliation)

	return get_mage_splat(src)?.affiliation

/// Returns TRUE if the target is protected from Mind Sphere influence.
/proc/mage_mind_protected(mob/living/target)
	if(!target)
		return TRUE
	if(HAS_TRAIT(target, TRAIT_IRON_WILL) || HAS_TRAIT(target, TRAIT_MERIT_UNTAMABLE))
		return TRUE
	if(HAS_TRAIT(target, TRAIT_MINDSHIELD) || HAS_TRAIT(target, TRAIT_UNCONVERTABLE))
		return TRUE
	if(HAS_MIND_TRAIT(target, TRAIT_UNCONVERTABLE) || HAS_MIND_TRAIT(target, TRAIT_MINDSHIELD))
		return TRUE
	return FALSE
