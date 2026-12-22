extends PanelContainer
class_name ThoughtBubble

signal clicked(bubble: ThoughtBubble)
signal dropped_onto(source_id: String, target_id: String)

@onready var title_label: Label = $TitleLabel

var thought_id: String = ""
var _float_tween: Tween
var _is_dragging: bool = false
var _drag_moved: bool = false
var _drag_offset: Vector2 = Vector2.ZERO
var _press_pos: Vector2 = Vector2.ZERO

func setup(id: String) -> void:
	thought_id = id
	title_label.text = thoughts.get_title(id)
	tooltip_text = thoughts.get_description(id)
	_start_floating()

func set_selected(selected: bool) -> void:
	modulate = Color(1.3, 1.3, 0.8) if selected else Color.WHITE

func _start_floating() -> void:
	if _float_tween:
		_float_tween.kill()
	var start_y: float = position.y
	var offset: float = randf_range(4.0, 8.0)
	var duration: float = randf_range(1.2, 2.0)
	_float_tween = create_tween().set_loops()
	_float_tween.tween_property(self, "position:y", start_y - offset, duration).set_trans(Tween.TRANS_SINE)
	_float_tween.tween_property(self, "position:y", start_y + offset, duration).set_trans(Tween.TRANS_SINE)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_is_dragging = true
			_drag_moved = false
			_press_pos = event.global_position
			_drag_offset = global_position - event.global_position
			move_to_front() # поднимаем перетаскиваемую ягоду поверх остальных
			if _float_tween:
				_float_tween.kill()
		elif _is_dragging:
			_is_dragging = false
			if not _drag_moved:
				clicked.emit(self)
			else:
				_check_overlap_and_combine()
			_start_floating()

	elif event is InputEventMouseMotion and _is_dragging:
		if not _drag_moved and event.global_position.distance_to(_press_pos) > 6.0:
			_drag_moved = true
		if _drag_moved:
			global_position = event.global_position + _drag_offset
			_clamp_inside_parent()

func _clamp_inside_parent() -> void:
	var parent_ctrl := get_parent() as Control
	if parent_ctrl:
		position.x = clampf(position.x, 0.0, maxf(0.0, parent_ctrl.size.x - size.x))
		position.y = clampf(position.y, 0.0, maxf(0.0, parent_ctrl.size.y - size.y))

func _check_overlap_and_combine() -> void:
	var parent_node := get_parent()
	if not parent_node:
		return

	var my_rect: Rect2 = get_global_rect().grow(-12.0) 
	for sibling in parent_node.get_children():
		if sibling != self and sibling is ThoughtBubble:
			var other := sibling as ThoughtBubble
			if my_rect.intersects(other.get_global_rect()):
				var my_id: String = thought_id
				dropped_onto.emit(my_id, other.thought_id)
				if thoughts.has(my_id):
					thoughts.remove(my_id)
					thoughts.add(my_id)
				return
