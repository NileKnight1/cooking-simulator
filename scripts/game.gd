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
	customers_start()

var current_customers = 0

func customers_start():
	if current_customers < 3:
		customer_appear()
	else:
		pass
	await get_tree().create_timer(15).timeout
	customers_start()


func check_event(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		return 1

var equipped = "none"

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

func equip_item(item):
	if equipped == "none" && item != "none":
		$CanvasLayer/equip.text = item
		equipped = item
		#for i in $CanvasLayer/equipped_items.get_children():
			#i.visible = 0
			#print("x")
		
		$CanvasLayer/equipped_items.get_node(equipped).visible = 1
		
		return 1
	elif item == "none":
		$CanvasLayer/equipped_items.get_node(equipped).visible = 0
		$CanvasLayer/equip.text = item
		equipped = item
		return 1
	else:
		_print("Your hand isn't empty.")
		return 0

func _on_grill_0_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		print("grill 0")
		match_grill(0)
func _on_grill_1_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		print("grill 1")
		match_grill(1)
func _on_grill_2_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		print("grill 2")
		match_grill(2)
func _on_grill_3_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		print("grill 3")
		match_grill(3)




var grills_case = [
	0,0,0,0
]
var grills_ids = [
	0, 0, 0, 0
]

# empty / meat1 / meat2 / meat3 

func match_grill(n):
	match grills_case[n]:
		0: grill_cook(n)
		1: _print("still raw")
		2: 
			if equip_item("meat2"):
				_print("good meat")
				grills_case[n] = 0
				$map/table/Node2D/grill.get_child(n).get_node("meat1").visible = 0
				$map/table/Node2D/grill.get_child(n).get_node("meat2").visible = 0
				grills_ids[n] += 1
		3: 
			if equip_item("meat3"):
				_print("bad meat")
				grills_case[n] = 0
				$map/table/Node2D/grill.get_child(n).get_node("meat1").visible = 0
				$map/table/Node2D/grill.get_child(n).get_node("meat2").visible = 0
				$map/table/Node2D/grill.get_child(n).get_node("meat3").visible = 0
				grills_ids[n] += 1
			
		
		

func grill_cook(n):
	if equipped == "meat1":
		var temp = grills_ids[n]
		_print("cooking")
		equip_item("none")
		$map/table/Node2D/grill.get_child(n).get_node("meat1").visible = 1
		grills_case[n] = 1
		await get_tree().create_timer(3).timeout
		$map/table/Node2D/grill.get_child(n).get_node("meat2").visible = 1
		grills_case[n] = 2
		_print("meat ready")
		await get_tree().create_timer(3).timeout
		if grills_case[n] == 0: return
		if temp != grills_ids[n]: return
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
					equip_item("none")
					
				else:
					_print("bring bread")
			1:
				if equipped == "meat2":
					$map/table/Node2D/preparing/meat2.visible = 1
					preparing_case = 2
					equip_item("none")
				elif equipped == "meat3":
					$map/table/Node2D/preparing/meat3.visible = 1
					preparing_case = 4
					equip_item("none")
					
				else:
					_print("bring meat")
			2:
				if equipped == "bread":
					$map/table/Node2D/preparing/up_bread.visible = 1
					preparing_case = 3
					equip_item("none")
					
			4:
				if equipped == "bread":
					$map/table/Node2D/preparing/up_bread.visible = 1
					preparing_case = 5
					equip_item("none")
					
			3:
				if equip_item("good_burger"):
					preparing_case = 0
					$map/table/Node2D/preparing/down_bread.visible = 0
					$map/table/Node2D/preparing/meat2.visible = 0
					$map/table/Node2D/preparing/meat3.visible = 0
					$map/table/Node2D/preparing/up_bread.visible = 0
			5:
				if equip_item("bad_burger"):
					preparing_case = 0
					$map/table/Node2D/preparing/down_bread.visible = 0
					$map/table/Node2D/preparing/meat2.visible = 0
					$map/table/Node2D/preparing/meat3.visible = 0
					$map/table/Node2D/preparing/up_bread.visible = 0


func _on_basket_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		equip_item("none")

func _on_sell_pressed() -> void:
	match equipped:
		"good_burger": sell(20)
		"bad_burger": sell(5)
		

var money = 0

func sell(amount):
	money += amount
	$CanvasLayer/money.text = "Money: " + str(money) + "$"

var menu = [
	"Burger"
]

var sat_val_dec = 2

func customer_appear():
	var temp = randi_range(0,2)
	while $map/customers.get_child(temp).visible == true:
		temp = randi_range(0,2)
	
	var id = customer_ids[temp]
	
	current_customers += 1
	$map/customers.get_child(temp).visible = 1
	customer_case[temp] = 1
	var temp2 = randi_range(0, menu.size()-1)
	$map/customers.get_child(temp).get_node("order").text = menu[temp2]
	
	var bar = $map/customers.get_child(temp).get_node("sat").get_node("bar")
	bar.value = 100
	
	while bar.value != 0:
		await get_tree().create_timer(1).timeout
		bar.value -= sat_val_dec
		_print("-1")
		#_print(str(bar.value))
		print("ID " + str(id))
		print("customer_ids[temp] " + str(customer_ids[temp]))
		if id != customer_ids[temp]:
			return
		#if bar.value == 0: break
	
	_print("bye")
	customer_case[0] = 0
	$map/customers.get_child(temp).visible = 0
	current_customers -= 1
	customer_ids[temp] += 1



var customer_ids = [0, 0, 0]

var customer_case = [
	0, 0, 0
]

func _on_cusomter_1_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		customer_interact(0)
func _on_cusomter_2_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		customer_interact(1)
func _on_cusomter_3_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		customer_interact(2)


func customer_interact(n):
	match customer_case[n]:
		1:
			if equipped == "good_burger":
				equip_item("none")
				customer_case[0] = 0
				$map/customers.get_child(n).visible = 0
				current_customers -= 1
				var bar_value = $map/customers.get_child(n).get_node("sat").get_node("bar").value
				#_print("thanks")
				_print(str(bar_value))
				sell(1.3*bar_value)
				customer_ids[n] += 1
				
			elif equipped == "bad_burger":
				_print("huh")
				equip_item("none")
				customer_case[0] = 0
				$map/customers.get_child(n).visible = 0
				current_customers -= 1
				
				var bar_value = $map/customers.get_child(n).get_node("sat").get_node("bar").value
				sell(0.3*bar_value)
				
				customer_ids[n] += 1
				
			else:
				_print("im still waiting") 
#

func _on_plate_0_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		put_plate(0)
func _on_plate_1_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		put_plate(1)
func _on_plate_2_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		put_plate(2)
func _on_plate_3_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		put_plate(3)




var plate_case = ["none", "none", "none", "none"]

func put_plate(n):
	#print(plate_case)
	#$map/plates.get_child(n)
	if plate_case[n] == "none" && equipped == "none":
		_print("nothing in hand")
	elif plate_case[n] != "none" && equipped == "none":
		equip_item(plate_case[n])
		plate_case[n] = "none"
		$map/plates.get_child(n).get_node(equipped).visible = 0
		#_print("pl")
	elif plate_case[n] != "none" && equipped != "none":
		#_print("You hand isn't empty")
		_print("here")
		var temp = plate_case[n]
		$map/plates.get_child(n).get_node(plate_case[n]).visible = 0
		plate_case[n] = equipped
		$map/plates.get_child(n).get_node(plate_case[n]).visible = 1
		equip_item("none")
		equip_item(temp)
		
		#
		#$map/plates.get_child(n).get_node(equipped).visible = 1
	else:
		
		plate_case[n] = equipped
		$map/plates.get_child(n).get_node(equipped).visible = 1
		equip_item("none")
		
		
func _on_lettuce_container_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("lettuce", 1)
func _on_cheese_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("cheese", 1)
func _on_bread_container_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("bread", 1)
func _on_meat_container_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("meat1", 1)

func _equip_item(item, src = 0):
	if src && item == equipped:
		$CanvasLayer/items.get_child(0).queue_free()
		equipped = "none"
	elif equipped == "none":
		var temp = $map/items.get_node(item).duplicate()
		$CanvasLayer/items.add_child(temp)
		equipped = item
	
	
	
	
