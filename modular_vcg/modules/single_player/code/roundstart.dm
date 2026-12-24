/// Darkpack events normally sit behind multiplayer population gates. Solo nights still need the city to move.
/datum/round_event_control/darkpack/can_spawn_event(players_amt, allow_magic)
	if(single_player_mode())
		if(!single_player_random_attacks() && (category == EVENT_CATEGORY_INVASION || typepath == /datum/round_event/szlachta || typepath == /datum/round_event/graveyard))
			return FALSE
		players_amt = max(players_amt, min_players)
	return ..()
