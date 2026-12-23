/mob/living/carbon/human/npc/night_campaign
	staying = TRUE
	hostile = TRUE
	var/story_id
	var/talk_line = "The fog keeps its own counsel."

/mob/living/carbon/human/npc/night_campaign/examine(mob/user)
	. = ..()
	if(single_player_mode())
		. += span_notice(talk_line)

/mob/living/carbon/human/npc/night_campaign/attack_hand(mob/living/user, list/modifiers)
	if(!single_player_mode() || !ishuman(user))
		return ..()
	talk_story(user)
	return TRUE

/mob/living/carbon/human/npc/night_campaign/proc/talk_story(mob/living/carbon/human/visitor)
	realistic_say(talk_line)
	SSnightcampaign?.on_talked_to(visitor, story_id, src)

/mob/living/carbon/human/npc/night_campaign/xue_lan
	name = "Magistrate Xue Lan"
	real_name = "Magistrate Xue Lan"
	story_id = "xue"
	talk_line = "The Mandarinate does not shout. It remembers."
	hostile = FALSE
	aggressive = FALSE

/mob/living/carbon/human/npc/night_campaign/xue_lan/Initialize(mapload)
	. = ..()
	AssignSocialRole(/datum/socialrole/usualmale)
	equip_to_slot_or_del(new /obj/item/clothing/under/vampire/suit(src), ITEM_SLOT_ICLOTHING)
	equip_to_slot_or_del(new /obj/item/clothing/suit/vampire/coat(src), ITEM_SLOT_OCLOTHING)
	equip_to_slot_or_del(new /obj/item/clothing/shoes/vampire/jackboots(src), ITEM_SLOT_FEET)
	desc = "A still magistrate in a rain-dark coat. The jade at her throat is older than the streetlights."

/mob/living/carbon/human/npc/night_campaign/silas_venn
	name = "Silas \"Pale Accountant\" Venn"
	real_name = "Silas Venn"
	story_id = "silas"
	talk_line = "Everyone wants a clean column. Nobody wants the arithmetic."
	maxHealth = 190
	health = 190
	aggressive = TRUE

/mob/living/carbon/human/npc/night_campaign/silas_venn/Initialize(mapload)
	. = ..()
	AssignSocialRole(/datum/socialrole/bandit)
	equip_to_slot_or_del(new /obj/item/clothing/under/vampire/suit(src), ITEM_SLOT_ICLOTHING)
	equip_to_slot_or_del(new /obj/item/clothing/suit/vampire/trench(src), ITEM_SLOT_OCLOTHING)
	equip_to_slot_or_del(new /obj/item/gun/ballistic/automatic/pistol/darkpack/m1911(src), ITEM_SLOT_HANDS)
	desc = "A pale broker with accountant's hands and a killer's patience. He smells like toner, rain, and other people's graves."

/mob/living/carbon/human/npc/night_campaign/silas_venn/Life(seconds_per_tick, times_fired)
	. = ..()
	if(!single_player_mode() || IS_UNCONSCIOUS_OR_CRIT(src))
		return
	for(var/mob/living/carbon/human/prey in oviewers(6, src))
		if(!prey.client || prey.stat == DEAD)
			continue
		if(prob(15))
			realistic_say("You opened the wrong book.")
		Aggro(prey, FALSE)
		break

/mob/living/carbon/human/npc/night_campaign/silas_venn/death(gibbed)
	. = ..()
	SSnightcampaign?.on_story_death(src)
	var/obj/item/night_campaign_accountant_book/book = new(get_turf(src))
	book.name = "Pale Accountant's book"

/mob/living/carbon/human/npc/night_campaign/wu_mate
	story_id = "wu"
	talk_line = "The wu holds. Try not to make us bury you twice."
	hostile = FALSE
	aggressive = FALSE

/mob/living/carbon/human/npc/night_campaign/wu_mate/Initialize(mapload, mate_name)
	. = ..()
	AssignSocialRole(/datum/socialrole/usualmale)
	if(mate_name)
		fully_replace_character_name(mate_name)
		name = mate_name
		real_name = mate_name
	equip_to_slot_or_del(new /obj/item/clothing/under/vampire/gothic(src), ITEM_SLOT_ICLOTHING)
	equip_to_slot_or_del(new /obj/item/clothing/suit/vampire/jacket(src), ITEM_SLOT_OCLOTHING)
