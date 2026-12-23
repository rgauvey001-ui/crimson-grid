SUBSYSTEM_DEF(nightcampaign)
	name = "Night Campaign"
	wait = 4 SECONDS
	runlevels = RUNLEVEL_GAME
	ss_flags = SS_BACKGROUND

	var/initialized_story = FALSE
	var/list/quest_templates = list()
	var/list/journals = list()
	var/obj/item/night_campaign_page/first_page
	var/obj/item/night_campaign_seal/court_seal
	var/mob/living/carbon/human/npc/night_campaign/xue_lan/magistrate
	var/mob/living/carbon/human/npc/night_campaign/silas_venn/accountant
	var/list/wu_mates = list()
	var/turf/story_hub

/datum/controller/subsystem/nightcampaign/Initialize()
	quest_templates = night_campaign_build_quests()
	RegisterSignal(SSticker, COMSIG_TICKER_ROUND_STARTING, PROC_REF(on_round_start))
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_LOGGED_IN, PROC_REF(on_mob_login))
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH, PROC_REF(on_mob_death))
	return SS_INIT_SUCCESS

/datum/controller/subsystem/nightcampaign/fire(resumed)
	if(!single_player_mode() || !initialized_story)
		return
	for(var/mob/living/player as anything in GLOB.player_list)
		if(ishuman(player) && player.client)
			refresh_for(player)

/datum/controller/subsystem/nightcampaign/proc/on_round_start()
	SIGNAL_HANDLER
	if(!single_player_mode() || initialized_story)
		return
	INVOKE_ASYNC(src, PROC_REF(setup_story))

/datum/controller/subsystem/nightcampaign/proc/on_mob_login(datum/source, mob/new_login)
	SIGNAL_HANDLER
	if(!single_player_mode() || !ishuman(new_login))
		return
	grant_verbs(new_login)
	if(initialized_story)
		INVOKE_ASYNC(src, PROC_REF(greet_player), new_login)

/datum/controller/subsystem/nightcampaign/proc/on_mob_death(datum/source, mob/living/died, gibbed)
	SIGNAL_HANDLER
	if(!single_player_mode() || !died)
		return
	if(died == accountant)
		for(var/mob/living/player as anything in GLOB.player_list)
			if(ishuman(player))
				story_flag_set(player, "silas_dead", TRUE)
				refresh_for(player)

/datum/controller/subsystem/nightcampaign/proc/setup_story()
	initialized_story = TRUE
	var/waited = 0
	while(SSsingleplayer && !SSsingleplayer.initialized_night && waited < 20)
		sleep(1 SECONDS)
		waited++
	story_hub = SSsingleplayer?.hub_turf
	if(!story_hub)
		story_hub = single_player_find_turf(list(/area/vtm/outside), null, 0)
	spawn_story_cast()
	for(var/mob/living/player as anything in GLOB.player_list)
		if(ishuman(player))
			greet_player(player)

/datum/controller/subsystem/nightcampaign/proc/spawn_story_cast()
	var/turf/dock = single_player_find_turf(list(/area/vtm/outside/fishermanswharf, /area/vtm/outside), story_hub, 10) || story_hub
	var/turf/chinatown = single_player_find_turf(list(/area/vtm/outside/chinatown, /area/vtm/outside), story_hub, 8) || story_hub
	var/turf/finance = single_player_find_turf(list(/area/vtm/outside/financialdistrict, /area/vtm/outside), story_hub, 12) || story_hub
	if(dock)
		first_page = new(dock)
		new /obj/effect/landmark/night_campaign_drop(dock)
		var/obj/item/paper/note = new(dock)
		note.name = "courier's last note"
		note.add_raw_text("<b>Little Fish</b><br>If the fog takes me, the first page is under the wet crate. Do not give it to the man who counts smiles.")
	if(chinatown)
		magistrate = new(chinatown)
		court_seal = new(single_player_nearby_turf(chinatown, 2) || chinatown)
	if(finance)
		accountant = new(finance)
		var/mob/living/carbon/human/npc/single_player_hostile/pentex/guard_a = new(single_player_nearby_turf(finance, 2) || finance)
		guard_a.name = "Venn's closer"
		var/mob/living/carbon/human/npc/single_player_hostile/pentex/guard_b = new(single_player_nearby_turf(finance, 2) || finance)
		guard_b.name = "Venn's closer"

