/datum/splat/mage/proc/adjust_quintessence(amount)
	if(!amount)
		return 0
	var/old = quintessence
	quintessence = clamp(quintessence + amount, 0, max_quintessence)
	sync_quintessence_hud()
	return quintessence - old

/datum/splat/mage/proc/spend_quintessence(amount)
	if(amount <= 0)
		return TRUE
	if(quintessence < amount)
		return FALSE
	quintessence -= amount
	sync_quintessence_hud()
	return TRUE

/datum/splat/mage/proc/sync_quintessence_hud()
	update_relevent_huds()

/datum/splat/mage/proc/regain_from_node(obj/structure/mage_node/node)
	if(!node || !owner)
		return FALSE
	if(!COOLDOWN_FINISHED(src, node_attune_cooldown))
		to_chat(owner, span_warning("The Node is still settling from your last drawing."))
		return FALSE
	if(quintessence >= max_quintessence)
		to_chat(owner, span_notice("Your Avatar is already full of Quintessence."))
		return FALSE
	var/gain = node.draw(src)
	if(gain <= 0)
		to_chat(owner, span_warning("The Node has gone quiet."))
		return FALSE
	adjust_quintessence(gain)
	COOLDOWN_START(src, node_attune_cooldown, 45 SECONDS)
	to_chat(owner, span_nicegreen("You draw [gain] Quintessence from [node]. Quintessence [quintessence]/[max_quintessence]."))
	return TRUE
