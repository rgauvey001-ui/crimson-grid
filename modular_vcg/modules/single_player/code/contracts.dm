/datum/single_player_contract
	var/id
	var/title
	var/description
	var/category
	var/status = SINGLE_PLAYER_CONTRACT_AVAILABLE
	var/reward_cash = 150
	var/reward_reputation = 1
	var/list/reward_items = list()
	var/atom/target
	var/atom/turn_in
	var/obj/item/needed_item
	var/progress_text = "Not started."
	var/datum/weakref/owner_ref
	var/pending_target_type
	var/turf/pending_target_turf
	var/pending_target_name
	var/spawned_target = FALSE

/datum/single_player_contract/proc/owner()
	return owner_ref?.resolve()

/datum/single_player_contract/proc/assign_to(mob/living/carbon/human/hunter)
	owner_ref = WEAKREF(hunter)
	status = SINGLE_PLAYER_CONTRACT_ACTIVE
	progress_text = "Accepted. Follow the Night Contracts tracker."
	spawn_pending_target()

/// Hunt and bounty marks stay off the street until the player takes the job.
/datum/single_player_contract/proc/spawn_pending_target()
	if(spawned_target || !pending_target_type || !pending_target_turf)
		return
	var/mob/living/mark = new pending_target_type(pending_target_turf)
	if(pending_target_name && ishuman(mark))
		var/mob/living/carbon/human/human_mark = mark
		human_mark.name = pending_target_name
		human_mark.real_name = pending_target_name
	target = mark
	spawned_target = TRUE

/datum/single_player_contract/proc/clear_spawned_target()
	if(!spawned_target)
		return
	var/mob/living/living_target = target
	if(istype(living_target) && !QDELETED(living_target) && living_target.stat != DEAD)
		qdel(living_target)
	target = null
	spawned_target = FALSE

/datum/single_player_contract/proc/refresh_progress()
	if(status != SINGLE_PLAYER_CONTRACT_ACTIVE && status != SINGLE_PLAYER_CONTRACT_READY)
		return
	var/mob/living/carbon/human/hunter = owner()
	if(!istype(hunter))
		return

	switch(category)
		if(SINGLE_PLAYER_CONTRACT_BOUNTY, SINGLE_PLAYER_CONTRACT_HUNT)
			var/mob/living/living_target = target
			if(!spawned_target)
				progress_text = "The mark is not on the street until you take the job."
				return
			if(QDELETED(target) || (istype(living_target) && living_target.stat == DEAD))
				status = SINGLE_PLAYER_CONTRACT_READY
				progress_text = "Target down. Return to the Night Fixer or a contract board to collect."
			else
				progress_text = "Hunt: [single_player_direction_hint(hunter, target)]"
		if(SINGLE_PLAYER_CONTRACT_STRONGHOLD)
			var/datum/single_player_stronghold/hold = target
			if(istype(hold) && hold.is_cleared())
				status = SINGLE_PLAYER_CONTRACT_READY
				progress_text = "Stronghold broken. Claim the cache, then turn the contract in."
			else if(istype(hold))
				progress_text = "Raid [hold.name]: [single_player_direction_hint(hunter, hold.center)]"
		if(SINGLE_PLAYER_CONTRACT_RETRIEVAL)
			if(needed_item && (needed_item in hunter.get_all_contents()))
				status = SINGLE_PLAYER_CONTRACT_READY
				progress_text = "Intel recovered. Return it to the Night Fixer."
			else if(needed_item)
				progress_text = "Retrieve the packet: [single_player_direction_hint(hunter, needed_item)]"
		if(SINGLE_PLAYER_CONTRACT_DELIVERY)
			if(needed_item && turn_in && (needed_item in turn_in.get_all_contents() || get_turf(needed_item) == get_turf(turn_in)))
				status = SINGLE_PLAYER_CONTRACT_READY
				progress_text = "Drop complete. Confirm with the Night Fixer."
			else if(needed_item && !(needed_item in hunter.get_all_contents()) && status == SINGLE_PLAYER_CONTRACT_ACTIVE)
				progress_text = "Collect the package from the Night Fixer, then deliver it: [single_player_direction_hint(hunter, turn_in)]"
			else if(turn_in)
				progress_text = "Deliver the package: [single_player_direction_hint(hunter, turn_in)]"
		if(SINGLE_PLAYER_CONTRACT_FEEDING)
			if(hunter.bloodpool >= 4)
				status = SINGLE_PLAYER_CONTRACT_READY
				progress_text = "The hunger is quiet. Report back to the Night Fixer."
			else
				progress_text = "Feed until your blood pool is at least 4. Current: [hunter.bloodpool]."

