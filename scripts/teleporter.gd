extends Interactable

func _interact() -> void:
	super()
	UiDialogue.play_id("door", _on_dialogue_action)

func _on_dialogue_action(action: String) -> void:
	print("Пришло действие: ", action)
	if action == "open_door":
		queue_free()
