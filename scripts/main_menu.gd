extends Control

const BG := Color("#171A20")
const PANEL := Color("#222832")
const ACCENT := Color("#F2A900")
const TEXT_MAIN := Color("#F4F6F8")
const TEXT_MUTED := Color("#AAB3BE")
const SAVE_PATH := "user://batir_empire_save.cfg"

var game_mode := "career"
var player_name := ""
var specialty := "Génie civil"
var company_name := ""
var starting_cash := 2500000
var loan_amount := 0
var debt := 0
var hired_candidates: Array[String] = []

const CANDIDATES := [
	{"id": "koffi", "name": "Yao Koffi", "role": "Conducteur de travaux", "skill": "Planification de chantier • 4 ans d’expérience", "salary": 280000},
	{"id": "aicha", "name": "Aïcha Traoré", "role": "Ingénieure études de prix", "skill": "Métrés et analyse des coûts • 3 ans", "salary": 240000},
	{"id": "marc", "name": "Marc N’Guessan", "role": "Chef d’équipe maçonnerie", "skill": "Gros œuvre et encadrement • 6 ans", "salary": 190000},
	{"id": "fatou", "name": "Fatou Diallo", "role": "Assistante administrative", "skill": "Dossiers d’appels d’offres • 2 ans", "salary": 160000}
]

var name_input: LineEdit
var company_input: LineEdit
var specialty_select: OptionButton
var loan_select: OptionButton

func _ready() -> void:
	_show_main_menu()

func _clear_screen() -> void:
	for child in get_children():
		child.queue_free()

func _make_layout() -> VBoxContainer:
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 38)
	margin.add_theme_constant_override("margin_bottom", 38)
	scroll.add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_child(layout)
	return layout

func _add_label(parent: VBoxContainer, value: String, size: int = 16, color: Color = TEXT_MAIN) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func _add_button(parent: VBoxContainer, value: String, callback: Callable, secondary: bool = false) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(0, 56)
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", TEXT_MAIN if secondary else BG)
	var normal := StyleBoxFlat.new()
	normal.bg_color = PANEL if secondary else ACCENT
	normal.set_corner_radius_all(12)
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = Color("#343D49") if secondary else Color("#FFC233")
	button.add_theme_stylebox_override("hover", hover)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _add_field_label(parent: VBoxContainer, value: String) -> void:
	_add_label(parent, value, 13, TEXT_MUTED)

func _show_main_menu() -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "SIMULATION ENTREPRENEURIALE • BTP", 13, ACCENT)
	_add_label(layout, "BÂTIR\nEMPIRE", 54)
	_add_label(layout, "Construis aujourd'hui. Bâtis ton empire demain.", 17, TEXT_MUTED)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 34
	layout.add_child(spacer)
	_add_label(layout, "La République de Kandora t'attend.", 22)
	_add_label(layout, "Pars de ton diplôme, crée ton entreprise, recrute tes premiers talents et prépare-toi à décrocher tes marchés.", 15, TEXT_MUTED)
	var saved := _has_save()
	if saved:
		_add_button(layout, "REPRENDRE MA PARTIE", _load_game)
	_add_button(layout, "NOUVELLE CARRIÈRE", _start_career)
	_add_button(layout, "MODE LIBRE", _start_free, true)
	_add_label(layout, "PROTOTYPE JOUABLE • SAUVEGARDE LOCALE", 11, TEXT_MUTED)

func _start_career() -> void:
	game_mode = "career"
	starting_cash = 2500000
	loan_amount = 0
	_show_creation_form()

func _start_free() -> void:
	game_mode = "free"
	starting_cash = 25000000
	loan_amount = 0
	_show_creation_form()

