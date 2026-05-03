extends MenuBar

@export var num_day_limit:int = 31
@export var num_month_limit:int = 12
@export var num_year_limit:int = 30
@export var showing_node:Label

var now:int

var selected_date:String = "NA"
var selected_month:String = "NA"
var selected_year:String = "NA"

signal comfirm_date(day:String, month:String, year:String, unix: int)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	now = int(Time.get_unix_time_from_system())
	var curret_year =  Time.get_datetime_dict_from_unix_time(now)
	for day in range(num_day_limit):
		$Date.add_item(str(day + 1))
	$Date.index_pressed.connect(show_select.bind("date"))
	for month in range(num_month_limit):
		$Months.add_item(str(month + 1))
	$Months.index_pressed.connect(show_select.bind("month"))
	for year in range(curret_year.year, curret_year.year + num_year_limit):
		$Year.add_item(str(year))
	$Year.index_pressed.connect(show_select.bind("year"))
	pass # Replace with function body.

func show_select(index:int, catagory:String):
	match catagory:
		"date":
			selected_date = $Date.get_item_text(index)
		"month":
			selected_month = $Months.get_item_text(index)
		"year":
			selected_year = $Year.get_item_text(index)
		_:
			print("error")
	print_selected()
	pass
	
func print_selected():
	showing_node.text = "Seleted: " + selected_date + "/" + selected_month + "/" + selected_year
	pass
	
func is_leap_year(year: int) -> bool:
	return (year % 4 == 0 and year % 100 != 0) or (year % 400 == 0)
	
func get_day_in_month(month: int, year: int) -> int:
	match month:
		1, 3, 5, 7, 8, 10, 12:
			return 31
		4, 6, 9, 11:
			return 30
		2:
			if is_leap_year(year):
				return 29
			else:
				return 28
		_:
			print("error in get day in month")
			return 0
			
func is_date_past(day: int, month: int, year: int) -> bool:
	now = int(Time.get_unix_time_from_system())
	var curret_year =  Time.get_datetime_dict_from_unix_time(now)
	if year < curret_year.year:
		return true
	elif year == curret_year.year:
		if month < curret_year.month:
			return true
		elif month == curret_year.month:
			if day < curret_year.day:
				return true
	return false
func is_valid_date(day: int, month: int, year: int) -> bool:

	var max_day = get_day_in_month(month, year)

	if day > max_day:
		return false
		
	if is_date_past(day, month, year):
		return false
		
	return true

func _on_button_pressed() -> void:
	if is_valid_date(int(selected_date), int(selected_month), int(selected_year)):
		comfirm_date.emit(selected_date, selected_month, selected_year, int(Time.get_unix_time_from_system()))
		reseting_value()
		print_selected()
	else:
		showing_node.text = "Invalid Time, retry!"
		selected_date = "NA"
		selected_month = "NA"
		selected_year = "NA"
	pass # Replace with function body.

func reseting_value():
	selected_date = "NA"
	selected_month = "NA"
	selected_year = "NA"
	pass

func _on_word_bubble_back_to_menu() -> void:
	reseting_value()
	print_selected()
	pass # Replace with function body.
