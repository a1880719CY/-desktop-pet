extends Node2D

var processID: int
@export var ai_url:String = "http://127.0.0.1:11434/api/generate"
@export var model ="tutel:latest"

@export var p_bar_speed = 3

#signal for other action
signal calender_mode
signal back_to_menu
signal move_mode(is_moving_mode:bool)

var body_template = {
	"model": model,
	"prompt": "Hello, how are you?"
}

enum pet_mode{
	REPLY = 0,
	INPUT = 1,
	BUTTON_MENU = 2,
	LOADING = 3,
	MOVING = 4
}

# pet parameter
var current_state = pet_mode.BUTTON_MENU
var is_loading:bool = false
var is_moving_mode:bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_tree().set_auto_accept_quit(false)
	get_parent().get_parent().connect("ending_move_mode", back_to_normal)
	var output := []
	processID = OS.create_process("ollama", ["serve"])
	print(processID)
	var exit_code = OS.execute("ollama", ["list"], output)
	if exit_code == 0:
		print(output)
		# proces bar setting
		$HTTPRequest.request_completed.connect(_on_http_request_completed)
	else:
		print(exit_code)
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_pressed("confirm"):
		if current_state == pet_mode.REPLY:
			input_mode()
	elif current_state == pet_mode.LOADING && is_loading:
		loading_screen_process(delta)
	elif Input.is_action_pressed("escape") && current_state != pet_mode.LOADING:
		if current_state == pet_mode.MOVING:
			move_mode.emit(false)
		button_mode()
	pass
	
func _on_move_button_pressed() -> void:
	current_state = pet_mode.MOVING
	move_mode.emit(true)
	visible = false
	pass # Replace with function body.

func _on_chat_button_pressed() -> void:
	input_mode()
	pass # Replace with function body.

func _on_calender_button_pressed() -> void:
	$Sprite2D/MarginContainer/Button_HBoxContainer.visible = false
	calender_mode.emit()
	pass # Replace with function body.
	
# ai related
func _on_http_request_completed(_result, _response_code, _headers, body):
	print("recieved and start doing stuff")
	var text = body.get_string_from_utf8()
	var lines = text.split("\n", false)
	var full_response = ""
	for line in lines:
		var json = JSON.new()
		var error = json.parse(line)
		if error == OK:
			var data_received = json.data
			if data_received.has("response"):
				full_response += str(data_received["response"])
			else:
				print("Unexpected data")
		else:
			print("JSON Parse Error: ", json.get_error_message(), " in ", line, " at line ", json.get_error_line())
	talk(full_response)
	loading_reset()
	pass
	
func _on_text_edit_gui_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ENTER:
			body_template["prompt"] = $Sprite2D/MarginContainer/text_showing_MarginContainer/ScrollContainer/VBoxContainer/TextEdit.text
			var body = JSON.stringify(body_template)
			$Sprite2D/MarginContainer/text_showing_MarginContainer/ScrollContainer/VBoxContainer/TextEdit.clear()
			var result = $HTTPRequest.request(ai_url,[],HTTPClient.METHOD_POST, body)
			if result != OK:
				print("Request failed: ", result)
			else:
				print("sending message")
				load_mode()
	pass # Replace with function body.
	
# action function
func button_mode() -> void:
	back_to_menu.emit()
	current_state = pet_mode.BUTTON_MENU
	$Sprite2D/MarginContainer/text_showing_MarginContainer.visible = false
	$Sprite2D/MarginContainer/Loading_Control.visible = false
	$Sprite2D/MarginContainer/adding_event_VBoxContainer.visible = false
	$Sprite2D/MarginContainer/Button_HBoxContainer.visible = true
	pass
	
func reply_mode() -> void:
	current_state = pet_mode.REPLY
	$Sprite2D/MarginContainer/Button_HBoxContainer.visible = false
	$Sprite2D/MarginContainer/Loading_Control.visible = false
	$Sprite2D/MarginContainer/text_showing_MarginContainer.visible = true
	$Sprite2D/MarginContainer/text_showing_MarginContainer/ScrollContainer/VBoxContainer/TextEdit.visible = false
	$Sprite2D/MarginContainer/text_showing_MarginContainer/ScrollContainer/VBoxContainer/reply_box.visible = true
	pass
	
func input_mode() -> void:
	current_state = pet_mode.INPUT
	$Sprite2D/MarginContainer/Button_HBoxContainer.visible = false
	$Sprite2D/MarginContainer/Loading_Control.visible = false
	$Sprite2D/MarginContainer/text_showing_MarginContainer.visible = true
	$Sprite2D/MarginContainer/text_showing_MarginContainer/ScrollContainer/VBoxContainer/reply_box.visible = false
	$Sprite2D/MarginContainer/text_showing_MarginContainer/ScrollContainer/VBoxContainer/TextEdit.visible = true
	pass

func load_mode()-> void:
	current_state = pet_mode.LOADING
	$Sprite2D/MarginContainer/Button_HBoxContainer.visible = false
	$Sprite2D/MarginContainer/text_showing_MarginContainer.visible = false
	$Sprite2D/MarginContainer/Loading_Control.visible = true
	is_loading = true
	pass
	
func talk(content:String) ->void:
	$Sprite2D/MarginContainer/text_showing_MarginContainer/ScrollContainer/VBoxContainer/reply_box.text = content
	reply_mode()
	pass
	
func loading_screen_process(_delta: float):
	print("doing loading screen stuff")
	var changes:float = ($Sprite2D/MarginContainer/Loading_Control/TextureProgressBar.max_value - $Sprite2D/MarginContainer/Loading_Control/TextureProgressBar.value) * _delta * p_bar_speed
	print(changes)
	print($Sprite2D/MarginContainer/Loading_Control/TextureProgressBar.value)
	if changes > 0.5:
		$Sprite2D/MarginContainer/Loading_Control/TextureProgressBar.value += changes
		print($Sprite2D/MarginContainer/Loading_Control/TextureProgressBar.value)
	else:
		is_loading = false
	pass

func loading_reset() -> void:
	$Sprite2D/MarginContainer/Loading_Control/TextureProgressBar.value = $Sprite2D/MarginContainer/Loading_Control/TextureProgressBar.min_value
	pass
	
func back_to_normal()->void:
	visible = true
	move_mode.emit(false)
	button_mode()
	pass
# system related
func kill_ollama_server() -> void:
	var count:int = 0;
	while true:
		var result = OS.kill(processID)
		if result == 0:
			print("kill success")
			break
		elif count == 10:
			print("kill too much time, giving up...")
			break
		else:
			print("kill failed, retrying...")
			count += 1
			await get_tree().create_timer(1.0).timeout
		
func _notification(event):
	if event == NOTIFICATION_WM_CLOSE_REQUEST:
		print("quiting")
		kill_ollama_server()
		get_tree().quit() # default behavior
