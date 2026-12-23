/mob/living/carbon/human/proc/city_night_status()
	set name = "City Status"
	set category = "IC"
	set desc = "Read district control, faction reputation, heat, and active city events."

	if(!city_night_mode())
		to_chat(src, span_warning("City Status only runs in single-player mode."))
		return
	var/datum/city_night_ui/ui = SScitynight.ui_by_user[src]
	if(!ui)
		ui = new(src)
		SScitynight.ui_by_user[src] = ui
	ui.show()

/mob/living/carbon/human/proc/city_night_claim()
	set name = "Claim Turf"
	set category = "IC"
	set desc = "Claim the district you are standing in for your sworn faction."

	if(!city_night_mode())
		to_chat(src, span_warning("Turf claims only run in single-player mode."))
		return
	SScitynight.claim_turf(src)

/mob/living/carbon/human/proc/city_night_tribute()
	set name = "Collect Tribute"
	set category = "IC"
	set desc = "Collect tribute from the district you are standing in."

	if(!city_night_mode())
		to_chat(src, span_warning("Tribute only runs in single-player mode."))
		return
	SScitynight.collect_tribute(src)

/mob/living/carbon/human/proc/city_night_intimidate()
	set name = "Intimidate Block"
	set category = "IC"
	set desc = "Lean on the district you are standing in to shift influence."

	if(!city_night_mode())
		to_chat(src, span_warning("Block intimidation only runs in single-player mode."))
		return
	SScitynight.intimidate_district(src)

/mob/living/carbon/human/Login()
	. = ..()
	if(city_night_mode())
		add_verb(src, /mob/living/carbon/human/proc/city_night_status)
		add_verb(src, /mob/living/carbon/human/proc/city_night_claim)
		add_verb(src, /mob/living/carbon/human/proc/city_night_tribute)
		add_verb(src, /mob/living/carbon/human/proc/city_night_intimidate)
		to_chat(src, span_notice("City Status, Claim Turf, Collect Tribute, and Intimidate Block are on the IC tab."))
