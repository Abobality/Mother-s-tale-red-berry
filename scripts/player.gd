extends CharacterBody2D

@onready var animator = $AnimationPlayer
@onready var sprite =$Sprite2D

@export var walk_time_cost: float = 2.0 
@export var snow_steps: AudioStream
@export var default_steps: AudioStream

enum STATES {
	IDLE,
	MOVE,
	TALK
}

var state = STATES.IDLE
var move_stack: Array[StringName] = []

const ACTIONS: Dictionary = {
	&"ui_left": Vector2.LEFT,
	&"ui_right": Vector2.RIGHT,
	&"ui_up": Vector2.UP,
	&"ui_down": Vector2.DOWN,
}

func _ready() -> void:
	UiDialogue.dialogue_started.connect(func() -> void:
		state = STATES.TALK
		move_stack.clear()
	)
	UiDialogue.dialogue_finished.connect(func() -> void:
		state = STATES.IDLE if move_stack.is_empty() else STATES.MOVE
	)
	VesselState.time_expired.connect(func() -> void: 
		queue_free()
		print("end")
	)

func _unhandled_input(event: InputEvent) -> void:
	for action: StringName in ACTIONS:
		if event.is_action_pressed(action) and not move_stack.has(action):
			move_stack.append(action)
		elif event.is_action_released(action):
			move_stack.erase(action)
		
	if state != STATES.TALK:
		state = STATES.IDLE if move_stack.is_empty() else STATES.MOVE

func _physics_process(_delta: float) -> void:
	change_state(_delta)
	

func change_state(delta) -> void:
	match state:
		STATES.IDLE:
			idle_state()
		STATES.MOVE:
			move_state(delta)
			animate_move()
		STATES.TALK:
			idle_state()


func idle_state() -> void:
	velocity = Vector2.ZERO
	animator.stop()
	sprite.frame_coords.x = 1

func move_state(delta) -> void:
	var direction: Vector2 = Vector2.ZERO
	if not move_stack.is_empty():
		direction = ACTIONS[move_stack.back()]

	velocity = direction * global_player_stats.SPEED
	move_and_slide()
	if get_real_velocity().length() > 1.0:
		VesselState.spend_time(walk_time_cost * delta)
	

func animate_move() -> void:
	if move_stack.is_empty():
		return
		
	var current_action: StringName = move_stack.back()
	
	match current_action:
		&"ui_down":
			animator.play("move_down")
		&"ui_up":
			animator.play("move_up")
		&"ui_left":
			animator.play("move_left")
		&"ui_right":
			animator.play("move_right")
