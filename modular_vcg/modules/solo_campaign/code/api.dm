/// TRUE when the persistent solo campaign should run.
/proc/solo_campaign_enabled()
	return single_player_mode()

/// Returns the loaded campaign record for a human, loading from disk if needed.
/proc/solo_campaign_get(mob/living/carbon/human/user)
	if(!solo_campaign_enabled() || !istype(user) || !SSsolo_campaign)
		return null
	return SSsolo_campaign.load_record(user)

/// Writes a campaign record to disk.
/proc/solo_campaign_save(mob/living/carbon/human/user)
	var/datum/solo_campaign_record/record = solo_campaign_get(user)
	if(!record)
		return FALSE
	return SSsolo_campaign.save_record(record, TRUE)

/// Reads a campaign flag. Other features should use this instead of touching save files.
/proc/solo_campaign_get_flag(mob/living/carbon/human/user, flag, default_value = FALSE)
	var/datum/solo_campaign_record/record = solo_campaign_get(user)
	if(!record)
		return default_value
	return record.get_flag(flag, default_value)

/// Writes a campaign flag and queues a save.
/proc/solo_campaign_set_flag(mob/living/carbon/human/user, flag, value)
	var/datum/solo_campaign_record/record = solo_campaign_get(user)
	if(!record)
		return FALSE
	. = record.set_flag(flag, value)
	SSsolo_campaign.save_record(record)
	return .

/// Reads faction or contact reputation.
/proc/solo_campaign_get_reputation(mob/living/carbon/human/user, faction = SOLO_CAMPAIGN_FACTION_FIXER)
	var/datum/solo_campaign_record/record = solo_campaign_get(user)
	if(!record)
		return 0
	return record.get_reputation(faction)

/// Adjusts faction or contact reputation and queues a save.
/proc/solo_campaign_adjust_reputation(mob/living/carbon/human/user, faction, amount)
	var/datum/solo_campaign_record/record = solo_campaign_get(user)
	if(!record)
		return 0
	. = record.adjust_reputation(faction, amount)
	SSsolo_campaign.save_record(record)
	return .

/// Awards campaign XP.
/proc/solo_campaign_add_xp(mob/living/carbon/human/user, amount, reason = "night work")
	var/datum/solo_campaign_record/record = solo_campaign_get(user)
	if(!record)
		return 0
	. = record.add_xp(amount, reason)
	SSsolo_campaign.save_record(record)
	return .

/// Adjusts persistent campaign cash.
/proc/solo_campaign_add_cash(mob/living/carbon/human/user, amount)
	var/datum/solo_campaign_record/record = solo_campaign_get(user)
	if(!record)
		return 0
	. = record.adjust_cash(amount)
	SSsolo_campaign.save_record(record)
	return .

/// Wipes a campaign for a ckey and slot. Used by the player reset verb.
/proc/solo_campaign_wipe(owner_ckey, slot)
	if(!SSsolo_campaign)
		return FALSE
	return SSsolo_campaign.wipe_record(owner_ckey, slot)

/proc/solo_campaign_is_predator(mob/living/carbon/human/user)
	return get_kindred_splat(user) || get_kuei_jin_splat(user) || get_vampire_splat(user)

/proc/solo_campaign_feed_label(mob/living/carbon/human/user)
	if(get_kuei_jin_splat(user))
		return "Chi"
	return "vitae"

/proc/solo_campaign_count_cash(mob/living/carbon/human/user)
	var/total = 0
	if(!istype(user))
		return 0
	for(var/obj/item/stack/dollar/cash in user.get_all_contents())
		total += cash.amount
	var/datum/bank_account/account = user.account_id ? SSeconomy.bank_accounts_by_id["[user.account_id]"] : null
	if(account)
		total += account.account_balance
	return total

/proc/solo_campaign_charge(mob/living/carbon/human/user, amount, reason = "Solo campaign")
	if(!istype(user) || amount <= 0)
		return FALSE
	if(SSsingleplayer?.charge_patient(user, amount))
		var/datum/solo_campaign_record/record = solo_campaign_get(user)
		if(record)
			record.adjust_cash(-amount)
			SSsolo_campaign.save_record(record)
		return TRUE
	var/datum/solo_campaign_record/record = solo_campaign_get(user)
	if(record && record.cash >= amount)
		record.adjust_cash(-amount)
		SSsolo_campaign.save_record(record)
		return TRUE
	to_chat(user, span_warning("You need $[amount] for [reason]."))
	return FALSE

/proc/solo_campaign_is_key_gear(obj/item/gear)
	if(!istype(gear))
		return FALSE
	if(istype(gear, /obj/item/stack/dollar))
		return FALSE
	if(istype(gear, /obj/item/reagent_containers/blood))
		return TRUE
	if(istype(gear, /obj/item/gun) || istype(gear, /obj/item/melee) || istype(gear, /obj/item/knife))
		return TRUE
	if(istype(gear, /obj/item/clothing/suit) || istype(gear, /obj/item/clothing/head) || istype(gear, /obj/item/clothing/under))
		return TRUE
	if(istype(gear, /obj/item/storage/medkit) || istype(gear, /obj/item/vampire_stake))
		return TRUE
	if(istype(gear, /obj/item/key) || istype(gear, /obj/item/card/id))
		return FALSE
	return FALSE