/datum/controller/subsystem/nightcampaign/proc/greet_player(mob/living/carbon/human/user)
	if(!istype(user) || !user.client)
		return
	grant_verbs(user)
	if(solo_campaign_enabled())
		solo_campaign_get(user)
	if(!story_flag_has(user, NIGHT_FLAG_STARTED))
		story_flag_set(user, NIGHT_FLAG_STARTED, TRUE)
		story_flag_set(user, NIGHT_FLAG_CHAPTER, 0)
		story_flag_set(user, NIGHT_FLAG_QUEST, "prologue_moth")
		if(get_kuei_jin_splat(user))
			story_flag_set(user, NIGHT_FLAG_SPLAT, "kuei_jin")
		else if(get_kindred_splat(user))
			story_flag_set(user, NIGHT_FLAG_SPLAT, "kindred")
		else if(get_mage_splat(user))
			story_flag_set(user, NIGHT_FLAG_SPLAT, "mage")
		else
			story_flag_set(user, NIGHT_FLAG_SPLAT, "other")
		to_chat(user, span_boldnotice("Fog Ledger: a courier is missing, and the city is already pricing the silence."))
		to_chat(user, span_notice("Use Fog Ledger or Track Fog Ledger. Start with Marisol \"Moth\" Varga."))
		if(get_kuei_jin_splat(user))
			to_chat(user, span_notice("The Hungry Dead have their own wound in this: a cracked jade seal is walking Chinatown without its magistrate."))
			spawn_wu_mates(user)
		else if(get_kindred_splat(user))
			to_chat(user, span_notice("Kindred rumor says the Prince's silence is for sale. Imani Okoye may know who bought it."))
	refresh_for(user)

/datum/controller/subsystem/nightcampaign/proc/spawn_wu_mates(mob/living/carbon/human/user)
	if(length(wu_mates))
		return
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(user)
	var/wu = kuei_jin?.wu_name || "unmarked wu"
	var/turf/spot = single_player_nearby_turf(story_hub, 4) || story_hub
	if(!spot)
		return
	wu_mates += new /mob/living/carbon/human/npc/night_campaign/wu_mate(spot, "Mei of [wu]")
	wu_mates += new /mob/living/carbon/human/npc/night_campaign/wu_mate(single_player_nearby_turf(spot, 2) || spot, "Kenji of [wu]")

/datum/controller/subsystem/nightcampaign/proc/grant_verbs(mob/living/carbon/human/user)
	if(!istype(user))
		return
	add_verb(user, /mob/living/carbon/human/proc/fog_ledger)
	add_verb(user, /mob/living/carbon/human/proc/track_fog_ledger)

/datum/controller/subsystem/nightcampaign/proc/quests_for(mob/living/carbon/human/user)
	var/list/personal = list()
	for(var/datum/night_quest/template as anything in quest_templates)
		if(!template.applies_to(user))
			continue
		personal += template
	return personal

/datum/controller/subsystem/nightcampaign/proc/current_quest(mob/living/carbon/human/user)
	var/quest_id = story_flag_get(user, NIGHT_FLAG_QUEST, "prologue_moth")
	return find_quest(user, quest_id)

/datum/controller/subsystem/nightcampaign/proc/find_quest(mob/living/carbon/human/user, quest_id)
	for(var/datum/night_quest/quest as anything in quest_templates)
		if(quest.id == quest_id && quest.applies_to(user))
			return quest
		if(quest.id == quest_id && quest.splat_only)
			continue
	for(var/datum/night_quest/quest as anything in quest_templates)
		if(quest.id == quest_id)
			return quest
	return null

