/// Extra daylight pressure for Yang-imbalanced Kuei-Jin. The shared sunlight status does the burning.
/datum/splat/kuei_jin/proc/handle_sunlight()
	if(!owner || !SScity_time.daytime_started)
		return
	if(!owner.visible_to_sky())
		return
	owner.trigger_po_frenzy(owner, "The sun")
