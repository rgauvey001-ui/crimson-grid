/// In-memory campaign state for one ckey + character slot.
/datum/solo_campaign_record
	var/version = SOLO_CAMPAIGN_SAVE_VERSION
	var/ckey
	var/slot = 1
	var/character_name = "Unknown"
	var/xp = 0
	var/unspent_xp = 0
	var/level = 1
	var/cash = 0
	var/masquerade_heat = 0
	var/nights_survived = 0
	var/list/reputation = list()
	var/list/flags = list()
	var/list/completed_contracts = list()
	var/list/key_gear = list()
	var/list/perks = list()
	var/list/havens = list()
	var/list/ghouls = list()
	var/list/herd = list()
	/// City Night export from SScitynight.export_campaign_state().
	var/list/city_state = list()
	/// Fog Ledger story flags for this ckey and slot.
	var/list/story_flags = list()
	/// Optional Mage runtime: quintessence and paradox. Arete stays on character prefs.
	var/list/mage_state = list()
	var/last_saved = 0
	var/dirty = FALSE
	var/loaded = FALSE
	var/city_state_applied = FALSE
	var/datum/weakref/owner_ref

/datum/solo_campaign_record/New(owner_ckey, owner_slot)
	ckey = owner_ckey
	slot = owner_slot || 1
	reputation = list(
		SOLO_CAMPAIGN_FACTION_FIXER = 0,
		SOLO_CAMPAIGN_FACTION_STREET = 0,
		SOLO_CAMPAIGN_FACTION_CAMARILLA = 0,
		SOLO_CAMPAIGN_FACTION_ANARCH = 0,
		SOLO_CAMPAIGN_FACTION_KUEI_JIN = 0,
		SOLO_CAMPAIGN_FACTION_HUNTERS = 0,
		SOLO_CAMPAIGN_FACTION_CLINIC = 0,
	)
	flags = list()
	completed_contracts = list()
	key_gear = list()
	perks = list()
	havens = list()
	ghouls = list()
	herd = list()
	city_state = list()
	story_flags = list()
	mage_state = list()

/datum/solo_campaign_record/proc/owner()
	return owner_ref?.resolve()

/datum/solo_campaign_record/proc/bind_owner(mob/living/carbon/human/human_owner)
	owner_ref = WEAKREF(human_owner)
	if(human_owner?.real_name)
		character_name = human_owner.real_name

/datum/solo_campaign_record/proc/mark_dirty()
	dirty = TRUE

/datum/solo_campaign_record/proc/get_flag(flag, default_value = FALSE)
	if(!flag)
		return default_value
	if(flag in flags)
		return flags[flag]
	return default_value

/datum/solo_campaign_record/proc/set_flag(flag, value)
	if(!flag)
		return FALSE
	var/old_value = flags[flag]
	flags[flag] = value
	mark_dirty()
	SEND_SIGNAL(src, COMSIG_SOLO_CAMPAIGN_FLAG_CHANGED, flag, old_value, value)
	return TRUE

/datum/solo_campaign_record/proc/get_reputation(faction)
	if(!faction)
		return 0
	return reputation[faction] || 0

/datum/solo_campaign_record/proc/adjust_reputation(faction, amount)
	if(!faction || !amount)
		return get_reputation(faction)
	var/old_value = get_reputation(faction)
	var/new_value = clamp(old_value + amount, -100, 100)
	reputation[faction] = new_value
	mark_dirty()
	SEND_SIGNAL(src, COMSIG_SOLO_CAMPAIGN_REPUTATION_CHANGED, faction, old_value, new_value)
	return new_value

/datum/solo_campaign_record/proc/add_xp(amount, reason = "night work")
	if(amount <= 0)
		return 0
	if(SOLO_CAMPAIGN_PERK_NIGHT_SCHOLAR in perks)
		amount = round(amount * 1.25)
	xp += amount
	unspent_xp += amount
	var/needed = level * 40
	while(xp >= needed)
		level++
		needed = level * 40
		var/mob/living/carbon/human/human_owner = owner()
		if(human_owner)
			to_chat(human_owner, span_greenannounce("Campaign level [level]. The city is starting to remember your name."))
	mark_dirty()
	var/mob/living/carbon/human/human_owner = owner()
	if(human_owner && reason)
		to_chat(human_owner, span_notice("Campaign XP +[amount] ([reason]). Unspent: [unspent_xp]."))
	return amount

