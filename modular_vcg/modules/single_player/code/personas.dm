/datum/single_player_persona
	var/persona_id
	var/display_name
	var/role_title
	var/faction_label
	var/examine_text
	var/outfit_uniform
	var/outfit_suit
	var/outfit_shoes
	var/list/barks = list()
	var/list/rumors = list()
	var/bribe_cost = 40
	var/lead_cost = 60
	var/trade_cost = 35
	var/can_trade = FALSE
	var/can_feed_hook = FALSE
	var/intimidation_dc = 2

/datum/single_player_persona/proc/apply_to(mob/living/carbon/human/npc/contact)
	contact.fully_replace_character_name(display_name)
	contact.name = display_name
	contact.real_name = display_name
	if(outfit_uniform)
		contact.equip_to_slot_or_del(new outfit_uniform(contact), ITEM_SLOT_ICLOTHING)
	if(outfit_suit)
		contact.equip_to_slot_or_del(new outfit_suit(contact), ITEM_SLOT_OCLOTHING)
	if(outfit_shoes)
		contact.equip_to_slot_or_del(new outfit_shoes(contact), ITEM_SLOT_FEET)
	contact.desc = examine_text

/datum/single_player_persona/fixer
	persona_id = "fixer"
	display_name = "Marisol \"Moth\" Varga"
	role_title = "Night Fixer"
	faction_label = "independent underworld"
	examine_text = "A rain-slick coat, a burner phone, and the tired eyes of someone who sells other people's problems back to them."
	outfit_uniform = /obj/item/clothing/under/vampire/suit
	outfit_suit = /obj/item/clothing/suit/vampire/trench
	outfit_shoes = /obj/item/clothing/shoes/vampire/jackboots
	barks = list(
		"Keep your voice down. The fog has ears.",
		"Work is work. Don't bleed on the paperwork.",
		"You look like you crawled out of a bad night. Good. Those are the ones who pay.",
	)
	rumors = list(
		"There's a crew sitting on a cache in the bad blocks. They think the city forgot them.",
		"Hunters have been buying stakes in bulk. Somebody is planning a long night.",
		"If you need quiet blood, the clinic still keeps a locker. Cash first.",
	)
	can_trade = TRUE

/datum/single_player_persona/clinic
	persona_id = "clinic"
	display_name = "Dr. Elias Rook"
	role_title = "Night Clinic Aide"
	faction_label = "back-alley medicine"
	examine_text = "A tired clinician in a stained coat. He smells like antiseptic, cigarettes, and other people's emergencies."
	outfit_uniform = /obj/item/clothing/under/vampire/nurse
	outfit_suit = /obj/item/clothing/suit/vampire/coat
	outfit_shoes = /obj/item/clothing/shoes/vampire/white
	barks = list(
		"If you can still walk, you can still pay.",
		"I don't ask what bit you. I ask if you're leaking.",
		"The hospital closed hours ago. I didn't.",
	)
	rumors = list(
		"People come in with stake wounds and no story. I patch them anyway.",
		"Somebody dumped a body behind the docks last week. It got up again.",
	)

/datum/single_player_persona/club
	persona_id = "club"
	display_name = "Sable Quinn"
	role_title = "club regular"
	faction_label = "nightlife"
	examine_text = "Black clothes, cheap glitter, and the look of someone who has watched this city eat prettier people than you."
	outfit_uniform = /obj/item/clothing/under/vampire/gothic
	outfit_suit = /obj/item/clothing/suit/vampire/jacket
	outfit_shoes = /obj/item/clothing/shoes/vampire/sneakers
	barks = list(
		"Bass is loud enough to hide a scream. That's the point.",
		"Don't stare at the VIP rope unless you can pay for the bruise.",
		"Everybody in here is hunting something. Most of them just call it a night out.",
	)
	rumors = list(
		"A hunter was asking the bartender about pale regulars. He left with a broken nose and a name.",
		"There's a private room upstairs that never shows up on the fire map.",
		"If you need a rumor, buy me a drink. If you need a body, try the alley.",
	)
	can_feed_hook = TRUE
	bribe_cost = 25

/datum/single_player_persona/informant
	persona_id = "informant"
	display_name = "Eddie \"Payphone\" Cho"
	role_title = "street informant"
	faction_label = "paid whispers"
	examine_text = "A narrow man in a wet jacket, always half-turned toward the nearest exit."
	outfit_uniform = /obj/item/clothing/under/vampire/emo
	outfit_suit = /obj/item/clothing/suit/vampire/jacket/punk
	outfit_shoes = /obj/item/clothing/shoes/vampire/sneakers
	barks = list(
		"I sell directions, not friendships.",
		"You didn't hear this from me. You never hear anything from me.",
		"Cops pay late. You look like you pay in cash.",
	)
	rumors = list(
		"Triad money is moving through a counting room that still smells like bleach.",
		"Pentex contractors have a night site. The guards don't wear city badges.",
		"A Sabbat pack has been nesting where the streetlights don't bother to work.",
	)
	can_trade = FALSE
	lead_cost = 50

