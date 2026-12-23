/mob/living/carbon/human/proc/solo_campaign_ledger()
	set name = "Campaign Ledger"
	set category = "IC"
	set desc = "Open the persistent solo campaign ledger."

	if(!solo_campaign_enabled())
		to_chat(src, span_warning("The campaign ledger only exists in single-player mode."))
		return
	SSsolo_campaign.open_ledger(src)

/mob/living/carbon/human/proc/solo_campaign_haven_rest()
	set name = "Haven Rest"
	set category = "IC"
	set desc = "Rest in an owned haven if you are close enough."

	if(!solo_campaign_enabled())
		to_chat(src, span_warning("Havens only answer in single-player mode."))
		return
	var/datum/solo_campaign_haven/haven = SSsolo_campaign.get_primary_haven(src)
	if(!haven)
		to_chat(src, span_warning("You have not claimed a haven."))
		return
	if(get_dist(src, haven.center) > 4)
		to_chat(src, span_warning("[haven.site_name] is [single_player_direction_hint(src, haven.center)]."))
		return
	SSsolo_campaign.rest_in_haven(src, haven, istype(loc, /obj/structure/closet/crate/coffin))

/mob/living/carbon/human/proc/solo_campaign_wipe_verb()
	set name = "Wipe Solo Campaign"
	set category = "IC"
	set desc = "Erase persistent solo campaign progress for this character slot."

	if(!solo_campaign_enabled())
		to_chat(src, span_warning("There is no solo campaign to wipe."))
		return
	var/slot = solo_campaign_slot_for(src)
	var/confirm = tgui_alert(src, "Wipe the persistent campaign for [ckey], slot [slot]? Havens, ghouls, herd, XP, cash, and flags will be gone.", "Wipe Campaign", list("Wipe", "Cancel"))
	if(confirm != "Wipe")
		return
	solo_campaign_wipe(ckey, slot)
	to_chat(src, span_danger("Campaign wiped. The next ledger open starts a new night history."))
	SSsolo_campaign.on_player_ready(src)
