/obj/structure/single_player_contract_board
	name = "night contract board"
	desc = "A rain-warped board of night work: bounties, raids, retrievals, and quiet jobs for people who cannot call the police."
	icon = 'icons/obj/machines/wallmounts.dmi'
	icon_state = "fire"
	anchored = TRUE
	density = FALSE

/obj/structure/single_player_contract_board/attack_hand(mob/living/user, list/modifiers)
	if(!single_player_mode())
		to_chat(user, span_notice("The board is empty. Night work only runs on a private single-player session."))
		return
	if(!ishuman(user))
		return
	SSsingleplayer.open_contracts(user)

/obj/structure/single_player_contract_board/examine(mob/user)
	. = ..()
	. += span_notice("Use it to pick up, track, and turn in solo contracts.")

/obj/structure/single_player_clinic
	name = "night clinic terminal"
	desc = "A battered autodoc and blood locker. In a quiet city it still answers to cash and desperation."
	icon = 'icons/obj/machines/sleeper.dmi'
	icon_state = "sleeper"
	anchored = TRUE
	density = TRUE

/obj/structure/single_player_clinic/attack_hand(mob/living/user, list/modifiers)
	if(!single_player_mode())
		to_chat(user, span_notice("The terminal is dark."))
		return
	if(!ishuman(user))
		return
	SSsingleplayer.clinic_service(user)

/obj/structure/single_player_clinic/examine(mob/user)
	. = ..()
	. += span_notice("Self-service care for solo nights: patch wounds, revive a fallen mortal, or buy emergency blood.")
