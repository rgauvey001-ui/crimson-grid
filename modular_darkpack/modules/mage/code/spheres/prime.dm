/datum/discipline/mage/prime
	name = "Prime"
	desc = {"The Sphere of Quintessence and raw magick.
● Prime Sense: see Nodes, Tass, and Resonance
●● Channel Quintessence: draw wonder into the Avatar
●●● Countermagic: thin Paradox and opposing workings"}
	id = SPHERE_PRIME
	icon_state = "presence"
	power_type = /datum/discipline_power/mage/prime
	sphere_id = SPHERE_PRIME

/datum/discipline_power/mage/prime
	sphere_id = SPHERE_PRIME

/datum/discipline_power/mage/prime/prime_sense
	name = "Prime Sense"
	desc = "See Nodes, Tass, and the Resonance of nearby Mages."
	level = 1
	vitae_cost = 0
	cooldown_length = 8 SECONDS

/datum/discipline_power/mage/prime/prime_sense/activate()
	. = ..()
	var/found = FALSE
	for(var/obj/structure/mage_node/node in range(8, owner))
		to_chat(owner, span_notice("[node] shines with [node.quintessence_left] Quintessence."))
		found = TRUE
	for(var/obj/item/mage_tass/tass in range(8, owner))
		to_chat(owner, span_notice("[tass] holds solidified Quintessence."))
		found = TRUE
	for(var/mob/living/nearby in range(6, owner))
		var/datum/splat/mage/other = get_mage_splat(nearby)
		if(!other || nearby == owner)
			continue
		to_chat(owner, span_notice("[nearby] carries [other.resonance] Resonance and a [other.avatar_essence] Avatar."))
		found = TRUE
	if(!found)
		to_chat(owner, span_notice("Prime is quiet here."))

/datum/discipline_power/mage/prime/channel
	name = "Channel Quintessence"
	desc = "Draw Quintessence from a nearby Node, Tass, or your own meditation."
	level = 2
	vitae_cost = 0
	cooldown_length = 20 SECONDS

/datum/discipline_power/mage/prime/channel/activate()
	. = ..()
	var/datum/splat/mage/mage = get_mage_splat(owner)
	var/obj/item/mage_tass/tass = locate() in owner.held_items
	if(tass)
		tass.attack_self(owner)
		return
	var/obj/structure/mage_node/node = locate() in range(2, owner)
	if(node)
		mage.regain_from_node(node)
		return
	mage.adjust_quintessence(mage.has_focus() ? 2 : 1)
	to_chat(owner, span_nicegreen("You channel a thin stream of Quintessence. [mage.quintessence]/[mage.max_quintessence]."))

/datum/discipline_power/mage/prime/countermagic
	name = "Countermagic"
	desc = "Spend Prime to thin your Paradox and shrug off a hostile working."
	level = 3
	vitae_cost = 2
	cooldown_length = 20 SECONDS

/datum/discipline_power/mage/prime/countermagic/activate()
	. = ..()
	var/datum/splat/mage/mage = get_mage_splat(owner)
	mage.adjust_paradox(-2)
	owner.adjust_stamina_loss(-20)
	to_chat(owner, span_nicegreen("You weave a counter-pattern. Paradox [mage.paradox]/[MAGE_MAX_PARADOX]."))
