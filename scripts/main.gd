extends Node3D

var coins := 100
var reputation := 50
var served := 0
var current_order := false
var stage := 0
var bake_timer := 0.0
var patience := 45.0
var ui: Label
var status: Label
var action: Button
var new_order: Button

func _ready() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.12, 0.16, 0.20)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.8, 0.8, 0.8)
	e.ambient_light_energy = 0.8
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -30, 0)
	add_child(sun)
	_box(Vector3(0,-0.25,0), Vector3(12,0.5,10), Color(0.42,0.29,0.19))
	_box(Vector3(0,2,-5), Vector3(12,4,0.25), Color(0.85,0.72,0.55))
	_box(Vector3(-2,0.7,-2), Vector3(4,1.4,1), Color(0.25,0.31,0.33))
	_box(Vector3(1,0.9,-3.5), Vector3(1.8,1.8,1), Color(0.16,0.17,0.19))
	for x in [-3.5,3.2]:
		for z in [-1.0,2.0]:
			_cylinder(Vector3(x,0.7,z),0.7,0.18,Color(0.5,0.27,0.13))
	var cam := Camera3D.new()
	cam.position = Vector3(0,8,11)
	cam.rotation_degrees = Vector3(-32,0,0)
	cam.current = true
	add_child(cam)
	_build_ui()
	_load()

func _box(pos: Vector3, size: Vector3, color: Color) -> void:
	var m := BoxMesh.new()
	m.size = size
	var n := MeshInstance3D.new()
	n.mesh = m
	n.position = pos
	n.material_override = _mat(color)
	add_child(n)

func _cylinder(pos: Vector3, radius: float, height: float, color: Color) -> void:
	var m := CylinderMesh.new()
	m.top_radius = radius
	m.bottom_radius = radius
	m.height = height
	var n := MeshInstance3D.new()
	n.mesh = m
	n.position = pos
	n.material_override = _mat(color)
	add_child(n)

func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.8
	return m

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(16,16)
	panel.size = Vector2(340,120)
	layer.add_child(panel)
	var v := VBoxContainer.new()
	panel.add_child(v)
	ui = Label.new()
	v.add_child(ui)
	status = Label.new()
	v.add_child(status)
	var row := HBoxContainer.new()
	row.anchor_top = 1
	row.anchor_bottom = 1
	row.offset_top = -90
	row.offset_bottom = -16
	row.offset_left = 12
	row.offset_right = -12
	layer.add_child(row)
	new_order = Button.new()
	new_order.text = "New Order"
	new_order.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	new_order.pressed.connect(_new_order)
	row.add_child(new_order)
	action = Button.new()
	action.text = "Prepare"
	action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action.pressed.connect(_next)
	row.add_child(action)
	_refresh()

func _process(delta: float) -> void:
	if current_order:
		patience -= delta
		if patience <= 0:
			current_order = false
			reputation = maxi(0,reputation-5)
			_refresh()
	if stage == 5:
		bake_timer -= delta
		if bake_timer <= 0:
			stage = 6
			_refresh()

func _new_order() -> void:
	if current_order:
		return
	current_order = true
	stage = 1
	patience = 45
	_refresh()

func _next() -> void:
	if not current_order:
		return
	if stage < 4:
		stage += 1
	elif stage == 4:
		stage = 5
		bake_timer = 8
	elif stage == 6:
		coins += 30 + int(patience / 5)
		reputation = mini(100,reputation+2)
		served += 1
		current_order = false
		stage = 0
		_save()
	_refresh()

func _refresh() -> void:
	ui.text = "MY PERFECT PIZZA SPOT\nCoins: %d   Reputation: %d\nPizzas served: %d" % [coins,reputation,served]
	var names = ["Idle","Make dough","Add sauce","Add cheese","Add toppings","Baking","Ready to serve"]
	status.text = names[stage] + (" | Patience: %ds" % int(maxf(0,patience)) if current_order else " | Welcome!")
	new_order.disabled = current_order
	action.disabled = stage == 5
	action.text = "Serve" if stage == 6 else ("Baking..." if stage == 5 else "Next step")

func _save() -> void:
	var c := ConfigFile.new()
	c.set_value("game","coins",coins)
	c.set_value("game","reputation",reputation)
	c.set_value("game","served",served)
	c.save("user://pizza_spot.cfg")

func _load() -> void:
	var c := ConfigFile.new()
	if c.load("user://pizza_spot.cfg") == OK:
		coins = maxi(0,int(c.get_value("game","coins",coins)))
		reputation = clampi(int(c.get_value("game","reputation",reputation)),0,100)
		served = maxi(0,int(c.get_value("game","served",served)))
