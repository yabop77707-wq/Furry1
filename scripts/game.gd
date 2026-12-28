extends Node3D

var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var buildings: Array[Node3D] = []
var score := 0
var scale_factor := 1.0
var hud: Label
var move_vector := Vector2.ZERO
var joystick_origin := Vector2.ZERO
var joystick_active := false
var attack_button := Rect2()
var throw_button := Rect2()
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	_build_world()
	_build_player()
	_build_ui()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.68, 0.76)
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.4
	sun.shadow_enabled = true
	add_child(sun)

	var ground_body := StaticBody3D.new()
	ground_body.position = Vector3(0, -0.55, -8)
	add_child(ground_body)
	var ground_shape := CollisionShape3D.new()
	var ground_box := BoxShape3D.new()
	ground_box.size = Vector3(70, 1, 70)
	ground_shape.shape = ground_box
	ground_body.add_child(ground_shape)
	var ground := _box(Vector3(0, -0.55, -8), Vector3(70, 1, 70), Color(0.22, 0.29, 0.24), true)
	ground.name = "Ground"

	# Asphalt avenues and sidewalks give the city a readable street layout.
	for z in [-22.0, -8.0, 6.0]:
		_box(Vector3(0, -0.035, z), Vector3(70, 0.08, 5.2), Color(0.105, 0.12, 0.14), false)
		for x in range(-32, 34, 5):
			_box(Vector3(float(x), 0.012, z), Vector3(2.4, 0.025, 0.10), Color(0.78, 0.74, 0.58), false)
	for x in [-22.0, -8.0, 6.0, 20.0]:
		_box(Vector3(x, -0.02, -8), Vector3(4.0, 0.07, 58), Color(0.11, 0.13, 0.15), false)

	var palettes := [Color(0.48,0.52,0.57), Color(0.62,0.48,0.37), Color(0.39,0.48,0.55), Color(0.66,0.64,0.56), Color(0.34,0.40,0.46)]
	for z_i in range(7):
		for x_i in range(8):
			var x := (x_i - 3.5) * 8.0
			var z := -31.0 + z_i * 8.2
			if absf(x) < 3.0 or absf(z + 8.0) < 3.0:
				continue
			var h := rng.randf_range(5.5, 15.0)
			var w := rng.randf_range(4.2, 5.8)
			var d := rng.randf_range(4.0, 5.6)
			var building := _building(Vector3(x, h * 0.5, z), Vector3(w, h, d), palettes[rng.randi_range(0, palettes.size()-1)])
			buildings.append(building)

	# Street furniture, trees and lamps add scale to the environment.
	for i in range(18):
		var x := rng.randf_range(-30, 30)
		var z := rng.randf_range(-34, 18)
		if absf(x) < 4.0:
			continue
		_cylinder(Vector3(x, 1.0, z), 0.22, 2.0, Color(0.25,0.18,0.12))
		var crown := _sphere(Vector3(x, 2.6, z), Vector3(1.25,1.45,1.25), Color(0.16,0.34,0.19))
		crown.name = "TreeCanopy"

func _building(pos: Vector3, size: Vector3, tint: Color) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	var body := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	body.mesh = mesh
	body.material_override = _mat(tint, 0.78)
	root.add_child(body)

	# Recessed-looking window bands on all visible facades.
	var rows := int(size.y / 1.7)
	var cols := int(size.x / 1.25)
	for row in range(rows):
		for col in range(cols):
			var win := MeshInstance3D.new()
			var wm := BoxMesh.new()
			wm.size = Vector3(0.62, 0.78, 0.035)
			win.mesh = wm
			win.position = Vector3(-size.x*0.5 + 0.72 + col*1.22, -size.y*0.5 + 1.0 + row*1.65, -size.z*0.5 - 0.025)
			win.material_override = _mat(Color(0.12,0.23,0.30) if rng.randf() > 0.25 else Color(0.72,0.62,0.40), 0.28, 0.2)
			root.add_child(win)
	return root

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "GiantCreature"
	add_child(player)
	var hitbox := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.62
	capsule.height = 2.9
	hitbox.shape = capsule
	hitbox.position.y = 1.45
	player.add_child(hitbox)
	var body := _sphere(Vector3(0, 1.45, 0), Vector3(0.82,1.18,0.58), Color(0.58,0.30,0.39), player)
	var belly := _sphere(Vector3(0, 1.38, -0.34), Vector3(0.58,0.78,0.25), Color(0.83,0.55,0.58), player)
	var head := _sphere(Vector3(0, 2.65, -0.02), Vector3(0.92,0.78,0.76), Color(0.66,0.38,0.47), player)
	for side in [-1.0, 1.0]:
		_sphere(Vector3(side*0.48,3.18,0.0), Vector3(0.26,0.42,0.22), Color(0.66,0.38,0.47), player)
		_sphere(Vector3(side*0.34,2.77,-0.68), Vector3(0.13,0.17,0.09), Color(0.97,0.91,0.82), player)
		_sphere(Vector3(side*0.34,2.77,-0.76), Vector3(0.065,0.09,0.045), Color(0.08,0.06,0.08), player)
		_box(Vector3(side*0.52,0.62,0), Vector3(0.42,1.0,0.48), Color(0.43,0.22,0.30), false, player)
	_sphere(Vector3(0,2.45,-0.75), Vector3(0.19,0.11,0.07), Color(0.18,0.08,0.10), player)
	player.position = Vector3(0,0,2.0)

	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0,2.2,0)
	player.add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0,4.0,10.5)
	camera.fov = 62
	camera_pivot.add_child(camera)
	camera.current = true

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(26,22)
	hud.add_theme_font_size_override("font_size", 25)
	hud.add_theme_color_override("font_color", Color.WHITE)
	hud.add_theme_color_override("font_shadow_color", Color.BLACK)
	hud.add_theme_constant_override("shadow_offset_x", 2)
	hud.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(hud)
	_update_hud()

