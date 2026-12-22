extends CanvasLayer

signal dialogue_started
signal dialogue_finished
signal action_triggered(action_name: String)

@onready var text_label: RichTextLabel = $Panel/Box/Text
@onready var choices_box: VBoxContainer = $Panel/Box/Choices
@onready var voice_player: AudioStreamPlayer = $Voice

var is_active: bool = false

var _line_id: int = 0
var _is_typing: bool = false
var _skip_requested: bool = false
var _can_advance: bool = false
var _nodes: Dictionary = {}
var _current_next: String = ""
var _current_action: Variant = null
var _default_voice: VoiceProfile
var _action_handler: Callable = Callable()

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
	_can_advance = false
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

func _input(event: InputEvent) -> void:
	if not is_active or not _can_advance:
		return

	var is_left_click: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	var is_confirm_key: bool = event.is_action_pressed("ui_accept")

	if is_left_click or is_confirm_key:
		if _is_typing:
			get_viewport().set_input_as_handled()
			_skip_requested = true
		elif choices_box.get_child_count() == 0 and not _nodes.is_empty():
			get_viewport().set_input_as_handled()
			var handler: Callable = _action_handler
			var action: Variant = _current_action
			var next_id: String = _current_next
			_play_node(next_id)
			_run_action(action, handler)


func _play_node(node_id: String) -> void:
	if node_id.is_empty() or node_id == "END" or not _nodes.has(node_id):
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
	_can_advance = false

	for child in choices_box.get_children():
		child.queue_free()

	if profile and profile.font:
		text_label.add_theme_font_override("normal_font", profile.font)
	if profile:
		text_label.add_theme_font_size_override("normal_font_size", profile.font_size)

	text_label.parse_bbcode(bbcode_text)
	text_label.visible_characters = 0

	# Ждём 1 кадр, чтобы стартовый клик по объекту не пропустил начало текста
	await get_tree().process_frame
	if my_id != _line_id:
		return
	_can_advance = true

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

	for item: Dictionary in choices:
		var req_thought: String = item.get("req_thought", "")
		if not req_thought.is_empty() and not thoughts.has(req_thought):
			continue

		var hide_thought: String = item.get("hide_if_thought", "")
		if not hide_thought.is_empty() and thoughts.has(hide_thought):
			continue

		var btn := Button.new()
		btn.text = item["label"]
		var next_id: String = item.get("next", "")
		var btn_action: Variant = item.get("action", null)
		btn.pressed.connect(func() -> void:
			var handler: Callable = _action_handler
			_play_node(next_id)
			_run_action(btn_action, handler)
		)
		choices_box.add_child(btn)


func _run_action(action: Variant, saved_handler: Callable = _action_handler) -> void:
	if action is Callable and action.is_valid():
		action.call()
	elif action is String and not action.is_empty():
		action_triggered.emit(action)
		if saved_handler.is_valid():
			saved_handler.call(action)

func show_hint(bbcode_text: String, profile: VoiceProfile = null) -> void:
	# Если сейчас идёт полноценный сюжетный диалог с кнопками — не перебиваем его
	if is_active:
		return

	_line_id += 1
	var my_id := _line_id
	_is_typing = false
	_nodes = {}
	_current_next = ""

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

		text_label.visible_characters = i + 1
		var ch := plain[i]

		if profile and not ch in [" ", "\n", ".", ",", "!", "?", ":", ";", "—", "-"] and not profile.voice_blips.is_empty():
			voice_player.stream = profile.voice_blips.pick_random()
			voice_player.pitch_scale = randf_range(profile.pitch_min, profile.pitch_max)
			voice_player.play()

		var wait_time := profile.char_delay if profile else 0.025
		await get_tree().create_timer(wait_time).timeout
