/// Strip tags, cap length, and keep NPC speech safe for say().
/proc/smart_npc_sanitize_reply(text)
	if(!istext(text) || !length(text))
		return null
	text = STRIP_HTML_FULL(text, SMART_NPC_REPLY_CAP * 2)
	text = replacetext(text, "\n", " ")
	text = replacetext(text, ascii2text(13), " ")
	text = replacetext(text, "\"", "'")
	text = trim(text)
	if(!length(text))
		return null
	if(length_char(text) > SMART_NPC_REPLY_CAP)
		text = copytext_char(text, 1, SMART_NPC_REPLY_CAP)
	return text

/// Pull an optional [[ACTION:tag]] off the model reply and return list(speech, action).
/proc/smart_npc_parse_reply(text)
	var/action = SMART_NPC_ACTION_NONE
	if(!istext(text))
		return list(null, action)
	var/static/regex/action_tag = regex(@"\[\[ACTION:([A-Za-z_]+)\]\]", "i")
	if(action_tag.Find(text))
		action = LOWER_TEXT(action_tag.group[1])
		text = action_tag.Replace(text, "")
	var/list/allowed = list(
		SMART_NPC_ACTION_NONE,
		SMART_NPC_ACTION_HINT,
		SMART_NPC_ACTION_OFFER_CONTRACT,
		SMART_NPC_ACTION_TURN_HOSTILE,
		SMART_NPC_ACTION_REFUSE,
		SMART_NPC_ACTION_BARGAIN,
	)
	if(!(action in allowed))
		action = SMART_NPC_ACTION_NONE
	return list(smart_npc_sanitize_reply(text), action)

/// Cap and clean a player line before it enters a prompt.
/proc/smart_npc_sanitize_player_line(text)
	if(!istext(text))
		return ""
	text = STRIP_HTML_FULL(text, SMART_NPC_PLAYER_LINE_CAP)
	text = trim(text)
	if(length_char(text) > SMART_NPC_PLAYER_LINE_CAP)
		text = copytext_char(text, 1, SMART_NPC_PLAYER_LINE_CAP)
	return text