/datum/controller/subsystem/nightcampaign/proc/refresh_for(mob/living/carbon/human/user)
	if(!istype(user) || !single_player_mode())
		return
	if(story_flag_get(user, NIGHT_FLAG_ENDING))
		return
	var/datum/night_quest/quest = current_quest(user)
	if(!quest)
		advance_missing_splat_quest(user)
		quest = current_quest(user)
	if(!quest)
		return
	quest.status = NIGHT_QUEST_ACTIVE
	story_flag_set(user, NIGHT_FLAG_CHAPTER, quest.chapter)
	update_progress(user, quest)
	if(quest.status == NIGHT_QUEST_READY && quest.objective_type != NIGHT_OBJ_CHOICE)
		complete_quest(user, quest)

/datum/controller/subsystem/nightcampaign/proc/advance_missing_splat_quest(mob/living/carbon/human/user)
	var/quest_id = story_flag_get(user, NIGHT_FLAG_QUEST)
	if(quest_id == "ch3_kindred" && !get_kindred_splat(user))
		story_flag_set(user, NIGHT_FLAG_QUEST, get_kuei_jin_splat(user) ? "ch3_kuei" : "ch3_mortal")
	else if(quest_id == "ch3_kuei" && !get_kuei_jin_splat(user))
		story_flag_set(user, NIGHT_FLAG_QUEST, "ch3_mortal")

/datum/controller/subsystem/nightcampaign/proc/update_progress(mob/living/carbon/human/user, datum/night_quest/quest)
	switch(quest.objective_type)
		if(NIGHT_OBJ_TALK)
			if(story_flag_has(user, "talk_[quest.objective_key]"))
				quest.status = NIGHT_QUEST_READY
				quest.progress_text = "Conversation done. The next page is waiting."
			else
				quest.progress_text = talk_hint(user, quest.objective_key)
		if(NIGHT_OBJ_ITEM)
			if(quest.objective_key == "first_page" && first_page && (first_page in user.get_all_contents()))
				quest.status = NIGHT_QUEST_READY
				quest.progress_text = "You have the first page. Keep it dry."
			else if(first_page)
				quest.progress_text = "Find the ledger page: [single_player_direction_hint(user, first_page)]"
			else
				quest.progress_text = "The page is somewhere in the wet dark."
		if(NIGHT_OBJ_STRONGHOLD)
			var/datum/single_player_stronghold/hold = find_hold(quest.objective_key)
			if(hold?.is_cleared())
				quest.status = NIGHT_QUEST_READY
				quest.progress_text = "[hold.name] is broken."
			else if(hold)
				quest.progress_text = "Raid [hold.name]: [single_player_direction_hint(user, hold.center)]"
			else
				quest.progress_text = "The stronghold has not been marked yet."
		if(NIGHT_OBJ_KILL)
			if(quest.objective_key == "silas")
				if(story_flag_has(user, "silas_dead") || (accountant && (QDELETED(accountant) || accountant.stat == DEAD)))
					quest.status = NIGHT_QUEST_READY
					quest.progress_text = "Silas Venn is down. Take the book and decide what his death is worth."
					story_flag_set(user, "silas_dead", TRUE)
				else if(accountant)
					quest.progress_text = "Find Silas Venn: [single_player_direction_hint(user, accountant)]"
		if(NIGHT_OBJ_CHOICE)
			quest.progress_text = "Open the Fog Ledger and make the choice."
			if(quest.objective_key == "ending" && story_flag_has(user, NIGHT_FLAG_ENDING))
				quest.status = NIGHT_QUEST_READY
			else if(quest.objective_key == "page_given" && story_flag_has(user, NIGHT_FLAG_PAGE_GIVEN))
				quest.status = NIGHT_QUEST_READY
			else if(quest.objective_key == "allegiance" && story_flag_has(user, NIGHT_FLAG_ALLEGIANCE))
				quest.status = NIGHT_QUEST_READY
			else if(quest.objective_key == "silas_fate" && story_flag_has(user, NIGHT_FLAG_SILAS))
				quest.status = NIGHT_QUEST_READY

/datum/controller/subsystem/nightcampaign/proc/talk_hint(mob/living/carbon/human/user, talk_key)
	switch(talk_key)
		if("fixer")
			return "Talk to Marisol \"Moth\" Varga near the night hub."
		if("dock")
			return "Find Ruth Calder, the dock lookout."
		if("informant")
			return "Find Eddie \"Payphone\" Cho."
		if("kindred")
			return "Find Imani \"Red\" Okoye."
		if("hunter")
			return "Find Cal Mercer."
		if("xue")
			if(magistrate)
				return "Find Magistrate Xue Lan: [single_player_direction_hint(user, magistrate)]"
			return "Find Magistrate Xue Lan in Chinatown."
	return "Find the named contact."