/datum/single_player_persona/dealer
	persona_id = "dealer"
	display_name = "Nico Ruiz"
	role_title = "street dealer"
	faction_label = "vice trade"
	examine_text = "Hood up, hands busy, eyes measuring whether you are a customer, a cop, or dinner for someone worse."
	outfit_uniform = /obj/item/clothing/under/vampire/punk
	outfit_suit = /obj/item/clothing/suit/vampire/jacket
	outfit_shoes = /obj/item/clothing/shoes/vampire/sneakers
	barks = list(
		"I don't do charity. I do transactions.",
		"You want product, cash, or a way out of a conversation?",
		"Keep walking if you're wearing a badge. Or a halo.",
	)
	rumors = list(
		"Blood packs move faster than dope when the night gets hungry.",
		"The Tenderloin crew is sitting on guns they didn't pay for.",
	)
	can_trade = TRUE
	trade_cost = 45
	can_feed_hook = TRUE

/datum/single_player_persona/kindred_contact
	persona_id = "kindred"
	display_name = "Imani \"Red\" Okoye"
	role_title = "Anarch courier"
	faction_label = "Kindred street"
	examine_text = "A still figure in a red-lined jacket. She watches the crowd like it might suddenly remember what she is."
	outfit_uniform = /obj/item/clothing/under/vampire/brujah
	outfit_suit = /obj/item/clothing/suit/vampire/jacket/red
	outfit_shoes = /obj/item/clothing/shoes/vampire/jackboots
	barks = list(
		"The Masquerade is a locked door. Don't kick it in front of the herd.",
		"Camarilla smiles. Anarchs remember.",
		"If you're hungry, hunt clean. If you can't hunt clean, hunt quiet.",
	)
	rumors = list(
		"A Prince's errand boy was asking who still keeps favors in this district.",
		"Sabbat firebugs have been marking walls near the industrial cut.",
		"There's old blood in this city. Some of it still walks.",
	)
	can_feed_hook = TRUE
	intimidation_dc = 3

/datum/single_player_persona/hunter_watch
	persona_id = "hunter"
	display_name = "Cal Mercer"
	role_title = "night watcher"
	faction_label = "hunter-adjacent"
	examine_text = "A hard-faced watcher with a cheap cross and a cheaper coat. Not quite Society. Not quite harmless."
	outfit_uniform = /obj/item/clothing/under/vampire/guard
	outfit_suit = /obj/item/clothing/suit/vampire/coat/winter
	outfit_shoes = /obj/item/clothing/shoes/vampire/jackboots
	barks = list(
		"Keep your teeth to yourself and we won't have a sermon.",
		"I've seen things in this fog that don't belong in a church pamphlet.",
		"You smell like rain and trouble.",
	)
	rumors = list(
		"A hunter cell rented a room with no windows. They've been quiet. That's worse.",
		"Somebody is selling stakes out of a gym bag near the wharf.",
	)
	intimidation_dc = 3

/datum/single_player_persona/dock
	persona_id = "dock"
	display_name = "Ruth Calder"
	role_title = "dock lookout"
	faction_label = "waterfront labor"
	examine_text = "Salt, diesel, and a radio that only works when it wants to. She has seen crates that should have stayed closed."
	outfit_uniform = /obj/item/clothing/under/vampire/guard
	outfit_suit = /obj/item/clothing/suit/vampire/coat
	outfit_shoes = /obj/item/clothing/shoes/vampire/jackboots/work
	barks = list(
		"Night shift pays extra because the night takes extra.",
		"If a crate screams, I didn't hear it.",
		"Fog comes in. Things come with it.",
	)
	rumors = list(
		"A black van has been idling by the industrial cut. Nobody clocks in from it.",
		"There's a cache under a tarp that the crew checks every hour.",
	)
	can_trade = TRUE
	trade_cost = 30

/datum/single_player_persona/cop
	persona_id = "cop"
	display_name = "Officer Dana Holt"
	role_title = "night beat"
	faction_label = "SFPD night watch"
	examine_text = "A tired beat cop with rain on the brim and a radio that never quite shuts up."
	outfit_uniform = /obj/item/clothing/under/vampire/guard
	outfit_suit = /obj/item/clothing/suit/vampire/jacket/fbi
	outfit_shoes = /obj/item/clothing/shoes/vampire/jackboots
	barks = list(
		"Move along unless you're reporting a body.",
		"I don't get paid enough to believe half of what I see after midnight.",
		"Keep it legal. Or at least keep it quiet.",
	)
	rumors = list(
		"We've had three missing persons and one witness who swears the victim walked away smiling.",
		"Gang shootings are up. So are the calls about animals that aren't animals.",
	)
	bribe_cost = 80
	intimidation_dc = 4

/proc/single_player_persona_for(persona_id)
	switch(persona_id)
		if("fixer")
			return new /datum/single_player_persona/fixer()
		if("clinic")
			return new /datum/single_player_persona/clinic()
		if("club")
			return new /datum/single_player_persona/club()
		if("informant")
			return new /datum/single_player_persona/informant()
		if("dealer")
			return new /datum/single_player_persona/dealer()
		if("kindred")
			return new /datum/single_player_persona/kindred_contact()
		if("hunter")
			return new /datum/single_player_persona/hunter_watch()
		if("dock")
			return new /datum/single_player_persona/dock()
		if("cop")
			return new /datum/single_player_persona/cop()
	return new /datum/single_player_persona()
