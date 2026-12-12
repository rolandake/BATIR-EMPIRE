extends Control

class MarketPreview extends Control:
	var market_type := "Bâtiment"
	var seed_value := 0

	func _ready() -> void:
		custom_minimum_size = Vector2(0, 150 if market_type.begins_with("Office") else 218)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 20.0:
			return
		if market_type.begins_with("Office"):
			_draw_office_space(w, h)
			return
		draw_rect(Rect2(Vector2.ZERO, size), Color("#9CB8C8"))
		draw_rect(Rect2(0, h * 0.58, w, h * 0.42), Color("#89958A"))
		# Horizon, distant city and clouds.
		draw_circle(Vector2(w * 0.82, h * 0.19), h * 0.09, Color("#F4D58A"))
		for i in range(4):
			var bx := w * (0.04 + float(i) * 0.13)
			var bh := h * (0.16 + float((i + seed_value) % 3) * 0.06)
			draw_rect(Rect2(bx, h * 0.58 - bh, w * 0.09, bh), Color("#71818A"))
			for wy in range(2):
				for wx in range(2):
					draw_rect(Rect2(bx + w * (0.018 + float(wx) * 0.04), h * 0.58 - bh + h * (0.035 + float(wy) * 0.055), w * 0.018, h * 0.025), Color("#D7D5BD"))
		if market_type == "Voirie":
			_draw_road(w, h)
		elif market_type == "Assainissement":
			_draw_drainage(w, h)
		elif market_type == "Logement":
			_draw_housing(w, h)
		elif market_type == "Santé":
			_draw_health(w, h)
		elif market_type == "Équipement marchand":
			_draw_market_hall(w, h)
		elif market_type == "Réhabilitation":
			_draw_renovation(w, h)
		else:
			_draw_building(w, h)
		_draw_construction_context(w, h)
		_draw_site_workers(w, h)
		# Foreground safety barrier and site sign.
		draw_rect(Rect2(w * 0.04, h * 0.82, w * 0.92, h * 0.035), Color("#E8E2D2"))
		for i in range(9):
			var px := w * (0.06 + float(i) * 0.105)
			draw_line(Vector2(px, h * 0.82), Vector2(px + w * 0.025, h * 0.855), Color("#E5A13A"), 3.0)
		draw_rect(Rect2(w * 0.73, h * 0.67, w * 0.21, h * 0.12), Color("#25313A"))
		draw_rect(Rect2(w * 0.75, h * 0.69, w * 0.17, h * 0.025), Color("#F2A900"))
		draw_rect(Rect2(w * 0.75, h * 0.735, w * 0.12, h * 0.012), Color("#DCE3E8"))

	func _draw_building(w: float, h: float) -> void:
		var x := w * 0.34
		var y := h * 0.20
		draw_rect(Rect2(x + 5, y + 6, w * 0.31, h * 0.52), Color("#58636B"))
		draw_rect(Rect2(x, y, w * 0.31, h * 0.52), Color("#D5D0C3"))
		draw_rect(Rect2(x - 5, y - 5, w * 0.31 + 10, h * 0.045), Color("#6F777B"))
		for floor in range(3):
			for col in range(3):
				draw_rect(Rect2(x + w * (0.035 + float(col) * 0.09), y + h * (0.07 + float(floor) * 0.14), w * 0.055, h * 0.085), Color("#547A8B"))
		draw_rect(Rect2(x + w * 0.12, y + h * 0.39, w * 0.07, h * 0.13), Color("#6B5748"))

	func _draw_road(w: float, h: float) -> void:
		draw_colored_polygon(PackedVector2Array([Vector2(w * 0.15, h), Vector2(w * 0.43, h * 0.57), Vector2(w * 0.75, h * 0.57), Vector2(w, h)]), Color("#4A5157"))
		for i in range(4):
			var x := w * (0.43 + float(i) * 0.15)
			draw_line(Vector2(x, h * 0.77), Vector2(x + w * 0.045, h * 0.77), Color("#F3E7B5"), 3.0)
		draw_rect(Rect2(w * 0.21, h * 0.56, w * 0.16, h * 0.08), Color("#B8A68A"))

	func _draw_drainage(w: float, h: float) -> void:
		draw_rect(Rect2(w * 0.17, h * 0.61, w * 0.66, h * 0.16), Color("#737B7D"))
		draw_rect(Rect2(w * 0.20, h * 0.65, w * 0.60, h * 0.10), Color("#526D79"))
		for i in range(8):
			var x := w * (0.23 + float(i) * 0.075)
			draw_line(Vector2(x, h * 0.64), Vector2(x, h * 0.77), Color("#C8C8BE"), 2.0)
		draw_rect(Rect2(w * 0.11, h * 0.55, w * 0.78, h * 0.035), Color("#BFC3BC"))

	func _draw_housing(w: float, h: float) -> void:
		for i in range(3):
			var x := w * (0.22 + float(i) * 0.20)
			var y := h * (0.36 + float(i % 2) * 0.03)
			draw_rect(Rect2(x, y, w * 0.15, h * 0.35), Color("#D9D1C0"))
			draw_colored_polygon(PackedVector2Array([Vector2(x - 5, y), Vector2(x + w * 0.075, y - h * 0.12), Vector2(x + w * 0.155, y)]), Color("#8A5E4A"))
			for floor in range(2):
				draw_rect(Rect2(x + w * 0.025, y + h * (0.07 + float(floor) * 0.12), w * 0.035, h * 0.07), Color("#557C8C"))
				draw_rect(Rect2(x + w * 0.09, y + h * (0.07 + float(floor) * 0.12), w * 0.035, h * 0.07), Color("#557C8C"))

	func _draw_health(w: float, h: float) -> void:
		_draw_building(w, h)
		draw_rect(Rect2(w * 0.46, h * 0.08, w * 0.08, h * 0.20), Color("#F5F5EE"))
		draw_rect(Rect2(w * 0.485, h * 0.11, w * 0.03, h * 0.14), Color("#D34D4D"))
		draw_rect(Rect2(w * 0.43, h * 0.16, w * 0.14, h * 0.04), Color("#D34D4D"))

	func _draw_market_hall(w: float, h: float) -> void:
		draw_rect(Rect2(w * 0.23, h * 0.38, w * 0.56, h * 0.34), Color("#B8B5A8"))
		draw_colored_polygon(PackedVector2Array([Vector2(w * 0.18, h * 0.39), Vector2(w * 0.50, h * 0.13), Vector2(w * 0.84, h * 0.39)]), Color("#53636D"))
		for i in range(5):
			var x := w * (0.28 + float(i) * 0.105)
			draw_rect(Rect2(x, h * 0.42, w * 0.025, h * 0.30), Color("#68747A"))
		draw_rect(Rect2(w * 0.28, h * 0.54, w * 0.44, h * 0.17), Color("#687C80"))

	func _draw_construction_context(w: float, h: float) -> void:
		# Crane, scaffold and stored materials give each tender a recognizable project-site perspective.
		if market_type != "Voirie" and market_type != "Assainissement":
			var crane_x := w * (0.76 if seed_value % 2 == 0 else 0.18)
			var crane_color := Color("#D99A32")
			draw_rect(Rect2(crane_x, h * 0.16, w * 0.018, h * 0.53), crane_color)
			draw_rect(Rect2(crane_x - w * 0.12, h * 0.16, w * 0.25, h * 0.018), crane_color)
			draw_line(Vector2(crane_x, h * 0.18), Vector2(crane_x - w * 0.09, h * 0.28), crane_color, 2.0)
			draw_line(Vector2(crane_x, h * 0.18), Vector2(crane_x + w * 0.09, h * 0.28), crane_color, 2.0)
			draw_line(Vector2(crane_x + w * 0.10, h * 0.17), Vector2(crane_x + w * 0.10, h * 0.38), Color("#414B52"), 2.0)
			draw_rect(Rect2(crane_x + w * 0.075, h * 0.37, w * 0.05, h * 0.035), Color("#C98B31"))
			# Visible scaffold bays along one facade.
			var scaffold_x := w * 0.25
			for level in range(3):
				var sy := h * (0.29 + float(level) * 0.105)
				draw_line(Vector2(scaffold_x, sy), Vector2(scaffold_x + w * 0.15, sy), Color("#59666B"), 2.0)
				draw_line(Vector2(scaffold_x + w * 0.025, sy), Vector2(scaffold_x + w * 0.025, sy + h * 0.105), Color("#59666B"), 2.0)
				draw_line(Vector2(scaffold_x + w * 0.13, sy), Vector2(scaffold_x + w * 0.13, sy + h * 0.105), Color("#59666B"), 2.0)
		# Material pallets and a small site vehicle.
		draw_rect(Rect2(w * 0.12, h * 0.70, w * 0.12, h * 0.055), Color("#B88B57"))
		for pallet in range(4):
			draw_rect(Rect2(w * (0.13 + float(pallet) * 0.025), h * 0.665, w * 0.022, h * 0.035), Color("#D1B17B"))
		draw_rect(Rect2(w * 0.53, h * 0.69, w * 0.14, h * 0.075), Color("#D7A13A"))
		draw_rect(Rect2(w * 0.56, h * 0.655, w * 0.065, h * 0.045), Color("#8BA7B4"))
		draw_circle(Vector2(w * 0.56, h * 0.77), h * 0.035, Color("#30363B"))
		draw_circle(Vector2(w * 0.64, h * 0.77), h * 0.035, Color("#30363B"))

	func _draw_site_workers(w: float, h: float) -> void:
		# Small high-visibility silhouettes make the illustration read as an active worksite.
		for worker in range(2):
			var px := w * (0.37 + float(worker) * 0.13)
			var py := h * 0.68
			var jacket := Color("#E9A52F") if worker == 0 else Color("#D96D3D")
			draw_circle(Vector2(px, py - h * 0.105), h * 0.022, Color("#B9825B"))
			draw_arc(Vector2(px, py - h * 0.105), h * 0.026, PI, TAU, 16, Color("#F2C34D"), 3.0)
			draw_rect(Rect2(px - w * 0.012, py - h * 0.075, w * 0.024, h * 0.075), jacket)
			draw_line(Vector2(px - w * 0.006, py), Vector2(px - w * 0.012, py + h * 0.045), Color("#30383C"), 2.0)
			draw_line(Vector2(px + w * 0.006, py), Vector2(px + w * 0.014, py + h * 0.045), Color("#30383C"), 2.0)
			draw_line(Vector2(px - w * 0.012, py - h * 0.06), Vector2(px - w * 0.03, py - h * 0.015), jacket, 3.0)
			draw_line(Vector2(px + w * 0.012, py - h * 0.06), Vector2(px + w * 0.03, py - h * 0.02), jacket, 3.0)
		# Excavator silhouette for earthworks and drainage contracts.
		if market_type == "Voirie" or market_type == "Assainissement":
			draw_rect(Rect2(w * 0.70, h * 0.66, w * 0.13, h * 0.075), Color("#D8A02F"))
			draw_rect(Rect2(w * 0.735, h * 0.61, w * 0.055, h * 0.055), Color("#8299A2"))
			draw_circle(Vector2(w * 0.73, h * 0.75), h * 0.035, Color("#30363B"))
			draw_circle(Vector2(w * 0.81, h * 0.75), h * 0.035, Color("#30363B"))
			draw_line(Vector2(w * 0.76, h * 0.62), Vector2(w * 0.84, h * 0.48), Color("#D8A02F"), 5.0)
			draw_line(Vector2(w * 0.84, h * 0.48), Vector2(w * 0.89, h * 0.56), Color("#D8A02F"), 4.0)

	func _draw_office_space(w: float, h: float) -> void:
		# Open-roof architectural preview: rooms, glazing and furniture are visible from above.
		draw_rect(Rect2(Vector2.ZERO, size), Color("#DCE3E1"))
		draw_rect(Rect2(w * 0.06, h * 0.08, w * 0.88, h * 0.82), Color("#B99B79"))
		draw_rect(Rect2(w * 0.09, h * 0.11, w * 0.82, h * 0.76), Color("#E8E4D9"))
		for i in range(5):
			var wx := w * (0.13 + float(i) * 0.15)
			draw_rect(Rect2(wx, h * 0.11, w * 0.105, h * 0.035), Color("#557F91"))
		# Glass partitions frame three visible work areas.
		draw_rect(Rect2(w * 0.36, h * 0.15, w * 0.012, h * 0.60), Color("#668F9C"))
		draw_rect(Rect2(w * 0.64, h * 0.15, w * 0.012, h * 0.60), Color("#668F9C"))
		if market_type in ["Officeroom_admin", "Officeroom_studies", "Officeroom_meeting", "Officeroom_archive", "Officeroom_architects", "Officeroom_technicians", "Officeroom_finance", "Officeroom_purchases"]:
			_draw_dedicated_room(w, h, market_type)
			return
		if market_type == "OfficeRenovation":
			# Chantier d’extension : poteaux, échafaudage, matériaux et silhouettes d’ouvriers.
			for x in [w * 0.40, w * 0.58, w * 0.76]:
				draw_rect(Rect2(x, h * 0.24, w * 0.018, h * 0.48), Color("#A7AAA7"))
				draw_rect(Rect2(x - w * 0.035, h * 0.30, w * 0.10, h * 0.018), Color("#D99A35"))
				draw_rect(Rect2(x - w * 0.035, h * 0.48, w * 0.10, h * 0.018), Color("#D99A35"))
			for i in range(2):
				var px := w * (0.48 + float(i) * 0.20)
				draw_circle(Vector2(px, h * 0.64), h * 0.025, Color("#B9825B"))
				draw_rect(Rect2(px - w * 0.012, h * 0.67, w * 0.024, h * 0.10), Color("#E5A13A"))
			draw_rect(Rect2(w * 0.22, h * 0.76, w * 0.18, h * 0.06), Color("#C8B99B"))
			return
		if seed_value % 4 == 0 or seed_value % 4 == 1:
			# Individual desk and monitor.
			draw_rect(Rect2(w * 0.16, h * 0.30, w * 0.16, h * 0.12), Color("#956A48"))
			draw_rect(Rect2(w * 0.22, h * 0.25, w * 0.055, h * 0.06), Color("#303B44"))
			draw_circle(Vector2(w * 0.24, h * 0.48), h * 0.055, Color("#59656A"))
		elif seed_value % 4 == 2:
			# Reception counter and waiting seats.
			draw_rect(Rect2(w * 0.14, h * 0.30, w * 0.22, h * 0.16), Color("#805B43"))
			for i in range(3):
				draw_circle(Vector2(w * (0.16 + float(i) * 0.09), h * 0.59), h * 0.045, Color("#78847F"))
		else:
			# Meeting table with chairs.
			draw_rect(Rect2(w * 0.70, h * 0.30, w * 0.16, h * 0.28), Color("#A9784F"))
			for i in range(4):
				draw_circle(Vector2(w * (0.68 + float(i % 2) * 0.20), h * (0.34 + float(i / 2) * 0.22)), h * 0.035, Color("#69777A"))
		# Plant and small human silhouettes provide scale.
		draw_circle(Vector2(w * 0.48, h * 0.70), h * 0.055, Color("#5D805F"))
		draw_rect(Rect2(w * 0.465, h * 0.72, w * 0.03, h * 0.09), Color("#9A7552"))
		draw_circle(Vector2(w * 0.54, h * 0.48), h * 0.025, Color("#B77F5C"))
		draw_rect(Rect2(w * 0.525, h * 0.50, w * 0.03, h * 0.09), Color("#D99B3F"))

	func _draw_dedicated_room(w: float, h: float, room_type: String) -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#DCE3E1"))
		draw_rect(Rect2(w * 0.06, h * 0.08, w * 0.88, h * 0.82), Color("#B99B79"))
		draw_rect(Rect2(w * 0.09, h * 0.11, w * 0.82, h * 0.76), Color("#E8E4D9"))
		draw_rect(Rect2(w * 0.09, h * 0.11, w * 0.82, h * 0.035), Color("#557F91"))
		if room_type == "Officeroom_admin" or room_type == "Officeroom_finance" or room_type == "Officeroom_purchases":
			for i in range(3):
				var x := w * (0.18 + float(i) * 0.24)
				draw_rect(Rect2(x, h * 0.30, w * 0.17, h * 0.11), Color("#956A48"))
				draw_rect(Rect2(x + w * 0.055, h * 0.23, w * 0.06, h * 0.06), Color("#303B44"))
				draw_circle(Vector2(x + w * 0.085, h * 0.50), h * 0.05, Color("#59656A"))
		elif room_type == "Officeroom_studies" or room_type == "Officeroom_architects" or room_type == "Officeroom_technicians":
			draw_rect(Rect2(w * 0.16, h * 0.28, w * 0.30, h * 0.15), Color("#956A48"))
			draw_rect(Rect2(w * 0.54, h * 0.28, w * 0.30, h * 0.15), Color("#956A48"))
			for x in [w * 0.23, w * 0.61]:
				draw_rect(Rect2(x, h * 0.21, w * 0.09, h * 0.06), Color("#303B44"))
			draw_rect(Rect2(w * 0.39, h * 0.58, w * 0.22, h * 0.07), Color("#D6D8D4"))
		elif room_type == "Officeroom_meeting":
			draw_rect(Rect2(w * 0.29, h * 0.28, w * 0.42, h * 0.34), Color("#A9784F"))
			for i in range(6):
				var angle := TAU * float(i) / 6.0
				draw_circle(Vector2(w * 0.50 + cos(angle) * w * 0.25, h * 0.45 + sin(angle) * h * 0.27), h * 0.04, Color("#69777A"))
		else:
			for i in range(4):
				draw_rect(Rect2(w * 0.17, h * (0.22 + float(i) * 0.14), w * 0.66, h * 0.08), Color("#6C7780"))
				draw_rect(Rect2(w * 0.19, h * (0.235 + float(i) * 0.14), w * 0.62, h * 0.025), Color("#C5C9C6"))
		draw_circle(Vector2(w * 0.82, h * 0.72), h * 0.055, Color("#5D805F"))

	func _draw_renovation(w: float, h: float) -> void:
		_draw_building(w, h)
		for i in range(3):
			var x := w * (0.30 + float(i) * 0.13)
			draw_rect(Rect2(x, h * 0.12, w * 0.025, h * 0.10), Color("#E5A13A"))
			draw_line(Vector2(x, h * 0.12), Vector2(x + w * 0.10, h * 0.12), Color("#E5A13A"), 3.0)


const BG := Color("#171A20")
const PANEL := Color("#222832")
const ACCENT := Color("#F2A900")
const TEXT_MAIN := Color("#F4F6F8")
const TEXT_MUTED := Color("#AAB3BE")
const SAVE_PATH := "user://batir_empire_save.cfg"

var simulation_clock_labels: Array[Label] = []
var simulation_pause_buttons: Array[Button] = []
var simulation_speed_buttons: Array[Button] = []
var simulation_camera_buttons: Array[Button] = []

var game_mode := "career"
var player_name := ""
var player_appearance := 0
var tutorial_guide_gender := "woman"
var tutorial_step := 0
var tutorial_active := true
var specialty := "Génie civil"
var company_name := ""
var starting_cash := 2500000
class OfficeFloorPlan extends Control:
	signal room_selected(room_id: String)
	var rooms: Dictionary = {}
	var selected_id := "room_architects"

	func _cell_data() -> Array:
		return [
			{"id":"room_architects","name":"ÉTUDES & INGÉNIERIE","x":0,"y":0,"color":Color("#64869A")},
			{"id":"room_technicians","name":"TECHNICIENS","x":1,"y":0,"color":Color("#648B79")},
			{"id":"room_admin","name":"ADMINISTRATION","x":0,"y":1,"color":Color("#9A815E")},
			{"id":"room_finance","name":"COMPTABILITÉ","x":1,"y":1,"color":Color("#8B759B")},
			{"id":"room_purchases","name":"ACHATS","x":0,"y":2,"color":Color("#A77D55")},
			{"id":"room_meeting","name":"RÉUNION","x":1,"y":2,"color":Color("#718A9A")}
		]

	func _room_rect(cell: Dictionary) -> Rect2:
		var margin := 12.0
		var gap := 8.0
		var header_h := 42.0
		var cell_w := (size.x - margin * 2.0 - gap) / 2.0
		var cell_h := (size.y - margin * 2.0 - header_h - gap * 3.0) / 3.0
		return Rect2(margin + float(cell["x"]) * (cell_w + gap), margin + header_h + gap + float(cell["y"]) * (cell_h + gap), cell_w, cell_h)

	func _draw() -> void:
		var margin := 12.0
		var header_h := 42.0
		draw_rect(Rect2(Vector2.ZERO, size), Color("#202A32"), true)
		draw_rect(Rect2(Vector2(margin, margin), Vector2(size.x - margin * 2.0, size.y - margin * 2.0)), Color("#303C44"), true)
		var core_rect := Rect2(margin + 4.0, margin + 4.0, size.x - margin * 2.0 - 8.0, header_h - 4.0)
		draw_rect(core_rect, Color("#46545E"), true)
		draw_rect(core_rect, Color("#87939B"), false, 2.0)
		draw_string(get_theme_default_font(), core_rect.position + Vector2(10, 16), "ACCUEIL • DIRECTION", HORIZONTAL_ALIGNMENT_LEFT, core_rect.size.x * 0.48, 12, Color("#FFFFFF"))
		draw_string(get_theme_default_font(), core_rect.position + Vector2(10, 32), "POSTES COMMUNS • CIRCULATION", HORIZONTAL_ALIGNMENT_LEFT, core_rect.size.x - 16, 10, Color("#D5DEE3"))
		for cell in _cell_data():
			var rect := _room_rect(cell)
			var installed := int(rooms.get(str(cell["id"]), 0)) > 0
			var selected := selected_id == str(cell["id"])
			var tint: Color = cell["color"] if installed else Color("#58616A")
			draw_rect(rect, tint.darkened(0.24) if installed else tint.darkened(0.35), true)
			draw_rect(rect, Color("#F2A900") if selected else (tint if installed else Color("#77818A")), 3.0 if selected else 2.0, false)
			var font := get_theme_default_font()
			draw_string(font, rect.position + Vector2(10, 23), str(cell["name"]), HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 16, 13, Color("#FFFFFF"))
			var status := "AMÉNAGÉ" if installed else "À AMÉNAGER"
			draw_string(font, rect.position + Vector2(10, rect.size.y - 10), status, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 16, 11, Color("#AEE0C1") if installed else Color("#D5D9DC"))
			draw_rect(Rect2(rect.position + Vector2(0, 0), Vector2(4, rect.size.y)), Color("#F2A900") if selected else (tint if installed else Color("#77818A")), true)
			var room_id := str(cell["id"])
			var capacity_label := "8 PLACES" if room_id == "room_meeting" else str(int(rooms.get("occupied_" + room_id, 0))) + "/3 POSTES"
			draw_string(font, rect.position + Vector2(rect.size.x - 92, rect.size.y - 10), capacity_label, HORIZONTAL_ALIGNMENT_RIGHT, 84, 10, Color("#D5DEE3"))

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			for cell in _cell_data():
				if _room_rect(cell).has_point(event.position):
					selected_id = str(cell["id"])
					queue_redraw()
					room_selected.emit(selected_id)
					accept_event()
					return

var cash_balance := 2500000
var projects: Array = []
var inventory: Dictionary = {}
var inventory_value: Dictionary = {}
var purchase_ledger: Array = []
var loan_amount := 0
var debt := 0
var loan_repaid := 0
var loan_repayment_ledger: Array = []
var hired_candidates: Array[String] = []
var office_property := ""
var office_expansion_level := 0
var office_expansion_under_construction := false
var office_expansion_days_remaining := 0
const OFFICE_EXPANSION_DURATION_DAYS := 21
var office_equipment: Dictionary = {}
var selected_office_room := "room_architects"
var ceo_monthly_salary := 200000
var bank_interest_rate := 0.02
var bank_loan_ledger: Array = []
var last_payroll_day := 1
var last_interest_day := 1
var salary_arrears := 0
var tender_history: Array = []
var market_opportunities: Array = []
var market_refresh_day := 0
var reputation := 50
var game_day := 1
var current_site_node: Node3D
var current_site_project_index := -1
var current_city_node: Node3D
var active_camera_world: Node3D
var selected_tender: Dictionary = {}
var bid_discount_select: OptionButton
var bid_preview_label: Label
var tender_dossier_checks: Array[CheckBox] = []
var narrative_stage := 0
var career_path := ""
var narrative_flags: Dictionary = {}
var choice_history: Array = []
var last_choice_summary := ""
var deferred_events: Array = []
var active_story_event: Dictionary = {}
var relationships: Dictionary = {"mentor": 0, "colleague": 0, "client": 0, "partner": 0, "family": 0}
var relationship_notes: Dictionary = {}
var city_social_contacts: Array[String] = []
var personal_assets: Array = []
var personal_asset_ledger: Array = []
var personal_cash_balance := 0
var personal_inventory: Dictionary = {"provisions": 0}
var personal_distribution_total := 0
var narrative_effects: Dictionary = {"cash": 0, "reputation": 0, "experience": 0, "network": 0, "stress": 0}

const BID_FACTORS := [0.85, 0.9, 0.95, 1.0, 1.05]
const COST_SPLITS := [
	{"name": "Matériaux", "share": 0.45},
	{"name": "Main-d’œuvre", "share": 0.30},
	{"name": "Matériel et engins", "share": 0.15},
	{"name": "Transport et logistique", "share": 0.10}
]
const MATERIALS := [
	{"id": "cement", "name": "Ciment", "unit": "sac", "price": 5500, "supplier": "Kandora Matériaux"},
	{"id": "sand", "name": "Sable", "unit": "m³", "price": 12000, "supplier": "Carrières Nombasa"},
	{"id": "gravel", "name": "Gravier", "unit": "m³", "price": 18000, "supplier": "Carrières Nombasa"},
	{"id": "steel", "name": "Acier", "unit": "kg", "price": 950, "supplier": "Kandora Matériaux"},
	{"id": "electrical", "name": "Kit électrique", "unit": "lot", "price": 85000, "supplier": "ÉlecPro Kandora"},
	{"id": "paint", "name": "Peinture", "unit": "seau", "price": 22000, "supplier": "Finitions & Co"},
	{"id": "tiles", "name": "Carrelage", "unit": "carton", "price": 14500, "supplier": "Finitions & Co"}
]
const PROJECT_PHASES := [
	{"name": "Installation et terrassements", "cost_rate": 0.12, "materials": {"cement": 5, "sand": 8, "gravel": 6}},
	{"name": "Gros œuvre et structure", "cost_rate": 0.16, "materials": {"cement": 35, "sand": 12, "gravel": 10, "steel": 450}},
	{"name": "Second œuvre et réseaux", "cost_rate": 0.14, "materials": {"cement": 12, "sand": 4, "electrical": 2}},
	{"name": "Finitions et réception", "cost_rate": 0.12, "materials": {"paint": 18, "tiles": 35, "cement": 8}}
]
const TENDERS := [
	{"id": "school_renovation", "title": "Rénovation d'un groupe scolaire", "client": "Ministère de l'Éducation de Kandora", "budget": 18000000, "duration": "4 mois", "scope": "Réfection des salles de classe, sanitaires et peinture générale.", "requirements": "Conducteur de travaux ou chef d'équipe recommandé."},
	{"id": "urban_road", "title": "Aménagement d'une voie urbaine", "client": "Mairie de Nombasa", "budget": 42000000, "duration": "7 mois", "scope": "Terrassements, assainissement et chaussée.", "requirements": "Compétences en travaux publics et suivi de chantier."},
	{"id": "health_center", "title": "Construction d'un centre de santé", "client": "Agence publique de santé", "budget": 65000000, "duration": "10 mois", "scope": "Gros œuvre, second œuvre et aménagements extérieurs.", "requirements": "Équipe pluridisciplinaire et capacité de suivi technique."}
]

const CANDIDATE_TEMPLATES := [
	{
		"id": "koffi", "name": "Yao Koffi", "role": "Conducteur de travaux",
		"skill": "Planification de chantier • 4 ans d’expérience", "salary": 280000,
		"email": "yao.koffi@candidats.kandora", "phone": "+225 07 00 14 28 36",
		"location": "Kandora • Centre-ville", "birth": "12 mars 1995", "availability": "Disponible sous 2 semaines",
		"profile": "Conducteur de travaux orienté terrain, habitué à organiser les équipes, suivre l’avancement et coordonner les intervenants dans le respect des délais et des règles de sécurité.",
		"education": ["2016 – 2018 | BTS Bâtiment • Institut technique de Kandora", "2015 – 2016 | Baccalauréat série C • Lycée moderne de Nombasa"],
		"experience": ["2022 – 2026 | Conducteur de travaux adjoint • BatiPlus Construction | Suivi quotidien de chantiers, planning d’exécution, coordination de 12 ouvriers et contrôle des approvisionnements.", "2020 – 2022 | Assistant conducteur de travaux • Entreprise SOTRAB | Attachements, comptes rendus de chantier et contrôle de conformité."],
		"skills": ["Planification et suivi de chantier", "Lecture de plans d’exécution", "Métrés et attachements", "Coordination des équipes", "Hygiène, sécurité et qualité"],
		"software": ["AutoCAD (lecture)", "Excel", "MS Project (notions)"],
		"languages": ["Français : courant", "Anglais : intermédiaire"],
		"reference": "M. Kouamé • Directeur technique (référence disponible sur demande)"
	},
	{
		"id": "aicha", "name": "Aïcha Traoré", "role": "Ingénieure études de prix",
		"skill": "Métrés et analyse des coûts • 3 ans", "salary": 240000,
		"email": "aicha.traore@candidats.kandora", "phone": "+225 05 00 32 41 57",
		"location": "Kandora • Quartier administratif", "birth": "7 juillet 1997", "availability": "Disponible immédiatement",
		"profile": "Ingénieure en génie civil spécialisée dans les études de prix. Rigoureuse dans l’analyse des dossiers d’appel d’offres, le quantitatif, le chiffrage et la consultation des fournisseurs.",
		"education": ["2018 – 2020 | Diplôme d’ingénieur Génie civil • École supérieure des travaux de Kandora", "2015 – 2018 | Licence Sciences et techniques • Université de Nombasa"],
		"experience": ["2023 – 2026 | Ingénieure études de prix • BTP Conseil | Analyse de DQE, établissement de sous-détails de prix et préparation des offres techniques et financières.", "2022 – 2023 | Assistante métreuse • Cabinet Axes & Bâtiments | Métrés sur plans, quantitatifs et demandes de cotations."],
		"skills": ["Métrés bâtiment et travaux publics", "DQE, BPU et sous-détails de prix", "Analyse des coûts", "Consultation fournisseurs", "Montage de dossiers d’offres"],
		"software": ["AutoCAD", "Excel avancé", "Revit (notions)"],
		"languages": ["Français : courant", "Anglais : professionnel"],
		"reference": "Mme N’Dri • Responsable études • Coordonnées sur demande"
	},
	{
		"id": "marc", "name": "Marc N’Guessan", "role": "Chef d’équipe maçonnerie",
		"skill": "Gros œuvre et encadrement • 6 ans", "salary": 190000,
		"email": "marc.nguessan@candidats.kandora", "phone": "+225 01 00 56 19 42",
		"location": "Kandora • Zone artisanale", "birth": "21 novembre 1991", "availability": "Disponible sous 1 mois",
		"profile": "Chef d’équipe maçon expérimenté, spécialisé dans le gros œuvre. Reconnu pour l’organisation du travail, la transmission des consignes et le contrôle de la qualité d’exécution.",
		"education": ["2017 | Certificat de qualification professionnelle Maçonnerie • Centre de formation de Kandora", "2012 | CAP Maçonnerie • Centre des métiers du bâtiment"],
		"experience": ["2020 – 2026 | Chef d’équipe maçonnerie • Génie Bâtir | Encadrement de 8 à 10 ouvriers, implantation, élévation, coffrage et suivi des rendements.", "2018 – 2020 | Maçon qualifié • Construction Ivoire | Travaux de fondations, dallages, élévation et finitions."],
		"skills": ["Implantation et niveaux", "Fondations et maçonnerie", "Coffrage et ferraillage", "Lecture de plans", "Encadrement et sécurité"],
		"software": ["Lecture de plans papier", "Niveau laser", "Outils de mesure"],
		"languages": ["Français : courant", "Dioula : courant"],
		"reference": "M. Yapi • Chef de chantier • Référence disponible sur demande"
	},
	{
		"id": "fatou", "name": "Fatou Diallo", "role": "Assistante administrative",
		"skill": "Dossiers d’appels d’offres • 2 ans", "salary": 160000,
		"email": "fatou.diallo@candidats.kandora", "phone": "+225 07 00 83 25 11",
		"location": "Kandora • Résidentiel Nord", "birth": "4 février 1999", "availability": "Disponible immédiatement",
		"profile": "Assistante administrative organisée, avec une première expérience dans le suivi documentaire d’entreprises du BTP, la préparation de dossiers et la relation avec les fournisseurs.",
		"education": ["2019 – 2021 | BTS Secrétariat de direction • Institut professionnel de Kandora", "2018 – 2019 | Baccalauréat série A2 • Lycée de Kandora"],
		"experience": ["2024 – 2026 | Assistante administrative • Bâtir Services | Classement des marchés, suivi des courriers, préparation des pièces administratives et accueil.", "2023 – 2024 | Secrétaire stagiaire • Cabinet ProGestion | Saisie, archivage, réception et gestion des agendas."],
		"skills": ["Gestion administrative", "Préparation de dossiers d’appels d’offres", "Classement et archivage", "Suivi des courriers", "Accueil et communication"],
		"software": ["Word", "Excel", "PDF et outils bureautiques"],
		"languages": ["Français : courant", "Anglais : notions"],
		"reference": "Mme Koné • Responsable administrative • Référence sur demande"
	}
]

var CANDIDATES: Array = []
var recruitment_candidate_ids: Array[String] = []
var open_positions: Array = []
var incoming_cases: Array = []
var next_case_number := 1
var position_role_select: OptionButton

const EQUIPMENT := [
	{"id": "excavator", "name": "Pelle hydraulique", "weekly_cost": 180000, "fuel_weekly": 85000, "productivity": 3},
	{"id": "truck", "name": "Camion benne", "weekly_cost": 95000, "fuel_weekly": 60000, "productivity": 2},
	{"id": "mixer", "name": "Bétonnière", "weekly_cost": 45000, "fuel_weekly": 12000, "productivity": 1},
	{"id": "generator", "name": "Groupe électrogène", "weekly_cost": 35000, "fuel_weekly": 30000, "productivity": 1}
]

