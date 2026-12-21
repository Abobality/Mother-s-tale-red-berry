extends Interactable

@export var voice: VoiceProfile

func _interact() -> void:
	super()
	UiDialogue.play_id("door")
