/// Enables the local single-player ruleset. Leave this off for normal multiplayer.
/datum/config_entry/flag/single_player
	default = FALSE

/// Lobby countdown used only while single-player mode is enabled.
/datum/config_entry/number/single_player_lobby_countdown
	default = 45
	min_val = 5
	integer = TRUE

/// Roaming squads, random city ambushes, invasion events, and haven raids. Off by default.
/datum/config_entry/flag/single_player_random_attacks
	default = FALSE

/// Heat-driven crackdowns, purges, and manhunts. Off by default in solo play.
/datum/config_entry/flag/single_player_heat_crackdowns
	default = FALSE
