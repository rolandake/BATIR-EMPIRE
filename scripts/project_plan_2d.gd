extends Control

var project_title := "Projet"
var client_name := "Maître d’ouvrage"
var project_kind := "building"

const INK := Color("#17232E")
const MUTED := Color("#687783")
const ACCENT := Color("#B58A4A")
const PAPER := Color("#F8F8F3")

func _ready() -> void:
	custom_minimum_size = Vector2(0, 560)
	queue_redraw()

func configure(title: String, client: String, kind: String) -> void:
	project_title = title
	client_name = client
	project_kind = kind
	queue_redraw()

func _draw() -> void:
	var bounds := Rect2(Vector2(8, 8), size - Vector2(16, 16))
	draw_rect(bounds, PAPER, true)
	draw_rect(bounds, Color("#AEB8BF"), false, 1.5)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(28, 34), "DOSSIER GRAPHIQUE • PLAN DE PRINCIPE", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, INK)
	draw_string(font, Vector2(28, 56), project_title.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, size.x - 56, 18, INK)
	draw_line(Vector2(28, 70), Vector2(size.x - 28, 70), ACCENT, 2.0)
	var margin_left := 110.0 if size.x > 600.0 else 42.0
	var origin := Vector2(margin_left, 112)
	var scale_factor := minf((size.x - margin_left - 110.0) / 36.0, (size.y - 190.0) / 23.0)
	if project_kind == "road":
		_draw_road_plan(origin, scale_factor)
	else:
		_draw_building_plan(origin, scale_factor)
	_draw_north_arrow(Vector2(size.x - 105, 120))
	_draw_title_block()
	_draw_disclaimer()

func _draw_building_plan(origin: Vector2, s: float) -> void:
	var w := 30.0 * s
	var h := 18.0 * s
	var outer := Rect2(origin, Vector2(w, h))
	draw_rect(outer, Color("#FFFFFF"), true)
	draw_rect(outer, INK, false, 8.0)
	var vertical := [10.0, 20.0]
	for x in vertical:
		draw_line(origin + Vector2(x * s, 0), origin + Vector2(x * s, h), INK, 4.0)
	draw_line(origin + Vector2(0, 9.0 * s), origin + Vector2(w, 9.0 * s), INK, 4.0)
	# Openings and window bands are deliberately shown as technical drafting symbols.
	for x in [3.0, 6.0, 13.0, 16.0, 23.0, 26.0]:
		draw_line(origin + Vector2(x * s, 0), origin + Vector2((x + 1.2) * s, 0), Color("#F8F8F3"), 10.0)
		draw_line(origin + Vector2(x * s, 0), origin + Vector2((x + 1.2) * s, 0), Color("#397C9A"), 2.0)
	for x in [4.0, 14.0, 24.0]:
		draw_line(origin + Vector2(x * s, h), origin + Vector2((x + 1.4) * s, h), Color("#F8F8F3"), 10.0)
		draw_line(origin + Vector2(x * s, h), origin + Vector2((x + 1.4) * s, h), Color("#397C9A"), 2.0)
	if project_title.to_lower().contains("école") or project_title.to_lower().contains("scolaire"):
		_draw_room_label(origin + Vector2(5*s, 4.5*s), "CLASSE 01", "≈ 45 m²")
		_draw_room_label(origin + Vector2(15*s, 4.5*s), "CLASSE 02", "≈ 45 m²")
		_draw_room_label(origin + Vector2(25*s, 4.5*s), "CLASSE 03", "≈ 45 m²")
		_draw_room_label(origin + Vector2(5*s, 13.5*s), "CLASSE 04", "≈ 45 m²")
		_draw_room_label(origin + Vector2(15*s, 13.5*s), "ADMINISTRATION", "≈ 60 m²")
		_draw_room_label(origin + Vector2(25*s, 13.5*s), "SANITAIRES", "≈ 35 m²")
	elif project_title.to_lower().contains("santé") or project_title.to_lower().contains("sante"):
		_draw_room_label(origin + Vector2(5*s, 4.5*s), "ACCUEIL", "≈ 45 m²")
		_draw_room_label(origin + Vector2(15*s, 4.5*s), "CONSULTATION 01", "≈ 45 m²")
		_draw_room_label(origin + Vector2(25*s, 4.5*s), "CONSULTATION 02", "≈ 45 m²")
		_draw_room_label(origin + Vector2(5*s, 13.5*s), "SOINS", "≈ 45 m²")
		_draw_room_label(origin + Vector2(15*s, 13.5*s), "OBSERVATION", "≈ 60 m²")
		_draw_room_label(origin + Vector2(25*s, 13.5*s), "PHARMACIE", "≈ 35 m²")
	else:
		_draw_room_label(origin + Vector2(5*s, 4.5*s), "ESPACE A", "≈ 45 m²")
		_draw_room_label(origin + Vector2(15*s, 4.5*s), "ESPACE B", "≈ 45 m²")
		_draw_room_label(origin + Vector2(25*s, 4.5*s), "ESPACE C", "≈ 45 m²")
		_draw_room_label(origin + Vector2(5*s, 13.5*s), "BUREAUX", "≈ 45 m²")
		_draw_room_label(origin + Vector2(15*s, 13.5*s), "ESPACE COMMUN", "≈ 60 m²")
		_draw_room_label(origin + Vector2(25*s, 13.5*s), "SANITAIRES", "≈ 35 m²")
	_draw_dimension(origin, origin + Vector2(w, 0), "30,00 m", Vector2(0, -28))
	_draw_dimension(origin, origin + Vector2(0, h), "18,00 m", Vector2(-38, 0))
	draw_string(ThemeDB.fallback_font, origin + Vector2(0, h + 28), "ÉCHELLE GRAPHIQUE INDICATIVE • PLAN RDC", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, MUTED)