var name_input: LineEdit
var appearance_select: OptionButton
var company_input: LineEdit
var specialty_select: OptionButton
var loan_select: OptionButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	randomize()
	GameSimulation.day_advanced.connect(_on_simulation_day_advanced)
	GameSimulation.clock_changed.connect(_on_simulation_clock_changed)
	GameSimulation.pause_changed.connect(_on_simulation_pause_changed)
	GameSimulation.speed_changed.connect(_on_simulation_speed_changed)
	_show_main_menu()

func _clear_screen() -> void:
	simulation_clock_labels.clear()
	simulation_pause_buttons.clear()
	simulation_speed_buttons.clear()
	simulation_camera_buttons.clear()
	active_camera_world = null
	for child in get_children():
		child.queue_free()

func _make_layout() -> VBoxContainer:
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(scroll)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 24)
	scroll.add_child(margin)

	# Le contenu reste centré et lisible au lieu de s'étirer sur toute la largeur.
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	margin.add_child(center)

	var layout := VBoxContainer.new()
	layout.custom_minimum_size.x = 900
	layout.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	layout.add_theme_constant_override("separation", 12)
	center.add_child(layout)
	return layout

func _add_label(parent: VBoxContainer, value: String, size: int = 18, color: Color = TEXT_MAIN) -> Label:
	var label := Label.new()
	label.text = value
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", clampi(size, 12, 24))
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func _add_document_card(parent: VBoxContainer, heading: String, body: String, signature_label: String = "") -> void:
	# Feuille A4 simulée : fond papier blanc, encre noire, marges, en-tête et pied de page.
	var paper := PanelContainer.new()
	paper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paper.custom_minimum_size = Vector2(0, 210)
	var paper_style := StyleBoxFlat.new()
	paper_style.bg_color = Color("#FFFEFA")
	paper_style.border_color = Color("#D8D5CD")
	paper_style.set_border_width_all(1)
	paper_style.set_corner_radius_all(2)
	paper_style.shadow_color = Color(0, 0, 0, 0.22)
	paper_style.shadow_size = 7
	paper_style.shadow_offset = Vector2(0, 3)
	paper_style.content_margin_left = 30
	paper_style.content_margin_right = 30
	paper_style.content_margin_top = 22
	paper_style.content_margin_bottom = 20
	paper.add_theme_stylebox_override("panel", paper_style)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 9)
	paper.add_child(content)

	var masthead := HBoxContainer.new()
	var brand := Label.new()
	brand.text = company_name.to_upper()
	brand.add_theme_font_size_override("font_size", 13)
	brand.add_theme_color_override("font_color", Color("#20252A"))
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	masthead.add_child(brand)
	var doc_type := Label.new()
	doc_type.text = "DOCUMENT OFFICIEL"
	doc_type.add_theme_font_size_override("font_size", 10)
	doc_type.add_theme_color_override("font_color", Color("#626A70"))
	masthead.add_child(doc_type)
	content.add_child(masthead)

	var top_rule := ColorRect.new()
	top_rule.color = Color("#B58A4A")
	top_rule.custom_minimum_size.y = 2
	content.add_child(top_rule)

	var title_label := Label.new()
	title_label.text = heading.to_upper()
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_font_size_override("font_size", 16)
	title_label.add_theme_color_override("font_color", Color("#171B1F"))
	content.add_child(title_label)

	var body_label := Label.new()
	body_label.text = body
	body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.add_theme_font_size_override("font_size", 14)
	body_label.add_theme_color_override("font_color", Color("#25292D"))
	body_label.add_theme_constant_override("line_spacing", 4)
	content.add_child(body_label)

	if not signature_label.is_empty():
		var spacer := Control.new()
		spacer.custom_minimum_size.y = 12
		content.add_child(spacer)
		var signature_row := HBoxContainer.new()
		signature_row.add_theme_constant_override("separation", 24)
		var company_sign := VBoxContainer.new()
		company_sign.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var company_caption := Label.new()
		company_caption.text = "POUR " + company_name.to_upper()
		company_caption.add_theme_font_size_override("font_size", 10)
		company_caption.add_theme_color_override("font_color", Color("#555D63"))
		company_sign.add_child(company_caption)
		var company_ink := Label.new()
		company_ink.text = "✍ " + player_name
		company_ink.add_theme_font_size_override("font_size", 17)
		company_ink.add_theme_color_override("font_color", Color("#244D83"))
		company_sign.add_child(company_ink)
		var client_sign := VBoxContainer.new()
		client_sign.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var client_caption := Label.new()
		client_caption.text = signature_label.to_upper()
		client_caption.add_theme_font_size_override("font_size", 10)
		client_caption.add_theme_color_override("font_color", Color("#555D63"))
		client_sign.add_child(client_caption)
		var client_line := Label.new()
		client_line.text = "________________________"
		client_line.add_theme_font_size_override("font_size", 14)
		client_line.add_theme_color_override("font_color", Color("#343A40"))
		client_sign.add_child(client_line)
		signature_row.add_child(company_sign)
		signature_row.add_child(client_sign)
		content.add_child(signature_row)

	var footer_rule := ColorRect.new()
	footer_rule.color = Color("#D8D5CD")
	footer_rule.custom_minimum_size.y = 1
	content.add_child(footer_rule)
	var footer := Label.new()
	footer.text = "BÂTIR EMPIRE  •  EXEMPLAIRE DE SIMULATION  •  À CONSERVER AU DOSSIER"
	footer.add_theme_font_size_override("font_size", 9)
	footer.add_theme_color_override("font_color", Color("#777D82"))
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(footer)
	parent.add_child(paper)


func _add_document_table(parent: VBoxContainer, heading: String, headers: Array, rows: Array) -> void:
	var paper := PanelContainer.new()
	paper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#FFFEFA")
	style.border_color = Color("#D8D5CD")
	style.set_border_width_all(1)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	paper.add_theme_stylebox_override("panel", style)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	paper.add_child(content)
	var title := Label.new()
	title.text = heading.to_upper()
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", Color("#171B1F"))
	content.add_child(title)
	var grid := GridContainer.new()
	grid.columns = headers.size()
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 7)
	content.add_child(grid)
	for header in headers:
		var header_panel := PanelContainer.new()
		var header_bg := StyleBoxFlat.new()
		header_bg.bg_color = Color("#343A40")
		header_bg.content_margin_left = 5
		header_bg.content_margin_right = 5
		header_bg.content_margin_top = 5
		header_bg.content_margin_bottom = 5
		header_panel.add_theme_stylebox_override("panel", header_bg)
		var cell := Label.new()
		cell.text = str(header)
		cell.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cell.add_theme_font_size_override("font_size", 11)
		cell.add_theme_color_override("font_color", Color("#FFFFFF"))
		header_panel.add_child(cell)
		grid.add_child(header_panel)
	for row in rows:
		for value in row:
			var cell := Label.new()
			cell.text = str(value)
			cell.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			cell.add_theme_font_size_override("font_size", 11)
			cell.add_theme_color_override("font_color", Color("#25292D"))
			grid.add_child(cell)
	parent.add_child(paper)


func _add_project_dqe_bpu(parent: VBoxContainer, project: Dictionary) -> void:
	var contract_amount := int(project.get("contract_amount", 0))
	var dqe_rows: Array = []
	var bpu_rows: Array = []
	var total_rate := 0.0
	for phase in PROJECT_PHASES:
		total_rate += float(phase.get("cost_rate", 0.0))
	var allocated := 0
	for phase_index in range(PROJECT_PHASES.size()):
		var phase: Dictionary = PROJECT_PHASES[phase_index]
		var phase_name := str(phase.get("name", "Prestation"))
		var phase_amount := contract_amount - allocated if phase_index == PROJECT_PHASES.size() - 1 else int(round(float(contract_amount) * float(phase.get("cost_rate", 0.0)) / maxf(total_rate, 0.001)))
		allocated += phase_amount
		dqe_rows.append([phase_name, "Forfait", "1", _format_money(phase_amount)])
		bpu_rows.append([phase_name, "Forfait", _format_money(phase_amount)])
	_add_document_table(parent, "DQE • Détail quantitatif et estimatif", ["Désignation des travaux", "Unité", "Qté", "Montant"], dqe_rows)
	_add_document_table(parent, "BPU • Bordereau des prix unitaires", ["Désignation", "Unité", "Prix forfaitaire"], bpu_rows)


func _add_reception_minutes(parent: VBoxContainer, project: Dictionary) -> void:
	var nl := char(10)
	var total := int(project.get("contract_amount", 0))
	var received := int(project.get("revenue_received", 0))
	var body := "MAÎTRE D’OUVRAGE : " + str(project.get("client", "Client")) + nl
	body += "ENTREPRISE : " + company_name + nl
	body += "OPÉRATION : " + str(project.get("title", "Travaux")) + nl
	body += "DATE DE RÉCEPTION : Jour " + str(game_day) + nl + nl
	body += "CONSTAT : Les phases de travaux enregistrées dans le suivi du chantier sont achevées. Les parties procèdent à la réception dans le cadre de cette simulation." + nl + nl
	body += "MONTANT DU MARCHÉ : " + _format_money(total) + nl
	body += "ENCAISSEMENTS ENREGISTRÉS : " + _format_money(received) + nl
	body += "RÉSERVES : Aucune réserve n’est enregistrée dans le présent procès-verbal simulé." + nl + nl
	body += "La levée de réserves, le décompte général définitif et les garanties éventuelles restent des étapes distinctes lorsqu’elles sont prévues au marché."
	_add_document_card(parent, "PROCÈS-VERBAL DE RÉCEPTION • " + str(project.get("id", "")).to_upper(), body, "MAÎTRE D’OUVRAGE • ENTREPRISE • MAÎTRE D’ŒUVRE • DATES ET SIGNATURES")


func _add_signed_contract_sheet(parent: VBoxContainer, case_item: Dictionary) -> void:
	var nl := char(10)
	var contract_body := "ENTRE LES SOUSSIGNÉS :" + nl
	contract_body += "Le maître d’ouvrage : " + str(case_item.get("contact", "Client")) + nl
	contract_body += "Et l’entreprise : " + company_name + ", représentée par " + player_name + "." + nl + nl
	contract_body += "OBJET DU CONTRAT" + nl + str(case_item.get("subject", "Travaux")) + nl + nl
	contract_body += "MONTANT CONVENU : " + _format_money(int(case_item.get("quote_amount", case_item.get("budget", 0)))) + nl
	contract_body += "Les parties conviennent de faire exécuter les prestations décrites au dossier, conformément aux pièces techniques, au prix et aux délais validés. Toute modification fera l’objet d’un écrit accepté par les deux parties." + nl + nl
	contract_body += "Le présent contrat prend effet après accord des deux parties."
	_add_document_card(parent, "CONTRAT DE TRAVAUX • " + str(case_item.get("id", "")).to_upper(), contract_body, "BON POUR ACCORD DU CLIENT • DATE ET SIGNATURE")

func _add_button(parent: Container, value: String, callback: Callable, secondary: bool = false) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(0, 56)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_constant_override("h_separation", 10)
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
	_add_label(parent, value, 15, TEXT_MUTED)

func _show_main_menu() -> void:
	GameSimulation.set_paused(true)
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
	GameSimulation.start_new_game(1)
	GameSimulation.set_paused(true)
	game_mode = "career"
	starting_cash = 2500000
	_reset_new_game()
	loan_amount = 0
	_show_guide_selection()

func _start_free() -> void:
	GameSimulation.start_new_game(1)
	GameSimulation.set_paused(true)
	game_mode = "free"
	starting_cash = 25000000
	_reset_new_game()
	loan_amount = 0
	_show_guide_selection()

func _show_guide_selection() -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "TON ACCOMPAGNATEUR PERSONNEL", 13, ACCENT)
	_add_label(layout, "Choisis ton guide", 34)
	_add_label(layout, "Il t'accueillera au siège, te montrera les espaces importants et t'accompagnera dans tes premières décisions. Tu gardes toujours le contrôle de ton entreprise.", 16, TEXT_MUTED)
	_add_button(layout, "CONSEILLÈRE • FEMME", _choose_woman_guide, true)
	_add_button(layout, "CONSEILLER • HOMME", _choose_man_guide)

func _choose_woman_guide() -> void:
	tutorial_guide_gender = "woman"
	_continue_after_guide_selection()

func _choose_man_guide() -> void:
	tutorial_guide_gender = "man"
	_continue_after_guide_selection()

func _continue_after_guide_selection() -> void:
	if game_mode == "career":
		_show_narrative_scene()
	else:
		_show_creation_form()

func _reset_new_game() -> void:
	player_name = ""
	player_appearance = 0
	tutorial_step = 0
	tutorial_active = true
	company_name = ""
	narrative_stage = 0
	career_path = ""
	narrative_flags.clear()
	choice_history.clear()
	deferred_events.clear()
	active_story_event.clear()
	relationships = {"mentor": 0, "colleague": 0, "client": 0, "partner": 0, "family": 0}
	relationship_notes.clear()
	last_choice_summary = ""
	narrative_effects = {"cash": 0, "reputation": 0, "experience": 0, "network": 0, "stress": 0}
	specialty = "Génie civil"
	debt = 0
	loan_repaid = 0
	loan_repayment_ledger.clear()
	last_payroll_day = 1
	last_interest_day = 1
	salary_arrears = 0
	bank_loan_ledger.clear()
	cash_balance = starting_cash
	hired_candidates.clear()
	office_property = ""
	office_expansion_level = 0
	office_expansion_under_construction = false
	office_expansion_days_remaining = 0
	office_equipment.clear()
	CANDIDATES.clear()
	recruitment_candidate_ids.clear()
	_generate_recruitment_batch()
	_initialize_open_positions()
	tender_history.clear()
	projects.clear()
	inventory.clear()
	inventory_value.clear()
	purchase_ledger.clear()
	game_day = 1
	_seed_initial_correspondence()
	reputation = 50


func _show_narrative_scene() -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "BÂTIR EMPIRE • MODE CARRIÈRE", 13, ACCENT)
	var titles := ["LE DERNIER JOUR", "LA PREMIÈRE PORTE", "UNE DÉCISION QUI ENGAGE"]
	var subtitles := [
		"Institut supérieur de Kandora — 17 h 40. La cérémonie vient de se terminer. Ton diplôme est dans ta main. Ton avenir, lui, reste à écrire.",
		"Quelques jours ont passé. Les premières propositions arrivent, mais chacune t'entraîne vers une vie différente.",
		"Tu as appris une première leçon : les occasions n'attendent pas toujours. Il est temps de décider comment tu veux avancer."
	]
	_add_label(layout, titles[mini(narrative_stage, 2)], 30)
	_add_label(layout, subtitles[mini(narrative_stage, 2)], 17, TEXT_MUTED)
	var scene_text := ""
	if narrative_stage == 0:
		scene_text = "Ton professeur, M. N'Dri, te rejoint près de la sortie. « Le diplôme ouvre une porte. Mais c'est ta manière de choisir qui construira la suite. Tu n'es pas obligé de tout décider aujourd'hui. »"
	elif narrative_stage == 1:
		match career_path:
			"emploi":
				scene_text = "Une entreprise de travaux publics te propose un poste junior. Le salaire est modeste, mais tu pourrais apprendre sur de vrais chantiers. Un ancien camarade te propose aussi de travailler avec lui sur de petites études."
			"stage":
				scene_text = "Ton maître de stage te propose de prolonger l'expérience sur un projet exigeant. La rémunération est faible, mais il est prêt à te confier progressivement des responsabilités."
			"independant":
				scene_text = "Un propriétaire veut te confier une petite mission d'étude. Le budget est limité et ton expérience reste courte. Un professionnel expérimenté accepte de relire ton travail si tu prends le temps de le consulter."
			_:
				scene_text = "Une école spécialisée t'informe qu'une formation complémentaire est possible. Dans le même temps, une petite entreprise cherche un assistant technique à temps partiel."
	else:
		scene_text = "Un premier contact professionnel te rappelle. « Tu as du potentiel, mais il faut choisir ce que tu veux construire en premier : ta sécurité, ton expérience ou ton indépendance. » Ton parcours restera ouvert, mais tes priorités auront des conséquences."
	_add_label(layout, scene_text, 16)
	if not last_choice_summary.is_empty():
		_add_label(layout, last_choice_summary, 14, ACCENT)
	var options: Array = []
	if narrative_stage == 0:
		options = [
			{"id":"emploi","label":"Accepter un premier emploi salarié","benefit":"Revenu régulier et apprentissage encadré","cost":"Moins de liberté et progression dépendante de l'entreprise","effects":{"cash":180000,"experience":2,"stress":1},"flag":"first_job"},
			{"id":"stage","label":"Privilégier un stage spécialisé","benefit":"Mentorat et compétences techniques","cost":"Revenus faibles et entrée plus lente dans le marché","effects":{"experience":3,"network":1,"stress":1},"flag":"specialized_internship"},
			{"id":"independant","label":"Tenter une première mission indépendante","benefit":"Autonomie et premiers contacts clients","cost":"Revenus incertains et responsabilité directe","effects":{"cash":70000,"experience":1,"network":2,"stress":2},"flag":"first_independent_mission"},
			{"id":"etudes","label":"Poursuivre une spécialisation","benefit":"Expertise future et crédibilité technique","cost":"Coût d'opportunité et revenus retardés","effects":{"experience":3,"cash":-50000,"stress":1},"flag":"further_study"}
		]
	elif narrative_stage == 1:
		match career_path:
			"emploi":
				options = [
					{"id":"poste","label":"Signer le contrat et apprendre sur le terrain","benefit":"Stabilité et expérience de chantier","cost":"Temps limité pour tes propres projets","effects":{"cash":150000,"experience":2},"flag":"signed_junior_job"},
					{"id":"etudes_soir","label":"Négocier un temps partiel pour te former","benefit":"Tu conserves un revenu tout en développant tes compétences","cost":"Fatigue et progression plus lente","effects":{"cash":70000,"experience":2,"stress":2},"flag":"part_time_study"},
					{"id":"refus_emploi","label":"Refuser pour chercher une meilleure spécialité","benefit":"Tu gardes la liberté de viser un poste plus adapté","cost":"Tu renonces à un revenu immédiat","effects":{"experience":1,"network":1,"stress":1},"flag":"declined_first_job"}
				]
			"stage":
				options = [
					{"id":"stage_long","label":"Accepter le stage et demander un suivi de mentor","benefit":"Apprentissage approfondi et recommandation possible","cost":"Faible rémunération à court terme","effects":{"experience":3,"network":2,"cash":30000},"flag":"mentor_path"},
					{"id":"stage_paye","label":"Choisir une mission rémunérée plus courte","benefit":"Meilleure trésorerie immédiate","cost":"Moins de temps consacré à l'apprentissage","effects":{"cash":120000,"experience":1,"network":1},"flag":"paid_short_mission"},
					{"id":"stage_refus","label":"Chercher une expérience dans une autre spécialité","benefit":"Tu évites de te spécialiser trop tôt","cost":"Tu repars avec moins de certitudes","effects":{"experience":2,"stress":1},"flag":"changed_specialty"}
				]
			"independant":
				options = [
					{"id":"mission_seule","label":"Réaliser la mission seul avec méthode","benefit":"Tu gardes le revenu et le contrôle du travail","cost":"Responsabilité et charge de travail élevées","effects":{"cash":100000,"experience":2,"stress":2},"flag":"solo_delivery"},
					{"id":"mission_mentor","label":"Partager la mission avec le professionnel expérimenté","benefit":"Contrôle qualité et apprentissage accéléré","cost":"Honoraires partagés et autonomie réduite","effects":{"cash":50000,"experience":3,"network":2},"flag":"guided_delivery"},
					{"id":"mission_refus","label":"Refuser cette mission et chercher un contrat mieux adapté","benefit":"Tu protèges ta réputation naissante","cost":"Aucun revenu sur cette occasion","effects":{"experience":1,"network":1},"flag":"declined_risky_mission"}
				]
			_:
				options = [
					{"id":"formation","label":"Suivre la spécialisation à temps plein","benefit":"Compétences avancées et réseau académique","cost":"Dépenses et revenus limités","effects":{"cash":-80000,"experience":4,"network":1},"flag":"full_specialization"},
					{"id":"assistant","label":"Accepter le poste d'assistant à temps partiel","benefit":"Revenu et expérience professionnelle","cost":"Moins de temps pour les études","effects":{"cash":90000,"experience":2,"network":1,"stress":1},"flag":"part_time_assistant"},
					{"id":"mixte","label":"Combiner formation et missions ponctuelles","benefit":"Tu diversifies tes acquis et tes contacts","cost":"Organisation difficile et fatigue","effects":{"cash":30000,"experience":3,"network":2,"stress":2},"flag":"mixed_learning"}
				]
	else:
		options = [
			{"id":"creer_maintenant","label":"Préparer dès maintenant ta propre entreprise","benefit":"Tu construis ton indépendance et ton identité professionnelle","cost":"Tu assumes plus tôt les risques financiers et commerciaux","effects":{"experience":1,"network":1,"stress":2},"flag":"early_entrepreneur"},
			{"id":"consolider","label":"Consolider ton expérience avant de te lancer","benefit":"Tu réduis les erreurs de débutant et renforces ton réseau","cost":"La création de l'entreprise sera plus tardive","effects":{"experience":3,"network":1,"stress":0},"flag":"delayed_entrepreneur"},
			{"id":"associer","label":"Étudier une association avec un professionnel","benefit":"Compétences et moyens complémentaires","cost":"Décisions et bénéfices à partager","effects":{"experience":2,"network":3,"stress":1},"flag":"partnership_route"},
			{"id":"independant_progressif","label":"Rester indépendant avec de petites missions","benefit":"Faibles charges fixes et liberté d'organisation","cost":"Croissance plus lente et revenus irréguliers","effects":{"cash":80000,"experience":2,"network":2,"stress":1},"flag":"micro_business_route"}
		]
	for option in options:
		var button := Button.new()
		button.text = str(option["label"]) + "\n+" + str(option["benefit"]) + "\n↳ " + str(option["cost"])
		button.custom_minimum_size = Vector2(0, 88)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 15)
		var style := StyleBoxFlat.new()
		style.bg_color = PANEL
		style.set_corner_radius_all(12)
		style.content_margin_left = 14
		style.content_margin_right = 14
		style.content_margin_top = 10
		style.content_margin_bottom = 10
		button.add_theme_stylebox_override("normal", style)
		button.pressed.connect(_apply_narrative_choice.bind(option))
		layout.add_child(button)
	_add_label(layout, "Tes décisions sont enregistrées et influenceront les événements suivants.", 13, TEXT_MUTED)

func _apply_narrative_choice(option: Dictionary) -> void:
	var effects: Dictionary = option.get("effects", {})
	for key in effects:
		narrative_effects[key] = int(narrative_effects.get(key, 0)) + int(effects[key])
	if narrative_stage == 0:
		career_path = str(option["id"])
	narrative_flags[str(option.get("flag", option["id"]))] = true
	var effect_parts: Array[String] = []
	for key in effects:
		var amount := int(effects[key])
		if amount != 0:
			effect_parts.append(str(key).capitalize() + " " + ("+" if amount > 0 else "") + str(amount))
	last_choice_summary = "CONSÉQUENCES IMMÉDIATES : " + (", ".join(effect_parts) if not effect_parts.is_empty() else "aucune variation financière immédiate") + ". Ton choix est conservé dans ton parcours."
	choice_history.append({"stage": narrative_stage, "choice": str(option["id"]), "label": str(option["label"]), "effects": effects, "summary": last_choice_summary})
	_apply_relationship_choice(str(option["id"]))
	_schedule_choice_consequence(option)
	narrative_stage += 1
	if narrative_stage >= 3:
		starting_cash = maxi(500000, starting_cash + int(narrative_effects.get("cash", 0)))
		reputation = clampi(reputation + int(narrative_effects.get("network", 0)), 0, 100)
		_show_creation_form()
	else:
		_show_narrative_scene()
	_save_game()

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

	_add_field_label(layout, "APPARENCE DU PERSONNAGE")
	appearance_select = OptionButton.new()
	for appearance in ["Homme • Costume anthracite", "Homme • Costume bleu nuit", "Femme • Tailleur bordeaux", "Femme • Tailleur vert forêt"]:
		appearance_select.add_item(appearance)
	appearance_select.select(clampi(player_appearance, 0, 3))
	appearance_select.custom_minimum_size.y = 52
	layout.add_child(appearance_select)
	_add_label(layout, "Ce personnage représentera ton Directeur dans les bureaux et dans la ville. Tu pourras conserver ce choix pendant toute la partie.", 13, TEXT_MUTED)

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
	player_appearance = appearance_select.selected if appearance_select != null else 0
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
	cash_balance = starting_cash + loan_amount
	GameSimulation.set_paused(false)
	_save_game()
	_show_dashboard()

func _show_validation_error(message: String) -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "Informations manquantes"
	dialog.dialog_text = message
	add_child(dialog)
	dialog.popup_centered()


func _initialize_open_positions() -> void:
	open_positions.clear()
	for template in CANDIDATE_TEMPLATES:
		open_positions.append({"id": "poste_" + str(template.get("id", "role")), "role": str(template.get("role", "Collaborateur")), "slots": 1})
	_ensure_candidates_for_open_positions()


func _ensure_candidates_for_open_positions() -> void:
	var required_by_role: Dictionary = {}
	for position in open_positions:
		var role := str(position.get("role", ""))
		var required_for_position := maxi(int(position.get("slots", 1)) * 2, 2)
		required_by_role[role] = int(required_by_role.get(role, 0)) + required_for_position
	for role_value in required_by_role.keys():
		var role := str(role_value)
		var required_candidates := int(required_by_role[role])
		var available := 0
		for candidate in CANDIDATES:
			if str(candidate.get("role", "")) == role:
				available += 1
		while available < required_candidates:
			if not _create_candidate_for_role(role):
				break
			available += 1


func _create_candidate_for_role(role: String) -> bool:
	for template in CANDIDATE_TEMPLATES:
		if str(template.get("role", "")) != role:
			continue
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		var candidate: Dictionary = template.duplicate(true)
		var first_names := ["Kouadio", "Nadia", "Ibrahim", "Clarisse", "Serge", "Mariam", "Armand", "Grâce", "Boris", "Aminata", "Landry", "Ruth"]
		var last_names := ["Kouassi", "Traoré", "N’Guessan", "Diallo", "Koné", "Yao", "Bamba", "Ouattara", "Koffi", "Touré", "N’Dri", "Coulibaly"]
		candidate["id"] = "cand_poste_" + str(rng.randi())
		candidate["name"] = first_names[rng.randi_range(0, first_names.size() - 1)] + " " + last_names[rng.randi_range(0, last_names.size() - 1)]
		candidate["salary"] = int(round(float(candidate.get("salary", 180000)) * rng.randf_range(0.90, 1.15) / 5000.0)) * 5000
		candidate["availability"] = ["Disponible immédiatement", "Disponible sous 2 semaines", "Disponible sous 1 mois"][rng.randi_range(0, 2)]
		candidate["email"] = "candidat." + str(rng.randi_range(1000, 9999)) + "@candidats.kandora"
		candidate["reference"] = "Référence professionnelle vérifiable sur demande"
		CANDIDATES.append(candidate)
		recruitment_candidate_ids.append(str(candidate["id"]))
		return true
	return false


func _create_open_position() -> void:
	if position_role_select == null or position_role_select.item_count == 0:
		_show_recruitment()
		return
	var role := position_role_select.get_item_text(position_role_select.selected)
	var position_id := "poste_" + str(next_case_number) + "_" + str(open_positions.size() + 1)
	open_positions.append({"id": position_id, "role": role, "slots": 1})
	_ensure_candidates_for_open_positions()
	_save_game()
	_show_recruitment()


func _seed_initial_correspondence() -> void:
	incoming_cases.clear()
	next_case_number = 1
	_add_incoming_case("client_project", "Visite au siège", "Mme Bamba", "Construction d'un immeuble de bureaux R+3", "La cliente souhaite obtenir une étude technique et un devis pour un immeuble de bureaux avec rez-de-chaussée commercial, trois niveaux et stationnements.", 35000000, "Bureau d'études", "Haute")
	_add_incoming_case("client_question", "Appel téléphonique", "Société Horizon", "Demande de renseignements sur nos prestations", "Le responsable souhaite connaître nos domaines d'intervention, nos délais habituels et les modalités d'une première rencontre.", 0, "Administration", "Normale")
	_add_incoming_case("ministry", "Courrier officiel reçu au siège", "Ministère des Infrastructures de Kandora", "Demande de présentation des références de l'entreprise", "Le ministère sollicite une présentation de l'entreprise, de ses moyens humains et de ses références avant une éventuelle consultation.", 0, "Administration", "Haute")


func _add_incoming_case(case_type: String, source: String, contact: String, subject: String, details: String, budget: int, department: String, priority: String) -> void:
	var case_id := "DOS-" + str(next_case_number).pad_zeros(4)
	next_case_number += 1
	incoming_cases.append({
		"id": case_id, "type": case_type, "source": source, "contact": contact,
		"subject": subject, "details": details, "budget": budget, "department": department,
		"priority": priority, "created_day": game_day, "status": "À qualifier",
		"assigned_staff_id": "", "due_day": 0, "requires_ceo": case_type == "client_project" or case_type == "ministry",
		"response": "", "quote_amount": 0
	})


func _on_office_reception_case_received(case_data: Dictionary) -> void:
	_add_incoming_case(
		str(case_data.get("type", "client_question")),
		str(case_data.get("source", "Accueil du siège")),
		str(case_data.get("contact", "Visiteur")),
		str(case_data.get("subject", "Demande reçue à l'accueil")),
		str(case_data.get("details", "")),
		int(case_data.get("budget", 0)),
		str(case_data.get("department", "Administration")),
		str(case_data.get("priority", "Normale"))
	)
	_save_game()


func _find_case_index(case_id: String) -> int:
	for index in range(incoming_cases.size()):
		if str(incoming_cases[index].get("id", "")) == case_id:
			return index
	return -1


func _staff_member_for_department(department: String) -> Dictionary:
	for staff_id in hired_candidates:
		var employee := _find_candidate(staff_id)
		if employee.is_empty():
			continue
		var role := str(employee.get("role", "")).to_lower()
		var matches := false
		match department:
			"Bureau d'études":
				matches = role.contains("études") or role.contains("ingénieur")
			"Administration":
				matches = role.contains("administr") or role.contains("secrét")
			"Comptabilité":
				matches = role.contains("compt") or role.contains("financ")
			"Production":
				matches = role.contains("travaux") or role.contains("maçon") or role.contains("chef")
			"Achats":
				matches = role.contains("achats") or role.contains("approvisionnement")
			_:
				matches = role.contains("administr")
		if matches:
			return employee
	return {}


func _escalate_case_to_ceo(case_id: String) -> void:
	var index := _find_case_index(case_id)
	if index < 0:
		return
	var case_item: Dictionary = incoming_cases[index]
	case_item["status"] = "Sur le bureau du PDG"
	case_item["requires_ceo"] = true
	case_item["due_day"] = 0
	incoming_cases[index] = case_item
	_save_game()
	_show_correspondence_center()


func _route_case_to_department(case_id: String) -> void:
	var index := _find_case_index(case_id)
	if index < 0:
		return
	var case_item: Dictionary = incoming_cases[index]
	var employee := _staff_member_for_department(str(case_item.get("department", "Administration")))
	if employee.is_empty():
		_escalate_case_to_ceo(case_id)
		return
	case_item["assigned_staff_id"] = str(employee.get("id", ""))
	case_item["due_day"] = game_day + 7
	if str(case_item.get("type", "")) == "client_project":
		case_item["status"] = "Étude en cours • " + str(employee.get("name", "Bureau d'études"))
	elif str(case_item.get("type", "")) == "ministry":
		case_item["status"] = "Examen administratif • " + str(employee.get("name", "Secrétariat"))
	else:
		case_item["status"] = "En traitement • " + str(employee.get("name", "Responsable"))
	incoming_cases[index] = case_item
	_save_game()
	_show_correspondence_center()


func _show_correspondence_center() -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "SIÈGE SOCIAL • ACCUEIL & COURRIER", 13, ACCENT)
	_add_label(layout, "Registre des demandes et des appels", 28)
	_add_label(layout, "La concierge accueille les visiteurs, répond au standard, enregistre les courriers et transmet chaque dossier au service compétent. Les demandes sensibles remontent à ton bureau.", 14, TEXT_MUTED)
	var pending := 0
	var ceo_pending := 0
	for case_item in incoming_cases:
		var status := str(case_item.get("status", ""))
		if not status.contains("clôturé") and not status.contains("refusé") and not status.contains("signé") and not status.contains("déclinée"):
			pending += 1
		if status.contains("bureau du PDG") or status.contains("validation PDG"):
			ceo_pending += 1
	_add_label(layout, "DOSSIERS OUVERTS : " + str(pending) + "  •  SUR TON BUREAU : " + str(ceo_pending), 15, ACCENT)
	for case_item in incoming_cases:
		var card := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = PANEL
		style.set_corner_radius_all(12)
		style.content_margin_left = 14
		style.content_margin_right = 14
		style.content_margin_top = 12
		style.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", style)
		layout.add_child(card)
		var details := VBoxContainer.new()
		details.add_theme_constant_override("separation", 6)
		card.add_child(details)
		_add_label(details, str(case_item.get("id", "")) + " • " + str(case_item.get("subject", "Dossier")), 17)
		_add_label(details, str(case_item.get("source", "")) + " • " + str(case_item.get("contact", "")), 13, TEXT_MUTED)
		_add_label(details, "Service : " + str(case_item.get("department", "Direction")) + " • Priorité : " + str(case_item.get("priority", "Normale")), 12, TEXT_MUTED)
		_add_label(details, "État : " + str(case_item.get("status", "")), 13, ACCENT)
		var case_id := str(case_item.get("id", ""))
		var status := str(case_item.get("status", ""))
		if status == "À qualifier":
			_add_button(details, "TRANSMETTRE AU SERVICE COMPÉTENT", Callable(self, "_route_case_to_department").bind(case_id), true)
			_add_button(details, "DÉPOSER SUR MON BUREAU", Callable(self, "_escalate_case_to_ceo").bind(case_id))
		elif status.contains("bureau du PDG") or status.contains("validation PDG"):
			_add_button(details, "OUVRIR LE DOSSIER SUR MON BUREAU", Callable(self, "_show_ceo_case").bind(case_id))
		else:
			_add_button(details, "CONSULTER LE SUIVI DU DOSSIER", Callable(self, "_show_case_details").bind(case_id), true)
	_add_button(layout, "RETOUR AU SIÈGE", _show_dashboard, true)


