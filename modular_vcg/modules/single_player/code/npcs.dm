/mob/living/carbon/human/npc/single_player_contact
	staying = TRUE
	hostile = TRUE
	var/datum/single_player_persona/persona
	var/bribed = FALSE
	var/intimidated = FALSE
	COOLDOWN_DECLARE(bark_cooldown)

/mob/living/carbon/human/npc/single_player_contact/Initialize(mapload, persona_id)
	. = ..()
	if(!persona_id)
		persona_id = "informant"
	persona = single_player_persona_for(persona_id)
	AssignSocialRole(/datum/socialrole/usualmale)
	persona.apply_to(src)
	SSsingleplayer?.contacts += src

/mob/living/carbon/human/npc/single_player_contact/Destroy()
	SSsingleplayer?.contacts -= src
	persona = null
	return ..()

/mob/living/carbon/human/npc/single_player_contact/examine(mob/user)
	. = ..()
	if(!single_player_mode() || !persona)
		return
	. += span_notice("[persona.role_title] - [persona.faction_label].")
	. += span_info(persona.examine_text)

/mob/living/carbon/human/npc/single_player_contact/Life(seconds_per_tick, times_fired)
	. = ..()
	if(!single_player_mode() || !persona || IS_UNCONSCIOUS_OR_CRIT(src))
		return
	if(!COOLDOWN_FINISHED(src, bark_cooldown))
		return
	if(!prob(8))
		return
	COOLDOWN_START(src, bark_cooldown, 25 SECONDS)
	for(var/mob/living/carbon/human/listener in oviewers(5, src))
		if(listener.client)
			realistic_say(pick(persona.barks))
			break

/mob/living/carbon/human/npc/single_player_contact/attack_hand(mob/living/user, list/modifiers)
	if(!single_player_mode() || !ishuman(user) || !persona)
		return ..()
	talk_to(user)
	return TRUE

/mob/living/carbon/human/npc/single_player_contact/proc/talk_to(mob/living/carbon/human/visitor)
	var/list/options = list("Ask for a rumor", "Buy a lead", "Bribe", "Intimidate", "Leave")
	if(persona.can_trade)
		options.Insert(3, "Trade")
	if(persona.can_feed_hook)
		options.Insert(3, "Ask about a quiet feeding")
	if(persona.persona_id == "fixer")
		options.Insert(1, "Open contracts")
	if(persona.persona_id == "clinic")
		options.Insert(1, "Clinic services")
	if(SSnightcampaign)
		options.Insert(1, "Ask about the Fog Ledger")

	realistic_say(pick(persona.barks))
	if(SSnightcampaign)
		SSnightcampaign.on_contact_talk(visitor, persona.persona_id)
	var/choice = tgui_input_list(visitor, "[persona.display_name] watches you through the rain.", persona.role_title, options)
	switch(choice)
		if("Ask about the Fog Ledger")
			SSnightcampaign?.on_contact_talk(visitor, persona.persona_id)
		if("Open contracts")
			SSsingleplayer.open_contracts(visitor)
		if("Clinic services")
			SSsingleplayer.clinic_service(visitor)
		if("Ask for a rumor")
			give_rumor(visitor, FALSE)
		if("Buy a lead")
			buy_lead(visitor)
		if("Trade")
			trade_with(visitor)
		if("Bribe")
			bribe(visitor)
		if("Intimidate")
			intimidate(visitor)
		if("Ask about a quiet feeding")
			feeding_hook(visitor)

/mob/living/carbon/human/npc/single_player_contact/proc/give_rumor(mob/living/carbon/human/visitor, detailed)
	var/rumor = pick(persona.rumors)
	if(detailed)
		var/datum/single_player_stronghold/hold = SSsingleplayer.pick_uncleared_stronghold()
		if(hold)
			rumor += " Last I heard, [hold.name] is sitting [single_player_direction_hint(visitor, hold.center)]."
		else
			var/datum/single_player_contract/contract = SSsingleplayer.pick_available_contract()
			if(contract)
				rumor += " The Fixer is posting work called '[contract.title]'."
	to_chat(visitor, span_notice("[persona.display_name]: \"[rumor]\""))
	realistic_say(rumor)

/mob/living/carbon/human/npc/single_player_contact/proc/buy_lead(mob/living/carbon/human/visitor)
	if(!bribed && !intimidated)
		if(!SSsingleplayer.charge_patient(visitor, persona.lead_cost))
			realistic_say("No cash, no map. That's the whole religion.")
			return
	give_rumor(visitor, TRUE)
	SSsingleplayer.adjust_reputation(visitor, 1)

