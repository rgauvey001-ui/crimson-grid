GLOBAL_LIST_INIT(dharma_list, init_subsplat_list(/datum/subsplat/dharma))
GLOBAL_LIST_INIT_TYPED(dharmas, /datum/subsplat/dharma, init_subtypes_w_path_keys(/datum/subsplat/dharma, list()))

/proc/get_dharma_datum(dharma_ref)
	RETURN_TYPE(/datum/subsplat/dharma)

	if(!dharma_ref)
		return
	if(istype(dharma_ref, /datum/subsplat/dharma))
		return dharma_ref
	if(ispath(dharma_ref, /datum/subsplat/dharma))
		return GLOB.dharmas[dharma_ref]
	if(istext(dharma_ref))
		var/dharma_path = GLOB.dharma_list[dharma_ref]
		if(dharma_path)
			return GLOB.dharmas[dharma_path]
	return null