func _show_case_details(case_id: String) -> void:
	var index := _find_case_index(case_id)
	if index < 0:
		_show_correspondence_center()
		return
	var case_item: Dictionary = incoming_cases[index]
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "SUIVI DU DOSSIER • " + case_id, 13, ACCENT)
	_add_label(layout, str(case_item.get("subject", "Demande")), 26)
	_add_label(layout, str(case_item.get("source", "")) + " • " + str(case_item.get("contact", "")), 14, TEXT_MUTED)
	_add_label(layout, str(case_item.get("details", "")), 16)
	_add_label(layout, "Service : " + str(case_item.get("department", "")) + " • État : " + str(case_item.get("status", "")), 14, ACCENT)
	if not str(case_item.get("response", "")).is_empty():
		_add_label(layout, "Compte rendu : " + str(case_item.get("response", "")), 14)
	_add_button(layout, "RETOUR AU REGISTRE", _show_correspondence_center, true)


func _show_ceo_case(case_id: String) -> void:
	var index := _find_case_index(case_id)
	if index < 0:
		_show_correspondence_center()
		return
	var case_item: Dictionary = incoming_cases[index]
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "BUREAU DU PRÉSIDENT-DIRECTEUR GÉNÉRAL", 13, ACCENT)
	_add_label(layout, str(case_item.get("subject", "Dossier")), 27)
	_add_label(layout, str(case_item.get("source", "")) + " • " + str(case_item.get("contact", "")), 14, TEXT_MUTED)
	_add_label(layout, str(case_item.get("details", "")), 16)
	if int(case_item.get("budget", 0)) > 0:
		_add_label(layout, "Budget annoncé par le client : " + _format_money(int(case_item.get("budget", 0))), 16, ACCENT)
	var status := str(case_item.get("status", ""))
	_add_label(layout, "État : " + status, 14, ACCENT)
	if status.begins_with("Contrat signé"):
		_add_signed_contract_sheet(layout, case_item)
		_add_document_card(layout, "ORDRE DE SERVICE • " + case_id.to_upper(), "Maître d’ouvrage : " + str(case_item.get("contact", "Client")) + "\nEntreprise : " + company_name + "\nObjet : " + str(case_item.get("subject", "Travaux")) + "\nDate de notification : Jour " + str(game_day) + "\nMontant du marché : " + _format_money(int(case_item.get("quote_amount", case_item.get("budget", 0)))) + "\n\nPar le présent ordre, l’entreprise est autorisée à préparer le démarrage des prestations conformément au contrat signé. Le démarrage effectif reste soumis aux autorisations et conditions du marché.", "VISA DU MAÎTRE D’OUVRAGE • DATE")
	if str(case_item.get("type", "")) == "client_project":
		if status.begins_with("Étude prête"):
			var quote_body := "CLIENT : " + str(case_item.get("contact", "Client")) + "\nOBJET : " + str(case_item.get("subject", "Travaux")) + "\nDATE : Jour " + str(game_day) + "\n\nDÉSIGNATION : Études, préparation et exécution des prestations décrites dans la demande du client.\nMONTANT HT INDICATIF : " + _format_money(int(case_item.get("quote_amount", 0))) + "\nTVA (18 %) : " + _format_money(int(round(float(case_item.get("quote_amount", 0)) * 0.18))) + "\nTOTAL TTC : " + _format_money(int(round(float(case_item.get("quote_amount", 0)) * 1.18))) + "\n\nValidité et calendrier à confirmer avec le maître d’ouvrage. Les quantités et conditions définitives sont celles du devis détaillé annexé."
			_add_document_card(layout, "DEVIS ESTIMATIF • " + case_id.to_upper(), quote_body, "BON POUR ACCORD • DATE ET SIGNATURE DU CLIENT")
			_add_label(layout, "Estimation du bureau d'études : " + _format_money(int(case_item.get("quote_amount", 0))), 18, ACCENT)
			_add_button(layout, "ENVOYER LE DEVIS AU CLIENT", Callable(self, "_send_client_quote").bind(case_id))
			_add_button(layout, "PROPOSER UN GESTE COMMERCIAL DE 5 %", Callable(self, "_send_discounted_client_quote").bind(case_id), true)
			_add_button(layout, "DEMANDER UNE RÉVISION DE L'ÉTUDE", Callable(self, "_request_case_revision").bind(case_id), true)
		else:
			_add_button(layout, "CONFIER L'ÉTUDE AU BUREAU D'ÉTUDES", Callable(self, "_commission_client_study").bind(case_id))
			if status == "Sur le bureau du PDG" or status.begins_with("Sur le bureau du PDG"):
				_add_button(layout, "PLANIFIER UNE VISITE TECHNIQUE", Callable(self, "_request_client_site_visit").bind(case_id), true)
		_add_button(layout, "DÉCLINER LA DEMANDE DU CLIENT", Callable(self, "_decline_case").bind(case_id), true)
	else:
		_add_button(layout, "RÉPONDRE OFFICIELLEMENT ET CLÔTURER", Callable(self, "_resolve_ceo_case").bind(case_id, "Réponse officielle envoyée"))
		_add_button(layout, "DEMANDER DES COMPLÉMENTS", Callable(self, "_request_case_information").bind(case_id), true)
		_add_button(layout, "CONFIER AU SERVICE COMPÉTENT", Callable(self, "_route_case_to_department").bind(case_id), true)
	_add_button(layout, "RETOUR AU REGISTRE", _show_correspondence_center, true)


func _commission_client_study(case_id: String) -> void:
	var index := _find_case_index(case_id)
	if index < 0:
		_show_correspondence_center()
		return
	var case_item: Dictionary = incoming_cases[index]
	var engineer := _staff_member_for_department("Bureau d'études")
	if engineer.is_empty():
		case_item["status"] = "Sur le bureau du PDG • aucun ingénieur disponible"
		case_item["response"] = "Aucun ingénieur d'études n'est actuellement recruté. Le PDG doit recruter ou traiter l'étude autrement."
		incoming_cases[index] = case_item
		_save_game()
		_show_ceo_case(case_id)
		return
	case_item["assigned_staff_id"] = str(engineer.get("id", ""))
	case_item["status"] = "Étude en cours • " + str(engineer.get("name", "Ingénieur"))
	case_item["due_day"] = game_day + 7
	incoming_cases[index] = case_item
	_save_game()
	_show_correspondence_center()


func _request_case_revision(case_id: String) -> void:
	var index := _find_case_index(case_id)
	if index >= 0:
		var case_item: Dictionary = incoming_cases[index]
		case_item["status"] = "Révision de l'étude demandée"
		case_item["due_day"] = game_day + 7
		incoming_cases[index] = case_item
	_save_game()
	_show_correspondence_center()


func _request_client_site_visit(case_id: String) -> void:
	var index := _find_case_index(case_id)
	if index < 0:
		_show_correspondence_center()
		return
	var case_item: Dictionary = incoming_cases[index]
	case_item["status"] = "Visite technique planifiée"
	case_item["due_day"] = game_day + 3
	case_item["response"] = "La direction a demandé une visite du site pour vérifier les accès, les contraintes et les besoins avant de lancer le chiffrage."
	incoming_cases[index] = case_item
	_save_game()
	_show_correspondence_center()


func _send_discounted_client_quote(case_id: String) -> void:
	var index := _find_case_index(case_id)
	if index < 0:
		_show_correspondence_center()
		return
	var case_item: Dictionary = incoming_cases[index]
	var base_quote := int(case_item.get("quote_amount", 0))
	if base_quote <= 0:
		_show_ceo_case(case_id)
		return
	var discount := int(round(float(base_quote) * 0.05 / 5000.0)) * 5000
	case_item["quote_amount"] = maxi(base_quote - discount, 0)
	case_item["commercial_discount"] = discount
	case_item["status"] = "Devis négocié transmis au client"
	case_item["due_day"] = game_day + 7
	case_item["response"] = "La direction a accordé un geste commercial de 5 % (" + _format_money(discount) + "). La marge prévisionnelle est réduite ; le client doit confirmer."
	incoming_cases[index] = case_item
	_save_game()
	_show_correspondence_center()


func _send_client_quote(case_id: String) -> void:
	var index := _find_case_index(case_id)
	if index < 0:
		_show_correspondence_center()
		return
	var case_item: Dictionary = incoming_cases[index]
	case_item["status"] = "Devis transmis au client"
	case_item["due_day"] = game_day + 7
	case_item["response"] = "Le devis a été transmis. Le client doit confirmer s'il souhaite engager l'entreprise."
	incoming_cases[index] = case_item
	_save_game()
	_show_correspondence_center()


func _create_client_contract(case_item: Dictionary) -> void:
	var case_id := str(case_item.get("id", ""))
	for project in projects:
		if str(project.get("id", "")) == "client_" + case_id:
			return
	var contract_amount := int(case_item.get("quote_amount", case_item.get("budget", 0)))
	if contract_amount <= 0:
		return
	var advance_payment := int(round(float(contract_amount) * 0.10))
	projects.append({
		"id": "client_" + case_id, "title": str(case_item.get("subject", "Projet client")), "client": str(case_item.get("contact", "Client")), "contract_day": game_day,
		"contract_amount": contract_amount, "phase": 0, "expenses": 0,
		"advance_received": advance_payment, "revenue_certified": advance_payment,
		"revenue_received": advance_payment,
		"payment_ledger": [{"label": "Avance de démarrage client", "amount": advance_payment, "certified_day": game_day, "due_day": game_day, "paid_day": game_day, "status": "paid"}],
		"status": "En préparation", "planned_days": 120, "elapsed_days": 0, "penalty_paid_days": 0,
		"penalties_paid": 0, "assigned_staff": [], "assigned_equipment": [], "broken_equipment": [],
		"phase_work_progress": 0, "operating_ledger": [], "site_diary": []
	})
	cash_balance += advance_payment
	reputation = mini(reputation + 4, 100)


func _process_incoming_cases() -> void:
	for index in range(incoming_cases.size()):
		var case_item: Dictionary = incoming_cases[index]
		var due_day := int(case_item.get("due_day", 0))
		if due_day <= 0 or due_day > game_day:
			continue
		var status := str(case_item.get("status", ""))
		var case_type := str(case_item.get("type", ""))
		if status == "Visite technique planifiée":
			case_item["status"] = "Visite effectuée • sur le bureau du PDG"
			case_item["response"] = "La visite technique est terminée. Les contraintes d’accès, les besoins du client et les conditions du site sont consignés ; la direction peut lancer l’étude."
			case_item["due_day"] = 0
		elif status.begins_with("Étude en cours") or status == "Révision de l'étude demandée":
			var budget := int(case_item.get("budget", 0))
			var estimate := int(round(float(budget) * randf_range(0.94, 1.10) / 50000.0)) * 50000
			case_item["quote_amount"] = estimate
			case_item["status"] = "Étude prête • sur le bureau du PDG"
			case_item["response"] = "Le bureau d'études a terminé l'analyse technique et transmis une estimation. La direction doit valider le devis."
			case_item["due_day"] = 0
		elif status == "Devis transmis au client" or status == "Devis négocié transmis au client":
			var acceptance_chance := clampf(0.52 + float(reputation) * 0.003, 0.52, 0.84)
			if status == "Devis négocié transmis au client":
				acceptance_chance = minf(acceptance_chance + 0.10, 0.90)
			if randf() <= acceptance_chance:
				case_item["status"] = "Contrat signé • chantier créé"
				case_item["response"] = "Le client accepte le devis. Le contrat est enregistré et l'avance de démarrage est créditée."
				_create_client_contract(case_item)
			else:
				case_item["status"] = "Devis refusé par le client"
				case_item["response"] = "Le client a choisi une autre proposition ou reporte son projet. Aucun chantier n'est créé."
		elif case_type == "ministry" or bool(case_item.get("requires_ceo", false)):
			case_item["status"] = "Sur le bureau du PDG"
		else:
			case_item["status"] = "Clôturé • réponse envoyée"
			case_item["response"] = "Le service compétent a traité la demande et transmis une réponse au correspondant."
		incoming_cases[index] = case_item
	_save_game()


func _generate_periodic_incoming_case() -> void:
	if game_day < 22 or game_day % 28 >= 7 or randf() > 0.55:
		return
	var choices := [
		{"type":"client_question","source":"Appel au standard","contact":"Entreprise Nouvelle Route","subject":"Demande de rendez-vous commercial","details":"Un responsable souhaite rencontrer la direction pour présenter un projet de réhabilitation.", "budget":0, "department":"Administration", "priority":"Normale"},
		{"type":"ministry","source":"Courrier administratif","contact":"Direction des marchés publics","subject":"Transmission d'une note d'information","details":"Une note officielle demande à l'entreprise de confirmer ses coordonnées et ses domaines de compétence.", "budget":0, "department":"Administration", "priority":"Haute"},
		{"type":"client_project","source":"Visite spontanée au siège","contact":"M. Kouassi","subject":"Projet de construction d'un immeuble résidentiel R+4","details":"Construction de logements avec parking, réseaux, cages d’escalier et finitions. Le client demande une étude de faisabilité, un devis détaillé et un calendrier.", "budget":48000000, "department":"Bureau d'études", "priority":"Haute"},
		{"type":"client_project","source":"Rendez-vous commercial au siège","contact":"Mme N’Guessan • Logis Ivoire","subject":"Construction d’un entrepôt logistique","details":"Étude et réalisation d’un entrepôt avec dallage industriel, charpente métallique, quais de livraison et aire de manœuvre pour poids lourds.", "budget":72000000, "department":"Bureau d'études", "priority":"Haute"},
		{"type":"client_project","source":"Recommandation d’un ancien client","contact":"M. Diabaté • Groupe Scolaire Les Pionniers","subject":"Extension et réhabilitation d’un établissement scolaire","details":"Ajout de quatre salles de classe, réfection des sanitaires, mise aux normes électriques et reprise de la cour.", "budget":26500000, "department":"Bureau d'études", "priority":"Normale"},
		{"type":"client_project","source":"Appel d’un promoteur immobilier","contact":"Mme Koné • Habitat Moderne","subject":"Construction d’un ensemble de 12 logements","details":"Réalisation de douze logements, VRD, clôture, assainissement et espaces communs. Le promoteur souhaite comparer plusieurs propositions techniques et financières.", "budget":89500000, "department":"Bureau d'études", "priority":"Haute"},
		{"type":"client_project","source":"Visite d’un représentant communal","contact":"M. Yao • Commune de Nombasa","subject":"Réhabilitation d’un marché couvert","details":"Réfection de la couverture, réorganisation des étals, drainage des eaux pluviales et sécurisation des installations électriques.", "budget":38500000, "department":"Bureau d'études", "priority":"Haute"}
	]
	var chosen: Dictionary = choices[randi_range(0, choices.size() - 1)]
	_add_incoming_case(str(chosen["type"]), str(chosen["source"]), str(chosen["contact"]), str(chosen["subject"]), str(chosen["details"]), int(chosen["budget"]), str(chosen["department"]), str(chosen["priority"]))


func _resolve_ceo_case(case_id: String, response: String) -> void:
	var index := _find_case_index(case_id)
	if index >= 0:
		var case_item: Dictionary = incoming_cases[index]
		case_item["status"] = "Clôturé • réponse de la direction"
		case_item["response"] = response
		incoming_cases[index] = case_item
		reputation = mini(reputation + 2, 100)
	_save_game()
	_show_correspondence_center()


func _request_case_information(case_id: String) -> void:
	var index := _find_case_index(case_id)
	if index >= 0:
		var case_item: Dictionary = incoming_cases[index]
		case_item["status"] = "En attente de compléments"
		case_item["response"] = "La direction a demandé des précisions avant de se prononcer."
		case_item["due_day"] = 0
		incoming_cases[index] = case_item
	_save_game()
	_show_correspondence_center()


func _decline_case(case_id: String) -> void:
	var index := _find_case_index(case_id)
	if index >= 0:
		var case_item: Dictionary = incoming_cases[index]
		case_item["status"] = "Demande déclinée par la direction"
		case_item["response"] = "La direction a décidé de ne pas donner suite à cette demande."
		incoming_cases[index] = case_item
		reputation = maxi(reputation - 1, 0)
	_save_game()
	_show_correspondence_center()


func _show_dashboard() -> void:
	if office_property.is_empty():
		_show_office_market()
	else:
		_show_office_3d()

func _show_company_dashboard() -> void:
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
	_add_label(stats, _format_money(cash_balance), 28, ACCENT)
	_add_label(stats, "Masse salariale mensuelle : " + _format_money(_calculate_payroll()), 14)
	_add_label(stats, "Effectif : " + str(hired_candidates.size()) + " salarié(s)", 14)
	_add_label(stats, "Rémunération mensuelle du PDG : " + _format_money(ceo_monthly_salary), 13, TEXT_MUTED)
	_add_label(stats, "Réfectoire : " + ("équipé" if int(office_equipment.get("canteen", 0)) > 0 else "non disponible"), 13, TEXT_MUTED)
	_add_label(stats, "Dette bancaire : " + _format_money(debt), 15)
	_add_label(stats, "Salaires en attente : " + _format_money(salary_arrears), 13, TEXT_MUTED)
	_add_label(stats, "Réputation : " + str(reputation) + " / 100", 14)
	_add_label(stats, "Mode : " + ("Carrière" if game_mode == "career" else "Libre"), 13, TEXT_MUTED)

	_add_label(layout, "Locaux : " + ("Aucun local acquis ou loué" if office_property.is_empty() else ("Local acheté" if office_property == "owned" else "Local loué")), 14, ACCENT)
	_add_label(layout, "Mobilier et matériel : " + str(_count_office_items()) + " élément(s)", 13, TEXT_MUTED)
	_add_button(layout, "IMMOBILIER & ÉQUIPEMENT DU SIÈGE", _show_office_market, true)
	_add_button(layout, "MON PATRIMOINE PERSONNEL", _show_personal_assets, true)
	_add_button(layout, "MES RELATIONS & MON RÉSEAU", _show_relationships, true)
	_add_button(layout, "RETOUR AU SIÈGE", _show_dashboard)
	_add_button(layout, "VISITER UN CHANTIER EN 3D", _show_active_site_3d, true)
	_add_label(layout, "TON PREMIER OBJECTIF", 13, ACCENT)
	_add_label(layout, "Structurer ton entreprise", 22)
	_add_label(layout, "Tu as créé ton entreprise. Constitue ton équipe, décroche tes premiers marchés et prépare-toi à piloter leur exécution.", 15, TEXT_MUTED)
	_add_button(layout, "CONSULTER LES CV / RECRUTER", _show_recruitment)
	_add_button(layout, "ACCUEIL • APPELS • COURRIERS • CLIENTS (" + str(incoming_cases.size()) + ")", _show_correspondence_center, true)
	_add_button(layout, "RAPPORTS DES RESPONSABLES", _show_staff_reports, true)
	_add_button(layout, "CONSULTER LES MARCHÉS", _show_tenders, true)
	_add_button(layout, "GÉRER MES CHANTIERS (" + str(projects.size()) + ")", _show_projects)
	_add_button(layout, "FOURNISSEURS & STOCK", _show_suppliers, true)
	_add_button(layout, "BANQUE & FINANCEMENT", _show_bank, true)
	_add_button(layout, "FINANCES DE L’ENTREPRISE", _show_finances)
	_add_button(layout, "SAUVEGARDER LA PARTIE", _save_and_confirm, true)
	_add_button(layout, "RETOUR AU MENU", _show_main_menu, true)

func _show_staff_reports() -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "DIRECTION • RAPPORTS INTERNES", 13, ACCENT)
	_add_label(layout, "Point de situation des équipes", 26)
	if hired_candidates.is_empty():
		_add_label(layout, "Aucun salarié recruté. Le PDG assure seul toutes les fonctions.", 14, TEXT_MUTED)
	else:
		for staff_id in hired_candidates:
			var employee := _find_candidate(staff_id)
			if employee.is_empty():
				continue
			var role := str(employee.get("role", "Collaborateur"))
			var report := "Aucune affectation opérationnelle enregistrée."
			if role.to_lower().contains("travaux"):
				report = "Rapport travaux : suivi du planning, coordination des équipes et alertes sur les retards de chantier."
			elif role.to_lower().contains("études") or role.to_lower().contains("ingénieur"):
				report = "Rapport études : vérification des métrés, analyse des coûts et préparation des offres."
			elif role.to_lower().contains("administr"):
				report = "Rapport administratif : suivi des dossiers, courriers et pièces de soumission."
			elif role.to_lower().contains("compt"):
				report = "Rapport comptable : suivi des dépenses, factures, salaires et échéances."
			elif role.to_lower().contains("achats"):
				report = "Rapport achats : état des stocks, demandes de prix et disponibilité des fournisseurs."
			elif role.to_lower().contains("maçon") or role.to_lower().contains("chef"):
				report = "Rapport production : avancement des travaux, besoins en matériaux et sécurité des équipes."
			var assigned_reports: Array[String] = []
			for project in projects:
				var assigned_staff: Array = project.get("assigned_staff", [])
				if not assigned_staff.has(staff_id):
					continue
				var phase_index := int(project.get("phase", 0))
				var phase_name := "Réception terminée" if phase_index >= PROJECT_PHASES.size() else str(PROJECT_PHASES[phase_index]["name"])
				var progress := int(project.get("phase_work_progress", 0))
				assigned_reports.append(str(project.get("title", "Chantier")) + " • " + phase_name + " • progression " + str(progress) + " j")
			if assigned_reports.is_empty():
				report += "\nAucun chantier ne lui est actuellement affecté."
			else:
				report += "\nAffectations réelles : " + " | ".join(assigned_reports)
			_add_label(layout, str(employee.get("name", "Salarié")) + " • " + role, 15, ACCENT)
			_add_label(layout, report, 13, TEXT_MUTED)
			_add_label(layout, "Salaire mensuel : " + _format_money(int(employee.get("salary", 0))), 12)
	_add_label(layout, "Ces rapports résument les responsabilités de chaque poste. Les rapports dynamiques liés aux événements réels des chantiers seront enrichis au fil du développement.", 12, TEXT_MUTED)
	_add_button(layout, "RETOUR AU SIÈGE", _show_dashboard, true)


func _show_office_market() -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "INSTALLATION DE L’ENTREPRISE", 13, ACCENT)
	_add_label(layout, "Choisis tes locaux professionnels", 28)
	_add_label(layout, "À la création, ton entreprise ne possède aucun bâtiment. Tu dois engager une dépense pour disposer d’un siège.", 14, TEXT_MUTED)
	_add_label(layout, "Trésorerie disponible : " + _format_money(cash_balance), 18, ACCENT)
	if office_property.is_empty():
		_add_office_market_preview(layout, "OfficeLocal", 0)
		_add_label(layout, "LOCAL COMMERCIAL VIDE • NON ÉQUIPÉ", 16)
		_add_label(layout, "Location : 150 k / mois • dépôt de garantie : 150 k. Le local sera vide : aucun bureau, chaise, ordinateur ou salarié ne sera ajouté automatiquement.", 14, TEXT_MUTED)
		_add_button(layout, "LOUER LE LOCAL • 300 k", _rent_office)
		_add_label(layout, "Achat : 6,5 M • aucun loyer mensuel. L’achat immobilise davantage de trésorerie.", 14, TEXT_MUTED)
		_add_button(layout, "ACHETER LE LOCAL • 6,5 M", _buy_office)
	else:
		_add_label(layout, "Local : " + ("Propriété de l’entreprise" if office_property == "owned" else "Location en cours"), 15, Color("#79C99A"))
		_add_label(layout, "Surface : " + ("local agrandi • capacité jusqu’à 12 postes" if office_expansion_level > 0 else "local standard • capacité jusqu’à 6 postes"), 13, TEXT_MUTED)
		if office_expansion_level == 0:
			_add_label(layout, "EXTENSION DU SIÈGE", 13, ACCENT)
			if office_expansion_under_construction:
				_add_office_market_preview(layout, "OfficeRenovation", office_expansion_days_remaining)
				_add_label(layout, "CHANTIER EN COURS • " + str(office_expansion_days_remaining) + " jour(s) restant(s)", 16, Color("#E5A13A"))
				var construction_progress := ProgressBar.new()
				construction_progress.min_value = 0
				construction_progress.max_value = OFFICE_EXPANSION_DURATION_DAYS
				construction_progress.value = OFFICE_EXPANSION_DURATION_DAYS - office_expansion_days_remaining
				construction_progress.custom_minimum_size = Vector2(0, 18)
				layout.add_child(construction_progress)
				_add_label(layout, "L’extension est en travaux. La nouvelle aile et ses postes seront accessibles à la livraison.", 13, TEXT_MUTED)
			else:
				_add_label(layout, "Agrandis les locaux pour installer davantage de postes, organiser les services et accueillir une équipe plus importante.", 13, TEXT_MUTED)
				_add_button(layout, "LANCER L’EXTENSION • 2,5 M • 21 JOURS", _buy_office_expansion)
		_add_label(layout, "PLAN D’AMÉNAGEMENT DU SIÈGE", 15, ACCENT)
		var floor_plan := OfficeFloorPlan.new()
		floor_plan.rooms = office_equipment.duplicate(true)
		for room_id in ["room_architects", "room_technicians", "room_admin", "room_finance", "room_purchases"]:
			floor_plan.rooms["occupied_" + room_id] = _office_room_staff(room_id).size()
		floor_plan.selected_id = selected_office_room
		floor_plan.custom_minimum_size = Vector2(0, 285)
		floor_plan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		floor_plan.room_selected.connect(_on_office_room_selected)
		layout.add_child(floor_plan)
		_add_office_room_details(layout, selected_office_room)
		_add_label(layout, "BUREAUX PROFESSIONNELS CLÉS EN MAIN", 15, ACCENT)
		_add_label(layout, "Chaque achat comprend les cloisons, bureaux, sièges, ordinateurs, rangements et équipements adaptés au service. Aucun achat de mobilier à l’unité.", 13, TEXT_MUTED)
		for item in _office_catalog():
			var item_id := str(item["id"])
			var count := int(office_equipment.get(item_id, 0))
			_add_office_market_preview(layout, "Office" + item_id, _office_catalog().find(item))
			_add_label(layout, str(item["name"]) + " • " + ("Installé" if count > 0 else "À aménager") + " • " + _format_money(int(item["price"])), 14)
			if count > 0:
				_add_label(layout, "Ce service est déjà aménagé sur le plan du siège.", 12, Color("#79C99A"))
			else:
				_add_button(layout, "OUVRIR ET AMÉNAGER CE BUREAU", Callable(self, "_purchase_office_item").bind(item_id))
		_add_button(layout, "ENTRER DANS MON SIÈGE", _show_office_3d, true)
	_add_button(layout, "RETOUR AU SIÈGE", _show_dashboard, true)


func _on_office_room_selected(room_id: String) -> void:
	selected_office_room = room_id
	_show_office_market()


func _office_room_info(room_id: String) -> Dictionary:
	var rooms := {
		"room_architects":{"name":"Bureau d’études & ingénierie","description":"Ingénierie génie civil et structures, études techniques, calculs, VRD, conception architecturale et plans d’exécution.","roles":["architect","architecte","dessin","dessinateur","projeteur","étude","etude","ingenieur","ingénieur","génie civil","genie civil","structure","vrd","calcul","bâtiment","batiment","bet"],"capacity":3},
		"room_technicians":{"name":"Bureau des techniciens","description":"Conduite des travaux, méthodes, suivi et exécution des chantiers.","roles":["technicien","conducteur","chantier","méthode","maçon"],"capacity":3},
		"room_admin":{"name":"Bureau administratif","description":"Secrétariat, administration du personnel et gestion quotidienne.","roles":["administr","secrét","ressources humaines"],"capacity":3},
		"room_finance":{"name":"Comptabilité & finances","description":"Comptabilité, trésorerie, facturation et contrôle financier.","roles":["comptab","finance"],"capacity":3},
		"room_purchases":{"name":"Achats & approvisionnement","description":"Consultation fournisseurs, commandes et approvisionnement.","roles":["achat","approvision"],"capacity":3},
		"room_meeting":{"name":"Salle de réunion","description":"Réunions de coordination, échanges d'équipe et rendez-vous.","roles":[],"capacity":8}
	}
	return rooms.get(room_id, rooms["room_architects"])


func _office_staff_capacity() -> int:
	if office_property.is_empty():
		return 0
	var capacity := 6 # Six postes complets du local de base.
	if office_expansion_level > 0:
		for room_id in ["room_architects", "room_technicians", "room_admin", "room_finance", "room_purchases"]:
			if int(office_equipment.get(room_id, 0)) > 0:
				capacity += 3
	return capacity


func _office_available_staff_positions() -> int:
	return maxi(0, _office_staff_capacity() - hired_candidates.size())


func _office_room_staff(room_id: String) -> Array:
	var info := _office_room_info(room_id)
	var keywords: Array = info["roles"]
	var assigned: Array = []
	for staff_id in hired_candidates:
		var employee := _find_candidate(staff_id)
		if employee.is_empty():
			continue
		var role := str(employee.get("role", "Collaborateur")).to_lower()
		for keyword in keywords:
			if role.contains(str(keyword)):
				if assigned.size() < int(info["capacity"]):
					assigned.append({"name":str(employee.get("name","Salarié")),"role":str(employee.get("role","Collaborateur"))})
				break
	return assigned


func _add_office_room_details(layout: VBoxContainer, room_id: String) -> void:
	var info := _office_room_info(room_id)
	var installed := int(office_equipment.get(room_id, 0)) > 0
	var employees := _office_room_staff(room_id)
	_add_label(layout, "ESPACE SÉLECTIONNÉ • " + str(info["name"]).to_upper(), 16, ACCENT)
	_add_label(layout, str(info["description"]), 13, TEXT_MUTED)
	_add_label(layout, "Statut : " + ("Aménagé et opérationnel" if installed else "Espace non encore aménagé"), 14, Color("#79C99A") if installed else Color("#E5A13A"))
	var room_capacity_text := str(info["capacity"]) + (" places assises" if room_id == "room_meeting" else " postes individuels • " + str(employees.size()) + " occupé(s)")
	_add_label(layout, "Capacité : " + room_capacity_text, 13)
	if room_id == "room_meeting":
		_add_label(layout, "Les collaborateurs utilisent leur bureau de service ; cette salle est réservée aux réunions.", 12, TEXT_MUTED)
	elif employees.is_empty():
		_add_label(layout, "Personnel affecté : aucun pour le moment.", 12, TEXT_MUTED)
	else:
		_add_label(layout, "PERSONNEL AFFECTÉ", 12, ACCENT)
		for employee in employees:
			_add_label(layout, "• " + str(employee["name"]) + " — " + str(employee["role"]), 12)
	if installed:
		_add_button(layout, "VISITER CET ESPACE EN 3D", Callable(self, "_show_office_3d").bind(room_id), true)


func _office_catalog() -> Array:
	return [
		{"id":"room_architects","name":"Bureau d’études & ingénierie • génie civil, structures, VRD et plans","price":1850000,"room":true},
		{"id":"room_technicians","name":"Bureau des techniciens • méthodes et exécution","price":1750000,"room":true},
		{"id":"room_admin","name":"Bureau administratif • secrétariat et gestion","price":1450000,"room":true},
		{"id":"room_finance","name":"Bureau comptabilité & finances","price":1450000,"room":true},
		{"id":"room_purchases","name":"Bureau achats & approvisionnement","price":1350000,"room":true},
		{"id":"room_meeting","name":"Salle de réunion & coordination","price":1250000,"room":true}
	]


func _add_office_market_preview(layout: VBoxContainer, preview_type: String, seed: int) -> void:
	var preview := MarketPreview.new()
	preview.market_type = preview_type
	preview.seed_value = seed
	preview.custom_minimum_size = Vector2(0, 150)
	layout.add_child(preview)

func _count_office_items() -> int:
	var total := 0
	for item in _office_catalog():
		if int(office_equipment.get(str(item["id"]), 0)) > 0:
			total += 1
	return total


func _rent_office() -> void:
	if not office_property.is_empty():
		return
	if cash_balance < 300000:
		_show_validation_error("Trésorerie insuffisante : il faut 300 k pour le dépôt et le premier mois.")
		return
	cash_balance -= 300000
	office_property = "rented"
	purchase_ledger.append({"day":game_day,"item":"Dépôt + premier mois de location du siège","amount":300000})
	_save_game()
	_show_office_market()


func _buy_office() -> void:
	if not office_property.is_empty():
		return
	if cash_balance < 6500000:
		_show_validation_error("Trésorerie insuffisante pour acheter ce local (6,5 M).")
		return
	cash_balance -= 6500000
	office_property = "owned"
	purchase_ledger.append({"day":game_day,"item":"Achat du siège social","amount":6500000})
	_save_game()
	_show_office_market()


func _buy_office_expansion() -> void:
	if office_property.is_empty() or office_expansion_level > 0 or office_expansion_under_construction:
		return
	var price := 2500000
	if cash_balance < price:
		_show_validation_error("Trésorerie insuffisante pour financer l’extension du siège (2,5 M).")
		return
	cash_balance -= price
	office_expansion_under_construction = true
	office_expansion_days_remaining = OFFICE_EXPANSION_DURATION_DAYS
	purchase_ledger.append({"day":game_day,"item":"Lancement des travaux d’extension du siège","amount":price})
	_save_game()
	_show_office_market()


func _purchase_office_item(item_id: String) -> void:
	if office_property.is_empty():
		_show_validation_error("Tu dois d’abord acheter ou louer un local.")
		return
	for item in _office_catalog():
		if str(item["id"]) != item_id:
			continue
		if office_equipment.has(item_id) and int(office_equipment.get(item_id, 0)) > 0:
			_show_validation_error("Ce bureau est déjà installé sur le plan du siège.")
			return
		if bool(item.get("room", false)) and (office_expansion_level == 0 or office_expansion_under_construction):
			_show_validation_error("Termine d’abord l’extension du siège pour aménager les bureaux spécialisés.")
			return
		var price := int(item["price"])
		if cash_balance < price:
			_show_validation_error("Trésorerie insuffisante pour acheter cet équipement.")
			return
		cash_balance -= price
		office_equipment[item_id] = 1
		purchase_ledger.append({"day":game_day,"item":str(item["name"]),"amount":price})
		_save_game()
		_show_office_market()
		return



