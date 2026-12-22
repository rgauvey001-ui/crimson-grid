/datum/controller/subsystem/singleplayer/proc/clinic_service(mob/living/carbon/human/patient)
	if(!single_player_mode() || !istype(patient))
		return

	var/choice = tgui_alert(patient, "Night Clinic autodoc. What do you need?", "Night Clinic", list("Patch wounds ($75)", "Emergency blood ($60)", "Mortal revival ($150)", "Leave"))
	switch(choice)
		if("Patch wounds ($75)")
			if(!charge_patient(patient, 75))
				return
			patient.fully_heal(HEAL_DAMAGE|HEAL_TEMP|HEAL_STATUS)
			if(HAS_TRAIT(patient, TRAIT_TORPOR) && patient.bloodpool <= 0)
				patient.adjust_blood_pool(1)
			if(HAS_TRAIT(patient, TRAIT_TORPOR))
				patient.try_solo_untorpor(TRUE)
			to_chat(patient, span_notice("The autodoc stitches, braces, and doses you back into fighting shape."))
		if("Emergency blood ($60)")
			if(!charge_patient(patient, 60))
				return
			single_player_give_item(patient, new /obj/item/reagent_containers/blood(patient))
			if(patient.bloodpool < patient.maxbloodpool)
				patient.adjust_blood_pool(2)
			to_chat(patient, span_notice("A warm blood pack drops into the tray, and the hunger eases."))
		if("Mortal revival ($150)")
			if(get_kindred_splat(patient) && patient.stat != DEAD)
				to_chat(patient, span_warning("Kindred do not use mortal revival. Use Patch wounds or wait out torpor."))
				return
			if(!charge_patient(patient, 150))
				return
			if(patient.stat == DEAD)
				patient.revive(HEAL_ALL)
			else
				patient.fully_heal(HEAL_ALL)
			to_chat(patient, span_notice("The autodoc drags you back from the edge."))
		else
			return

/datum/controller/subsystem/singleplayer/proc/charge_patient(mob/living/carbon/human/patient, amount)
	var/datum/bank_account/account = patient.account_id ? SSeconomy.bank_accounts_by_id["[patient.account_id]"] : null
	if(account && account.has_money(amount) && account.adjust_money(-amount, "Night Clinic"))
		return TRUE

	var/cash_on_hand = 0
	var/list/cash_stacks = list()
	for(var/obj/item/stack/dollar/cash in patient.get_all_contents())
		cash_on_hand += cash.amount
		cash_stacks += cash
	if(cash_on_hand < amount)
		to_chat(patient, span_warning("You need $[amount] in cash or bank funds."))
		return FALSE
	var/remaining = amount
	for(var/obj/item/stack/dollar/cash as anything in cash_stacks)
		if(remaining <= 0)
			break
		var/taken = min(cash.amount, remaining)
		cash.use(taken)
		remaining -= taken
	return TRUE
