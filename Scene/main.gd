extends Node2D

@export var window_width:int = 400
@export var window_length:int = 300
@export var speed:int = 2
@export var power:int = 4

@onready var turtle = $Tutel

var can_drag = false
var cursor_follow = false
var are_ready = false
var distance_map = {
	"top" : 0,
	"left" : 0,
	"right" : 0,
	"bottom" : 0
}

signal emergency_stop
signal move_direction(direction:String)
signal ending_move_mode

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Tutel/word_bubble.move_mode.connect(main_move_cursor_control)
	assign_distance_map()
	get_window().size = Vector2(window_width, window_length)
	#get_window().position = Vector2(window_width, window_length)
	get_tree().get_root().set_transparent_background(true)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP,true)
	$Tutel.word_bubble.visible = false
	are_ready = true
	pass # Replace with function body.
	
func assign_distance_map():
	distance_map["top"] = $Tutel.position.y
	distance_map["bottom"] = window_length - $Tutel.position.y
	distance_map["left"] = $Tutel.position.x
	distance_map["right"] = window_width - $Tutel.position.x

func _on_tutel_move(movement: Vector2i) -> void:
	#print(movement)
	get_window().position +=  movement
	pass # Replace with function body.
	
func _process(_delta: float) -> void:
	if cursor_follow:
		if Input.is_action_pressed("left_click"):
			ending_move_mode.emit()
		else:
			var movement:Vector2i = speed_calculation(get_viewport().get_mouse_position())
			if movement.x == 0 && movement.y == 0:
				emergency_stop.emit()
			elif movement.x > 0:
				move_direction.emit("right")
			else:
				move_direction.emit("left")
			_on_tutel_move(movement)
	pass
	
func speed_calculation(cursor_position:Vector2) ->Vector2i:
	var distence_y = cursor_position.y - $Tutel.position.y
	var distence_x = cursor_position.x - $Tutel.position.x
	var movement_y:float
	var movement_x:float
	if distence_y < 0:
		movement_y = -pow((distence_y/distance_map["top"])* speed, power)
	else:
		movement_y = pow((distence_y/distance_map["bottom"])* speed, power)
	if distence_x < 0:
		movement_x = -pow((distence_x/distance_map["left"])* speed, power)
	else:
		movement_x = pow((distence_x/distance_map["right"])* speed, power)
	
	return Vector2i(ceil(movement_x), ceil(movement_y))

func _notification(event):
	match event:
		NOTIFICATION_WM_MOUSE_EXIT:
			if not cursor_follow && are_ready:
				$word_appear_Timer.start()
				print('Mouse left window')
		NOTIFICATION_WM_MOUSE_ENTER:
			if not cursor_follow && are_ready:
				turtle.word_bubble.visible = true
				$word_appear_Timer.stop()
				print('Mouse entered window')
#if Input.is_action_pressed("left_click"):
		#var newPosition = get_global_mouse_position()
		#position = newPosition

func main_move_cursor_control(is_moving_mode):
	print("Main recived " + str(is_moving_mode))
	cursor_follow = is_moving_mode
	pass
	
func _on_word_appear_timer_timeout() -> void:
	$Tutel.word_bubble.visible = false
	pass # Replace with function body.
