/// Enables the local single-player ruleset. Leave this off for normal multiplayer.
/datum/config_entry/flag/single_player
	default = FALSE

/// Lobby countdown used only while single-player mode is enabled.
/datum/config_entry/number/single_player_lobby_countdown
	default = 45
	min_val = 5
	integer = TRUE
