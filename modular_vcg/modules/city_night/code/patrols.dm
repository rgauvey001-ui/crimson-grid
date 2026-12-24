/mob/living/carbon/human/npc/city_night_patrol
	staying = FALSE
	aggressive = TRUE
	hostile = TRUE
	var/faction_id
	var/district_id
	var/bark_line = "This block is claimed."
	COOLDOWN_DECLARE(patrol_bark)

/mob/living/carbon/human/npc/city_night_patrol/Initialize(mapload, spawn_faction, spawn_district)
	. = ..()
	faction_id = spawn_faction || CITY_NIGHT_FACTION_GANGS
	district_id = spawn_district || CITY_NIGHT_DISTRICT_GHETTO
	var/datum/city_night_faction/faction = SScitynight?.get_faction(faction_id)
	if(faction)
		my_weapon_type = faction.patrol_weapon
		my_backup_weapon_type = faction.patrol_backup
		bark_line = pick(faction.bark_lines)
		name = "[faction.name] runner"
		real_name = name
	AssignSocialRole(faction_id == CITY_NIGHT_FACTION_SFPD ? /datum/socialrole/police : /datum/socialrole/bandit)
	SScitynight?.register_patrol(src)

/mob/living/carbon/human/npc/city_night_patrol/Destroy()
	SScitynight?.unregister_patrol(src)
	return ..()

/mob/living/carbon/human/npc/city_night_patrol/examine(mob/user)
	. = ..()
	if(!city_night_mode())
		return
	. += span_warning("[city_night_faction_name(faction_id)] patrol. [bark_line]")
	if(ishuman(user))
		var/rep = SScitynight.get_faction_reputation(user, faction_id)
		. += span_info("They regard you as [city_night_rep_label(rep)].")

/mob/living/carbon/human/npc/city_night_patrol/Life(seconds_per_tick, times_fired)
	. = ..()
	if(!city_night_mode() || IS_UNCONSCIOUS_OR_CRIT(src))
		return
	for(var/mob/living/carbon/human/npc/city_night_patrol/rival in oviewers(6, src))
		if(rival == src || rival.stat == DEAD || rival.faction_id == faction_id)
			continue
		var/datum/city_night_faction/mine = SScitynight.get_faction(faction_id)
		if(mine && (rival.faction_id in mine.rivals))
			if(prob(35))
				rival.apply_damage(rand(6, 14), BRUTE)
				visible_message(span_danger("[src] clashes with [rival]!"))
			break
	for(var/mob/living/carbon/human/prey in oviewers(6, src))
		if(!prey.client || prey.stat == DEAD)
			continue
		if(SScitynight.patrol_should_ignore(src, prey))
			continue
		if(COOLDOWN_FINISHED(src, patrol_bark) && prob(25))
			COOLDOWN_START(src, patrol_bark, 20 SECONDS)
			realistic_say(bark_line)
		if(single_player_heat_crackdowns() && SScitynight.patrol_is_hostile_to(src, prey))
			Aggro(prey, FALSE)
		break

/mob/living/carbon/human/npc/city_night_patrol/death(gibbed)
	. = ..()
	if(city_night_mode())
		SScitynight.on_patrol_killed(src)

/mob/living/carbon/human/npc/city_night_investigator
	name = "plainclothes investigator"
	real_name = "plainclothes investigator"
	staying = FALSE
	aggressive = TRUE
	hostile = TRUE
	my_weapon_type = /obj/item/gun/ballistic/automatic/pistol/darkpack/m1911

/mob/living/carbon/human/npc/city_night_investigator/Initialize(mapload)
	. = ..()
	AssignSocialRole(/datum/socialrole/police)
	name = pick("Inspector Hale", "Detective Cho", "Sgt. Ruiz", "Investigator Pell")
	real_name = name

/mob/living/carbon/human/npc/city_night_investigator/Life(seconds_per_tick, times_fired)
	. = ..()
	if(!city_night_mode() || IS_UNCONSCIOUS_OR_CRIT(src))
		return
	for(var/mob/living/carbon/human/prey in oviewers(7, src))
		if(!prey.client)
			continue
		if(single_player_heat_crackdowns() && SScitynight.get_heat(prey) >= CITY_NIGHT_HEAT_CRACKDOWN)
			realistic_say("We've had calls. You match a description.")
			Aggro(prey, FALSE)
		break

/mob/living/carbon/human/npc/city_night_warparty
	staying = FALSE
	aggressive = TRUE
	hostile = TRUE
	my_weapon_type = /obj/item/melee/baseball_bat/vamp
	my_backup_weapon_type = /obj/item/knife/vamp

/mob/living/carbon/human/npc/city_night_warparty/Initialize(mapload)
	. = ..()
	AssignSocialRole(/datum/socialrole/bandit)
	name = pick("Sabbat shovelhead", "pack runner", "war-party ghoul")
	real_name = name

/mob/living/carbon/human/npc/city_night_warparty/Life(seconds_per_tick, times_fired)
	. = ..()
	if(!city_night_mode() || IS_UNCONSCIOUS_OR_CRIT(src))
		return
	for(var/mob/living/carbon/human/prey in oviewers(7, src))
		if(prey.client && prey.stat != DEAD)
			Aggro(prey, FALSE)
			break
