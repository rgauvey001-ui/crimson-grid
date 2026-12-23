/datum/discipline/kuei_jin/flesh_shintai
	name = "Flesh Shintai"
	desc = {"Treat the stolen body as clay.
● Long-Neck: stretch limb and reach
●● Detach Limb: strike from a grotesque distance
●●● Lotus Cloud: exhale a sweet, ruinous fog"}
	id = DISCIPLINE_FLESH_SHINTAI
	icon_state = "vicissitude"
	power_type = /datum/discipline_power/kuei_jin/flesh_shintai
	selectable = TRUE

/datum/discipline_power/kuei_jin/flesh_shintai
	chi_aspect = CHI_ASPECT_YANG
	activate_sound = 'modular_darkpack/modules/powers/sounds/vicissitude.ogg'
	deactivate_sound = 'modular_darkpack/modules/deprecated/sounds/protean_deactivate.ogg'

/datum/discipline_power/kuei_jin/flesh_shintai/long_neck
	name = "Long-Neck"
	desc = "Stretch muscle and tendon until your blows land with stolen reach and force."
	level = 1
	vitae_cost = 1
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CAPABLE
	violates_masquerade = TRUE

/datum/discipline_power/kuei_jin/flesh_shintai/long_neck/activate()
	. = ..()
	owner.apply_status_effect(/datum/status_effect/potence, 1)
	ADD_TRAIT(owner, TRAIT_MASQUERADE_VIOLATING_FACE, FLESH_SHINTAI_TRAIT)
	owner.visible_message(span_warning("[owner]'s neck and arms unspool like wet rope!"), span_warning("Your limbs lengthen. The herd would scream."))

/datum/discipline_power/kuei_jin/flesh_shintai/long_neck/deactivate()
	. = ..()
	owner.remove_status_effect(/datum/status_effect/potence)
	REMOVE_TRAIT(owner, TRAIT_MASQUERADE_VIOLATING_FACE, FLESH_SHINTAI_TRAIT)

/datum/discipline_power/kuei_jin/flesh_shintai/detach_limb
	name = "Detach Limb"
	desc = "Hurl a ribbon of living flesh at a nearby victim and tear Chi with it."
	level = 2
	vitae_cost = 1
	target_type = TARGET_LIVING
	range = 3
	hostile = TRUE
	aggravating = TRUE
	cooldown_length = 8 SECONDS
	check_flags = DISC_CHECK_CAPABLE
	violates_masquerade = TRUE

/datum/discipline_power/kuei_jin/flesh_shintai/detach_limb/activate(mob/living/target)
	. = ..()
	if(!istype(target) || target == owner)
		return
	target.apply_damage(25, BRUTE)
	target.visible_message(span_danger("A length of [owner]'s flesh lashes out and rakes [target]!"), span_userdanger("Something wet and alive tears across you!"))

/datum/discipline_power/kuei_jin/flesh_shintai/lotus_cloud
	name = "Lotus Cloud"
	desc = "Exhale a sweet Yang fog that leaves nearby victims giddy, slow, and suggestible."
	level = 3
	vitae_cost = 2
	cooldown_length = 16 SECONDS
	hostile = TRUE
	check_flags = DISC_CHECK_CAPABLE | DISC_CHECK_SPEAK
	violates_masquerade = TRUE

/datum/discipline_power/kuei_jin/flesh_shintai/lotus_cloud/activate()
	. = ..()
	owner.visible_message(span_danger("[owner] exhales a pink-white cloud that smells like rain and cheap perfume."), span_warning("Lotus breath spills from your mouth."))
	for(var/mob/living/victim in view(2, owner))
		if(victim == owner || victim.stat == DEAD)
			continue
		victim.apply_damage(20, STAMINA)
		victim.adjust_confusion(6 SECONDS)
		victim.adjust_drowsiness(4 SECONDS)
		to_chat(victim, span_warning("The cloud makes the street tilt. Your thoughts go soft."))
