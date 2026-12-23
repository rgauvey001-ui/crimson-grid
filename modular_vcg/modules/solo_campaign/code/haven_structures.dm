/obj/structure/solo_campaign_haven_plaque
	name = "haven plaque"
	desc = "A brass plate beside a door that does not advertise what sleeps behind it."
	icon = 'icons/obj/service/bureaucracy.dmi'
	icon_state = "noticeboard"
	anchored = TRUE
	density = FALSE
	var/datum/solo_campaign_haven/haven

/obj/structure/solo_campaign_haven_plaque/examine(mob/user)
	. = ..()
	if(!haven)
		return
	. += span_notice("[haven.site_name] — [haven.tier_name()].")
	if(haven.owner_ckey)
		. += span_info("Claimed. Security [haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_SECURITY)], storage [haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_STORAGE)].")
	else
		. += span_info("Unclaimed. Asking price: $[haven.claim_cost()].")

/obj/structure/solo_campaign_haven_plaque/attack_hand(mob/living/user, list/modifiers)
	if(!solo_campaign_enabled() || !ishuman(user) || !haven)
		return ..()
	haven.interact_plaque(user)
	return TRUE

/obj/structure/closet/solo_campaign_haven_storage
	name = "haven cache"
	desc = "A lockable cache. What you leave here can survive the dawn."
	anchored = TRUE
	var/datum/solo_campaign_haven/haven

/obj/structure/closet/solo_campaign_haven_storage/attack_hand(mob/living/user, list/modifiers)
	if(haven && !haven.can_access(user))
		to_chat(user, span_warning("The cache does not answer to you."))
		return
	. = ..()
	if(haven)
		SSsolo_campaign?.save_haven_storage(haven)

/obj/structure/closet/crate/freezer/solo_campaign_blood_vault
	name = "haven blood vault"
	desc = "A humming cooler for bagged blood. The herd stays quieter when this is stocked."
	anchored = TRUE
	var/datum/solo_campaign_haven/haven
	var/blood_units = 0
	var/blood_capacity = 4

/obj/structure/closet/crate/freezer/solo_campaign_blood_vault/examine(mob/user)
	. = ..()
	. += span_notice("Stored blood: [blood_units]/[blood_capacity].")

/obj/structure/closet/crate/freezer/solo_campaign_blood_vault/attack_hand(mob/living/user, list/modifiers)
	if(!solo_campaign_enabled() || !ishuman(user) || !haven)
		return ..()
	if(!haven.can_access(user))
		to_chat(user, span_warning("The vault is sealed to another predator."))
		return
	var/choice = tgui_alert(user, "Blood vault: [blood_units]/[blood_capacity] units.", "Haven Blood Vault", list("Deposit pack", "Withdraw pack", "Drink stored blood", "Leave"))
	switch(choice)
		if("Deposit pack")
			var/obj/item/reagent_containers/blood/pack = user.is_holding_item_of_type(/obj/item/reagent_containers/blood)
			if(!pack)
				to_chat(user, span_warning("Hold a blood pack to deposit it."))
				return
			if(blood_units >= blood_capacity)
				to_chat(user, span_warning("The vault is full."))
				return
			qdel(pack)
			blood_units++
			haven.blood_units = blood_units
			to_chat(user, span_notice("You rack the pack. Vault: [blood_units]/[blood_capacity]."))
		if("Withdraw pack")
			if(blood_units <= 0)
				to_chat(user, span_warning("The vault is empty."))
				return
			blood_units--
			haven.blood_units = blood_units
			single_player_give_item(user, new /obj/item/reagent_containers/blood(user))
			to_chat(user, span_notice("You take a cold pack. Vault: [blood_units]/[blood_capacity]."))
		if("Drink stored blood")
			if(blood_units <= 0)
				to_chat(user, span_warning("The vault is empty."))
				return
			blood_units--
			haven.blood_units = blood_units
			user.adjust_blood_pool(2)
			if(get_kuei_jin_splat(user))
				to_chat(user, span_notice("Cold Chi slides down your throat. Yin and Yang both stir."))
			else
				to_chat(user, span_notice("The stored blood takes the edge off the hunger."))
	SSsolo_campaign?.persist_player(user)
	return TRUE

/obj/structure/closet/crate/coffin/solo_campaign_haven_coffin
	name = "haven coffin"
	desc = "A lined coffin. Daylight stops at the lid."
	anchored = TRUE
	var/datum/solo_campaign_haven/haven

/obj/structure/closet/crate/coffin/solo_campaign_haven_coffin/close(mob/living/user)
	. = ..()
	if(!.)
		return
	for(var/mob/living/carbon/human/sleeper in src)
		SSsolo_campaign?.rest_in_haven(sleeper, haven, TRUE)

/obj/structure/bed/solo_campaign_haven_cot
	name = "haven cot"
	desc = "A blackout-curtained cot. Safer than the street, less safe than a coffin."
	anchored = TRUE
	var/datum/solo_campaign_haven/haven

/obj/structure/bed/solo_campaign_haven_cot/attack_hand(mob/living/user, list/modifiers)
	if(solo_campaign_enabled() && ishuman(user) && haven?.can_access(user))
		SSsolo_campaign?.rest_in_haven(user, haven, FALSE)
		return TRUE
	return ..()

/obj/structure/table/solo_campaign_haven_workshop
	name = "haven workshop"
	desc = "A scarred bench for cleaning guns, packing kits, and counting favors."
	anchored = TRUE
	var/datum/solo_campaign_haven/haven

/obj/structure/table/solo_campaign_haven_workshop/attack_hand(mob/living/user, list/modifiers)
	if(!solo_campaign_enabled() || !ishuman(user) || !haven)
		return ..()
	if(!haven.can_access(user))
		to_chat(user, span_warning("This bench is not yours."))
		return
	var/list/options = list("Leave")
	if(haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_WORKSHOP) >= 1)
		options.Insert(1, "Pack a field kit ($40)")
	if(haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_WORKSHOP) >= 2)
		options.Insert(2, "Clean and oil a weapon")
	if(haven.upgrade_level(SOLO_CAMPAIGN_UPGRADE_WORKSHOP) >= 3)
		options.Insert(3, "Brew emergency vitae ($55)")
	var/choice = tgui_input_list(user, "The workshop smells like oil, old wood, and someone else's blood.", "Haven Workshop", options)
	switch(choice)
		if("Pack a field kit ($40)")
			if(!solo_campaign_charge(user, 40, "field kit"))
				return
			single_player_give_item(user, new /obj/item/storage/medkit/darkpack/ifak(user))
			to_chat(user, span_notice("You pack gauze, tape, and a bad joke about immortality."))
		if("Clean and oil a weapon")
			var/obj/item/held = user.get_active_held_item()
			if(!held)
				to_chat(user, span_warning("Hold the weapon you want cleaned."))
				return
			held.atom_integrity = held.max_integrity
			to_chat(user, span_notice("You strip, clean, and oil [held]."))
		if("Brew emergency vitae ($55)")
			if(!solo_campaign_charge(user, 55, "emergency vitae"))
				return
			single_player_give_item(user, new /obj/item/reagent_containers/blood(user))
			to_chat(user, span_notice("A stoppered bottle of usable blood. Don't ask whose."))
	return TRUE
