extends CharacterBody3D

const SPEED := 7.0
const ACCELERATION := 18.0
const JUMP_VELOCITY := 5.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var yaw := 0.0
var pitch := -0.18
var camera_pivot: Node3D
var move_vector := Vector2.ZERO
var look_touch_id := -1
var move_touch_id := -1
var move_origin := Vector2.ZERO
var look_last := Vector2.ZERO

func _ready() -> void:
	_build_body()
	_build_camera()
	_build_touch_ui()

func _build_body() -> void:
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	var mesh := MeshInstance3D.new()
	mesh.mesh = capsule
	mesh.position.y = 0.9
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.82, 0.29, 0.19)
	mat.roughness = 0.8
	mesh.material_override = mat
	add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.35
	add_child(camera_pivot)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 2.2, 6.8)
	camera.current = true
	camera.fov = 72
	camera_pivot.add_child(camera)
	camera.look_at(camera_pivot.global_position + Vector3(0, 0.8, -4), Vector3.UP)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		if Input.is_action_just_pressed("ui_accept"):
			velocity.y = JUMP_VELOCITY
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if move_vector.length() > 0.1:
		input_dir = move_vector
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	velocity.x = move_toward(velocity.x, direction.x * SPEED, ACCELERATION * delta)
	velocity.z = move_toward(velocity.z, direction.z * SPEED, ACCELERATION * delta)
	move_and_slide()
	camera_pivot.rotation.y = yaw
	camera_pivot.rotation.x = pitch

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		yaw -= event.relative.x * 0.004
		pitch = clamp(pitch - event.relative.y * 0.003, -0.65, 0.25)
	elif event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < get_viewport().get_visible_rect().size.x * 0.48 and move_touch_id == -1:
				move_touch_id = event.index
				move_origin = event.position
			else:
				look_touch_id = event.index
				look_last = event.position
		else:
			if event.index == move_touch_id:
				move_touch_id = -1
				move_vector = Vector2.ZERO
			if event.index == look_touch_id:
				look_touch_id = -1
	elif event is InputEventScreenDrag:
		if event.index == move_touch_id:
			move_vector = ((event.position - move_origin) / 65.0).limit_length(1.0)
		elif event.index == look_touch_id:
			var delta_pos := event.position - look_last
			yaw -= delta_pos.x * 0.006
			pitch = clamp(pitch - delta_pos.y * 0.004, -0.65, 0.25)
			look_last = event.position

func _build_touch_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var hint := Label.new()
	hint.text = "Lado izquierdo: mover     Lado derecho: cámara"
	hint.anchor_left = 0.5
	hint.anchor_top = 1.0
	hint.anchor_right = 0.5
	hint.anchor_bottom = 1.0
	hint.offset_left = -190
	hint.offset_top = -36
	hint.offset_right = 190
	hint.offset_bottom = -12
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.8))
	layer.add_child(hint)

	var jump_button := Button.new()
	jump_button.text = "SALTAR"
	jump_button.anchor_left = 1.0
	jump_button.anchor_top = 1.0
	jump_button.anchor_right = 1.0
	jump_button.anchor_bottom = 1.0
	jump_button.offset_left = -142
	jump_button.offset_top = -112
	jump_button.offset_right = -24
	jump_button.offset_bottom = -48
	jump_button.add_theme_font_size_override("font_size", 15)
	jump_button.pressed.connect(_jump)
	layer.add_child(jump_button)

func _jump() -> void:
	if is_on_floor():
		velocity.y = JUMP_VELOCITY
