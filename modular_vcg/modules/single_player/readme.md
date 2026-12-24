## Single-player mode

Module ID: SINGLE_PLAYER

### Description

Optional local/private-server ruleset that makes Crimson Grid playable and active with one player. Multiplayer is unchanged while the toggle is off.

Enable it by uncommenting one line in `config/crimson/single_player.txt`:

```
SINGLE_PLAYER
```

That file is already included from `config/crimson/config.txt`. Optional:

```
SINGLE_PLAYER_LOBBY_COUNTDOWN 45
```

Random street attacks and heat crackdowns stay off unless you uncomment:

```
SINGLE_PLAYER_RANDOM_ATTACKS
SINGLE_PLAYER_HEAT_CRACKDOWNS
```

### What it changes

- Shorter lobby, setup-failure recovery, and local splat/clan whitelist bypass
- Timed torpor and stake recovery
- Self-service night clinic
- Shops usable without a clerk
- Darkpack invasion events stay off in solo unless `SINGLE_PLAYER_RANDOM_ATTACKS` is on
- Named street contacts with rumors, leads, trade, bribery, intimidation, and feeding hooks
- Repeatable Night Contracts
- Enemy strongholds with leaders, guards, and loot caches
- City Night overlay (separate module): district control, faction reputation, NPC memory, heat, and city events
- Persistent solo campaign: XP, cash, gear, reputation, havens, ghouls, and herd (see `modular_vcg/modules/solo_campaign/readme.md`)

### How to play solo

1. Uncomment `SINGLE_PLAYER`.
2. Host locally and ready up. Citizen is always a safe overflow job.
3. Use **Night Contracts**, talk to Marisol "Moth" Varga, or use a contract board.
4. Buy leads from informants, raid marked strongholds, and turn work in for cash, gear, blood, and reputation.
5. Open **Fog Ledger** for the single-player story campaign. See `modular_vcg/modules/night_campaign/readme.md`.
6. Open **City Status** for district control, heat, and turf. See `modular_vcg/modules/city_night/readme.md`.
7. Open **Campaign Ledger** to keep progress between nights, claim a haven, bind ghouls, and keep a herd.

### TG / core file changes

- `code/controllers/subsystem/ticker.dm`: shorter solo lobby and setup-failure recovery
- `code/modules/mob/living/carbon/human/login.dm`: solo verbs
- `code/modules/mob/dead/new_player/new_player.dm`: solo job preference fallback
- `modular_darkpack/modules/whitelist/code/whitelist_enforcement.dm`: solo splat access
- `modular_darkpack/modules/vampire_the_masquerade/code/vampire_clan/trusted_whitelist.dm`: solo clan access
- `modular_darkpack/modules/vampire_the_masquerade/code/kindred/torpor.dm`: solo stake/blood messaging
- `modular_darkpack/modules/masquerade/code/subsystem/masquerade.dm`: NPC witnesses cannot end a solo session
- `modular_darkpack/modules/frenzy/code/status_effect.dm`: NPC crowds do not pin a solo frenzy forever
- `modular_darkpack/modules/events/code/graveyard_event.dm`: solo graveyard events do not require a necromancer player
- `config/crimson/config.txt` and `config/crimson/single_player.txt`

### Credits

Crimson Grid single-player pass.
