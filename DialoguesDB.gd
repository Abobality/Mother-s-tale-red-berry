extends Node

const OMELA_VOICE: VoiceProfile = preload("res://omela_profile.tres")
const VESSEL_VOICE: VoiceProfile = preload("res://vessel_profile.tres")

var DIALOGUES: Dictionary = {
	"door": {
		"default_voice": VESSEL_VOICE,
		"nodes": {
			"start": {
				"text": "There is some kind of obstacle in the way",
				"next": "END",
				"action": func() -> void: thoughts.add("know_crowbar_trick"),
			},
		},
	},
}


func get_dialogue(dialogue_id: String) -> Dictionary:
	return DIALOGUES.get(dialogue_id, {})
