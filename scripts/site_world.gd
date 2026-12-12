extends Node3D

const AutonomousPathfinder = preload("res://scripts/autonomous_pathfinder.gd")

signal decision_selected(choice_id: String)
signal delivery_visualized(cement_count: int)
## First playable construction-site slice for the Kandora career.

const GOLD := Color("#F2A900")
const SOIL := Color("#8A7357")
const CONCRETE := Color("#AEB6BC")
const STEEL := Color("#586675")
const SAFETY := Color("#E58B24")
const SKIN := Color("#C98E62")

var player: Node3D
var navigation_planner
var navigation_path: Array[Vector3] = []
var navigation_path_index := 0
var navigation_destination := Vector3.INF
var workers: Array[Dictionary] = []
var move_direction := Vector2.ZERO
var auto_route_targets: Array[Vector3] = []
var auto_route_index := 0
var auto_route_pause := 0.8
var elapsed := 0.0
var walk_clock := 0.0
var follow_camera: Camera3D
var camera_mode := "follow"
var status_label: Label3D
var interaction_points: Array[Dictionary] = []
var nearby_interaction: Dictionary = {}
var pending_interaction: Dictionary = {}
var action_state := "idle"
var interaction_cooldown := 0.0
var engaged_worker: Node3D
var mixer_drum: Node3D
var crane_hook: Node3D
var site_sun: DirectionalLight3D
var site_environment: Environment
var masonry_bricks: Array[MeshInstance3D] = []
var masonry_timer := 0.0
var masonry_completed := 0
var cement_stock_count := 0
var delivery_sacks: Array[Dictionary] = []
var delivery_active := false
var delivery_elapsed := 0.0
var project_title_label: Label3D
var project_stage_label: Label3D
var project_progress_fill: MeshInstance3D
var project_crew_label: Label3D
var project_phase_visuals: Array[Node3D] = []
var project_staff_actors: Array[Node3D] = []
var live_building_stages: Array[Node3D] = []
const DELIVERY_DURATION := 6.0
const DAY_CYCLE_SECONDS := 240.0

func _ready() -> void:
	_build_environment()
	_build_site()
	_build_navigation_planner()
	_build_camera()
	_setup_player_auto_route()

func toggle_camera_mode() -> String:
	camera_mode = "cinematic" if camera_mode == "follow" else "follow"
	return get_camera_mode_label()

func get_camera_mode_label() -> String:
	return "CAMÉRA : CINÉMATIQUE" if camera_mode == "cinematic" else "CAMÉRA : SUIVI"

func set_move_direction(_direction: Vector2) -> void:
	# Le joueur choisit des actions, jamais une direction de marche.
	move_direction = Vector2.ZERO

func _build_navigation_planner() -> void:
	navigation_planner = AutonomousPathfinder.new()
	navigation_planner.rebuild(self, Rect2(Vector2(-14.5, -11.5), Vector2(29.0, 23.0)), 0.5)
	navigation_path.clear()
	navigation_path_index = 0
	navigation_destination = Vector3.INF

func _navigation_direction(target: Vector3) -> Vector3:
	if player == null or navigation_planner == null:
		var fallback := target - player.position if player != null else Vector3.ZERO
		fallback.y = 0.0
		return fallback.normalized()
	if navigation_path.is_empty() or navigation_destination.distance_to(target) > 0.65:
		navigation_destination = target
		navigation_path = navigation_planner.find_path(player.position, target)
		navigation_path_index = 0
	if navigation_path.is_empty():
		var direct := target - player.position
		direct.y = 0.0
		return direct.normalized()
	while navigation_path_index < navigation_path.size() and player.position.distance_to(navigation_path[navigation_path_index]) < 0.42:
		navigation_path_index += 1
	if navigation_path_index >= navigation_path.size():
		return Vector3.ZERO
	var waypoint_offset := navigation_path[navigation_path_index] - player.position
	waypoint_offset.y = 0.0
	return waypoint_offset.normalized()

func _setup_player_auto_route() -> void:
	auto_route_targets = [Vector3(-1.0, 0, 9.2), Vector3(-3.5, 0, 5.5), Vector3(1.0, 0, 3.0), Vector3(5.0, 0, 3.0), Vector3(5.0, 0, -1.0), Vector3(1.0, 0, 4.0)]
	auto_route_index = 0
	auto_route_pause = 1.0

func _pending_action_direction() -> Vector3:
	if pending_interaction.is_empty() or player == null:
		return Vector3.ZERO
	var target_position: Vector3 = pending_interaction.get("position", player.position)
	if str(pending_interaction.get("kind", "")) == "worker":
		var target_worker := pending_interaction.get("actor") as Node3D
		if target_worker != null and is_instance_valid(target_worker):
			target_position = target_worker.position + Vector3(0, 0, 1.1)
	var offset := target_position - player.position
	offset.y = 0.0
	if offset.length() <= 0.65:
		nearby_interaction = pending_interaction.duplicate()
		pending_interaction.clear()
		action_state = "idle"
		interaction_cooldown = 0.0
		call_deferred("interact")
		return Vector3.ZERO
	return _navigation_direction(target_position)


func _auto_player_direction(delta: float) -> Vector3:
	if player == null or auto_route_targets.is_empty() or action_state != "idle":
		return Vector3.ZERO
	if auto_route_pause > 0.0:
		auto_route_pause = maxf(0.0, auto_route_pause - delta)
		return Vector3.ZERO
	var target: Vector3 = auto_route_targets[auto_route_index]
	var offset := target - player.position
	offset.y = 0.0
	if offset.length() < 0.3:
		auto_route_index = (auto_route_index + 1) % auto_route_targets.size()
		auto_route_pause = 1.8
		return Vector3.ZERO
	return _navigation_direction(target)

