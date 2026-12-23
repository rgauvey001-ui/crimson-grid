/datum/city_night_ui
	var/mob/living/carbon/human/viewer

/datum/city_night_ui/New(mob/living/carbon/human/user)
	viewer = user

/datum/city_night_ui/proc/show()
	if(!istype(viewer) || !viewer.client || !SScitynight)
		return
	var/list/html = list()
	html += "<html><head><title>City Status</title></head><body bgcolor='#0c1014' text='#e6dcc8'>"
	html += "<h2>City Status</h2>"
	html += "<p>Phase: <b>[city_night_phase()]</b> &nbsp;|&nbsp; Heat: <b>[SScitynight.get_heat(viewer)]</b> ([city_night_heat_label(SScitynight.get_heat(viewer))])"
	html += " &nbsp;|&nbsp; Allegiance: <b>[city_night_faction_name(SScitynight.get_allegiance(viewer))]</b></p>"
	html += "<p><a href='byond://?src=[REF(src)];refresh=1'>Refresh</a> | "
	html += "<a href='byond://?src=[REF(src)];swear=1'>Swear allegiance</a> | "
	html += "<a href='byond://?src=[REF(src)];claim=1'>Claim this turf</a> | "
	html += "<a href='byond://?src=[REF(src)];tribute=1'>Collect tribute</a> | "
	html += "<a href='byond://?src=[REF(src)];intimidate=1'>Intimidate block</a> | "
	html += "<a href='byond://?src=[REF(src)];bribe=1'>Bribe down heat</a></p>"

	html += "<h3>Faction reputation</h3><ul>"
	for(var/faction_id in GLOB.city_night_faction_ids)
		var/score = SScitynight.get_faction_reputation(viewer, faction_id)
		html += "<li><b>[city_night_faction_name(faction_id)]</b>: [score] ([city_night_rep_label(score)])</li>"
	html += "</ul>"

	html += "<h3>Districts</h3>"
	for(var/datum/city_night_district/district as anything in SScitynight.districts)
		html += "<p><b>[district.name]</b> - [city_night_faction_name(district.controlling_faction)]"
		if(district.contested)
			html += " <i>contested</i>"
		if(district.player_claimed)
			html += " <i>your claim</i>"
		html += "<br>[district.desc]<br>Patrols standing: [length(district.living_patrols())]"
		if(district.anchor)
			html += " | [single_player_direction_hint(viewer, district.anchor)]"
		html += "<br>Influence: "
		var/list/bits = list()
		for(var/faction_id in district.influence)
			if(district.influence[faction_id] >= 12)
				bits += "[city_night_faction_name(faction_id)] [district.influence[faction_id]]"
		html += bits.Join(", ")
		html += "</p>"

	html += "<h3>Active city events</h3>"
	if(!length(SScitynight.active_events))
		html += "<p>The fog is quiet. That never lasts.</p>"
	for(var/datum/city_night_event/city_event as anything in SScitynight.active_events)
		html += "<p><b>[city_event.name]</b>: [city_event.desc]</p>"

	if(SSsingleplayer)
		html += "<h3>Strongholds</h3>"
		for(var/datum/single_player_stronghold/hold as anything in SSsingleplayer.strongholds)
			html += "<p>[hold.name] ([hold.faction_label]): [hold.is_cleared() ? "cleared" : "held"]"
			if(hold.center)
				html += " - [single_player_direction_hint(viewer, hold.center)]"
			html += "</p>"

	html += "<h3>Named faces</h3><ul>"
	html += "<li>Moth Varga, Dr. Elias Rook, Sable Quinn, Eddie Cho, Nico Ruiz, Imani Okoye, Cal Mercer, Ruth Calder, Officer Dana Holt</li>"
	html += "<li>They keep schedules, remember help and harm, and talk about what the street saw.</li>"
	html += "</ul>"
	html += "<p>Give a mortal your vitae to start a blood bond. Three drinks, three stages.</p>"
	html += "</body></html>"
	viewer << browse(html.Join(), "window=city_status;size=640x720")

/datum/city_night_ui/Topic(href, href_list)
	. = ..()
	if(!istype(viewer) || usr != viewer || !city_night_mode())
		return
	if(href_list["swear"])
		SScitynight.swear_allegiance(viewer)
	else if(href_list["claim"])
		SScitynight.claim_turf(viewer)
	else if(href_list["tribute"])
		SScitynight.collect_tribute(viewer)
	else if(href_list["intimidate"])
		SScitynight.intimidate_district(viewer)
	else if(href_list["bribe"])
		SScitynight.bribe_heat(viewer)
	show()