func _add_simulation_controls(overlay: Control) -> void:
	var panel := PanelContainer.new()
	panel.position = Vector2(960, 16)
	panel.size = Vector2(306, 144)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#111820")
	style.bg_color.a = 0.94
	style.border_color = Color("#E67E3C")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	panel.add_child(column)
	var clock_label := Label.new()
	clock_label.text = GameSimulation.get_clock_text()
	clock_label.add_theme_font_size_override("font_size", 17)
	clock_label.add_theme_color_override("font_color", Color("#FFFFFF"))
	column.add_child(clock_label)
	simulation_clock_labels.append(clock_label)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	column.add_child(row)
	var pause_button := Button.new()
	pause_button.text = "REPRENDRE" if GameSimulation.is_paused else "PAUSE"
	pause_button.custom_minimum_size = Vector2(104, 36)
	pause_button.pressed.connect(GameSimulation.toggle_pause)
	row.add_child(pause_button)
	simulation_pause_buttons.append(pause_button)
	for speed_value in [1.0, 2.0, 4.0]:
		var speed_button := Button.new()
		speed_button.text = str(int(speed_value)) + "×"
		speed_button.custom_minimum_size = Vector2(48, 36)
		speed_button.set_meta("simulation_speed", speed_value)
		speed_button.pressed.connect(Callable(GameSimulation, "set_speed").bind(speed_value))
		row.add_child(speed_button)
		simulation_speed_buttons.append(speed_button)
	var camera_button := Button.new()
	camera_button.text = str(active_camera_world.call("get_camera_mode_label")) if active_camera_world != null and active_camera_world.has_method("get_camera_mode_label") else "CAMÉRA : SUIVI"
	camera_button.custom_minimum_size = Vector2(296, 30)
	camera_button.pressed.connect(_toggle_active_camera_mode)
	column.add_child(camera_button)
	simulation_camera_buttons.append(camera_button)
	_on_simulation_pause_changed(GameSimulation.is_paused)
	_on_simulation_speed_changed(GameSimulation.speed)


func _toggle_active_camera_mode() -> void:
	if active_camera_world == null or not is_instance_valid(active_camera_world) or not active_camera_world.has_method("toggle_camera_mode"):
		return
	var label := str(active_camera_world.call("toggle_camera_mode"))
	for button in simulation_camera_buttons:
		if is_instance_valid(button):
			button.text = label


func _on_simulation_clock_changed(day: int, hour: int, minute: int) -> void:
	for label in simulation_clock_labels:
		if is_instance_valid(label):
			label.text = "JOUR %d • %02d:%02d" % [day, hour, minute]


func _on_simulation_pause_changed(paused: bool) -> void:
	for button in simulation_pause_buttons:
		if is_instance_valid(button):
			button.text = "REPRENDRE" if paused else "PAUSE"


func _on_simulation_speed_changed(speed: float) -> void:
	for button in simulation_speed_buttons:
		if not is_instance_valid(button):
			continue
		var value := float(button.get_meta("simulation_speed", 1.0))
		button.text = ("✓ " if is_equal_approx(value, speed) else "") + str(int(value)) + "×"


func _on_simulation_day_advanced(day: int) -> void:
	if company_name.strip_edges().is_empty():
		return
	game_day = day
	_process_office_construction()
	_process_simulation_projects_weekly()
	_process_client_payments()
	_process_incoming_cases()
	_process_personal_construction_events()
	_process_monthly_company_finances()
	_charge_office_rent_if_due()
	if game_day % 7 == 0:
		_generate_periodic_incoming_case()
	if _process_deferred_story_events():
		_save_game()
		return
	_save_game()


func _process_simulation_projects_weekly() -> void:
	for index in range(projects.size()):
		var project: Dictionary = projects[index]
		if int(project.get("phase", 0)) >= PROJECT_PHASES.size():
			continue
		project["elapsed_days"] = int(project.get("elapsed_days", 0)) + 1
		if game_day % 7 != 0:
			projects[index] = project
			continue
		var equipment_cost := 0
		var assigned_equipment: Array = project.get("assigned_equipment", [])
		var broken_equipment: Array = project.get("broken_equipment", [])
		var wear: Dictionary = project.get("equipment_wear", {})
		for equipment_id in assigned_equipment:
			for equipment in EQUIPMENT:
				if str(equipment.get("id", "")) != str(equipment_id):
					continue
				equipment_cost += int(equipment.get("weekly_cost", 0))
				if not broken_equipment.has(equipment_id):
					equipment_cost += int(equipment.get("fuel_weekly", 0))
					var wear_value := mini(int(wear.get(str(equipment_id), 0)) + 8, 100)
					wear[str(equipment_id)] = wear_value
					var failure_chance := mini(2 + int(wear_value / 10), 12)
					if wear_value >= 100 or randi_range(1, 100) <= failure_chance:
						broken_equipment.append(equipment_id)
						_append_site_diary(project, game_day, "Panne matérielle", "Un équipement affecté au chantier est tombé en panne. Une intervention de maintenance est nécessaire.")
		var can_operate := cash_balance >= equipment_cost
		if equipment_cost > 0 and can_operate:
			cash_balance -= equipment_cost
			project["expenses"] = int(project.get("expenses", 0)) + equipment_cost
			var ledger: Array = project.get("operating_ledger", [])
			ledger.append({"day": game_day, "equipment": equipment_cost, "total": equipment_cost})
			project["operating_ledger"] = ledger
		var productivity_bonus := _calculate_productivity_bonus(project) if can_operate else 0
		project["phase_work_progress"] = int(project.get("phase_work_progress", 0)) + 7 + productivity_bonus
		project["equipment_wear"] = wear
		project["broken_equipment"] = broken_equipment
		var delay_days := maxi(int(project.get("elapsed_days", 0)) - int(project.get("planned_days", 120)), 0)
		var previous_penalty_weeks := int(int(project.get("penalty_paid_days", 0)) / 7)
		var current_penalty_weeks := int(delay_days / 7)
		var new_penalty_weeks := current_penalty_weeks - previous_penalty_weeks
		if new_penalty_weeks > 0:
			var cap := int(float(project.get("contract_amount", 0)) * 0.10)
			var paid := int(project.get("penalties_paid", 0))
			var penalty := mini(int(float(project.get("contract_amount", 0)) * 0.005) * new_penalty_weeks, maxi(cap - paid, 0))
			if penalty > 0:
				cash_balance -= penalty
				project["expenses"] = int(project.get("expenses", 0)) + penalty
				project["penalties_paid"] = paid + penalty
				reputation = maxi(reputation - 2 * new_penalty_weeks, 0)
			project["penalty_paid_days"] = current_penalty_weeks * 7
		var phase_index := int(project.get("phase", 0))
		var phase_name := str(PROJECT_PHASES[phase_index].get("name", "Travaux"))
		var work_note := "Production de la phase : " + str(int(project.get("phase_work_progress", 0))) + " / 28 jours productifs."
		work_note += " Équipe : " + str(project.get("assigned_staff", []).size()) + " salarié(s)."
		if not can_operate and equipment_cost > 0:
			work_note += " Activité ralentie : trésorerie insuffisante pour les engins et le carburant."
			project["operating_cost_arrears"] = int(project.get("operating_cost_arrears", 0)) + equipment_cost
		_append_site_diary(project, game_day, "Point hebdomadaire • " + phase_name, work_note)
		projects[index] = project


func _show_office_3d(focus_room_id: String = "") -> void:
	_clear_screen()
	var viewport_container := SubViewportContainer.new()
	viewport_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_container.stretch = true
	add_child(viewport_container)
	var sub_viewport := SubViewport.new()
	sub_viewport.size = Vector2i(1280, 720)
	sub_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(sub_viewport)
	var office := Node3D.new()
	office.set_script(preload("res://scripts/office_world.gd"))
	office.process_mode = Node.PROCESS_MODE_PAUSABLE
	active_camera_world = office
	office.connect("reception_case_received", Callable(self, "_on_office_reception_case_received"))
	office.call("set_company_name", company_name)
	office.call("set_player_appearance", player_appearance)
	office.call("set_tutorial_guide", tutorial_guide_gender)
	office.call("set_personal_assets", personal_assets)
	office.call("set_office_inventory", office_equipment)
	office.call("set_office_expansion_level", office_expansion_level)
	office.call("set_expansion_construction_status", office_expansion_under_construction, office_expansion_days_remaining)
	var active_staff: Array = []
	for staff_id in hired_candidates:
		var employee := _find_candidate(staff_id)
		if not employee.is_empty():
			active_staff.append({"name": str(employee.get("name", "Salarié")), "role": str(employee.get("role", "Collaborateur"))})
	office.call("set_hired_staff", active_staff)
	sub_viewport.add_child(office)
	if not focus_room_id.is_empty():
		office.call("set_department_focus", focus_room_id)
	if tutorial_active:
		office.call("set_tutorial_focus", tutorial_step)

	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(overlay)

	var hud_panel := Panel.new()
	hud_panel.position = Vector2(14, 14)
	hud_panel.size = Vector2(500, 104)
	var hud_style := StyleBoxFlat.new()
	hud_style.bg_color = Color("#111820")
	hud_style.bg_color.a = 0.92
	hud_style.border_color = Color("#F2A900")
	hud_style.set_border_width_all(2)
	hud_style.set_corner_radius_all(14)
	hud_panel.add_theme_stylebox_override("panel", hud_style)
	hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(hud_panel)

	var title := Label.new()
	title.text = company_name.to_upper() + " • SIÈGE SOCIAL"
	title.position = Vector2(30, 24)
	title.add_theme_font_size_override("font_size", 23)
	title.add_theme_color_override("font_color", Color("#FFC247"))
	title.add_theme_color_override("font_outline_color", Color("#111820"))
	title.add_theme_constant_override("outline_size", 2)
	overlay.add_child(title)

	var hint := Label.new()
	hint.text = "Trésorerie : " + _format_money(cash_balance) + "  •  Jour " + str(game_day) + "  •  Réputation " + str(reputation) + "/100"
	if office_expansion_under_construction:
		hint.text += "  •  Travaux du siège : " + str(office_expansion_days_remaining) + " j"
	hint.position = Vector2(30, 62)
	hint.add_theme_font_size_override("font_size", 16)
	hint.add_theme_color_override("font_color", Color("#FFFFFF"))
	overlay.add_child(hint)

	var back := Button.new()
	back.text = "SYNTHÈSE"
	back.position = Vector2(24, 132)
	back.custom_minimum_size = Vector2(150, 52)
	back.add_theme_font_size_override("font_size", 17)
	back.pressed.connect(_show_company_dashboard)
	overlay.add_child(back)

	_add_simulation_controls(overlay)
	_add_hq_navigation(overlay)
	_add_office_interact_button(overlay, office, hint)
	if tutorial_active:
		_add_tutorial_panel(overlay)
	var city_button := Button.new()
	city_button.text = "SORTIR EN VILLE"
	city_button.position = Vector2(24, 340)
	city_button.custom_minimum_size = Vector2(190, 52)
	city_button.add_theme_font_size_override("font_size", 17)
	city_button.pressed.connect(_show_city_3d)
	overlay.add_child(city_button)
	var fitout_button := Button.new()
	fitout_button.text = "ACHATS & AMÉNAGEMENT"
	fitout_button.position = Vector2(24, 402)
	fitout_button.custom_minimum_size = Vector2(230, 52)
	fitout_button.add_theme_font_size_override("font_size", 16)
	fitout_button.pressed.connect(_show_office_market)
	overlay.add_child(fitout_button)
	var guide_button := Button.new()
	guide_button.text = "GUIDE PERSONNEL"
	guide_button.position = Vector2(24, 464)
	guide_button.custom_minimum_size = Vector2(190, 52)
	guide_button.add_theme_font_size_override("font_size", 16)
	guide_button.pressed.connect(_reopen_tutorial)
	overlay.add_child(guide_button)



func _tutorial_step_data() -> Dictionary:
	var steps := [
		{"title":"Bienvenue au siège", "body":"Voici ton quartier général. Depuis cet espace, tu pilotes ton entreprise. Je suis ton conseiller : je t'explique les outils, mais chaque décision reste la tienne.", "objective":"Repère l'accueil, les bureaux et les accès de navigation.", "action":""},
		{"title":"1 • Maîtriser la trésorerie", "body":"La trésorerie paie les salaires, les achats, les intérêts et les dépenses de chantier. Un marché rentable peut malgré tout fragiliser l'entreprise si les encaissements arrivent trop tard.", "objective":"Consulte le solde, les dettes, les charges et les mouvements financiers.", "action":"finances"},
		{"title":"2 • Constituer ton équipe", "body":"Un recrutement engage l'entreprise sur la durée. Lis les CV, vérifie les compétences et compare les rémunérations avant de confirmer une embauche.", "objective":"Découvre les profils disponibles et les postes à pourvoir.", "action":"recruitment"},
		{"title":"3 • Décrocher un marché", "body":"Étudie le dossier, les délais, les contraintes techniques et les coûts. Ton prix doit couvrir les ressources, les risques et les frais de structure sans devenir irréaliste.", "objective":"Ouvre les opportunités et examine les appels d'offres.", "action":"tenders"},
		{"title":"4 • Organiser le chantier", "body":"Un chantier se pilote avec une équipe adaptée, des ressources disponibles et un calendrier cohérent. Les retards et les coûts d'exploitation affectent le résultat.", "objective":"Consulte tes projets, leurs phases et leurs ressources.", "action":"projects"},
		{"title":"5 • Livrer et encaisser", "body":"La production ne suffit pas : il faut achever les travaux, respecter les exigences du marché, faire certifier les prestations et suivre les paiements dus.", "objective":"Suis l'avancement des projets et leurs paiements.", "action":"projects"},
		{"title":"6 • Développer ton empire", "body":"Quand l'activité le permet, investis progressivement dans les bureaux, les équipements et les actifs utiles. Garde une réserve de trésorerie avant chaque expansion.", "objective":"Découvre les aménagements et les investissements disponibles.", "action":"office_market"}
	]
	return steps[clampi(tutorial_step, 0, steps.size() - 1)]

func _add_tutorial_panel(parent: Control) -> void:
	var data := _tutorial_step_data()
	var panel := PanelContainer.new()
	panel.name = "Interactive tutorial panel"
	panel.position = Vector2(875, 145)
	panel.size = Vector2(385, 505)
	panel.custom_minimum_size = Vector2(385, 505)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#151B22", 0.96)
	style.border_color = Color("#F2A900")
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	panel.add_child(content)

	var eyebrow := Label.new()
	eyebrow.text = "TON GUIDE PERSONNEL  •  ÉTAPE %d/7" % (tutorial_step + 1)
	eyebrow.add_theme_font_size_override("font_size", 13)
	eyebrow.add_theme_color_override("font_color", Color("#F2A900"))
	content.add_child(eyebrow)

	var heading := Label.new()
	heading.text = str(data["title"])
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.add_theme_font_size_override("font_size", 23)
	heading.add_theme_color_override("font_color", Color("#FFFFFF"))
	content.add_child(heading)

	var body := Label.new()
	body.text = str(data["body"])
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.y = 125
	body.add_theme_font_size_override("font_size", 16)
	body.add_theme_color_override("font_color", Color("#D7DEE5"))
	content.add_child(body)

	var objective_title := Label.new()
	objective_title.text = "À FAIRE"
	objective_title.add_theme_font_size_override("font_size", 13)
	objective_title.add_theme_color_override("font_color", Color("#F2A900"))
	content.add_child(objective_title)

	var objective := Label.new()
	objective.text = str(data["objective"])
	objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective.custom_minimum_size.y = 48
	objective.add_theme_font_size_override("font_size", 15)
	objective.add_theme_color_override("font_color", Color("#FFFFFF"))
	content.add_child(objective)

	var marker_button := Button.new()
	marker_button.text = "MONTRER LE REPÈRE 3D"
	marker_button.custom_minimum_size.y = 38
	marker_button.pressed.connect(_show_tutorial_marker)
	content.add_child(marker_button)

	var progress := ProgressBar.new()
	progress.min_value = 0
	progress.max_value = 7
	progress.value = tutorial_step + 1
	progress.show_percentage = false
	progress.custom_minimum_size.y = 8
	content.add_child(progress)

	if tutorial_step == 0:
		var start_button := Button.new()
		start_button.text = "COMMENCER LA VISITE"
		start_button.custom_minimum_size.y = 46
		start_button.pressed.connect(_advance_tutorial)
		content.add_child(start_button)
	else:
		var action_button := Button.new()
		action_button.text = "OUVRIR LA RUBRIQUE"
		action_button.custom_minimum_size.y = 46
		action_button.pressed.connect(_open_tutorial_action)
		content.add_child(action_button)
		var next_button := Button.new()
		next_button.text = "ÉTAPE TERMINÉE • CONTINUER"
		next_button.custom_minimum_size.y = 42
		next_button.pressed.connect(_advance_tutorial)
		content.add_child(next_button)

	var skip_button := Button.new()
	skip_button.text = "Masquer le tutoriel"
	skip_button.flat = true
	skip_button.custom_minimum_size.y = 30
	skip_button.pressed.connect(_skip_tutorial)
	content.add_child(skip_button)

func _show_tutorial_marker() -> void:
	if active_camera_world != null and is_instance_valid(active_camera_world):
		active_camera_world.call("set_tutorial_focus", tutorial_step)


func _open_tutorial_action() -> void:
	var action := str(_tutorial_step_data().get("action", ""))
	match action:
		"finances":
			_show_finances()
		"recruitment":
			_show_recruitment()
		"tenders":
			_show_tenders()
		"projects":
			_show_projects()
		"office_market":
			_show_office_market()

func _advance_tutorial() -> void:
	tutorial_step += 1
	if tutorial_step >= 7:
		tutorial_active = false
	_save_game()
	_show_office_3d()

func _skip_tutorial() -> void:
	tutorial_active = false
	_save_game()
	_show_office_3d()

func _reopen_tutorial() -> void:
	if tutorial_step >= 7:
		tutorial_step = 0
	tutorial_active = true
	_save_game()
	_show_office_3d()

func _show_city_3d() -> void:
	_clear_screen()
	var viewport_container := SubViewportContainer.new()
	viewport_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_container.stretch = true
	add_child(viewport_container)
	var sub_viewport := SubViewport.new()
	sub_viewport.size = Vector2i(1280, 720)
	sub_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(sub_viewport)
	var city := Node3D.new()
	city.set_script(preload("res://scripts/city_world.gd"))
	city.process_mode = Node.PROCESS_MODE_PAUSABLE
	var owns_car := false
	for asset in personal_assets:
		if str(asset.get("id", "")) == "used_car":
			owns_car = true
	city.call("set_personal_state", personal_cash_balance, owns_car)
	city.call("set_player_appearance", player_appearance)
	city.call("set_socialized_contacts", city_social_contacts)
	city.connect("economy_action_requested", Callable(self, "_apply_city_purchase"))
	city.connect("social_interaction_requested", Callable(self, "_apply_city_social"))
	current_city_node = city
	active_camera_world = city
	sub_viewport.add_child(city)

	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(overlay)
	_add_simulation_controls(overlay)
	var hud := Panel.new()
	hud.position = Vector2(14, 14)
	hud.size = Vector2(540, 92)
	var hud_style := StyleBoxFlat.new()
	hud_style.bg_color = Color("#111820")
	hud_style.bg_color.a = 0.93
	hud_style.border_color = Color("#F2A900")
	hud_style.set_border_width_all(2)
	hud_style.set_corner_radius_all(14)
	hud.add_theme_stylebox_override("panel", hud_style)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(hud)
	var title := Label.new()
	title.text = "KANDORA • VIE URBAINE"
	title.position = Vector2(30, 23)
	title.add_theme_font_size_override("font_size", 23)
	title.add_theme_color_override("font_color", Color("#FFC247"))
	overlay.add_child(title)
	var balance_label := Label.new()
	balance_label.name = "CityBalance"
	balance_label.text = "Compte personnel : " + _format_money(personal_cash_balance) + "  •  Déplacement automatique"
	balance_label.position = Vector2(30, 56)
	balance_label.add_theme_font_size_override("font_size", 16)
	balance_label.add_theme_color_override("font_color", Color.WHITE)
	overlay.add_child(balance_label)

	var back := Button.new()
	back.text = "← RETOUR AU SIÈGE"
	back.position = Vector2(24, 122)
	back.custom_minimum_size = Vector2(210, 50)
	back.add_theme_font_size_override("font_size", 16)
	back.pressed.connect(_show_dashboard)
	overlay.add_child(back)

	var dialogue := PanelContainer.new()
	dialogue.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	dialogue.anchor_left = 0.30
	dialogue.anchor_right = 0.98
	dialogue.anchor_top = 1.0
	dialogue.anchor_bottom = 1.0
	dialogue.offset_top = -180
	dialogue.offset_bottom = -104
	dialogue.add_theme_stylebox_override("panel", _dialogue_panel_style())
	dialogue.visible = false
	overlay.add_child(dialogue)
	var dialogue_col := VBoxContainer.new()
	dialogue.add_child(dialogue_col)
	var speech := Label.new()
	speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	speech.add_theme_font_size_override("font_size", 16)
	speech.add_theme_color_override("font_color", TEXT_MAIN)
	dialogue_col.add_child(speech)
	var close := Button.new()
	close.text = "FERMER"
	close.custom_minimum_size = Vector2(0, 36)
	close.pressed.connect(func(): dialogue.visible = false)
	dialogue_col.add_child(close)

	var interact := Button.new()
	interact.text = "INTERAGIR"
	interact.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	interact.anchor_left = 1.0
	interact.anchor_right = 1.0
	interact.anchor_top = 1.0
	interact.anchor_bottom = 1.0
	interact.offset_left = -220
	interact.offset_top = -92
	interact.offset_right = -24
	interact.offset_bottom = -24
	interact.add_theme_font_size_override("font_size", 18)
	interact.pressed.connect(func():
		speech.text = str(city.call("interact"))
		dialogue.visible = true
	)
	overlay.add_child(interact)



func _apply_city_social(contact_name: String) -> void:
	if city_social_contacts.has(contact_name):
		return
	city_social_contacts.append(contact_name)
	relationships["colleague"] = clampi(int(relationships.get("colleague", 0)) + 1, -100, 100)
	narrative_effects["network"] = int(narrative_effects.get("network", 0)) + 1
	reputation = clampi(reputation + 1, 0, 100)
	relationship_notes["colleague"] = "Dernière rencontre en ville : " + contact_name + ". Le réseau professionnel s'élargit."
	_save_game()

func _apply_city_purchase(action_id: String, amount: int) -> void:
	var success := personal_cash_balance >= amount
	if success:
		personal_cash_balance -= amount
		if action_id == "used_car":
			var already_owned := false
			for asset in personal_assets:
				if str(asset.get("id", "")) == "used_car":
					already_owned = true
			if already_owned:
				success = false
				personal_cash_balance += amount
			else:
				personal_assets.append({"id":"used_car","name":"Voiture d'occasion fiable","kind":"Véhicule","price":amount,"status":"Possédé","purchase_day":game_day})
		if success:
			if action_id == "grocery":
				personal_inventory["provisions"] = int(personal_inventory.get("provisions", 0)) + 1
			var purchase_name := "Voiture d'occasion" if action_id == "used_car" else ("Provisions - Épicerie du Centre" if action_id == "grocery" else "Café Kandora")
			personal_asset_ledger.append({"day":game_day,"type":"personal_purchase","amount":amount,"item":purchase_name})
			_save_game()
	if current_city_node != null:
		current_city_node.call("confirm_purchase", action_id, success, personal_cash_balance)
	if not success:
		var dialog := AcceptDialog.new()
		dialog.title = "Compte personnel insuffisant"
		dialog.dialog_text = "Il te faut " + _format_money(amount) + " sur ton compte personnel. La trésorerie de l'entreprise n'est pas utilisée."
		add_child(dialog)
		dialog.popup_centered()
	else:
		for child in get_children():
			if child is Control:
				var balance := child.find_child("CityBalance", true, false)
				if balance is Label:
					balance.text = "Compte personnel : " + _format_money(personal_cash_balance) + "  •  Achat confirmé"


func _show_active_site_3d() -> void:
	current_site_project_index = -1
	for i in range(projects.size()):
		if int(projects[i].get("phase", 0)) < PROJECT_PHASES.size():
			current_site_project_index = i
			break
	_show_site_3d()


func _show_site_3d() -> void:
	if current_site_project_index < 0 or current_site_project_index >= projects.size():
		current_site_project_index = -1
	_clear_screen()
	var viewport_container := SubViewportContainer.new()
	viewport_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_container.stretch = true
	add_child(viewport_container)
	var sub_viewport := SubViewport.new()
	sub_viewport.size = Vector2i(1280, 720)
	sub_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(sub_viewport)
	var site := Node3D.new()
	site.set_script(preload("res://scripts/site_world.gd"))
	site.process_mode = Node.PROCESS_MODE_PAUSABLE
	site.connect("decision_selected", Callable(self, "_apply_site_decision"))
	site.connect("delivery_visualized", Callable(self, "_on_site_delivery_visualized"))
	current_site_node = site
	active_camera_world = site
	site.call("set_inventory_snapshot", int(inventory.get("cement", 0)))
	sub_viewport.add_child(site)
	if current_site_project_index >= 0 and current_site_project_index < projects.size():
		var displayed_project: Dictionary = projects[current_site_project_index]
		var displayed_phase := int(displayed_project.get("phase", 0))
		var displayed_progress := 100 if displayed_phase >= PROJECT_PHASES.size() else mini(displayed_phase * 25 + int(round(float(mini(int(displayed_project.get("phase_work_progress", 0)), 28)) / 28.0 * 25.0)), 99)
		var site_crew_names: Array[String] = []
		for staff_id in displayed_project.get("assigned_staff", []):
			for candidate in CANDIDATES:
				if str(candidate.get("id", "")) == str(staff_id):
					site_crew_names.append(str(candidate.get("name", "Salarié")))
					break
		var site_equipment_names: Array[String] = []
		for equipment_id in displayed_project.get("assigned_equipment", []):
			for equipment in EQUIPMENT:
				if str(equipment.get("id", "")) == str(equipment_id):
					site_equipment_names.append(str(equipment.get("name", equipment_id)))
					break
		site.call("set_project_snapshot", str(displayed_project.get("title", "Chantier")), displayed_phase, displayed_progress, int(displayed_project.get("contract_amount", 0)), str(displayed_project.get("client", "Client")), int(displayed_project.get("revenue_received", 0)), int(displayed_project.get("revenue_certified", displayed_project.get("revenue_received", 0))), site_crew_names, site_equipment_names)

	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(overlay)
	_add_simulation_controls(overlay)

	var hud_panel := Panel.new()
	hud_panel.position = Vector2(14, 14)
	hud_panel.size = Vector2(520, 104)
	var hud_style := StyleBoxFlat.new()
	hud_style.bg_color = Color("#111820")
	hud_style.bg_color.a = 0.92
	hud_style.border_color = Color("#F2A900")
	hud_style.set_border_width_all(2)
	hud_style.set_corner_radius_all(14)
	hud_panel.add_theme_stylebox_override("panel", hud_style)
	hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(hud_panel)

	var title := Label.new()
	title.text = "CHANTIER • KANDORA"
	title.position = Vector2(30, 24)
	title.add_theme_font_size_override("font_size", 23)
	title.add_theme_color_override("font_color", Color("#FFC247"))
	title.add_theme_color_override("font_outline_color", Color("#111820"))
	title.add_theme_constant_override("outline_size", 2)
	overlay.add_child(title)

	var hint := Label.new()
	hint.text = "Déplacement • INTERAGIR : inspecter, discuter, contrôler."
	hint.position = Vector2(30, 62)
	hint.add_theme_font_size_override("font_size", 16)
	hint.add_theme_color_override("font_color", Color("#FFFFFF"))
	overlay.add_child(hint)

	var back := Button.new()
	back.text = "← RETOUR"
	back.position = Vector2(24, 132)
	back.custom_minimum_size = Vector2(150, 52)
	back.add_theme_font_size_override("font_size", 17)
	back.pressed.connect(_show_dashboard)
	overlay.add_child(back)

	_add_site_interact_button(overlay, site, hint)


func _apply_site_decision(choice_id: String) -> void:
	var project_index := current_site_project_index
	if project_index < 0 or project_index >= projects.size() or int(projects[project_index].get("phase", 0)) >= PROJECT_PHASES.size():
		project_index = -1
		for i in range(projects.size()):
			var candidate_project: Dictionary = projects[i]
			if str(candidate_project.get("status", "")) == "En cours" and int(candidate_project.get("phase", 0)) < PROJECT_PHASES.size():
				project_index = i
				break
	if project_index < 0:
		current_site_node.call("set_decision_feedback", "Aucun marche actif associe a ce chantier. Decroche un marche pour appliquer cette decision.")
		return
	var active_project: Dictionary = projects[project_index]
	match choice_id:
		"reinforce_team":
			var reinforcement_cost := 150000
			if cash_balance < reinforcement_cost:
				current_site_node.call("set_decision_feedback", "Tresorerie insuffisante : 150 k requis. Aucun changement enregistre.")
				return
			cash_balance -= reinforcement_cost
			active_project["expenses"] = int(active_project.get("expenses", 0)) + reinforcement_cost
			active_project["phase_work_progress"] = int(active_project.get("phase_work_progress", 0)) + 7
			var ledger: Array = active_project.get("operating_ledger", [])
			ledger.append({"day": game_day, "payroll": reinforcement_cost, "equipment": 0, "fuel": 0, "total": reinforcement_cost, "event": "Renfort exceptionnel de l equipe"})
			active_project["operating_ledger"] = ledger
			reputation = mini(reputation + 1, 100)
			projects[project_index] = active_project
			_save_game()
			current_site_node.call("set_decision_feedback", "Decision appliquee : 150 k debites, 7 points de progression ajoutes et renfort inscrit dans les charges.")
		"order_cement":
			var cement_order_cost := 110000
			if cash_balance < cement_order_cost:
				current_site_node.call("set_decision_feedback", "Tresorerie insuffisante : 110 k requis. Aucun changement enregistre.")
				return
			cash_balance -= cement_order_cost
			inventory["cement"] = int(inventory.get("cement", 0)) + 20
			inventory_value["cement"] = int(inventory_value.get("cement", 0)) + cement_order_cost
			current_site_node.call("set_inventory_snapshot", int(inventory.get("cement", 0)))
			purchase_ledger.append({"day": game_day, "material": "Ciment", "quantity": 20, "unit": "sac", "unit_price": 5500, "total": cement_order_cost, "supplier": "Kandora Materiaux", "event": "Commande urgente depuis le chantier"})
			_save_game()
			current_site_node.call("set_decision_feedback", "Commande enregistree : 110 k debites et 20 sacs ajoutes au stock. Livraison physique a organiser.")
		"reorganize":
			active_project["phase_work_progress"] = int(active_project.get("phase_work_progress", 0)) + 3
			active_project["schedule_adjustments"] = int(active_project.get("schedule_adjustments", 0)) + 1
			projects[project_index] = active_project
			_save_game()
			current_site_node.call("set_decision_feedback", "Planning reorganise : 3 points de progression ajoutes sans cout supplementaire.")
		_:
			current_site_node.call("set_decision_feedback", "Decision inconnue. Aucune modification appliquee.")

func _on_site_delivery_visualized(cement_count: int) -> void:
	if current_site_node != null and is_instance_valid(current_site_node):
		current_site_node.call("set_decision_feedback", "Déchargement terminé : " + str(cement_count) + " sacs représentés dans la zone de stockage. Le stock comptable reste inchangé.")
	
func _add_site_interact_button(parent: Control, site: Node3D, hint: Label) -> void:
	var dialogue_panel := PanelContainer.new()
	dialogue_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	dialogue_panel.anchor_left = 0.25
	dialogue_panel.anchor_right = 0.98
	dialogue_panel.anchor_top = 1.0
	dialogue_panel.anchor_bottom = 1.0
	dialogue_panel.offset_top = -330
	dialogue_panel.offset_bottom = -22
	dialogue_panel.add_theme_stylebox_override("panel", _dialogue_panel_style())
	dialogue_panel.visible = false
	dialogue_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(dialogue_panel)

	var dialogue_column := VBoxContainer.new()
	dialogue_column.add_theme_constant_override("separation", 8)
	dialogue_panel.add_child(dialogue_column)
	var speaker := Label.new()
	speaker.text = "INTERACTION"
	speaker.add_theme_font_size_override("font_size", 15)
	speaker.add_theme_color_override("font_color", ACCENT)
	dialogue_column.add_child(speaker)
	var speech := Label.new()
	speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	speech.custom_minimum_size = Vector2(0, 82)
	speech.add_theme_font_size_override("font_size", 16)
	speech.add_theme_color_override("font_color", TEXT_MAIN)
	dialogue_column.add_child(speech)
	var choices_box := VBoxContainer.new()
	choices_box.add_theme_constant_override("separation", 6)
	dialogue_column.add_child(choices_box)
	var next_button := Button.new()
	next_button.text = "CONTINUER  ›"
	next_button.custom_minimum_size = Vector2(0, 42)
	next_button.add_theme_font_size_override("font_size", 15)
	dialogue_column.add_child(next_button)

	var interact_button := Button.new()
	interact_button.text = "INTERAGIR"
	interact_button.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	interact_button.anchor_left = 1.0
	interact_button.anchor_right = 1.0
	interact_button.anchor_top = 1.0
	interact_button.anchor_bottom = 1.0
	interact_button.offset_left = -220
	interact_button.offset_top = -92
	interact_button.offset_right = -24
	interact_button.offset_bottom = -24
	interact_button.add_theme_font_size_override("font_size", 18)
	interact_button.add_theme_color_override("font_color", BG)
	var button_style := StyleBoxFlat.new()
	button_style.bg_color = ACCENT
	button_style.set_corner_radius_all(12)
	interact_button.add_theme_stylebox_override("normal", button_style)
	parent.add_child(interact_button)

	var dialogue_active := false
	var advance := func() -> void:
		var message := str(site.call("interact"))
		if message == "__DIALOGUE_END__":
			dialogue_panel.visible = false
			dialogue_active = false
			interact_button.visible = true
			next_button.visible = true
			for child in choices_box.get_children():
				child.queue_free()
			hint.text = "Tu peux reprendre tes déplacements."
			return
		if message.is_empty():
			return
		dialogue_panel.visible = true
		dialogue_active = true
		interact_button.visible = false
		speech.text = message
		speaker.text = str(site.get("dialogue_speaker")).to_upper()
		next_button.text = "CONTINUER  ›"
		for child in choices_box.get_children():
			child.queue_free()
		var options: Array = site.call("get_available_choices")
		for option in options:
			var choice_button := Button.new()
			var selected_choice_id := str(option.get("id", ""))
			choice_button.text = str(option.get("label", "Choisir"))
			choice_button.custom_minimum_size = Vector2(0, 42)
			choice_button.add_theme_font_size_override("font_size", 14)
			choices_box.add_child(choice_button)
			choice_button.pressed.connect(func():
				var result := str(site.call("choose_dialogue_option", selected_choice_id))
				speech.text = result
				speaker.text = "DÉCISION DU DIRECTEUR"
				for choice_child in choices_box.get_children():
					choice_child.queue_free()
				next_button.visible = true
			)
		next_button.visible = options.is_empty()
		hint.text = "Choisis une décision ou lis la suite de l echange."
	interact_button.pressed.connect(func():
		if dialogue_active:
			return
		advance.call()
	)
	next_button.pressed.connect(advance)

