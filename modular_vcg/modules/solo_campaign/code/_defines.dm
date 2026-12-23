#define SOLO_CAMPAIGN_SAVE_VERSION 2
#define SOLO_CAMPAIGN_SAVE_DIR "data/solo_campaign"

#define SOLO_CAMPAIGN_FACTION_FIXER "night_fixer"
#define SOLO_CAMPAIGN_FACTION_STREET "street"
#define SOLO_CAMPAIGN_FACTION_CAMARILLA "camarilla"
#define SOLO_CAMPAIGN_FACTION_ANARCH "anarch"
#define SOLO_CAMPAIGN_FACTION_KUEI_JIN "kuei_jin"
#define SOLO_CAMPAIGN_FACTION_HUNTERS "hunters"
#define SOLO_CAMPAIGN_FACTION_CLINIC "night_clinic"

#define SOLO_CAMPAIGN_HAVEN_SQUAT 1
#define SOLO_CAMPAIGN_HAVEN_APARTMENT 2
#define SOLO_CAMPAIGN_HAVEN_TOWNHOUSE 3
#define SOLO_CAMPAIGN_HAVEN_ESTATE 4
#define SOLO_CAMPAIGN_HAVEN_SANCTUM 5

#define SOLO_CAMPAIGN_UPGRADE_SECURITY "security"
#define SOLO_CAMPAIGN_UPGRADE_STORAGE "storage"
#define SOLO_CAMPAIGN_UPGRADE_BLOOD "blood"
#define SOLO_CAMPAIGN_UPGRADE_COFFIN "coffin"
#define SOLO_CAMPAIGN_UPGRADE_WORKSHOP "workshop"

#define SOLO_CAMPAIGN_ORDER_FOLLOW "follow"
#define SOLO_CAMPAIGN_ORDER_GUARD "guard"
#define SOLO_CAMPAIGN_ORDER_FETCH "fetch"
#define SOLO_CAMPAIGN_ORDER_FIGHT "fight"
#define SOLO_CAMPAIGN_ORDER_STAY "stay"

#define SOLO_CAMPAIGN_MAX_GHOULS 3
#define SOLO_CAMPAIGN_MAX_HERD 6
#define SOLO_CAMPAIGN_GHOUL_VITAE_MAX 6
#define SOLO_CAMPAIGN_HERD_BLOOD_MAX 5

#define SOLO_CAMPAIGN_PERK_STREETWISE "streetwise"
#define SOLO_CAMPAIGN_PERK_HAVEN_LORD "haven_lord"
#define SOLO_CAMPAIGN_PERK_DOMITOR "domitor"
#define SOLO_CAMPAIGN_PERK_HERDMASTER "herdmaster"
#define SOLO_CAMPAIGN_PERK_NIGHT_SCHOLAR "night_scholar"
#define SOLO_CAMPAIGN_PERK_IRON_COFFIN "iron_coffin"

/// Fired after a campaign record is loaded into memory. Args: (datum/solo_campaign_record/record, mob/living/carbon/human/owner)
#define COMSIG_SOLO_CAMPAIGN_LOADED "solo_campaign_loaded"
/// Fired after a campaign record is written to disk. Args: (datum/solo_campaign_record/record)
#define COMSIG_SOLO_CAMPAIGN_SAVED "solo_campaign_saved"
/// Fired when a story/contract flag changes. Args: (flag, old_value, new_value)
#define COMSIG_SOLO_CAMPAIGN_FLAG_CHANGED "solo_campaign_flag_changed"
/// Fired when faction reputation changes. Args: (faction, old_value, new_value)
#define COMSIG_SOLO_CAMPAIGN_REPUTATION_CHANGED "solo_campaign_reputation_changed"
/// Fired when a Night Contract is persisted as complete. Args: (contract_title, cash, reputation)
#define COMSIG_SOLO_CAMPAIGN_CONTRACT_COMPLETED "solo_campaign_contract_completed"
