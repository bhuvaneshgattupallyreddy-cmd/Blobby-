extends Node2D

@onready var pet = $Pet
@onready var room = $Room

var time = 0.0
var needs = {"Food": 100.0, "Fun": 100.0, "Energy": 100.0, "Clean": 100.0}
var bars = {}
var rooms = ["living", "kitchen", "bathroom", "bedroom"]
var actions = ["Play", "Feed", "Wash", "Sleep"]
var current = 0
var action_button
var target = Vector2(90, 248)
var wait = 0.0
var heart
var coins = 20
var coin_label
var pick_button
var foods = [["Apple", 5, 20], ["Burger", 10, 40], ["Cake", 15, 60]]
var toys = [["Tickle", 0, 15], ["Ball", 30, 30], ["Kite", 60, 45]]
var food_pick = 0
var toy_pick = 0
var owned = ["Tickle"]
var xp = 0
var form = 0
@export var pet_pictures: Array[Texture2D]
@export var room_pictures: Array[Texture2D]

func _ready():
	show_home()
	
	var panel = Panel.new()
	panel.position = Vector2(2, 1)
	panel.size = Vector2(176, 59)
	panel.add_theme_stylebox_override("panel", box(Color(1, 0.97, 0.93, 0.92)))
	add_child(panel)

	var colors = {"Food": Color("ffa04d"), "Fun": Color("ff6f9c"), "Energy": Color("ffd23f"), "Clean": Color("5cc8f2")}
	var y = 6
	for n in needs:
		var label = Label.new()
		label.text = n
		label.position = Vector2(6, y - 4)
		label.add_theme_font_size_override("font_size", 10)
		label.add_theme_color_override("font_color", Color("46284a"))
		add_child(label)
		var bar = ProgressBar.new()
		bar.show_percentage = false
		bar.position = Vector2(50, y)
		bar.size = Vector2(124, 8)
		bar.add_theme_stylebox_override("background", box(Color("e8dbe6")))
		bar.add_theme_stylebox_override("fill", box(colors[n]))
		add_child(bar)
		bars[n] = bar
		y += 14
	heart = Polygon2D.new()
	heart.polygon = PackedVector2Array([Vector2(0, 8), Vector2(-8, 0), Vector2(-8, -4), Vector2(-4, -7), Vector2(0, -3), Vector2(4, -7), Vector2(8, -4), Vector2(8, 0)])
	heart.color = Color("ff5a87")
	heart.visible = false
	add_child(heart)

	make_button("<", Vector2(4, 150), Vector2(24, 24), change_room.bind(-1))
	make_button(">", Vector2(152, 150), Vector2(24, 24), change_room.bind(1))
	action_button = make_button("Play", Vector2(50, 290), Vector2(80, 24), do_action)
	
	coin_label = Label.new()
	coin_label.position = Vector2(6, 62)
	coin_label.add_theme_font_size_override("font_size", 10)
	coin_label.add_theme_color_override("font_color", Color("46284a"))
	coin_label.add_theme_color_override("font_outline_color", Color.WHITE)
	coin_label.add_theme_constant_override("outline_size", 3)
	coin_label.add_theme_stylebox_override("normal", box(Color("fff3b0")))
	add_child(coin_label)
	pick_button = make_button("", Vector2(62, 64), Vector2(112, 20), next_item)
	style_button(pick_button, Color("bfe8ff"))
	style_button(action_button, Color("ff9fbd"))
	update_shop()
	

func make_button(text, pos, box, action):
	var b = Button.new()
	b.text = text
	b.position = pos
	b.size = box
	b.add_theme_font_size_override("font_size", 12)
	b.pressed.connect(action)
	style_button(b, Color("fff7ee"))
	add_child(b)
	return b

func box(color):
	var s = StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = Color("46284a")
	s.set_border_width_all(1)
	s.set_corner_radius_all(6)
	return s

func style_button(b, color):
	b.add_theme_stylebox_override("normal", box(color))
	b.add_theme_stylebox_override("hover", box(color.lightened(0.3)))
	b.add_theme_stylebox_override("pressed", box(color.darkened(0.15)))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(state, Color("46284a"))