func _draw_room_label(center: Vector2, name: String, area: String) -> void:
	draw_string(ThemeDB.fallback_font, center + Vector2(-48, -2), name, HORIZONTAL_ALIGNMENT_CENTER, 96, 11, INK)
	draw_string(ThemeDB.fallback_font, center + Vector2(-48, 15), area, HORIZONTAL_ALIGNMENT_CENTER, 96, 10, MUTED)

func _draw_dimension(a: Vector2, b: Vector2, label: String, offset: Vector2) -> void:
	var p1 := a + offset
	var p2 := b + offset
	draw_line(p1, p2, MUTED, 1.0)
	draw_line(p1 + Vector2(-4, -4), p1 + Vector2(4, 4), MUTED, 1.0)
	draw_line(p2 + Vector2(-4, -4), p2 + Vector2(4, 4), MUTED, 1.0)
	draw_string(ThemeDB.fallback_font, (p1 + p2) * 0.5 + Vector2(0, -5), label, HORIZONTAL_ALIGNMENT_CENTER, -1, 10, MUTED)

func _draw_road_plan(origin: Vector2, s: float) -> void:
	var road := Rect2(origin + Vector2(0, 5*s), Vector2(34*s, 8*s))
	draw_rect(Rect2(origin, Vector2(34*s, 18*s)), Color("#E8E9E4"), true)
	draw_rect(road, Color("#555E65"), true)
	draw_line(road.position + Vector2(0, road.size.y*0.5), road.position + Vector2(road.size.x, road.size.y*0.5), Color("#F4E8A8"), 2.0)
	for x in range(1, 34, 3):
		draw_line(origin + Vector2(x*s, 9*s), origin + Vector2((x+1.5)*s, 9*s), Color("#FFF5C9"), 2.0)
	draw_rect(Rect2(origin + Vector2(0, 4.2*s), Vector2(34*s, 0.8*s)), Color("#B9C2B9"), true)
	draw_rect(Rect2(origin + Vector2(0, 13*s), Vector2(34*s, 0.8*s)), Color("#B9C2B9"), true)
	for x in [5.0, 12.0, 19.0, 26.0]:
		draw_rect(Rect2(origin + Vector2(x*s, 1.0*s), Vector2(2.2*s, 2.0*s)), Color("#C7D2C2"), true)
		draw_rect(Rect2(origin + Vector2(x*s, 15*s), Vector2(2.2*s, 2.0*s)), Color("#C7D2C2"), true)
	_draw_dimension(origin + Vector2(0, 18*s), origin + Vector2(34*s, 18*s), "34,00 m • emprise indicative", Vector2(0, 26))
	draw_string(ThemeDB.fallback_font, origin + Vector2(9*s, 9.0*s + 5), "CHAUSSÉE • AXE DE CIRCULATION", HORIZONTAL_ALIGNMENT_CENTER, 16*s, 12, Color.WHITE)

func _draw_north_arrow(pos: Vector2) -> void:
	draw_line(pos + Vector2(0, 35), pos, INK, 2.0)
	draw_colored_polygon(PackedVector2Array([pos, pos+Vector2(-7, 13), pos+Vector2(7, 13)]), ACCENT)
	draw_string(ThemeDB.fallback_font, pos + Vector2(-5, -8), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, INK)

func _draw_title_block() -> void:
	var y := size.y - (112 if size.x < 560.0 else 86)
	draw_line(Vector2(24, y), Vector2(size.x - 24, y), INK, 1.2)
	if size.x < 560.0:
		draw_string(ThemeDB.fallback_font, Vector2(28, y + 20), "MAÎTRE D’OUVRAGE : " + client_name, HORIZONTAL_ALIGNMENT_LEFT, size.x - 56, 10, INK)
		draw_string(ThemeDB.fallback_font, Vector2(28, y + 39), "BÂTIR EMPIRE • ÉTUDE DE CONCEPT", HORIZONTAL_ALIGNMENT_LEFT, size.x - 56, 9, MUTED)
		draw_string(ThemeDB.fallback_font, Vector2(28, y + 58), "PLAN A-01 • INDICE 00 • FORMAT A3", HORIZONTAL_ALIGNMENT_LEFT, size.x - 56, 9, INK)
	else:
		draw_string(ThemeDB.fallback_font, Vector2(28, y + 23), "MAÎTRE D’OUVRAGE : " + client_name, HORIZONTAL_ALIGNMENT_LEFT, size.x * 0.55, 11, INK)
		draw_string(ThemeDB.fallback_font, Vector2(28, y + 45), "BÂTIR EMPIRE • ÉTUDE DE CONCEPT", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, MUTED)
		draw_string(ThemeDB.fallback_font, Vector2(size.x - 245, y + 23), "PLAN : A-01 • INDICE 00", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, INK)
		draw_string(ThemeDB.fallback_font, Vector2(size.x - 245, y + 45), "FORMAT : A3 • NON EXÉCUTIF", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, MUTED)

func _draw_disclaimer() -> void:
	draw_string(ThemeDB.fallback_font, Vector2(28, size.y - 18), "DOCUMENT DE SIMULATION • À FAIRE VALIDER PAR UN ARCHITECTE / BET AVANT EXÉCUTION", HORIZONTAL_ALIGNMENT_LEFT, size.x - 56, 9, Color("#9A5B42"))