func _physics_process(delta: float) -> void:
	var input := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): input.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): input.x += 1
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): input.y -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): input.y += 1
	if input.length() > 0.1:
		move_vector = input.normalized()
	player.velocity.x = move_vector.x * 7.0
	player.velocity.z = move_vector.y * 7.0
	player.move_and_slide()
	player.position.x = clampf(player.position.x, -28, 28)
	player.position.z = clampf(player.position.z, -38, 18)
	if move_vector.length() > 0.1:
		player.rotation.y = lerp_angle(player.rotation.y, atan2(move_vector.x, move_vector.y), delta * 8.0)
	move_vector = move_vector.move_toward(Vector2.ZERO, delta * 2.2)
	camera_pivot.rotation.y = lerp_angle(camera_pivot.rotation.y, 0.0, delta * 2.0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE: _smash()
		if event.keycode == KEY_E: _throw_car()
	if event is InputEventScreenTouch and event.pressed:
		var w := get_viewport().get_visible_rect().size.x
		var h := get_viewport().get_visible_rect().size.y
		if event.position.x > w*0.72 and event.position.y > h*0.48: _smash()
		elif event.position.x > w*0.72: _throw_car()
	if event is InputEventScreenDrag:
		var w := get_viewport().get_visible_rect().size.x
		var h := get_viewport().get_visible_rect().size.y
		if event.position.x < w*0.45 and event.position.y > h*0.45:
			move_vector = Vector2((event.position.x-w*0.22)/(w*0.18), (event.position.y-h*0.72)/(h*0.18)).limit_length(1.0)

func _smash() -> void:
	for building in buildings:
		if is_instance_valid(building) and building.global_position.distance_to(player.global_position) < 5.2:
			_break_building(building)
			score += 100
			scale_factor = minf(1.8, scale_factor + 0.025)
			player.scale = Vector3.ONE * scale_factor
			_update_hud()
			break

func _break_building(building: Node3D) -> void:
	var p := building.global_position
	for i in range(14):
		var chunk := RigidBody3D.new()
		var mesh := MeshInstance3D.new()
		var cube := BoxMesh.new()
		var s := rng.randf_range(0.35,0.85)
		cube.size = Vector3(s,s,s)
		mesh.mesh = cube
		mesh.material_override = _mat(Color(0.42,0.45,0.49),0.9)
		chunk.add_child(mesh)
		chunk.position = p + Vector3(rng.randf_range(-2,2),rng.randf_range(1,8),rng.randf_range(-2,2))
		add_child(chunk)
		chunk.apply_impulse(Vector3(rng.randf_range(-5,5),rng.randf_range(2,8),rng.randf_range(-5,5)))
	buildings.erase(building)
	building.queue_free()

func _throw_car() -> void:
	var car := RigidBody3D.new()
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.7,0.7,0.9)
	mesh.mesh = box
	mesh.material_override = _mat(Color(0.72,0.12,0.08),0.3,0.7)
	car.add_child(mesh)
	car.position = player.global_position + Vector3(0,1.5,-1.2)
	add_child(car)
	car.apply_central_impulse(Vector3(0,4,-18))

func _update_hud() -> void:
	hud.text = "COLOSSAL RAMPAGE 3D     CITY DAMAGE: %06d     SIZE: %.2fx" % [score, scale_factor]

func _mat(color: Color, roughness := 0.7, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m

func _box(pos: Vector3, size: Vector3, color: Color, _static := false, parent: Node = self) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = size
	n.mesh = m
	n.position = pos
	n.material_override = _mat(color)
	parent.add_child(n)
	return n

func _sphere(pos: Vector3, size: Vector3, color: Color, parent: Node = self) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = 1.0
	m.height = 2.0
	n.mesh = m
	n.scale = size
	n.position = pos
	n.material_override = _mat(color,0.82)
	parent.add_child(n)
	return n

func _cylinder(pos: Vector3, radius: float, height: float, color: Color) -> void:
	var n := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = radius
	m.bottom_radius = radius*1.15
	m.height = height
	n.mesh = m
	n.position = pos
	n.material_override = _mat(color)
	add_child(n)
