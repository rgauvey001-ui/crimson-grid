/datum/discipline/kuei_jin/ghost_flame_shintai
	name = "Ghost-Flame Shintai"
	desc = {"Wear Chi as fire, cold or hot according to the soul that feeds it.
● Goblin Face: flame in the eyes and mouth, sight in darkness
●● Goblin Spark: hurl a coal of Yin or Yang
●●● Goblin Shapes: raise a burning decoy and rout nearby nerves"}
	id = DISCIPLINE_GHOST_FLAME
	icon_state = "daimonion"
	power_type = /datum/discipline_power/kuei_jin/ghost_flame_shintai
	selectable = TRUE

/datum/discipline_power/kuei_jin/ghost_flame_shintai
	chi_aspect = CHI_ASPECT_MIXED
	activate_sound = 'modular_darkpack/modules/powers/sounds/thaum.ogg'
	deactivate_sound = 'modular_darkpack/modules/powers/sounds/auspex/auspex_deactivate.ogg'
	violates_masquerade = TRUE

/datum/discipline_power/kuei_jin/ghost_flame_shintai/goblin_face
	name = "Goblin Face"
	desc = "Kindle Ghost-flame in your eyes and mouth. Darkness opens, and the herd flinches."
	level = 1
	vitae_cost = 1
	toggled = TRUE
	duration_length = 2 TURNS
	check_flags = DISC_CHECK_CONSCIOUS

/datum/discipline_power/kuei_jin/ghost_flame_shintai/goblin_face/activate()
	. = ..()
	ADD_TRAIT(owner, TRAIT_NIGHT_VISION, GHOST_FLAME_TRAIT)
	ADD_TRAIT(owner, TRAIT_MASQUERADE_VIOLATING_EYES, GHOST_FLAME_TRAIT)
	owner.set_light(3, 2, "#66ffcc")
	owner.visible_message(span_danger("Cold fire blooms in [owner]'s eyes and mouth!"), span_warning("Ghost-flame fills your sight. The dark is no longer dark."))

/datum/discipline_power/kuei_jin/ghost_flame_shintai/goblin_face/deactivate()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_NIGHT_VISION, GHOST_FLAME_TRAIT)
	REMOVE_TRAIT(owner, TRAIT_MASQUERADE_VIOLATING_EYES, GHOST_FLAME_TRAIT)
	owner.set_light(0)

/datum/discipline_power/kuei_jin/ghost_flame_shintai/goblin_spark
	name = "Goblin Spark"
	desc = "Spit a coal of Chi at a victim. Yin burns cold; Yang burns hot."
	level = 2
	vitae_cost = 1
	target_type = TARGET_LIVING
	range = 5
	hostile = TRUE
	aggravating = TRUE
	cooldown_length = 7 SECONDS
	check_flags = DISC_CHECK_CAPABLE | DISC_CHECK_SEE

/datum/discipline_power/kuei_jin/ghost_flame_shintai/goblin_spark/activate(mob/living/target)
	. = ..()
	if(!istype(target) || target == owner)
		return
	var/datum/splat/kuei_jin/kuei_jin = get_kuei_jin_splat(owner)
	var/yin_flame = kuei_jin && kuei_jin.yin_chi >= kuei_jin.yang_chi
	target.apply_damage(22, BURN)
	if(yin_flame)
		target.adjust_bodytemperature(-30)
		target.visible_message(span_danger("A blue-white spark leaps from [owner] and frostbites [target]!"), span_userdanger("Grave-fire kisses your skin!"))
	else
		target.adjust_bodytemperature(30)
		target.visible_message(span_danger("A gold spark leaps from [owner] and scorches [target]!"), span_userdanger("Stolen sunlight burns across you!"))

/datum/discipline_power/kuei_jin/ghost_flame_shintai/goblin_shapes
	name = "Goblin Shapes"
	desc = "Shape Ghost-flame into a screaming decoy and rattle the nerves of anyone nearby."
	level = 3
	vitae_cost = 2
	cooldown_length = 18 SECONDS
	hostile = TRUE
	check_flags = DISC_CHECK_CAPABLE

/datum/discipline_power/kuei_jin/ghost_flame_shintai/goblin_shapes/activate()
	. = ..()
	var/turf/shape_turf = get_step(owner, owner.dir) || get_turf(owner)
	var/obj/effect/temp_visual/kuei_jin_goblin_shape/shape = new(shape_turf)
	shape.name = "[owner]'s goblin-shape"
	owner.visible_message(span_danger("A burning figure tears itself out of [owner]'s shadow!"), span_warning("You throw a piece of your Hun into the flame."))
	for(var/mob/living/victim in view(3, owner))
		if(victim == owner || victim.stat == DEAD)
			continue
		victim.apply_damage(15, STAMINA)
		victim.adjust_confusion(4 SECONDS)
		to_chat(victim, span_warning("The goblin-shape looks at you with [owner]'s stolen face."))

/obj/effect/temp_visual/kuei_jin_goblin_shape
	name = "goblin-shape"
	desc = "A human outline made of cold fire. It will not last."
	icon = 'icons/mob/simple/lavaland/lavaland_monsters.dmi'
	icon_state = "goliath"
	light_range = 3
	light_power = 2
	light_color = "#66ffcc"
	duration = 8 SECONDS
