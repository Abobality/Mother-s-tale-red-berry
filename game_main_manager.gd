extends Node2D



func _ready() -> void:
	events.enter_to_home.connect(func() -> void: get_tree().change_scene_to_file("res://maps/map_podezd.tscn"))
	
