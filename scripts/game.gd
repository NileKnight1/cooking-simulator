extends Node2D

@export var hover_color := Color(0.855, 0.806, 0.107, 1.0)
@export var hover_scale := Vector2(1.35, 1.35)

var sound_click = preload("uid://dd0e7va5fdfrb")
var sound_close_container = preload("res://audio/dragon-studio-close-door-382723.mp3")
var sound_open_container = preload("res://audio/universfield-opening-metal-door-199581.mp3")
var sound_whoosh = preload("res://audio/whoosh (2).mp3")
var sound_moving = preload("res://audio/freesound_community-moving-with-table-105076.mp3")
var sound_bell = preload("res://audio/designerschoice-bellhand-cu_desk-ring-05_nicholas-judy_tdc-488756.mp3")
var sound_equip = preload("res://audio/freesound_community-take-it-90781.mp3")
var sound_cash = preload("res://audio/cash.mp3")
var sound_basket = preload("res://audio/freesound_community-trash-can-falling-41919.mp3")
	


func play_sound(stream: AudioStream, bus: StringName = &"Master") -> void:
	if stream == null:
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = bus
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)

func hover_area_group():
	for parent in get_tree().get_nodes_in_group("hover_area"):
		var area: Area2D = null
		var visual: Control = null
		var panel: Control = null

		for child in parent.get_children():
			if child is Area2D:
				area = child
			elif child is Panel or child is PanelContainer:
				panel = child
			elif child is Control and child.name != "Label":
				visual = child

		var label: Label = parent.get_node_or_null("Label")
		if area == null or label == null:
			continue

		var targets: Array[Control] = []
		if panel != null: targets.append(panel)
		if visual != null: targets.append(visual)

		var normal_color := label.modulate
		var normal_scales := targets.map(func(c): return c.scale)

		area.mouse_entered.connect(func():
			label.modulate = hover_color
			for i in targets.size():
				targets[i].pivot_offset = targets[i].size * 0.5
				targets[i].scale = normal_scales[i] * hover_scale
		)

		area.mouse_exited.connect(func():
			label.modulate = normal_color
			for i in targets.size():
				targets[i].scale = normal_scales[i]
		)

func hover_area_group_mini() -> void:
	for group_root in _get_outer_containers():
		var visual_parent := group_root.find_child("container", true, false)
		var labels_parent := group_root.find_child("labels", true, false)

		var visual_nodes: Array[Node] = []
		if visual_parent != null:
			visual_nodes.assign(visual_parent.get_children())

		var label_nodes: Array[Node] = []
		if labels_parent != null:
			label_nodes.assign(labels_parent.get_children())

		var group_areas := _get_group_areas_under(group_root, "hover_area_mini")

		for i in group_areas.size():
			var area := group_areas[i]
			var label: Label = label_nodes[i] as Label if i < label_nodes.size() else null
			var panel_or_visual: CanvasItem = visual_nodes[i] as CanvasItem if i < visual_nodes.size() else null

			if label == null and panel_or_visual == null:
				continue

			var normal_color: Color = label.modulate if label != null else Color.WHITE
			var normal_scale: Vector2 = Vector2.ONE
			if panel_or_visual is Control:
				normal_scale = (panel_or_visual as Control).scale
			elif panel_or_visual is Node2D:
				normal_scale = (panel_or_visual as Node2D).scale

			var on_enter := func() -> void:
				if label != null:
					label.modulate = hover_color
				if panel_or_visual is Control:
					var ctrl := panel_or_visual as Control
					ctrl.pivot_offset = ctrl.size * 0.5
					ctrl.scale = normal_scale * hover_scale
				elif panel_or_visual is Node2D:
					(panel_or_visual as Node2D).scale = normal_scale * hover_scale

			var on_exit := func() -> void:
				if label != null:
					label.modulate = normal_color
				if panel_or_visual is Control:
					(panel_or_visual as Control).scale = normal_scale
				elif panel_or_visual is Node2D:
					(panel_or_visual as Node2D).scale = normal_scale

			if not area.mouse_entered.is_connected(on_enter):
				area.mouse_entered.connect(on_enter)
			if not area.mouse_exited.is_connected(on_exit):
				area.mouse_exited.connect(on_exit)

func _get_outer_containers() -> Array[Node]:
	var result: Array[Node] = []
	for area_node in get_tree().get_nodes_in_group("hover_area_mini"):
		var current := area_node.get_parent()
		while current != null:
			var lower_name := current.name.to_lower()
			if lower_name.begins_with("conatiner") or lower_name.begins_with("container"):
				# Make sure we grab the outer group (e.g. conatiner8), not the inner "container" child
				if current.name.to_lower() != "container" and not result.has(current):
					result.append(current)
				break
			current = current.get_parent()
	return result

func _get_group_areas_under(root: Node, group_name: String) -> Array[Area2D]:
	var areas: Array[Area2D] = []
	for area_node in get_tree().get_nodes_in_group(group_name):
		var area := area_node as Area2D
		if area != null and root.is_ancestor_of(area):
			areas.append(area)
	return areas

func _find_enclosing_container(node: Node) -> Node:
	var current := node.get_parent()
	while current != null:
		var lower_name := current.name.to_lower()
		if lower_name.begins_with("container") or lower_name.begins_with("conatiner"):
			return current
		current = current.get_parent()
	return null

func hover_utilities():
	for hover in get_tree().get_nodes_in_group("hover_polygon"):
		for child in hover.get_parent().get_children():
			if child is Area2D:
				#print(child)
				
				#if hover is Polygon2D: hover.color = Color("#0000002d")
				hover.visible = 0
				
				child.mouse_entered.connect(func():
					hover.visible = 1
				)
				child.mouse_exited.connect(func():
					hover.visible = 0
				)
				
				
				break

