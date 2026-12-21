extends Node

const OMELA_VOICE: VoiceProfile = preload("res://omela_profile.tres")

const DIALOGUES: Dictionary = {
	"door": {
		"default_voice": OMELA_VOICE,
		"nodes": {
			"start": {
				"text": "I need to [shake rate=25.0 level=8 connected=1][color=red]OPEN THIS DOOR[/color][/shake]",
				"choices": [
					{"label": "Open", "next": "activate"},
					{"label": "Run away", "next": ""},
				],
			},
			"activate": {
				"text": "[wave amp=30.0 freq=5.0 connected=1]Viscum is a genus of over 100 species of mistletoes, native to temperate and tropical regions of Europe, Africa, Asia and Australasia. Traditionally, the genus has been placed in its own family Viscaceae, but recent genetic research by the Angiosperm Phylogeny Group shows this family to be correctly placed within a larger circumscription of the sandalwood family, Santalaceae. Its name is the origin of the English word viscous, after the Latin viscum, a sticky bird lime made from the plants' berries.[/wave]",
				"choices": [
					{"label": "Open", "next": "activate"},
					{"label": "Run away", "next": ""},
				],
			},
		},
	},
	"sign_snow": {
		"default_voice": OMELA_VOICE,
		"nodes": {
			"start": {
				"text": "На табличке написано: [wave]«Осторожно, скользко!»[/wave]",
				"next": "",
			},
		},
	},
}

func get_dialogue(dialogue_id: String) -> Dictionary:
	return DIALOGUES.get(dialogue_id, {})
