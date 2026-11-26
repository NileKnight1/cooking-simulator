extends Node2D

func _ready() -> void:
	print("game ready")
	start_game()

func _process(delta: float) -> void:
	pass

var game_on = 0

func start_game():
	print("game start")
	game_on = 1

func check_event(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		return 1

var equipped = null

func _print(msg):
	#pass
	var temp = $CanvasLayer/Label.duplicate()
	temp.text = msg
	$CanvasLayer.add_child(temp)
	temp.visible = 1
	var tween = create_tween()
	tween.tween_property(temp, "position:y", 120, 1)
	await get_tree().create_timer(3.0).timeout
	temp.queue_free()


func _on_meat_container_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_print("equip meat")
		equipped = "meat1"
	
func _on_grill_0_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		print("grill 0")
		match_grill(0)

var grills_case = [
	0
]
# empty / meat1 / meat2 / meat3 

func match_grill(n):
	match grills_case[n]:
		0: grill_cook(n)
		1: _print("still raw")
		2: 
			_print("good meat")
			grills_case[n] = 0
			$map/table/Node2D/grill.get_child(n).get_node("meat1").visible = 0
			$map/table/Node2D/grill.get_child(n).get_node("meat2").visible = 0
			equipped = "meat2"
		3: 
			_print("bad meat")
			grills_case[n] = 0
			$map/table/Node2D/grill.get_child(n).get_node("meat1").visible = 0
			$map/table/Node2D/grill.get_child(n).get_node("meat2").visible = 0
			$map/table/Node2D/grill.get_child(n).get_node("meat3").visible = 0
			equipped = "meat3"
			
		
		

func grill_cook(n):
	if equipped == "meat1":
		_print("cooking")
		equipped = null
		$map/table/Node2D/grill.get_child(n).get_node("meat1").visible = 1
		grills_case[n] = 1
		await get_tree().create_timer(3).timeout
		$map/table/Node2D/grill.get_child(n).get_node("meat2").visible = 1
		grills_case[n] = 2
		_print("meat ready")
		await get_tree().create_timer(3).timeout
		if grills_case[n] == 0: return
		_print("meat damage")
		$map/table/Node2D/grill.get_child(n).get_node("meat3").visible = 1
		grills_case[n] = 3
		
	else:
		_print("no meat")

var preparing_case = 0

func _on_preparing_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		match preparing_case:
			0:
				if equipped == "bread":
					$map/table/Node2D/preparing/down_bread.visible = 1
					preparing_case = 1
					equipped = null
					
				else:
					_print("bring bread")
			1:
				if equipped == "meat2":
					$map/table/Node2D/preparing/meat2.visible = 1
					preparing_case = 2
					equipped = null
				elif equipped == "meat3":
					$map/table/Node2D/preparing/meat3.visible = 1
					preparing_case = 4
					equipped = null
					
				else:
					_print("bring meat")
			2:
				if equipped == "bread":
					$map/table/Node2D/preparing/up_bread.visible = 1
					preparing_case = 3
					equipped = null
					
			4:
				if equipped == "bread":
					$map/table/Node2D/preparing/up_bread.visible = 1
					preparing_case = 5
					equipped = null
					
			3:
				equipped = "good_burger"
				preparing_case = 0
				$map/table/Node2D/preparing/down_bread.visible = 0
				$map/table/Node2D/preparing/meat2.visible = 0
				$map/table/Node2D/preparing/meat3.visible = 0
				$map/table/Node2D/preparing/up_bread.visible = 0
			5:
				equipped = "bad_burger"
				preparing_case = 0
				$map/table/Node2D/preparing/down_bread.visible = 0
				$map/table/Node2D/preparing/meat2.visible = 0
				$map/table/Node2D/preparing/meat3.visible = 0
				$map/table/Node2D/preparing/up_bread.visible = 0


func _on_bread_container_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_print("took bread")
		equipped = "bread"


#
