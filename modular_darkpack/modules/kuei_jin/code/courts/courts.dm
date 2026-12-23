GLOBAL_LIST_INIT(kuei_jin_court_names, list(
	KUEI_JIN_COURT_BLOOD = "Blood Court",
	KUEI_JIN_COURT_FLESH = "Flesh Court",
	KUEI_JIN_COURT_FLAME = "Flame Court",
	KUEI_JIN_COURT_BONE = "Bone Court",
	KUEI_JIN_COURT_JADE = "Jade Court",
	KUEI_JIN_COURT_UNALIGNED = "Running Monkeys",
))

/proc/kuei_jin_court_name(court_id)
	return GLOB.kuei_jin_court_names[court_id] || "Unsworn Dead"

/proc/kuei_jin_court_blurb(court_id)
	switch(court_id)
		if(KUEI_JIN_COURT_BLOOD)
			return "The Blood Court keeps law, lineage, and the old northern manners. In San Francisco its wu watch the Mandarinate's paper and the Triads' quieter rooms."
		if(KUEI_JIN_COURT_FLESH)
			return "The Flesh Court holds the eastern ports and the war against foreign dead. Its wu know clubs, docks, and the price of a borrowed face."
		if(KUEI_JIN_COURT_FLAME)
			return "The Flame Court remembers Hong Kong's long occupation and answers insult with fire. Its wu hunt Cainites who forget whose night this is."
		if(KUEI_JIN_COURT_BONE)
			return "The Bone Court keeps relics, graves, and the western road back toward older oaths. Its wu walk Chinatown's cellars and the city's forgotten dead."
		if(KUEI_JIN_COURT_JADE)
			return "The Jade Court is the spiritual center. Its wu mediate, keep Dragon Lines, and speak softly enough that other courts still listen."
		if(KUEI_JIN_COURT_UNALIGNED)
			return "Running Monkeys swear to no August Court. They survive on wit, favors, and the hope that nobody important learns their wu's true name."
	return "No court has written your name in its ledger."

/datum/splat/kuei_jin/proc/grant_kuei_jin_verbs()
	if(!owner)
		return
	add_verb(owner, /mob/living/carbon/human/proc/kuei_jin_court_status)
	add_verb(owner, /mob/living/carbon/human/proc/kuei_jin_choose_court)
	add_verb(owner, /mob/living/carbon/human/proc/kuei_jin_name_wu)
	add_verb(owner, /mob/living/carbon/human/proc/kuei_jin_dharma_path)
	add_verb(owner, /mob/living/carbon/human/proc/kuei_jin_seek_dharma)

/datum/splat/kuei_jin/proc/remove_kuei_jin_verbs()
	if(!owner)
		return
	remove_verb(owner, /mob/living/carbon/human/proc/kuei_jin_court_status)
	remove_verb(owner, /mob/living/carbon/human/proc/kuei_jin_choose_court)
	remove_verb(owner, /mob/living/carbon/human/proc/kuei_jin_name_wu)
	remove_verb(owner, /mob/living/carbon/human/proc/kuei_jin_dharma_path)
	remove_verb(owner, /mob/living/carbon/human/proc/kuei_jin_seek_dharma)

/datum/splat/kuei_jin/proc/on_kuei_jin_login()
	SIGNAL_HANDLER
	grant_kuei_jin_verbs()

/datum/splat/kuei_jin/proc/prompt_court_and_wu()
	if(!owner || isdummy(owner) || !owner.client)
		return
	if(!court_id)
		choose_court(TRUE)
	if(!wu_name)
		name_wu(TRUE)