func _process(delta: float) -> void:
	delta *= GameSimulation.speed
	elapsed += delta
	interaction_cooldown = maxf(interaction_cooldown - delta, 0.0)
	_update_day_night()
	if mixer_drum != null:
		mixer_drum.rotation.z = sin(elapsed * 1.8) * 0.12
	if crane_hook != null:
		crane_hook.position.y = 4.2 + sin(elapsed * 0.65) * 0.28
	if delivery_active:
		_update_delivery(delta)
	if player != null:
		var direction := _pending_action_direction() if action_state == "walking_to_action" else _auto_player_direction(delta)
		if direction.length() > 0.05:
			player.position += direction * 4.0 * delta
			player.position.x = clampf(player.position.x, -13.0, 13.0)
			player.position.z = clampf(player.position.z, -10.0, 10.0)
			player.rotation.y = lerp_angle(player.rotation.y, atan2(direction.x, direction.z), minf(delta * 9.0, 1.0))
			walk_clock += delta * 9.0
			_animate_person(player, walk_clock, 0.9)
		else:
			_animate_person(player, elapsed * 2.0, 0.1)
		_update_camera(delta)
		_update_interaction_hint()
	for worker in workers:
		var actor: Node3D = worker["actor"]
		if not is_instance_valid(actor):
			continue
		if actor == engaged_worker:
			var toward := player.global_position - actor.global_position
			toward.y = 0.0
			if toward.length() > 0.1:
				actor.rotation.y = lerp_angle(actor.rotation.y, atan2(toward.x, toward.z), minf(delta * 4.0, 1.0))
			_animate_person(actor, elapsed * 3.0, 0.18)
			continue
		if str(worker.get("task", "")) == "mason" or str(worker.get("task", "")) == "mason_inspect":
			_update_mason_worker(worker, delta)
			continue
		if str(worker.get("task", "")) == "assigned_work":
			_update_assigned_worker(worker, delta)
			continue
		var points: Array = worker["points"]
		var index := int(worker["target"])
		var target: Vector3 = points[index]
		actor.position = actor.position.move_toward(target, delta * float(worker["speed"]))
		var flat := target - actor.position
		if flat.length() < 0.12:
			worker["target"] = (index + 1) % points.size()
		elif flat.length() > 0.08:
			actor.rotation.y = atan2(flat.x, flat.z)
		_animate_person(actor, elapsed * 4.0 + float(worker["offset"]), 0.5 if flat.length() > 0.12 else 0.08)

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	site_environment = Environment.new()
	site_environment.background_mode = Environment.BG_COLOR
	site_environment.background_color = Color("#91A7B4")
	site_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	site_environment.ambient_light_color = Color("#E4E9E7")
	site_environment.ambient_light_energy = 0.72
	site_environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	site_environment.tonemap_exposure = 1.02
	site_environment.glow_enabled = true
	site_environment.glow_intensity = 0.18
	site_environment.glow_strength = 0.5
	world_env.environment = site_environment
	add_child(world_env)
	site_sun = DirectionalLight3D.new()
	site_sun.rotation_degrees = Vector3(-48, -28, 0)
	site_sun.light_energy = 1.15
	site_sun.light_color = Color("#FFF0D8")
	site_sun.shadow_enabled = true
	site_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	site_sun.directional_shadow_max_distance = 65.0
	site_sun.light_angular_distance = 0.4
	add_child(site_sun)


func _update_day_night() -> void:
	if site_sun == null or site_environment == null:
		return
	# Une journée complète dure quatre minutes dans cette tranche de simulation.
	var cycle_position := fposmod(elapsed, DAY_CYCLE_SECONDS) / DAY_CYCLE_SECONDS
	var daylight := clampf((sin((cycle_position - 0.25) * TAU) + 1.0) * 0.5, 0.0, 1.0)
	var sun_height := lerpf(-8.0, -62.0, daylight)
	site_sun.rotation_degrees = Vector3(sun_height, -28.0, 0.0)
	site_sun.light_energy = lerpf(0.16, 1.35, daylight)
	site_environment.ambient_light_energy = lerpf(0.32, 0.88, daylight)
	site_environment.ambient_light_color = Color("#596575").lerp(Color("#E4E9E7"), daylight)
	site_environment.background_color = Color("#202B3A").lerp(Color("#91A7B4"), daylight)


