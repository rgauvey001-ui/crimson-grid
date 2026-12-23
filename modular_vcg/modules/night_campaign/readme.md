## Night Campaign

Module ID: NIGHT_CAMPAIGN

### Description

Single-player noir campaign for 2009 San Francisco. Ties together the Night Fixer, named street contacts, and the five raidable strongholds. Kindred and Kuei-Jin get splat-specific beats. Multiplayer is unchanged while `SINGLE_PLAYER` is off.

Story flags live behind `story_flag_get/set/has` and `/datum/story_flag_store`. In single-player, the solo campaign binds a backend with `GLOB.story_flag_store.bind_backend()` so Fog Ledger progress saves per ckey and character slot.

### How to play

1. Uncomment `SINGLE_PLAYER` in `config/crimson/single_player.txt`.
2. Host locally and ready up as Kindred, Kuei-Jin, or another splat.
3. Open **Fog Ledger** or talk to Marisol "Moth" Varga.
4. Follow journal objectives: contacts, the waterfront page, five strongholds, Magistrate Xue Lan or Imani Okoye, then Silas Venn.
5. Make the branching choices when the journal offers them. Endings depend on allegiance, Silas's fate, splat, and Dharma rank.

### TG / core file changes

- `tgstation.dme`: campaign includes

### Credits

Crimson Grid night campaign pass.