func _dialogue_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#171A20")
	style.bg_color.a = 0.97
	style.border_color = ACCENT
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 12
	style.content_margin_bottom = 10
	return style


func _add_hq_navigation(parent: Control) -> void:
	var nav_panel := PanelContainer.new()
	nav_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	nav_panel.anchor_left = 0.015
	nav_panel.anchor_right = 0.285
	nav_panel.offset_top = 132
	nav_panel.offset_bottom = 326
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#111820")
	panel_style.bg_color.a = 0.92
	panel_style.border_color = Color("#697887")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(14)
	panel_style.content_margin_left = 8
	panel_style.content_margin_right = 8
	panel_style.content_margin_top = 8
	panel_style.content_margin_bottom = 8
	nav_panel.add_theme_stylebox_override("panel", panel_style)
	parent.add_child(nav_panel)

	var nav := GridContainer.new()
	nav.columns = 2
	nav.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav.add_theme_constant_override("h_separation", 8)
	nav.add_theme_constant_override("v_separation", 7)
	nav_panel.add_child(nav)
	var entries: Array[Dictionary] = [
		{"label": "ÉQUIPE", "action": _show_recruitment},
		{"label": "MARCHÉS", "action": _show_tenders},
		{"label": "CHANTIERS", "action": _show_projects},
		{"label": "STOCK", "action": _show_suppliers},
		{"label": "FINANCES", "action": _show_finances},
		{"label": "SAUVEGARDER", "action": _save_and_confirm},
	]
	for entry in entries:
		var button := Button.new()
		button.text = str(entry["label"])
		button.custom_minimum_size = Vector2(0, 48)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 15)
		button.add_theme_color_override("font_color", TEXT_MAIN)
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color("#222832")
		normal.bg_color.a = 0.96
		normal.border_color = Color("#697887")
		normal.set_border_width_all(1)
		normal.set_corner_radius_all(10)
		button.add_theme_stylebox_override("normal", normal)
		var hover := normal.duplicate()
		hover.bg_color = Color("#343D49")
		button.add_theme_stylebox_override("hover", hover)
		var action: Callable = entry["action"]
		button.pressed.connect(action)
		nav.add_child(button)


func _add_office_interact_button(parent: Control, office: Node3D, hint: Label) -> void:
	var dialogue_panel := PanelContainer.new()
	dialogue_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	dialogue_panel.anchor_left = 0.30
	dialogue_panel.anchor_right = 0.98
	dialogue_panel.anchor_top = 1.0
	dialogue_panel.anchor_bottom = 1.0
	dialogue_panel.offset_top = -235
	dialogue_panel.offset_bottom = -108
	dialogue_panel.add_theme_stylebox_override("panel", _dialogue_panel_style())
	dialogue_panel.visible = false
	dialogue_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(dialogue_panel)

	var dialogue_column := VBoxContainer.new()
	dialogue_column.add_theme_constant_override("separation", 8)
	dialogue_panel.add_child(dialogue_column)
	var speaker := Label.new()
	speaker.text = "ÉCHANGE AU SIÈGE"
	speaker.add_theme_font_size_override("font_size", 15)
	speaker.add_theme_color_override("font_color", ACCENT)
	dialogue_column.add_child(speaker)
	var speech := Label.new()
	speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	speech.custom_minimum_size = Vector2(0, 62)
	speech.add_theme_font_size_override("font_size", 17)
	speech.add_theme_color_override("font_color", TEXT_MAIN)
	dialogue_column.add_child(speech)
	var close_button := Button.new()
	close_button.text = "FERMER"
	close_button.custom_minimum_size = Vector2(0, 38)
	close_button.add_theme_font_size_override("font_size", 14)
	dialogue_column.add_child(close_button)

	var button := Button.new()
	button.text = "INTERAGIR"
	button.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = -220
	button.offset_top = -92
	button.offset_right = -24
	button.offset_bottom = -24
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", Color("#171A20"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#F2A900")
	style.set_corner_radius_all(12)
	button.add_theme_stylebox_override("normal", style)
	button.pressed.connect(func():
		var message: String = str(office.call("interact"))
		if message.is_empty():
			return
		speech.text = message
		speaker.text = "ÉCHANGE AU SIÈGE"
		dialogue_panel.visible = true
		button.visible = false
		hint.text = "Dialogue affiché à l’écran. Ferme la fenêtre pour reprendre."
	)
	close_button.pressed.connect(func():
		dialogue_panel.visible = false
		button.visible = true
		hint.text = "Tu peux reprendre tes déplacements."
	)
	parent.add_child(button)

func _show_bank() -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "BANQUE • FINANCEMENT DE L’ENTREPRISE", 13, ACCENT)
	_add_label(layout, "Espace bancaire", 28)
	_add_label(layout, "Trésorerie : " + _format_money(cash_balance) + " • Dette : " + _format_money(debt), 16)
	_add_label(layout, "Salaires en attente : " + _format_money(salary_arrears) + " • Prochaine charge d’intérêts estimée : " + _format_money(int(round(float(debt) * bank_interest_rate))), 13, TEXT_MUTED)
	_add_label(layout, "La banque finance les entreprises selon leur capacité de remboursement. Un prêt augmente la trésorerie et crée une dette avec intérêts.", 13, TEXT_MUTED)
	_add_label(layout, "OFFRES DE CRÉDIT", 14, ACCENT)
	for amount in [500000, 1000000, 2500000, 5000000]:
		var requested := int(amount)
		var interest := int(round(float(requested) * bank_interest_rate))
		_add_button(layout, "EMPRUNTER " + _format_money(requested) + " • intérêts sur 30 jours " + _format_money(interest), Callable(self, "_request_bank_loan").bind(requested))
	_add_label(layout, "Taux : 2 % composés par période complète de 30 jours. Les intérêts sont automatiquement ajoutés au capital restant dû.", 12, TEXT_MUTED)
	if debt > 0:
		_add_label(layout, "REMBOURSER LE PRÊT", 14, ACCENT)
		_add_button(layout, "REMBOURSER 10 % DE LA DETTE", _repay_bank_ten_percent)
	_add_label(layout, "HISTORIQUE BANCAIRE", 14, ACCENT)
	if bank_loan_ledger.is_empty():
		_add_label(layout, "Aucune opération bancaire.", 12, TEXT_MUTED)
	else:
		for entry in bank_loan_ledger:
			_add_label(layout, "Jour " + str(entry.get("day", 0)) + " • " + str(entry.get("type", "Opération")) + " • " + _format_money(int(entry.get("amount", 0))), 12)
	_add_button(layout, "RETOUR AU SIÈGE", _show_dashboard, true)


func _request_bank_loan(amount: int) -> void:
	if amount <= 0:
		return
	var protected_reserve := maxi((_calculate_payroll() + ceo_monthly_salary) * 2, 500000)
	var projected_cash := cash_balance + amount
	var monthly_interest := int(round(float(debt + amount) * bank_interest_rate))
	var four_week_burn := _estimate_four_week_operating_cost()
	if projected_cash < protected_reserve or projected_cash - four_week_burn < monthly_interest:
		_show_bank()
		_show_validation_error("Le crédit demandé ferait passer la trésorerie sous la réserve de sécurité ou rendrait les échéances trop lourdes.")
		return
	cash_balance += amount
	debt += amount
	loan_amount += amount
	bank_loan_ledger.append({"day":game_day,"type":"Prêt accordé","amount":amount,"debt":debt})
	_save_game()
	_show_bank()


func _repay_bank_ten_percent() -> void:
	var amount := mini(debt, maxi(int(round(float(debt) * 0.1)), 1000))
	if amount <= 0 or cash_balance < amount:
		_show_bank()
		return
	cash_balance -= amount
	debt -= amount
	loan_repaid += amount
	loan_repayment_ledger.append({"day":game_day,"amount":amount})
	bank_loan_ledger.append({"day":game_day,"type":"Remboursement","amount":amount,"debt":debt})
	_save_game()
	_show_bank()


func _show_finances() -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "DIRECTION • FINANCES", 13, ACCENT)
	_add_label(layout, "Situation financière", 28)
	var total_contracts := 0
	var total_received := 0
	var total_expenses := 0
	var total_penalties := 0
	var completed_projects := 0
	for project in projects:
		total_contracts += int(project.get("contract_amount", 0))
		total_received += int(project.get("revenue_received", 0))
		total_expenses += int(project.get("expenses", 0))
		total_penalties += int(project.get("penalties_paid", 0))
		if int(project.get("phase", 0)) >= PROJECT_PHASES.size():
			completed_projects += 1
	var stock_value := 0
	for material_id in inventory_value:
		stock_value += int(inventory_value[material_id])
	var receivables := _total_client_receivables()
	var overdue_receivables := _total_overdue_client_receivables()
	_add_label(layout, "TRÉSORERIE ET ACTIFS", 13, ACCENT)
	_add_label(layout, "Trésorerie disponible : " + _format_money(cash_balance), 20, ACCENT)
	_add_label(layout, "Valeur du stock restant : " + _format_money(stock_value), 15)
	_add_label(layout, "Créances clients en attente : " + _format_money(receivables), 15)
	_add_label(layout, "Dont échues / en retard : " + _format_money(overdue_receivables), 14, Color("#FF9B83") if overdue_receivables > 0 else TEXT_MUTED)
	_add_label(layout, "Dont retenues de garantie : " + _format_money(_total_pending_guarantees()), 14, TEXT_MUTED)
	_add_label(layout, "Créances en litige : " + _format_money(_total_disputed_client_receivables()), 14, Color("#FF9B83") if _total_disputed_client_receivables() > 0 else TEXT_MUTED)
	_add_label(layout, "Dette bancaire : " + _format_money(debt), 15)
	_add_label(layout, "Position nette simplifiée (trésorerie + stock - dette) : " + _format_money(cash_balance + stock_value - debt), 14, TEXT_MUTED)
	var four_week_burn := _estimate_four_week_operating_cost()
	_add_label(layout, "REMBOURSEMENT DU PRÊT", 13, ACCENT)
	_add_label(layout, "Capital déjà remboursé : " + _format_money(loan_repaid), 14)
	if debt > 0:
		_add_label(layout, "Choisis un remboursement de capital. Il sera débité immédiatement, sans frais ni intérêt dans cette version.", 12, TEXT_MUTED)
		var repayment_input := SpinBox.new()
		repayment_input.min_value = 1
		repayment_input.max_value = mini(debt, maxi(cash_balance, 1))
		repayment_input.value = mini(debt, maxi(int(cash_balance * 0.1), 1))
		repayment_input.step = 1000
		repayment_input.custom_minimum_size.y = 48
		layout.add_child(repayment_input)
		_add_button(layout, "REMBOURSER LE CAPITAL", Callable(self, "_repay_loan").bind(repayment_input))
	else:
		_add_label(layout, "Aucun capital bancaire restant à rembourser.", 14, Color("#79C99A"))
	_add_label(layout, "HISTORIQUE DES REMBOURSEMENTS", 13, ACCENT)
	if loan_repayment_ledger.is_empty():
		_add_label(layout, "Aucun remboursement effectué.", 12, TEXT_MUTED)
	else:
		for entry in loan_repayment_ledger:
			_add_label(layout, "Jour " + str(entry.get("day", 0)) + " • " + _format_money(int(entry.get("amount", 0))), 12, TEXT_MUTED)
	var has_active_project := false
	for project in projects:
		if int(project.get("phase", 0)) < PROJECT_PHASES.size():
			has_active_project = true
			break
	if not has_active_project:
		_add_label(layout, "Le calendrier avance automatiquement en temps continu. Utilise les commandes PAUSE, ×1, ×2 et ×4 depuis les environnements 3D pour gérer le rythme.", 12, TEXT_MUTED)
	_add_label(layout, "TRÉSORERIE MULTI-CHANTIERS", 13, ACCENT)
	_add_label(layout, "Charges d’exploitation estimées sur 4 semaines (salaires, loyers et carburant) : " + _format_money(four_week_burn), 14)
	_add_label(layout, "Trésorerie après ces charges estimées : " + _format_money(cash_balance - four_week_burn), 16, Color("#79C99A") if cash_balance >= four_week_burn else Color("#FF9B83"))
	_add_label(layout, "Cette projection additionne les charges hebdomadaires de tous les chantiers actifs. Elle n’inclut pas les achats de matériaux, réparations, logistique ni nouveaux imprévus.", 12, TEXT_MUTED)
	_add_label(layout, "ACTIVITÉ DES CHANTIERS", 13, ACCENT)
	_add_label(layout, "Valeur totale des marchés : " + _format_money(total_contracts), 16)
	_add_label(layout, "Encaissements reçus : " + _format_money(total_received), 16)
	_add_label(layout, "Dépenses engagées : " + _format_money(total_expenses), 16)
	_add_label(layout, "Pénalités incluses dans les dépenses : " + _format_money(total_penalties), 13, TEXT_MUTED)
	_add_label(layout, "Chantiers : " + str(projects.size()) + " • Réceptionnés : " + str(completed_projects), 14)
	_add_label(layout, "Écart marchés - dépenses : " + _format_money(total_contracts - total_expenses), 19, ACCENT)
	_add_label(layout, "Indicateur prévisionnel simplifié : il compare la valeur contractuelle des marchés aux dépenses déjà engagées. Ce n’est pas un bénéfice comptable définitif ; les créances ne sont pas encore encaissées et les charges futures restent à payer.", 12, TEXT_MUTED)
	_add_label(layout, "Les achats encore présents en stock sont comptés comme actifs, pas comme dépenses consommées.", 12, TEXT_MUTED)
	_add_button(layout, "RETOUR AU SIÈGE", _show_dashboard, true)





func _process_personal_construction_events() -> void:
	for index in range(personal_assets.size()):
		var asset: Dictionary = personal_assets[index]
		if str(asset.get("status", "")) == "En construction" and int(asset.get("delivery_day", 999999)) <= game_day:
			asset["status"] = "Livré"
			asset["delivered_day"] = game_day
			personal_assets[index] = asset
			last_choice_summary = "TA MAISON EST LIVRÉE : " + str(asset.get("name", "Maison")) + ". Un nouveau chapitre de ta vie commence."
			choice_history.append({"stage":"personal_asset_delivery","asset":str(asset.get("id","")),"day":game_day})
			_save_game()

func _business_realized_profit() -> int:
	var total := 0
	for project in projects:
		total += int(project.get("revenue_received", 0)) - int(project.get("expenses", 0))
	return total

func _personal_asset_catalog() -> Array:
	return [
		{"id":"used_car","name":"Voiture d'occasion fiable","kind":"Véhicule","price":3500000,"description":"Une première voiture personnelle pour gagner en mobilité."},
		{"id":"new_car","name":"Berline neuve","kind":"Véhicule","price":9500000,"description":"Un véhicule confortable, symbole d'une activité qui progresse."},
		{"id":"urban_land","name":"Terrain résidentiel","kind":"Terrain","price":8000000,"description":"Une parcelle pour préparer ton futur logement."},
		{"id":"starter_house","name":"Maison familiale","kind":"Immobilier","price":28000000,"description":"Une maison déjà construite, prête à devenir ton foyer."},
		{"id":"build_house","name":"Construction d'une maison","kind":"Construction","price":22000000,"description":"Un projet personnel de construction sur ton terrain. Le bien sera ajouté à ton patrimoine à la livraison."}
	]

func _personal_distributable_profit() -> int:
	return maxi(_business_realized_profit() - personal_distribution_total, 0)


func _safe_dividend_amount() -> int:
	var available_profit := _personal_distributable_profit()
	var protected_reserve := maxi(_calculate_payroll() * 2, 1000000)
	var cash_after_debt := maxi(cash_balance - debt - protected_reserve, 0)
	return mini(int(floor(float(available_profit) * 0.25)), cash_after_debt)


func _distribute_personal_dividend() -> void:
	var amount := _safe_dividend_amount()
	if amount <= 0:
		_show_personal_assets()
		return
	cash_balance -= amount
	personal_cash_balance += amount
	personal_distribution_total += amount
	personal_asset_ledger.append({"day":game_day,"type":"dividend","amount":amount,"source":"bénéfices encaissés"})
	last_choice_summary = "DIVIDENDE : " + _format_money(amount) + " transférés de l'entreprise vers ton compte personnel."
	_save_game()
	_show_personal_assets()


func _show_personal_assets() -> void:
	_clear_screen()
	var layout := _make_layout()
	var profit := _business_realized_profit()
	var dividend := _safe_dividend_amount()
	_add_label(layout, "VIE PERSONNELLE • PATRIMOINE", 13, ACCENT)
	_add_label(layout, "Ce que tu construis pour toi", 28)
	_add_label(layout, "Les bénéfices encaissés peuvent être distribués comme dividendes. L'argent personnel est séparé de la trésorerie de l'entreprise.", 14, TEXT_MUTED)
	_add_label(layout, "Compte personnel : " + _format_money(personal_cash_balance), 22, ACCENT)
	_add_label(layout, "Réserves personnelles : provisions × " + str(int(personal_inventory.get("provisions", 0))), 15)
	_add_label(layout, "Trésorerie entreprise : " + _format_money(cash_balance), 16)
	_add_label(layout, "Dette bancaire : " + _format_money(debt), 14)
	_add_label(layout, "Résultat encaissé cumulé : " + _format_money(profit), 15, Color("#79C99A") if profit > 0 else Color("#FF9B83"))
	_add_label(layout, "Dividendes déjà versés : " + _format_money(personal_distribution_total), 14)
	if dividend > 0:
		_add_button(layout, "VERSER UN DIVIDENDE • " + _format_money(dividend), _distribute_personal_dividend, true)
	else:
		_add_label(layout, "Aucun dividende distribuable : bénéfice disponible ou trésorerie protégée insuffisants.", 12, TEXT_MUTED)
	_add_label(layout, "Biens personnels possédés : " + str(personal_assets.size()), 15)
	for asset in personal_assets:
		var ownership_status := str(asset.get("status", "Possédé"))
		if ownership_status == "En construction":
			ownership_status += " • Livraison prévue jour " + str(asset.get("delivery_day", 0))
		_add_label(layout, str(asset.get("name", "Bien")) + " • " + ownership_status + " • " + _format_money(int(asset.get("price", 0))), 14)
	_add_label(layout, "ACHETER OU CONSTRUIRE", 13, ACCENT)
	for asset in _personal_asset_catalog():
		var price := int(asset["price"])
		var already_owned := false
		for owned in personal_assets:
			if str(owned.get("id", "")) == str(asset["id"]):
				already_owned = true
		var needs_land := str(asset["id"]) == "build_house"
		var owns_land := false
		for owned in personal_assets:
			if str(owned.get("id", "")) == "urban_land":
				owns_land = true
		var can_afford := not already_owned and (not needs_land or owns_land) and personal_cash_balance >= price
		_add_label(layout, str(asset["name"]) + " • " + _format_money(price), 17)
		_add_label(layout, str(asset["description"]), 13, TEXT_MUTED)
		if can_afford:
			_add_button(layout, "ACQUÉRIR • " + str(asset["name"]), _buy_personal_asset.bind(asset), true)
		else:
			var reason := "Épargne personnelle insuffisante"
			if already_owned:
				reason = "Déjà acquis"
			elif needs_land and not owns_land:
				reason = "Il faut d’abord acquérir un terrain résidentiel"
			_add_label(layout, "INDISPONIBLE • " + reason, 12, Color("#FF9B83"))
	_add_button(layout, "RETOUR AU SIÈGE", _show_dashboard, true)


func _buy_personal_asset(asset: Dictionary) -> void:
	var price := int(asset.get("price", 0))
	var already_owned := false
	for owned in personal_assets:
		if str(owned.get("id", "")) == str(asset.get("id", "")):
			already_owned = true
	var needs_land := str(asset.get("id", "")) == "build_house"
	var owns_land := false
	for owned in personal_assets:
		if str(owned.get("id", "")) == "urban_land":
			owns_land = true
	if already_owned or (needs_land and not owns_land) or personal_cash_balance < price:
		_show_personal_assets()
		return
	personal_cash_balance -= price
	var acquired := asset.duplicate(true)
	acquired["day"] = game_day
	if needs_land:
		acquired["status"] = "En construction"
		acquired["delivery_day"] = game_day + 90
	else:
		acquired["status"] = "Possédé"
	personal_assets.append(acquired)
	personal_asset_ledger.append({"day":game_day,"type":"purchase","asset":str(asset.get("name","Bien")),"amount":price})
	last_choice_summary = "PATRIMOINE : tu as acquis " + str(asset.get("name","un bien")) + ". Le coût a été prélevé sur ton compte personnel."
	_save_game()
	_show_personal_assets()


func _apply_relationship_choice(choice_id: String) -> void:
	var changes: Dictionary = {}
	match choice_id:
		"emploi", "poste", "etudes_soir", "accept_sidework":
			changes = {"colleague": 3, "family": 1}
		"stage", "stage_long", "mentor_path", "formation", "full_specialization", "take_recommendation", "ask_more_time":
			changes = {"mentor": 5}
		"independant", "mission_seule", "solo_delivery", "client_fast":
			changes = {"client": 3}
		"mission_mentor", "guided_delivery":
			changes = {"mentor": 3, "client": 2}
		"refus_emploi", "decline_sidework":
			changes = {"colleague": -1, "family": 1}
		"mission_refus", "client_decline":
			changes = {"client": 1}
		"partner_formal", "partner_trial", "associer", "partnership_route":
			changes = {"partner": 5}
		"partner_decline", "declined_partnership":
			changes = {"partner": -1}
		"client_negotiate":
			changes = {"client": 5}
		"client_declined":
			changes = {"client": 1}
		"network_training", "volunteer_training":
			changes = {"mentor": 2, "colleague": 2}
		"skip_training", "postponed_training":
			changes = {"mentor": -1}
		"pay_training", "invested_training":
			changes = {"mentor": 2}
		"client_negotiated":
			changes = {"client": 4}
		"formalized_partnership":
			changes = {"partner": 6}
		"trial_partnership":
			changes = {"partner": 3}
	for key in changes:
		relationships[key] = clampi(int(relationships.get(key, 0)) + int(changes[key]), -100, 100)
		relationship_notes[key] = "Dernière évolution : " + choice_id.replace("_", " ") + "."

func _show_relationships() -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "CARNET RELATIONNEL", 13, ACCENT)
	_add_label(layout, "Les personnes autour de toi", 28)
	_add_label(layout, "La confiance se construit ou se fragilise avec tes actes. Les personnages peuvent revenir avec des propositions, des réserves ou des demandes.", 14, TEXT_MUTED)
	var people := [
		{"id":"mentor","name":"M. N'Dri • Mentor","desc":"Ancien enseignant, attentif à ton sérieux et à ta progression."},
		{"id":"colleague","name":"Kévin • Ancien camarade","desc":"Collègue et connaissance professionnelle, parfois concurrent."},
		{"id":"client","name":"Mme Bamba • Première cliente","desc":"Cliente exigeante qui se souvient de tes engagements."},
		{"id":"partner","name":"Idriss • Professionnel partenaire","desc":"Entrepreneur du réseau, intéressé par des collaborations équilibrées."},
		{"id":"family","name":"Famille","desc":"Tes proches suivent ton parcours et ressentent ses effets sur ta vie personnelle."}
	]
	for person in people:
		var score := int(relationships.get(str(person["id"]), 0))
		var level := "À construire"
		if score >= 15:
			level = "Confiance solide"
		elif score >= 5:
			level = "Relation positive"
		elif score <= -10:
			level = "Tension"
		elif score < 0:
			level = "Réserve"
		_add_label(layout, str(person["name"]) + " • " + level + " (" + str(score) + ")", 17, ACCENT if score >= 5 else TEXT_MAIN)
		_add_label(layout, str(person["desc"]), 13, TEXT_MUTED)
		_add_label(layout, str(relationship_notes.get(str(person["id"]), "Cette relation évoluera au fil de tes décisions.")), 12, TEXT_MUTED)
	_add_button(layout, "RETOUR AU SIÈGE", _show_dashboard, true)


func _schedule_choice_consequence(option: Dictionary) -> void:
	var choice_id := str(option.get("id", ""))
	var event: Dictionary = {}
	match choice_id:
		"emploi", "poste", "etudes_soir":
			event = {"id":"colleague_recontact","title":"Une ancienne connaissance reprend contact","description":"Un collègue rencontré au début de ton parcours t'appelle. Il a entendu parler de ton sérieux et te propose de participer à une petite étude rémunérée en dehors de tes horaires habituels.","due_day":game_day + 28,"choices":[{"id":"accept_sidework","label":"Accepter la mission complémentaire","benefit":"Revenu additionnel et réseau renforcé","cost":"Charge de travail et fatigue supplémentaires","effects":{"cash":90000,"network":1,"stress":1},"flag":"accepted_sidework"},{"id":"decline_sidework","label":"Refuser pour préserver ton équilibre","benefit":"Tu protèges ton temps et ta qualité de travail","cost":"Tu renonces à un revenu et à un contact professionnel","effects":{"stress":-1},"flag":"declined_sidework"}]}
		"stage", "stage_long", "mentor_path", "formation", "full_specialization":
			event = {"id":"mentor_recommendation","title":"Une recommandation inattendue","description":"Ton ancien encadrant a suivi tes efforts. Il te recommande auprès d'un bureau d'études qui cherche un profil sérieux pour une mission exigeante.","due_day":game_day + 35,"choices":[{"id":"take_recommendation","label":"Accepter la mission proposée","benefit":"Expérience reconnue et nouveau contact stratégique","cost":"Délais serrés et forte exigence de qualité","effects":{"experience":2,"network":2,"stress":1},"flag":"mentor_recommendation_accepted"},{"id":"ask_more_time","label":"Demander un délai pour mieux te préparer","benefit":"Tu sécurises tes méthodes et tes disponibilités","cost":"Le recruteur peut choisir un autre candidat","effects":{"experience":1,"network":1},"flag":"mentor_recommendation_delayed"}]}
		"independant", "mission_seule", "mission_mentor", "solo_delivery", "guided_delivery":
			event = {"id":"first_client_return","title":"Le premier client revient","description":"Le client de ta première mission te recontacte. Il apprécie le travail réalisé et souhaite une nouvelle intervention. Il demande toutefois un délai court et un prix ferme.","due_day":game_day + 30,"choices":[{"id":"client_fast","label":"Accepter le délai court avec un prix ferme","benefit":"Contrat rapide et recommandation possible","cost":"Marge réduite si les imprévus augmentent","effects":{"cash":120000,"reputation":1,"stress":2},"flag":"client_fast_contract"},{"id":"client_negotiate","label":"Négocier un délai réaliste","benefit":"Meilleure maîtrise de la qualité et des coûts","cost":"Le client peut réduire le périmètre","effects":{"cash":70000,"reputation":2,"experience":1},"flag":"client_negotiated"},{"id":"client_decline","label":"Décliner avec professionnalisme","benefit":"Tu préserves tes engagements en cours","cost":"Tu perds cette recette immédiate","effects":{"reputation":1,"stress":-1},"flag":"client_declined"}]}
		"etudes", "assistant", "mixte", "independant_progressif":
			event = {"id":"training_opportunity","title":"Une porte s'ouvre dans ta spécialité","description":"Une structure professionnelle organise une session pratique. Ta participation pourrait accélérer ton apprentissage et te faire rencontrer de futurs partenaires.","due_day":game_day + 32,"choices":[{"id":"pay_training","label":"Investir dans la formation","benefit":"Compétence et crédibilité supplémentaires","cost":"Frais de participation","effects":{"cash":-40000,"experience":3,"network":1},"flag":"invested_training"},{"id":"network_training","label":"Participer comme bénévole organisateur","benefit":"Contacts et visibilité sans frais importants","cost":"Temps personnel mobilisé","effects":{"network":2,"experience":1,"stress":1},"flag":"volunteer_training"},{"id":"skip_training","label":"Reporter et rester concentré sur tes priorités","benefit":"Tu conserves tes ressources disponibles","cost":"Tu manques une occasion de réseau","effects":{"cash":0},"flag":"postponed_training"}]}
		"creer_maintenant", "early_entrepreneur", "consolider", "delayed_entrepreneur", "associer", "partnership_route":
			event = {"id":"business_contact","title":"Une opportunité de collaboration","description":"Un professionnel de ton réseau te propose de répondre ensemble à une demande de travaux. La collaboration peut renforcer le dossier, mais les responsabilités doivent être clarifiées.","due_day":game_day + 45,"choices":[{"id":"partner_formal","label":"Formaliser un partenariat avec responsabilités écrites","benefit":"Compétences complémentaires et risque mieux réparti","cost":"Négociation plus longue et partage de marge","effects":{"network":3,"experience":1,"cash":30000},"flag":"formalized_partnership"},{"id":"partner_trial","label":"Commencer par une petite mission commune","benefit":"Tester la relation avant de s'engager davantage","cost":"Opportunité plus limitée au départ","effects":{"network":2,"experience":2},"flag":"trial_partnership"},{"id":"partner_decline","label":"Décliner et développer ton activité seul","benefit":"Tu conserves ton autonomie de décision","cost":"Tu renonces aux moyens du partenaire","effects":{"experience":1},"flag":"declined_partnership"}]}
	if event.is_empty():
		return
	if str(event.get("id", "")) == "mentor_recommendation":
		if int(relationships.get("mentor", 0)) >= 5:
			event["description"] = "M. N’Dri a gardé un excellent souvenir de ton sérieux. Il te recommande personnellement auprès d’un bureau d’études et accepte de défendre ton profil."
		else:
			event["description"] = "M. N’Dri hésite encore à engager sa réputation pour toi. Il accepte de transmettre ton dossier, mais te demande des preuves supplémentaires de ton sérieux."
	if str(event.get("id", "")) == "first_client_return" and int(relationships.get("client", 0)) >= 3:
		event["description"] = "Mme Bamba garde un bon souvenir de votre première collaboration. Elle revient avec une nouvelle demande et souhaite savoir si elle peut encore compter sur toi."
	if str(event.get("id", "")) == "business_contact" and int(relationships.get("partner", 0)) < 0:
		event["description"] = "Idriss reste prudent après vos premiers échanges. Il propose une collaboration limitée pour vérifier si vous pouvez travailler ensemble en confiance."
	event["resolved"] = false
	deferred_events.append(event)

func _process_deferred_story_events() -> bool:
	for index in range(deferred_events.size()):
		var event: Dictionary = deferred_events[index]
		if not bool(event.get("resolved", false)) and int(event.get("due_day", 999999)) <= game_day:
			active_story_event = event
			deferred_events.remove_at(index)
			GameSimulation.set_paused(true)
			_show_story_event(event)
			return true
	return false

func _show_story_event(event: Dictionary) -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "BÂTIR EMPIRE • ÉVÉNEMENT DE CARRIÈRE", 13, ACCENT)
	_add_label(layout, str(event.get("title", "Un nouvel événement")), 28)
	_add_label(layout, str(event.get("description", "")), 17, TEXT_MAIN)
	_add_label(layout, "Cette situation est liée à ton parcours et aux décisions prises auparavant.", 13, TEXT_MUTED)
	for option in event.get("choices", []):
		var button := Button.new()
		button.text = str(option.get("label", "")) + "\n+" + str(option.get("benefit", "")) + "\n↳ " + str(option.get("cost", ""))
		button.custom_minimum_size = Vector2(0, 86)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var style := StyleBoxFlat.new()
		style.bg_color = PANEL
		style.set_corner_radius_all(12)
		style.content_margin_left = 14
		style.content_margin_right = 14
		style.content_margin_top = 10
		style.content_margin_bottom = 10
		button.add_theme_stylebox_override("normal", style)
		button.pressed.connect(_resolve_story_event.bind(option))
		layout.add_child(button)

func _resolve_story_event(option: Dictionary) -> void:
	var effects: Dictionary = option.get("effects", {})
	for key in effects:
		var amount := int(effects[key])
		if key == "cash":
			cash_balance = maxi(0, cash_balance + amount)
		elif key == "reputation":
			reputation = clampi(reputation + amount, 0, 100)
		else:
			narrative_effects[key] = int(narrative_effects.get(key, 0)) + amount
	_apply_relationship_choice(str(option.get("id", "")))
	narrative_flags[str(option.get("flag", option.get("id", "story_event")))] = true
	choice_history.append({"stage":"deferred_event","event":str(active_story_event.get("id","")),"choice":str(option.get("id","")),"label":str(option.get("label","")),"effects":effects,"day":game_day})
	last_choice_summary = "ÉVÉNEMENT RÉSOLU : " + str(active_story_event.get("title", "")) + " — " + str(option.get("benefit", "")) + ". Contrepartie : " + str(option.get("cost", "")) + "."
	active_story_event.clear()
	GameSimulation.set_paused(false)
	_save_game()
	_show_finances()


func _advance_calendar_week() -> void:
	var has_active_project := false
	for project in projects:
		if int(project.get("phase", 0)) < PROJECT_PHASES.size():
			has_active_project = true
			break
	if has_active_project:
		_show_finances()
		return
	game_day += 7
	_process_office_construction()
	_charge_office_rent_if_due()
	_process_monthly_company_finances()
	_process_personal_construction_events()
	_process_client_payments()
	_process_incoming_cases()
	_generate_periodic_incoming_case()
	if _process_deferred_story_events():
		return
	_save_game()
	_show_finances()


func _process_office_construction() -> void:
	if not office_expansion_under_construction:
		return
	office_expansion_days_remaining = maxi(office_expansion_days_remaining - 1, 0)
	if office_expansion_days_remaining == 0:
		office_expansion_under_construction = false
		office_expansion_level = 1
		purchase_ledger.append({"day":game_day,"item":"Livraison de l’extension du siège","amount":0})
	_save_game()


func _process_monthly_company_finances() -> void:
	# Paie centralisée : chaque salarié recruté est payé, même sans chantier actif.
	while game_day - last_payroll_day >= 30:
		last_payroll_day += 30
		var staff_pay := _calculate_payroll()
		var total_due := staff_pay + ceo_monthly_salary + salary_arrears
		if total_due <= 0:
			continue
		if cash_balance >= total_due:
			cash_balance -= total_due
			personal_cash_balance += ceo_monthly_salary
			salary_arrears = 0
			if staff_pay > 0:
				bank_loan_ledger.append({"day":game_day,"type":"Salaires mensuels du personnel","amount":staff_pay})
				purchase_ledger.append({"day":game_day,"item":"Salaires mensuels du personnel","amount":staff_pay})
			bank_loan_ledger.append({"day":game_day,"type":"Rémunération mensuelle du PDG","amount":ceo_monthly_salary})
		else:
			salary_arrears = total_due
			bank_loan_ledger.append({"day":game_day,"type":"Salaires dus (trésorerie insuffisante)","amount":total_due})
	# Intérêts composés automatiquement à chaque période complète de 30 jours.
	while debt > 0 and game_day - last_interest_day >= 30:
		last_interest_day += 30
		var interest := int(round(float(debt) * bank_interest_rate))
		if interest > 0:
			debt += interest
			bank_loan_ledger.append({"day":game_day,"type":"Intérêts bancaires capitalisés (2 %)","amount":interest,"debt":debt})
	_save_game()


