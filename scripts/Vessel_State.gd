extends Node

signal time_changed(current_time: float, max_time: float)
signal time_expired

@export var max_time: float = 100.0


var time: float = 100.0
var is_expired: bool = false

func _ready() -> void:
	reset()

func reset() -> void:
	time = max_time
	is_expired = false
	time_changed.emit(time, max_time)

func spend_time(amount: float) -> void:
	if is_expired or amount <= 0.0:
		return

	time = maxf(0.0, time - amount)
	time_changed.emit(time, max_time)

	if time <= 0.0:
		is_expired = true
		time_expired.emit()

func add_time(amount: float) -> void:
	if amount <= 0.0:
		return

	time = minf(max_time, time + amount)
	if time > 0.0:
		is_expired = false
	time_changed.emit(time, max_time)