/datum/controller/subsystem/nightcampaign/proc/find_hold(hold_id)
	if(!SSsingleplayer)
		return null
	for(var/datum/single_player_stronghold/hold as anything in SSsingleplayer.strongholds)
		if(hold.id == hold_id)
			return hold
	return null

/datum/controller/subsystem/nightcampaign/proc/on_talked_to(mob/living/carbon/human/user, talk_key, atom/speaker)
	if(!single_player_mode() || !istype(user) || !talk_key)
		return
	story_flag_set(user, "talk_[talk_key]", TRUE)
	story_speak(user, talk_key)
	refresh_for(user)

/datum/controller/subsystem/nightcampaign/proc/on_contact_talk(mob/living/carbon/human/user, persona_id)
	on_talked_to(user, persona_id)

/datum/controller/subsystem/nightcampaign/proc/on_stronghold_cleared(datum/single_player_stronghold/hold)
	if(!single_player_mode() || !hold)
		return
	for(var/mob/living/player as anything in GLOB.player_list)
		if(!ishuman(player))
			continue
		story_flag_set(player, "cleared_[hold.id]", TRUE)
		to_chat(player, span_notice("Fog Ledger: [hold.name] has gone quiet. The journal notices."))
		var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(player)
		kuei_jin?.record_dharma_virtue("A nest of the wicked went dark.", 3)
		refresh_for(player)

/datum/controller/subsystem/nightcampaign/proc/on_story_death(mob/living/dead)
	if(dead == accountant)
		for(var/mob/living/player as anything in GLOB.player_list)
			if(ishuman(player))
				story_flag_set(player, "silas_dead", TRUE)

/datum/controller/subsystem/nightcampaign/proc/story_speak(mob/living/carbon/human/user, talk_key)
	switch(talk_key)
		if("fixer")
			to_chat(user, span_notice("Moth: \"Little Fish was carrying the Fog Ledger. Names, debts, and a seal that does not belong to Kindred. Find the page before somebody cleaner than me does.\""))
		if("dock")
			to_chat(user, span_notice("Ruth: \"Body came in with the tide and left without it. Wet crate by the drop still smells like paper and fear.\""))
		if("informant")
			to_chat(user, span_notice("Eddie: \"Fish ran five houses and a man who never sweats. Brick, Hale, Kane, Lau, Crowe. Then a pale accountant who paid all of them.\""))
		if("kindred")
			to_chat(user, span_notice("Imani: \"The Prince smiled and did nothing. That is how Camarilla funerals start. If you have the page, decide whether the streets get to read it.\""))
		if("hunter")
			to_chat(user, span_notice("Cal: \"Hale thinks every pale thing is the same animal. He is wrong, and he is still dangerous. If you want a dawn, do not hand the ledger to monsters.\""))
		if("xue")
			to_chat(user, span_notice("Xue Lan: \"The seal is a wound. Return it, and the courts remember your wu. Sell it, and San Francisco learns a quieter kind of fire.\""))
			if(court_seal && !(court_seal in user.get_all_contents()))
				single_player_give_item(user, court_seal)
				court_seal = null
				to_chat(user, span_notice("She presses the cracked jade seal into your palm."))
		if("silas")
			to_chat(user, span_notice("Silas: \"I sold the same truth five times. That is not betrayal. That is liquidity.\""))
		if("wu")
			to_chat(user, span_notice("Your wu-mate watches the rain. \"Court, Dharma, and the ledger. Pick which one you can live with.\""))

