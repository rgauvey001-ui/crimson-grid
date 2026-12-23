/datum/night_campaign_journal
	var/mob/living/carbon/human/viewer

/datum/night_campaign_journal/New(mob/living/carbon/human/user)
	viewer = user

/datum/night_campaign_journal/proc/show()
	if(!istype(viewer) || !viewer.client)
		return
	SSnightcampaign.refresh_for(viewer)
	var/list/html = list()
	html += "<html><head><title>Fog Ledger</title></head><body bgcolor='#10080c' text='#e6d3c0'>"
	html += "<h2>Fog Ledger</h2>"
	html += "<p>San Francisco, 2009. The rain does not wash anything clean.</p>"
	html += "<p>Chapter: <b>[SSnightcampaign.chapter_title(viewer)]</b></p>"
	var/ending = story_flag_get(viewer, NIGHT_FLAG_ENDING)
	if(ending)
		html += "<p><b>Ending:</b> [SSnightcampaign.ending_title(ending)]</p>"
		html += "<p>[SSnightcampaign.ending_text(ending, viewer)]</p>"
	html += "<h3>Current work</h3>"
	var/datum/night_quest/current = SSnightcampaign.current_quest(viewer)
	if(current)
		html += "<p><b>[current.title]</b><br>[current.journal]<br><i>[current.progress_text]</i></p>"
		if(current.objective_type == NIGHT_OBJ_CHOICE && current.status == NIGHT_QUEST_ACTIVE)
			html += "<p><a href='byond://?src=[REF(src)];choice=1'>Make the choice</a></p>"
	else
		html += "<p>The night has not opened its book yet.</p>"
	html += "<h3>Journal</h3>"
	for(var/datum/night_quest/quest as anything in SSnightcampaign.quests_for(viewer))
		if(quest.status == NIGHT_QUEST_LOCKED)
			continue
		html += "<p><b>[quest.title]</b> ([quest.status])<br>[quest.journal]</p>"
	html += "<h3>Choices</h3>"
	html += "<p>Page: [story_flag_get(viewer, NIGHT_FLAG_PAGE_GIVEN, "undecided")]<br>"
	html += "Allegiance: [story_flag_get(viewer, NIGHT_FLAG_ALLEGIANCE, "undecided")]<br>"
	html += "Silas Venn: [story_flag_get(viewer, NIGHT_FLAG_SILAS, "unresolved")]</p>"
	html += "<p><a href='byond://?src=[REF(src)];refresh=1'>Refresh</a> | <a href='byond://?src=[REF(src)];track=1'>Track</a></p>"
	html += "</body></html>"
	viewer << browse(html.Join(), "window=fog_ledger;size=560x680")

/datum/night_campaign_journal/Topic(href, href_list)
	. = ..()
	if(!istype(viewer) || usr != viewer)
		return
	if(!single_player_mode())
		return
	if(href_list["choice"])
		SSnightcampaign.offer_choice(viewer)
	else if(href_list["track"])
		SSnightcampaign.announce_tracking(viewer)
	show()
