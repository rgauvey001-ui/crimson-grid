/datum/discipline/mage/spirit
	name = "Spirit"
	desc = {"The Sphere of the otherworld and the Gauntlet.
● Spirit Sight: see hidden and ghostly patterns
●● Gauntlet Sense: read the local Gauntlet
●●● Step Sideways: thin yourself toward the Umbra"}
	id = SPHERE_SPIRIT
	icon_state = "obfuscate"
	power_type = /datum/discipline_power/mage/spirit
	sphere_id = SPHERE_SPIRIT

/datum/discipline_power/mage/spirit
	sphere_id = SPHERE_SPIRIT

/datum/discipline_power/mage/spirit/spirit_sight
	name = "Spirit Sight"
	desc = "See ghosts and hidden patterns for a short time."
	level = 1
	vitae_cost = 1
	toggled = TRUE
	duration_length = 20 SECONDS
	cooldown_length = 15 SECONDS

/datum/discipline_power/mage/spirit/spirit_sight/activate()
	. = ..()
	ADD_TRAIT(owner, TRAIT_SIXTHSENSE, MAGE_TRAIT)
	to_chat(owner, span_notice("The Gauntlet thins. Hidden things press closer."))

/datum/discipline_power/mage/spirit/spirit_sight/deactivate()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_SIXTHSENSE, MAGE_TRAIT)

/datum/discipline_power/mage/spirit/gauntlet_sense
	name = "Gauntlet Sense"
	desc = "Read how thick the Gauntlet is where you stand."
	level = 2
	vitae_cost = 1
	cooldown_length = 8 SECONDS

/datum/discipline_power/mage/spirit/gauntlet_sense/activate()
	. = ..()
	to_chat(owner, span_notice("The local Gauntlet feels like a rating of [owner.get_gauntlet_rating()]."))
	for(var/mob/dead/observer/ghost in range(7, owner))
		to_chat(owner, span_notice("A shade lingers nearby: [ghost.name]."))

/datum/discipline_power/mage/spirit/step_sideways
	name = "Step Sideways"
	desc = "Thin your pattern so living eyes slide off you for a short time."
	level = 3
	vitae_cost = 2
	vulgar = TRUE
	toggled = TRUE
	duration_length = 12 SECONDS
	cooldown_length = 25 SECONDS
	violates_masquerade = TRUE

/datum/discipline_power/mage/spirit/step_sideways/activate()
	. = ..()
	ADD_TRAIT(owner, TRAIT_OBFUSCATED, MAGE_TRAIT)
	ADD_TRAIT(owner, TRAIT_SIXTHSENSE, MAGE_TRAIT)
	to_chat(owner, span_notice("You step half a pace sideways. The world looks thinner."))

/datum/discipline_power/mage/spirit/step_sideways/deactivate()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_OBFUSCATED, MAGE_TRAIT)
	REMOVE_TRAIT(owner, TRAIT_SIXTHSENSE, MAGE_TRAIT)
	to_chat(owner, span_warning("You settle fully back into the material world."))
