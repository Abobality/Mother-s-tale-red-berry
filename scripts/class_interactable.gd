extends Area2D
class_name Interactable

static var _hover_count: int = 0
var _is_hovered: bool = false

func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _exit_tree() -> void:
	if _is_hovered:
		_set_hovered(false)

func _input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if UiDialogue.is_active:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_interact()


func _interact() -> void:
	pass

func _on_mouse_entered() -> void:
	_set_hovered(true)

func _on_mouse_exited() -> void:
	_set_hovered(false)

func _set_hovered(hovered: bool) -> void:
	if _is_hovered == hovered:
		return
	_is_hovered = hovered
	_hover_count = maxi(0, _hover_count + (1 if hovered else -1))
	var shape := Input.CURSOR_POINTING_HAND if _hover_count > 0 else Input.CURSOR_ARROW
	Input.set_default_cursor_shape(shape)
