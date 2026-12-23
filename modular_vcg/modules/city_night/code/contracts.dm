/datum/single_player_contract/city_night
	var/district_id
	var/faction_id
	var/needed_heat_below = 0
	var/needed_influence = 0

/datum/single_player_contract/city_night/refresh_progress()
	if(status != SINGLE_PLAYER_CONTRACT_ACTIVE && status != SINGLE_PLAYER_CONTRACT_READY)
		return
	var/mob/living/carbon/human/hunter = owner()
	if(!istype(hunter) || !SScitynight)
		return
	var/datum/city_night_district/district = SScitynight.get_district(district_id)
	switch(category)
		if(CITY_NIGHT_CONTRACT_TURF)
			if(district && (district.player_claimed || district.get_influence(faction_id) >= needed_influence))
				status = SINGLE_PLAYER_CONTRACT_READY
				progress_text = "The block is yours to report. Turn it in."
			else if(district)
				progress_text = "Shift [district.name] toward [city_night_faction_name(faction_id)]. Now: [district.get_influence(faction_id)] / [needed_influence]."
		if(CITY_NIGHT_CONTRACT_TRIBUTE)
			if(SScitynight.get_campaign_flag(hunter, "tribute_[district_id]"))
				status = SINGLE_PLAYER_CONTRACT_READY
				progress_text = "Tribute collected. Bring word back."
			else if(district)
				progress_text = "Collect tribute in [district.name]."
		if(CITY_NIGHT_CONTRACT_SKIRMISH)
			if(SScitynight.get_campaign_flag(hunter, "skirmish_won"))
				status = SINGLE_PLAYER_CONTRACT_READY
				progress_text = "The skirmish broke your way. Report it."
			else
				progress_text = "Find the street fight and tip it. City Status will point you."
		if(CITY_NIGHT_CONTRACT_HEAT)
			if(SScitynight.get_heat(hunter) <= needed_heat_below)
				status = SINGLE_PLAYER_CONTRACT_READY
				progress_text = "The heat dropped. Collect."
			else
				progress_text = "Lay low or buy quiet until heat is [needed_heat_below] or less. Current: [SScitynight.get_heat(hunter)]."
		if(CITY_NIGHT_CONTRACT_INTIMIDATE)
			if(SScitynight.get_campaign_flag(hunter, "intimidated_[district_id]"))
				status = SINGLE_PLAYER_CONTRACT_READY
				progress_text = "The block heard you. Turn it in."
			else if(district)
				progress_text = "Intimidate a patrol or contact in [district.name]."

/datum/single_player_contract/city_night/complete_for(mob/living/carbon/human/hunter)
	refresh_progress()
	if(status != SINGLE_PLAYER_CONTRACT_READY)
		to_chat(hunter, span_warning("That contract is not ready to turn in. [progress_text]"))
		return FALSE
	var/bonus = 1
	if(solo_campaign_enabled())
		var/datum/solo_campaign_record/record = solo_campaign_get(hunter)
		if(record)
			bonus = record.contract_pay_bonus()
	var/paid_cash = round(reward_cash * bonus)
	single_player_pay(hunter, paid_cash, title)
	for(var/item_path in reward_items)
		single_player_give_item(hunter, new item_path(hunter))
	SSsingleplayer.adjust_reputation(hunter, reward_reputation)
	if(faction_id)
		SScitynight.adjust_faction_reputation(hunter, faction_id, 6)
	status = SINGLE_PLAYER_CONTRACT_DONE
	progress_text = "Completed."
	to_chat(hunter, span_greenannounce("Contract complete: [title]. Paid $[paid_cash]."))
	SSsingleplayer.replace_finished_contract(src)
	SScitynight.on_night_contract_complete(hunter, src)
	if(solo_campaign_enabled())
		SSsolo_campaign.persist_contract_completion(hunter, src, paid_cash)
	return TRUE

/datum/controller/subsystem/citynight/proc/make_city_contract()
	var/datum/single_player_contract/city_night/contract = new()
	SSsingleplayer.contract_counter++
	contract.id = "N[SSsingleplayer.contract_counter]"
	var/datum/city_night_district/district = pick(districts)
	contract.district_id = district.id
	contract.faction_id = district.controlling_faction
	contract.reward_reputation = 1
	var/roll = rand(1, 5)
	switch(roll)
		if(1)
			contract.category = CITY_NIGHT_CONTRACT_TURF
			contract.needed_influence = min(90, district.get_influence(district.controlling_faction) + 8)
			contract.title = "Tip [district.name]"
			contract.description = "Push influence in [district.name] until [city_night_faction_name(contract.faction_id)] sits at [contract.needed_influence]. Raid, intimidate, or claim."
			contract.reward_cash = rand(180, 280)
		if(2)
			contract.category = CITY_NIGHT_CONTRACT_TRIBUTE
			contract.title = "Tribute from [district.name]"
			contract.description = "Walk [district.name] and collect what the block owes. Use City Status or the tribute verb while standing in the district."
			contract.reward_cash = rand(90, 150)
		if(3)
			contract.category = CITY_NIGHT_CONTRACT_SKIRMISH
			contract.title = "Tip a street war"
			contract.description = "A faction fight will spill into the fog. Kill the side you are not paid to love, then report back."
			contract.reward_cash = rand(200, 320)
			contract.reward_items = list(/obj/item/storage/medkit/darkpack/ifak)
		if(4)
			contract.category = CITY_NIGHT_CONTRACT_HEAT
			contract.needed_heat_below = 25
			contract.title = "Let the heat die"
			contract.description = "Somebody wants you employable. Get your heat down to 25 or less. Bribe Holt, hide bodies, or wait out the sirens."
			contract.reward_cash = rand(110, 170)
		else
			contract.category = CITY_NIGHT_CONTRACT_INTIMIDATE
			contract.title = "Lean on [district.name]"
			contract.description = "Find a patrol or named face in [district.name] and make the block nervous. Intimidate from City Status while you are there."
			contract.reward_cash = rand(130, 200)
	return contract

/datum/controller/subsystem/citynight/proc/inject_contracts()
	if(!SSsingleplayer)
		return
	for(var/i in 1 to 3)
		SSsingleplayer.available_contracts += make_city_contract()
