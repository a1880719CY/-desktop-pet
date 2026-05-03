class_name Action
extends Resource

@export var name: String
@export var duration: float
@export var next_actions: PackedStringArray
@export var action_state:State


enum State {
	STOP = 0,
	LEFT = -1,
	RIGHT = 1
}
