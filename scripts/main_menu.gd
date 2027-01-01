extends Control

const CITY_SCENE := "res://scenes/city.tscn"

var root: VBoxContainer
var panel: PanelContainer

func _ready() -> void:
	_build_menu()

func _build_menu() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.035, 0.045, 0.065)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var glow := ColorRect.new()
	glow.color = Color(0.35, 0.12, 0.08, 0.16)
	glow.position = Vector2(0, 0)
	glow.size = Vector2(1280, 300)
	add_child(glow)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(420, 0)
	center.add_child(panel)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.085, 0.11, 0.96)
	style.border_color = Color(0.78, 0.28, 0.18)
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	style.content_margin_left = 34
	style.content_margin_right = 34
	style.content_margin_top = 30
	style.content_margin_bottom = 30
	panel.add_theme_stylebox_override("panel", style)

	root = VBoxContainer.new()
	root.add_theme_constant_override("separation", 14)
	panel.add_child(root)

	var title := Label.new()
	title.text = "PIXELBACK"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.96, 0.91, 0.86))
	root.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "CIUDAD ABIERTA · PROTOTIPO 3D"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 11)
	subtitle.add_theme_color_override("font_color", Color(0.65, 0.68, 0.72))
	root.add_child(subtitle)
	_add_spacer(18)
	_add_button("JUGAR", _on_play, true)
	_add_button("AJUSTES", _on_settings)
	_add_button("ACERCA DE", _on_about)
	_add_spacer(8)
	var footer := Label.new()
	footer.text = "VERSIÓN DE DESARROLLO"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 10)
	footer.add_theme_color_override("font_color", Color(0.45, 0.49, 0.54))
	root.add_child(footer)

func _add_spacer(height: float) -> void:
	var spacer := Control.new()
	spacer.custom_minimum_size.y = height
	root.add_child(spacer)

func _add_button(caption: String, action: Callable, primary := false) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(330, 54)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 16)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.68, 0.20, 0.14) if primary else Color(0.12, 0.15, 0.19)
	normal.border_color = Color(0.86, 0.38, 0.25) if primary else Color(0.25, 0.29, 0.34)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(9)
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = Color(0.78, 0.26, 0.18) if primary else Color(0.17, 0.21, 0.26)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.pressed.connect(action)
	root.add_child(button)

func _on_play() -> void:
	get_tree().change_scene_to_file(CITY_SCENE)

func _on_settings() -> void:
	_show_message("AJUSTES", "Los ajustes gráficos y de sonido se incorporarán en la siguiente etapa.")

func _on_about() -> void:
	_show_message("PIXELBACK", "Un proyecto original de acción arcade en una ciudad 3D estilizada.")

func _show_message(title_text: String, body_text: String) -> void:
	var dialog := AcceptDialog.new()
	dialog.title = title_text
	dialog.dialog_text = body_text
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.popup_centered()
