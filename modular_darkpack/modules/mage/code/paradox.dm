/datum/splat/mage/proc/adjust_paradox(amount)
	if(!amount)
		return
	var/old = paradox
	paradox = clamp(paradox + amount, 0, MAGE_MAX_PARADOX)
	update_relevent_huds()
	if(paradox > old && owner)
		to_chat(owner, span_warning("Paradox prickles along your Avatar. Paradox [paradox]/[MAGE_MAX_PARADOX]."))
	if(paradox >= MAGE_PARADOX_BACKLASH_THRESHOLD && old < MAGE_PARADOX_BACKLASH_THRESHOLD)
		trigger_paradox_backlash()
	else if(paradox >= MAGE_MAX_PARADOX)
		trigger_paradox_backlash(severe = TRUE)

/datum/splat/mage/proc/effect_witnessed()
	if(!owner)
		return FALSE
	for(var/mob/living/witness in view(DEFAULT_SIGHT_DISTANCE, owner))
		if(witness == owner)
			continue
		if(witness.stat == DEAD)
			continue
		if(witness.client)
			return TRUE
		if(isanimal_or_basicmob(witness) || ishuman(witness))
			return TRUE
	return FALSE

/datum/splat/mage/proc/handle_casting_paradox(datum/discipline_power/mage/power)
	if(!power || !owner)
		return
	var/coincidental = power.is_coincidental()
	if(coincidental)
		if(prob(8 + paradox * 2))
			adjust_paradox(1)
		return

	var/gain = 1
	if(effect_witnessed())
		gain += 1
	if(!has_focus())
		gain += 1
	adjust_paradox(gain)
	if(paradox >= MAGE_PARADOX_LOCKOUT_THRESHOLD)
		lock_sphere(power.sphere_id)

/datum/splat/mage/proc/trigger_paradox_backlash(severe = FALSE)
	if(!owner)
		return
	var/damage = severe ? 35 : 15 + paradox
	owner.apply_damage(damage, BRUTE)
	owner.adjust_stamina_loss(20)
	owner.visible_message(span_danger("Reality snaps around [owner]!"), span_userdanger("Paradox lashes back through your Avatar!"))
	if(severe || paradox >= MAGE_PARADOX_LOCKOUT_THRESHOLD)
		lock_random_sphere()
		owner.Paralyze(3 SECONDS)
	if(paradox >= MAGE_MAX_PARADOX)
		paradox = 4
		to_chat(owner, span_warning("The backlash burns some Paradox away, leaving your pattern raw."))
	update_relevent_huds()

/datum/splat/mage/proc/lock_sphere(sphere_id)
	if(!sphere_id)
		return
	LAZYINITLIST(locked_spheres)
	if(sphere_id in locked_spheres)
		return
	locked_spheres += sphere_id
	if(owner)
		to_chat(owner, span_userdanger("Paradox locks your [sphere_id] Sphere!"))
	addtimer(CALLBACK(src, PROC_REF(unlock_sphere), sphere_id), 2 MINUTES)

/datum/splat/mage/proc/lock_random_sphere()
	var/list/owned = list()
	for(var/datum/action/discipline/found_action as anything in powers)
		var/datum/discipline/mage/sphere = found_action.discipline
		if(istype(sphere) && sphere.sphere_id)
			owned += sphere.sphere_id
	if(!length(owned))
		return
	lock_sphere(pick(owned))

/datum/splat/mage/proc/unlock_sphere(sphere_id)
	if(!locked_spheres)
		return
	locked_spheres -= sphere_id
	if(owner)
		to_chat(owner, span_nicegreen("Your [sphere_id] Sphere is free of Paradox again."))

/datum/splat/mage/proc/clear_paradox_lockouts()
	locked_spheres = null