func _build_site() -> void:
	_add_box("Chantier - sol", Vector3(0, -0.25, 0), Vector3(30, 0.5, 24), SOIL)
	_add_box("Dalle principale", Vector3(3.0, 0.0, -2.0), Vector3(13, 0.28, 9), Color("#B9B7AE"))
	# Control joints and slab perimeter strips improve concrete scale and readability.
	for joint_x in [-2.0, 1.0, 4.0, 7.0, 9.2]:
		_add_box("Joint de dalle", Vector3(joint_x, 0.145, -2.0), Vector3(0.025, 0.012, 8.8), Color("#777F83"))
	for edge_z in [-6.45, 2.45]:
		_add_box("Rive de dalle", Vector3(3.0, 0.17, edge_z), Vector3(13.0, 0.06, 0.10), Color("#858D91"))
	# Perimeter fence and gate
	for x in [-14.5, 14.5]:
		_add_box("Clôture latérale", Vector3(x, 1.25, 0), Vector3(0.16, 2.5, 23), SAFETY.darkened(0.2))
	for z in [-11.5, 11.5]:
		_add_box("Clôture périphérique", Vector3(0, 1.25, z), Vector3(29, 2.5, 0.16), SAFETY.darkened(0.2))
	_add_box("Portail chantier gauche", Vector3(-2.0, 1.2, 11.35), Vector3(4.0, 2.2, 0.14), STEEL)
	_add_box("Portail chantier droite", Vector3(3.0, 1.2, 11.35), Vector3(4.0, 2.2, 0.14), STEEL)
	for bollard_x in [-6.0, -4.8, 5.8, 7.0]:
		_add_cylinder("Borne de sécurité", Vector3(bollard_x, 0.55, 10.5), 0.14, 1.1, GOLD)
		_add_box("Bande réfléchissante borne", Vector3(bollard_x, 0.72, 10.5), Vector3(0.29, 0.12, 0.29), Color("#F0E6C8"))
	# Building under construction: columns, beams and a partial upper slab
	for x in [-2.0, 3.0, 8.0]:
		for z in [-5.0, 0.0]:
			_add_box("Poteau béton armé", Vector3(x, 2.1, z), Vector3(0.42, 4.2, 0.42), CONCRETE)
	for z in [-5.0, 0.0]:
		_add_box("Poutre béton", Vector3(3.0, 4.1, z), Vector3(10.4, 0.38, 0.42), CONCRETE)
	for x in [-2.0, 3.0, 8.0]:
		_add_box("Poutre béton", Vector3(x, 4.1, -2.5), Vector3(0.42, 0.38, 5.4), CONCRETE)
	_add_box("Plancher étage partiel", Vector3(5.5, 4.35, -2.5), Vector3(5.0, 0.25, 5.0), Color("#929CA4"))
	# Rebar cage and scaffold
	for i in range(8):
		_add_cylinder("Ferraillage vertical", Vector3(-1.4 + float(i) * 0.16, 2.0, 2.0), 0.035, 4.0, Color("#65717A"))
	for level in range(3):
		var y := 0.8 + float(level) * 1.25
		_add_box("Échafaudage horizontal", Vector3(9.2, y, -2.0), Vector3(0.12, 0.12, 7.0), SAFETY)
		_add_box("Échafaudage plateforme", Vector3(9.2, y + 0.08, -2.0), Vector3(1.0, 0.1, 7.0), STEEL)
	for z in [-5.0, 1.0]:
		_add_box("Échafaudage montant", Vector3(8.7, 2.3, z), Vector3(0.12, 4.8, 0.12), SAFETY)
		_add_box("Échafaudage montant", Vector3(9.7, 2.3, z), Vector3(0.12, 4.8, 0.12), SAFETY)
	for level in range(2):
		var brace_y := 1.3 + float(level) * 1.25
		_add_box("Contreventement échafaudage", Vector3(9.2, brace_y, -3.5), Vector3(0.08, 1.75, 0.08), GOLD)
		_add_box("Contreventement échafaudage", Vector3(9.2, brace_y, -1.5), Vector3(0.08, 1.75, 0.08), GOLD)
	# Tower crane, mast, jib and animated hook
	_add_box("Grue - mât", Vector3(-10.5, 5.0, -4.0), Vector3(0.5, 10.0, 0.5), GOLD)
	_add_box("Grue - flèche", Vector3(-6.5, 10.0, -4.0), Vector3(8.5, 0.35, 0.35), GOLD)
	_add_box("Grue - contreflèche", Vector3(-12.2, 10.0, -4.0), Vector3(3.2, 0.3, 0.3), STEEL)
	crane_hook = Node3D.new()
	crane_hook.position = Vector3(-3.0, 4.2, -4.0)
	add_child(crane_hook)
	_add_box_at(crane_hook, "Câble de grue", Vector3.ZERO, Vector3(0.045, 5.3, 0.045), STEEL)
	_add_box_at(crane_hook, "Crochet", Vector3(0, -2.7, 0), Vector3(0.35, 0.16, 0.16), GOLD)
	# Site container and work equipment
	_add_box("Base vie - conteneur", Vector3(-10.0, 1.2, 6.5), Vector3(5.0, 2.4, 3.0), Color("#D8DDE0"))
	_add_box("Porte conteneur", Vector3(-7.45, 1.0, 6.5), Vector3(0.06, 1.8, 0.85), STEEL)
	_add_box("Bétonnière - châssis", Vector3(10.5, 0.55, 6.5), Vector3(2.3, 0.35, 1.2), STEEL)
	mixer_drum = Node3D.new()
	mixer_drum.position = Vector3(10.5, 1.25, 6.5)
	add_child(mixer_drum)
	var drum := MeshInstance3D.new()
	var drum_mesh := CylinderMesh.new()
	drum_mesh.top_radius = 0.68
	drum_mesh.bottom_radius = 0.5
	drum_mesh.height = 1.2
	drum.mesh = drum_mesh
	drum.rotation_degrees.z = 65
	drum.material_override = _material(Color("#D86C35"))
	mixer_drum.add_child(drum)
	_add_box("Camion benne - cabine", Vector3(-5.0, 1.0, 8.0), Vector3(1.7, 1.8, 1.8), Color("#D6A52E"))
	_add_box("Camion benne - benne", Vector3(-7.0, 1.45, 8.0), Vector3(2.5, 1.4, 1.8), STEEL)
	_add_box("Pare-brise camion", Vector3(-5.0, 1.48, 7.07), Vector3(1.25, 0.82, 0.045), Color("#557789"))
	_add_box("Pare-chocs camion", Vector3(-5.0, 0.38, 7.02), Vector3(1.75, 0.18, 0.16), Color("#353A40"))
	for side in [-1.0, 1.0]:
		_add_box("Phare camion", Vector3(-5.0 + side * 0.62, 0.92, 7.02), Vector3(0.20, 0.18, 0.05), Color("#F5E8BE"))
		_add_box("Rétroviseur camion", Vector3(-5.0 + side * 0.92, 1.38, 7.55), Vector3(0.12, 0.28, 0.12), STEEL)
	for x in [-7.6, -4.5]:
		for z in [7.25, 8.75]:
			_add_cylinder("Roue camion", Vector3(x, 0.55, z), 0.48, 0.25, Color("#25282D"))
	# Materials storage zones
	_add_box("Palette de ciment", Vector3(5.0, 0.35, 7.0), Vector3(2.2, 0.25, 1.5), Color("#8D6245"))
	for i in range(3):
		_add_box("Pile de sacs ciment", Vector3(4.4 + float(i) * 0.58, 0.65, 7.0), Vector3(0.52, 0.48, 1.15), Color("#C9C4B7"))
	_add_box("Tas de sable", Vector3(0.0, 0.35, 7.0), Vector3(2.8, 0.7, 2.0), Color("#C4A36B"))
	_add_box("Tas de gravier", Vector3(2.5, 0.3, 9.2), Vector3(2.1, 0.6, 1.4), Color("#777A78"))
	# Site sign and project board
	_add_box("Panneau chantier", Vector3(-12.0, 1.8, -8.0), Vector3(0.18, 3.6, 2.8), STEEL)
	_add_box("Panneau signalétique", Vector3(-11.85, 2.45, -8.0), Vector3(0.08, 1.4, 2.3), GOLD)
	# Le panneau de suivi dynamique du marché est construit après les éléments de base.
	# People at work
	player = _create_person("Dirigeant", SKIN, Color("#263746"), Vector3(-1.0, 0, 9.2), 1.0)
	_add_worker("Chef de chantier", Color("#B77B54"), Color("#F0A323"), Vector3(1.0, 0, 3.0), [Vector3(1.0, 0, 3.0), Vector3(5.0, 0, 3.0), Vector3(5.0, 0, 5.0), Vector3(1.0, 0, 3.0)], 1.0, 0.0)
	_add_worker("Maçon", Color("#8D5E42"), Color("#D7D9D7"), Vector3(5.0, 0, -1.0), [Vector3(5.0, 0, -1.0), Vector3(6.0, 0, 1.0), Vector3(3.0, 0, 1.0)], 0.75, 1.7)
	_add_worker("Manœuvre", Color("#C18A63"), Color("#E7A52B"), Vector3(0.0, 0, 4.0), [Vector3(0.0, 0, 4.0), Vector3(2.0, 0, 6.0), Vector3(4.0, 0, 4.0)], 0.85, 3.2)
	_add_worker("Conducteur d'engin", Color("#A56F50"), Color("#365B76"), Vector3(9.0, 0, 5.0), [Vector3(9.0, 0, 5.0), Vector3(11.0, 0, 4.0), Vector3(11.0, 0, 6.0)], 0.65, 4.5)
	_build_work_activity()
	_build_delivery_sacks()
	_build_project_stage_visuals()
	_build_live_building_stages()
	_add_interaction("Chef de chantier", Vector3(1.0, 0, 3.0), "foreman")
	_add_interaction("Stock de matériaux", Vector3(5.0, 0, 7.0), "materials")
	_add_interaction("Tableau d'avancement", Vector3(10.8, 0, 7.0), "board")
	_add_interaction("Bétonnière", Vector3(10.5, 0, 6.5), "machine")
	_add_interaction("Camion de livraison", Vector3(-5.0, 0, 8.0), "truck")

