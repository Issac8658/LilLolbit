extends Control
class_name LolbitController

@onready var window := get_window()

@export var hitbox : Control
@export var animator : AnimationTree
@export var center : Node2D
@export var tail_sprite : AnimatedSprite2D
@export var settings_window : Window
@export var exit_button : Button

var state_machine : AnimationNodeStateMachinePlayback;

var pressed := false
var move_offset : Vector2
var move_started := false
var old_position : Vector2i
var animation_blend_position : Vector2
var position_y : float
var velocity_y : float = 0

var tail_time = 0

func _ready() -> void:
	state_machine = animator.get("parameters/StateMachine/playback")
	animator.active = true
	
	var free_area := DisplayServer.screen_get_usable_rect()
	window.position.y = free_area.position.y + free_area.size.y - window.size.y
	position_y = window.position.y
	old_position = window.position
	
	window.close_requested.connect(exit)
	exit_button.pressed.connect(exit)
	state_machine.state_finished.connect(func(state):
		if state == "exit":
			get_tree().quit()
	)
	
	tail_sprite.animation_finished.connect(func():
		tail_sprite.frame = 0
	)
	
	hitbox.gui_input.connect(func(event):
		if event is InputEventMouseButton:
			if (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
				if !move_started:
					if !event.pressed:
						settings_window.visible = !settings_window.visible
						settings_window.mode = Window.MODE_WINDOWED
					return
			pressed = event.pressed
			if pressed:
				move_offset = (center.position - get_local_mouse_position()) * Settings.lolbit_scale
			else:
				if !move_started:
					giggle()
				move_started = false
		elif event is InputEventMouseMotion:
			if pressed:
				move_started = true
	)

func _process(delta: float) -> void:
	if move_started:
		move_offset *= 0.9
		window.position = Vector2(DisplayServer.mouse_get_position()) + move_offset - center.position * Settings.lolbit_scale
		
		animation_blend_position = animation_blend_position.clampf(-1, 1)
		velocity_y = 0
		position_y = window.position.y
	else:
		velocity_y += delta * 9.18
		position_y += velocity_y
		var free_area := DisplayServer.screen_get_usable_rect()
		position_y = min(position_y, free_area.position.y + free_area.size.y - window.size.y)
		@warning_ignore("narrowing_conversion")
		window.position.y = position_y
	
	tail_time -= delta
	if tail_time <= 0:
		tail_sprite.play()
		tail_time = randf_range(1.5, 10.0)
	
	animation_blend_position += Vector2(window.position - old_position) * 0.01
	old_position = window.position

	animator.set("parameters/Moving/blend_position", animation_blend_position)
	animation_blend_position *= 0.95
	

func giggle() -> void:
	state_machine.travel("giggle" + str(randi_range(1, 3)))

func exit() -> void:
	state_machine.travel("exit")