/mob/living/carbon/human/npc/single_player_contact/proc/trade_with(mob/living/carbon/human/visitor)
	if(!persona.can_trade)
		return
	if(!SSsingleplayer.charge_patient(visitor, persona.trade_cost))
		realistic_say("Come back when your pockets aren't empty.")
		return
	var/obj/item/prize
	switch(persona.persona_id)
		if("dealer")
			var/dealer_prize = pick(/obj/item/reagent_containers/blood, /obj/item/storage/medkit/darkpack/ifak)
			prize = new dealer_prize(visitor)
		if("dock")
			prize = new /obj/item/storage/medkit/darkpack/standard(visitor)
		if("fixer")
			prize = new /obj/item/reagent_containers/blood(visitor)
		else
			prize = new /obj/item/stack/dollar(visitor, rand(8, 20))
	single_player_give_item(visitor, prize)
	realistic_say("Pleasure doing business. Don't make it a habit.")
	to_chat(visitor, span_notice("You trade with [persona.display_name] and come away with [prize]."))

/mob/living/carbon/human/npc/single_player_contact/proc/bribe(mob/living/carbon/human/visitor)
	if(!SSsingleplayer.charge_patient(visitor, persona.bribe_cost))
		realistic_say("That's not enough to make me forget your face.")
		return
	bribed = TRUE
	realistic_say("Fine. You were never here. Ask what you came to ask.")
	give_rumor(visitor, TRUE)

/mob/living/carbon/human/npc/single_player_contact/proc/intimidate(mob/living/carbon/human/visitor)
	var/threat = 1
	if(visitor.get_active_held_item())
		threat += 1
	if(visitor.combat_mode)
		threat += 1
	if(threat < persona.intimidation_dc)
		realistic_say("Cute. Come back when you're actually scary.")
		Aggro(visitor, FALSE)
		return
	intimidated = TRUE
	realistic_say("Alright, alright. Don't make a scene.")
	give_rumor(visitor, TRUE)

/mob/living/carbon/human/npc/single_player_contact/proc/feeding_hook(mob/living/carbon/human/visitor)
	if(!get_kindred_splat(visitor) && !get_vampire_splat(visitor))
		realistic_say("I don't know what you think I am, but I'm not a blood bag.")
		return
	if(persona.persona_id == "kindred")
		realistic_say("Hunt the herd, not the Masquerade. There's a drunk alley two streets over if you're desperate.")
		to_chat(visitor, span_notice("Imani tips her chin toward the darker streets. Street NPCs can still be fed from if you are careful."))
		return
	if(bribed || intimidated)
		realistic_say("Make it quick. If I scream, that's on you.")
		to_chat(visitor, span_warning("[persona.display_name] is too frightened to run. Feeding here is still a Masquerade risk."))
		return
	realistic_say("Back off. I'm not dinner.")
	Aggro(visitor, FALSE)

/mob/living/carbon/human/npc/single_player_fixer
	name = "Marisol \"Moth\" Varga"
	real_name = "Marisol \"Moth\" Varga"
	staying = TRUE
	hostile = TRUE

/mob/living/carbon/human/npc/single_player_fixer/Initialize(mapload)
	. = ..()
	AssignSocialRole(/datum/socialrole/shop/illegal)
	var/datum/single_player_persona/fixer/persona = new()
	persona.apply_to(src)

/mob/living/carbon/human/npc/single_player_fixer/examine(mob/user)
	. = ..()
	if(single_player_mode())
		. += span_notice("Night Fixer. She posts contracts, sells leads, and remembers who paid.")

/mob/living/carbon/human/npc/single_player_fixer/attack_hand(mob/living/user, list/modifiers)
	if(!single_player_mode() || !ishuman(user))
		return ..()
	var/choice = tgui_input_list(user, "Moth taps ash into the rain. \"Work, rumor, or are you just wasting my night?\"", "Night Fixer", list("Contracts", "Fog Ledger", "Rumor", "Leave"))
	switch(choice)
		if("Contracts")
			SSsingleplayer.open_contracts(user)
		if("Fog Ledger")
			SSnightcampaign?.on_contact_talk(user, "fixer")
			SSnightcampaign?.open_journal(user)
		if("Rumor")
			var/datum/single_player_stronghold/hold = SSsingleplayer.pick_uncleared_stronghold()
			if(hold)
				to_chat(user, span_notice("Moth: \"[hold.faction_label] are dug in at [hold.name]. [single_player_direction_hint(user, hold.center)]. Don't die owing me.\""))
			else
				to_chat(user, span_notice("Moth: \"City's quiet. That's never free. Check the board anyway.\""))
	return TRUE

/mob/living/carbon/human/npc/single_player_clinic_aide
	name = "Dr. Elias Rook"
	real_name = "Dr. Elias Rook"
	staying = TRUE
	hostile = TRUE

/mob/living/carbon/human/npc/single_player_clinic_aide/Initialize(mapload)
	. = ..()
	AssignSocialRole(/datum/socialrole/shop/pharmacystore)
	var/datum/single_player_persona/clinic/persona = new()
	persona.apply_to(src)

