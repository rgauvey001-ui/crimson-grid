/mob/living/proc/make_mage()
	RETURN_TYPE(/datum/splat/mage)

	return add_splat(/datum/splat/mage)

/mob/living/carbon/human/splat/mage
	auto_splats = list(/datum/splat/mage)
