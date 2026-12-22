extends Node

signal thought_added(thought_id: String)
signal thought_removed(thought_id: String)
signal combination_failed(thought_a: String, thought_b: String)

const COMBINE_TIME_COST: float = 5.0

const THOUGHT_DEFS: Dictionary = {
	"know_crowbar_trick": {
		"title": "Трюк с ломом",
		"desc": "Символ с таблички подсказывает, как поддеть засов.",
	},
	"door_locked": {
		"title": "Запертая дверь",
		"desc": "Дверь заклинило. Нужен способ открыть её.",
	},
	"crowbar_symbol": {
		"title": "Символ на снегу",
		"desc": "Кто-то начертил контур лома рядом со входом.",
	},
}

const RECIPES: Dictionary = {
	"crowbar_symbol+door_locked": {
		"result": "know_crowbar_trick",
		"consume": false, 
	},
}

var active_thoughts: Dictionary = {
	"door_locked": true,
	"crowbar_symbol" : true
}

func add(thought_id: String) -> void:
	if not active_thoughts.has(thought_id):
		active_thoughts[thought_id] = true
		thought_added.emit(thought_id)

func remove(thought_id: String) -> void:
	if active_thoughts.erase(thought_id):
		thought_removed.emit(thought_id)

func has(thought_id: String) -> bool:
	return active_thoughts.has(thought_id)

func get_title(thought_id: String) -> String:
	var info: Dictionary = THOUGHT_DEFS.get(thought_id, {})
	return info.get("title", thought_id)

func get_description(thought_id: String) -> String:
	var info: Dictionary = THOUGHT_DEFS.get(thought_id, {})
	return info.get("desc", "")


func combine(thought_a: String, thought_b: String) -> String:
	if thought_a == thought_b:
		return ""
	if not has(thought_a) or not has(thought_b):
		return ""

	# Списываем время за попытку скрестить две мысли
	VesselState.spend_time(COMBINE_TIME_COST)

	var pair: Array[String] = [thought_a, thought_b]
	pair.sort()
	var key: String = pair[0] + "+" + pair[1]

	if not RECIPES.has(key):
		combination_failed.emit(thought_a, thought_b)
		return ""

	var recipe: Dictionary = RECIPES[key]
	var result_id: String = recipe.get("result", "")

	if recipe.get("consume", false):
		remove(thought_a)
		remove(thought_b)

	add(result_id)
	return result_id
