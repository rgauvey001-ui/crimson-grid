/mob/living/carbon/human/proc/fog_ledger()
	set name = "Fog Ledger"
	set category = "IC"
	set desc = "Open the single-player story journal."

	if(!single_player_mode())
		to_chat(src, span_warning("The Fog Ledger only opens in single-player mode."))
		return
	SSnightcampaign.open_journal(src)

/mob/living/carbon/human/proc/track_fog_ledger()
	set name = "Track Fog Ledger"
	set category = "IC"
	set desc = "Get directions for the current story objective."

	if(!single_player_mode())
		to_chat(src, span_warning("Story tracking is only available in single-player mode."))
		return
	SSnightcampaign.announce_tracking(src)
