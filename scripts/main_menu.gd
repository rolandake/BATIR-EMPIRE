extends Control

const BG := Color("#171A20")
const PANEL := Color("#222832")
const ACCENT := Color("#F2A900")
const TEXT_MAIN := Color("#F4F6F8")
const TEXT_MUTED := Color("#AAB3BE")

func _ready() -> void:
	_build_interface()

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 34)
	margin.add_theme_constant_override("margin_right", 34)
	margin.add_theme_constant_override("margin_top", 52)
	margin.add_theme_constant_override("margin_bottom", 42)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 18)
	margin.add_child(layout)

	var eyebrow := Label.new()
	eyebrow.text = "SIMULATION ENTREPRENEURIALE • BTP"
	eyebrow.add_theme_color_override("font_color", ACCENT)
	eyebrow.add_theme_font_size_override("font_size", 13)
	layout.add_child(eyebrow)

	var title := Label.new()
	title.text = "BÂTIR\nEMPIRE"
	title.add_theme_color_override("font_color", TEXT_MAIN)
	title.add_theme_font_size_override("font_size", 54)
	title.add_theme_constant_override("line_spacing", -8)
	layout.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Construis aujourd'hui. Bâtis ton empire demain."
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_color_override("font_color", TEXT_MUTED)
	subtitle.add_theme_font_size_override("font_size", 17)
	layout.add_child(subtitle)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(spacer)

	var panel := PanelContainer.new()
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = PANEL
	panel_style.set_corner_radius_all(18)
	panel_style.content_margin_left = 22
	panel_style.content_margin_right = 22
	panel_style.content_margin_top = 24
	panel_style.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", panel_style)
	layout.add_child(panel)

	var panel_layout := VBoxContainer.new()
	panel_layout.add_theme_constant_override("separation", 14)
	panel.add_child(panel_layout)

	var welcome := Label.new()
	welcome.text = "Ton entreprise commence ici."
	welcome.add_theme_color_override("font_color", TEXT_MAIN)
	welcome.add_theme_font_size_override("font_size", 21)
	panel_layout.add_child(welcome)

	var description := Label.new()
	description.text = "Pars de ton diplôme, décroche tes premiers marchés et développe une entreprise de construction dans la République de Kandora."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_color_override("font_color", TEXT_MUTED)
	panel_layout.add_child(description)

	var career_button := _make_button("MODE CARRIÈRE")
	career_button.pressed.connect(_show_notice)
	panel_layout.add_child(career_button)

	var free_button := _make_button("MODE LIBRE")
	free_button.pressed.connect(_show_notice)
	panel_layout.add_child(free_button)

	var footer := Label.new()
	footer.text = "VERSION PROTOTYPE • V1 EN CONSTRUCTION"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_color_override("font_color", TEXT_MUTED)
	footer.add_theme_font_size_override("font_size", 11)
	layout.add_child(footer)

func _make_button(label_text: String) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(0, 58)
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color("#171A20"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = ACCENT
	normal.set_corner_radius_all(12)
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = Color("#FFC233")
	button.add_theme_stylebox_override("hover", hover)
	var pressed := normal.duplicate()
	pressed.bg_color = Color("#D99500")
	button.add_theme_stylebox_override("pressed", pressed)
	return button

func _show_notice() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "BÂTIR EMPIRE"
	dialog.dialog_text = "Le parcours de jeu sera intégré dans la prochaine étape du prototype."
	add_child(dialog)
	dialog.popup_centered()
