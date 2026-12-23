/datum/night_quest
	var/id
	var/chapter = 1
	var/title
	var/journal
	var/objective_type
	var/objective_key
	var/progress_text = "Not started."
	var/status = NIGHT_QUEST_LOCKED
	var/next_id
	var/splat_only
	var/reward_standing = 4

/datum/night_quest/proc/applies_to(mob/living/carbon/human/user)
	if(!splat_only)
		return TRUE
	if(splat_only == "kuei_jin")
		return !!get_kuei_jin_splat(user)
	if(splat_only == "kindred")
		return !!get_kindred_splat(user)
	return TRUE

/datum/night_quest/proc/describe(mob/living/carbon/human/user)
	return "[title]: [progress_text]"

/proc/night_campaign_build_quests()
	var/list/quests = list()

	quests += night_quest("prologue_moth", 0, "Rain on Market", "Find Marisol \"Moth\" Varga. A courier never arrived, and the fog is already selling the silence.", NIGHT_OBJ_TALK, "fixer", "prologue_ruth")
	quests += night_quest("prologue_ruth", 0, "Salt and Diesel", "Ruth Calder saw a body that did not stay a body. Ask the docks what the tide returned.", NIGHT_OBJ_TALK, "dock", "ch1_page")
	quests += night_quest("ch1_page", 1, "The Empty Drop", "Recover the first page of the Fog Ledger from the waterfront drop.", NIGHT_OBJ_ITEM, "first_page", "ch1_eddie")
	quests += night_quest("ch1_eddie", 1, "Payphone Gospel", "Eddie \"Payphone\" Cho sells directions. Buy or scare the rest of the courier's route out of him.", NIGHT_OBJ_TALK, "informant", "ch1_choice")
	quests += night_quest("ch1_choice", 1, "Who Owns a Secret", "Decide who receives the first page: Moth, Imani, Cal Mercer, or your own coat.", NIGHT_OBJ_CHOICE, "page_given", "ch2_tenderloin")

	quests += night_quest("ch2_tenderloin", 2, "Brick's House", "Luis \"Brick\" Ortega holds the Tenderloin Crew House. Break the house and take the second name from the ledger.", NIGHT_OBJ_STRONGHOLD, "tenderloin", "ch2_hunters")
	quests += night_quest("ch2_hunters", 2, "Jonah Hale's Count", "Jonah Hale has been counting the dead. Clear the Hunter Cell Safehouse before the count becomes a sermon.", NIGHT_OBJ_STRONGHOLD, "hunters", "ch2_sabbat")
	quests += night_quest("ch2_sabbat", 2, "Vesper's Warren", "Sister Vesper Kane wants the ledger as scripture. Break the Sabbat Warren.", NIGHT_OBJ_STRONGHOLD, "sabbat", "ch2_triad")
	quests += night_quest("ch2_triad", 2, "Vincent Lau's Room", "Vincent Lau's counting room is a Scarlet Screen. Take the room and the names behind the money.", NIGHT_OBJ_STRONGHOLD, "triad", "ch2_pentex")
	quests += night_quest("ch2_pentex", 2, "Helen Crowe's Site", "Director Helen Crowe is buying the fog by the crate. Clear the Pentex Night Site.", NIGHT_OBJ_STRONGHOLD, "pentex", "ch3_contact")

	var/datum/night_quest/kindred_beat = night_quest("ch3_kindred", 3, "The Prince's Silence", "Imani \"Red\" Okoye knows which Camarilla smile hid the courier. Hear the Anarch version.", NIGHT_OBJ_TALK, "kindred", "ch3_choice")
	kindred_beat.splat_only = "kindred"
	quests += kindred_beat
	var/datum/night_quest/kuei_beat = night_quest("ch3_kuei", 3, "The Mandarinate's Wound", "Magistrate Xue Lan wants the cracked jade seal returned before the courts start a quieter war.", NIGHT_OBJ_TALK, "xue", "ch3_choice")
	kuei_beat.splat_only = "kuei_jin"
	quests += kuei_beat
	quests += night_quest("ch3_mortal", 3, "A Watcher's Price", "Cal Mercer has seen enough fog to know a hunt when it starts. Hear what the watchers will pay.", NIGHT_OBJ_TALK, "hunter", "ch3_choice")
	quests += night_quest("ch3_choice", 3, "A Coat to Stand Under", "Choose an allegiance: Moth's street, Imani's Anarchs, Cal's watch, Xue Lan's court, or no one.", NIGHT_OBJ_CHOICE, "allegiance", "ch4_silas")

	quests += night_quest("ch4_silas", 4, "The Pale Accountant", "Silas Venn sold the same ledger to Pentex, hunters, and the Sabbat. Find him and take his book.", NIGHT_OBJ_KILL, "silas", "ch4_choice")
	quests += night_quest("ch4_choice", 4, "Columns and Graves", "Decide Silas Venn's fate: kill him, sell him to Moth, give him to Officer Holt, or let him buy his life.", NIGHT_OBJ_CHOICE, "silas_fate", "ch5_finale")
	quests += night_quest("ch5_finale", 5, "Fog Over the Bay", "The ledger is whole enough to damn the city. Choose what San Francisco becomes before dawn.", NIGHT_OBJ_CHOICE, "ending", null)

	return quests

/proc/night_quest(id, chapter, title, journal, objective_type, objective_key, next_id)
	var/datum/night_quest/quest = new()
	quest.id = id
	quest.chapter = chapter
	quest.title = title
	quest.journal = journal
	quest.objective_type = objective_type
	quest.objective_key = objective_key
	quest.next_id = next_id
	quest.progress_text = journal
	return quest