func change_room(step):
	current = posmod(current + step, rooms.size())
	room.texture = room_pictures[current]
	action_button.text = actions[current]
	update_shop()

func do_action():
	if actions[current] == "Feed":
		var food = foods[food_pick]
		if coins >= food[1]:
			coins -= food[1]
			change_need("Food", food[2])
	
	elif actions[current] == "Play":
		var toy = toys[toy_pick]
		if needs["Energy"] < 15:
			return
		if not toy[0] in owned:
			if coins < toy[1]:
				return
			coins -= toy[1]
			owned.append(toy[0])
		coins += 5
		var jump = create_tween()
		jump.tween_property(pet, "offset:y", -12.0, 0.15)
		jump.tween_property(pet, "offset:y", 0.0, 0.15)
		change_need("Fun", toy[2])
		change_need("Energy", -15)
	elif actions[current] == "Wash":
		change_need("Clean", 30)
	else:
		change_need("Energy", 30)
	update_shop()

func next_item():
	if current == 1:
		food_pick = (food_pick + 1) % foods.size()
	else:
		toy_pick = (toy_pick + 1) % toys.size()
	update_shop()

func update_shop():
	if pick_button == null:
		return
	coin_label.text = "Coins: %d\nXP: %d" % [coins, xp]
	pick_button.visible = current < 2
	if current == 1:
		pick_button.text = "%s: %d coins" % [foods[food_pick][0], foods[food_pick][1]]
	elif current == 0:
		var toy = toys[toy_pick]
		if toy[0] in owned:
			pick_button.text = toy[0]
		else:
			pick_button.text = "%s: %d coins" % [toy[0], toy[1]]


func show_home():
	set_process(false)
	var home = CanvasLayer.new()
	add_child(home)

	var bg = TextureRect.new()
	bg.texture = room_pictures[0]
	home.add_child(bg)

	var title = Label.new()
	title.text = "Blobby"
	title.position = Vector2(0, 110)
	title.size = Vector2(180, 40)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color("ff6f9c"))
	title.add_theme_color_override("font_outline_color", Color("46284a"))
	title.add_theme_constant_override("outline_size", 8)
	home.add_child(title)

	var mascot = Sprite2D.new()
	mascot.texture = pet.texture
	mascot.hframes = 6
	mascot.position = Vector2(90, 248)
	mascot.scale = Vector2(2, 2)
	home.add_child(mascot)

	var start = Button.new()
	start.text = "Start"
	start.position = Vector2(50, 280)
	start.size = Vector2(80, 28)
	style_button(start, Color("ff9fbd"))
	home.add_child(start)
	start.pressed.connect(func():
		home.queue_free()
		set_process(true))


func change_need(n, amount):
	if amount > 0 and needs[n] < 90:
		xp += 10
		check_growth()
	needs[n] = clamp(needs[n] + amount, 0.0, 100.0)
	
func check_growth():
	var new_form = 0
	if xp >= 180:
		new_form = 2
	elif xp >= 60:
		new_form = 1
	if new_form != form:
		form = new_form
		pet.texture = pet_pictures[form]
		pet.scale = Vector2(3, 3)
		create_tween().tween_property(pet, "scale", Vector2(2, 2), 0.5)

func _process(delta):
	time += delta
	for n in needs:
		change_need(n, -delta)
		bars[n].value = needs[n]
		
	var mood = 0
	if needs["Energy"] < 30:
		mood = 4
	elif needs["Food"] < 30:
		mood = 2
	
	var near = pet.position.distance_to(get_global_mouse_position()) < 45
	heart.visible = near
	heart.position = pet.position + Vector2(0, -36 + sin(time * 6) * 3)
	
	if near:
		pet.frame = int(time * 6) % 2
		return
		
	pet.frame = mood + int(time * 2) % 2
	
	if mood == 4:
		return
	if wait > 0:
		wait -= delta
		return
	pet.position = pet.position.move_toward(target, 30 * delta)
	if pet.position == target:
		wait = randf_range(1.0, 3.0)
		target = Vector2(randf_range(40, 140), randf_range(235, 258))