/datum/solo_campaign_record/proc/adjust_cash(amount)
	cash = max(0, cash + amount)
	mark_dirty()
	return cash

/datum/solo_campaign_record/proc/adjust_heat(amount)
	masquerade_heat = clamp(masquerade_heat + amount, 0, 100)
	mark_dirty()
	return masquerade_heat

/datum/solo_campaign_record/proc/has_perk(perk_id)
	return perk_id in perks

/datum/solo_campaign_record/proc/max_ghouls()
	return SOLO_CAMPAIGN_MAX_GHOULS + (has_perk(SOLO_CAMPAIGN_PERK_DOMITOR) ? 1 : 0)

/datum/solo_campaign_record/proc/max_herd()
	return SOLO_CAMPAIGN_MAX_HERD + (has_perk(SOLO_CAMPAIGN_PERK_HERDMASTER) ? 2 : 0)

/datum/solo_campaign_record/proc/haven_discount()
	return has_perk(SOLO_CAMPAIGN_PERK_HAVEN_LORD) ? 0.8 : 1

/datum/solo_campaign_record/proc/contract_pay_bonus()
	return has_perk(SOLO_CAMPAIGN_PERK_STREETWISE) ? 1.2 : 1

/datum/solo_campaign_record/proc/to_list()
	return list(
		"version" = SOLO_CAMPAIGN_SAVE_VERSION,
		"ckey" = ckey,
		"slot" = slot,
		"character_name" = character_name,
		"xp" = xp,
		"unspent_xp" = unspent_xp,
		"level" = level,
		"cash" = cash,
		"masquerade_heat" = masquerade_heat,
		"nights_survived" = nights_survived,
		"reputation" = reputation.Copy(),
		"flags" = flags.Copy(),
		"completed_contracts" = completed_contracts.Copy(),
		"key_gear" = key_gear.Copy(),
		"perks" = perks.Copy(),
		"havens" = havens.Copy(),
		"ghouls" = ghouls.Copy(),
		"herd" = herd.Copy(),
		"city_state" = city_state.Copy(),
		"story_flags" = story_flags.Copy(),
		"mage_state" = mage_state.Copy(),
		"last_saved" = world.realtime,
	)

/datum/solo_campaign_record/proc/from_list(list/data)
	if(!islist(data))
		return FALSE
	version = data["version"] || 1
	character_name = data["character_name"] || character_name
	xp = solo_campaign_sanitize_number(data["xp"], 0)
	unspent_xp = solo_campaign_sanitize_number(data["unspent_xp"], 0)
	level = max(1, solo_campaign_sanitize_number(data["level"], 1))
	cash = max(0, solo_campaign_sanitize_number(data["cash"], 0))
	masquerade_heat = clamp(solo_campaign_sanitize_number(data["masquerade_heat"], 0), 0, 100)
	nights_survived = max(0, solo_campaign_sanitize_number(data["nights_survived"], 0))
	if(islist(data["reputation"]))
		for(var/faction in data["reputation"])
			reputation[faction] = solo_campaign_sanitize_number(data["reputation"][faction], 0)
	if(islist(data["flags"]))
		flags = data["flags"].Copy()
	if(islist(data["completed_contracts"]))
		completed_contracts = data["completed_contracts"].Copy()
	if(islist(data["key_gear"]))
		key_gear = data["key_gear"].Copy()
	if(islist(data["perks"]))
		perks = data["perks"].Copy()
	if(islist(data["havens"]))
		havens = data["havens"].Copy()
	if(islist(data["ghouls"]))
		ghouls = data["ghouls"].Copy()
	if(islist(data["herd"]))
		herd = data["herd"].Copy()
	if(islist(data["city_state"]))
		city_state = data["city_state"].Copy()
	if(islist(data["story_flags"]))
		story_flags = data["story_flags"].Copy()
	if(islist(data["mage_state"]))
		mage_state = data["mage_state"].Copy()
	last_saved = data["last_saved"] || 0
	loaded = TRUE
	dirty = FALSE
	return TRUE
