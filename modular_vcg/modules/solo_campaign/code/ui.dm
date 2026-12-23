/datum/solo_campaign_ui
	var/mob/living/carbon/human/viewer

/datum/solo_campaign_ui/New(mob/living/carbon/human/user)
	viewer = user

/datum/solo_campaign_ui/proc/show()
	if(!istype(viewer) || !viewer.client)
		return
	var/datum/solo_campaign_record/record = SSsolo_campaign.load_record(viewer)
	if(!record)
		return
	SSsolo_campaign.snapshot_live_state(record)
	var/list/html = list()
	html += "<html><head><title>Campaign Ledger</title></head><body bgcolor='#12080c' text='#e8d7c3'>"
	html += "<h2>Solo Campaign Ledger</h2>"
	html += "<p><b>[record.character_name]</b> — Level [record.level] &nbsp; XP [record.xp] (unspent [record.unspent_xp])</p>"
	html += "<p>Cash $[record.cash] &nbsp;|&nbsp; Nights [record.nights_survived] &nbsp;|&nbsp; Masquerade heat [record.masquerade_heat]/100</p>"
	html += "<p><a href='byond://?src=[REF(src)];refresh=1'>Refresh</a> | <a href='byond://?src=[REF(src)];save=1'>Save now</a> | <a href='byond://?src=[REF(src)];wipe=1'>Wipe campaign</a></p>"

	html += "<h3>Reputation</h3><ul>"
	for(var/faction in record.reputation)
		html += "<li>[faction]: [record.reputation[faction]]</li>"
	html += "</ul>"

	html += "<h3>Completed contracts</h3>"
	if(!length(record.completed_contracts))
		html += "<p>None yet. Night Contracts still pay, and they now persist.</p>"
	else
		html += "<ul>"
		for(var/title in record.completed_contracts)
			html += "<li>[title]</li>"
		html += "</ul>"

	html += "<h3>Perks</h3>"
	var/list/all_perks = list(
		SOLO_CAMPAIGN_PERK_STREETWISE,
		SOLO_CAMPAIGN_PERK_HAVEN_LORD,
		SOLO_CAMPAIGN_PERK_DOMITOR,
		SOLO_CAMPAIGN_PERK_HERDMASTER,
		SOLO_CAMPAIGN_PERK_NIGHT_SCHOLAR,
		SOLO_CAMPAIGN_PERK_IRON_COFFIN,
	)
	for(var/perk_id in all_perks)
		var/owned = (perk_id in record.perks)
		html += "<p><b>[solo_campaign_perk_name(perk_id)]</b> — [solo_campaign_perk_desc(perk_id)] "
		if(owned)
			html += "<i>learned</i>"
		else
			html += "<a href='byond://?src=[REF(src)];perk=[perk_id]'>Learn ([solo_campaign_perk_cost(perk_id)] XP)</a>"
		html += "</p>"

	html += "<h3>Havens</h3>"
	html += "<p><a href='byond://?src=[REF(src)];havens=1'>List haven directions</a></p>"
	for(var/datum/solo_campaign_haven/haven as anything in SSsolo_campaign.havens)
		if(haven.owner_ckey != viewer.ckey)
			continue
		html += "<p><b>[haven.site_name]</b> ([haven.tier_name()]) — security [haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_SECURITY)], storage [haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_STORAGE)], blood [haven.blood_units], coffin [haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_COFFIN)], workshop [haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_WORKSHOP)]<br>"
		html += "[single_player_direction_hint(viewer, haven.center)] "
		html += "<a href='byond://?src=[REF(src)];rest=[haven.id]'>Rest</a></p>"

	html += "<h3>Ghoul retainers</h3>"
	html += "<p>Offer blood to a mortal NPC, or use Give Vitae. Ghouls need vitae or loyalty breaks.</p>"
	html += "<p><a href='byond://?src=[REF(src)];recruit_ghoul=1'>Recruit nearby mortal as ghoul</a></p>"
	for(var/datum/solo_campaign_ghoul/ghoul as anything in SSsolo_campaign.live_ghouls)
		if(ghoul.owner_ckey != viewer.ckey)
			continue
		html += "<p><b>[ghoul.name]</b> — loyalty [ghoul.loyalty], vitae [ghoul.vitae], order [ghoul.order], [ghoul.alive ? "alive" : "lost"]<br>[ghoul.personality]</p>"

	html += "<h3>Herd</h3>"
	html += "<p>Keep vessels recovering between feedings. Overfeeding risks death and Masquerade heat. Kuei-Jin draw Chi from the same herd.</p>"
	html += "<p><a href='byond://?src=[REF(src)];recruit_herd=1'>Recruit nearby mortal into herd</a></p>"
	for(var/datum/solo_campaign_vessel/vessel as anything in SSsolo_campaign.live_herd)
		if(vessel.owner_ckey != viewer.ckey)
			continue
		html += "<p><b>[vessel.name]</b> — blood [vessel.blood]/[SOLO_CAMPAIGN_HERD_BLOOD_MAX], trust [vessel.trust] "
		if(vessel.body)
			html += "<a href='byond://?src=[REF(src)];feed=[vessel.id]'>Feed</a>"
		html += "<br>[vessel.personality]</p>"

	html += "<h3>Campaign flags</h3><ul>"
	for(var/flag in record.flags)
		html += "<li>[flag]: [record.flags[flag]]</li>"
	html += "</ul>"
	html += "</body></html>"
	viewer << browse(html.Join(), "window=solo_campaign;size=620x720")

