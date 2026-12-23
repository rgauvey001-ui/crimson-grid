## Solo campaign: havens, ghouls, and herd

Module ID: SOLO_CAMPAIGN

### Description

Persistent single-player campaign layer for Crimson Grid. Progress is stored per player ckey and character slot, survives round restarts, and stays off unless `SINGLE_PLAYER` is enabled in `config/crimson/single_player.txt`. Multiplayer is unchanged.

Saves live under `data/solo_campaign/` as versioned JSON with a backup file and migration hook. Players can wipe a campaign from the ledger.

Save version 2 also stores City Night turf, heat, reputation, and NPC memory from `SScitynight.export_campaign_state()`, Fog Ledger story flags through `GLOB.story_flag_store.bind_backend()`, and Mage Quintessence/Paradox. Version 1 saves still load; missing city, story, and Mage fields start empty.

### How to play

1. Uncomment `SINGLE_PLAYER` in `config/crimson/single_player.txt`.
2. Host locally, pick a character slot, and ready up.
3. Open **Campaign Ledger** (IC tab) or talk to Lenore "Keys" Voss near the Night Fixer.
4. Night Contracts now keep cash, Fixer reputation, XP, and completion history between nights.
5. Claim a haven from its plaque or from Keys. Upgrade security, storage, blood vault, coffin, and workshop.
6. Rest in the haven or coffin to heal. Owned havens and coffins keep the sun off you.
7. Recruit mortal NPCs as ghouls with blood. Give orders: follow, guard haven, fetch, fight, stay. Feed them vitae or they break.
8. Recruit a herd of vessels. Feed, then let them recover. Overfeeding can kill a vessel and raise Masquerade heat. Kuei-Jin draw Chi from the same herd.
9. Use **Wipe Solo Campaign** if you want a clean slot.

### Persistence API

Other features can hook the campaign without touching save files:

- `solo_campaign_enabled()`
- `solo_campaign_get(mob)`
- `solo_campaign_save(mob)`
- `solo_campaign_get_flag(mob, flag, default)`
- `solo_campaign_set_flag(mob, flag, value)`
- `solo_campaign_get_reputation(mob, faction)`
- `solo_campaign_adjust_reputation(mob, faction, amount)`
- `solo_campaign_add_xp(mob, amount, reason)`
- `solo_campaign_add_cash(mob, amount)`
- `solo_campaign_wipe(ckey, slot)`

Signals:

- `COMSIG_SOLO_CAMPAIGN_LOADED`
- `COMSIG_SOLO_CAMPAIGN_SAVED`
- `COMSIG_SOLO_CAMPAIGN_FLAG_CHANGED`
- `COMSIG_SOLO_CAMPAIGN_REPUTATION_CHANGED`
- `COMSIG_SOLO_CAMPAIGN_CONTRACT_COMPLETED`

Factions used by default: `night_fixer`, `street`, `camarilla`, `anarch`, `kuei_jin`, `hunters`, `night_clinic`.

### TG / core file changes

- `tgstation.dme`: module includes
- `modular_vcg/modules/single_player/readme.md` and `config/crimson/single_player.txt`: player notes

Campaign behavior is gated behind the existing single-player toggle.

### Credits

Crimson Grid solo campaign pass.
