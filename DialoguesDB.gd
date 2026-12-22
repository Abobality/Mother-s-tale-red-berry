extends Node

const OMELA_VOICE: VoiceProfile = preload("res://omela_profile.tres")

var DIALOGUES: Dictionary = {
	"sign_snow": {
		"default_voice": OMELA_VOICE,
		"nodes": {
			"start": {
				"text": "На табличке нацарапан странный символ лома.",
				"next": "END",
				"action": func() -> void: thoughts.add("know_crowbar_trick"),
			},
		},
	},
	"door": {
		"default_voice": OMELA_VOICE,
		"nodes": {
			"start": {
				"text": "I need to [shake rate=25.0 level=8 connected=1][color=red]OPEN THIS DOOR[/color][/shake]",
				"choices": [
					# Обычный вариант виден, пока нет мысли
					{"label": "Open", "next": "activate",  "hide_if_thought": "know_crowbar_trick"},
					# Особый вариант появится только после осмотра таблички!
					{"label": "[Мысль] Поддеть замок по символу с таблички", "next": "secret_open", "req_thought": "know_crowbar_trick"},
					{"label": "Run away", "next": "END"},
				],
			},
			"activate": {
				"text": "Дверь открыта!",
				"action": "open_door",
				"next": "END",
			},
			"secret_open": {
				"text": "[color=cyan]Щёлк![/color] Замок открылся бесшумно.",
				"next": "END",
				"action": "open_door"
			},
		},
	},
}


func get_dialogue(dialogue_id: String) -> Dictionary:
	return DIALOGUES.get(dialogue_id, {})
