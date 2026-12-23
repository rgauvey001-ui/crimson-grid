/obj/item/mage_tass
	name = "sliver of Tass"
	desc = "Solidified Quintessence. A Mage can drink the wonder out of it."
	icon = 'icons/obj/mining_zones/artefacts.dmi'
	icon_state = "soulstone"
	w_class = WEIGHT_CLASS_TINY
	var/quintessence_value = 3

/obj/item/mage_tass/attack_self(mob/living/user)
	. = ..()
	var/datum/splat/mage/mage = get_mage_splat(user)
	if(!mage)
		to_chat(user, span_warning("The sliver is pretty, and otherwise inert in your hands."))
		return
	if(mage.quintessence >= mage.max_quintessence)
		to_chat(user, span_notice("You cannot hold any more Quintessence."))
		return
	var/gain = mage.adjust_quintessence(quintessence_value)
	to_chat(user, span_nicegreen("You draw [gain] Quintessence from [src]."))
	qdel(src)
