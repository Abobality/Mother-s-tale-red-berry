extends CanvasLayer

signal dialogue_started
signal dialogue_finished
signal action_triggered(action_name: String)

@onready var panel: PanelContainer = $Panel
@onready var text_label: RichTextLabel = $Panel/Box/Text
@onready var choices_box: VBoxContainer = $Panel/Box/Choices
@onready var voice_player: AudioStreamPlayer = $Voice

var is_active: bool = false

var _line_id: int = 0
var _is_typing: bool = false
var _skip_requested: bool = false
var _nodes: Dictionary = {}
var _current_next: String = ""
var _current_action: Variant = null
var _default_voice: VoiceProfile
var _action_handler: Callable = Callable()

func _ready() -> void:
	panel.gui_input.connect(_on_panel_gui_input)

func play_id(dialogue_id: String, on_action: Callable = Callable(), start_id: String = "start") -> void:
	var entry: Dictionary = DialogueDB.get_dialogue(dialogue_id)
	if entry.is_empty():
		push_warning("Диалог не найден: " + dialogue_id)
		return

	_action_handler = on_action
	_nodes = entry.get("nodes", {})
	_default_voice = entry.get("default_voice", null)

	if not is_active:
		is_active = true
		dialogue_started.emit()

	_play_node(start_id)

func clear() -> void:
	_line_id += 1
	_is_typing = false
	_nodes = {}
	_current_next = ""
	_current_action = null
	_action_handler = Callable()
	text_label.clear()
	for child in choices_box.get_children():
		child.queue_free()

	if is_active:
		is_active = false
		dialogue_finished.emit()

func _play_node(node_id: String) -> void:
	if node_id.is_empty() or not _nodes.has(node_id):
		clear()
		return

	var data: Dictionary = _nodes[node_id]
	var profile: VoiceProfile = data.get("voice", _default_voice)
	var bbcode_text: String = data.get("text", "")
	var choices: Array = data.get("choices", [])
	_current_next = data.get("next", "")
	_current_action = data.get("action", null)

	_line_id += 1
	var my_id := _line_id
	_is_typing = true
	_skip_requested = false

	for child in choices_box.get_children():
		child.queue_free()

	if profile and profile.font:
		text_label.add_theme_font_override("normal_font", profile.font)
	if profile:
		text_label.add_theme_font_size_override("normal_font_size", profile.font_size)

	text_label.parse_bbcode(bbcode_text)
	text_label.visible_characters = 0

	var plain := text_label.get_parsed_text()
	for i in range(plain.length()):
		if my_id != _line_id:
			return
		if _skip_requested:
			text_label.visible_characters = plain.length()
			break

		text_label.visible_characters = i + 1
		var ch := plain[i]

		if profile and not ch in [" ", "\n", ".", ",", "!", "?", ":", ";", "—", "-"] and not profile.voice_blips.is_empty():
			voice_player.stream = profile.voice_blips.pick_random()
			voice_player.pitch_scale = randf_range(profile.pitch_min, profile.pitch_max)
			voice_player.play()

		var wait_time := profile.char_delay if profile else 0.035
		if ch in [".", "!", "?"]:
			wait_time *= 6.0
		elif ch in [",", ";", ":"]:
			wait_time *= 3.0
		await get_tree().create_timer(wait_time).timeout

	if my_id != _line_id:
		return

	_is_typing = false

	for item in choices:
		var btn := Button.new()
		btn.text = item["label"]
		var next_id: String = item.get("next", "")
		var btn_action: Variant = item.get("action", null)
		btn.pressed.connect(func() -> void:
			_run_action(btn_action)
			_play_node(next_id)
		)
		choices_box.add_child(btn)

func _run_action(action: Variant, saved_handler: Callable = _action_handler) -> void:
	if action is Callable and action.is_valid():
		action.call()
	elif action is String and not action.is_empty():
		action_triggered.emit(action)
		if saved_handler.is_valid():
			saved_handler.call(action)

func _on_panel_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _is_typing:
			_skip_requested = true
		elif choices_box.get_child_count() == 0 and not _nodes.is_empty():
			_run_action(_current_action)
			_play_node(_current_next)