/mob/living/carbon/human/npc/single_player_clinic_aide/examine(mob/user)
	. = ..()
	if(single_player_mode())
		. += span_notice("Night clinic aide. Cash, blood, and no questions that matter.")

/mob/living/carbon/human/npc/single_player_clinic_aide/attack_hand(mob/living/user, list/modifiers)
	if(!single_player_mode() || !ishuman(user))
		return ..()
	SSsingleplayer.clinic_service(user)
	return TRUE

/mob/living/carbon/human/npc/single_player_hostile
	staying = TRUE
	aggressive = TRUE
	hostile = TRUE
	var/datum/single_player_stronghold/hold
	var/is_leader = FALSE
	var/bark_line = "This block is claimed."

/mob/living/carbon/human/npc/single_player_hostile/Initialize(mapload)
	. = ..()
	AssignSocialRole(/datum/socialrole/bandit)

/mob/living/carbon/human/npc/single_player_hostile/examine(mob/user)
	. = ..()
	if(single_player_mode())
		. += span_warning("[bark_line]")

/mob/living/carbon/human/npc/single_player_hostile/Life(seconds_per_tick, times_fired)
	. = ..()
	if(IS_UNCONSCIOUS_OR_CRIT(src) || !single_player_mode())
		return
	for(var/mob/living/carbon/human/prey in oviewers(6, src))
		if(!prey.client || prey.stat == DEAD)
			continue
		if(prob(20))
			realistic_say(bark_line)
		Aggro(prey, FALSE)
		break

/mob/living/carbon/human/npc/single_player_hostile/death(gibbed)
	. = ..()
	if(hold)
		hold.is_cleared()
		if(hold.cleared)
			hold.announce_clear()
			SSsingleplayer.refresh_all_contracts()

/mob/living/carbon/human/npc/single_player_hostile/gang
	my_weapon_type = /obj/item/gun/ballistic/revolver/darkpack/snub
	my_backup_weapon_type = /obj/item/knife/vamp
	bark_line = "Wrong street, tourist."

/mob/living/carbon/human/npc/single_player_hostile/gang/leader
	name = "Luis \"Brick\" Ortega"
	real_name = "Luis \"Brick\" Ortega"
	is_leader = TRUE
	maxHealth = 160
	health = 160
	my_weapon_type = /obj/item/gun/ballistic/automatic/pistol/darkpack/deagle
	bark_line = "You walked into my cash and my guns. Walk out in a bag."

/mob/living/carbon/human/npc/single_player_hostile/hunter
	my_weapon_type = /obj/item/gun/ballistic/automatic/darkpack/ar15
	my_backup_weapon_type = /obj/item/vampire_stake
	bark_line = "Stake first. Questions never."

/mob/living/carbon/human/npc/single_player_hostile/hunter/Initialize(mapload)
	. = ..()
	AssignSocialRole(/datum/socialrole/guard)

/mob/living/carbon/human/npc/single_player_hostile/hunter/leader
	name = "Jonah Hale"
	real_name = "Jonah Hale"
	is_leader = TRUE
	maxHealth = 170
	health = 170
	bark_line = "We've been counting your kind. Tonight we collect."

/mob/living/carbon/human/npc/single_player_hostile/sabbat
	my_weapon_type = /obj/item/melee/baseball_bat/vamp
	my_backup_weapon_type = /obj/item/knife/vamp
	bark_line = "The night belongs to the pack."

/mob/living/carbon/human/npc/single_player_hostile/sabbat/leader
	name = "Sister Vesper Kane"
	real_name = "Sister Vesper Kane"
	is_leader = TRUE
	maxHealth = 180
	health = 180
	bark_line = "Kneel or bleed. The Sabbat doesn't do introductions."

/mob/living/carbon/human/npc/single_player_hostile/triad
	my_weapon_type = /obj/item/gun/ballistic/automatic/pistol/darkpack/m1911
	my_backup_weapon_type = /obj/item/knife/vamp
	bark_line = "This room is closed."

/mob/living/carbon/human/npc/single_player_hostile/triad/leader
	name = "Vincent Lau"
	real_name = "Vincent Lau"
	is_leader = TRUE
	maxHealth = 165
	health = 165
	bark_line = "You saw the money. That was your last mistake."

/mob/living/carbon/human/npc/single_player_hostile/pentex
	my_weapon_type = /obj/item/gun/ballistic/automatic/darkpack/ar15
	my_backup_weapon_type = /obj/item/melee/baton/vamp
	bark_line = "Site's restricted. Turn around."

/mob/living/carbon/human/npc/single_player_hostile/pentex/Initialize(mapload)
	. = ..()
	AssignSocialRole(/datum/socialrole/guard)

/mob/living/carbon/human/npc/single_player_hostile/pentex/leader
	name = "Director Helen Crowe"
	real_name = "Director Helen Crowe"
	is_leader = TRUE
	maxHealth = 175
	health = 175
	bark_line = "You are trespassing on a Pentex holding. Leave in pieces or not at all."
