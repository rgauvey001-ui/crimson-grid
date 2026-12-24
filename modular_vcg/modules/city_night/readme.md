## City Night

Module ID: CITY_NIGHT

### Description:

Solo city simulation for Crimson Grid: faction territory, NPC schedules and memory, blood bonds, heat, and dynamic night events. Everything that would change multiplayer is gated behind the existing `SINGLE_PLAYER` toggle.

### How to play

1. Uncomment `SINGLE_PLAYER` in `config/crimson/single_player.txt`.
2. Host locally and start a night. Multiplayer is unchanged while the toggle stays off.
3. Open **City Status** on the IC tab. Read district control, faction reputation, heat, and active events.
4. Swear allegiance if you want a flag. Independent is allowed, but claiming turf needs a faction.
5. Walk a district. Patrols match whoever currently holds the block. They fight back if you attack them. Unsolicited attacks from low reputation or hunter/Garou hostility stay off unless `SINGLE_PLAYER_HEAT_CRACKDOWNS` is enabled and heat is high.
6. Shift turf by clearing the five existing strongholds, killing rival patrols, intimidating a block, running Night Contracts, or claiming after the street is thin.
7. Collect tribute in a district you claimed, swore to, or are known by.
8. Talk to named faces: Moth Varga, Dr. Elias Rook, Sable Quinn, Eddie Cho, Nico Ruiz, Imani Okoye, Cal Mercer, Ruth Calder, Officer Dana Holt. They keep schedules, remember help and harm, and pass rumors.
9. Feed on street NPCs carefully. Witnesses raise heat. Give a mortal your vitae three times to bind them through the three blood-bond stages.
10. Heat rises from Masquerade breaches, crimes, bodies, feeding, and witnesses, then decays. High heat is messaged in chat. SFPD crackdowns, hunter purges, investigators, and Sabbat war parties stay off unless `SINGLE_PLAYER_HEAT_CRACKDOWNS` is enabled. Bribe heat down from City Status.
11. Watch for city events. Ambush squads such as gang wars, Garou rampages, hunter sweeps, Sabbat raids, and checkpoints stay off unless `SINGLE_PLAYER_RANDOM_ATTACKS` is enabled. Blackouts, the Prince's decree, triad collection, harbor fog, and hungry nights can still fire.

Night Contracts now include turf, tribute, skirmish, heat, and intimidation jobs alongside the original board.

### Persistence hooks

This module does not save to disk on its own. The solo campaign layer persists turf, heat, reputation, and memory per ckey and character slot through:

- `SScitynight.get_faction_reputation` / `set_faction_reputation` / `adjust_faction_reputation`
- `SScitynight.get_heat` / `set_heat`
- `SScitynight.get_district_control` / `set_district_control`
- `SScitynight.get_district_influence` / `set_district_influence`
- `SScitynight.get_allegiance` / `set_allegiance`
- `SScitynight.get_campaign_flag` / `set_campaign_flag`
- `SScitynight.export_campaign_state` / `import_campaign_state`

### TG Proc/File Changes:

- `tgstation.dme`: includes for this module

### Modular Overrides:

- `/mob/living/carbon/human/Login()`: adds solo city verbs
- `/mob/living/carbon/human/npc/Initialize()`: registers NPC memory in solo
- `/mob/living/carbon/human/npc/examine()`: shows memory and bond
- `/mob/living/carbon/human/npc/single_player_contact/talk_to()`: memory-aware conversation
- `/mob/living/carbon/human/npc/single_player_contact/buy_lead()`: reputation gates and prices
- `/datum/controller/subsystem/masquerade/masquerade_breach()`: solo heat
- `/datum/reagent/blood/vitae/expose_mob()`: NPC blood bond stages
- `/mob/living/carbon/human/drinksomeblood()`: feeding memory and heat
- `/datum/single_player_contract/complete_for()`: contract reputation and heat
- `/datum/single_player_stronghold/announce_clear()`: district influence shift

### Defines:

- Module-local defines in `modular_vcg/modules/city_night/code/_defines.dm`

### Included files that are not contained in this module:

- Reads `SSsingleplayer` contracts, contacts, and strongholds
- Uses `single_player_mode()`, `single_player_find_turf()`, `single_player_pay()`, and related helpers

### Credits:

Crimson Grid city-night pass.
