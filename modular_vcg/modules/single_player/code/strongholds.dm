/datum/single_player_stronghold
	var/id
	var/name
	var/faction_label
	var/turf/center
	var/list/guards = list()
	var/mob/living/leader
	var/obj/structure/closet/crate/single_player_cache/cache
	var/cleared = FALSE
	var/reward_cash = 250

/datum/single_player_stronghold/proc/is_cleared()
	if(cleared)
		return TRUE
	if(leader && !QDELETED(leader) && leader.stat != DEAD)
		return FALSE
	for(var/mob/living/guard as anything in guards)
		if(guard && !QDELETED(guard) && guard.stat != DEAD)
			return FALSE
	cleared = TRUE
	if(cache)
		cache.unlocked = TRUE
		cache.desc = "The stronghold cache is unsealed. Open it and take what the crew left behind."
	return TRUE

/datum/single_player_stronghold/proc/announce_clear()
	if(!is_cleared())
		return
	for(var/mob/living/player as anything in GLOB.player_list)
		to_chat(player, span_greenannounce("[name] has been cleared. The cache at [single_player_direction_hint(player, cache)] is open."))
	SSnightcampaign?.on_stronghold_cleared(src)

/obj/structure/closet/crate/single_player_cache
	name = "stronghold cache"
	desc = "A sealed crate. Break the crew holding this ground before it will open."
	var/unlocked = FALSE
	var/datum/single_player_stronghold/hold

/obj/structure/closet/crate/single_player_cache/attack_hand(mob/living/user, list/modifiers)
	if(!unlocked)
		to_chat(user, span_warning("The cache is locked down. Kill the leader and remaining guards first."))
		return
	return ..()

/obj/structure/closet/crate/single_player_cache/attack_hand_secondary(mob/living/user, list/modifiers)
	if(!unlocked)
		to_chat(user, span_warning("The cache is locked down. Kill the leader and remaining guards first."))
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	return ..()

/obj/structure/closet/crate/single_player_cache/proc/fill_loot(list/extra_items)
	for(var/item_path in extra_items)
		new item_path(src)
	new /obj/item/stack/dollar(src, rand(80, 180))
	new /obj/item/reagent_containers/blood(src)
	new /obj/item/storage/medkit/darkpack/standard(src)

/obj/item/single_player_intel
	name = "coded intel packet"
	desc = "A wax-sealed packet of names, drop sites, and Masquerade problems. The Night Fixer will pay for this."
	icon = 'icons/obj/service/bureaucracy.dmi'
	icon_state = "paper"
	w_class = WEIGHT_CLASS_TINY

/obj/item/single_player_package
	name = "fixer package"
	desc = "A discreet parcel. Deliver it without opening it."
	icon = 'icons/obj/storage/wrapping.dmi'
	icon_state = "deliverycrate"
	w_class = WEIGHT_CLASS_SMALL

/obj/effect/landmark/single_player_drop
	name = "dead drop"
	icon = 'icons/effects/landmarks_static.dmi'
	icon_state = "x"
	invisibility = INVISIBILITY_OBSERVER
	anchored = TRUE
	density = FALSE
