extends Node2D

const SCENE_ROUTES: Dictionary = {
	&"enter_to_home_floor1": "res://maps/map_podezd.tscn",
	&"enter_to_home_floor2": "res://maps/map_podezd_floor_2.tscn",
	&"enter_to_home_floor3": "res://maps/map_podezd_floor_3.tscn",
	&"enter_to_old": "res://maps/map_old_man_aparts.tscn",
	&"enter_to_girl": "res://maps/map_girl_aparts.tscn",
}

var _current_map: Node = null

func _ready() -> void:
	for sig_name: StringName in SCENE_ROUTES:
		if events.has_signal(sig_name):
			var scene_path: String = SCENE_ROUTES[sig_name]
			events.connect(sig_name, func() -> void: change_map(scene_path))

	# Загружаем стартовую карту при запуске игры
	change_map("res://maps/map_street.tscn")

func change_map(scene_path: String) -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)

	if is_instance_valid(_current_map):
		_current_map.queue_free()

	var packed: PackedScene = load(scene_path)
	if packed:
		_current_map = packed.instantiate()
		call_deferred("add_child", _current_map)