/datum/splat/kuei_jin/proc/choose_court(force_prompt = FALSE)
	if(!owner)
		return FALSE
	if(court_id && !force_prompt)
		to_chat(owner, span_notice("You already walk under the [kuei_jin_court_name(court_id)]. Court oaths are not cheap to break."))
		return FALSE
	var/list/choices = list(
		"Blood Court",
		"Flesh Court",
		"Flame Court",
		"Bone Court",
		"Jade Court",
		"Running Monkeys",
	)
	var/picked = tgui_input_list(owner, "Which court writes your name in San Francisco's night?", "Kuei-Jin Court", choices)
	if(!picked)
		if(!court_id)
			set_court(KUEI_JIN_COURT_UNALIGNED)
		return FALSE
	switch(picked)
		if("Blood Court")
			set_court(KUEI_JIN_COURT_BLOOD)
		if("Flesh Court")
			set_court(KUEI_JIN_COURT_FLESH)
		if("Flame Court")
			set_court(KUEI_JIN_COURT_FLAME)
		if("Bone Court")
			set_court(KUEI_JIN_COURT_BONE)
		if("Jade Court")
			set_court(KUEI_JIN_COURT_JADE)
		else
			set_court(KUEI_JIN_COURT_UNALIGNED)
	return TRUE

/datum/splat/kuei_jin/proc/set_court(new_court)
	court_id = new_court
	court_name = kuei_jin_court_name(new_court)
	if(owner)
		to_chat(owner, span_boldnotice("Court: [court_name]"))
		to_chat(owner, span_notice(kuei_jin_court_blurb(new_court)))

/datum/splat/kuei_jin/proc/name_wu(force_prompt = FALSE)
	if(!owner)
		return FALSE
	if(wu_name && !force_prompt)
		to_chat(owner, span_notice("Your wu is already named [wu_name]."))
		return FALSE
	var/picked = tgui_input_text(owner, "Name your wu, the small family of Hungry Dead who will bleed for you.", "Wu Name", wu_name || "Wu of Rain and Iron", max_length = 42)
	if(!picked)
		if(!wu_name)
			wu_name = "Wu of Unmarked Graves"
		return FALSE
	wu_name = picked
	to_chat(owner, span_boldnotice("Wu: [wu_name]"))
	to_chat(owner, span_notice("A wu is not a court. It is the handful of dead who know your Second Breath and still answer when you call."))
	return TRUE

/datum/splat/kuei_jin/proc/adjust_court_standing(amount, reason)
	if(!amount)
		return
	court_standing = clamp(court_standing + amount, -50, 50)
	if(owner && reason)
		to_chat(owner, span_notice("Court standing [amount > 0 ? "rises" : "falls"] ([court_standing]): [reason]"))

/datum/splat/kuei_jin/proc/show_court_status()
	if(!owner)
		return
	to_chat(owner, span_boldnotice("Kuei-Jin identity"))
	to_chat(owner, span_notice("Court: [court_name || "unsworn"] ([court_standing] standing)"))
	to_chat(owner, span_notice("Wu: [wu_name || "unnamed"]"))
	to_chat(owner, span_notice(kuei_jin_court_blurb(court_id)))
	to_chat(owner, span_notice("Dharma rank [dharma_rank]/[DHARMA_RANK_MAX], standing [dharma_standing]/[DHARMA_STANDING_MAX]."))

/mob/living/carbon/human/proc/kuei_jin_court_status()
	set name = "Court Status"
	set category = "Kuei-Jin"
	set desc = "Review your court, wu, and Dharma standing."

	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(src)
	if(!kuei_jin)
		return
	kuei_jin.show_court_status()

/mob/living/carbon/human/proc/kuei_jin_choose_court()
	set name = "Swear Court"
	set category = "Kuei-Jin"
	set desc = "Choose or review your Kuei-Jin court affiliation."

	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(src)
	if(!kuei_jin)
		return
	kuei_jin.choose_court(FALSE)

/mob/living/carbon/human/proc/kuei_jin_name_wu()
	set name = "Name Wu"
	set category = "Kuei-Jin"
	set desc = "Name the wu that carries your Hungry Dead identity."

	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(src)
	if(!kuei_jin)
		return
	kuei_jin.name_wu(FALSE)