func buy_areas():
	for area in get_tree().get_nodes_in_group("buy_area"):
		var send_area
		for child in area.get_parent().get_children():
			if child is Area2D:
				send_area = child
				child.get_child(0).set_deferred("disabled", 1)
				break
				
		for child in area.get_parent().get_children():
			if child.name == "hover":
				area.mouse_entered.connect(func():
					child.visible = 1
				)
				area.mouse_exited.connect(func():
					child.visible = 0
				)
				
				area.input_event.connect(func(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
					if check_event(event):
						buy_utility(send_area)
				)
		
		print(area)
		

var utilities_prices = [
	["coffee_machine", 1000, 50],
	["shake_machine", 1000, 50],
	["juice_machine", 1000, 50],
	["soda_machine", 1000, 50],
	["cutting_board", 500, 0],
	["packing_board", 500, 0],
	["fryer", 111, 11],
	["fryer2", 111, 11],
	["fryer3", 111, 11],
	["grill0", 0, 100],
	["grill1", 100, 99],
	["grill2", 100, 99],
	["grill3", 100, 99],
	["plate0", 50, 100],
	["plate1", 100, 99],
	["plate2", 100, 99],
	["plate3", 100, 99],
	
	

]

func buy_utility(send_area):
	print(send_area)
	buying_utility = send_area
	for i in utilities_prices:
		if i[0] == buying_utility.get_parent().name:
			buying_array = i
			$CanvasLayer/buy_menu/title.text = i[0]
			$CanvasLayer/buy_menu/stat1.text = "Buying price: " + str(i[1]) + "$"
			$CanvasLayer/buy_menu/stat2.text = "Average product: " + str(i[2]) + "$"
			
			$CanvasLayer/buy_menu.visible = 1

var buying_utility = null
var buying_array = null

func _on_buy_utility_pressed() -> void:
	if buying_array[1] > money: return
	sell(-buying_array[1])
	buying_utility.get_child(0).set_deferred("disabled", 0)
	buying_utility.get_parent().get_node("buy").visible = 0
	buying_utility.get_parent().get_node("locked").visible = 0
	buying_utility.get_parent().get_node("lock").visible = 0
	
	_on_cancel_buying_pressed()


func _on_cancel_buying_pressed() -> void:
	$CanvasLayer/buy_menu.visible = 0



func _ready() -> void:
	#_on_go_left_pressed() #edit
	
	for i in range(5):
		#print(i)
		customer_positions[i] = $map/customers.get_child(i).position.x
		#print($map/customers.get_child(i))
	
	#customer_appear()
	#print(customer_positions)
	#print(get_tree().get_nodes_in_group("hover_area").size())
	print("game ready")
	#_on_plate_pressed()
	get_tree().call_group("init_show", "show")
	get_tree().call_group("init_hide", "hide")
	hover_area_group()
	hover_area_group_mini()
	hover_utilities()
	buy_areas()
	
	
	open_container($map2/table/utilities/containers_covers/container5)
	open_container($map2/table/utilities/containers_covers/container6)
	open_container($map2/table/utilities/containers_covers/container7)
	
	
	#tween_down($CanvasLayer/money)
	
	#await get_tree().create_timer(2.0).timeout
	#open_container($map/table/utilities/containers_covers/lettuce)
	#await get_tree().create_timer(2.0).timeout
	#close_container($map/table/utilities/containers_covers/lettuce)
	#
	#start_game()

func open_container(loc):
	play_sound(sound_open_container)
	for i in range(loc.get_child_count()): #0, 1, 2, 3
		if loc.get_child(loc.get_child_count()-i-1).name == "hand":
			loc.get_child(loc.get_child_count()-i-1).visible = 1
			break
		else:
			loc.get_child(loc.get_child_count()-i-1).visible = 0
		
		await get_tree().create_timer(0.03).timeout

func close_container(loc):
	play_sound(sound_close_container)
	for i in range(2, loc.get_child_count()):
		if loc.get_child(i).name == "hand":
			loc.get_child(i).visible = 0
		else:
			loc.get_child(i).visible = 1
		
		await get_tree().create_timer(0.03).timeout




@onready var hand_sprite = $CanvasLayer/hand

func _process(delta: float) -> void:
	#var mouse_x = get_global_mouse_position().x
	#var mouse_y = get_global_mouse_position().y
	var view_pos := get_viewport().get_mouse_position()
	var view_size := get_viewport_rect().size
	# /610 70/1250g
	# 590 / 700  120/320
	#print(mouse_x)
	#get_mouse
	hand_sprite.position.x = remap(view_pos.x, 0.0, view_size.x, 0.0, 1280.0)
	hand_sprite.position.y = remap(view_pos.y, 0.0, view_size.y, 0.0, 720.0)


var game_on = 0
var game_onning = 0

var money = 10000

func start_game():
	if game_onning: return
	game_onning = 1
	
	sell(0)
	$CanvasLayer/msg.text = ""
	
	await get_tree().create_timer(0.3).timeout
	close_container($map/table/main_menu/containers_covers/play)
	await get_tree().create_timer(0.3).timeout
	close_container($map/table/main_menu/containers_covers/settings)

	await get_tree().create_timer(0.5).timeout
	$map/table/main_menu.visible = 0
	open_container($map/table/utilities/containers_covers/container1)
	#await get_tree().create_timer(0.3).timeout
	await get_tree().create_timer(0.5).timeout
	
	play_sound(sound_moving)
	var tween = create_tween().set_parallel()
	tween.tween_property($CanvasLayer/closed, "rotation", deg_to_rad(90), 1)
	tween.tween_property($CanvasLayer/money, "rotation", deg_to_rad(0), 1)
	await get_tree().create_timer(0.3).timeout
	
	await get_tree().create_timer(0.5).timeout
	tween_left($CanvasLayer/settings)
	await get_tree().create_timer(0.2).timeout
	tween_left($CanvasLayer/upgrade)
	print("game start")
	game_on = 1
	customers_start()


func force_start_game():
	if game_onning: return
	game_onning = 1
	
	sell(0)
	$CanvasLayer/msg.text = ""
	
	close_container($map/table/main_menu/containers_covers/play)
	close_container($map/table/main_menu/containers_covers/settings)

	$map/table/main_menu.visible = 0
	open_container($map/table/utilities/containers_covers/container1)
	open_container($map/table/utilities/containers_covers/container7)
	
	play_sound(sound_moving)
	var tween = create_tween().set_parallel()
	tween.tween_property($CanvasLayer/closed, "rotation", deg_to_rad(90), 1)
	tween.tween_property($CanvasLayer/money, "rotation", deg_to_rad(0), 1)
	
	tween_left($CanvasLayer/settings)
	tween_left($CanvasLayer/upgrade)
	print("game start")
	game_on = 1
	customers_start()


func tween_down(node):
	print(node.visible)
	node.visible = 1
	node.position.y -= 200
	var tween = create_tween()
	tween.tween_property(node,"position:y", node.position.y+200, 1.0)

func tween_left(node):
	play_sound(sound_whoosh)
	print(node.visible)
	print("x")
	node.visible = 1
	node.position.x += 200
	var tween = create_tween()
	tween.tween_property(node,"position:x", node.position.x-200, 0.5)



var current_customers = 0

func customers_start():
	if current_customers < 5:
		customer_appear()
	else:
		pass
	var temp = randi_range(10,30)
	await get_tree().create_timer(temp).timeout
	customers_start()

func check_event(event, right = 0):
	if event is InputEventMouseButton and event.pressed:
		if !right and event.button_index == MOUSE_BUTTON_LEFT:
			return 1
		elif right and event.button_index == MOUSE_BUTTON_RIGHT:
			return 1

var equipped = "none"

func _print(msg):
	return
	var temp = $CanvasLayer/Label.duplicate()
	temp.text = msg
	$CanvasLayer.add_child(temp)
	temp.visible = 1
	var tween = create_tween()
	tween.tween_property(temp, "position:y", 120, 1)
	await get_tree().create_timer(3.0).timeout
	temp.queue_free()


func msg(msg):
	#pass
	var temp = $CanvasLayer/msg.duplicate()
	temp.text = msg
	$CanvasLayer.add_child(temp)
	temp.visible = 1
	var t = randi_range(40, 70)
	var tween = create_tween()
	tween.tween_property(temp, "position:y", t, 1)
	await get_tree().create_timer(3.0).timeout
	temp.queue_free()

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

var preparing_case = 0

func _on_basket_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("none")

func _on_sell_pressed() -> void:
	match equipped:
		"good_burger": sell(20)
		"bad_burger": sell(5)
		


func sell(amount):
	money += amount
	$CanvasLayer/money/money.text = str(money) + "$"
	if amount > 0: play_sound(sound_cash)
	
	for i in range(5):
		$CanvasLayer/upgrade_menu/menu2/buttons.get_child(i).text = str(prices[i][2]) + " " + str(prices[i][1]) + "$"
	for i in range(5):
		$CanvasLayer/upgrade_menu/menu3/buttons.get_child(i).text = str(prices[i+5][2]) + " " + str(prices[i+5][1]) + "$"





var customer_order = [
	0, 0, 0, 0, 0,
]

var customer_positions = [
	0, 0, 0, 0, 0,
]



var o1 = 3
var o2 = 3
var max_burger_layers = 3

var burger_menu = [
	"meat2",
	#"lettuce",
	#"cheese",
]

var menu = [
	"burger",
	#"fries",
	#"chicken"
]

var drinks = [
	#"coffee",
	#"shake",
	#"soda",
	#"juice",
]


func customer_appear():
	var temp = randi_range(0,4)
	while $map/customers.get_child(temp).visible == true:
		temp = randi_range(0,4)
	#temp = 2
	var customer = $map/customers.get_child(temp)
	var id = customer_ids[temp]
	var sat_val_dec = 2
	
	
	for i in customer.get_node("items").get_children():
		i.queue_free()
	
	customer.get_node("Panel2").visible = 0
	#customer.get_node("Panel3").visible = 0
	customer.get_node("Panel4").visible = 0
	customer.get_node("Panel").visible = 0
	customer.get_node("sat").visible = 0
	
	
	current_customers += 1
	customer.visible = 1
	customer.position.x = -316
	
	customer.get_node("sprite").play("walk")
	var tween = create_tween()
	tween.tween_property(customer, "position:x", customer_positions[temp], 1.0*temp)
	
	await get_tree().create_timer(1.0*temp+0.1).timeout
	customer.get_node("sprite").play("idle")
	
	customer.get_node("Panel4").visible = 1
	await get_tree().create_timer(0.1).timeout
	customer.get_node("Panel2").visible = 1
	await get_tree().create_timer(0.1).timeout
	customer.get_node("Panel").visible = 1
	await get_tree().create_timer(0.5).timeout
	
	#customer.get_node("order").text = burger_menu[temp2]
	#print(customer.get_node("items").get_child_count())
	customer_case[temp] = 1
	var temp3
	
	if randi_range(0,1) && drinks.size():
	#if 1:
		temp3 = drinks[randi_range(0, drinks.size()-1)]
		print([temp3])
		
		customer_order[temp] = ["drink"]
		
		match temp3:
			"coffee":
				customer_order[temp].append("coffee")
				customer_order[temp].append("fill")
				if randi_range(0,1): customer_order[temp].append("milk")
			"shake":
				customer_order[temp].append("shake")
				customer_order[temp].append("ice_cream")
				customer_order[temp].append(shake_flavors[randi_range(0, shake_flavors.size()-1)])
				if randi_range(0,1): customer_order[temp].append("ice")
				
			"soda":
				customer_order[temp].append("soda")
				customer_order[temp].append("syrup_cola")
				if randi_range(0,1): customer_order[temp].append("ice")
			"juice":
				customer_order[temp].append("juice")
				customer_order[temp].append(juice_flavors[randi_range(0, juice_flavors.size()-1)])
				if randi_range(0,1): customer_order[temp].append("ice")
		print(customer.get_node("items").get_children())
		put_in_items(temp3, customer)
		for i in customer_order[temp]:
			if i == temp3: continue
			if i == "drink": continue
			
			customer.get_node("items").get_child(0).get_node(i).visible = 1
	else:
		temp3 = menu[randi_range(0, menu.size()-1)]
		if temp3 == "fries":
			_put_item("packet", customer)
			_put_item("potato_cut2", customer)
			customer_order[temp] = ["fries"]
		elif temp3 == "chicken":
			_put_item("packet", customer)
			_put_item("chicken2", customer)
			customer_order[temp] = ["chicken"]
		elif temp3 == "burger":
			_put_item("bread", customer)
			customer_order[temp] = ["burger"]
			customer_order[temp].append("")
			temp3 = randi_range(1, max_burger_layers)
			for i in range(temp3):
				var temp2 = randi_range(0, burger_menu.size()-1)
				_put_item(burger_menu[temp2],  customer)
				customer_order[temp][1] += burger_menu[temp2][0]
			_put_item("bread", customer)
	
	print(customer_order)
	print(customer_order[temp])
	#come
	
	
	#print(customer.get_node("items").get_child(0).get_children())	
	
	play_sound(sound_bell)
	#print(customer.get_node("items").get_child_count())
	#print("xxxx")
	
	var bar = customer.get_node("sat").get_node("bar")
	bar.value = 100
	
	await get_tree().create_timer(0.4).timeout
	customer.get_node("sat").visible = 1
	await get_tree().create_timer(0.4).timeout
	customer.get_node("sat").visible = 0
	await get_tree().create_timer(0.4).timeout
	customer.get_node("sat").visible = 1
	await get_tree().create_timer(0.4).timeout
	
	
	while bar.value != 0:
		await get_tree().create_timer(1).timeout
		bar.value -= sat_val_dec
		#_print("-1")
		#_print(str(bar.value))
		#print("ID " + str(id))
		#print("customer_ids[temp] " + str(customer_ids[temp]))
		if id != customer_ids[temp]:
			return
		#if bar.value == 0: break
	
	for i in customer.get_node("items").get_children():
		i.queue_free()
	
	var msgs = [
		"Slow service.",
		"I'm leaving",
		"1 Star.",
		"I'm not standing anymore.",
		"First time, last one",
	]
	
	var temp_msg = randi_range(0,msgs.size()-1)
	msg(msgs[temp_msg])
	
	customer_leave(temp)

func customer_leave(n):
	var customer = $map/customers.get_child(n)
	customer.get_node("sat").visible = 0
	customer.get_node("Panel").visible = 0
	await get_tree().create_timer(0.1).timeout
	customer.get_node("Panel2").visible = 0
	await get_tree().create_timer(0.1).timeout
	customer.get_node("Panel4").visible = 0
	await get_tree().create_timer(0.5).timeout
	
	var tween = create_tween()
	tween.tween_property(customer, "position:x", 1115, n*0.5)
	await get_tree().create_timer(n*0.5).timeout
	
	customer_case[n] = 0
	customer.visible = 0
	current_customers -= 1
	customer_ids[n] += 1


var customer_ids = [
	0, 0, 0, 0, 0,
]

var customer_case = [
	0, 0, 0, 0, 0,
]

func _on_cusomter_1_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		#print("x")
		_customer_interact(0)
func _on_cusomter_2_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_customer_interact(1)
func _on_cusomter_3_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_customer_interact(2)
func _on_cusomter_4_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_customer_interact(3)
func _on_cusomter_5_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_customer_interact(4)

func rand_msg(list):
	if message: return
	var temp_msg = randi_range(0,list.size()-1)
	msg(list[temp_msg])
	message = 1

var not_fries = [
	"I ordered fries.",
	"This ain't fries.",
	"Chicken? 1 Star!",
]
var not_chicken = [
	"I ordered chicken.",
	"This ain't chicken.",
	"Fries? 1 Star!",
]
var not_my_order = [
	"That's not my order.",
	"Worst service!",
	"1 star.",
]

var raw = [
	"Eww ...",
	"RAW?!",
	"HAVE YOU COOKED IT?",
	"-1 STAR!",
	"IM CALLING COPS.",
]

var burnt = [
	"This is SO disgusting.",
	"I CANT eat this!",
	"0 star!",
]

var uneatable = [
	"This is not for humans!!!",
]

var bread = [
	"Is this a burger?",
]
var much_bread = [
	"Too much bread.",
]
var low_bread = [
	"Low bread."
] 
var much_meat = [
	"Much meat.",
]
var low_meat = [
	"Low meat."
]
var much_lettuce = [
	"Much lettuce.",
]
var low_lettuce = [
	"Low lettuce."
]
var much_cheese = [
	"Much cheese.",
]
var low_cheese = [
	"Low cheese."
]
var no_mistakes = [
	"5 stars!",
]

var message = 1

func _customer_interact(n):
	if !customer_case[n]: return
	print("equipped: " + str(equipped))
	if equipped != "complex":
		return
		_print("im still waiting") 
		
	hand_comps = [
		0, 0, 0, 0
	]
	order_comps = [
		0, 0, 0, 0
	]
	message = 0 
	var hand = $CanvasLayer/hand/items.get_child(0)
	var order = $map/customers.get_child(n).get_node("items").get_child(0)
	var mistakes = 0
	var base_price = 0
	
	#print(hand.get_child(0))
	#print(customer_order[n][0])
	
	if customer_order[n][0] == "drink":
		#print(hand.name)
		var vis = 0
		var ice = 0
		
		if hand.name != customer_order[n][1]:
			print("wrong drink")
		else:
			for i in customer_order[n]:
				if i == customer_order[n][0]: continue
				if i == customer_order[n][1]: continue
				#if hand.get_node(i).visible: vis += 1
				#print(i)
				print(i)
				if i == "ice": ice = 1
				if !hand.get_node(i).visible: vis += 1
			if !ice && customer_order[n][1] != "coffee":
				if hand.get_node("ice").visible: print("ice??")
			print(vis)
		
		match customer_order[n][1]:
			"coffee": 
				base_price = 50
				if customer_order[n].size() == 4: base_price += 10
			"soda": base_price = 25
			"juice": base_price = 35
			"shake": base_price = 50
			
			
	elif customer_order[n][0] == "fries" || customer_order[n][0] == "chicken":
		if (hand.get_child(0).name) != "packet":
			_print("Not my order")
			rand_msg(not_my_order)
			mistakes += 5
		if hand.get_child_count() > 1:
			match customer_order[n][0]:
				"fries": 
					base_price += 80
					if hand.get_child(1).name != "potato_cut2":
						mistakes += 1
						mistakes += not_cut_potato(hand.get_child(1).name)
				"chicken": 
					base_price += 120
					if hand.get_child(1).name != "chicken2":
						mistakes += 1
						mistakes += not_chickens(hand.get_child(1).name)
		else:
			mistakes += 1
	else:
		print(customer_order[n])
		for i in range(order.get_child_count()):
			for j in range(4):
				var clr = order.get_child(i).get_theme_stylebox("panel").bg_color
				if str(clr) == menu_colors[j]:
					order_comps[j] += 1
		
		for i in range(hand.get_child_count()):
			if hand.get_child(0) is not Panel:
				rand_msg(not_my_order)
				mistakes += 5
				break 
			var clr = hand.get_child(i).get_theme_stylebox("panel").bg_color
			if str(clr) == "(0.6344, 0.2098, 0.5198, 1.0)":
				rand_msg(raw)
				mistakes += 5
				break
			if str(clr) == "(0.1567, 0.0529, 0.0381, 1.0)":
				rand_msg(burnt)
				mistakes += 5
				break
			for j in range(4):
				if str(clr) == menu_colors[j]:
					hand_comps[j] += 1
				#print(str(clr))
				#print(menu_colors[j])
				#print("----")
					
		var clr = ""
		
		if hand.get_child(0) is Panel:
			clr = hand.get_child(0).get_theme_stylebox("panel").bg_color
		
		for i in range(4):
			if order_comps[i] != hand_comps[i]:
				mistakes += abs(order_comps[i]-hand_comps[i])
			#print(order_comps[i])
			#print(hand_comps[i])
			#print("xxx")
		
		print("xx")
		print(mistakes)
		mistakes += abs(order.get_child_count() - hand.get_child_count())
		print(mistakes)
		print("xx")
		
		 
		
		#print( hand_comps)
		if hand_comps[0] > 2: rand_msg(much_bread)
		elif hand_comps[0] < 2: rand_msg(low_bread)
		elif hand_comps[1] < order_comps[1]: rand_msg(low_meat)
		elif hand_comps[1] > order_comps[1]: rand_msg(much_meat)
		elif hand_comps[2] < order_comps[2]: rand_msg(low_lettuce)
		elif hand_comps[2] > order_comps[2]: rand_msg(much_lettuce)
		elif hand_comps[3] < order_comps[3]: rand_msg(low_cheese)
		elif hand_comps[3] > order_comps[3]: rand_msg(much_cheese)
		elif str(clr) != "(0.7608, 0.5961, 0.1176, 1.0)":
			rand_msg(bread)
			#print("HOWOSOIJSOIAJ")
		elif str(hand.get_child(hand.get_child_count()-1).get_theme_stylebox("panel").bg_color) != "(0.7608, 0.5961, 0.1176, 1.0)": rand_msg(bread)
		
		#print("(0.7608, 0.5961, 0.1176, 1.0)")
		#print(str(hand.get_child(0).get_theme_stylebox("panel").bg_color))
		#print(hand.get_child(hand.get_child_count()-1).get_theme_stylebox("panel").bg_color)
	
	if mistakes == 0:
		rand_msg(no_mistakes)
	mistakes /= 2
	print("mistakes "+str(mistakes))
	$map/customers.get_child(n).get_node("items").get_child(0).queue_free()
	_equip_item("none")
	var bar_value = $map/customers.get_child(n).get_node("sat").get_node("bar").value
	
	print(order_comps)
	print(hand_comps)
	
	base_price += order_comps[0]*20
	base_price += order_comps[1]*60
	base_price += order_comps[2]*40
	base_price += order_comps[3]*30
	
	var sell_price = roundi(base_price* lerp(0.5, 1.0, bar_value / 100.0) * max(0.0, 1.0 - mistakes * 0.3))
	
	print(base_price) 
	_print(str(sell_price))
	sell(sell_price)
	
	customer_leave(n)
	if current_customers < 2:
		customer_appear()

var menu_colors = [
	#"(0.6344, 0.2098, 0.5198, 1.0)", #meat1
	#"(0.1567, 0.0529, 0.0381, 1.0)", #meat3
	"(0.7608, 0.5961, 0.1176, 1.0)", #breaed
	"(0.3949, 0.1784, 0.1453, 1.0)", #meat2
	"(0.6998, 0.9605, 0.3215, 1.0)", #lettuce
	"(1.0, 0.854, 0.27, 1.0)", #cheese
]

var hand_comps = [
	0, 0, 0, 0
]
var order_comps = [
	0, 0, 0, 0
]

func not_cut_potato(temp):
	match temp:
		"potato_cut":
			rand_msg(raw)
			return 5
		"chicken1":
			rand_msg(raw)
			return 5
		"chicken3":
			rand_msg(burnt)
			return 5
		"potato_cut3":
			rand_msg(burnt)
			return 5
		"packet":
			rand_msg(uneatable)
			return 5
	print(temp)
	rand_msg(not_fries)
	return 0
	
func not_chickens(temp):
	match temp:
		"potato_cut":
			rand_msg(raw)
			return 5
		"chicken1":
			rand_msg(raw)
			return 5
		"chicken3":
			rand_msg(burnt)
			return 5
		"potato_cut3":
			rand_msg(burnt)
			return 5
		"packet":
			rand_msg(uneatable)
			return 5
	print(temp)
	rand_msg(not_chicken)
	return 0


func _on_plate_0_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_put_plate(0)
func _on_plate_1_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_put_plate(1)
func _on_plate_2_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_put_plate(2)
func _on_plate_3_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_put_plate(3)




var plate_case = ["none", "none", "none", "none"]

func put_plate(n):
	#print(plate_case)
	#$map/table/utilities/plates.get_child(n)
	
	if plate_case[n] == "none" && equipped == "complex":
		_put_item(equipped, $map/table/utilities/plates.get_child(n))
		plate_case[n] = "complex"
		_equip_item("none")
	elif plate_case[n] == "complex" && equipped == "none":
		_equip_item($map/table/utilities/plates.get_child(n).get_node("items"))
		remove_item($map/table/utilities/plates.get_child(n).get_node("items"))
		plate_case[n] = "none"
		
	elif plate_case[n] == "none" && equipped == "none":
		_print("nothing in hand")
	elif plate_case[n] != "none" && equipped == "none":
		_equip_item(plate_case[n])
		plate_case[n] = "none"
		remove_item($map/table/utilities/plates.get_child(n))
	elif plate_case[n] != "none" && equipped != "none":
		_print("here")
		var temp = plate_case[n]
		remove_item($map/table/utilities/plates.get_child(n))
		plate_case[n] = equipped
		put_item(plate_case[n], $map/table/utilities/plates.get_child(n))
		_equip_item("none")
		_equip_item(temp)
	else:
		
		plate_case[n] = equipped
		put_item(equipped, $map/table/utilities/plates.get_child(n))
		_equip_item("none")

func _put_plate(n):
	#print($map/table/utilities/plates.get_child(n.get_node("items").get_children())
	#print($CanvasLayer/hand/items.get_children())
	
	if plate_case[n] == "none" && equipped != "none":
		var temp = $CanvasLayer/hand/items.get_child(0)
		temp.reparent($map/table/utilities/plates.get_child(n).get_node("items"), 0)
		plate_case[n] = equipped
		print(plate_case[n])
		equipped = "none"
	elif plate_case[n] != "none" && equipped == "none":
		var temp = $map/table/utilities/plates.get_child(n).get_node("items").get_child(0)
		temp.reparent($CanvasLayer/hand/items, 0)
		print("X"+str(temp))
		print(type_string(typeof(temp)))
		plate_case[n] = "none"
		if temp is Node2D or Control:
			equipped = "complex"
		else: equipped = str(temp.name)
		_print(str(temp.name))
	elif plate_case[n] != "none" && equipped != "none":
		var temp
		#plate_case[n] = "none"
		if plate_case[n] == "complex":
			temp = $map/table/utilities/plates.get_child(n).get_node("items").get_child(0)
			plate_case[n] = equipped
			equipped = "complex"
			temp.reparent($CanvasLayer/hand/items, 0)
			temp = $CanvasLayer/hand/items.get_child(0)
			temp.reparent($map/table/utilities/plates.get_child(n).get_node("items"), 0)
		else: 
			var x = equipped 
			print(temp)
			print("SS"+plate_case[n])
			print($map/table/utilities/plates.get_child(n).get_node("items").get_children())
			$map/table/utilities/plates.get_child(n).get_node("items").remove_child($map/table/utilities/plates.get_child(n).get_node("items").get_child(0))
			print($map/table/utilities/plates.get_child(n).get_node("items").get_children())
			temp = $CanvasLayer/hand/items.get_child(0)
			temp.reparent($map/table/utilities/plates.get_child(n).get_node("items"), 0)
			_equip_item("none")
			_equip_item(plate_case[n])
			plate_case[n] = x
			print("XX"+plate_case[n])
			print(equipped)
			print($CanvasLayer/hand/items.get_children())
			print($map/table/utilities/plates.get_child(n).get_node("items").get_children())
			
			
			
	#print($map/table/utilities/plates.get_child(n.get_node("items").get_children())
	#print($CanvasLayer/hand/items.get_children())
	#


func _on_lettuce_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("lettuce", 1)
func _on_cheese_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("cheese", 1)
func _on_bread_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("bread", 1)
func _on_meat_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("meat1", 1)

func _equip_item(item, src = 0):
	if !game_on: return
		
	if equipped == "none" && type_string(typeof(item)) == "Object":
		#_print("complex")
		put_item(item, $CanvasLayer/hand/items)
		play_sound(sound_equip)
		
	elif (src && item == equipped):
		equipped = "none"
		$CanvasLayer/hand/items.get_child(0).queue_free()
	elif item == "none":
		equipped = "none"
		if $CanvasLayer/hand/items.get_child_count():
			$CanvasLayer/hand/items.get_child(0).queue_free()
		play_sound(sound_equip)
			
	elif equipped == "none":
		put_item(item, $CanvasLayer/hand/items)
		equipped = item
		play_sound(sound_equip)
	
	
	return 1

func match_grill(n):
	match grills_case[n]:
		0: grill_cook(n)
		1: _print("still raw")
		2: 
			if _equip_item("meat2"):
				_print("good meat")
				grills_case[n] = 0
				remove_item($map/table/utilities/grill.get_child(n))
				grills_ids[n] += 1
				print($map/table/utilities/grill)
				var stop = 1
				for i in grills_case:
					if i: stop = 0
				if stop: sound_grilling.stop()
		3: 
			if _equip_item("meat3"):
				_print("bad meat")
				grills_case[n] = 0
				remove_item($map/table/utilities/grill.get_child(n))
				grills_ids[n] += 1

func put_item(item, loc, remove = 0):
	if remove:
		remove_item(loc)
	var temp
	
	if equipped == "none" && type_string(typeof(item)) == "Object":
		temp = item.duplicate()
		equipped = "complex"
	else:
		#print("item:" + str(item))
		temp = $map/items.get_node(item).duplicate()
		
	
	loc.add_child(temp)

func _put_item(item, loc, ):
	#print(loc.get_node("items").get_child_count())
	if item == "complex":
		#temp = item.duplicate()
		#equipped = "complex"
		var temp = $CanvasLayer/hand/items.get_child(0).duplicate()
		loc.get_node("items").add_child(temp)
		
		
		return
	
	if !loc.get_node("items").get_child_count():
		loc.get_node("items").add_child(Node2D.new())
	
	var temp = $map/items.get_node(item).duplicate()
	loc.get_node("items").get_child(0).add_child(temp)
	temp.position.y -= 4 * loc.get_node("items").get_child(0).get_child_count()
	
	
	#print(temp.position)
	#print(temp.position)
	#print(loc.get_node("items").get_child_count())
	

func put_in_items(item, loc, remove = 0):
	if remove: loc.get_node("items").remove_child(loc.get_node("items").get_child(0))
	var temp = $map/items.get_node(item).duplicate()
	loc.get_node("items").add_child(temp)
	#print(loc)
	#print(loc.get_children())
	#print($map2/table/utilities/coffee_machine/items.get_children())
	


func remove_item(loc):
	#print("x")
	#print(loc.get_children())
	loc.get_child(loc.get_child_count()-1).queue_free()
	#print(loc.get_children())
	#print("x")
	
	
	

@onready var sound_frying = $audio/frying
@onready var sound_grilling = $audio/grilling

func grill_cook(n):
	if equipped == "meat1":
		var temp = grills_ids[n]
		_print("cooking")
		_equip_item("none")
		#$map/table/utilities/grill.get_child(n).get_node("meat1").visible = 1
		#$map/table/utilities/grill.get_child(n).get_node("meat1").visible = 1
		sound_grilling.play()
		put_item("meat1", $map/table/utilities/grill.get_child(n))
		grills_case[n] = 1
		await get_tree().create_timer(8).timeout
		put_item("meat2", $map/table/utilities/grill.get_child(n), 1)
		grills_case[n] = 2
		_print("meat ready")
		await get_tree().create_timer(8).timeout
		if grills_case[n] == 0: return
		if temp != grills_ids[n]: return
		_print("meat damage")
		put_item("meat3", $map/table/utilities/grill.get_child(n), 1)
		#$map/table/utilities/grill.get_child(n).get_node("meat3").visible = 1
		grills_case[n] = 3
		
	else:
		_print("no meat")


func _on_preparing_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		print(equipped)
		
		if equipped == "complex" && !$map/table/utilities/preparing.get_node("items").get_child_count():
			print("sa1")
			_put_item(equipped, $map/table/utilities/preparing)
			_equip_item("none")
		elif equipped != "none" && equipped != "complex":
			print("sa2")
			_put_item(equipped, $map/table/utilities/preparing)
			_equip_item("none")
		elif equipped == "none" && $map/table/utilities/preparing.get_node("items").get_child_count():
			print("sa3")
			_equip_item($map/table/utilities/preparing.get_node("items").get_child(0))
			remove_item($map/table/utilities/preparing.get_node("items"))
		#else:
			#
		print(equipped)


func _on_cutting_board_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_print("left")
		if equipped == "potato":
			_equip_item("none")
			put_item("potato", $map/table/utilities/cutting_board/items)
		elif equipped == "none":
			if $map/table/utilities/cutting_board/items.get_children():
				var temp = $map/table/utilities/cutting_board/items.get_child(0).name
				print(temp)
				_equip_item(str(temp))
				remove_item($map/table/utilities/cutting_board/items)
	if check_event(event, 1):
		_print("right")
		if $map/table/utilities/cutting_board/items.get_children():
			remove_item($map/table/utilities/cutting_board/items)
			put_item("potato_cut", $map/table/utilities/cutting_board/items)
			

func _on_potatoes_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		#print("x")
		_equip_item("potato", 1)


func _on_fryer_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		match_fryer(0)
func _on_fryer2_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		match_fryer(1)
func _on_fryer3_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		match_fryer(2)

var fryers_case = [0, 0, 0, 0]
var fryers_ids = [0, 0, 0, 0]

func match_fryer(n):
	match fryers_case[n]:
		0: fryer_cook(n)
		1: _print("still raw")
		2: 
			if _equip_item(str($map/table/utilities/fryers.get_child(n).get_node("items").get_child(0).name)):
				_print("good potato_cut")
				fryers_case[n] = 0
				remove_item($map/table/utilities/fryers.get_child(n).get_node("items"))
				fryers_ids[n] += 1
				print("ghj")
				print($map/table/utilities/fryers.get_child(n).get_node("items").get_child(0).name)
		3: 
			if _equip_item(str($map/table/utilities/fryers.get_child(n).get_node("items").get_child(0).name)):
				_print("bad potato_cut")
				fryers_case[n] = 0
				remove_item($map/table/utilities/fryers.get_child(n).get_node("items"))
				fryers_ids[n] += 1


func fryer_cook(n):
	if equipped == "potato_cut":
		var temp = fryers_ids[n]
		_print("cooking")
		_equip_item("none")
		put_item("potato_cut", $map/table/utilities/fryers.get_child(n).get_node("items"))
		fryers_case[n] = 1
		await get_tree().create_timer(10).timeout
		put_item("potato_cut2", $map/table/utilities/fryers.get_child(n).get_node("items"), 1)
		fryers_case[n] = 2
		_print("potato_cut ready")
		await get_tree().create_timer(7).timeout
		if fryers_case[n] == 0: return
		if temp != fryers_ids[n]: return
		_print("potato_cut damage")
		put_item("potato_cut3", $map/table/utilities/fryers.get_child(n).get_node("items"), 1)
		fryers_case[n] = 3
	
	if equipped == "chicken1":
		var temp = fryers_ids[n]
		_print("cooking")
		_equip_item("none")
		put_item("chicken1", $map/table/utilities/fryers.get_child(n).get_node("items"))
		fryers_case[n] = 1
		await get_tree().create_timer(14).timeout
		put_item("chicken2", $map/table/utilities/fryers.get_child(n).get_node("items"), 1)
		fryers_case[n] = 2
		_print("chicken ready")
		await get_tree().create_timer(6).timeout
		if fryers_case[n] == 0: return
		if temp != fryers_ids[n]: return
		_print("chicken damage")
		put_item("chicken3", $map/table/utilities/fryers.get_child(n).get_node("items"), 1)
		fryers_case[n] = 3
	
	
	else:
		_print("no potato_cut")

func _on_sticks_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("stick", 1)

func _on_packet_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("packet", 1)
		
func _on_packing_board_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		if equipped == "packet" && $map/table/utilities/packing_board/items.get_child_count() == 0:
			_equip_item("none")
			_put_item("packet", $map/table/utilities/packing_board)
		elif equipped == "none":
			_equip_item($map/table/utilities/packing_board/items.get_child(0))
			remove_item($map/table/utilities/packing_board/items)
		elif $map/table/utilities/packing_board/items.get_child_count() && $map/table/utilities/packing_board/items.get_child(0).get_child_count() == 1:
			var packing_items = [
				"potato_cut", "potato_cut2", "potato_cut3",
				"chicken1", "chicken2", "chicken3",
			]
			var temp = null
			for i in packing_items:
				if i == equipped:
					temp = equipped
			
			if temp != null:
				_put_item(temp, $map/table/utilities/packing_board)
				_equip_item("none")

func _on_chicken_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("chicken1", 1)


func _on_upgrade_pressed() -> void:
	$CanvasLayer/upgrade_menu.visible = !$CanvasLayer/upgrade_menu.visible
func _on_close_pressed() -> void:
	$CanvasLayer/upgrade_menu.visible = !$CanvasLayer/upgrade_menu.visible
func _on_ingredients_pressed() -> void:
	$CanvasLayer/upgrade_menu/menu1.visible = 0
	$CanvasLayer/upgrade_menu/menu2.visible = 1
func _on_utilities_pressed() -> void:
	$CanvasLayer/upgrade_menu/menu1.visible = 0
	$CanvasLayer/upgrade_menu/menu3.visible = 1
func _on_back_pressed() -> void:
	$CanvasLayer/upgrade_menu/menu1.visible = 1
	$CanvasLayer/upgrade_menu/menu2.visible = 0
	$CanvasLayer/upgrade_menu/menu3.visible = 0

func check_price(id, case = 0):
	var temp = 0
	for i in prices:
		if i[0] == id:
			temp = i[1]
			break
	if temp <= money:
		sell(-temp)
		for i in $CanvasLayer/upgrade_menu/menu2/buttons.get_children():
			if i.name == id:
				i.disabled = 1
		for i in $CanvasLayer/upgrade_menu/menu3/buttons.get_children():
			if i.name == id:
				i.disabled = 1
		if case == 1:
			$map/table/utilities/containers_covers.get_node(id).visible = 0
		elif case == 2:
			for i in $map/table/utilities.get_node(id).get_children():
				if !i.visible:
					i.visible = 1
					if i.get_index() != $map/table/utilities.get_node(id).get_child_count()-1:
						for j in $CanvasLayer/upgrade_menu/menu3/buttons.get_children():
							if j.name == id:
								j.disabled = 0
					break
		elif case == 3:
			$map/table/utilities.get_node(id).visible = 1
			
		return 1
	else:
		_print("no money") 
		return 0

func _on_lettuce_pressed() -> void:
	if check_price("lettuce", 1):
		burger_menu.append("lettuce")
func _on_cheese_pressed() -> void:
	if check_price("cheese", 1):
		burger_menu.append("cheese")
func _on_potato_pressed() -> void:
	if check_price("potato", 1):
		o1 = 0


func _on_double_burger_pressed() -> void:
	if check_price("double_burger"):
		$CanvasLayer/upgrade_menu/menu2/buttons/triple_burger.disabled = 0
		max_burger_layers = 2
func _on_triple_burger_pressed() -> void:
	if check_price("triple_burger"):
		max_burger_layers = 3


var prices = [
	["lettuce", 250, "Lettuce"],
	["cheese", 450, "Cheese"],
	["double_burger", 800, "Double Burger"],
	["triple_burger", 2000, "Triple Burger"],
	["potato", 400, "Fries"],
	["grill", 500, "+1 Grill"],
	["fryers", 1500, "+1 Fryer"],
	["plates", 100, "+1 Plate"],
	["cutting_board", 500, "Cutting Board"],
	["packing_board", 500, "Packing Board"],
]

func refresh_prices():
	for i in range(5):
		$CanvasLayer/upgrade_menu/menu2/buttons.get_child(i).text = str(prices[i][2]) + " " + str(prices[i][1]) + "$"
	for i in range(5):
		$CanvasLayer/upgrade_menu/menu3/buttons.get_child(i).text = str(prices[i+5][2]) + " " + str(prices[i+5][1]) + "$"


func _on_grill_pressed() -> void:
	if check_price("grill", 2):
		match prices[5][1]:
			500: prices[5][1] = 1100
			1100: prices[5][1] = 2000
			2000: prices[5][1] = 0
	refresh_prices()

func _on_fryer_pressed() -> void:
	if check_price("fryers", 2):
		if o1 == 3:
			o1 = min(o1, 1)
			$map/table/utilities/containers_covers/packets.visible = 0
			$map/table/utilities/containers_covers/chicken.visible = 0
			$CanvasLayer/upgrade_menu/menu2/buttons/potato.disabled = 0
			$CanvasLayer/upgrade_menu/menu3/buttons/cutting_board.disabled = 0
			$CanvasLayer/upgrade_menu/menu3/buttons/packing_board.disabled = 0
		match prices[6][1]:
			1500: prices[6][1] = 2200
			2200: prices[6][1] = 3200
			3200: prices[6][1] = 0
	refresh_prices()
func _on_plate_pressed() -> void:
	if check_price("plates", 2):
		match prices[7][1]:
			100: prices[7][1] = 350
			350: prices[7][1] = 700
			700: prices[7][1] = 1200
			1200: prices[7][1] = 0
			
	refresh_prices()
func _on_cutting_board_pressed() -> void:
	check_price("cutting_board", 3)
func _on_packing_board_pressed() -> void:
	check_price("packing_board", 3)

func _on_lettuce_mouse_entered() -> void:
	print("X")
	$CanvasLayer/upgrade_menu/menu2/explains/lettuce.visible = 1
func _on_lettuce_mouse_exited() -> void:
	$CanvasLayer/upgrade_menu/menu2/explains/lettuce.visible = 0
func _on_cheese_mouse_entered() -> void:
	$CanvasLayer/upgrade_menu/menu2/explains/cheese.visible = 1
func _on_cheese_mouse_exited() -> void:
	$CanvasLayer/upgrade_menu/menu2/explains/cheese.visible = 0
func _on_double_burger_mouse_entered() -> void:
	$CanvasLayer/upgrade_menu/menu2/explains/double_burger.visible = 1
func _on_double_burger_mouse_exited() -> void:
	$CanvasLayer/upgrade_menu/menu2/explains/double_burger.visible = 0
func _on_triple_burger_mouse_entered() -> void:
	$CanvasLayer/upgrade_menu/menu2/explains/triple_burger.visible = 1
func _on_triple_burger_mouse_exited() -> void:
	$CanvasLayer/upgrade_menu/menu2/explains/triple_burger.visible = 0
func _on_potato_mouse_entered() -> void:
	$CanvasLayer/upgrade_menu/menu2/explains/potato.visible = 1
func _on_potato_mouse_exited() -> void:
	$CanvasLayer/upgrade_menu/menu2/explains/potato.visible = 0

func _on_grill_mouse_entered() -> void:
	$CanvasLayer/upgrade_menu/menu3/explains/grill.visible = 1
func _on_grill_mouse_exited() -> void:
	$CanvasLayer/upgrade_menu/menu3/explains/grill.visible = 0
func _on_fryers_mouse_entered() -> void:
	$CanvasLayer/upgrade_menu/menu3/explains/fryers.visible = 1
func _on_fryers_mouse_exited() -> void:
	$CanvasLayer/upgrade_menu/menu3/explains/fryers.visible = 0
func _on_plates_mouse_entered() -> void:
	$CanvasLayer/upgrade_menu/menu3/explains/plates.visible = 1
func _on_plates_mouse_exited() -> void:
	$CanvasLayer/upgrade_menu/menu3/explains/plates.visible = 0
func _on_cutting_board_mouse_entered() -> void:
	$CanvasLayer/upgrade_menu/menu3/explains/cutting_board.visible = 1
func _on_cutting_board_mouse_exited() -> void:
	$CanvasLayer/upgrade_menu/menu3/explains/cutting_board.visible = 0
func _on_packing_board_mouse_entered() -> void:
	$CanvasLayer/upgrade_menu/menu3/explains/packing_board.visible = 1
func _on_packing_board_mouse_exited() -> void:
	$CanvasLayer/upgrade_menu/menu3/explains/packing_board.visible = 0


func _on_play_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		print("playing")
		play_sound(sound_click)
		#start_game()
		force_start_game() #edit

func _on_settings_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		play_sound(sound_click)
		print("X")


func _on_bread_container_area_mouse_entered() -> void:
	print("dsad")

var active_cam = 1
func _on_go_left_pressed() -> void:
	$cams.get_child(active_cam).enabled = 0
	active_cam -= 1
	if active_cam == -1:
		active_cam = $cams.get_child_count()-1
	
	$cams.get_child(active_cam).enabled = 1


func _on_coffee_cup_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("coffee", 1)

func _on_coffee_machine_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		#print(equipped)
		if equipped == "milk" && coffee_machine_milk < 10:
			_equip_item("none")
			coffee_machine_milk += 5
			coffee_machine_milk = min(coffee_machine_milk, 10)
			$CanvasLayer/cook_menu/coffee/stat2.text = "Milk: " + str(roundi((coffee_machine_milk / 10.0) * 100.0)) + "%"
			#print(coffee_machine_milk)
		elif equipped == "bean" && coffee_machine_beans < 10:
			_equip_item("none")
			coffee_machine_beans += 5
			coffee_machine_beans = min(coffee_machine_beans, 10)
			$CanvasLayer/cook_menu/coffee/stat1.text = "Beans: " + str(roundi((coffee_machine_beans / 10.0) * 100.0)) + "%"
			
			#print(coffee_machine_beans)
		elif equipped == "coffee" && coffee_case == 0:
			put_in_items("coffee", $map2/table/utilities/coffee_machine,)
			_equip_item("none")
			coffee_case += 1
			$CanvasLayer/cook_menu/coffee.visible = 1
		elif equipped == "none" && coffee_case == 3:
			#_equip_item("coffee_cup2")
			_equip_item($map2/table/utilities/coffee_machine/items.get_child(0))
			
			remove_item($map2/table/utilities/coffee_machine/items)
			coffee_case = 0
			light($map2/table/utilities/coffee_machine, "off")
			
		elif coffee_case != 2:
			$CanvasLayer/cook_menu/coffee.visible = 1
			

func close_cook_menu():
	for i in $CanvasLayer/cook_menu.get_children():
		i.visible = 0

func _on_coffee_cook_cancel_pressed() -> void:
	$CanvasLayer/cook_menu/coffee.visible = 0

func cook_coffee():
	if coffee_case != 1: return
	$CanvasLayer/cook_menu/coffee.visible = 0
	
	var coffee_add_beans = $CanvasLayer/cook_menu/coffee/checkbox_beans.button_pressed
	var coffee_add_milk = $CanvasLayer/cook_menu/coffee/checkbox_milk.button_pressed
	
	#coffee_add_milk = 1
	if coffee_add_milk: 
		if coffee_machine_milk == 0: 
			msg("No milk.")
			return
		coffee_machine_milk -= 1
	if coffee_add_beans: 
		if coffee_machine_beans == 0:
			msg("No beans.")
			return
		coffee_machine_beans -= 1
	
	$CanvasLayer/cook_menu/coffee/stat1.text = "Beans: " + str(roundi((coffee_machine_beans / 10.0) * 100.0)) + "%"
	$CanvasLayer/cook_menu/coffee/stat2.text = "Milk: " + str(roundi((coffee_machine_milk / 10.0) * 100.0)) + "%"
	
	coffee_case += 1
	light($map2/table/utilities/coffee_machine, "on")
	
	await get_tree().create_timer(3.0).timeout
	$map2/table/utilities/coffee_machine/items.get_child(0).get_node("fill").visible = 1
	if coffee_add_milk:
		$map2/table/utilities/coffee_machine/items.get_child(0).get_node("milk").visible = 1
		
	
	coffee_case += 1
	light($map2/table/utilities/coffee_machine, "ready")

var coffee_case = 0
var coffee_machine_milk = 0
var coffee_machine_beans = 0


var shake_case = 0
var shake_machine_milk = 0
var shake_machine_ice_cream = 0
var shake_machine_ice = 0

func _on_shake_machine_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		if equipped == "milk" && shake_machine_milk < 10:
			_equip_item("none")
			shake_machine_milk += 5
			shake_machine_milk = min(shake_machine_milk, 10)
			$CanvasLayer/cook_menu/shake/stat2.text = "Milk: " + str(roundi((shake_machine_milk / 10.0) * 100.0)) + "%"
		elif equipped == "ice_cream" && shake_machine_ice_cream < 10:
			_equip_item("none")
			shake_machine_ice_cream += 5
			shake_machine_ice_cream = min(shake_machine_ice_cream, 10)
			$CanvasLayer/cook_menu/shake/stat1.text = "Ice Cream: " + str(roundi((shake_machine_ice_cream / 10.0) * 100.0)) + "%"
		elif equipped == "ice" && shake_machine_ice < 10:
			_equip_item("none")
			shake_machine_ice += 5
			shake_machine_ice = min(shake_machine_ice, 10)
			$CanvasLayer/cook_menu/shake/stat3.text = "Ice: " + str(roundi((shake_machine_ice / 10.0) * 100.0)) + "%"
		elif equipped == "glass" && shake_case == 0:
			put_in_items("glass", $map2/table/utilities/shake_machine,)
			$map2/table/utilities/shake_machine.get_node("items").get_child(0).name = "shake"
			_equip_item("none")
			shake_case += 1
			$CanvasLayer/cook_menu/shake.visible = 1
		elif equipped == "none" && shake_case == 3:
			_equip_item($map2/table/utilities/shake_machine/items.get_child(0))
			remove_item($map2/table/utilities/shake_machine/items)
			shake_case = 0
			light($map2/table/utilities/shake_machine, "off")
		else:
			var temp = "none"
			for i in shake_flavors:
				if equipped == i:
					temp = equipped
					break
			if temp != "none" && shake_machine_flavor == "none":
				shake_machine_flavor = temp
				_equip_item("none")
				$CanvasLayer/cook_menu/shake/stat4.text = "Flavour: " + str(shake_machine_flavor)
			elif shake_case == 3:
				_equip_item($map2/table/utilities/shake_machine/items.get_child(0))
				remove_item($map2/table/utilities/shake_machine/items)
				shake_case = 0
				light($map2/table/utilities/shake_machine, "off")
			elif shake_case != 2:
				$CanvasLayer/cook_menu/shake.visible = 1
			

var shake_machine_flavor = "none"
var shake_flavors = [
	"orange", "strawberry", "mango",
	"syrup_vanilla", "syrup_choco",
]

func _on_shake_cook_cancel_pressed() -> void:
	$CanvasLayer/cook_menu/shake.visible = 0
func _on_soda_cook_cancel_pressed() -> void:
	$CanvasLayer/cook_menu/soda.visible = 0


func _on_cook_shake_button_down() -> void:
	cook_shake()

var shake_cook_time = 0

func cook_shake():
	var shake_add_ice = $CanvasLayer/cook_menu/shake/checkbox_ice.button_pressed
	match shake_case:
		1:
			if shake_machine_milk == 0:
				msg("No milk")
				return
			if shake_machine_ice_cream == 0:
				msg("No icecream")
				return
			if shake_machine_flavor == "none":
				msg("No flavour")
				return
			if shake_add_ice && shake_machine_ice == 0:
				msg("No ice")
				return
			shake_case += 1
			shake_machine_milk -= 1
			shake_machine_ice_cream -= 1
			if shake_add_ice: shake_machine_ice -= 1
			
			$CanvasLayer/cook_menu/shake/stat1.text = "Ice Cream: " + str(roundi((shake_machine_ice_cream / 10.0) * 100.0)) + "%"
			$CanvasLayer/cook_menu/shake/stat2.text = "Milk: " + str(roundi((shake_machine_milk / 10.0) * 100.0)) + "%"
			$CanvasLayer/cook_menu/shake/stat3.text = "Ice: " + str(roundi((shake_machine_ice / 10.0) * 100.0)) + "%"
			$CanvasLayer/cook_menu/shake/stat4.text = "Flavour: none" 
			light($map2/table/utilities/shake_machine, "on")
			$CanvasLayer/cook_menu/shake.visible = 0
			await get_tree().create_timer(3.0).timeout
			$map2/table/utilities/shake_machine/items.get_child(0).get_node("ice_cream").visible = 1
			$map2/table/utilities/shake_machine/items.get_child(0).get_node(shake_machine_flavor).visible = 1
			if shake_add_ice: $map2/table/utilities/shake_machine/items.get_child(0).get_node("ice").visible = 1
			
			shake_machine_flavor = "none"
			
			light($map2/table/utilities/shake_machine, "ready")
			
			
			shake_case = 3

var soda_machine_cola = 0
var soda_machine_ice = 0

func _on_soda_machine_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		if equipped == "syrup_cola" && soda_machine_cola < 10:
			_equip_item("none")
			soda_machine_cola += 5
			soda_machine_cola = min(10, soda_machine_cola)
			$CanvasLayer/cook_menu/soda/stat1.text = "Cola: " + str(roundi((soda_machine_cola / 10.0) * 100.0)) + "%"
		elif equipped == "ice" && soda_machine_ice < 10:
			_equip_item("none")
			soda_machine_ice += 5
			soda_machine_ice = min(10, soda_machine_ice)
			$CanvasLayer/cook_menu/soda/stat2.text = "Ice: " + str(roundi((soda_machine_ice / 10.0) * 100.0)) + "%"
		elif equipped == "glass" && shake_case == 0:
			put_in_items("glass", $map2/table/utilities/soda_machine,)
			$map2/table/utilities/soda_machine.get_node("items").get_child(0).name = "soda"
			_equip_item("none")
			soda_case += 1
			$CanvasLayer/cook_menu/soda.visible = 1
		elif equipped == "none" && soda_case == 3:
			_equip_item($map2/table/utilities/soda_machine/items.get_child(0))
			remove_item($map2/table/utilities/soda_machine/items)
			soda_case = 0
			light($map2/table/utilities/soda_machine, "off")
		elif soda_case == 3:
			_equip_item($map2/table/utilities/soda_machine/items.get_child(0))
			remove_item($map2/table/utilities/soda_machine/items)
			soda_case = 0
			light($map2/table/utilities/soda_machine, "off")
		else:
			$CanvasLayer/cook_menu/soda.visible = 1
			

var soda_machine_flavor = "cola"

func light(loc, case):
	loc.get_node("lights").get_node("ready").visible = 0
	loc.get_node("lights").get_node("on").visible = 0
	loc.get_node("lights").get_node(case).visible = 1

func _on_cook_soda_button_down() -> void:
	cook_soda()

var soda_cook_time = 0
var soda_case = 0


func cook_soda():
	var soda_add_ice = $CanvasLayer/cook_menu/soda/checkbox_ice.button_pressed
	match soda_case:
		1:
			if soda_machine_cola == 0:
				msg("No cola.")
				return
			if soda_add_ice && soda_machine_ice == 0:
				msg("No ice.")
				return
			
			if soda_add_ice: soda_machine_ice -= 1
			
			soda_machine_cola -= 1
			$CanvasLayer/cook_menu/soda/stat1.text = "Cola: " + str(roundi((soda_machine_cola / 10.0) * 100.0)) + "%"
			soda_case += 1
			cook_soda()
		2:
			$CanvasLayer/cook_menu/soda/checkbox_ice.disabled = 1
			light($map2/table/utilities/soda_machine, "on")
			soda_cook_time += 1
			await get_tree().create_timer(0.1).timeout
			if $CanvasLayer/cook_menu/soda/cook.button_pressed:
				cook_soda()
			print(soda_cook_time)
			
			$CanvasLayer/cook_menu/soda/prog.value += 1
			print("x")
			
			if $CanvasLayer/cook_menu/soda/prog.value >= 50:
				$CanvasLayer/cook_menu/soda/prog.value = 0
				$CanvasLayer/cook_menu/soda.visible = 0
				$map2/table/utilities/soda_machine/items.get_child(0).get_node("syrup_cola").visible = 1
				if soda_add_ice: $map2/table/utilities/soda_machine/items.get_child(0).get_node("ice").visible = 1
				
				$CanvasLayer/cook_menu/soda/checkbox_ice.disabled = 0
				light($map2/table/utilities/soda_machine, "ready")
				soda_case = 3




var juice_case = 0
func match_juice():
	match juice_case:
		0:
			if equipped == "glass":
				put_in_items("glass", $map2/table/utilities/juice_machine,)
				_equip_item("none")
				juice_case += 1
				await get_tree().create_timer(1.0).timeout
				print($map2/table/utilities/juice_machine/items.get_children())
				$map2/table/utilities/juice_machine/items.get_child(0).get_node("fill").visible = 1
				juice_case += 1
		1:
			pass
		2:
			if equipped == "none":
				_equip_item($map2/table/utilities/juice_machine/items.get_child(0))
				print(equipped)
				remove_item($map2/table/utilities/juice_machine/items)
				juice_case = 0


func _on_glass_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("glass", 1)


func _on_milk_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("milk", 1)
func _on_beans_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("bean", 1)
func _on_ice_cream_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("ice_cream", 1)
func _on_syrup_cola_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("syrup_cola", 1)
func _on_syrup_choco_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("syrup_choco", 1)
func _on_syrup_vanilla_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("syrup_vanilla", 1)
func _on_ice_contianer_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("ice", 1)
func _on_mango_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("mango", 1)
func _on_strawberry_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("strawberry", 1)
func _on_orange_container_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		_equip_item("orange", 1)

var juice_machine_ice = 0
var juice_cook_time = 0
var juice_machine_flavor = "none"
var juice_flavors = [
	"orange", "strawberry", "mango",
]

func cook_juice():
	var juice_add_ice = $CanvasLayer/cook_menu/juice/checkbox_ice.button_pressed
	match juice_case:
		1:
			if juice_add_ice && juice_machine_ice == 0:
				msg("No ice.")
				return
			if juice_machine_flavor == "none":
				msg("No flavour")
				return
			
			if juice_add_ice: juice_machine_ice -= 1
			
			$CanvasLayer/cook_menu/juice/stat1.text = "Ice: " + str(roundi((juice_machine_ice / 10.0) * 100.0)) + "%"
			$CanvasLayer/cook_menu/juice/stat2.text = "Flavour: none"
			
			juice_case += 1
			cook_juice()
		2:
			$CanvasLayer/cook_menu/juice/checkbox_ice.disabled = 1
			light($map2/table/utilities/juice_machine, "on")
			juice_cook_time += 1
			await get_tree().create_timer(0.1).timeout
			if $CanvasLayer/cook_menu/juice/cook.button_pressed:
				cook_juice()
			print(juice_cook_time)
			
			$CanvasLayer/cook_menu/juice/prog.value += 1
			print("x")
			
			if $CanvasLayer/cook_menu/juice/prog.value >= 50:
				$CanvasLayer/cook_menu/juice/prog.value = 0
				$CanvasLayer/cook_menu/juice.visible = 0
				$map2/table/utilities/juice_machine/items.get_child(0).get_node(juice_machine_flavor).visible = 1
				if juice_add_ice: $map2/table/utilities/juice_machine/items.get_child(0).get_node("ice").visible = 1
				juice_machine_flavor = "none"
				juice_cook_time = 0
				$CanvasLayer/cook_menu/juice/checkbox_ice.disabled = 0
				light($map2/table/utilities/juice_machine, "ready")
				juice_case = 3

func _on_juice_machine_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if check_event(event):
		if equipped == "ice" && juice_machine_ice < 10:
			_equip_item("none")
			juice_machine_ice += 5
			juice_machine_ice = min(juice_machine_ice, 10)
			$CanvasLayer/cook_menu/juice/stat1.text = "Ice: " + str(roundi((juice_machine_ice / 10.0) * 100.0)) + "%"
		elif equipped == "glass" && juice_case == 0:
			put_in_items("juice", $map2/table/utilities/juice_machine,)
			$map2/table/utilities/juice_machine.get_node("items").get_child(0).name = "juice"
			_equip_item("none")
			juice_case += 1
			$CanvasLayer/cook_menu/juice.visible = 1
		elif equipped == "none" && juice_case == 3:
			_equip_item($map2/table/utilities/juice_machine/items.get_child(0))
			remove_item($map2/table/utilities/juice_machine/items)
			juice_case = 0
			light($map2/table/utilities/juice_machine, "off")
		else:
			var temp = "none"
			for i in juice_flavors:
				if equipped == i:
					temp = equipped
					break
			if temp != "none" && juice_machine_flavor == "none":
				juice_machine_flavor = temp
				_equip_item("none")
				$CanvasLayer/cook_menu/juice/stat2.text = "Flavour: " + str(juice_machine_flavor)
			elif juice_case == 3:
				_equip_item($map2/table/utilities/juice_machine/items.get_child(0))
				remove_item($map2/table/utilities/juice_machine/items)
				juice_case = 0
				light($map2/table/utilities/juice_machine, "off")
			elif juice_case != 3:
				$CanvasLayer/cook_menu/juice.visible = 1

func _on_cook_juice_button_down() -> void:
	cook_juice()
