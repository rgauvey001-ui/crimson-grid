/obj/item/night_campaign_page
	name = "rain-warped ledger page"
	desc = "A page torn from the Fog Ledger. Names, drop sites, and a seal pressed in old wax."
	icon = 'icons/obj/service/bureaucracy.dmi'
	icon_state = "paper"
	w_class = WEIGHT_CLASS_TINY
	var/page_id = "first"

/obj/item/night_campaign_page/examine(mob/user)
	. = ..()
	. += span_notice("The ink has run, but not enough. Somebody wanted this city readable.")

/obj/item/night_campaign_seal
	name = "cracked jade seal"
	desc = "A court seal from the New Promise Mandarinate. Whoever holds it can open doors that Kindred pretend do not exist."
	icon = 'icons/obj/service/bureaucracy.dmi'
	icon_state = "paper"
	w_class = WEIGHT_CLASS_TINY

/obj/item/night_campaign_accountant_book
	name = "Pale Accountant's book"
	desc = "Silas Venn's private ledger. Pentex invoices, hunter stipends, and Sabbat tithes share the same neat columns."
	icon = 'icons/obj/service/bureaucracy.dmi'
	icon_state = "book"
	w_class = WEIGHT_CLASS_SMALL

/obj/effect/landmark/night_campaign_drop
	name = "fog ledger drop"
	icon = 'icons/effects/landmarks_static.dmi'
	icon_state = "x"
	invisibility = INVISIBILITY_OBSERVER
	anchored = TRUE
	density = FALSE
