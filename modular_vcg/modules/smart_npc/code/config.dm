/// Turns on LLM replies for named NPCs. Leave off to keep scripted lines only.
/datum/config_entry/flag/npc_ai_enabled
	default = FALSE

/// OpenAI-compatible chat completions URL. Local Ollama is the default.
/datum/config_entry/string/npc_ai_endpoint
	default = "http://127.0.0.1:11434/v1/chat/completions"

/// Model name sent to the endpoint.
/datum/config_entry/string/npc_ai_model
	default = "llama3.1:8b"

/// Optional bearer token for remote services. Hidden from VV.
/datum/config_entry/string/npc_ai_api_key
	default = ""
	protection = CONFIG_ENTRY_HIDDEN

/// Seconds to wait for a model reply before falling back to scripted lines.
/datum/config_entry/number/npc_ai_timeout
	default = 20
	min_val = 3
	max_val = 60
	integer = TRUE

/// Maximum tokens requested from the model.
/datum/config_entry/number/npc_ai_max_tokens
	default = 180
	min_val = 32
	max_val = 512
	integer = TRUE

/// Maximum LLM conversation requests per player per minute.
/datum/config_entry/number/npc_ai_rate_limit
	default = 8
	min_val = 1
	max_val = 30
	integer = TRUE

/proc/npc_ai_enabled()
	return CONFIG_GET(flag/npc_ai_enabled)
