extends VBoxContainer

@export var template_node:CheckBox
@export var neccesary_node:Array
@export var event_entering_title:String
@export var event_showing_title:String

var save_load_control
var event_storage:Array
var tempEventStorage:Dictionary

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	save_load_control = SaverLoader.new()
	event_storage = save_load_control.load_game()
	neccesary_node = [$Event_showing_ScrollContainer/VBoxContainer/Template_CheckBox, $Event_showing_ScrollContainer/VBoxContainer/TextEdit, $Event_showing_ScrollContainer/VBoxContainer/Title]
	pass # Replace with function body.

func delete_event(Unix:int) -> void:
	for i in range(event_storage.size()):
		if event_storage[i].Unix == Unix:
			event_storage.remove_at(i)
			updating_storing_file()
			show_event()
			return
	print("encounter bugged when deleting event: event not exist")
	pass
	
func show_event() -> void:
	var template_checkbox = template_node
	clear_children(template_checkbox.get_parent())
	for event in event_storage:
		var new_Event_Node = template_checkbox.duplicate()

		new_Event_Node.name = str(event.Unix)
		new_Event_Node.text = "Event Date: " + event.day + "/" + event.month + "/" + event.year + "\n" + "Event Description: " + event.event		#change later to change the text showing
		new_Event_Node.pressed.connect(delete_event.bind(event.Unix))
		new_Event_Node.visible = true

		template_checkbox.get_parent().add_child(new_Event_Node)
	
func clear_children(parent: Node):
	for child in parent.get_children():
		if child in neccesary_node:
			continue
		child.queue_free()
		
func updating_storing_file():
	
	save_load_control.save_game(event_storage)
	pass
	
#mode of the calender function
func edit_date_mode() ->void:
	$Choice_menu_HBoxContainer.visible = false
	$Event_showing_ScrollContainer.visible = false
	$Current_select.visible = true
	$MenuBar.visible = true
	pass
	
func edit_event_mode() ->void:
	$Current_select.visible = false
	$MenuBar.visible = false
	$Choice_menu_HBoxContainer.visible = false
	$Event_showing_ScrollContainer/VBoxContainer/Title.text = event_entering_title
	$Event_showing_ScrollContainer/VBoxContainer/Title.visible = true
	$Event_showing_ScrollContainer/VBoxContainer/TextEdit.visible = true
	$Event_showing_ScrollContainer.visible = true
	pass
	
func show_event_mode() ->void:
	$Current_select.visible = false
	$MenuBar.visible = false
	$Choice_menu_HBoxContainer.visible = false
	$Event_showing_ScrollContainer/VBoxContainer/TextEdit.visible = false
	$Event_showing_ScrollContainer/VBoxContainer/Title.text = event_showing_title
	$Event_showing_ScrollContainer/VBoxContainer/Title.visible = true
	show_event()
	$Event_showing_ScrollContainer.visible = true
	pass

func menu_mode()->void:
	$Current_select.visible = false
	$MenuBar.visible = false
	$Event_showing_ScrollContainer.visible = false
	$Choice_menu_HBoxContainer.visible = true
	pass
	
#signal function
func _on_text_edit_gui_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ENTER:
			tempEventStorage.event = $Event_showing_ScrollContainer/VBoxContainer/TextEdit.text
			event_storage.append(tempEventStorage)
			updating_storing_file()
			show_event_mode()
			pass
	pass # Replace with function body.

func _on_menu_bar_comfirm_date(day: String, month: String, year: String, unix: int) -> void:
	tempEventStorage = {
		"day": day,
		"month": month,
		"year": year,
		"event": "",
		"Unix": unix
	}
	edit_event_mode()
	pass # Replace with function body.

func _on_check_button_pressed() -> void:
	show_event_mode()
	pass # Replace with function body.

func _on_add_button_pressed() -> void:
	edit_date_mode()
	pass # Replace with function body.

func _on_word_bubble_calender_mode() -> void:
	visible = true
	menu_mode()
	pass # Replace with function body.

func _on_word_bubble_back_to_menu() -> void:
	var template_checkbox = template_node
	clear_children(template_checkbox.get_parent())
	pass # Replace with function body.
