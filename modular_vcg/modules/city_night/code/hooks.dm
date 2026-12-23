/mob/living/carbon/human/npc/Initialize(mapload)
	. = ..()
	if(city_night_mode())
		SScitynight?.register_npc(src)

/mob/living/carbon/human/npc/examine(mob/user)
	. = ..()
	if(!city_night_mode() || !SScitynight)
		return
	var/datum/city_night_memory/memory = SScitynight.get_memory(src)
	if(memory)
		. += span_info(memory.mood_line())
		if(memory.bond_stage)
			. += span_notice("Blood bond: stage [memory.bond_stage]/3.")

/mob/living/carbon/human/npc/single_player_contact/talk_to(mob/living/carbon/human/visitor)
	if(city_night_mode() && SScitynight)
		SScitynight.talk_memory(visitor, src)
		var/datum/city_night_memory/memory = SScitynight.get_memory(src)
		if(memory.disposition <= -50 && memory.bond_stage < CITY_NIGHT_BOND_SECOND)
			realistic_say("We're done. I remember.")
			return
		if(memory.bond_stage >= CITY_NIGHT_BOND_SECOND)
			bribed = TRUE
	return ..()

/mob/living/carbon/human/npc/single_player_contact/buy_lead(mob/living/carbon/human/visitor)
	if(city_night_mode() && SScitynight)
		var/datum/city_night_district/district = SScitynight.get_district_at(src)
		if(district && SScitynight.get_faction_reputation(visitor, district.controlling_faction) <= CITY_NIGHT_REP_HOSTILE)
			realistic_say("Not for you. This block already picked a side.")
			return
		var/cost_mod = SScitynight.price_multiplier(visitor, src)
		if(persona && cost_mod != 1)
			var/old_cost = persona.lead_cost
			persona.lead_cost = max(10, round(old_cost * cost_mod))
			. = ..()
			persona.lead_cost = old_cost
			return
	return ..()

/datum/controller/subsystem/masquerade/masquerade_breach(atom/source, mob/living/player_breacher)
	. = ..()
	if(city_night_mode())
		SScitynight?.on_masquerade_breach(player_breacher)

/datum/reagent/blood/vitae/expose_mob(mob/living/exposed_mob, methods, reac_volume, show_message, touch_protection)
	. = ..()
	if(!city_night_mode() || !(methods & INGEST) || !isnpc(exposed_mob))
		return
	var/datum/weakref/donor_ref = data["donor"]
	var/mob/living/carbon/human/donor = donor_ref?.resolve()
	var/mob/living/carbon/human/npc/drinker = exposed_mob
	if(donor && istype(drinker))
		SScitynight?.on_vitae_drunk(drinker, donor)

/mob/living/carbon/human/drinksomeblood(mob/living/drunk_from, first_drink = FALSE)
	var/before_pool = drunk_from?.bloodpool
	. = ..()
	if(!city_night_mode() || !isnpc(drunk_from))
		return
	if(drunk_from.bloodpool < before_pool)
		SScitynight?.on_fed_on(src, drunk_from)

/datum/single_player_contract/complete_for(mob/living/carbon/human/hunter)
	. = ..()
	if(. && city_night_mode())
		SScitynight?.on_night_contract_complete(hunter, src)

/datum/single_player_stronghold/announce_clear()
	. = ..()
	if(city_night_mode() && cleared)
		SScitynight?.on_stronghold_cleared(src)