/datum/controller/subsystem/nightcampaign/proc/complete_quest(mob/living/carbon/human/user, datum/night_quest/quest)
	if(!quest || quest.status == NIGHT_QUEST_DONE)
		return
	quest.status = NIGHT_QUEST_DONE
	to_chat(user, span_greenannounce("Fog Ledger: [quest.title]"))
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(user)
	if(kuei_jin)
		kuei_jin.record_dharma_virtue("A chapter of the night was faced.", quest.reward_standing)
	var/next_id = quest.next_id
	if(next_id == "ch3_contact")
		if(get_kuei_jin_splat(user))
			next_id = "ch3_kuei"
		else if(get_kindred_splat(user))
			next_id = "ch3_kindred"
		else
			next_id = "ch3_mortal"
	if(next_id)
		story_flag_set(user, NIGHT_FLAG_QUEST, next_id)
		var/datum/night_quest/next = find_quest(user, next_id)
		if(next)
			story_flag_set(user, NIGHT_FLAG_CHAPTER, next.chapter)
			to_chat(user, span_notice("Next: [next.title]. [next.journal]"))
	refresh_for(user)

/datum/controller/subsystem/nightcampaign/proc/offer_choice(mob/living/carbon/human/user)
	var/datum/night_quest/quest = current_quest(user)
	if(!quest || quest.objective_type != NIGHT_OBJ_CHOICE)
		to_chat(user, span_warning("There is no choice waiting on this page."))
		return
	switch(quest.objective_key)
		if("page_given")
			choose_page(user)
		if("allegiance")
			choose_allegiance(user)
		if("silas_fate")
			choose_silas(user)
		if("ending")
			choose_ending(user)
	refresh_for(user)
	quest = current_quest(user)
	if(quest?.status == NIGHT_QUEST_READY)
		complete_quest(user, quest)

/datum/controller/subsystem/nightcampaign/proc/choose_page(mob/living/carbon/human/user)
	var/pick = tgui_input_list(user, "Who receives the first page of the Fog Ledger?", "Who Owns a Secret", list("Give it to Moth", "Give it to Imani", "Give it to Cal Mercer", "Keep it"))
	if(!pick)
		return
	story_flag_set(user, NIGHT_FLAG_PAGE_GIVEN, pick)
	switch(pick)
		if("Give it to Moth")
			to_chat(user, span_notice("Moth takes the page like a debt. The street will know you paid."))
			SSsingleplayer?.adjust_reputation(user, 2)
		if("Give it to Imani")
			to_chat(user, span_notice("Imani folds the page into her red lining. The Anarchs will remember."))
		if("Give it to Cal Mercer")
			to_chat(user, span_notice("Cal reads two lines and looks at you like a locked door. \"Don't make me regret this.\""))
		else
			to_chat(user, span_notice("You keep the page. Secrets are heavier when they are wet."))
			var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(user)
			kuei_jin?.record_dharma_virtue("A secret was kept until it could be judged.", 3)

/datum/controller/subsystem/nightcampaign/proc/choose_allegiance(mob/living/carbon/human/user)
	var/list/options = list("Moth's street", "Imani's Anarchs", "Cal's watch", "No one")
	if(get_kuei_jin_splat(user))
		options.Insert(4, "Xue Lan's court")
	var/pick = tgui_input_list(user, "Whose night will you stand under?", "A Coat to Stand Under", options)
	if(!pick)
		return
	story_flag_set(user, NIGHT_FLAG_ALLEGIANCE, pick)
	to_chat(user, span_notice("You stand under [pick]. The city will invoice you later."))
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(user)
	if(pick == "Xue Lan's court")
		kuei_jin?.adjust_court_standing(4, "You stood with the Mandarinate.")
		kuei_jin?.record_dharma_virtue("A court oath was kept.", 5)
	else if(pick == "No one")
		kuei_jin?.record_dharma_sin("You refused every court and every street.", 4)

