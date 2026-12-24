/// Returns TRUE when the single-player config toggle is enabled.
/proc/single_player_mode()
	return CONFIG_GET(flag/single_player)

/// TRUE when solo nights may spawn unsolicited attack squads, roaming threats, and raids.
/proc/single_player_random_attacks()
	return single_player_mode() && CONFIG_GET(flag/single_player_random_attacks)

/// TRUE when solo heat may spawn crackdown, purge, or manhunt squads.
/proc/single_player_heat_crackdowns()
	return single_player_mode() && CONFIG_GET(flag/single_player_heat_crackdowns)

/// Pays a living human in cash and, if they have an account, a matching bank deposit note.
/proc/single_player_pay(mob/living/carbon/human/recipient, amount, reason = "Night contract")
	if(!istype(recipient) || amount <= 0)
		return FALSE
	var/obj/item/stack/dollar/cash = new(get_turf(recipient), amount)
	if(!recipient.put_in_hands(cash))
		cash.forceMove(get_turf(recipient))
	var/datum/bank_account/account = recipient.account_id ? SSeconomy.bank_accounts_by_id["[recipient.account_id]"] : null
	if(account)
		account.adjust_money(round(amount * 0.25), reason)
	return TRUE

/// Gives an item to a human, dropping it at their feet if their hands are full.
/proc/single_player_give_item(mob/living/carbon/human/recipient, obj/item/prize)
	if(!istype(recipient) || !prize)
		return FALSE
	if(!recipient.put_in_hands(prize))
		prize.forceMove(get_turf(recipient))
	return TRUE

/// Finds a walkable open turf inside one of the given area types, optionally far from a point.
/proc/single_player_find_turf(list/area_types, atom/away_from, min_distance = 0)
	var/list/candidates = list()
	for(var/area_type in area_types)
		for(var/area/city_area as anything in GLOB.areas)
			if(!istype(city_area, area_type))
				continue
			for(var/turf/open/candidate as anything in city_area)
				if(!isopenturf(candidate) || candidate.density)
					continue
				var/blocked = FALSE
				for(var/obj/structure/blocker in candidate)
					if(blocker.density)
						blocked = TRUE
						break
				if(blocked)
					continue
				if(away_from && get_dist(candidate, away_from) < min_distance)
					continue
				candidates += candidate
				if(length(candidates) >= 80)
					break
			if(length(candidates) >= 80)
				break
		if(length(candidates) >= 80)
			break
	if(!length(candidates))
		return null
	return pick(candidates)

/// Returns a nearby open turf around an origin, or the origin itself.
/proc/single_player_nearby_turf(atom/origin, radius = 2)
	var/turf/center = get_turf(origin)
	if(!center)
		return null
	var/list/options = list()
	for(var/turf/open/candidate in range(radius, center))
		if(candidate.density)
			continue
		options += candidate
	if(!length(options))
		return center
	return pick(options)

/// Builds a short direction string from one atom to another.
/proc/single_player_direction_hint(atom/from_atom, atom/to_atom)
	if(!from_atom || !to_atom)
		return "unknown"
	var/turf/from_turf = get_turf(from_atom)
	var/turf/to_turf = get_turf(to_atom)
	if(!from_turf || !to_turf)
		return "unknown"
	if(from_turf.z != to_turf.z)
		return "another level of the city"
	var/distance = get_dist(from_turf, to_turf)
	var/direction = dir2text(get_dir(from_turf, to_turf))
	if(!direction)
		direction = "here"
	return "[direction], about [distance] paces, near [get_area_name(to_turf, TRUE)] ([to_turf.x], [to_turf.y])"
