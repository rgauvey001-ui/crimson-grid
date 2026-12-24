https://github.com/rgauvey001-ui/crimson-grid

## Smart NPCs

Module ID: SMART_NPC

### Description:

Human NPCs use the existing AI controller and behavior-tree system. They take cover, flank, focus wounded targets, retreat and recover, call nearby crew, pick guns or melee, flee fire, ignore obfuscated or invisible targets, investigate bodies, and alert their crew. Street NPCs and named faces do not start fights. They only fight back after they are attacked, and unrelated bystanders stay out of it. Stronghold crews, accepted contract marks, and Fog Ledger bosses still defend their ground. Bosses change tactics as they lose health. Mortal fighters can surrender or bargain when they are nearly dead. Named NPCs greet remembered players, react to City Night heat and reputation, and refuse service when hostile.

Named NPCs can also hold a short in-character conversation. If a local or remote language model is enabled, replies are generated asynchronously. If the model is off, offline, or slow, the NPC falls back to the existing scripted lines. The server never waits on the model.

### How to play

1. Host the game as usual. Smarter combat and social reactions run without any extra software.
2. Walk up to a named NPC such as Marisol "Moth" Varga, Dr. Elias Rook, or Officer Dana Holt.
3. Say something nearby, use **Talk** on the IC tab, or right-click the NPC and choose **Talk**.
4. If language-model conversations are off, the NPC answers with their usual lines.

### Install Ollama on Windows (no programming needed)

Ollama is a free program that runs a language model on your own computer.

1. Open a web browser and go to [https://ollama.com/download](https://ollama.com/download).
2. Download **Ollama for Windows**.
3. Run the installer and click through the prompts. Leave the default options alone.
4. When it finishes, Ollama usually starts by itself and sits in the system tray near the clock. If it does not, open the Start menu, type **Ollama**, and open it.
5. Open the Start menu, type **Command Prompt** or **PowerShell**, and open it.
6. In that window, type this and press Enter:

```
ollama pull llama3.1:8b
```

7. Wait until the download finishes. The first download is large. Leave the window open until it says it is done.
8. You can test it by typing this and pressing Enter:

```
ollama run llama3.1:8b
```

If the model answers, it is working. Type `/bye` and press Enter to leave the test.

Keep Ollama running while you host Crimson Grid. The game talks to it at `http://127.0.0.1:11434`.

### Enable conversations in the config

1. Open the Crimson Grid folder.
2. Open `config/crimson/npc_ai.txt` in Notepad.
3. Find this line:

```
## NPC_AI_ENABLED 1
```

4. Delete the two `#` marks and the space so the line reads:

```
NPC_AI_ENABLED 1
```

5. Save the file.
6. Start or restart the game server.

Leave the other lines as they are unless you know you need to change them:

- `NPC_AI_ENDPOINT` is the address of the model. The default is local Ollama.
- `NPC_AI_MODEL` is the model name. The default is `llama3.1:8b`.
- `NPC_AI_API_KEY` is only needed for a remote paid service. Local Ollama does not need a key.
- `NPC_AI_TIMEOUT` is how many seconds the NPC waits before using a scripted line.
- `NPC_AI_MAX_TOKENS` caps how long a reply can be.
- `NPC_AI_RATE_LIMIT` caps how many model conversations one player can start in a minute.

If Ollama is not running, the NPC still talks. They just use the old scripted lines.

### TG Proc/File Changes:

- `tgstation.dme`: includes for this module
- `config/crimson/config.txt`: includes `npc_ai.txt`
- `config/crimson/single_player.txt`: optional `SINGLE_PLAYER_RANDOM_ATTACKS` and `SINGLE_PLAYER_HEAT_CRACKDOWNS`

### Modular Overrides:

- `/mob/living/carbon/human/npc`: assigns `/datum/ai_controller/smart_npc`
- `/mob/living/carbon/human/npc/Initialize()`: attaches the controller if needed
- `/mob/living/carbon/human/npc/examine()`: Talk hint
- `/mob/living/carbon/human/npc/handle_automated_movement()`: yields to the smart controller while it is awake
- `/mob/living/carbon/human/npc/Life()`: keeps combat targets in sync
- `/mob/living/carbon/human/npc/single_player_contact/talk_to()`: memory-aware greeting and refusal
- `/mob/living/carbon/human/npc/single_player_fixer/attack_hand()`: refuse service if hostile
- `/mob/living/carbon/human/npc/single_player_clinic_aide/attack_hand()`: refuse service if hostile
- `/mob/living/carbon/human/npc/solo_campaign_broker/attack_hand()`: refuse service if hostile
- `/mob/living/carbon/human/npc/single_player_hostile/Life()`: combat target sync
- `/mob/living/carbon/human/npc/city_night_patrol/Life()`: combat target sync

### Defines:

- Module-local defines in `modular_vcg/modules/smart_npc/code/_defines.dm`

### Included files that are not contained in this module:

- `config/crimson/npc_ai.txt`
- Reads City Night memory, heat, reputation, and schedules
- Reads Fog Ledger story flags
- Writes short conversation summaries through `solo_campaign_set_flag()`

### Credits:

Crimson Grid smart NPC pass.
