/mob/living/carbon/human/proc/night_contracts()
	set name = "Night Contracts"
	set category = "IC"
	set desc = "Open the solo contract board."

	if(!single_player_mode())
		to_chat(src, span_warning("Night contracts are only available in single-player mode."))
		return
	SSsingleplayer.open_contracts(src)

/mob/living/carbon/human/proc/night_contract_tracker()
	set name = "Track Night Work"
	set category = "IC"
	set desc = "Get directions for active contracts and uncleared strongholds."

	if(!single_player_mode())
		to_chat(src, span_warning("Tracking is only available in single-player mode."))
		return
	SSsingleplayer.announce_tracking(src)

/mob/living/carbon/human/proc/night_clinic_help()
	set name = "Night Clinic"
	set category = "IC"
	set desc = "Call up the solo night clinic services."

	if(!single_player_mode())
		to_chat(src, span_warning("The night clinic autodoc only runs in single-player mode."))
		return
	SSsingleplayer.clinic_service(src)