func _show_creation_form() -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "ÉTAPE 01 • CRÉATION", 13, ACCENT)
	_add_label(layout, "Ton départ dans le BTP", 30)
	_add_label(layout, "Tu viens d'obtenir ton diplôme. Définis ton profil et donne un nom à ton entreprise.", 15, TEXT_MUTED)

	_add_field_label(layout, "NOM DU DIRIGEANT")
	name_input = LineEdit.new()
	name_input.placeholder_text = "Ex. : Amadou Koné"
	name_input.custom_minimum_size.y = 52
	layout.add_child(name_input)

	_add_field_label(layout, "SPÉCIALITÉ DE FORMATION")
	specialty_select = OptionButton.new()
	for item in ["Génie civil", "Bâtiment", "Travaux publics", "Géotechnique", "Hydraulique", "Architecture"]:
		specialty_select.add_item(item)
	specialty_select.custom_minimum_size.y = 52
	layout.add_child(specialty_select)

	_add_field_label(layout, "NOM DE L'ENTREPRISE")
	company_input = LineEdit.new()
	company_input.placeholder_text = "Ex. : KANDORA BTP"
	company_input.custom_minimum_size.y = 52
	layout.add_child(company_input)

	if game_mode == "career":
		_add_field_label(layout, "FINANCEMENT BANCAIRE")
		loan_select = OptionButton.new()
		loan_select.add_item("Aucun prêt — 0")
		loan_select.set_item_metadata(0, 0)
		loan_select.add_item("Petit prêt — 2 M")
		loan_select.set_item_metadata(1, 2000000)
		loan_select.add_item("Prêt moyen — 5 M")
		loan_select.set_item_metadata(2, 5000000)
		loan_select.custom_minimum_size.y = 52
		layout.add_child(loan_select)
		_add_label(layout, "Capital de départ : " + _format_money(starting_cash) + ". Le prêt augmente ta trésorerie, mais crée une dette à rembourser.", 13, TEXT_MUTED)
	else:
		_add_label(layout, "Capital de départ libre : " + _format_money(starting_cash) + ". Aucun prêt ni difficulté financière initiale.", 13, TEXT_MUTED)

	_add_button(layout, "CRÉER MON ENTREPRISE", _create_company)
	_add_button(layout, "RETOUR", _show_main_menu, true)

func _create_company() -> void:
	player_name = name_input.text.strip_edges()
	company_name = company_input.text.strip_edges()
	if player_name.is_empty() or company_name.is_empty():
		_show_validation_error("Renseigne le nom du dirigeant et celui de l'entreprise.")
		return
	specialty = specialty_select.get_item_text(specialty_select.selected)
	if game_mode == "career":
		loan_amount = int(loan_select.get_item_metadata(loan_select.selected))
	else:
		loan_amount = 0
	debt = loan_amount
	_save_game()
	_show_dashboard()

func _show_validation_error(message: String) -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "Informations manquantes"
	dialog.dialog_text = message
	add_child(dialog)
	dialog.popup_centered()

func _show_dashboard() -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "SIÈGE SOCIAL • KANDORA", 13, ACCENT)
	_add_label(layout, "Bienvenue, " + player_name + ".", 30)
	_add_label(layout, company_name + "  |  " + specialty, 15, TEXT_MUTED)

	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.set_corner_radius_all(16)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", style)
	layout.add_child(panel)
	var stats := VBoxContainer.new()
	stats.add_theme_constant_override("separation", 10)
	panel.add_child(stats)
	_add_label(stats, "TRÉSORERIE", 12, TEXT_MUTED)
	_add_label(stats, _format_money(starting_cash + loan_amount), 28, ACCENT)
	_add_label(stats, "Masse salariale mensuelle : " + _format_money(_calculate_payroll()), 14)
	_add_label(stats, "Effectif : " + str(hired_candidates.size()) + " salarié(s)", 14)
	_add_label(stats, "Dette bancaire : " + _format_money(debt), 15)
	_add_label(stats, "Mode : " + ("Carrière" if game_mode == "career" else "Libre"), 13, TEXT_MUTED)

	_add_label(layout, "TON PREMIER OBJECTIF", 13, ACCENT)
	_add_label(layout, "Structurer ton entreprise", 22)
	_add_label(layout, "Tu as créé ton entreprise. La prochaine étape sera de constituer ton équipe, d'étudier un premier appel d'offres et de préparer une offre technique et financière.", 15, TEXT_MUTED)
	_add_button(layout, "CONSULTER LES CV / RECRUTER", _show_recruitment)
	_add_button(layout, "SAUVEGARDER LA PARTIE", _save_and_confirm, true)
	_add_button(layout, "RETOUR AU MENU", _show_main_menu, true)