func _build_work_activity() -> void:
	# A small masonry bay grows visibly while the mason works.
	for course in range(3):
		for column in range(6):
			var brick := _add_box("Bloc de maçonnerie", Vector3(6.0 + float(column) * 0.42, 0.18 + float(course) * 0.34, 1.9), Vector3(0.39, 0.29, 0.22), Color("#B96F4C"))
			brick.visible = false
			masonry_bricks.append(brick)
	# The mason remains at the work face; the labourer visibly carries a cement sack.
	for worker in workers:
		var actor: Node3D = worker["actor"]
		if actor.name == "Maçon":
			worker["task"] = "mason"
			worker["work_clock"] = 0.0
			worker["work_position"] = Vector3(5.7, 0.0, 1.0)
			actor.position = worker["work_position"]
			var trowel := MeshInstance3D.new()
			var trowel_mesh := BoxMesh.new()
			trowel_mesh.size = Vector3(0.07, 0.42, 0.035)
			trowel.mesh = trowel_mesh
			trowel.position = Vector3(0.0, -0.2, -0.12)
			trowel.material_override = _material(STEEL)
			var right_arm: Node3D = actor.get_meta("limbs")[1]
			right_arm.add_child(trowel)
		elif actor.name == "Manœuvre":
			var sack := MeshInstance3D.new()
			var sack_mesh := BoxMesh.new()
			sack_mesh.size = Vector3(0.38, 0.28, 0.25)
			sack.mesh = sack_mesh
			sack.position = Vector3(0.42, 1.08, -0.18)
			sack.rotation.z = -0.25
			sack.material_override = _material(Color("#D8D0B9"))
			actor.add_child(sack)
			worker["carried_sack"] = sack

func set_inventory_snapshot(cement_count: int) -> void:
	cement_stock_count = maxi(cement_count, 0)


func set_project_snapshot(title: String, phase_index: int, progress_percent: int, contract_amount: int, client_name: String, received_amount: int, certified_amount: int, assigned_staff_names: Array = [], assigned_equipment_names: Array = []) -> void:
	var phase_names := ["Installation et terrassements", "Gros œuvre et structure", "Second œuvre et réseaux", "Finitions et réception", "Réception terminée"]
	var safe_phase := clampi(phase_index, 0, PROJECT_STAGE_NAMES.size() - 1)
	if project_title_label != null:
		project_title_label.text = title.left(34)
	if project_stage_label != null:
		project_stage_label.text = phase_names[safe_phase] + " • " + str(clampi(progress_percent, 0, 100)) + " %\n" + client_name.left(34) + "\nEncaissé " + _format_site_money(received_amount) + " / Certifié " + _format_site_money(certified_amount) + "\nMarché " + _format_site_money(contract_amount)
	if project_progress_fill != null:
		var fill_ratio := clampf(float(progress_percent) / 100.0, 0.02, 1.0)
		project_progress_fill.scale.z = fill_ratio
		project_progress_fill.position.z = -0.72 + 0.85 * (1.0 - fill_ratio)
	_update_live_building_stages(safe_phase, progress_percent)
	var active_visual_index := mini(safe_phase, project_phase_visuals.size() - 1)
	var phase_progress := 1.0 if safe_phase >= 4 else clampf((float(progress_percent) - float(safe_phase) * 25.0) / 25.0, 0.08, 1.0)
	for i in range(project_phase_visuals.size()):
		var stage_visual := project_phase_visuals[i]
		stage_visual.visible = i <= active_visual_index
		var visual_scale := 1.0 if i < active_visual_index else lerpf(0.55, 1.0, phase_progress)
		stage_visual.scale = Vector3.ONE * visual_scale
	if project_crew_label != null:
		var crew_count := mini(assigned_staff_names.size(), 6)
		var crew_text := "ÉQUIPE : " + str(crew_count) + " salarié(s)"
		if crew_count > 0:
			crew_text += "\\n" + ", ".join(PackedStringArray(assigned_staff_names.slice(0, crew_count)))
		if not assigned_equipment_names.is_empty():
			crew_text += "\\nENGINS : " + ", ".join(PackedStringArray(assigned_equipment_names.slice(0, 3)))
		project_crew_label.text = crew_text
	# Remove previous project crew from the movement registry before freeing their 3D actors.
	# Otherwise the next process frame can keep stale references and animate freed nodes.
	for actor in project_staff_actors:
		if is_instance_valid(actor):
			for worker_index in range(workers.size() - 1, -1, -1):
				if workers[worker_index].get("actor") == actor:
					workers.remove_at(worker_index)
			actor.queue_free()
	project_staff_actors.clear()
	var crew_positions := [Vector3(-1.0, 0, 2.2), Vector3(2.0, 0, 1.2), Vector3(4.2, 0, -1.2), Vector3(6.0, 0, 2.4), Vector3(1.0, 0, -3.2), Vector3(7.0, 0, -2.0)]
	for crew_index in range(mini(assigned_staff_names.size(), crew_positions.size())):
		var staff_name := str(assigned_staff_names[crew_index])
		var actor := _create_person("Équipe • " + staff_name, Color("#A56F50"), Color("#E7A52B") if crew_index % 2 == 0 else Color("#365B76"), crew_positions[crew_index], 0.78)
		project_staff_actors.append(actor)
		var work_spot: Vector3 = crew_positions[crew_index]
		var route: Array[Vector3] = [work_spot + Vector3(0.7, 0, 0.0), work_spot + Vector3(-0.55, 0, 0.45)]
		var activity_names := ["Pose de matériaux", "Contrôle des ouvrages", "Travaux de finition", "Relevés techniques"]
		var activity: String = activity_names[crew_index % activity_names.size()]
		workers.append({"actor": actor, "points": route, "target": 0, "speed": 0.62 + float(crew_index % 3) * 0.1, "offset": float(crew_index) * 1.3, "task": "assigned_work", "work_clock": 0.0, "work_pause": 0.0, "activity": activity})
	if status_label != null:
		status_label.text = "CHANTIER : " + title.left(28) + " • " + str(clampi(progress_percent, 0, 100)) + " %"


const PROJECT_STAGE_NAMES := ["Installation", "Structure", "Réseaux", "Finitions", "Réception"]


func _format_site_money(amount: int) -> String:
	if amount >= 1000000000:
		return str(snappedf(float(amount) / 1000000000.0, 0.1)) + " mm"
	if amount >= 1000000:
		return str(snappedf(float(amount) / 1000000.0, 0.1)) + " M"
	return str(snappedf(float(amount) / 1000.0, 0.1)) + " k"


