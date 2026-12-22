/datum/morality/dharma
	name = "Dharma"
	desc = "Kuei-Jin do not follow Humanity or a Kindred Path. They walk a Dharma, a road of enlightenment that teaches the Hun to master the P'o and restore the balance of Chi."
	alignment = MORALITY_ENLIGHTENMENT
	bearing = BEARING_BALANCE
	var/datum/subsplat/dharma/dharma

/datum/morality/dharma/New(mob/owner, datum/subsplat/dharma/assigned_dharma)
	. = ..()
	dharma = assigned_dharma
	if(dharma)
		name = dharma.name
		desc = dharma.desc

/datum/morality/dharma/show_lore(mob/user)
	to_chat(user, span_notice("[uppertext(name)]<br><br>Uses Dharma, Hun, and P'o rather than Kindred Humanity.<br><br>[desc]<br>"))

/datum/preference/choiced/vtm_morality/is_accessible(datum/preferences/preferences)
	. = ..()
	if(!.)
		return
	var/splat_path = preferences.read_preference(/datum/preference/choiced/splats)
	if(ispath(splat_path, /datum/splat/kuei_jin))
		return FALSE
