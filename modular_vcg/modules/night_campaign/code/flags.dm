/// Optional persistence backend. A later save system can subclass this and bind it.
/datum/story_flag_backend
/datum/story_flag_backend/proc/read_flags(ckey)
	return list()
/datum/story_flag_backend/proc/write_flags(ckey, list/flags)
	return FALSE

/// In-memory story flag store. Persistence agents can replace GLOB.story_flag_store
/// with a subclass that writes through their API, or call bind_backend().
GLOBAL_DATUM_INIT(story_flag_store, /datum/story_flag_store, new)

/datum/story_flag_store
	var/list/by_ckey = list()
	/// Optional persistence backend.
	var/datum/story_flag_backend/persistence_backend

/datum/story_flag_store/proc/bind_backend(datum/story_flag_backend/backend)
	persistence_backend = backend

/datum/story_flag_store/proc/ensure_ckey(ckey)
	if(!ckey)
		return null
	if(!by_ckey[ckey])
		by_ckey[ckey] = list()
		if(persistence_backend)
			var/list/loaded = persistence_backend.read_flags(ckey)
			if(islist(loaded))
				by_ckey[ckey] = loaded.Copy()
	return by_ckey[ckey]

/datum/story_flag_store/proc/get_flag(ckey, flag_id, default_value = null)
	var/list/flags = ensure_ckey(ckey)
	if(!flags || !(flag_id in flags))
		return default_value
	return flags[flag_id]

/datum/story_flag_store/proc/set_flag(ckey, flag_id, value)
	var/list/flags = ensure_ckey(ckey)
	if(!flags)
		return FALSE
	flags[flag_id] = value
	flush(ckey)
	return TRUE

/datum/story_flag_store/proc/has_flag(ckey, flag_id)
	var/list/flags = ensure_ckey(ckey)
	return flags && (flag_id in flags) && flags[flag_id]

/datum/story_flag_store/proc/clear_flag(ckey, flag_id)
	var/list/flags = ensure_ckey(ckey)
	if(!flags)
		return FALSE
	flags -= flag_id
	flush(ckey)
	return TRUE

/datum/story_flag_store/proc/export_flags(ckey)
	var/list/flags = ensure_ckey(ckey)
	return flags ? flags.Copy() : list()

/datum/story_flag_store/proc/import_flags(ckey, list/flags, flush_after = TRUE)
	if(!ckey || !islist(flags))
		return FALSE
	by_ckey[ckey] = flags.Copy()
	if(flush_after)
		flush(ckey)
	return TRUE

/datum/story_flag_store/proc/flush(ckey)
	if(!persistence_backend || !ckey)
		return
	persistence_backend.write_flags(ckey, export_flags(ckey))

/proc/story_flag_ckey(mob/user)
	if(user?.ckey)
		return user.ckey
	if(user?.client?.ckey)
		return user.client.ckey
	return null

/proc/story_flag_get(mob/user, flag_id, default_value = null)
	return GLOB.story_flag_store.get_flag(story_flag_ckey(user), flag_id, default_value)

/proc/story_flag_set(mob/user, flag_id, value)
	return GLOB.story_flag_store.set_flag(story_flag_ckey(user), flag_id, value)

/proc/story_flag_has(mob/user, flag_id)
	return GLOB.story_flag_store.has_flag(story_flag_ckey(user), flag_id)

/proc/story_flag_clear(mob/user, flag_id)
	return GLOB.story_flag_store.clear_flag(story_flag_ckey(user), flag_id)

/proc/story_flag_export(mob/user)
	return GLOB.story_flag_store.export_flags(story_flag_ckey(user))

/proc/story_flag_import(mob/user, list/flags)
	return GLOB.story_flag_store.import_flags(story_flag_ckey(user), flags)
