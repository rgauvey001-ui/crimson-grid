/obj/item/mage_focus
	name = "personal focus"
	desc = "An instrument that helps a Mage convince reality to change."
	icon = 'icons/obj/weapons/guns/magic.dmi'
	icon_state = "staff"
	w_class = WEIGHT_CLASS_SMALL
	var/affiliation_id

/obj/item/mage_focus/examine(mob/user)
	. = ..()
	if(ismage(user))
		. += span_notice("Holding or carrying this focus makes your workings cheaper and more coincidental.")

/obj/item/mage_focus/hermetic_wand
	name = "hermetic wand"
	desc = "A carved wand scored with old names. Order of Hermes apprentices swear by it."
	icon_state = "nothingwand"

/obj/item/mage_focus/prayer_beads
	name = "prayer beads"
	desc = "Worn beads used to keep a Chorus cantor in rhythm with the One."
	icon = 'modular_darkpack/modules/clothes/icons/clothing.dmi'
	icon_state = "scarf"

/obj/item/mage_focus/dance_ribbon
	name = "ecstasy ribbon"
	desc = "A bright ribbon that turns motion into a working."
	icon = 'icons/obj/clothing/belts.dmi'
	icon_state = "championbelt"

/obj/item/mage_focus/spirit_drum
	name = "hand drum"
	desc = "A small drum whose beat calls spirits close enough to hear."
	icon = 'icons/obj/toys/toy.dmi'
	icon_state = "balloon"

/obj/item/mage_focus/fate_coins
	name = "fate coins"
	desc = "Old coins used to read the Wheel."
	icon = 'icons/obj/economy.dmi'
	icon_state = "coin"

/obj/item/mage_focus/ether_goggles
	name = "ether goggles"
	desc = "Brass goggles that make impossible science feel inevitable."
	icon = 'icons/obj/clothing/glasses.dmi'
	icon_state = "sun"

/obj/item/mage_focus/herbal_charm
	name = "herbal charm"
	desc = "A Verbena charm of root, thread, and living sap."
	icon = 'icons/obj/antags/cult/items.dmi'
	icon_state = "tome"

/obj/item/mage_focus/pocket_console
	name = "pocket console"
	desc = "A battered handheld that treats reality like badly documented software."
	icon = 'icons/obj/devices/modular_laptop.dmi'
	icon_state = "laptop-closed"

/obj/item/mage_focus/iteration_tool
	name = "calibration tool"
	desc = "An Iteration X instrument for correcting inefficient flesh and steel."
	icon = 'icons/obj/tools.dmi'
	icon_state = "screwdriver"

/obj/item/mage_focus/progenitor_kit
	name = "field kit"
	desc = "A Progenitor kit of clean tools and labeled vials."
	icon = 'icons/obj/antags/cult/items.dmi'
	icon_state = "tome"

/obj/item/mage_focus/nwo_badge
	name = "plain badge"
	desc = "A New World Order badge that makes people want to look away."
	icon = 'icons/obj/card.dmi'
	icon_state = "card_grey"

/obj/item/mage_focus/tarot_deck
	name = "tarot deck"
	desc = "A Hollow Ones deck, soft at the corners and loud with Resonance."
	icon = 'icons/obj/toys/playing_cards.dmi'
	icon_state = "deck_tarot_full"

/obj/item/mage_focus/orphan_token
	name = "orphan token"
	desc = "A personal token whose meaning belongs only to its Mage."
	icon_state = "staff"
