/// Persist Night Contract payouts, reputation, XP, and completion flags.
/datum/single_player_contract/complete_for(mob/living/carbon/human/hunter)
	var/bonus = 1
	if(solo_campaign_enabled())
		var/datum/solo_campaign_record/record = solo_campaign_get(hunter)
		if(record)
			bonus = record.contract_pay_bonus()
	var/paid_cash = round(reward_cash * bonus)
	var/old_cash = reward_cash
	reward_cash = paid_cash
	. = ..()
	reward_cash = old_cash
	if(!.)
		return
	if(!solo_campaign_enabled())
		return
	var/datum/solo_campaign_record/record = solo_campaign_get(hunter)
	if(!record)
		return
	record.adjust_cash(paid_cash)
	record.adjust_reputation(SOLO_CAMPAIGN_FACTION_FIXER, reward_reputation)
	record.adjust_reputation(SOLO_CAMPAIGN_FACTION_STREET, 1)
	record.add_xp(12 + reward_reputation * 6, title)
	if(!(title in record.completed_contracts))
		record.completed_contracts += title
	record.set_flag("last_contract", title)
	record.set_flag("contracts_completed_count", length(record.completed_contracts))
	SEND_SIGNAL(record, COMSIG_SOLO_CAMPAIGN_CONTRACT_COMPLETED, title, paid_cash, reward_reputation)
	SEND_SIGNAL(SSdcs, COMSIG_SOLO_CAMPAIGN_CONTRACT_COMPLETED, hunter, title, paid_cash, reward_reputation)
	SSsolo_campaign.save_record(record, TRUE)

/datum/controller/subsystem/singleplayer/get_reputation(mob/living/carbon/human/user)
	if(solo_campaign_enabled())
		var/datum/solo_campaign_record/record = solo_campaign_get(user)
		if(record)
			return record.get_reputation(SOLO_CAMPAIGN_FACTION_FIXER)
	return ..()

/datum/controller/subsystem/singleplayer/adjust_reputation(mob/living/carbon/human/user, amount)
	. = ..()
	if(!solo_campaign_enabled() || !user)
		return
	var/datum/solo_campaign_record/record = solo_campaign_get(user)
	if(!record)
		return
	record.reputation[SOLO_CAMPAIGN_FACTION_FIXER] = SSsingleplayer.reputation[user.ckey] || 0
	record.mark_dirty()
	SSsolo_campaign.save_record(record)

/// In solo campaign, NPC ghouling creates a retainer instead of a ghost poll.
/mob/living/carbon/human/npc/ghoulificate(mob/owner)
	if(solo_campaign_enabled() && ishuman(owner))
		if(SSsolo_campaign?.try_recruit_ghoul(owner, src, TRUE))
			return TRUE
	return ..()

/mob/living/carbon/human/drinksomeblood(mob/living/drunk_from, first_drink = FALSE)
	. = ..()
	if(solo_campaign_enabled())
		SSsolo_campaign?.on_fed_from(src, drunk_from)

/mob/living/carbon/human/Login()
	. = ..()
	if(solo_campaign_enabled())
		SSsolo_campaign?.on_player_ready(src)

/mob/living/carbon/human/Logout()
	if(solo_campaign_enabled())
		SSsolo_campaign?.on_player_logout(src)
	return ..()