func _charge_office_rent_if_due() -> void:
	if office_property != "rented":
		return
	if game_day > 1 and game_day % 30 == 1:
		var monthly_rent := 150000
		if cash_balance >= monthly_rent:
			cash_balance -= monthly_rent
			purchase_ledger.append({"day":game_day,"item":"Loyer mensuel du siège","amount":monthly_rent})
		else:
			var warning := AcceptDialog.new()
			warning.title = "Loyer impayé"
			warning.dialog_text = "La trésorerie ne permet pas de régler le loyer de 150 k. Le propriétaire peut résilier le bail si la situation persiste."
			add_child(warning)
			warning.popup_centered()

func _total_client_receivables() -> int:
	var total := 0
	for project in projects:
		for payment in project.get("payment_ledger", []):
			if str(payment.get("status", "pending")) != "paid":
				total += int(payment.get("amount", 0))
	return total


func _is_client_payment_overdue(payment: Dictionary) -> bool:
	return str(payment.get("status", "pending")) != "paid" and int(payment.get("due_day", game_day + 1)) < game_day


func _total_overdue_client_receivables() -> int:
	var total := 0
	for project in projects:
		for payment in project.get("payment_ledger", []):
			if _is_client_payment_overdue(payment):
				total += int(payment.get("amount", 0))
	return total


func _process_client_payments() -> void:
	for project_index in range(projects.size()):
		var project: Dictionary = projects[project_index]
		var ledger: Array = project.get("payment_ledger", [])
		var changed := false
		for payment_index in range(ledger.size()):
			var payment: Dictionary = ledger[payment_index]
			if str(payment.get("status", "pending")) != "paid" and int(payment.get("payment_day", payment.get("due_day", game_day + 1))) <= game_day:
				var amount := int(payment.get("amount", 0))
				payment["status"] = "paid"
				payment["paid_day"] = game_day
				ledger[payment_index] = payment
				project["revenue_received"] = int(project.get("revenue_received", 0)) + amount
				cash_balance += amount
				changed = true
		if changed:
			project["payment_ledger"] = ledger
			projects[project_index] = project


func _remind_client_payment(project_index: int, payment_index: int) -> void:
	if project_index < 0 or project_index >= projects.size():
		return
	var project: Dictionary = projects[project_index]
	var ledger: Array = project.get("payment_ledger", [])
	if payment_index < 0 or payment_index >= ledger.size():
		return
	var payment: Dictionary = ledger[payment_index]
	if str(payment.get("status", "pending")) == "paid" or str(payment.get("status", "")) == "disputed" or int(payment.get("reminders", 0)) >= 2:
		_open_project(project_index)
		return
	var reminder_cost := 10000
	if cash_balance < reminder_cost:
		_show_validation_error("Trésorerie insuffisante pour engager les frais administratifs de relance (10 k).")
		return
	cash_balance -= reminder_cost
	payment["reminders"] = int(payment.get("reminders", 0)) + 1
	payment["payment_day"] = maxi(game_day + 2, int(payment.get("payment_day", game_day + 7)) - 5)
	payment["last_reminder_day"] = game_day
	ledger[payment_index] = payment
	project["payment_ledger"] = ledger
	var reminder_log: Array = project.get("client_action_ledger", [])
	reminder_log.append({"day": game_day, "type": "Relance", "amount": reminder_cost, "payment": str(payment.get("label", "Situation"))})
	project["client_action_ledger"] = reminder_log
	project["expenses"] = int(project.get("expenses", 0)) + reminder_cost
	projects[project_index] = project
	_save_game()
	_open_project(project_index)


func _open_payment_dispute(project_index: int, payment_index: int) -> void:
	if project_index < 0 or project_index >= projects.size():
		return
	var project: Dictionary = projects[project_index]
	var ledger: Array = project.get("payment_ledger", [])
	if payment_index < 0 or payment_index >= ledger.size():
		return
	var payment: Dictionary = ledger[payment_index]
	if str(payment.get("status", "pending")) == "paid" or int(payment.get("reminders", 0)) < 1 or bool(payment.get("is_guarantee", false)):
		_open_project(project_index)
		return
	payment["status"] = "disputed"
	payment["dispute_day"] = game_day
	payment["payment_day"] = maxi(int(payment.get("payment_day", game_day)) + 14, game_day + 14)
	ledger[payment_index] = payment
	project["payment_ledger"] = ledger
	var dispute_log: Array = project.get("client_action_ledger", [])
	dispute_log.append({"day": game_day, "type": "Litige ouvert", "payment": str(payment.get("label", "Situation"))})
	project["client_action_ledger"] = dispute_log
	projects[project_index] = project
	_save_game()
	_open_project(project_index)


func _total_disputed_client_receivables() -> int:
	var total := 0
	for project in projects:
		for payment in project.get("payment_ledger", []):
			if str(payment.get("status", "")) == "disputed":
				total += int(payment.get("amount", 0))
	return total


func _total_pending_guarantees() -> int:
	var total := 0
	for project in projects:
		for payment in project.get("payment_ledger", []):
			if bool(payment.get("is_guarantee", false)) and str(payment.get("status", "pending")) != "paid":
				total += int(payment.get("amount", 0))
	return total


func _estimate_four_week_operating_cost() -> int:
	var weekly_total := 0
	for project in projects:
		if int(project.get("phase", 0)) >= PROJECT_PHASES.size():
			continue
		for staff_id in project.get("assigned_staff", []):
			for candidate in CANDIDATES:
				if str(candidate["id"]) == str(staff_id):
					weekly_total += int(round(float(candidate["salary"]) * 7.0 / 30.0))
		for equipment_id in project.get("assigned_equipment", []):
			for equipment in EQUIPMENT:
				if str(equipment["id"]) == str(equipment_id):
					weekly_total += int(equipment["weekly_cost"])
					if not (project.get("broken_equipment", []) as Array).has(equipment_id):
						weekly_total += int(equipment.get("fuel_weekly", 0))
	return weekly_total * 4

func _repay_loan(amount_control: SpinBox) -> void:
	var amount := int(amount_control.value)
	if debt <= 0 or amount <= 0 or amount > debt or amount > cash_balance:
		_show_validation_error("Montant invalide : vérifie le capital restant et la trésorerie disponible.")
		return
	cash_balance -= amount
	debt -= amount
	loan_repaid += amount
	loan_repayment_ledger.append({"day": game_day, "amount": amount})
	_save_game()
	_show_finances()

func _show_recruitment() -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "RESSOURCES HUMAINES • RECRUTEMENT", 13, ACCENT)
	_add_label(layout, "Candidatures et CV professionnels", 28)
	_add_label(layout, "Consulte chaque curriculum vitæ avant de prendre ta décision. Les expériences, formations, compétences et prétentions salariales sont détaillées.", 14, TEXT_MUTED)
	_add_label(layout, "POSTES À POURVOIR", 13, ACCENT)
	for position in open_positions:
		var role_name := str(position.get("role", "Poste"))
		var candidate_count := 0
		for profile in CANDIDATES:
			if str(profile.get("role", "")) == role_name:
				candidate_count += 1
		_add_label(layout, role_name + " • " + str(position.get("slots", 1)) + " poste(s) • " + str(candidate_count) + " CV reçu(s)", 13, TEXT_MUTED)
	position_role_select = OptionButton.new()
	position_role_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for template in CANDIDATE_TEMPLATES:
		position_role_select.add_item(str(template.get("role", "Collaborateur")))
	layout.add_child(position_role_select)
	_add_button(layout, "CRÉER UN POSTE ET RECEVOIR DES CANDIDATURES", _create_open_position, true)
	var staff_capacity := _office_staff_capacity()
	_add_label(layout, "EFFECTIF : " + str(hired_candidates.size()) + "/" + str(staff_capacity) + " poste(s) occupé(s)  •  " + str(_office_available_staff_positions()) + " place(s) disponible(s)", 15, ACCENT)
	_add_label(layout, "MASSE SALARIALE : " + _format_money(_calculate_payroll()) + " / mois", 13, TEXT_MUTED)
	if staff_capacity <= 0:
		_add_label(layout, "Pour recruter, installe d’abord ton siège : aucun poste de travail n’est disponible sans local.", 13, Color("#E5A13A"))
	elif _office_available_staff_positions() == 0:
		_add_label(layout, "Tous les postes sont occupés. Agrandis le siège et aménage de nouveaux bureaux avant de recruter.", 13, Color("#E5A13A"))
	for candidate_id in recruitment_candidate_ids:
		var candidate := _find_candidate(candidate_id)
		if candidate.is_empty():
			continue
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
		_add_label(details, str(candidate["name"]), 20)
		_add_label(details, str(candidate["role"]), 15, ACCENT)
		_add_label(details, str(candidate["skill"]), 13, TEXT_MUTED)
		_add_label(details, "Prétention salariale : " + _format_money(int(candidate["salary"])) + " / mois", 13)
		var candidate_key := str(candidate["id"])
		_add_button(details, "OUVRIR LE CV COMPLET", Callable(self, "_show_candidate_cv").bind(candidate), true)
		if hired_candidates.has(candidate_key):
			_add_label(details, "✓ SALARIÉ RECRUTÉ", 13, Color("#79C99A"))
		elif _office_available_staff_positions() <= 0:
			_add_label(details, "Aucun poste libre • aménage un nouveau poste de travail pour recruter.", 12, Color("#E5A13A"))
		else:
			_add_button(details, "RECRUTER CE CANDIDAT", Callable(self, "_hire_candidate").bind(candidate))
	_add_button(layout, "ACTUALISER LES CANDIDATURES • NOUVEAUX PROFILS", _refresh_recruitment_pool)
	_add_button(layout, "RETOUR AU SIÈGE", _show_dashboard, true)


func _show_candidate_cv(candidate: Dictionary) -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "DOSSIER DE CANDIDATURE • DOCUMENT PROFESSIONNEL", 12, ACCENT)
	var paper := PanelContainer.new()
	var paper_style := StyleBoxFlat.new()
	paper_style.bg_color = Color("#F5F3EE")
	paper_style.set_corner_radius_all(8)
	paper_style.content_margin_left = 22
	paper_style.content_margin_right = 22
	paper_style.content_margin_top = 22
	paper_style.content_margin_bottom = 22
	paper.add_theme_stylebox_override("panel", paper_style)
	layout.add_child(paper)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 10)
	paper.add_child(cv)
	var name_label := Label.new()
	name_label.text = str(candidate.get("name", "Candidat"))
	name_label.add_theme_font_size_override("font_size", 27)
	name_label.add_theme_color_override("font_color", Color("#17212B"))
	cv.add_child(name_label)
	var role_label := Label.new()
	role_label.text = str(candidate.get("role", "Poste recherché")).to_upper()
	role_label.add_theme_font_size_override("font_size", 15)
	role_label.add_theme_color_override("font_color", Color("#A66A00"))
	cv.add_child(role_label)
	_cv_add_section(cv, "INFORMATIONS PERSONNELLES")
	_cv_add_text(cv, "Adresse : " + str(candidate.get("location", "Kandora")))
	_cv_add_text(cv, "Téléphone : " + str(candidate.get("phone", "Non renseigné")) + "   |   E-mail : " + str(candidate.get("email", "Non renseigné")))
	_cv_add_text(cv, "Date de naissance : " + str(candidate.get("birth", "Non renseignée")) + "   |   " + str(candidate.get("availability", "")))
	_cv_add_section(cv, "PROFIL PROFESSIONNEL")
	_cv_add_text(cv, str(candidate.get("profile", "")))
	_cv_add_section(cv, "EXPÉRIENCES PROFESSIONNELLES")
	for item in candidate.get("experience", []):
		_cv_add_text(cv, "• " + str(item))
	_cv_add_section(cv, "FORMATION ET DIPLÔMES")
	for item in candidate.get("education", []):
		_cv_add_text(cv, "• " + str(item))
	_cv_add_section(cv, "COMPÉTENCES")
	_cv_add_text(cv, " • ".join(candidate.get("skills", [])))
	_cv_add_section(cv, "OUTILS ET LOGICIELS")
	_cv_add_text(cv, " • ".join(candidate.get("software", [])))
	_cv_add_section(cv, "LANGUES")
	_cv_add_text(cv, " • ".join(candidate.get("languages", [])))
	_cv_add_section(cv, "RÉFÉRENCES PROFESSIONNELLES")
	_cv_add_text(cv, str(candidate.get("reference", "Sur demande")))
	_cv_add_section(cv, "CONDITIONS")
	_cv_add_text(cv, "Prétention salariale : " + _format_money(int(candidate.get("salary", 0))) + " / mois")
	_cv_add_text(cv, "Disponibilité : " + str(candidate.get("availability", "À convenir")))
	if hired_candidates.has(str(candidate.get("id", ""))):
		_add_label(layout, "CANDIDATURE ACCEPTÉE • CE PROFIL FAIT DÉJÀ PARTIE DE TON ÉQUIPE", 13, Color("#79C99A"))
	else:
		_add_button(layout, "RECRUTER CE CANDIDAT • " + _format_money(int(candidate.get("salary", 0))) + " / MOIS", Callable(self, "_hire_candidate").bind(candidate))
	_add_button(layout, "RETOUR AUX CANDIDATURES", _show_recruitment, true)


func _cv_add_section(parent: VBoxContainer, value: String) -> void:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color("#A66A00"))
	parent.add_child(label)
	var line := HSeparator.new()
	parent.add_child(line)


func _cv_add_text(parent: VBoxContainer, value: String) -> void:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", Color("#26313B"))
	parent.add_child(label)


func _find_candidate(candidate_id: String) -> Dictionary:
	for candidate in CANDIDATES:
		if str(candidate.get("id", "")) == candidate_id:
			return candidate
	return {}


func _generate_recruitment_batch() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var first_names := ["Yao", "Aïcha", "Marc", "Fatou", "Ibrahim", "Clarisse", "Serge", "Mariam", "Kouamé", "Grâce", "Armand", "Nadia", "Boris", "Estelle", "Oumar", "Prisca", "Jean", "Aminata", "Landry", "Ruth"]
	var last_names := ["Kouassi", "Traoré", "N’Guessan", "Diallo", "Koné", "Yao", "Bamba", "Ouattara", "Koffi", "Touré", "N’Dri", "Coulibaly", "Amani", "Kouadio", "Soro", "Gnahoré", "Diabaté", "Assi"]
	var districts := ["Centre-ville", "Quartier administratif", "Résidentiel Nord", "Zone artisanale", "Riviera", "Plateau", "Cocody", "Marcory"]
	var availability_options := ["Disponible immédiatement", "Disponible sous 2 semaines", "Disponible sous 1 mois", "Préavis de 6 semaines"]
	var batch_size := rng.randi_range(5, 7)
	var role_indices: Array[int] = []
	for i in range(CANDIDATE_TEMPLATES.size()):
		role_indices.append(i)
	role_indices.shuffle()
	while role_indices.size() < batch_size:
		role_indices.append(rng.randi_range(0, CANDIDATE_TEMPLATES.size() - 1))
	role_indices.shuffle()
	recruitment_candidate_ids.clear()
	for i in range(batch_size):
		var candidate: Dictionary = CANDIDATE_TEMPLATES[role_indices[i]].duplicate(true)
		var first_name: String = first_names[rng.randi_range(0, first_names.size() - 1)]
		var last_name: String = last_names[rng.randi_range(0, last_names.size() - 1)]
		var full_name := first_name + " " + last_name
		candidate["id"] = "cand_" + str(rng.randi()) + "_" + str(i)
		candidate["name"] = full_name
		candidate["email"] = first_name.to_lower().replace("ï", "i") + "." + last_name.to_lower().replace("’", "").replace("'", "") + "@candidats.kandora"
		candidate["phone"] = "+225 " + str(rng.randi_range(1, 7)) + " " + str(rng.randi_range(10, 99)) + " " + str(rng.randi_range(10, 99)) + " " + str(rng.randi_range(10, 99)) + " " + str(rng.randi_range(10, 99))
		candidate["location"] = "Kandora • " + districts[rng.randi_range(0, districts.size() - 1)]
		var birth_year := rng.randi_range(1984, 2001)
		candidate["birth"] = str(rng.randi_range(1, 28)) + " " + ["janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre"][rng.randi_range(0, 11)] + " " + str(birth_year)
		candidate["availability"] = availability_options[rng.randi_range(0, availability_options.size() - 1)]
		var years := rng.randi_range(1, 9)
		var base_skill := str(candidate.get("skill", "Expérience BTP")).split("•")[0].strip_edges()
		candidate["skill"] = base_skill + " • " + str(years) + " ans d’expérience"
		var base_salary := int(candidate.get("salary", 180000))
		candidate["salary"] = int(round(float(base_salary) * rng.randf_range(0.88, 1.18) / 5000.0)) * 5000
		candidate["reference"] = "Référence professionnelle vérifiable sur demande"
		CANDIDATES.append(candidate)
		recruitment_candidate_ids.append(str(candidate["id"]))


func _refresh_recruitment_pool() -> void:
	var retained: Array = []
	for candidate in CANDIDATES:
		if hired_candidates.has(str(candidate.get("id", ""))):
			retained.append(candidate)
	CANDIDATES = retained
	_generate_recruitment_batch()
	_ensure_candidates_for_open_positions()
	_save_game()
	_show_recruitment()


func _hire_candidate(candidate: Dictionary) -> void:
	var candidate_id := str(candidate["id"])
	if hired_candidates.has(candidate_id):
		return
	if _office_available_staff_positions() <= 0:
		_show_validation_error("Aucun poste de travail disponible. Loue ou achète un siège, puis aménage de nouveaux bureaux pour augmenter la capacité d’accueil.")
		return
	hired_candidates.append(candidate_id)
	_save_game()
	_show_recruitment()

func _calculate_productivity_bonus(project: Dictionary) -> int:
	var bonus := 0
	var assigned_staff: Array = project.get("assigned_staff", [])
	for staff_id in assigned_staff:
		for candidate in CANDIDATES:
			if str(candidate["id"]) == str(staff_id):
				var role := str(candidate["role"])
				if role == "Conducteur de travaux" or role == "Ingénieure études de prix":
					bonus += 2
				elif role == "Chef d’équipe maçonnerie":
					bonus += 2
				else:
					bonus += 1
	var assigned_equipment: Array = project.get("assigned_equipment", [])
	var broken_equipment: Array = project.get("broken_equipment", [])
	for equipment_id in assigned_equipment:
		if broken_equipment.has(equipment_id):
			continue
		for equipment in EQUIPMENT:
			if str(equipment["id"]) == str(equipment_id):
				bonus += int(equipment["productivity"])
	return mini(bonus, 7)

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
		suffix = " mm"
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
	config.set_value("game", "player_appearance", player_appearance)
	config.set_value("game", "tutorial_guide_gender", tutorial_guide_gender)
	config.set_value("game", "tutorial_step", tutorial_step)
	config.set_value("game", "tutorial_active", tutorial_active)
	config.set_value("game", "specialty", specialty)
	config.set_value("game", "company_name", company_name)
	config.set_value("game", "starting_cash", starting_cash)
	config.set_value("game", "cash_balance", cash_balance)
	config.set_value("game", "projects", projects)
	config.set_value("game", "inventory", inventory)
	config.set_value("game", "inventory_value", inventory_value)
	config.set_value("game", "purchase_ledger", purchase_ledger)
	config.set_value("game", "loan_amount", loan_amount)
	config.set_value("game", "debt", debt)
	config.set_value("game", "loan_repaid", loan_repaid)
	config.set_value("game", "loan_repayment_ledger", loan_repayment_ledger)
	config.set_value("game", "hired_candidates", hired_candidates)
	config.set_value("game", "office_property", office_property)
	config.set_value("game", "office_expansion_level", office_expansion_level)
	config.set_value("game", "office_expansion_under_construction", office_expansion_under_construction)
	config.set_value("game", "office_expansion_days_remaining", office_expansion_days_remaining)
	config.set_value("game", "office_equipment", office_equipment)
	config.set_value("game", "ceo_monthly_salary", ceo_monthly_salary)
	config.set_value("game", "bank_loan_ledger", bank_loan_ledger)
	config.set_value("game", "last_payroll_day", last_payroll_day)
	config.set_value("game", "last_interest_day", last_interest_day)
	config.set_value("game", "salary_arrears", salary_arrears)
	config.set_value("game", "candidate_pool", CANDIDATES)
	config.set_value("game", "open_positions", open_positions)
	config.set_value("game", "incoming_cases", incoming_cases)
	config.set_value("game", "next_case_number", next_case_number)
	config.set_value("game", "recruitment_candidate_ids", recruitment_candidate_ids)
	config.set_value("game", "tender_history", tender_history)
	config.set_value("game", "market_opportunities", market_opportunities)
	config.set_value("game", "market_refresh_day", market_refresh_day)
	config.set_value("game", "reputation", reputation)
	config.set_value("game", "game_day", game_day)
	config.set_value("game", "simulation_state", GameSimulation.export_state())
	config.set_value("game", "save_version", 13)
	config.set_value("game", "city_social_contacts", city_social_contacts)
	config.set_value("game", "personal_assets", personal_assets)
	config.set_value("game", "personal_asset_ledger", personal_asset_ledger)
	config.set_value("game", "personal_cash_balance", personal_cash_balance)
	config.set_value("game", "personal_inventory", personal_inventory)
	config.set_value("game", "personal_distribution_total", personal_distribution_total)
	config.set_value("game", "relationships", relationships)
	config.set_value("game", "relationship_notes", relationship_notes)
	config.set_value("game", "narrative_stage", narrative_stage)
	config.set_value("game", "career_path", career_path)
	config.set_value("game", "narrative_flags", narrative_flags)
	config.set_value("game", "choice_history", choice_history)
	config.set_value("game", "last_choice_summary", last_choice_summary)
	config.set_value("game", "deferred_events", deferred_events)
	config.set_value("game", "active_story_event", active_story_event)
	config.set_value("game", "narrative_effects", narrative_effects)
	config.save(SAVE_PATH)

func _load_game() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		_show_main_menu()
		return
	game_mode = str(config.get_value("game", "mode", "career"))
	tutorial_guide_gender = str(config.get_value("game", "tutorial_guide_gender", "woman"))
	if tutorial_guide_gender not in ["woman", "man"]:
		tutorial_guide_gender = "woman"
	tutorial_step = clampi(int(config.get_value("game", "tutorial_step", 0)), 0, 6)
	tutorial_active = bool(config.get_value("game", "tutorial_active", false))
	narrative_stage = int(config.get_value("game", "narrative_stage", 0))
	career_path = str(config.get_value("game", "career_path", ""))
	narrative_flags = config.get_value("game", "narrative_flags", {})
	choice_history = config.get_value("game", "choice_history", [])
	last_choice_summary = str(config.get_value("game", "last_choice_summary", ""))
	deferred_events = config.get_value("game", "deferred_events", [])
	active_story_event = config.get_value("game", "active_story_event", {})
	relationships = config.get_value("game", "relationships", {"mentor": 0, "colleague": 0, "client": 0, "partner": 0, "family": 0})
	relationship_notes = config.get_value("game", "relationship_notes", {})
	city_social_contacts.clear()
	for saved_contact in config.get_value("game", "city_social_contacts", []):
		var contact_name := str(saved_contact).strip_edges()
		if not contact_name.is_empty() and not city_social_contacts.has(contact_name):
			city_social_contacts.append(contact_name)
	personal_assets = config.get_value("game", "personal_assets", [])
	personal_asset_ledger = config.get_value("game", "personal_asset_ledger", [])
	personal_cash_balance = int(config.get_value("game", "personal_cash_balance", 0))
	personal_inventory = config.get_value("game", "personal_inventory", {"provisions": 0})
	personal_distribution_total = int(config.get_value("game", "personal_distribution_total", 0))
	narrative_effects = config.get_value("game", "narrative_effects", {"cash": 0, "reputation": 0, "experience": 0, "network": 0, "stress": 0})
	player_name = str(config.get_value("game", "player_name", ""))
	player_appearance = clampi(int(config.get_value("game", "player_appearance", 0)), 0, 3)
	specialty = str(config.get_value("game", "specialty", "Génie civil"))
	company_name = str(config.get_value("game", "company_name", ""))
	starting_cash = int(config.get_value("game", "starting_cash", 2500000))
	cash_balance = int(config.get_value("game", "cash_balance", starting_cash + int(config.get_value("game", "loan_amount", 0))))
	projects = config.get_value("game", "projects", [])
	for project_index in range(projects.size()):
		var saved_project: Dictionary = projects[project_index]
		saved_project["payment_ledger"] = saved_project.get("payment_ledger", [])
		saved_project["advance_received"] = int(saved_project.get("advance_received", 0))
		saved_project["revenue_certified"] = int(saved_project.get("revenue_certified", saved_project.get("revenue_received", 0)))
		projects[project_index] = saved_project
	inventory = config.get_value("game", "inventory", {})
	inventory_value = config.get_value("game", "inventory_value", {})
	if inventory_value.is_empty():
		for material in MATERIALS:
			var material_id := str(material["id"])
			inventory_value[material_id] = int(inventory.get(material_id, 0)) * int(material["price"])
	purchase_ledger = config.get_value("game", "purchase_ledger", [])
	loan_amount = int(config.get_value("game", "loan_amount", 0))
	debt = int(config.get_value("game", "debt", loan_amount))
	loan_repaid = int(config.get_value("game", "loan_repaid", maxi(loan_amount - debt, 0)))
	loan_repayment_ledger = config.get_value("game", "loan_repayment_ledger", [])
	office_property = str(config.get_value("game", "office_property", ""))
	office_expansion_level = int(config.get_value("game", "office_expansion_level", 0))
	office_expansion_under_construction = bool(config.get_value("game", "office_expansion_under_construction", false))
	office_expansion_days_remaining = int(config.get_value("game", "office_expansion_days_remaining", 0))
	office_equipment = config.get_value("game", "office_equipment", {})
	ceo_monthly_salary = int(config.get_value("game", "ceo_monthly_salary", 200000))
	bank_loan_ledger = config.get_value("game", "bank_loan_ledger", [])
	last_payroll_day = int(config.get_value("game", "last_payroll_day", game_day))
	last_interest_day = int(config.get_value("game", "last_interest_day", game_day))
	salary_arrears = int(config.get_value("game", "salary_arrears", 0))
	hired_candidates.clear()
	for candidate_id in config.get_value("game", "hired_candidates", []):
		hired_candidates.append(str(candidate_id))
	CANDIDATES = config.get_value("game", "candidate_pool", [])
	open_positions = config.get_value("game", "open_positions", [])
	incoming_cases = config.get_value("game", "incoming_cases", [])
	next_case_number = int(config.get_value("game", "next_case_number", incoming_cases.size() + 1))
	recruitment_candidate_ids.clear()
	for candidate_id in config.get_value("game", "recruitment_candidate_ids", []):
		recruitment_candidate_ids.append(str(candidate_id))
	if CANDIDATES.is_empty() or recruitment_candidate_ids.is_empty():
		CANDIDATES.clear()
		# Migration des anciennes sauvegardes : conserver les salariés déjà recrutés.
		for hired_id in hired_candidates:
			for template in CANDIDATE_TEMPLATES:
				if str(template.get("id", "")) == hired_id:
					CANDIDATES.append(template.duplicate(true))
					break
		_generate_recruitment_batch()
	if open_positions.is_empty():
		_initialize_open_positions()
	else:
		_ensure_candidates_for_open_positions()
	if incoming_cases.is_empty():
		_seed_initial_correspondence()
	tender_history = config.get_value("game", "tender_history", [])
	market_opportunities = config.get_value("game", "market_opportunities", [])
	market_refresh_day = int(config.get_value("game", "market_refresh_day", 0))
	reputation = int(config.get_value("game", "reputation", 50))
	game_day = int(config.get_value("game", "game_day", 1))
	GameSimulation.restore_state(config.get_value("game", "simulation_state", {"day": game_day, "elapsed_in_day": 0.0, "speed": 1.0}))
	if game_mode == "career" and company_name.is_empty():
		if narrative_stage < 3:
			_show_narrative_scene()
		else:
			_show_creation_form()
	else:
		_show_dashboard()

func _save_and_confirm() -> void:
	_save_game()
	var dialog := AcceptDialog.new()
	dialog.title = "Partie sauvegardée"
	dialog.dialog_text = "Ta progression est enregistrée sur cet appareil."
	add_child(dialog)
	dialog.popup_centered()


func _generate_market_batch() -> void:
	market_opportunities.clear()
	var work_types := [
		{"title": "Construction d'un bâtiment administratif R+2", "scope": "Études d'exécution, fondations, structure béton armé, maçonnerie, étanchéité et finitions d'un bâtiment administratif.", "lot": "Bâtiment"},
		{"title": "Réhabilitation d'un groupe scolaire", "scope": "Diagnostic, reprise des couvertures, réfection des salles, sanitaires, menuiseries et peinture.", "lot": "Réhabilitation"},
		{"title": "Aménagement et bitumage d'une voie urbaine", "scope": "Études d'exécution, terrassements, ouvrages d'assainissement, couche de fondation et revêtement.", "lot": "Voirie"},
		{"title": "Construction de logements sociaux", "scope": "Réalisation de logements, réseaux divers, voiries internes et aménagements extérieurs.", "lot": "Logement"},
		{"title": "Réalisation d'un centre de santé", "scope": "Gros œuvre, charpente-couverture, plomberie, électricité, revêtements et équipements sanitaires.", "lot": "Santé"},
		{"title": "Travaux d'assainissement pluvial", "scope": "Caniveaux, dalots, regards, collecteurs et remise en état des chaussées.", "lot": "Assainissement"},
		{"title": "Construction d'un marché couvert", "scope": "Halles couvertes, charpente métallique, dallage, réseaux, blocs sanitaires et espaces de vente.", "lot": "Équipement marchand"},
		{"title": "Réfection d'un immeuble de bureaux", "scope": "Ravalement, étanchéité, mise aux normes électriques, climatisation et rénovation intérieure.", "lot": "Réhabilitation"}
	]
	var public_clients := ["Mairie de Nombasa", "Direction régionale des infrastructures", "Agence publique de santé", "Office national des équipements collectifs", "Ministère des Infrastructures", "Conseil régional de Kandora"]
	var private_clients := ["Groupe immobilier Sogebat", "Société Hôtelière du Littoral", "Kandora Logistics", "Promoteur Résidences du Parc", "Industries Nombasa", "Fondation Bâtir Demain"]
	var locations := ["Kandora", "Nombasa", "Port-Kalo", "Agnéby", "Grand-Bassam", "Yamoro", "Sikasso"]
	var durations := [ "90 jours", "120 jours", "150 jours", "180 jours", "240 jours", "10 mois" ]
	var count := randi_range(4, 6)
	var used_types: Array[int] = []
	for index in range(count):
		var type_index := randi_range(0, work_types.size() - 1)
		while used_types.has(type_index):
			type_index = (type_index + 1) % work_types.size()
		used_types.append(type_index)
		var work: Dictionary = work_types[type_index]
		var is_public := randf() < 0.62
		var budget := randi_range(8, 95) * 1000000
		var duration: String = durations[randi_range(0, durations.size() - 1)]
		var client_list: Array = public_clients if is_public else private_clients
		var client: String = client_list[randi_range(0, client_list.size() - 1)]
		var location: String = locations[randi_range(0, locations.size() - 1)]
		var reference := ("AO-" if is_public else "CONS-") + str(game_day).pad_zeros(3) + "-" + str(randi_range(100, 999))
		var tender_id := "market_" + str(game_day) + "_" + str(randi()) + "_" + str(index)
		var deadline_days := randi_range(8, 24)
		var qualification := "Entreprise BTP, références similaires, personnel d'encadrement et moyens matériels adaptés."
		if budget >= 50000000:
			qualification = "Expérience confirmée sur au moins deux opérations similaires, conducteur de travaux qualifié, équipe dédiée et capacité financière démontrée."
		var dqe_items: Array[String] = []
		match str(work["lot"]):
			"Voirie":
				dqe_items = ["Installation et signalisation provisoire — forfait — 8 %", "Déblais, remblais et mise en forme — m³ — 18 %", "Couche de fondation et compactage — m³ — 22 %", "Revêtement de chaussée — m² — 28 %", "Caniveaux et ouvrages de drainage — ml — 16 %", "Signalisation horizontale et verticale — forfait — 8 %"]
			"Assainissement":
				dqe_items = ["Installation et implantation — forfait — 8 %", "Fouilles en tranchée — m³ — 20 %", "Béton de propreté et radier — m³ — 15 %", "Caniveaux / dalots en béton armé — ml — 32 %", "Regards et raccordements — u — 15 %", "Remblaiement et remise en état — forfait — 10 %"]
			"Logement":
				dqe_items = ["Installation et terrassements — forfait — 10 %", "Fondations et dallage — m² — 16 %", "Élévation et chaînages — m² — 24 %", "Charpente et couverture — m² — 14 %", "Plomberie et électricité — forfait — 14 %", "Menuiseries et finitions — forfait — 22 %"]
			"Réhabilitation":
				dqe_items = ["Installation et protections — forfait — 8 %", "Dépose et démolition contrôlée — forfait — 12 %", "Réparations structurelles et maçonnerie — forfait — 22 %", "Étanchéité et couverture — m² — 18 %", "Réseaux et menuiseries — forfait — 18 %", "Revêtements et peinture — m² — 22 %"]
			"Santé":
				dqe_items = ["Installation et terrassements — forfait — 8 %", "Fondations et structure BA — m³ — 22 %", "Maçonnerie et cloisonnement — m² — 16 %", "Plomberie et équipements sanitaires — forfait — 14 %", "Électricité et courants faibles — forfait — 14 %", "Revêtements, peinture et aménagements — forfait — 26 %"]
			"Équipement marchand":
				dqe_items = ["Installation et terrassements — forfait — 8 %", "Fondations et dallage — m² — 18 %", "Charpente métallique — kg — 24 %", "Couverture et évacuation EP — m² — 16 %", "Réseaux et blocs sanitaires — forfait — 16 %", "Électricité et aménagements des étals — forfait — 18 %"]
			_:
				dqe_items = ["Installation et études — forfait — 8 %", "Terrassements et fondations — forfait — 16 %", "Structure et maçonnerie — forfait — 28 %", "Étanchéité et couverture — m² — 12 %", "Lots techniques et réseaux — forfait — 16 %", "Menuiseries et finitions — forfait — 20 %"]
		var dqe_text := "DÉTAIL QUANTITATIF ESTIMATIF (DQE) — montants indicatifs HT\n"
		var bpu_text := "BORDEREAU DES PRIX UNITAIRES (BPU) — prix indicatifs HT\n"
		dqe_text += "N° | Désignation | Unité | Qté | PU HT | Montant HT\n"
		bpu_text += "N° | Désignation | Unité | Prix unitaire HT\n"
		var dqe_total := 0
		var line_number := 1
		for item in dqe_items:
			var item_parts := item.split(" — ")
			var designation := str(item_parts[0])
			var unit := str(item_parts[1])
			var share := float(str(item_parts[2]).replace("%", "")) / 100.0
			var estimated_amount := int(round(float(budget) * share))
			var reference_rate := 1
			match unit:
				"m³": reference_rate = 18000
				"m²": reference_rate = 12000
				"ml": reference_rate = 25000
				"kg": reference_rate = 1200
				"u": reference_rate = 85000
				_: reference_rate = maxi(estimated_amount, 1)
			var quantity := maxi(1, int(round(float(estimated_amount) / float(reference_rate))))
			var unit_price := maxi(1, int(round(float(estimated_amount) / float(quantity))))
			var line_total := quantity * unit_price
			dqe_total += line_total
			dqe_text += str(line_number).pad_zeros(2) + " | " + designation + " | " + unit + " | " + str(quantity) + " | " + _format_money(unit_price) + " | " + _format_money(line_total) + "\n"
			bpu_text += str(line_number).pad_zeros(2) + " | " + designation + " | " + unit + " | " + _format_money(unit_price) + "\n"
			line_number += 1
		dqe_text += "TOTAL DQE INDICATIF HT : " + _format_money(dqe_total) + "\n"
		dqe_text += "Budget prévisionnel de la consultation : " + _format_money(budget) + ". Quantités simulées pour le jeu ; métrés définitifs à vérifier par le candidat."
		bpu_text += "Les prix unitaires sont des bases indicatives de simulation. Le candidat peut proposer ses propres prix dans son offre."
		var documents := {
			"avis": "Référence : " + reference + "\nAutorité contractante : " + client + "\nObjet : " + str(work["title"]) + "\nLieu d'exécution : " + location + "\nBudget prévisionnel : " + _format_money(budget) + "\nDurée indicative : " + duration + "\nDate limite de remise : J+" + str(deadline_days) + "\nProcédure : " + ("Appel d'offres ouvert" if is_public else "Consultation privée sur invitation") + ".",
			"rc": "RÈGLEMENT DE CONSULTATION\n1. Les offres sont évaluées sur la conformité administrative, la capacité technique et le prix.\n2. Le candidat fournit une lettre de soumission, les informations légales de l'entreprise et les références demandées.\n3. L'offre technique décrit la méthodologie, le planning, l'équipe et les moyens matériels.\n4. L'offre financière comprend le devis quantitatif et estimatif et le bordereau des prix.\n5. Une offre incomplète ou déposée hors délai peut être rejetée.",
			"cctp": "CAHIER DES PRESCRIPTIONS TECHNIQUES\nConsistance : " + str(work["scope"]) + "\nExigences : respect des plans et normes applicables, contrôle des matériaux, traçabilité des essais, sécurité du personnel, protection des riverains et nettoyage du site.\nL'entreprise devra soumettre un planning d'exécution et faire valider les matériaux avant mise en œuvre.",
			"dqe": dqe_text,
			"bpu": bpu_text,
			"admin": "PIÈCES ADMINISTRATIVES À FOURNIR\n• Lettre de soumission signée.\n• Présentation et identification de l'entreprise.\n• Attestation fiscale et sociale (simulation).\n• Déclaration sur l'honneur et absence d'exclusion.\n• Références et attestations de bonne exécution.\n• Liste du personnel clé et CV.\n• Liste du matériel disponible ou mobilisable."
		}
		market_opportunities.append({
			"id": tender_id, "reference": reference, "title": str(work["title"]), "client": client,
			"budget": budget, "duration": duration, "scope": str(work["scope"]), "requirements": qualification,
			"lot": str(work["lot"]), "location": location, "is_public": is_public,
			"procedure": "Appel d'offres ouvert" if is_public else "Consultation privée",
			"deadline_day": game_day + deadline_days, "documents": documents,
			"technical_weight": 65 if is_public else 55, "financial_weight": 35 if is_public else 45
		})
	market_refresh_day = game_day
	_save_game()