func _build_project_stage_visuals() -> void:
	# A compact four-bay display beside the site board makes the selected contract phase visible in 3D.
	var board := Node3D.new()
	board.name = "Live project progress board"
	board.position = Vector3(12.0, 0.0, 7.0)
	add_child(board)
	var backing := MeshInstance3D.new()
	var backing_mesh := BoxMesh.new()
	backing_mesh.size = Vector3(0.18, 2.8, 2.5)
	backing.mesh = backing_mesh
	backing.position = Vector3(0, 1.55, 0)
	backing.material_override = _material(Color("#26323B"))
	board.add_child(backing)
	project_title_label = Label3D.new()
	project_title_label.text = "CHANTIER EN COURS"
	project_title_label.font_size = 24
	project_title_label.pixel_size = 0.008
	project_title_label.modulate = Color("#F2B544")
	project_title_label.position = Vector3(0.12, 2.35, -0.72)
	project_title_label.rotation.y = PI * 0.5
	board.add_child(project_title_label)
	project_stage_label = Label3D.new()
	project_stage_label.text = "En attente d’un marché"
	project_stage_label.font_size = 18
	project_stage_label.pixel_size = 0.008
	project_stage_label.modulate = Color("#F4F5F2")
	project_stage_label.position = Vector3(0.12, 1.45, -0.72)
	project_stage_label.rotation.y = PI * 0.5
	board.add_child(project_stage_label)
	project_crew_label = Label3D.new()
	project_crew_label.text = "ÉQUIPE : en attente\\nENGINS : en attente"
	project_crew_label.font_size = 14
	project_crew_label.pixel_size = 0.007
	project_crew_label.modulate = Color("#D9E1E5")
	project_crew_label.position = Vector3(0.12, 0.35, -0.72)
	project_crew_label.rotation.y = PI * 0.5
	board.add_child(project_crew_label)
	var progress_backing := MeshInstance3D.new()
	var progress_backing_mesh := BoxMesh.new()
	progress_backing_mesh.size = Vector3(0.10, 0.14, 1.8)
	progress_backing.mesh = progress_backing_mesh
	progress_backing.position = Vector3(0.12, 0.72, -0.72)
	progress_backing.material_override = _material(Color("#46515A"))
	board.add_child(progress_backing)
	project_progress_fill = MeshInstance3D.new()
	var progress_fill_mesh := BoxMesh.new()
	progress_fill_mesh.size = Vector3(0.12, 0.11, 1.7)
	project_progress_fill.mesh = progress_fill_mesh
	project_progress_fill.position = Vector3(0.12, 0.72, 0.13)
	project_progress_fill.material_override = _material(GOLD)
	board.add_child(project_progress_fill)
	var stage_names := ["Installation / terrassement", "Gros œuvre / structure", "Réseaux / second œuvre", "Finitions / réception"]
	for stage_index in range(4):
		var stage_root := Node3D.new()
		stage_root.name = "Stage display " + stage_names[stage_index]
		stage_root.position = Vector3(-7.0 + float(stage_index) * 4.5, 0.0, -8.0)
		add_child(stage_root)
		project_phase_visuals.append(stage_root)
		match stage_index:
			0:
				_add_box_to(stage_root, "Excavation cut", Vector3(0, 0.08, 0), Vector3(3.0, 0.16, 2.4), Color("#66513C"))
				_add_box_to(stage_root, "Earth pile", Vector3(0.8, 0.42, -0.4), Vector3(1.2, 0.65, 0.8), Color("#A8875F"))
				_add_box_to(stage_root, "Survey stake", Vector3(-0.8, 0.6, 0.5), Vector3(0.08, 1.2, 0.08), GOLD)
			1:
				for x in [-0.9, 0.9]:
					_add_box_to(stage_root, "Concrete column sample", Vector3(x, 1.25, 0), Vector3(0.28, 2.5, 0.28), CONCRETE)
				_add_box_to(stage_root, "Formwork beam", Vector3(0, 2.45, 0), Vector3(2.2, 0.22, 0.35), Color("#98734F"))
				for x in [-0.7, -0.35, 0, 0.35, 0.7]:
					_add_box_to(stage_root, "Rebar", Vector3(x, 1.6, 0.6), Vector3(0.045, 2.8, 0.045), STEEL)
			2:
				_add_box_to(stage_root, "Service wall", Vector3(0, 1.1, 0), Vector3(2.8, 2.2, 0.18), Color("#D5D2C7"))
				_add_box_to(stage_root, "Pipe run", Vector3(0, 0.45, 0.35), Vector3(2.6, 0.14, 0.14), Color("#4E9A9B"))
				_add_box_to(stage_root, "Electrical panel", Vector3(0.8, 1.15, 0.2), Vector3(0.42, 0.72, 0.16), STEEL)
			3:
				_add_box_to(stage_root, "Finished facade", Vector3(0, 1.25, 0), Vector3(2.8, 2.5, 0.22), Color("#D8D6CE"))
				for x in [-0.75, 0.0, 0.75]:
					_add_box_to(stage_root, "Finished window", Vector3(x, 1.45, 0.14), Vector3(0.48, 0.95, 0.06), Color("#5F8799"))
				_add_box_to(stage_root, "Entrance door", Vector3(0, 0.65, 0.15), Vector3(0.55, 1.3, 0.06), Color("#956A48"))
		stage_root.visible = stage_index == 0


func _build_live_building_stages() -> void:
	# Progressive additions are attached to the real building, not only to the decorative progress diorama.
	var stage2 := Node3D.new()
	stage2.name = "Second œuvre visible"
	add_child(stage2)
	live_building_stages.append(stage2)
	for z in [-4.6, -2.5, -0.4]:
		_add_box_to(stage2, "Mur de remplissage", Vector3(8.22, 1.75, z), Vector3(0.18, 3.1, 1.85), Color("#C9C7BE"))
	_add_box_to(stage2, "Mur pignon", Vector3(3.0, 1.75, 0.22), Vector3(10.0, 3.1, 0.18), Color("#C9C7BE"))
	var stage3 := Node3D.new()
	stage3.name = "Menuiseries et réseaux visibles"
	add_child(stage3)
	live_building_stages.append(stage3)
	for z in [-4.6, -2.5, -0.4]:
		_add_box_to(stage3, "Fenêtre aluminium", Vector3(8.34, 1.9, z), Vector3(0.06, 1.15, 1.05), Color("#527F91"))
	_add_box_to(stage3, "Porte accès bâtiment", Vector3(3.0, 1.05, 0.34), Vector3(1.05, 2.1, 0.08), Color("#795A43"))
	_add_box_to(stage3, "Conduite technique apparente", Vector3(7.85, 0.75, 0.42), Vector3(0.12, 1.5, 0.12), Color("#4E9A9B"))
	var stage4 := Node3D.new()
	stage4.name = "Finitions façade"
	add_child(stage4)
	live_building_stages.append(stage4)
	_add_box_to(stage4, "Habillage façade", Vector3(8.42, 2.0, -2.5), Vector3(0.08, 3.55, 6.5), Color("#D8D6CE"))
	_add_box_to(stage4, "Auvent entrée", Vector3(3.0, 2.25, 0.72), Vector3(2.2, 0.12, 0.75), GOLD)
	for z in [-5.0, 0.0]:
		_add_box_to(stage4, "Bandeau finition", Vector3(8.48, 3.75, z), Vector3(0.12, 0.16, 0.25), Color("#59656B"))
	for stage in live_building_stages:
		stage.visible = false


