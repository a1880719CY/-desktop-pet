extends Node2D

@export var default_action: Action
@export var speed:Vector2i

@onready var word_bubble = $word_bubble

#for move button
var fish_arrow = load("res://Images/Button/move_button.png")

#initalize action of the pet
var standing_action: Action = preload('res://Resource/Action/standing.tres')
var sleeping_action: Action = preload('res://Resource/Action/sleeping.tres')
var get_down_action: Action = preload('res://Resource/Action/get_down.tres')
var get_up_action: Action = preload('res://Resource/Action/get_up.tres')
var walk_left_action: Action = preload('res://Resource/Action/walk_left.tres')
var walk_right_action: Action = preload('res://Resource/Action/walk_right.tres')

var action_list = {
	"standing" = standing_action,
	"sleeping" = sleeping_action,
	"get_down" = get_down_action,
	"get_up" = get_up_action,
	"walk_left" = walk_left_action,
	"walk_right" = walk_right_action
}

var currect_action: Action

#signal
signal move(movement: Vector2i)

#function
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_tree().get_root().set_transparent_background(true)
	get_parent().connect("emergency_stop", immediate_stand)
	get_parent().connect("move_direction", immediate_move)
	get_parent().connect("ending_move_mode", back_to_normal)
	currect_action = default_action
	$AnimatedSprite2D.animation = default_action.name
	$Action_timer.wait_time = default_action.duration
	$AnimatedSprite2D.play()
	$Action_timer.start()
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if currect_action.action_state == Action.State.LEFT:
		move.emit(-speed)
		#position += Vector2(-1, 0) * speed * delta
	elif currect_action.action_state == Action.State.RIGHT:
		move.emit(speed)
		#position += Vector2(1, 0) * speed * delta
	pass

func _on_action_timer_timeout() -> void:
	var rng := RandomNumberGenerator.new()
	var next_action_index = rng.randi_range(0,currect_action.next_actions.size() - 1 )
	currect_action = action_list[currect_action.next_actions[next_action_index]]
	$AnimatedSprite2D.animation = currect_action.name
	$Action_timer.wait_time = currect_action.duration
	$Action_timer.start()
	
	pass # Replace with function body.
	
func immediate_stand() ->void:
	$Action_timer.stop()
	currect_action = standing_action
	$AnimatedSprite2D.animation = currect_action.name
	$Action_timer.wait_time = currect_action.duration
	pass
	
func immediate_move(direction:String):
	$Action_timer.stop()
	if direction == "right":
		currect_action = walk_right_action
	elif direction == "left":
		currect_action = walk_left_action
	else:
		print("bugged in movement")
	$AnimatedSprite2D.animation = currect_action.name
	$Action_timer.wait_time = currect_action.duration
	pass

func back_to_normal():
	$Action_timer.stop()
	currect_action = standing_action
	$AnimatedSprite2D.animation = currect_action.name
	$Action_timer.wait_time = currect_action.duration
	$Action_timer.start()
	_on_word_bubble_move_mode(false)
	pass
	
func _on_word_bubble_move_mode(is_moving_mode) -> void:
	if is_moving_mode:
		Input.set_custom_mouse_cursor(fish_arrow)
	else:
		Input.set_custom_mouse_cursor(null)
	pass # Replace with function body.