/datum/solo_campaign_ui/Topic(href, href_list)
	. = ..()
	if(!istype(viewer) || usr != viewer)
		return
	if(!solo_campaign_enabled())
		return
	if(href_list["save"])
		SSsolo_campaign.persist_player(viewer)
		to_chat(viewer, span_notice("Campaign saved."))
	else if(href_list["wipe"])
		viewer.solo_campaign_wipe_verb()
	else if(href_list["perk"])
		SSsolo_campaign.try_buy_perk(viewer, href_list["perk"])
	else if(href_list["havens"])
		SSsolo_campaign.show_haven_list(viewer)
	else if(href_list["rest"])
		var/datum/solo_campaign_haven/haven = SSsolo_campaign.find_haven(href_list["rest"])
		SSsolo_campaign.rest_in_haven(viewer, haven, FALSE)
	else if(href_list["recruit_ghoul"])
		SSsolo_campaign.recruit_nearby(viewer, TRUE)
	else if(href_list["recruit_herd"])
		SSsolo_campaign.recruit_nearby(viewer, FALSE)
	else if(href_list["feed"])
		for(var/datum/solo_campaign_vessel/vessel as anything in SSsolo_campaign.live_herd)
			if(vessel.id == href_list["feed"] && vessel.body)
				SSsolo_campaign.feed_from_vessel(viewer, vessel.body, 1)
				break
	show()

/datum/controller/subsystem/solo_campaign/proc/open_ledger(mob/living/carbon/human/user)
	if(!solo_campaign_enabled() || !istype(user))
		return
	var/datum/solo_campaign_ui/ui = ui_by_user[user]
	if(!ui)
		ui = new(user)
		ui_by_user[user] = ui
	ui.show()

/datum/controller/subsystem/solo_campaign/proc/recruit_nearby(mob/living/carbon/human/user, as_ghoul)
	var/mob/living/carbon/human/npc/best
	for(var/mob/living/carbon/human/npc/candidate in oview(1, user))
		if(candidate.stat == DEAD)
			continue
		best = candidate
		break
	if(!best)
		to_chat(user, span_warning("Stand next to a mortal NPC first."))
		return
	if(as_ghoul)
		try_recruit_ghoul(user, best, FALSE)
	else
		try_recruit_vessel(user, best)