/datum/single_player_contract/proc/complete_for(mob/living/carbon/human/hunter)
	if(status != SINGLE_PLAYER_CONTRACT_READY)
		refresh_progress()
	if(status != SINGLE_PLAYER_CONTRACT_READY)
		to_chat(hunter, span_warning("That contract is not ready to turn in. [progress_text]"))
		return FALSE

	if(category == SINGLE_PLAYER_CONTRACT_RETRIEVAL && needed_item)
		if(!(needed_item in hunter.get_all_contents()))
			to_chat(hunter, span_warning("You need to bring the intel packet with you."))
			return FALSE
		qdel(needed_item)
		needed_item = null

	if(category == SINGLE_PLAYER_CONTRACT_DELIVERY && needed_item)
		qdel(needed_item)
		needed_item = null

	single_player_pay(hunter, reward_cash, title)
	for(var/item_path in reward_items)
		single_player_give_item(hunter, new item_path(hunter))
	SSsingleplayer.adjust_reputation(hunter, reward_reputation)
	status = SINGLE_PLAYER_CONTRACT_DONE
	progress_text = "Completed."
	to_chat(hunter, span_greenannounce("Contract complete: [title]. Paid $[reward_cash] and [reward_reputation] reputation."))
	SSsingleplayer.replace_finished_contract(src)
	return TRUE

/datum/single_player_contract_ui
	var/mob/living/carbon/human/viewer

/datum/single_player_contract_ui/New(mob/living/carbon/human/user)
	viewer = user

/datum/single_player_contract_ui/proc/show()
	if(!istype(viewer) || !viewer.client)
		return
	SSsingleplayer.refresh_all_contracts()
	var/list/html = list()
	html += "<html><head><title>Night Contracts</title></head><body bgcolor='#12080c' text='#e8d7c3'>"
	html += "<h2>Night Contracts</h2>"
	html += "<p>Reputation: <b>[SSsingleplayer.get_reputation(viewer)]</b> &nbsp;|&nbsp; Active: <b>[SSsingleplayer.count_active(viewer)]/[SINGLE_PLAYER_MAX_ACTIVE_CONTRACTS]</b></p>"
	html += "<p><a href='byond://?src=[REF(src)];refresh=1'>Refresh</a> | <a href='byond://?src=[REF(src)];track=1'>Track active work</a></p>"
	html += "<h3>Available</h3>"
	for(var/datum/single_player_contract/contract as anything in SSsingleplayer.available_contracts)
		if(contract.status != SINGLE_PLAYER_CONTRACT_AVAILABLE)
			continue
		html += "<p><b>[contract.title]</b> ([contract.category])<br>[contract.description]<br>Reward: $[contract.reward_cash], [contract.reward_reputation] reputation "
		html += "<a href='byond://?src=[REF(src)];accept=[contract.id]'>Accept</a></p>"
	html += "<h3>Your contracts</h3>"
	var/found = FALSE
	for(var/datum/single_player_contract/contract as anything in SSsingleplayer.active_contracts)
		if(contract.owner() != viewer)
			continue
		found = TRUE
		contract.refresh_progress()
		html += "<p><b>[contract.title]</b> - [contract.status]<br>[contract.progress_text]<br>"
		if(contract.status == SINGLE_PLAYER_CONTRACT_READY)
			html += "<a href='byond://?src=[REF(src)];turnin=[contract.id]'>Turn in</a> "
		if(contract.status == SINGLE_PLAYER_CONTRACT_ACTIVE || contract.status == SINGLE_PLAYER_CONTRACT_READY)
			html += "<a href='byond://?src=[REF(src)];abandon=[contract.id]'>Abandon</a>"
		html += "</p>"
	if(!found)
		html += "<p>No active contracts.</p>"
	html += "</body></html>"
	viewer << browse(html.Join(), "window=night_contracts;size=560x640")

/datum/single_player_contract_ui/Topic(href, href_list)
	. = ..()
	if(!istype(viewer) || usr != viewer)
		return
	if(!single_player_mode())
		return
	if(href_list["accept"])
		SSsingleplayer.accept_contract(viewer, href_list["accept"])
	else if(href_list["turnin"])
		SSsingleplayer.turn_in_contract(viewer, href_list["turnin"])
	else if(href_list["abandon"])
		SSsingleplayer.abandon_contract(viewer, href_list["abandon"])
	else if(href_list["track"])
		SSsingleplayer.announce_tracking(viewer)
	show()
