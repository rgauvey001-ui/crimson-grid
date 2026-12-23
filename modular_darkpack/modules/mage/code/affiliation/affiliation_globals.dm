GLOBAL_LIST_INIT(mage_affiliation_list, init_subsplat_list(/datum/subsplat/mage_affiliation))
GLOBAL_LIST_INIT_TYPED(mage_affiliations, /datum/subsplat/mage_affiliation, init_subtypes_w_path_keys(/datum/subsplat/mage_affiliation, list()))

/proc/get_mage_affiliation_datum(affiliation_ref)
	RETURN_TYPE(/datum/subsplat/mage_affiliation)

	if(!affiliation_ref)
		return
	if(istype(affiliation_ref, /datum/subsplat/mage_affiliation))
		return affiliation_ref
	if(ispath(affiliation_ref, /datum/subsplat/mage_affiliation))
		return GLOB.mage_affiliations[affiliation_ref]
	if(istext(affiliation_ref))
		var/affiliation_path = GLOB.mage_affiliation_list[affiliation_ref]
		if(affiliation_path)
			return GLOB.mage_affiliations[affiliation_path]
	return null
