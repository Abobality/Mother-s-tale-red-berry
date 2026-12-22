extends Node

const OMELA_VOICE: VoiceProfile = preload("res://omela_profile.tres")

var DIALOGUES: Dictionary = {
	"door": {
		"default_voice": OMELA_VOICE,
		"nodes": {
			"start": {
				"text": "I need to [shake rate=25.0 level=8 connected=1][color=red]OPEN THIS DOOR[/color][/shake]",
				"choices": [
					{"label": "Open", "next": "activate", "action": "open_door"},
					{"label": "Run away", "next": ""},
				],
			},
			"activate": {
				"text": "Дверь открыта!",
				"next": "",
				"action": func(): print("Сработал прямой Callable при закрытии фразы"),
			},
		},
	},
}

func get_dialogue(dialogue_id: String) -> Dictionary:
	return DIALOGUES.get(dialogue_id, {})