func _update_live_building_stages(phase_index: int, progress_percent: int) -> void:
	# Phase 0: installation/terrassement. Phase 1: structure already visible.
	# Phase 2: walls, phase 3: windows and networks, phase 4: final facade.
	for i in range(live_building_stages.size()):
		var stage := live_building_stages[i]
		var required_phase := i + 2
		stage.visible = phase_index >= required_phase
		if stage.visible:
			var local_progress := 1.0
			if phase_index == required_phase:
				local_progress = clampf((float(progress_percent) - float(required_phase) * 25.0) / 25.0, 0.18, 1.0)
			if phase_index >= 4:
				local_progress = 1.0
			stage.scale = Vector3(1.0, local_progress, 1.0)
			stage.position.y = 2.0 * (1.0 - local_progress)


func _add_box_to(parent: Node3D, label: String, position: Vector3, dimensions: Vector3, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	item.mesh = mesh
	item.position = position
	item.material_override = _material(color)
	parent.add_child(item)
	return item

func _build_delivery_sacks() -> void:
	# Twenty individual sack meshes allow the visible load to match the saved quantity.
	for i in range(20):
		var sack := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.38, 0.25, 0.24)
		sack.mesh = mesh
		sack.material_override = _material(Color("#D8D0B9"))
		var start := Vector3(-6.8 + float(i % 3) * 0.38, 2.25 + float(i / 3) * 0.27, 8.0)
		var target := Vector3(4.2 + float(i % 4) * 0.4, 0.55 + float(i / 12) * 0.26, 6.45 + float((i / 4) % 3) * 0.4)
		sack.position = start
		sack.visible = false
		add_child(sack)
		delivery_sacks.append({"node": sack, "start": start, "target": target})

func _start_delivery_unload() -> String:
	if delivery_active:
		return "Le déchargement est déjà en cours."
	if cement_stock_count <= 0:
		return "Aucun ciment disponible dans le stock comptable. Passe d'abord une commande."
	delivery_active = true
	delivery_elapsed = 0.0
	for item in delivery_sacks:
		var sack: MeshInstance3D = item["node"]
		sack.position = item["start"]
		sack.visible = false
	return "Déchargement lancé : les sacs sont transférés du camion vers la zone de stockage. Suis la manutention."

func _update_delivery(delta: float) -> void:
	delivery_elapsed += delta
	var progress := clampf(delivery_elapsed / DELIVERY_DURATION, 0.0, 1.0)
	for i in range(delivery_sacks.size()):
		var item: Dictionary = delivery_sacks[i]
		var sack: MeshInstance3D = item["node"]
		if i >= cement_stock_count:
			sack.visible = false
			continue
		var item_start := float(i) / float(delivery_sacks.size())
		var item_progress := clampf((progress - item_start * 0.45) / 0.55, 0.0, 1.0)
		if item_progress > 0.0:
			sack.visible = true
			var start: Vector3 = item["start"]
			var target: Vector3 = item["target"]
			var arc := sin(item_progress * PI) * 0.9
			sack.position = start.lerp(target, item_progress) + Vector3(0, arc, 0)
	if progress >= 1.0:
		delivery_active = false
		delivery_visualized.emit(cement_stock_count)

func _update_assigned_worker(worker: Dictionary, delta: float) -> void:
	# Les salariés affectés alternent déplacement court et geste métier au lieu de tourner en rond.
	var actor: Node3D = worker["actor"]
	var points: Array = worker["points"]
	if points.is_empty():
		return
	var target_index := int(worker.get("target", 0)) % points.size()
	var target: Vector3 = points[target_index]
	var work_pause := float(worker.get("work_pause", 0.0))
	if work_pause > 0.0:
		work_pause = maxf(work_pause - delta, 0.0)
		worker["work_pause"] = work_pause
		var work_clock := float(worker.get("work_clock", 0.0)) + delta
		worker["work_clock"] = work_clock
		var toward := target - actor.position
		toward.y = 0.0
		if toward.length() > 0.08:
			actor.rotation.y = lerp_angle(actor.rotation.y, atan2(toward.x, toward.z), minf(delta * 5.0, 1.0))
		_animate_person(actor, elapsed * 2.0 + float(worker.get("offset", 0.0)), 0.06)
		var limbs: Array = actor.get_meta("limbs", [])
		if limbs.size() == 4:
			var gesture := sin(work_clock * 3.2)
			limbs[0].rotation.x = -0.55 - absf(gesture) * 0.42
			limbs[1].rotation.x = -0.35 + gesture * 0.48
			limbs[2].rotation.x = 0.0
			limbs[3].rotation.x = 0.0
		if work_pause <= 0.0:
			worker["target"] = (target_index + 1) % points.size()
			worker["work_pause"] = 0.35
		return
	actor.position = actor.position.move_toward(target, delta * float(worker.get("speed", 0.65)))
	var distance := actor.position.distance_to(target)
	if distance <= 0.1:
		worker["work_pause"] = 2.2 + float(int(worker.get("offset", 0.0)) % 3) * 0.55
		worker["work_clock"] = 0.0
	else:
		var direction := target - actor.position
		direction.y = 0.0
		if direction.length() > 0.05:
			actor.rotation.y = atan2(direction.x, direction.z)
		_animate_person(actor, elapsed * 4.0 + float(worker.get("offset", 0.0)), 0.42)


func _update_mason_worker(worker: Dictionary, delta: float) -> void:
	var actor: Node3D = worker["actor"]
	var work_position: Vector3 = worker["work_position"]
	actor.position = work_position
	var toward := Vector3(6.0, 0.0, 1.9) - actor.position
	actor.rotation.y = atan2(toward.x, toward.z)
	var work_clock := float(worker["work_clock"]) + delta
	worker["work_clock"] = work_clock
	_animate_person(actor, elapsed * 2.0, 0.08)
	var limbs: Array = actor.get_meta("limbs", [])
	if limbs.size() == 4:
		limbs[1].rotation.x = -0.85 - absf(sin(work_clock * 3.0)) * 0.75
		limbs[0].rotation.x = 0.35 + sin(work_clock * 3.0) * 0.18
	masonry_timer += delta
	if masonry_timer >= 2.4 and masonry_completed < masonry_bricks.size():
		masonry_timer = 0.0
		masonry_bricks[masonry_completed].visible = true
		masonry_completed += 1
		if masonry_completed == masonry_bricks.size():
			worker["task"] = "mason_inspect"
	if str(worker.get("task", "")) == "mason_inspect" and limbs.size() == 4:
		limbs[0].rotation.x = -0.15
		limbs[1].rotation.x = -0.15

