/// Darkpack events normally sit behind multiplayer population gates. Solo nights still need the city to move.
/datum/round_event_control/darkpack/can_spawn_event(players_amt, allow_magic)
	if(single_player_mode())
		players_amt = max(players_amt, min_players)
	return ..()
