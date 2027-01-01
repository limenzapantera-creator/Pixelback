extends Node3D

const PLAYER_SCRIPT := preload("res://scripts/player_controller.gd")
var player: CharacterBody3D

func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_roads()
	_build_buildings()
	_spawn_player()
	_build_hud()

func _material(color: Color, roughness := 0.9) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	return mat

func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = mat
	parent.add_child(instance)
	return instance

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.20, 0.32)
	sky_mat.sky_horizon_color = Color(0.72, 0.48, 0.34)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.58, 0.62, 0.72)
	env.ambient_light_energy = 0.7
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.15
	add_child(sun)

func _build_ground() -> void:
	_box(self, Vector3(150, 0.5, 150), Vector3(0, -0.35, 0), _material(Color(0.22, 0.31, 0.25)))
	var ground_body := StaticBody3D.new()
	ground_body.position = Vector3(0, -0.35, 0)
	var ground_shape := CollisionShape3D.new()
	var ground_box := BoxShape3D.new()
	ground_box.size = Vector3(150, 0.5, 150)
	ground_shape.shape = ground_box
	ground_body.add_child(ground_shape)
	add_child(ground_body)

func _build_roads() -> void:
	var road := _material(Color(0.105, 0.12, 0.14))
	var line := _material(Color(0.86, 0.72, 0.42))
	_box(self, Vector3(150, 0.08, 12), Vector3(0, -0.06, 0), road)
	_box(self, Vector3(12, 0.08, 150), Vector3(0, -0.055, 0), road)
	for i in range(-6, 7):
		_box(self, Vector3(3.0, 0.025, 0.16), Vector3(i * 10.0, 0.0, 0), line)
		_box(self, Vector3(0.16, 0.025, 3.0), Vector3(0, 0.005, i * 10.0), line)

func _build_buildings() -> void:
	var palette := [
		Color(0.54, 0.35, 0.28), Color(0.34, 0.43, 0.52),
		Color(0.67, 0.57, 0.42), Color(0.38, 0.48, 0.42),
		Color(0.48, 0.39, 0.52)
	]
	var window_mat := _material(Color(0.72, 0.78, 0.76))
	var index := 0
	for x in range(-3, 4):
		for z in range(-3, 4):
			if abs(x) <= 1 and abs(z) <= 1:
				continue
			var width := 7.0 + float((index * 3) % 4)
			var depth := 7.0 + float((index * 5) % 4)
			var floors := 2 + (index * 7) % 5
			var height := float(floors) * 2.7
			var pos := Vector3(x * 19.0, height * 0.5, z * 19.0)
			var building := Node3D.new()
			building.position = pos
			add_child(building)
			var facade := _box(building, Vector3(width, height, depth), Vector3.ZERO, _material(palette[index % palette.size()]))
			var facade_shader := load("res://materials/building_facade.gdshader") as Shader
			var facade_material := ShaderMaterial.new()
			facade_material.shader = facade_shader
			facade_material.set_shader_parameter("wall_color", palette[index % palette.size()])
			facade.material_override = facade_material
			var building_body := StaticBody3D.new()
			var building_collision := CollisionShape3D.new()
			var building_shape := BoxShape3D.new()
			building_shape.size = Vector3(width, height, depth)
			building_collision.shape = building_shape
			building_body.add_child(building_collision)
			building.add_child(building_body)
			for floor in range(floors):
				for side in [-1.0, 1.0]:
					_box(building, Vector3(1.0, 1.05, 0.08), Vector3(side * width * 0.24, -height * 0.5 + 1.6 + floor * 2.7, depth * 0.5 + 0.045), window_mat)
			index += 1

func _spawn_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 1.1, 5)
	player.set_script(PLAYER_SCRIPT)
	add_child(player)

func _build_hud() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)
	var back := Button.new()
	back.text = "MENÚ"
	back.position = Vector2(18, 18)
	back.custom_minimum_size = Vector2(100, 44)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	hud.add_child(back)
	var info := Label.new()
	info.text = "PIXELBACK  /  ZONA DE PRUEBAS"
	info.position = Vector2(18, 72)
	info.add_theme_color_override("font_color", Color(1, 1, 1))
	hud.add_child(info)
