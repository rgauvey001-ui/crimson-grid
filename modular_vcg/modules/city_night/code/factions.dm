/datum/city_night_faction
	var/id
	var/name
	var/desc
	var/starting_rep = 0
	var/tribute_mod = 1
	var/hostile_to_kindred = FALSE
	var/list/rivals = list()
	var/patrol_weapon = /obj/item/knife/vamp
	var/patrol_backup = /obj/item/melee/baseball_bat/vamp
	var/list/bark_lines = list("This block is spoken for.")

/datum/city_night_faction/proc/setup(faction_id)
	id = faction_id
	switch(faction_id)
		if(CITY_NIGHT_FACTION_CAMARILLA)
			name = "Camarilla"
			desc = "The Ivory Tower keeps the Financial District, Union Square, and the polite streets of Pacific Heights."
			starting_rep = 5
			tribute_mod = 1.3
			rivals = list(CITY_NIGHT_FACTION_ANARCHS, CITY_NIGHT_FACTION_SABBAT, CITY_NIGHT_FACTION_KUEI_JIN)
			patrol_weapon = /obj/item/gun/ballistic/automatic/pistol/darkpack/m1911
			bark_lines = list("The Prince's peace holds here.", "Keep the Masquerade, or keep walking.", "This domain is accounted for.")
		if(CITY_NIGHT_FACTION_ANARCHS)
			name = "Anarchs"
			desc = "Free nights, cheap bars, and a long memory. They hold the Wharf and argue over North Beach."
			starting_rep = 10
			tribute_mod = 0.9
			rivals = list(CITY_NIGHT_FACTION_CAMARILLA, CITY_NIGHT_FACTION_SABBAT)
			patrol_weapon = /obj/item/gun/ballistic/revolver/darkpack/snub
			bark_lines = list("No princes on this block.", "You pay the street, not the Tower.", "Anarch ground. Act like it.")
		if(CITY_NIGHT_FACTION_SABBAT)
			name = "Sabbat"
			desc = "Packs nest in the industrial cuts and treat the Masquerade like a joke with teeth."
			starting_rep = -25
			tribute_mod = 0.7
			hostile_to_kindred = FALSE
			rivals = list(CITY_NIGHT_FACTION_CAMARILLA, CITY_NIGHT_FACTION_ANARCHS, CITY_NIGHT_FACTION_HUNTERS)
			patrol_weapon = /obj/item/melee/baseball_bat/vamp
			bark_lines = list("The night belongs to the pack.", "Sects are cages.", "Bleed or join.")
		if(CITY_NIGHT_FACTION_KUEI_JIN)
			name = "Triads / Kuei-Jin"
			desc = "Counting rooms, family names, and older hungers under Chinatown neon."
			starting_rep = 0
			tribute_mod = 1.2
			rivals = list(CITY_NIGHT_FACTION_CAMARILLA, CITY_NIGHT_FACTION_GANGS, CITY_NIGHT_FACTION_PENTEX)
			patrol_weapon = /obj/item/gun/ballistic/automatic/pistol/darkpack/m1911
			bark_lines = list("This street has a family.", "Outsiders pay twice.", "The Middle Kingdom watches.")
		if(CITY_NIGHT_FACTION_HUNTERS)
			name = "Hunters"
			desc = "Cells, stakes, and cheap crosses. They watch Pacific Heights and the quiet churches."
			starting_rep = -20
			tribute_mod = 0.6
			hostile_to_kindred = TRUE
			rivals = list(CITY_NIGHT_FACTION_SABBAT, CITY_NIGHT_FACTION_CAMARILLA, CITY_NIGHT_FACTION_KUEI_JIN)
			patrol_weapon = /obj/item/gun/ballistic/automatic/darkpack/ar15
			patrol_backup = /obj/item/vampire_stake
			bark_lines = list("Stake first.", "We've been counting your kind.", "Keep your teeth in.")
		if(CITY_NIGHT_FACTION_GAROU)
			name = "Garou"
			desc = "The Park and the forest outskirts belong to things that do not file paperwork."
			starting_rep = -10
			tribute_mod = 0.5
			hostile_to_kindred = TRUE
			rivals = list(CITY_NIGHT_FACTION_PENTEX, CITY_NIGHT_FACTION_SABBAT)
			patrol_weapon = /obj/item/knife/vamp
			bark_lines = list("Wyrm-stink.", "This green is not yours.", "Leave the trees.")
		if(CITY_NIGHT_FACTION_SFPD)
			name = "SFPD"
			desc = "Night beats, radios, and a city that still pretends the law is simple."
			starting_rep = 0
			tribute_mod = 0.4
			rivals = list(CITY_NIGHT_FACTION_GANGS, CITY_NIGHT_FACTION_SABBAT)
			patrol_weapon = /obj/item/gun/ballistic/revolver/darkpack/magnum
			patrol_backup = /obj/item/melee/baton/vamp
			bark_lines = list("Move along.", "Hands where I can see them.", "Night watch. Keep it quiet.")
		if(CITY_NIGHT_FACTION_GANGS)
			name = "Street gangs"
			desc = "Tenderloin crews, collectors, and corners that change hands in a night."
			starting_rep = -5
			tribute_mod = 1
			rivals = list(CITY_NIGHT_FACTION_SFPD, CITY_NIGHT_FACTION_KUEI_JIN, CITY_NIGHT_FACTION_ANARCHS)
			patrol_weapon = /obj/item/gun/ballistic/revolver/darkpack/snub
			bark_lines = list("Wrong street, tourist.", "Pay the block.", "You lost?")
		if(CITY_NIGHT_FACTION_PENTEX)
			name = "Pentex"
			desc = "Contractors, night sites, and money that smells like bleach and ozone."
			starting_rep = -15
			tribute_mod = 1.4
			rivals = list(CITY_NIGHT_FACTION_GAROU, CITY_NIGHT_FACTION_HUNTERS)
			patrol_weapon = /obj/item/gun/ballistic/automatic/darkpack/ar15
			patrol_backup = /obj/item/melee/baton/vamp
			bark_lines = list("Site's restricted.", "Walk away.", "You are not on the list.")
		else
			name = "Independent"
			desc = "No flag. No tribute. No friends you did not buy."
			starting_rep = 0
			rivals = list()
