/// Load a persisted conversation summary from the solo campaign flags.
/proc/smart_npc_load_summary(mob/living/carbon/human/listener, npc_key)
	if(!solo_campaign_enabled() || !listener || !npc_key)
		return null
	return solo_campaign_get_flag(listener, "[SMART_NPC_SUMMARY_FLAG_PREFIX][npc_key]", null)

/// Store a short rolling summary so the next night remembers the last exchange.
/proc/smart_npc_save_summary(mob/living/carbon/human/listener, npc_key, npc_line)
	if(!solo_campaign_enabled() || !listener || !npc_key || !npc_line)
		return
	var/old = smart_npc_load_summary(listener, npc_key)
	var/summary = npc_line
	if(old)
		summary = "[old] / [npc_line]"
	if(length_char(summary) > 220)
		summary = copytext_char(summary, length_char(summary) - 219, length_char(summary) + 1)
	solo_campaign_set_flag(listener, "[SMART_NPC_SUMMARY_FLAG_PREFIX][npc_key]", summary)