/datum/controller/subsystem/nightcampaign/proc/choose_silas(mob/living/carbon/human/user)
	if(!story_flag_has(user, "silas_dead") && accountant && accountant.stat != DEAD)
		to_chat(user, span_warning("Silas Venn is still writing. Finish the meeting first."))
		return
	var/pick = tgui_input_list(user, "Silas Venn is finished. What is his death worth?", "Columns and Graves", list("Leave him for the fog", "Sell the book to Moth", "Give the book to Officer Holt", "Burn the book"))
	if(!pick)
		return
	story_flag_set(user, NIGHT_FLAG_SILAS, pick)
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(user)
	switch(pick)
		if("Sell the book to Moth")
			SSsingleplayer?.adjust_reputation(user, 2)
			single_player_pay(user, 180, "Accountant's book")
			to_chat(user, span_notice("Moth pays. She does not thank you."))
		if("Give the book to Officer Holt")
			to_chat(user, span_notice("Holt takes the book like it might bite. For one night, the law has a column it can read."))
			kuei_jin?.record_dharma_virtue("A wicked ledger went to a mortal witness.", 4)
		if("Burn the book")
			to_chat(user, span_notice("The columns curl. Some truths should not survive the rain."))
			kuei_jin?.record_dharma_virtue("A dangerous record was ended.", 3)
		else
			to_chat(user, span_notice("You leave Venn and his arithmetic to the fog."))
			kuei_jin?.record_dharma_sin("You walked away from a predator's unfinished work.", 5)

/datum/controller/subsystem/nightcampaign/proc/choose_ending(mob/living/carbon/human/user)
	var/list/options = list(
		"Burn the ledger and keep the Masquerade",
		"Give the ledger to the streets",
		"Let the Sabbat write the sermon",
		"Sell the night to Pentex",
		"Walk away with the ledger",
		"Arm the hunters for dawn",
	)
	if(get_kuei_jin_splat(user))
		options.Insert(5, "Restore the jade seal")
		var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(user)
		if(kuei_jin && kuei_jin.dharma_rank >= 3 && kuei_jin.dharma_standing >= 40)
			options.Insert(6, "Walk the Dharma of Rain")
	var/pick = tgui_input_list(user, "What does San Francisco become before dawn?", "Fog Over the Bay", options)
	if(!pick)
		return
	var/ending = NIGHT_ENDING_QUIET
	switch(pick)
		if("Give the ledger to the streets")
			ending = NIGHT_ENDING_STREETS
		if("Let the Sabbat write the sermon")
			ending = NIGHT_ENDING_SABBAT
		if("Sell the night to Pentex")
			ending = NIGHT_ENDING_PENTEX
		if("Walk away with the ledger")
			ending = NIGHT_ENDING_LONE
		if("Arm the hunters for dawn")
			ending = NIGHT_ENDING_HUNTER
		if("Restore the jade seal")
			ending = NIGHT_ENDING_JADE
		if("Walk the Dharma of Rain")
			ending = NIGHT_ENDING_DHARMA
	story_flag_set(user, NIGHT_FLAG_ENDING, ending)
	story_flag_set(user, NIGHT_FLAG_CHAPTER, 5)
	apply_ending_consequences(user, ending)
	to_chat(user, span_boldnotice(ending_title(ending)))
	to_chat(user, span_notice(ending_text(ending, user)))

/datum/controller/subsystem/nightcampaign/proc/apply_ending_consequences(mob/living/carbon/human/user, ending)
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(user)
	switch(ending)
		if(NIGHT_ENDING_QUIET)
			SSsingleplayer?.adjust_reputation(user, 3)
			kuei_jin?.record_dharma_virtue("The night was closed without a public scream.", 6)
		if(NIGHT_ENDING_STREETS)
			SSsingleplayer?.adjust_reputation(user, 2)
		if(NIGHT_ENDING_SABBAT)
			kuei_jin?.record_dharma_sin("You handed the city to a sermon of fire.", 12)
		if(NIGHT_ENDING_PENTEX)
			single_player_pay(user, 400, "Pentex silence")
			kuei_jin?.record_dharma_sin("You sold the Middle Kingdom by the crate.", 12)
		if(NIGHT_ENDING_JADE)
			kuei_jin?.adjust_court_standing(8, "The seal returned.")
			kuei_jin?.record_dharma_virtue("A court wound was closed.", 8)
		if(NIGHT_ENDING_DHARMA)
			kuei_jin?.record_dharma_virtue("You chose enlightenment over ownership.", 10)
			kuei_jin?.calm_po(2)
		if(NIGHT_ENDING_HUNTER)
			kuei_jin?.record_dharma_sin("You armed the people who stake your kind.", 8)
		if(NIGHT_ENDING_LONE)
			single_player_pay(user, 120, "Lone wolf ledger")