func _show_tenders() -> void:
	if market_opportunities.is_empty() or game_day - market_refresh_day >= 30:
		_generate_market_batch()
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "PLATEFORME DES MARCHÉS • KANDORA", 13, ACCENT)
	_add_label(layout, "Avis de consultation et appels d'offres", 27)
	_add_label(layout, "Marchés publics et privés générés selon l'activité économique. Chaque consultation possède ses propres pièces et critères.", 14, TEXT_MUTED)
	_add_label(layout, "Réputation : " + str(reputation) + " / 100  •  Consultations actives : " + str(market_opportunities.size()), 14, ACCENT)
	for tender in market_opportunities:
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
		var illustration := MarketPreview.new()
		illustration.market_type = str(tender.get("lot", "Bâtiment"))
		illustration.seed_value = int(str(tender.get("id", "0")).hash() % 3)
		details.add_child(illustration)
		_add_label(details, "VISUEL DU TYPE D'OUVRAGE À RÉALISER", 10, TEXT_MUTED)
		_add_label(details, str(tender.get("reference", "CONSULTATION")) + " • " + ("MARCHÉ PUBLIC" if bool(tender.get("is_public", false)) else "MARCHÉ PRIVÉ"), 12, ACCENT)
		_add_label(details, str(tender["title"]), 18)
		_add_label(details, str(tender["client"]) + " • " + str(tender.get("location", "Kandora")), 13, TEXT_MUTED)
		_add_label(details, "Estimation : " + _format_money(int(tender["budget"])) + " • Délai : " + str(tender["duration"]) + " • Dépôt : J+" + str(maxi(int(tender.get("deadline_day", game_day)) - game_day, 0)), 13)
		if _has_tender_result(str(tender["id"])):
			_add_label(details, "CANDIDATURE DÉJÀ DÉPOSÉE", 12, TEXT_MUTED)
		else:
			_add_button(details, "OUVRIR LE DOSSIER DE CONSULTATION", Callable(self, "_open_tender").bind(tender))
	_add_button(layout, "ACTUALISER LES MARCHÉS (NOUVELLE CONSULTATION)", _refresh_market, true)
	_add_button(layout, "RETOUR AU SIÈGE", _show_dashboard, true)


func _refresh_market() -> void:
	_generate_market_batch()
	_show_tenders()


func _has_tender_result(tender_id: String) -> bool:
	for result in tender_history:
		if str(result.get("id", "")) == tender_id:
			return true
	return false

func _open_tender(tender: Dictionary) -> void:
	selected_tender = tender
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "DOSSIER DE CONSULTATION • " + str(tender.get("reference", "")), 13, ACCENT)
	_add_label(layout, str(tender["title"]), 25)
	var project_visual := MarketPreview.new()
	project_visual.market_type = str(tender.get("lot", "Bâtiment"))
	project_visual.seed_value = int(str(tender.get("id", "0")).hash() % 3)
	layout.add_child(project_visual)
	_add_label(layout, "VISUEL INDICATIF DE L'OUVRAGE À RÉALISER", 10, TEXT_MUTED)
	_add_label(layout, str(tender.get("procedure", "Consultation")) + " • " + str(tender["client"]), 14, TEXT_MUTED)
	_add_label(layout, "Lieu : " + str(tender.get("location", "Kandora")) + " • Lot : " + str(tender.get("lot", "Travaux")), 13)
	_add_label(layout, "Estimation : " + _format_money(int(tender["budget"])) + " • Délai : " + str(tender["duration"]), 16, ACCENT)
	_add_label(layout, "DATE LIMITE DE DÉPÔT : JOUR " + str(tender.get("deadline_day", game_day + 14)), 13, Color("#F2A900"))
	_add_label(layout, "OBJET ET CONSISTANCE", 16, ACCENT)
	_add_label(layout, str(tender["scope"]), 14, TEXT_MUTED)
	_add_label(layout, "DOSSIER DE CONSULTATION — PIÈCES", 17, ACCENT)
	var documents: Dictionary = tender.get("documents", {})
	var document_titles := [
		["avis", "01 • Avis de marché / avis d'appel d'offres"],
		["rc", "02 • Règlement de consultation (RC)"],
		["cctp", "03 • Cahier des clauses techniques (CCTP)"],
		["dqe", "04 • Détail quantitatif et estimatif (DQE)"],
		["bpu", "05 • Bordereau des prix unitaires (BPU)"],
		["admin", "06 • Liste des pièces administratives"]
	]
	for document in document_titles:
		_add_document_card(layout, str(document[1]), str(documents.get(str(document[0]), "Pièce non disponible.")))
	_add_label(layout, "PROJET DE MÉMOIRE TECHNIQUE — " + company_name, 18, ACCENT)
	_add_label(layout, "Candidat : " + company_name + " • Responsable : " + player_name + " • Domaine : " + specialty, 13, TEXT_MUTED)
	_add_label(layout, "1. Compréhension et méthodologie", 14, ACCENT)
	_add_label(layout, "L'entreprise prévoit une visite et une reconnaissance du site, la validation des plans et des quantités, l'installation de chantier, l'approvisionnement contrôlé, l'exécution par séquences, les autocontrôles et la réception contradictoire. Méthode adaptée à : " + str(tender["scope"]), 12, TEXT_MUTED)
	var team_summary := ""
	for staff_id in hired_candidates:
		for candidate in CANDIDATES:
			if str(candidate.get("id", "")) == str(staff_id):
				team_summary += str(candidate.get("name", "Collaborateur")) + " — " + str(candidate.get("role", "Personnel")) + "; "
	if team_summary.is_empty():
		team_summary = "Aucun personnel recruté à ce jour. Le renforcement de l'encadrement est nécessaire."
	_add_label(layout, "2. Organisation et personnel clé", 14, ACCENT)
	_add_label(layout, team_summary, 12, TEXT_MUTED)
	var equipment_summary := ""
	for equipment in EQUIPMENT:
		equipment_summary += str(equipment.get("name", "Engin")) + " (location mobilisable); "
	_add_label(layout, "3. Moyens matériels mobilisables", 14, ACCENT)
	_add_label(layout, equipment_summary, 12, TEXT_MUTED)
	_add_label(layout, "4. Planning prévisionnel et contrôle qualité", 14, ACCENT)
	_add_label(layout, "La durée contractuelle proposée est de " + str(tender["duration"]) + ". Le planning détaillé sera calé après ordre de service. Les contrôles porteront sur les matériaux, implantations, niveaux, essais, conformité des ouvrages, sécurité et levée des réserves.", 12, TEXT_MUTED)
	_add_label(layout, "5. Expérience et références", 14, ACCENT)
	_add_label(layout, str(projects.size()) + " chantier(s) figurent actuellement dans le portefeuille de l'entreprise. La commission tiendra compte de l'expérience réellement acquise dans la simulation.", 12, TEXT_MUTED)
	_add_label(layout, "EXIGENCES DE QUALIFICATION", 16, ACCENT)
	_add_label(layout, str(tender["requirements"]), 13, TEXT_MUTED)
	_add_label(layout, "CONSTITUTION DE TON OFFRE TECHNIQUE", 18, ACCENT)
	_add_label(layout, "Le dossier de candidature sera évalué sur les éléments suivants :", 13, TEXT_MUTED)
	tender_dossier_checks.clear()
	_add_label(layout, "PIÈCES À JOINDRE À TA PROPOSITION TECHNIQUE", 14, ACCENT)
	for item_text in [
		"Méthodologie détaillée et compréhension du chantier",
		"Planning d'exécution et calendrier de mobilisation",
		"Organigramme, CV et disponibilité du personnel clé",
		"Liste des engins et matériels mobilisables",
		"Références de travaux similaires / attestations",
		"Plan qualité, hygiène, sécurité et environnement"
	]:
		var check := CheckBox.new()
		check.text = item_text
		check.add_theme_font_size_override("font_size", 13)
		check.custom_minimum_size.y = 42
		layout.add_child(check)
		tender_dossier_checks.append(check)
	_add_label(layout, "PIÈCES ADMINISTRATIVES", 14, ACCENT)
	for item_text in [
		"Lettre de soumission et identification de l'entreprise",
		"Attestations fiscales/sociales et déclaration sur l'honneur"
	]:
		var admin_check := CheckBox.new()
		admin_check.text = item_text
		admin_check.add_theme_font_size_override("font_size", 13)
		admin_check.custom_minimum_size.y = 42
		layout.add_child(admin_check)
		tender_dossier_checks.append(admin_check)
	_add_label(layout, "• Compréhension du projet et méthodologie d'exécution.\n• Organigramme, CV et disponibilité du personnel clé.\n• Matériel propre ou mobilisable et planning de mobilisation.\n• Références de travaux similaires et expérience.\n• Plan qualité, hygiène, sécurité et environnement.\n• Pièces administratives et conformité de l'entreprise.", 13)
	_add_label(layout, "Pondération : technique " + str(tender.get("technical_weight", 65)) + " % • financier " + str(tender.get("financial_weight", 35)) + " %", 13, ACCENT)
	_add_label(layout, "OFFRE FINANCIÈRE", 17, ACCENT)
	_add_label(layout, "Choisis ton positionnement. Le prix le plus bas ne garantit pas l'attribution : la conformité et la qualité technique comptent aussi.", 13, TEXT_MUTED)
	bid_discount_select = OptionButton.new()
	for option in ["Prix agressif — 85 %", "Prix compétitif — 90 %", "Prix équilibré — 95 %", "Au budget — 100 %", "Prix élevé — 105 %"]:
		bid_discount_select.add_item(option)
	bid_discount_select.custom_minimum_size.y = 52
	bid_discount_select.select(2)
	layout.add_child(bid_discount_select)
	var bid_amount := int(int(tender["budget"]) * float(BID_FACTORS[2]))
	bid_preview_label = _add_label(layout, "Montant de l'offre : " + _format_money(bid_amount), 21, ACCENT)
	bid_discount_select.item_selected.connect(_update_bid_preview)
	_add_button(layout, "CONSTITUER ET DÉPOSER LE DOSSIER", _submit_tender)
	_add_button(layout, "RETOUR AUX MARCHÉS", _show_tenders, true)


func _submit_tender() -> void:
	if selected_tender.is_empty():
		_show_tenders()
		return
	var tender_id := str(selected_tender["id"])
	if _has_tender_result(tender_id):
		_show_tenders()
		return
	if game_day > int(selected_tender.get("deadline_day", game_day + 1)):
		var late_result := {"id": tender_id, "title": str(selected_tender["title"]), "bid": 0, "player_score": 0.0, "competitor_score": 0.0, "won": false, "reason": "Dossier déposé hors délai", "status": "Rejet administratif"}
		tender_history.append(late_result)
		_save_game()
		_show_tender_result(late_result)
		return
	var budget := int(selected_tender["budget"])
	var factor := float(BID_FACTORS[bid_discount_select.selected])
	var bid_amount := int(float(budget) * factor)
	var is_public := bool(selected_tender.get("is_public", false))
	var relevant_staff := 0
	for staff_id in hired_candidates:
		for candidate in CANDIDATES:
			if str(candidate.get("id", "")) == str(staff_id):
				var role := str(candidate.get("role", "")).to_lower()
				if role.contains("travaux") or role.contains("ingénieur") or role.contains("maçon") or role.contains("chef"):
					relevant_staff += 1
	var dossier_completed := 0
	var technical_documents := 0
	var administrative_documents := 0
	for check_index in range(tender_dossier_checks.size()):
		if tender_dossier_checks[check_index].button_pressed:
			dossier_completed += 1
			if check_index < 6:
				technical_documents += 1
			else:
				administrative_documents += 1
	var administrative_score := 52.0 + float(administrative_documents) * 24.0 + randf_range(-3.0, 5.0)
	var technical_score := 28.0 + float(technical_documents) * 6.0 + minf(float(relevant_staff) * 8.0, 24.0) + float(reputation) * 0.12
	technical_score += minf(float(projects.size()) * 2.5, 10.0) + randf_range(-5.0, 7.0)
	if hired_candidates.is_empty():
		technical_score -= 12.0
	technical_score = clampf(technical_score, 0.0, 100.0)
	var compliance_threshold := 88.0 if is_public else 72.0
	var required_documents := 7 if is_public else 5
	var compliant := administrative_score >= compliance_threshold and dossier_completed >= required_documents and (not is_public or relevant_staff > 0)
	var competitor_bid := float(budget) * randf_range(0.86, 1.04)
	var competitor_technical := randf_range(62.0, 91.0)
	var financial_score := clampf(100.0 - ((float(bid_amount) / float(budget)) - 0.75) * 200.0, 0.0, 100.0)
	var competitor_financial := clampf(100.0 - ((competitor_bid / float(budget)) - 0.75) * 200.0, 0.0, 100.0)
	var technical_weight := float(selected_tender.get("technical_weight", 65)) / 100.0
	var financial_weight := float(selected_tender.get("financial_weight", 35)) / 100.0
	var player_score := technical_score * technical_weight + financial_score * financial_weight
	var competitor_score := competitor_technical * technical_weight + competitor_financial * financial_weight
	var won := compliant and player_score >= competitor_score and randf() > 0.12
	var rejection_reason := "Dossier incomplet : pièces administratives, références ou documents techniques manquants" if not compliant else "Offre concurrente mieux classée"
	if won:
		reputation = mini(reputation + 5, 100)
		var advance_payment := int(round(float(bid_amount) * 0.10))
		projects.append({
			"id": tender_id, "title": str(selected_tender["title"]), "client": str(selected_tender.get("client", "Client public")), "contract_amount": bid_amount, "contract_day": game_day,
			"phase": 0, "expenses": 0, "advance_received": advance_payment,
			"revenue_certified": advance_payment, "revenue_received": advance_payment,
			"payment_ledger": [{"label": "Avance de démarrage", "amount": advance_payment, "certified_day": game_day, "due_day": game_day, "paid_day": game_day, "status": "paid"}],
			"status": "En préparation", "planned_days": 120, "elapsed_days": 0, "penalty_paid_days": 0,
			"penalties_paid": 0, "assigned_staff": [], "assigned_equipment": [], "broken_equipment": [],
			"phase_work_progress": 0, "operating_ledger": [], "site_diary": []
		})
		cash_balance += advance_payment
	var result := {
		"id": tender_id, "title": str(selected_tender["title"]), "bid": bid_amount,
		"player_score": snappedf(player_score, 0.1), "competitor_score": snappedf(competitor_score, 0.1),
		"technical_score": snappedf(technical_score, 0.1), "administrative_score": snappedf(administrative_score, 0.1), "dossier_pieces": dossier_completed,
		"won": won, "reason": "" if won else rejection_reason,
		"status": "Marché attribué" if won else ("Rejet administratif" if not compliant else "Offre non retenue")
	}
	tender_history.append(result)
	_save_game()
	_show_tender_result(result)


func _show_tender_result(result: Dictionary) -> void:
	_clear_screen()
	var layout := _make_layout()
	var won := bool(result["won"])
	_add_label(layout, "PROCÈS-VERBAL D'OUVERTURE ET D'ÉVALUATION", 13, ACCENT)
	_add_label(layout, "MARCHÉ ATTRIBUÉ" if won else "CANDIDATURE NON RETENUE", 27, Color("#79C99A") if won else TEXT_MAIN)
	var pv_body := "CONSULTATION : " + str(result.get("title", "Marché")) + "\nRÉFÉRENCE : " + str(result.get("id", "")) + "\nDATE DE SÉANCE : Jour " + str(game_day) + "\n\nOFFRE DU CANDIDAT : " + _format_money(int(result.get("bid", 0))) + "\nNOTE TECHNIQUE : " + str(result.get("technical_score", 0.0)) + " / 100\nCONFORMITÉ ADMINISTRATIVE : " + str(result.get("administrative_score", 0.0)) + " / 100\nNOTE GLOBALE : " + str(result.get("player_score", 0.0)) + " / 100\n\nDÉCISION : " + str(result.get("status", "")) + "\nMOTIF : " + str(result.get("reason", "Offre classée première selon les critères simulés.")) + "\n\nLe présent procès-verbal consigne le résultat de la commission simulée."
	_add_document_card(layout, "PROCÈS-VERBAL • " + str(result.get("id", "")).to_upper(), pv_body, "PRÉSIDENT DE LA COMMISSION • SIGNATURE")
	_add_label(layout, str(result["title"]), 19)
	_add_label(layout, "Offre déposée : " + _format_money(int(result["bid"])), 16)
	_add_label(layout, "Note technique : " + str(result.get("technical_score", 0.0)) + " / 100", 14)
	_add_label(layout, "Conformité administrative : " + str(result.get("administrative_score", 0.0)) + " / 100", 14)
	_add_label(layout, "Note globale : " + str(result["player_score"]) + " / 100", 16, ACCENT)
	_add_label(layout, "Note du concurrent : " + str(result["competitor_score"]) + " / 100", 14)
	if won:
		_add_label(layout, "La commission simulée retient ton offre. Le contrat entre dans ton portefeuille. L'avance de démarrage est créditée ; le solde sera payé selon l'avancement et les situations de travaux.", 14, TEXT_MUTED)
	else:
		_add_label(layout, "Motif de la décision : " + str(result.get("reason", "Offre non retenue")), 14, TEXT_MUTED)
		_add_label(layout, "Tu peux renforcer ton équipe, tes références, tes moyens ou revoir ton prix avant une prochaine consultation.", 13, TEXT_MUTED)
	_add_button(layout, "CONSULTER LES AUTRES MARCHÉS", _show_tenders)
	_add_button(layout, "RETOUR AU SIÈGE", _show_dashboard, true)


func _update_bid_preview(index: int) -> void:
	if selected_tender.is_empty() or bid_preview_label == null:
		return
	var budget := int(selected_tender["budget"])
	var bid_amount := int(float(budget) * float(BID_FACTORS[index]))
	bid_preview_label.text = "Montant de l'offre : " + _format_money(bid_amount)


func _show_suppliers() -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "APPROVISIONNEMENT • FOURNISSEURS", 13, ACCENT)
	_add_label(layout, "Achats et gestion du stock", 28)
	_add_label(layout, "Achète les matériaux avant de lancer les phases de chantier. Chaque achat débite immédiatement la trésorerie.", 14, TEXT_MUTED)
	_add_label(layout, "Trésorerie : " + _format_money(cash_balance), 17, ACCENT)
	_add_label(layout, "STOCK DISPONIBLE", 13, ACCENT)
	for material in MATERIALS:
		var material_id := str(material["id"])
		_add_label(layout, str(material["name"]) + " : " + str(int(inventory.get(material_id, 0))) + " " + str(material["unit"]), 14)
	_add_label(layout, "HISTORIQUE DES ACHATS • PIÈCES JUSTIFICATIVES", 13, ACCENT)
	if purchase_ledger.is_empty():
		_add_label(layout, "Aucun achat enregistré.", 13, TEXT_MUTED)
	else:
		for purchase_index in range(purchase_ledger.size()):
			var purchase: Dictionary = purchase_ledger[purchase_index]
			var invoice_body := "FACTURE FOURNISSEUR N° ACH-" + str(purchase_index + 1).pad_zeros(4) + "\nFOURNISSEUR : " + str(purchase.get("supplier", "Fournisseur")) + "\nCLIENT : " + company_name + "\nDATE : Jour " + str(game_day) + "\n\nDÉSIGNATION : " + str(purchase.get("material", "Matériau")) + "\nQUANTITÉ : " + str(purchase.get("quantity", 0)) + " " + str(purchase.get("unit", "")) + "\nPRIX UNITAIRE : " + _format_money(int(purchase.get("unit_price", 0))) + "\nTOTAL TTC : " + _format_money(int(purchase.get("total", 0))) + "\n\nRèglement : achat réglé comptant dans la simulation."
			_add_document_card(layout, "FACTURE D'ACHAT • ACH-" + str(purchase_index + 1).pad_zeros(4), invoice_body)
	_add_label(layout, "FOURNISSEURS DISPONIBLES", 13, ACCENT)
	for material in MATERIALS:
		var card := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = PANEL
		style.set_corner_radius_all(12)
		style.content_margin_left = 14
		style.content_margin_right = 14
		style.content_margin_top = 12
		style.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", style)
		layout.add_child(card)
		var details := VBoxContainer.new()
		card.add_child(details)
		_add_label(details, str(material["name"]) + " • " + str(material["supplier"]), 16)
		_add_label(details, _format_money(int(material["price"])) + " / " + str(material["unit"]), 13, TEXT_MUTED)
		var quantity := SpinBox.new()
		quantity.min_value = 1
		quantity.max_value = 10000
		quantity.value = 1
		quantity.step = 1
		quantity.custom_minimum_size.y = 48
		details.add_child(quantity)
		var buy_button := Button.new()
		buy_button.text = "ACHETER"
		buy_button.custom_minimum_size.y = 48
		buy_button.pressed.connect(_purchase_material.bind(material, quantity))
		details.add_child(buy_button)
	_add_button(layout, "RETOUR AU SIÈGE", _show_dashboard, true)

func _purchase_material(material: Dictionary, quantity_control: SpinBox) -> void:
	var quantity := int(quantity_control.value)
	var material_id := str(material["id"])
	var unit_price := int(material["price"])
	var total := quantity * unit_price
	if quantity <= 0 or cash_balance < total:
		var warning := AcceptDialog.new()
		warning.title = "Achat impossible"
		warning.dialog_text = "La trésorerie est insuffisante pour cet achat."
		add_child(warning)
		warning.popup_centered()
		return
	cash_balance -= total
	inventory[material_id] = int(inventory.get(material_id, 0)) + quantity
	inventory_value[material_id] = int(inventory_value.get(material_id, 0)) + total
	purchase_ledger.append({
		"material": str(material["name"]),
		"supplier": str(material["supplier"]),
		"quantity": quantity,
		"unit": str(material["unit"]),
		"unit_price": unit_price,
		"total": total
	})
	_save_game()
	_show_suppliers()


func _calculate_phase_costs(total: int) -> Dictionary:
	var result: Dictionary = {}
	var allocated := 0
	for index in range(COST_SPLITS.size()):
		var split: Dictionary = COST_SPLITS[index]
		var amount := total - allocated if index == COST_SPLITS.size() - 1 else int(round(float(total) * float(split["share"])))
		result[str(split["name"])] = amount
		allocated += amount
	return result


func _show_projects() -> void:
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "EXPLOITATION • SUIVI DES TRAVAUX", 13, ACCENT)
	_add_label(layout, "Mon portefeuille de chantiers", 28)
	_add_label(layout, "Trésorerie disponible : " + _format_money(cash_balance), 17, ACCENT)
	_add_label(layout, "Jour de simulation : " + str(game_day), 13, TEXT_MUTED)
	if projects.is_empty():
		_add_label(layout, "Aucun chantier attribué pour le moment. Remporte un appel d'offres pour lancer ton premier projet.", 15, TEXT_MUTED)
	else:
		for i in range(projects.size()):
			var project: Dictionary = projects[i]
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
			var phase_index := int(project.get("phase", 0))
			var progress := 100 if phase_index >= PROJECT_PHASES.size() else mini(phase_index * 25 + int(round(float(mini(int(project.get("phase_work_progress", 0)), 28)) / 28.0 * 25.0)), 99)
			var planned_days := int(project.get("planned_days", 120))
			var elapsed_days := int(project.get("elapsed_days", 0))
			var delay := maxi(elapsed_days - planned_days, 0)
			_add_label(details, str(project.get("title", "Chantier")), 18)
			_add_label(details, str(project.get("status", "En préparation")) + " • " + str(progress) + " %", 14, ACCENT)
			var progress_bar := ProgressBar.new()
			progress_bar.min_value = 0
			progress_bar.max_value = 100
			progress_bar.value = progress
			progress_bar.show_percentage = false
			progress_bar.custom_minimum_size = Vector2(0, 10)
			details.add_child(progress_bar)
			_add_label(details, "Marché : " + _format_money(int(project.get("contract_amount", 0))) + " • Dépenses : " + _format_money(int(project.get("expenses", 0))), 12)
			_add_label(details, "Délai : " + str(elapsed_days) + " / " + str(planned_days) + " jours • " + ("Retard : " + str(delay) + " j" if delay > 0 else "Dans le délai"), 12, Color("#FF9B83") if delay > 0 else TEXT_MUTED)
			_add_button(details, "OUVRIR LE CHANTIER", Callable(self, "_open_project").bind(i))
	_add_button(layout, "RETOUR AU SIÈGE", _show_dashboard, true)

func _project_plan_kind(project: Dictionary) -> String:
	var title := str(project.get("title", "")).to_lower()
	if title.contains("voie") or title.contains("route") or title.contains("chaussée") or title.contains("assainissement"):
		return "road"
	if title.contains("école") or title.contains("scolaire"):
		return "school"
	if title.contains("santé") or title.contains("sante") or title.contains("centre de santé"):
		return "health"
	return "building"


func _project_document_register(project: Dictionary) -> Array:
	var docs: Array = []
	var contract_day := int(project.get("contract_day", 1))
	docs.append({"id": "plan_2d", "title": "Plan architectural 2D", "day": contract_day, "detail": "Plan de principe • RDC"})
	docs.append({"id": "model_3d", "title": "Maquette architecturale 3D", "day": contract_day, "detail": "Maquette volumétrique • vue éclatée"})
	docs.append({"id": "dqe", "title": "Détail quantitatif et estimatif", "day": contract_day, "detail": "DQE • répartition prévisionnelle"})
	docs.append({"id": "bpu", "title": "Bordereau des prix unitaires", "day": contract_day, "detail": "BPU • prix forfaitaires de principe"})
	var contract_exists := false
	for case_item in incoming_cases:
		if str(project.get("id", "")) == "client_" + str(case_item.get("id", "")) and str(case_item.get("status", "")).begins_with("Contrat signé"):
			contract_exists = true
			break
	if not contract_exists:
		for result in tender_history:
			if str(result.get("id", "")) == str(project.get("id", "")) and bool(result.get("won", false)):
				contract_exists = true
				break
	if contract_exists:
		docs.append({"id": "contract", "title": "Marché / contrat signé", "day": contract_day, "detail": "Pièce contractuelle"})
		docs.append({"id": "service_order", "title": "Ordre de service", "day": contract_day, "detail": "Instruction de démarrage"})
	var diary: Array = project.get("site_diary", [])
	for i in range(diary.size()):
		var entry: Dictionary = diary[i]
		docs.append({"id": "diary_" + str(i), "title": "Compte rendu • " + str(entry.get("title", "Journal de chantier")), "day": int(entry.get("day", 0)), "detail": str(entry.get("description", ""))})
	var payments: Array = project.get("payment_ledger", [])
	for i in range(payments.size()):
		var payment: Dictionary = payments[i]
		docs.append({"id": "payment_" + str(i), "title": "Situation de travaux • " + str(payment.get("label", "Règlement")), "day": int(payment.get("certified_day", payment.get("due_day", contract_day))), "detail": "Montant : " + _format_money(int(payment.get("amount", 0)))})
	if int(project.get("phase", 0)) >= PROJECT_PHASES.size():
		docs.append({"id": "reception", "title": "Procès-verbal de réception", "day": game_day, "detail": "Réception • chantier achevé"})
	docs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("day", 0)) < int(b.get("day", 0)))
	return docs


func _show_project_documents(project_index: int) -> void:
	if project_index < 0 or project_index >= projects.size():
		_show_projects()
		return
	var project: Dictionary = projects[project_index]
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "ARCHIVES • DOSSIER DU CHANTIER", 13, ACCENT)
	_add_label(layout, str(project.get("title", "Projet")), 26)
	_add_label(layout, "Pièces classées par date de création ou d’enregistrement • Jour de simulation", 12, TEXT_MUTED)
	for document in _project_document_register(project):
		var day_label := "JOUR " + str(int(document.get("day", 0))).pad_zeros(3)
		_add_button(layout, day_label + "  •  " + str(document.get("title", "Document")) + "\n" + str(document.get("detail", "")), Callable(self, "_show_project_document").bind(project_index, str(document.get("id", ""))), true)
	_add_button(layout, "RETOUR AU CHANTIER", Callable(self, "_open_project").bind(project_index), true)


