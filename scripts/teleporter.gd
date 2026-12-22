extends Interactable

@export var signal_to_emit: StringName;
@export var dialogue_id: String;

func _interact() -> void:
	super()
	UiDialogue.play_id(dialogue_id, _on_dialogue_action)

func _on_dialogue_action(action: String) -> void:
	print("Пришло действие: ", action, " | сигнал: '", signal_to_emit, "'")
	if action == "open_door":
		if events.has_signal(signal_to_emit):
			events.emit_signal(signal_to_emit)
		else:
			push_warning("В events НЕТ сигнала: " + str(signal_to_emit))
