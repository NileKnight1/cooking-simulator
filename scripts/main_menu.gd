extends Node2D


func check_event(event, right = 0):
	if event is InputEventMouseButton and event.pressed:
		if !right and event.button_index == MOUSE_BUTTON_LEFT:
			return 1
		elif right and event.button_index == MOUSE_BUTTON_RIGHT:
			return 1

func _ready() -> void:
	pass # Replace with function body.

func _process(delta: float) -> void:
	pass

func _on_play_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		get_tree().change_scene_to_file("res://scenes/game.tscn")
func _on_settings_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		print("x")
		#get_tree().change_scene_to_file("res://scenes/game.tscn")