func _show_project_document(project_index: int, document_id: String) -> void:
	if project_index < 0 or project_index >= projects.size():
		_show_projects()
		return
	var project: Dictionary = projects[project_index]
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "PIÈCE DU MARCHÉ • " + str(project.get("title", "Projet")), 13, ACCENT)
	var kind := _project_plan_kind(project)
	if document_id == "plan_2d":
		_add_label(layout, "PLAN ARCHITECTURAL 2D • A-01", 22)
		_add_label(layout, "Plan de principe avec distribution fonctionnelle, ouvertures, cotations indicatives et cartouche.", 12, TEXT_MUTED)
		var plan := Control.new()
		plan.set_script(load("res://scripts/project_plan_2d.gd"))
		plan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		plan.custom_minimum_size = Vector2(0, 560)
		layout.add_child(plan)
		plan.call("configure", str(project.get("title", "Projet")), str(project.get("client", "Maître d’ouvrage")), kind)
	elif document_id == "model_3d":
		_add_label(layout, "MAQUETTE ARCHITECTURALE 3D • VOLUMÉTRIE", 22)
		_add_label(layout, "Vue en coupe sans toiture pour lire les espaces intérieurs et les circulations.", 12, TEXT_MUTED)
		var viewport_container := SubViewportContainer.new()
		viewport_container.stretch = true
		viewport_container.custom_minimum_size = Vector2(0, 480)
		viewport_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var viewport := SubViewport.new()
		viewport.size = Vector2i(1100, 650)
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		viewport_container.add_child(viewport)
		var model := Node3D.new()
		model.set_script(load("res://scripts/project_plan_3d.gd"))
		viewport.add_child(model)
		model.call("configure", str(project.get("title", "Projet")), kind)
		layout.add_child(viewport_container)
		var model_controls := HBoxContainer.new()
		model_controls.add_theme_constant_override("separation", 8)
		layout.add_child(model_controls)
		_add_button(model_controls, "ROTATION ↶", Callable(model, "rotate_view").bind(-0.35), true)
		_add_button(model_controls, "ROTATION ↷", Callable(model, "rotate_view").bind(0.35), true)
		_add_button(model_controls, "ZOOM +", Callable(model, "zoom_view").bind(-7.0), true)
		_add_button(model_controls, "ZOOM −", Callable(model, "zoom_view").bind(7.0), true)
		_add_label(layout, "Maquette conceptuelle : matériaux, dimensions et équipements à confirmer par les études techniques.", 11, TEXT_MUTED)
	elif document_id == "dqe":
		_add_label(layout, "DQE • DÉTAIL QUANTITATIF ET ESTIMATIF", 22)
		_add_project_dqe_bpu(layout, project)
	elif document_id == "bpu":
		_add_label(layout, "BPU • BORDEREAU DES PRIX UNITAIRES", 22)
		var rows: Array = []
		var amount := int(project.get("contract_amount", 0))
		var rate_total := 0.0
		for phase in PROJECT_PHASES:
			rate_total += float(phase.get("cost_rate", 0.0))
		var allocated := 0
		for i in range(PROJECT_PHASES.size()):
			var phase: Dictionary = PROJECT_PHASES[i]
			var price := amount - allocated if i == PROJECT_PHASES.size() - 1 else int(round(float(amount) * float(phase.get("cost_rate", 0.0)) / maxf(rate_total, 0.001)))
			allocated += price
			rows.append([str(phase.get("name", "Prestation")), "Forfait", _format_money(price)])
		_add_document_table(layout, "BORDEREAU DES PRIX • ESTIMATION DE PRINCIPE", ["Désignation", "Unité", "Prix forfaitaire"], rows)
	elif document_id == "contract":
		var contract_found := false
		for case_item in incoming_cases:
			if str(project.get("id", "")) == "client_" + str(case_item.get("id", "")):
				_add_signed_contract_sheet(layout, case_item)
				contract_found = true
				break
		if not contract_found:
			_add_document_card(layout, "ACTE D’ENGAGEMENT • " + str(project.get("id", "")).to_upper(), "MAÎTRE D’OUVRAGE : " + str(project.get("client", "Client")) + "\nENTREPRISE : " + company_name + "\nOBJET : " + str(project.get("title", "Travaux")) + "\nMONTANT DU MARCHÉ : " + _format_money(int(project.get("contract_amount", 0))) + "\n\nL’offre a été retenue et le marché est attribué à l’entreprise dans le cadre de la simulation.", "SIGNATURES DES PARTIES • DATE")
	elif document_id == "service_order":
		_add_document_card(layout, "ORDRE DE SERVICE • " + str(project.get("id", "")).to_upper(), "MAÎTRE D’OUVRAGE : " + str(project.get("client", "Client")) + "\nENTREPRISE : " + company_name + "\nOBJET : " + str(project.get("title", "Travaux")) + "\nDATE : JOUR " + str(int(project.get("contract_day", 1))) + "\n\nLe présent ordre de service autorise le démarrage des prestations prévues au marché, sous réserve des conditions contractuelles et de la disponibilité du site.", "MAÎTRE D’OUVRAGE • DATE ET VISA")
	elif document_id.begins_with("diary_"):
		var diary_index := int(document_id.trim_prefix("diary_"))
		var diary: Array = project.get("site_diary", [])
		if diary_index >= 0 and diary_index < diary.size():
			var entry: Dictionary = diary[diary_index]
			_add_document_card(layout, "JOURNAL DE CHANTIER • JOUR " + str(entry.get("day", 0)), str(entry.get("title", "Compte rendu")) + "\n\n" + str(entry.get("description", "")), "CONDUCTEUR DE TRAVAUX • VISA")
	elif document_id.begins_with("payment_"):
		var payment_index := int(document_id.trim_prefix("payment_"))
		var payments: Array = project.get("payment_ledger", [])
		if payment_index >= 0 and payment_index < payments.size():
			var payment: Dictionary = payments[payment_index]
			_add_document_card(layout, "SITUATION DE TRAVAUX", "OPÉRATION : " + str(project.get("title", "Travaux")) + "\nDÉSIGNATION : " + str(payment.get("label", "Situation")) + "\nDATE DE CERTIFICATION : JOUR " + str(payment.get("certified_day", 0)) + "\nMONTANT : " + _format_money(int(payment.get("amount", 0))) + "\nSTATUT : " + ("RÉGLÉ" if str(payment.get("status", "")) == "paid" else "À RÉGLER"), "ENTREPRISE • MAÎTRE D’ŒUVRE • VISA")
	elif document_id == "reception":
		_add_reception_minutes(layout, project)
	_add_button(layout, "RETOUR AU REGISTRE DOCUMENTAIRE", Callable(self, "_show_project_documents").bind(project_index), true)
	_add_button(layout, "RETOUR AU CHANTIER", Callable(self, "_open_project").bind(project_index), true)


func _show_project_site_3d(project_index: int) -> void:
	if project_index < 0 or project_index >= projects.size():
		_show_projects()
		return
	current_site_project_index = project_index
	_show_site_3d()


func _open_project(project_index: int) -> void:
	if project_index < 0 or project_index >= projects.size():
		_show_projects()
		return
	var project: Dictionary = projects[project_index]
	var phase_index := int(project.get("phase", 0))
	var contract_amount := int(project.get("contract_amount", 0))
	var expenses := int(project.get("expenses", 0))
	var revenue_received := int(project.get("revenue_received", 0))
	_clear_screen()
	var layout := _make_layout()
	_add_label(layout, "CHANTIER • TABLEAU DE BORD", 13, ACCENT)
	_add_label(layout, str(project.get("title", "Chantier")), 27)
	_add_label(layout, "Montant du marché : " + _format_money(contract_amount), 16, ACCENT)
	_add_button(layout, "VISITER CE CHANTIER EN 3D", Callable(self, "_show_project_site_3d").bind(project_index), true)
	_add_button(layout, "OUVRIR LE REGISTRE DOCUMENTAIRE", Callable(self, "_show_project_documents").bind(project_index), true)
	_add_label(layout, "DOSSIER TECHNIQUE ET FINANCIER • PIÈCES DU MARCHÉ", 13, ACCENT)
	_add_project_dqe_bpu(layout, project)
	var overall_progress := 100 if phase_index >= PROJECT_PHASES.size() else mini(phase_index * 25 + int(round(float(mini(int(project.get("phase_work_progress", 0)), 28)) / 28.0 * 25.0)), 99)
	_add_label(layout, "Avancement physique estimé : " + str(overall_progress) + " %", 18)
	var overall_bar := ProgressBar.new()
	overall_bar.min_value = 0
	overall_bar.max_value = 100
	overall_bar.value = overall_progress
	overall_bar.show_percentage = true
	overall_bar.custom_minimum_size = Vector2(0, 18)
	layout.add_child(overall_bar)
	if phase_index < PROJECT_PHASES.size():
		var current_productivity_bonus := _calculate_productivity_bonus(project)
		_add_label(layout, "Production de la phase : " + str(int(project.get("phase_work_progress", 0))) + " / 28 jours productifs", 14, ACCENT)
		_add_label(layout, "Bonus de productivité équipe + engins : +" + str(current_productivity_bonus) + " jour(s) productif(s) par semaine", 13, TEXT_MUTED)
	_add_label(layout, "Dépenses cumulées : " + _format_money(expenses), 14)
	_add_label(layout, "Avance client encaissée : " + _format_money(int(project.get("advance_received", 0))), 14)
	_add_label(layout, "Travaux certifiés : " + _format_money(int(project.get("revenue_certified", revenue_received))), 14)
	_add_label(layout, "Encaissements cumulés : " + _format_money(revenue_received), 14)
	var project_receivables := 0
	for payment in project.get("payment_ledger", []):
		if str(payment.get("status", "pending")) != "paid":
			project_receivables += int(payment.get("amount", 0))
	_add_label(layout, "Créances clients : " + _format_money(project_receivables), 14, ACCENT)
	var project_payment_ledger: Array = project.get("payment_ledger", [])
	if not project_payment_ledger.is_empty():
		_add_label(layout, "ÉCHÉANCIER DES RÈGLEMENTS", 13, ACCENT)
		for payment in project_payment_ledger:
			var payment_status := "Encaissé au jour " + str(payment.get("paid_day", 0)) if str(payment.get("status", "pending")) == "paid" else ("Litige en cours" if str(payment.get("status", "")) == "disputed" else ("En retard" if _is_client_payment_overdue(payment) else "À recevoir au jour " + str(payment.get("payment_day", payment.get("due_day", 0)))))
			_add_label(layout, str(payment.get("label", "Situation")) + " • " + _format_money(int(payment.get("amount", 0))) + " • " + payment_status, 12, Color("#FF9B83") if payment_status == "En retard" or str(payment.get("status", "")) == "disputed" else TEXT_MUTED)
			if str(payment.get("status", "pending")) != "paid" and int(payment.get("due_day", game_day + 1)) < game_day and not bool(payment.get("is_guarantee", false)):
				_add_label(layout, "Relances : " + str(int(payment.get("reminders", 0))) + " • " + ("Litige ouvert" if str(payment.get("status", "")) == "disputed" else "Client en retard"), 12, Color("#FF9B83"))
				if str(payment.get("status", "")) != "disputed" and int(payment.get("reminders", 0)) < 2:
					_add_button(layout, "RELANCER CE RÈGLEMENT", Callable(self, "_remind_client_payment").bind(project_index, int(project_payment_ledger.find(payment))), true)
				if int(payment.get("reminders", 0)) >= 1 and str(payment.get("status", "")) != "disputed":
					_add_button(layout, "OUVRIR UN LITIGE", Callable(self, "_open_payment_dispute").bind(project_index, int(project_payment_ledger.find(payment))), true)
	var client_actions: Array = project.get("client_action_ledger", [])
	if not client_actions.is_empty():
		_add_label(layout, "SUIVI DES RELANCES ET LITIGES", 13, ACCENT)
		for action in client_actions:
			var action_line := "Jour " + str(action.get("day", 0)) + " • " + str(action.get("type", "Action"))
			if int(action.get("amount", 0)) > 0:
				action_line += " • Frais " + _format_money(int(action.get("amount", 0)))
			if not str(action.get("payment", "")).is_empty():
				action_line += " • " + str(action.get("payment", ""))
			_add_label(layout, action_line, 12, TEXT_MUTED)
	_add_label(layout, "Trésorerie disponible : " + _format_money(cash_balance), 16, ACCENT)
	var planned_days := int(project.get("planned_days", 120))
	var elapsed_days := int(project.get("elapsed_days", 0))
	var delay_days := maxi(elapsed_days - planned_days, 0)
	_add_label(layout, "PLANNING DU CHANTIER", 13, ACCENT)
	_add_label(layout, "Durée contractuelle : " + str(planned_days) + " jours • Temps écoulé : " + str(elapsed_days) + " jours", 14)
	_add_label(layout, "Retard : " + str(delay_days) + " jour(s) • Pénalités déjà payées : " + _format_money(int(project.get("penalties_paid", 0))), 13, Color("#FF9B83") if delay_days > 0 else TEXT_MUTED)
	_add_button(layout, "SIMULER 7 JOURS DE TRAVAUX", Callable(self, "_advance_project_days").bind(project_index))
	_add_label(layout, "Chaque semaine simulée ajoute 7 jours de base, plus le bonus de productivité de l’équipe et des engins affectés. Une phase demande 28 jours productifs.", 12, TEXT_MUTED)
	_add_label(layout, "JOURNAL DE CHANTIER", 13, ACCENT)
	var site_diary: Array = project.get("site_diary", [])
	if site_diary.is_empty():
		_add_label(layout, "Aucune activité enregistrée. Simule une semaine de travaux pour créer le premier compte rendu.", 12, TEXT_MUTED)
	else:
		for diary_index in range(maxi(site_diary.size() - 8, 0), site_diary.size()):
			var diary_entry: Dictionary = site_diary[diary_index]
			_add_label(layout, "JOUR " + str(diary_entry.get("day", 0)) + " • " + str(diary_entry.get("title", "Compte rendu")), 12, ACCENT)
			_add_label(layout, str(diary_entry.get("description", "")), 12, TEXT_MUTED)
	_add_label(layout, "ÉQUIPE AFFECTÉE", 13, ACCENT)
	var assigned_staff: Array = project.get("assigned_staff", [])
	if assigned_staff.is_empty():
		_add_label(layout, "Aucun salarié affecté à ce chantier.", 13, TEXT_MUTED)
	else:
		for staff_id in assigned_staff:
			for candidate in CANDIDATES:
				if str(candidate["id"]) == str(staff_id):
					_add_label(layout, str(candidate["name"]) + " • " + str(candidate["role"]), 13)
	for candidate in CANDIDATES:
		var staff_id := str(candidate["id"])
		if hired_candidates.has(staff_id) and not assigned_staff.has(staff_id):
			_add_button(layout, "AFFECTER : " + str(candidate["name"]), Callable(self, "_assign_staff").bind(project_index, staff_id), true)
	_add_label(layout, "ENGINS ET MATÉRIEL", 13, ACCENT)
	var assigned_equipment: Array = project.get("assigned_equipment", [])
	var broken_equipment: Array = project.get("broken_equipment", [])
	for equipment_id in assigned_equipment:
		for equipment in EQUIPMENT:
			if str(equipment["id"]) == str(equipment_id):
				if broken_equipment.has(equipment_id):
					var repair_cost := int(round(float(equipment["weekly_cost"]) * 1.5))
					_add_label(layout, str(equipment["name"]) + " • EN PANNE • réparation " + _format_money(repair_cost), 13, Color("#FF9B83"))
					_add_button(layout, "RÉPARER : " + str(equipment["name"]), Callable(self, "_repair_equipment").bind(project_index, str(equipment_id)), true)
				else:
					var wear_level := int(project.get("equipment_wear", {}).get(str(equipment_id), 0))
					_add_label(layout, str(equipment["name"]) + " • Opérationnel • Usure " + str(wear_level) + " % • Location " + _format_money(int(equipment["weekly_cost"])) + " / sem. • Carburant " + _format_money(int(equipment.get("fuel_weekly", 0))) + " / sem.", 13)
					if wear_level >= 20:
						_add_button(layout, "ENTRETIEN PRÉVENTIF : " + str(equipment["name"]), Callable(self, "_maintain_equipment").bind(project_index, str(equipment_id)), true)
	for equipment in EQUIPMENT:
		var equipment_id := str(equipment["id"])
		var used_elsewhere := false
		for other_index in range(projects.size()):
			if other_index != project_index and (projects[other_index].get("assigned_equipment", []) as Array).has(equipment_id) and int(projects[other_index].get("phase", 0)) < PROJECT_PHASES.size():
				used_elsewhere = true
		if not assigned_equipment.has(equipment_id) and not used_elsewhere:
			_add_button(layout, "LOUER : " + str(equipment["name"]) + " • " + _format_money(int(equipment["weekly_cost"])) + " / sem.", Callable(self, "_assign_equipment").bind(project_index, equipment_id), true)
	_add_label(layout, "COÛTS D’EXPLOITATION", 13, ACCENT)
	var operating_ledger: Array = project.get("operating_ledger", [])
	if operating_ledger.is_empty():
		_add_label(layout, "Aucun coût hebdomadaire enregistré.", 13, TEXT_MUTED)
	else:
		for operation in operating_ledger:
			var operation_text := "Jour " + str(operation.get("day", 0)) + " • Salaires " + _format_money(int(operation.get("payroll", 0))) + " • Location " + _format_money(int(operation.get("equipment", 0))) + " • Carburant " + _format_money(int(operation.get("fuel", 0)))
			if not str(operation.get("event", "")).is_empty():
				operation_text += " • " + str(operation["event"])
			_add_label(layout, operation_text, 12, Color("#FF9B83") if not str(operation.get("event", "")).is_empty() else TEXT_MUTED)
	_add_label(layout, "JOURNAL DES DÉPENSES", 13, ACCENT)
	var expense_ledger: Array = project.get("expense_ledger", [])
	if expense_ledger.is_empty():
		_add_label(layout, "Aucune dépense enregistrée pour ce chantier.", 13, TEXT_MUTED)
	else:
		for entry in expense_ledger:
			_add_label(layout, str(entry.get("phase_name", "Phase")) + " — réel : " + _format_money(int(entry.get("total", 0))) + " / budget : " + _format_money(int(entry.get("budget", entry.get("total", 0)))), 14)
			var entry_items: Dictionary = entry.get("items", {})
			for item_name in entry_items:
				_add_label(layout, "  • " + str(item_name) + " : " + _format_money(int(entry_items[item_name])), 12, TEXT_MUTED)
	if phase_index < PROJECT_PHASES.size():
		var phase: Dictionary = PROJECT_PHASES[phase_index]
		var phase_cost := int(float(contract_amount) * float(phase["cost_rate"]))
		_add_label(layout, "PROCHAINE PHASE", 13, ACCENT)
		_add_label(layout, str(phase["name"]), 20)
		_add_label(layout, "Matériaux requis", 14, ACCENT)
		var required_materials: Dictionary = phase.get("materials", {})
		for material_id in required_materials:
			var material_name := str(material_id)
			for material in MATERIALS:
				if str(material["id"]) == str(material_id):
					material_name = str(material["name"])
					break
			var required_quantity := int(required_materials[material_id])
			var available_quantity := int(inventory.get(str(material_id), 0))
			_add_label(layout, material_name + " : " + str(available_quantity) + " / " + str(required_quantity) + " disponible(s)", 13, TEXT_MUTED)
		_add_label(layout, "Budget prévisionnel de la phase : " + _format_money(phase_cost), 15)
		_add_label(layout, "Le coût réel des matériaux est calculé à partir du prix moyen du stock acheté ; il n'est pas débité une seconde fois lors de la consommation.", 12, TEXT_MUTED)
		_add_label(layout, "DÉCOMPOSITION PRÉVISIONNELLE", 13, ACCENT)
		var cost_items := _calculate_phase_costs(phase_cost)
		for item_name in cost_items:
			_add_label(layout, str(item_name) + " : " + _format_money(int(cost_items[item_name])), 14, TEXT_MUTED)
		_add_label(layout, "La validation enregistre les dépenses et émet une situation de travaux. Le client règle après un délai de 14 jours de simulation.", 13, TEXT_MUTED)
		_add_button(layout, "ENGAGER LA PHASE ET FAIRE AVANCER LE CHANTIER", Callable(self, "_advance_project").bind(project_index))
	else:
		_add_label(layout, "CHANTIER TERMINÉ • RÉCEPTION EFFECTUÉE", 17, Color("#79C99A"))
		_add_reception_minutes(layout, project)
		_add_label(layout, "Résultat brut simulé : " + _format_money(revenue_received - expenses), 16, ACCENT)
	_add_button(layout, "RETOUR AUX CHANTIERS", _show_projects, true)
	_add_button(layout, "RETOUR AU SIÈGE", _show_dashboard, true)


func _assign_staff(project_index: int, staff_id: String) -> void:
	if project_index < 0 or project_index >= projects.size() or not hired_candidates.has(staff_id):
		return
	for other_index in range(projects.size()):
		if other_index != project_index and int(projects[other_index].get("phase", 0)) < PROJECT_PHASES.size() and (projects[other_index].get("assigned_staff", []) as Array).has(staff_id):
			var unavailable := AcceptDialog.new()
			unavailable.title = "Salarié déjà affecté"
			unavailable.dialog_text = "Ce salarié travaille déjà sur un autre chantier actif."
			add_child(unavailable)
			unavailable.popup_centered()
			return
	var project: Dictionary = projects[project_index]
	var assigned: Array = project.get("assigned_staff", [])
	if not assigned.has(staff_id):
		assigned.append(staff_id)
	project["assigned_staff"] = assigned
	projects[project_index] = project
	_save_game()
	_open_project(project_index)


func _assign_equipment(project_index: int, equipment_id: String) -> void:
	if project_index < 0 or project_index >= projects.size():
		return
	var project: Dictionary = projects[project_index]
	var assigned: Array = project.get("assigned_equipment", [])
	for other_index in range(projects.size()):
		if other_index != project_index and (projects[other_index].get("assigned_equipment", []) as Array).has(equipment_id) and int(projects[other_index].get("phase", 0)) < PROJECT_PHASES.size():
			return
	if not assigned.has(equipment_id):
		assigned.append(equipment_id)
	project["assigned_equipment"] = assigned
	projects[project_index] = project
	_save_game()
	_open_project(project_index)


func _append_site_diary(project: Dictionary, day: int, title: String, description: String) -> void:
	var diary: Array = project.get("site_diary", [])
	diary.append({"day": day, "title": title, "description": description})
	while diary.size() > 30:
		diary.pop_front()
	project["site_diary"] = diary


func _advance_project_days(project_index: int) -> void:
	if project_index < 0 or project_index >= projects.size():
		_show_projects()
		return
	var project: Dictionary = projects[project_index]
	if int(project.get("phase", 0)) >= PROJECT_PHASES.size():
		_open_project(project_index)
		return
	# Les salaires sont réglés par la paie mensuelle de l’entreprise, sans double facturation par chantier.
	var weekly_payroll := 0
	var weekly_equipment := 0
	var weekly_fuel := 0
	var assigned_equipment: Array = project.get("assigned_equipment", [])
	for equipment_id in assigned_equipment:
		for equipment in EQUIPMENT:
			if str(equipment["id"]) == str(equipment_id):
				weekly_equipment += int(equipment["weekly_cost"])
				if not (project.get("broken_equipment", []) as Array).has(equipment_id):
					weekly_fuel += int(equipment.get("fuel_weekly", 0))
	var broken_equipment: Array = project.get("broken_equipment", [])
	var weekly_operating_cost := weekly_payroll + weekly_equipment + weekly_fuel
	if cash_balance < weekly_operating_cost:
		var operating_warning := AcceptDialog.new()
		operating_warning.title = "Fonds insuffisants"
		operating_warning.dialog_text = "Il manque " + _format_money(weekly_operating_cost - cash_balance) + " pour couvrir les salaires, les locations et le carburant de cette semaine."
		add_child(operating_warning)
		operating_warning.popup_centered()
		return
	cash_balance -= weekly_operating_cost
	project["expenses"] = int(project.get("expenses", 0)) + weekly_operating_cost
	var operating_ledger: Array = project.get("operating_ledger", [])
	operating_ledger.append({"day": game_day + 7, "payroll": weekly_payroll, "equipment": weekly_equipment, "fuel": weekly_fuel, "total": weekly_operating_cost})
	project["operating_ledger"] = operating_ledger
	game_day += 7
	_process_office_construction()
	_charge_office_rent_if_due()
	_process_monthly_company_finances()
	project["elapsed_days"] = int(project.get("elapsed_days", 0)) + 7
	var new_breakdowns: Array[String] = []
	var equipment_wear: Dictionary = project.get("equipment_wear", {})
	for equipment_id in assigned_equipment:
		if broken_equipment.has(equipment_id):
			continue
		var wear := mini(int(equipment_wear.get(str(equipment_id), 0)) + 8, 100)
		equipment_wear[str(equipment_id)] = wear
		var breakdown_chance := mini(2 + int(wear / 10), 12)
		if wear >= 100 or randi_range(1, 100) <= breakdown_chance:
			broken_equipment.append(equipment_id)
			for equipment in EQUIPMENT:
				if str(equipment["id"]) == str(equipment_id):
					new_breakdowns.append(str(equipment["name"]))
	project["equipment_wear"] = equipment_wear
	project["broken_equipment"] = broken_equipment
	var productivity_bonus := _calculate_productivity_bonus(project)
	project["phase_work_progress"] = int(project.get("phase_work_progress", 0)) + 7 + productivity_bonus
	var phase_index_for_diary := int(project.get("phase", 0))
	var phase_name_for_diary := str(PROJECT_PHASES[phase_index_for_diary].get("name", "Travaux")) if phase_index_for_diary < PROJECT_PHASES.size() else "Réception"
	var assigned_staff: Array = project.get("assigned_staff", [])
	var weekly_description := "Activité : " + phase_name_for_diary + ". Production cumulée de la phase : " + str(int(project.get("phase_work_progress", 0))) + " / 28 jours productifs. "
	weekly_description += "Équipe : " + str(assigned_staff.size()) + " salarié(s), engins : " + str(assigned_equipment.size()) + ". "
	weekly_description += "Charges de la semaine : " + _format_money(weekly_operating_cost) + " (salaires " + _format_money(weekly_payroll) + ", location " + _format_money(weekly_equipment) + ", carburant " + _format_money(weekly_fuel) + ")."
	_append_site_diary(project, game_day, "Compte rendu hebdomadaire", weekly_description)
	if not new_breakdowns.is_empty():
		operating_ledger.append({"day": game_day, "payroll": 0, "equipment": 0, "total": 0, "event": "Panne : " + ", ".join(new_breakdowns)})
		_append_site_diary(project, game_day, "Incident matériel", "Panne(s) constatée(s) : " + ", ".join(new_breakdowns) + ". Prévoir une réparation avant de poursuivre normalement.")
	var delay_days := maxi(int(project["elapsed_days"]) - int(project.get("planned_days", 120)), 0)
	var penalty_days := int(project.get("penalty_paid_days", 0))
	var new_penalty_weeks := int(delay_days / 7) - int(penalty_days / 7)
	if new_penalty_weeks > 0:
		var contract_amount := int(project.get("contract_amount", 0))
		var already_paid := int(project.get("penalties_paid", 0))
		var penalty_cap := int(float(contract_amount) * 0.10)
		var penalty := mini(int(float(contract_amount) * 0.005) * new_penalty_weeks, maxi(penalty_cap - already_paid, 0))
		if penalty > 0:
			cash_balance -= penalty
			project["expenses"] = int(project.get("expenses", 0)) + penalty
			project["penalties_paid"] = already_paid + penalty
			reputation = maxi(reputation - 2 * new_penalty_weeks, 0)
		project["penalty_paid_days"] = int(delay_days / 7) * 7
	projects[project_index] = project
	_process_client_payments()
	if _process_deferred_story_events():
		_save_game()
		return
	_save_game()
	_open_project(project_index)



func _maintain_equipment(project_index: int, equipment_id: String) -> void:
	if project_index < 0 or project_index >= projects.size():
		return
	var project: Dictionary = projects[project_index]
	if (project.get("broken_equipment", []) as Array).has(equipment_id):
		_open_project(project_index)
		return
	var equipment_data: Dictionary = {}
	for equipment in EQUIPMENT:
		if str(equipment["id"]) == equipment_id:
			equipment_data = equipment
			break
	if equipment_data.is_empty():
		return
	var wear: Dictionary = project.get("equipment_wear", {})
	var current_wear := int(wear.get(equipment_id, 0))
	if current_wear < 20:
		_open_project(project_index)
		return
	var maintenance_cost := maxi(int(round(float(equipment_data["weekly_cost"]) * 0.5)), 1000)
	if cash_balance < maintenance_cost:
		var warning := AcceptDialog.new()
		warning.title = "Trésorerie insuffisante"
		warning.dialog_text = "Il manque " + _format_money(maintenance_cost - cash_balance) + " pour effectuer l'entretien préventif."
		add_child(warning)
		warning.popup_centered()
		return
	cash_balance -= maintenance_cost
	project["expenses"] = int(project.get("expenses", 0)) + maintenance_cost
	wear[equipment_id] = maxi(current_wear - 40, 0)
	project["equipment_wear"] = wear
	var ledger: Array = project.get("operating_ledger", [])
	ledger.append({"day": game_day, "payroll": 0, "equipment": maintenance_cost, "fuel": 0, "total": maintenance_cost, "event": "Entretien préventif : " + str(equipment_data["name"])})
	project["operating_ledger"] = ledger
	projects[project_index] = project
	_save_game()
	_open_project(project_index)


func _repair_equipment(project_index: int, equipment_id: String) -> void:
	if project_index < 0 or project_index >= projects.size():
		return
	var project: Dictionary = projects[project_index]
	var broken: Array = project.get("broken_equipment", [])
	if not broken.has(equipment_id):
		_open_project(project_index)
		return
	var repair_cost := 0
	var equipment_name := equipment_id
	for equipment in EQUIPMENT:
		if str(equipment["id"]) == equipment_id:
			repair_cost = int(round(float(equipment["weekly_cost"]) * 1.5))
			equipment_name = str(equipment["name"])
			break
	if cash_balance < repair_cost:
		var warning := AcceptDialog.new()
		warning.title = "Trésorerie insuffisante"
		warning.dialog_text = "Il manque " + _format_money(repair_cost - cash_balance) + " pour réparer " + equipment_name + "."
		add_child(warning)
		warning.popup_centered()
		return
	cash_balance -= repair_cost
	project["expenses"] = int(project.get("expenses", 0)) + repair_cost
	broken.erase(equipment_id)
	project["broken_equipment"] = broken
	var equipment_wear: Dictionary = project.get("equipment_wear", {})
	equipment_wear[equipment_id] = 0
	project["equipment_wear"] = equipment_wear
	var ledger: Array = project.get("operating_ledger", [])
	ledger.append({"day": game_day, "payroll": 0, "equipment": repair_cost, "total": repair_cost, "event": "Réparation : " + equipment_name})
	project["operating_ledger"] = ledger
	projects[project_index] = project
	_save_game()
	_open_project(project_index)

func _advance_project(project_index: int) -> void:
	if project_index < 0 or project_index >= projects.size():
		_show_projects()
		return
	var project: Dictionary = projects[project_index]
	var phase_index := int(project.get("phase", 0))
	if phase_index >= PROJECT_PHASES.size():
		_open_project(project_index)
		return
	var phase_work_progress := int(project.get("phase_work_progress", 0))
	if phase_work_progress < 28:
		var work_warning := AcceptDialog.new()
		work_warning.title = "Phase pas encore prête"
		work_warning.dialog_text = "Il reste " + str(28 - phase_work_progress) + " jour(s) productif(s) à simuler avant de valider cette phase. Affecte une équipe et des engins pour accélérer la production."
		add_child(work_warning)
		work_warning.popup_centered()
		return
	var contract_amount := int(project.get("contract_amount", 0))
	var phase: Dictionary = PROJECT_PHASES[phase_index]
	var phase_cost := int(float(contract_amount) * float(phase["cost_rate"]))
	var required_materials: Dictionary = phase.get("materials", {})
	var missing: Array[String] = []
	for material_id in required_materials:
		var required_quantity := int(required_materials[material_id])
		var available_quantity := int(inventory.get(str(material_id), 0))
		if available_quantity < required_quantity:
			missing.append(str(material_id) + " : " + str(required_quantity - available_quantity) + " manquant(s)")
	if not missing.is_empty():
		var stock_warning := AcceptDialog.new()
		stock_warning.title = "Matériaux manquants"
		stock_warning.dialog_text = "Approvisionne le stock avant de lancer cette phase.\n" + "\n".join(missing)
		add_child(stock_warning)
		stock_warning.popup_centered()
		return
	var cost_items := _calculate_phase_costs(phase_cost)
	var logistics_cost := int(cost_items.get("Transport et logistique", 0))
	var non_material_cost := logistics_cost
	var actual_material_cost := 0
	for material_id in required_materials:
		var material_key := str(material_id)
		var available_quantity := int(inventory.get(material_key, 0))
		var required_quantity := int(required_materials[material_id])
		var available_value := int(inventory_value.get(material_key, 0))
		var consumed_value := available_value if required_quantity == available_quantity else int(round(float(available_value) * float(required_quantity) / float(maxi(available_quantity, 1))))
		actual_material_cost += consumed_value
	if cash_balance < non_material_cost:
		var warning := AcceptDialog.new()
		warning.title = "Trésorerie insuffisante"
		warning.dialog_text = "Il te manque " + _format_money(non_material_cost - cash_balance) + " pour engager les coûts hors matériaux de cette phase."
		add_child(warning)
		warning.popup_centered()
		return
	for material_id in required_materials:
		var material_key := str(material_id)
		var available_quantity := int(inventory.get(material_key, 0))
		var required_quantity := int(required_materials[material_id])
		var available_value := int(inventory_value.get(material_key, 0))
		var consumed_value := available_value if required_quantity == available_quantity else int(round(float(available_value) * float(required_quantity) / float(maxi(available_quantity, 1))))
		inventory[material_key] = available_quantity - required_quantity
		inventory_value[material_key] = maxi(available_value - consumed_value, 0)
	cost_items["Matériaux"] = actual_material_cost
	cost_items["Main-d’œuvre"] = 0
	cost_items["Matériel et engins"] = 0
	cost_items["Transport et logistique"] = logistics_cost
	var actual_phase_cost := non_material_cost + actual_material_cost
	cash_balance -= non_material_cost
	project["expenses"] = int(project.get("expenses", 0)) + actual_phase_cost
	var expense_ledger: Array = project.get("expense_ledger", [])
	expense_ledger.append({
		"phase_name": str(phase["name"]),
		"budget": phase_cost,
		"total": actual_phase_cost,
		"items": cost_items
	})
	project["expense_ledger"] = expense_ledger
	project["phase"] = phase_index + 1
	project["phase_work_progress"] = 0
	_append_site_diary(project, game_day, "Phase réceptionnée", "La phase « " + str(phase.get("name", "Travaux")) + " » est validée. Dépenses réelles engagées : " + _format_money(actual_phase_cost) + ".")
	var payment := int(float(contract_amount) * 0.20)
	var guarantee := 0
	if phase_index == PROJECT_PHASES.size() - 1:
		# Une retenue de garantie de 5 % est libérée 30 jours après réception.
		guarantee = int(round(float(contract_amount) * 0.05))
		payment = maxi(contract_amount - int(project.get("revenue_certified", 0)) - guarantee, 0)
	var payment_ledger: Array = project.get("payment_ledger", [])
	if payment > 0:
		payment_ledger.append({
			"label": "Situation " + str(phase_index + 1) + " — " + str(phase.get("name", "Travaux")),
			"amount": payment,
			"certified_day": game_day,
			"due_day": game_day + 14,
			"payment_day": game_day + 14 + randi_range(0, 14),
			"paid_day": 0,
			"reminders": 0,
			"status": "pending"
		})
	if guarantee > 0:
		payment_ledger.append({
			"label": "Retenue de garantie (5 %)",
			"amount": guarantee,
			"certified_day": game_day,
			"due_day": game_day + 30,
			"payment_day": game_day + 30,
			"paid_day": 0,
			"reminders": 0,
			"is_guarantee": true,
			"status": "pending"
		})
	project["payment_ledger"] = payment_ledger
	project["revenue_certified"] = int(project.get("revenue_certified", project.get("revenue_received", 0))) + payment + guarantee
	if int(project["phase"]) >= PROJECT_PHASES.size():
		project["status"] = "Terminé et réceptionné"
		reputation = mini(reputation + 8, 100)
	else:
		project["status"] = "En cours"
	projects[project_index] = project
	_save_game()
	_open_project(project_index)