/datum/controller/subsystem/nightcampaign/proc/chapter_title(mob/living/carbon/human/user)
	var/chapter = story_flag_get(user, NIGHT_FLAG_CHAPTER, 0)
	switch(chapter)
		if(0)
			return "Prologue: Rain on Market"
		if(1)
			return "Chapter 1: The Empty Drop"
		if(2)
			return "Chapter 2: Five Locked Doors"
		if(3)
			return "Chapter 3: Courts and Silence"
		if(4)
			return "Chapter 4: The Pale Accountant"
		if(5)
			return "Chapter 5: Fog Over the Bay"
	return "Unwritten"

/datum/controller/subsystem/nightcampaign/proc/ending_title(ending)
	switch(ending)
		if(NIGHT_ENDING_QUIET)
			return "The Quiet Night"
		if(NIGHT_ENDING_STREETS)
			return "Streets Remember"
		if(NIGHT_ENDING_SABBAT)
			return "The Red Sermon"
		if(NIGHT_ENDING_PENTEX)
			return "Quarterly Report"
		if(NIGHT_ENDING_JADE)
			return "Jade Seal Restored"
		if(NIGHT_ENDING_DHARMA)
			return "Dharma of Rain"
		if(NIGHT_ENDING_LONE)
			return "Lone Wolf"
		if(NIGHT_ENDING_HUNTER)
			return "Hunter's Dawn"
	return "Unwritten ending"

/datum/controller/subsystem/nightcampaign/proc/ending_text(ending, mob/living/carbon/human/user)
	switch(ending)
		if(NIGHT_ENDING_QUIET)
			return "You burn the Fog Ledger on a wet roof. The Prince keeps smiling. Moth keeps selling. The Masquerade holds, thin as cigarette paper, and San Francisco lives to lie again."
		if(NIGHT_ENDING_STREETS)
			return "The streets read the names. Anarchs move first. Some monsters fall. Some only change coats. The city is louder, and for one season it belongs to the people who bleed on the sidewalk."
		if(NIGHT_ENDING_SABBAT)
			return "Vesper's gospel finds a pulpit. Fires take the locked doors you did not. The Sabbat calls it freedom. The fog calls it a feast."
		if(NIGHT_ENDING_PENTEX)
			return "Helen Crowe's successors buy the silence in clean envelopes. The night becomes a subsidiary. You are paid. The Dragon Lines under the city go quiet, then sick."
		if(NIGHT_ENDING_JADE)
			return "Xue Lan presses the seal into wax that remembers older rain. The Mandarinate closes its wound. Kindred keep their towers. The Hungry Dead keep their courts. Your wu has a name that can be spoken indoors."
		if(NIGHT_ENDING_DHARMA)
			return "You do not sell the ledger. You do not crown yourself with it. You walk the rain until the P'o is only a voice, and the Dharma is a road instead of a threat."
		if(NIGHT_ENDING_LONE)
			return "You keep the book and leave the factions to their knives. Nobody owns you. Nobody comes when the next stake finds your coat. The fog does not care. That is almost mercy."
		if(NIGHT_ENDING_HUNTER)
			return "Cal's watch becomes a dawn with stakes. Some predators burn. Some innocents do too. The city wakes thinner, meaner, and briefly convinced it is safe."
	return "The night ends without a sentence."

/datum/controller/subsystem/nightcampaign/proc/announce_tracking(mob/living/carbon/human/user)
	refresh_for(user)
	var/datum/night_quest/quest = current_quest(user)
	if(!quest)
		to_chat(user, span_notice("No active Fog Ledger work."))
		return
	to_chat(user, span_boldnotice("[chapter_title(user)]"))
	to_chat(user, span_notice("[quest.title]: [quest.progress_text]"))

/datum/controller/subsystem/nightcampaign/proc/open_journal(mob/living/carbon/human/user)
	if(!single_player_mode() || !istype(user))
		return
	var/datum/night_campaign_journal/journal = journals[user]
	if(!journal)
		journal = new(user)
		journals[user] = journal
	journal.show()
