extends CanvasLayer

const BUBBLE_SCENE: PackedScene = preload("res://thought_berry.tscn")
const THOUGHT_VOICE: VoiceProfile = preload("res://omela_profile.tres")

@onready var backdrop: Panel = $Backdrop
@onready var bubbles_area: Control = $Backdrop/BerriesArea
@onready var hint_label: Label = $Backdrop/HintLabel

var _bubbles: Dictionary = {} # { "thought_id": ThoughtBubble }
var _selected_bubble: ThoughtBubble = null

func _ready() -> void:
	backdrop.hide()
	thoughts.thought_added.connect(_on_thought_added)
	thoughts.thought_removed.connect(_on_thought_removed)
	thoughts.combination_failed.connect(_on_combination_failed)

	for id: String in thoughts.active_thoughts.keys():
		_on_thought_added(id)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_focus_next") and not UiDialogue.is_active:
		backdrop.visible = not backdrop.visible
		UiDialogue.clear()
		_clear_selection()

func _on_thought_added(thought_id: String) -> void:
	if _bubbles.has(thought_id):
		return

	var bubble: ThoughtBubble = BUBBLE_SCENE.instantiate()
	bubbles_area.add_child(bubble)
	bubble.position = Vector2(
		randf_range(40.0, maxf(100.0, bubbles_area.size.x - 180.0)),
		randf_range(40.0, maxf(100.0, bubbles_area.size.y - 110.0))
	)
	bubble.setup(thought_id)
	bubble.clicked.connect(_on_bubble_clicked)
	bubble.dropped_onto.connect(_on_bubble_dropped)
	_bubbles[thought_id] = bubble
	hint_label.text = "Новая мысль: " + thoughts.get_title(thought_id)

func _on_thought_removed(thought_id: String) -> void:
	if _bubbles.has(thought_id):
		var bubble: ThoughtBubble = _bubbles[thought_id]
		if _selected_bubble == bubble:
			_selected_bubble = null
		bubble.queue_free()
		_bubbles.erase(thought_id)

func _on_bubble_dropped(source_id: String, target_id: String) -> void:
	_clear_selection()
	var result: String = thoughts.combine(source_id, target_id)
	if not result.is_empty():
		hint_label.text = "Озарение: " + thoughts.get_title(result)

func _on_bubble_clicked(bubble: ThoughtBubble) -> void:
	if _selected_bubble == null:
		_selected_bubble = bubble
		bubble.set_selected(true)
		UiDialogue.show_hint("[color=cyan]" + thoughts.get_title(bubble.thought_id) + ":[/color] " + thoughts.get_description(bubble.thought_id), THOUGHT_VOICE)
	elif _selected_bubble == bubble:
		_clear_selection()
		UiDialogue.clear()
	else:
		var first_id: String = _selected_bubble.thought_id
		var second_id: String = bubble.thought_id
		_clear_selection()
		var result: String = thoughts.combine(first_id, second_id)
		if not result.is_empty():
			UiDialogue.show_hint("[color=yellow]Озарение![/color] " + thoughts.get_description(result), THOUGHT_VOICE)

func _on_combination_failed(_a: String, _b: String) -> void:
	UiDialogue.show_hint("[shake]Нет, эти мысли никак не складываются...[/shake]", THOUGHT_VOICE)

func _clear_selection() -> void:
	if _selected_bubble:
		_selected_bubble.set_selected(false)
		_selected_bubble = null