func _build_camera() -> void:
	follow_camera = Camera3D.new()
	follow_camera.position = Vector3(0, 6.0, 8.0)
	follow_camera.fov = 65.0
	follow_camera.current = true
	add_child(follow_camera)
	follow_camera.global_position = player.global_position + Vector3(0, 6.0, 8.0)
	follow_camera.look_at(player.global_position + Vector3(0, 1.0, 0), Vector3.UP)
	status_label = Label3D.new()
	status_label.text = "Approche-toi du chef de chantier ou d'un équipement."
	status_label.font_size = 30
	status_label.pixel_size = 0.006
	status_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	status_label.position = Vector3(0, 3.0, 0)
	player.add_child(status_label)

func _update_camera(delta: float) -> void:
	var camera_target := player.global_position + Vector3(0, 1.0, 0)
	var desired: Vector3
	if camera_mode == "cinematic":
		desired = player.global_position + player.global_transform.basis * Vector3(0, 3.8, 6.4)
		camera_target += player.global_transform.basis * Vector3(0, 0.8, -1.2)
		follow_camera.fov = lerpf(follow_camera.fov, 62.0, minf(delta * 2.0, 1.0))
	else:
		desired = player.global_position + Vector3(0, 6.0, 8.0)
		follow_camera.fov = lerpf(follow_camera.fov, 65.0, minf(delta * 2.0, 1.0))
	follow_camera.global_position = follow_camera.global_position.lerp(desired, minf(delta * (3.2 if camera_mode == "cinematic" else 5.0), 1.0))
	follow_camera.look_at(camera_target, Vector3.UP)

func _add_interaction(label: String, position: Vector3, kind: String) -> void:
	interaction_points.append({"label": label, "position": position, "kind": kind})

func _update_interaction_hint() -> void:
	var nearest: Dictionary = {}
	var nearest_distance := 9.0
	for point in interaction_points:
		var distance := Vector2(player.position.x, player.position.z).distance_to(Vector2(point["position"].x, point["position"].z))
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = point
	for worker in workers:
		var actor: Node3D = worker["actor"]
		var distance := Vector2(player.position.x, player.position.z).distance_to(Vector2(actor.position.x, actor.position.z))
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = {"label": actor.name, "kind": "worker", "actor": actor}
	nearby_interaction = nearest
	if status_label != null:
		status_label.text = "INTERAGIR : " + str(nearest.get("label", "")) if not nearest.is_empty() else "Explore le chantier"

var dialogue_lines: Array[String] = []
var dialogue_index := 0
var dialogue_speaker := "Chantier"
var dialogue_choices: Array[Dictionary] = []
var decision_feedback := ""

func interact() -> String:
	if interaction_cooldown > 0.0:
		return ""
	interaction_cooldown = 0.35
	if action_state == "walking_to_action":
		pending_interaction.clear()
		action_state = "idle"
		return "Déplacement vers l'interaction annulé."
	if action_state != "idle":
		if dialogue_index < dialogue_lines.size() - 1:
			return advance_dialogue()
		_end_dialogue()
		return "__DIALOGUE_END__"
	if nearby_interaction.is_empty():
		return "Choisis un personnage ou un équipement à proximité pour t'y rendre automatiquement."
	var kind := str(nearby_interaction.get("kind", ""))
	var target_position: Vector3 = nearby_interaction.get("position", player.position)
	if kind == "worker":
		var target_worker := nearby_interaction.get("actor") as Node3D
		if target_worker != null and is_instance_valid(target_worker):
			target_position = target_worker.position + Vector3(0, 0, 1.1)
	var target_offset := target_position - player.position
	target_offset.y = 0.0
	if target_offset.length() > 1.25:
		pending_interaction = nearby_interaction.duplicate()
		action_state = "walking_to_action"
		return "Tu te diriges vers " + str(nearby_interaction.get("label", "cette interaction")) + "."
	var lines: Array[String] = []
	match kind:
		"worker":
			engaged_worker = nearby_interaction.get("actor") as Node3D
			dialogue_speaker = engaged_worker.name
			action_state = "talking"
			lines = _worker_dialogue(engaged_worker.name)
		"foreman":
			dialogue_speaker = "Chef de chantier"
			action_state = "talking"
			engaged_worker = _find_worker("Chef de chantier")
			lines = [
				"Bonjour Directeur. Le gros œuvre avance, mais je préfère vous signaler deux points avant de poursuivre.",
				"Les équipes attendent la confirmation des prochaines livraisons. Sans matériaux disponibles, nous risquons de perdre une journée.",
				"Je vous propose de contrôler le stock avec le magasinier, puis de valider le planning avec moi."
			]
		"materials":
			dialogue_speaker = "Magasinier"
			action_state = "talking"
			lines = [
				"Bonjour. Voici les matériaux actuellement visibles dans la zone de stockage : ciment, sable et gravier.",
				"Avant chaque livraison, je peux comparer le bon de commande, le bon de livraison et les quantités réellement reçues.",
				"Attention : dans cette version, cette conversation est informative. Le stock comptable n'est pas encore modifié ici."
			]
		"board":
			dialogue_speaker = "Suivi de chantier"
			action_state = "talking"
			lines = [
				"Le tableau indique que l'installation et la structure sont les activités en cours sur ce chantier.",
				"La prochaine étape doit être préparée après contrôle de la qualité et disponibilité des matériaux.",
				"Vous pouvez consulter la gestion des projets depuis le tableau de bord pour retrouver les données financières."
			]
		"machine":
			dialogue_speaker = "Conducteur d'engin"
			action_state = "talking"
			engaged_worker = _find_worker("Conducteur d'engin")
			lines = [
				"La bétonnière est en place. Avant le démarrage, il faut contrôler son alimentation, sa stabilité et l'état du tambour.",
				"Je vous signale toute anomalie avant de lancer une gâchée."
			]
		"truck":
			dialogue_speaker = "Chauffeur-livreur"
			action_state = "talking"
			lines = [
				"Bonjour. Le camion est positionné près de la zone de déchargement.",
				"Le stock comptable indique " + str(cement_stock_count) + " sac(s) de ciment disponibles.",
				"Vous pouvez lancer une manutention visuelle. Cette opération ne rajoute pas de stock : les quantités ont déjà été enregistrées lors de la commande."
			]
		_:
			return "Aucune conversation disponible."
	dialogue_lines = lines
	dialogue_index = 0
	dialogue_choices.clear()
	if kind == "truck" and cement_stock_count > 0:
		dialogue_choices = [
			{"id": "unload_cement", "label": "Lancer le déchargement des sacs"},
		]
	if kind == "foreman":
		dialogue_choices = [
			{"id": "reinforce_team", "label": "Renforcer l equipe (150 k)"},
			{"id": "order_cement", "label": "Commander 20 sacs de ciment (110 k)"},
			{"id": "reorganize", "label": "Reorganiser le planning"}
		]
	return _current_dialogue()