func _show_recruitment() -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "RECRUTEMENT • CANDIDATURES", 13, ACCENT)
	_add_label(layout, "Constitue ta première équipe", 28)
	_add_label(layout, "Étudie les profils, compare les compétences et les salaires. Chaque recrutement augmente durablement tes charges mensuelles.", 14, TEXT_MUTED)
	_add_label(layout, "Masse salariale engagée : " + _format_money(_calculate_payroll()) + " / mois", 17, ACCENT)
	for candidate in CANDIDATES:
		var card := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = PANEL
		style.set_corner_radius_all(14)
		style.content_margin_left = 16
		style.content_margin_right = 16
		style.content_margin_top = 14
		style.content_margin_bottom = 14
		card.add_theme_stylebox_override("panel", style)
		layout.add_child(card)
		var details := VBoxContainer.new()
		details.add_theme_constant_override("separation", 7)
		card.add_child(details)
		_add_label(details, str(candidate["name"]), 19)
		_add_label(details, str(candidate["role"]), 15, ACCENT)
		_add_label(details, str(candidate["skill"]), 13, TEXT_MUTED)
		_add_label(details, "Prétention salariale : " + _format_money(int(candidate["salary"])) + " / mois", 13)
		var candidate_id := str(candidate["id"])
		if hired_candidates.has(candidate_id):
			_add_label(details, "RECRUTÉ", 13, Color("#79C99A"))
		else:
			_add_button(details, "RECRUTER CE CANDIDAT", Callable(self, "_hire_candidate").bind(candidate))
	_add_button(layout, "RETOUR AU SIÈGE", _show_dashboard, true)

func _hire_candidate(candidate: Dictionary) -> void:
	var candidate_id := str(candidate["id"])
	if hired_candidates.has(candidate_id):
		return
	hired_candidates.append(candidate_id)
	_save_game()
	_show_recruitment()

func _calculate_payroll() -> int:
	var total := 0
	for candidate in CANDIDATES:
		if hired_candidates.has(str(candidate["id"])):
			total += int(candidate["salary"])
	return total

func _format_money(value: int) -> String:
	var absolute_value := absf(float(value))
	var amount := float(value)
	var suffix := ""
	if absolute_value >= 1000000000.0:
		amount /= 1000000000.0
		suffix = " Md"
	elif absolute_value >= 1000000.0:
		amount /= 1000000.0
		suffix = " M"
	elif absolute_value >= 1000.0:
		amount /= 1000.0
		suffix = " k"
	else:
		return str(value)
	var formatted := str(snappedf(amount, 0.1)).replace(".", ",")
	if formatted.ends_with(",0"):
		formatted = formatted.trim_suffix(",0")
	return formatted + suffix

func _has_save() -> bool:
	var config := ConfigFile.new()
	return config.load(SAVE_PATH) == OK and config.has_section("game")

func _save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("game", "mode", game_mode)
	config.set_value("game", "player_name", player_name)
	config.set_value("game", "specialty", specialty)
	config.set_value("game", "company_name", company_name)
	config.set_value("game", "starting_cash", starting_cash)
	config.set_value("game", "loan_amount", loan_amount)
	config.set_value("game", "debt", debt)
	config.set_value("game", "hired_candidates", hired_candidates)
	config.set_value("game", "save_version", 1)
	config.save(SAVE_PATH)

func _load_game() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		_show_main_menu()
		return
	game_mode = str(config.get_value("game", "mode", "career"))
	player_name = str(config.get_value("game", "player_name", ""))
	specialty = str(config.get_value("game", "specialty", "Génie civil"))
	company_name = str(config.get_value("game", "company_name", ""))
	starting_cash = int(config.get_value("game", "starting_cash", 2500000))
	loan_amount = int(config.get_value("game", "loan_amount", 0))
	debt = int(config.get_value("game", "debt", loan_amount))
	hired_candidates.clear()
	for candidate_id in config.get_value("game", "hired_candidates", []):
		hired_candidates.append(str(candidate_id))
	_show_dashboard()

func _save_and_confirm() -> void:
	_save_game()
	var dialog := AcceptDialog.new()
	dialog.title = "Partie sauvegardée"
	dialog.dialog_text = "Ta progression est enregistrée sur cet appareil."
	add_child(dialog)
	dialog.popup_centered()