func advance_dialogue() -> String:
	if dialogue_lines.is_empty():
		return "__DIALOGUE_END__"
	dialogue_index += 1
	if dialogue_index >= dialogue_lines.size():
		_end_dialogue()
		return "__DIALOGUE_END__"
	return _current_dialogue()

func _current_dialogue() -> String:
	return dialogue_lines[dialogue_index]

func get_available_choices() -> Array[Dictionary]:
	if dialogue_index < dialogue_lines.size() - 1:
		return []
	return dialogue_choices
func choose_dialogue_option(choice_id: String) -> String:
	if choice_id == "unload_cement":
		var unload_result := _start_delivery_unload()
		dialogue_choices.clear()
		dialogue_lines = [unload_result]
		dialogue_index = 0
		return unload_result
	var valid := false
	for option in dialogue_choices:
		if str(option.get("id", "")) == choice_id:
			valid = true
			break
	if not valid:
		return "Decision indisponible."
	dialogue_choices.clear()
	decision_feedback = ""
	decision_selected.emit(choice_id)
	if decision_feedback.is_empty():
		decision_feedback = "Decision transmise."
	dialogue_lines = [decision_feedback]
	dialogue_index = 0
	return decision_feedback

func set_decision_feedback(message: String) -> void:
	decision_feedback = message

func _end_dialogue() -> void:
	if engaged_worker != null:
		engaged_worker = null
	action_state = "idle"
	dialogue_lines.clear()
	dialogue_choices.clear()
	dialogue_index = 0

func _find_worker(worker_name: String) -> Node3D:
	for worker in workers:
		var actor: Node3D = worker["actor"]
		if actor.name == worker_name:
			return actor
	return null

func _worker_dialogue(worker_name: String) -> Array[String]:
	match worker_name:
		"Maçon":
			return ["Bonjour Directeur. Nous préparons la prochaine partie de la maçonnerie.", "Il nous faut un approvisionnement régulier et un contrôle des niveaux avant de continuer.", "Je reste disponible si vous souhaitez vérifier le travail avec le chef de chantier."]
		"Manœuvre":
			return ["Bonjour chef ! Je transporte les matériaux vers les zones de travail.", "La circulation doit rester dégagée pour éviter les pertes de temps et les accidents.", "Je retourne auprès de l'équipe."]
		"Conducteur d'engin":
			return ["Bonjour. Je suis chargé de surveiller l'équipement et les manœuvres.", "Un contrôle quotidien permet de repérer les bruits ou vibrations anormaux.", "Je vous préviens si une intervention est nécessaire."]
		_:
			return ["Bonjour Directeur. L'équipe poursuit les travaux.", "Nous vous signalerons les besoins et les difficultés rencontrées."]


func _add_worker(label: String, skin: Color, clothing: Color, position: Vector3, points: Array[Vector3], speed: float, offset: float) -> void:
	var actor := _create_person(label, skin, clothing, position, 0.88)
	workers.append({"actor": actor, "points": points, "target": 1, "speed": speed, "offset": offset, "task": "patrol"})

func _create_person(label: String, skin: Color, clothing: Color, position: Vector3, scale_factor: float) -> Node3D:
	var root := Node3D.new()
	root.name = label
	root.position = position
	root.scale = Vector3.ONE * scale_factor
	add_child(root)
	_add_person_part(root, "Body", CapsuleMesh.new(), Vector3(0, 1.12, 0), Vector3(0.48, 0.9, 0.3), clothing)
	_add_person_part(root, "Head", SphereMesh.new(), Vector3(0, 1.92, 0), Vector3(0.27, 0.3, 0.27), skin)
	_add_person_part(root, "Helmet", SphereMesh.new(), Vector3(0, 2.12, 0), Vector3(0.34, 0.14, 0.34), GOLD)
	_add_person_part(root, "Helmet brim", CylinderMesh.new(), Vector3(0, 2.075, 0), Vector3(0.42, 0.035, 0.42), GOLD)
	_add_person_part(root, "High visibility vest front", BoxMesh.new(), Vector3(0, 1.24, 0.16), Vector3(0.30, 0.52, 0.035), Color("#F4B52B"))
	_add_person_part(root, "Reflective vest stripe", BoxMesh.new(), Vector3(0, 1.28, 0.185), Vector3(0.31, 0.07, 0.025), Color("#E8E9DF"))
	var left_arm := _make_limb(root, "Bras gauche", Vector3(-0.34, 1.45, 0), skin, 0.12, 0.62)
	var right_arm := _make_limb(root, "Bras droit", Vector3(0.34, 1.45, 0), skin, 0.12, 0.62)
	var left_leg := _make_limb(root, "Jambe gauche", Vector3(-0.15, 0.62, 0), STEEL, 0.14, 0.72)
	var right_leg := _make_limb(root, "Jambe droite", Vector3(0.15, 0.62, 0), STEEL, 0.14, 0.72)
	root.set_meta("limbs", [left_arm, right_arm, left_leg, right_leg])
	return root

func _animate_person(actor: Node3D, time_value: float, amount: float) -> void:
	var limbs: Array = actor.get_meta("limbs", [])
	if limbs.size() != 4:
		return
	var swing := sin(time_value) * amount * 0.55
	limbs[0].rotation.x = swing
	limbs[1].rotation.x = -swing
	limbs[2].rotation.x = -swing
	limbs[3].rotation.x = swing
	actor.position.y = absf(sin(time_value * 2.0)) * amount * 0.025

func _make_limb(parent: Node3D, label: String, pivot_position: Vector3, color: Color, radius: float, length: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = label
	pivot.position = pivot_position
	parent.add_child(pivot)
	var limb := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = length
	limb.mesh = mesh
	limb.position = Vector3(0, -length * 0.42, 0)
	limb.material_override = _material(color)
	pivot.add_child(limb)
	return pivot

func _add_person_part(parent: Node3D, label: String, mesh: PrimitiveMesh, position: Vector3, dimensions: Vector3, color: Color) -> void:
	var part := MeshInstance3D.new()
	part.name = label
	if mesh is CapsuleMesh:
		mesh.radius = dimensions.x * 0.5
		mesh.height = dimensions.y
	part.mesh = mesh
	part.position = position
	part.scale = Vector3.ONE if mesh is CapsuleMesh else dimensions
	part.material_override = _material(color)
	parent.add_child(part)

func _add_box(label: String, position: Vector3, dimensions: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.position = position
	instance.material_override = _material(color)
	add_child(instance)
	return instance

func _add_box_at(parent: Node3D, label: String, position: Vector3, dimensions: Vector3, color: Color) -> void:
	var instance := MeshInstance3D.new()
	instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.position = position
	instance.material_override = _material(color)
	parent.add_child(instance)

func _add_cylinder(label: String, position: Vector3, radius: float, height: float, color: Color) -> void:
	var instance := MeshInstance3D.new()
	instance.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	instance.mesh = mesh
	instance.position = position
	instance.material_override = _material(color)
	add_child(instance)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.72
	return material
