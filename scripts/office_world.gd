extends Node3D

const HumanoidAssetLoader = preload("res://scripts/humanoid_asset_loader.gd")
const AutonomousPathfinder = preload("res://scripts/autonomous_pathfinder.gd")
signal reception_case_received(case_data: Dictionary)
## First playable 3D office slice: procedural furniture, people and continuous animation.

const FLOOR_MAT := Color("#555E5D")
const WALL_MAT := Color("#808681")
const DARK_MAT := Color("#303844")
const WOOD_MAT := Color("#805A3B")
const GOLD_MAT := Color("#F2A900")
const GLASS_MAT := Color("#6E9BAA")
const PLAYER_MAT := Color("#D89A55")

var tutorial_guide_gender := "woman"
var tutorial_guide_actor: Node3D
var tutorial_guide_dialogue: Label3D
var tutorial_marker: Node3D
var tutorial_marker_ring: MeshInstance3D
var tutorial_marker_orb: MeshInstance3D
var tutorial_marker_label: Label3D
var tutorial_marker_target := Vector3.ZERO
var tutorial_guide_talk_animation := false

var player: Node3D
var navigation_planner
var navigation_path: Array[Vector3] = []
var navigation_path_index := 0
var navigation_destination := Vector3.INF
var staff: Array[Dictionary] = []
var move_direction := Vector2.ZERO
var director_auto_targets: Array[Vector3] = []
var director_auto_target_index := 0
var director_auto_pause := 0.0
var player_appearance_index := 0
var material_cache: Dictionary = {}
var walk_clock := 0.0
var elapsed := 0.0
var status_label: Label3D
var follow_camera: Camera3D
var camera_mode := "follow"
var department_camera_focus := false
var department_focus_target := Vector3.ZERO
var interaction_points: Array[Dictionary] = []
var nearby_interaction: Dictionary = {}
var pending_interaction: Dictionary = {}
var interaction_cooldown := 0.0
var action_state := "idle"
var engaged_worker: Node3D
var meeting_active := false
var city_traffic: Array[Dictionary] = []
var city_pedestrians: Array[Dictionary] = []
var company_display_name := "VOTRE ENTREPRISE"
var owned_personal_assets: Array = []
var personal_property_root: Node3D
var property_inside := false
var personal_car_door: Node3D
var personal_car_door_open := false
var personal_car: Node3D
var personal_car_wheels: Array[Node3D] = []
var driving_speed := 0.0
var personal_car_route_targets: Array[Vector3] = [Vector3(18.0, 0.12, 1.0), Vector3(18.0, 0.12, 9.0), Vector3(10.0, 0.12, 9.0), Vector3(10.0, 0.12, 1.0)]
var personal_car_route_index := 0
var personal_car_route_pause := 0.0
var office_inventory: Dictionary = {}
var office_expansion_level := 0
var expansion_under_construction := false
var expansion_days_remaining := 0
var hired_staff_data: Array = []
var construction_mixer_drum: MeshInstance3D
var construction_hoist_load: Node3D
var receptionist: Node3D
var waiting_visitor: Node3D
var visitor_is_arriving := false
var visitor_target_position := Vector3(-4.2, 0, 5.35)
var next_visitor_arrival := 4.0
var visitor_counter := 0
var reception_enabled := false
var reception_phone_indicator: MeshInstance3D
var reception_call_ready := false
var next_reception_call := 8.0
var reception_mail_indicator: MeshInstance3D
var reception_mail_ready := false
var next_reception_mail := 15.0

func _ready() -> void:
	_build_environment()
	_build_city_exterior()
	_build_office()
	if _has_purchased_department():
		_build_architectural_finishings()
		_build_hq_public_realm()
	_build_personal_property()
	_build_navigation_planner()
	_build_camera()
	_setup_director_auto_route()
	_build_tutorial_guide()
	_build_tutorial_marker()

func set_tutorial_guide(value: String) -> void:
	tutorial_guide_gender = "man" if value == "man" else "woman"

func _build_tutorial_guide() -> void:
	var is_woman := tutorial_guide_gender == "woman"
	var guide_name := "Conseillère personnelle" if is_woman else "Conseiller personnel"
	var skin := Color("#8C5B43") if is_woman else Color("#A66F50")
	var outfit := Color("#222A32")
	tutorial_guide_actor = _create_person(guide_name, skin, outfit, Vector3(-2.2, 0.0, 3.0), 1.0, true, false)
	if tutorial_guide_actor == null:
		return
	tutorial_guide_actor.name = "Tutorial Guide"
	var badge := Label3D.new()
	badge.name = "Guide name badge"
	badge.text = "CONSEILLÈRE" if is_woman else "CONSEILLER"
	badge.font_size = 30
	badge.pixel_size = 0.006
	badge.modulate = Color("#F2C47D")
	badge.position = Vector3(0.0, 2.35, 0.0)
	tutorial_guide_actor.add_child(badge)
	tutorial_guide_dialogue = Label3D.new()
	tutorial_guide_dialogue.name = "Guide welcome dialogue"
	tutorial_guide_dialogue.text = "Bienvenue au siège. Je suis là pour te guider."
	tutorial_guide_dialogue.font_size = 34
	tutorial_guide_dialogue.pixel_size = 0.007
	tutorial_guide_dialogue.modulate = Color("#FFFFFF")
	tutorial_guide_dialogue.position = Vector3(0.0, 3.15, 0.0)
	tutorial_guide_dialogue.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tutorial_guide_actor.add_child(tutorial_guide_dialogue)
	CharacterAnimationDriver.play(tutorial_guide_actor, "idle")

func _build_tutorial_marker() -> void:
	tutorial_marker = Node3D.new()
	tutorial_marker.name = "Tutorial objective beacon"
	tutorial_marker.visible = false
	add_child(tutorial_marker)
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.72
	ring_mesh.outer_radius = 0.88
	tutorial_marker_ring = MeshInstance3D.new()
	tutorial_marker_ring.name = "Pulsing objective ring"
	tutorial_marker_ring.mesh = ring_mesh
	var ring_material := StandardMaterial3D.new()
	ring_material.albedo_color = Color("#F2A900")
	ring_material.emission_enabled = true
	ring_material.emission = Color("#FFB52E")
	ring_material.emission_energy_multiplier = 2.2
	ring_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tutorial_marker_ring.material_override = ring_material
	tutorial_marker_ring.position.y = 0.10
	tutorial_marker_ring.rotation.x = PI * 0.5
	tutorial_marker.add_child(tutorial_marker_ring)

	var beam_mesh := CylinderMesh.new()
	beam_mesh.top_radius = 0.035
	beam_mesh.bottom_radius = 0.22
	beam_mesh.height = 1.75
	var beam := MeshInstance3D.new()
	beam.name = "Objective light beam"
	beam.mesh = beam_mesh
	var beam_material := StandardMaterial3D.new()
	beam_material.albedo_color = Color("#FFC247", 0.22)
	beam_material.emission_enabled = true
	beam_material.emission = Color("#F2A900")
	beam_material.emission_energy_multiplier = 1.4
	beam_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam.material_override = beam_material
	beam.position.y = 1.0
	tutorial_marker.add_child(beam)

	var orb_mesh := SphereMesh.new()
	orb_mesh.radius = 0.19
	orb_mesh.height = 0.38
	tutorial_marker_orb = MeshInstance3D.new()
	tutorial_marker_orb.name = "Floating objective orb"
	tutorial_marker_orb.mesh = orb_mesh
	var orb_material := StandardMaterial3D.new()
	orb_material.albedo_color = Color("#FFF0B8")
	orb_material.emission_enabled = true
	orb_material.emission = Color("#FFC247")
	orb_material.emission_energy_multiplier = 3.0
	orb_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tutorial_marker_orb.material_override = orb_material
	tutorial_marker_orb.position.y = 2.05
	tutorial_marker.add_child(tutorial_marker_orb)

	tutorial_marker_label = Label3D.new()
	tutorial_marker_label.name = "Objective beacon label"
	tutorial_marker_label.text = "OBJECTIF"
	tutorial_marker_label.font_size = 34
	tutorial_marker_label.pixel_size = 0.006
	tutorial_marker_label.modulate = Color("#FFF0B8")
	tutorial_marker_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tutorial_marker_label.position.y = 2.55
	tutorial_marker.add_child(tutorial_marker_label)


func set_tutorial_focus(step: int) -> void:
	var targets := [
		{"position": Vector3(-6.2, 0.0, 3.55), "label": "ACCUEIL"},
		{"position": Vector3(15.0, 0.0, 0.0), "label": "FINANCES"},
		{"position": Vector3(11.0, 0.0, 0.0), "label": "RECRUTEMENT"},
		{"position": Vector3(15.0, 0.0, 4.65), "label": "APPELS D'OFFRES"},
		{"position": Vector3(4.0, 0.0, 6.0), "label": "CHANTIERS"},
		{"position": Vector3(4.0, 0.0, 6.0), "label": "LIVRAISON"},
		{"position": Vector3(11.0, 0.0, -4.65), "label": "INVESTISSEMENTS"}
	]
	var index := clampi(step, 0, targets.size() - 1)
	tutorial_marker_target = targets[index]["position"]
	if tutorial_marker != null:
		tutorial_marker.position = tutorial_marker_target
		tutorial_marker.visible = true
	if tutorial_marker_label != null:
		tutorial_marker_label.text = str(targets[index]["label"])
	if tutorial_guide_actor != null:
		var direction: Vector3 = tutorial_marker_target - tutorial_guide_actor.position
		direction.y = 0.0
		if direction.length() > 0.1:
			tutorial_guide_actor.rotation.y = atan2(direction.x, direction.z)
		tutorial_guide_talk_animation = CharacterAnimationDriver.play(tutorial_guide_actor, "talk")


func set_company_name(value: String) -> void:
	company_display_name = value.strip_edges()
	if company_display_name.is_empty():
		company_display_name = "VOTRE ENTREPRISE"

func set_personal_assets(value: Array) -> void:
	owned_personal_assets = value.duplicate(true)

func _has_purchased_department() -> bool:
	for room_id in ["room_architects","room_technicians","room_admin","room_finance","room_purchases","room_meeting"]:
		if int(office_inventory.get(room_id, 0)) > 0:
			return true
	return false

func set_player_appearance(value: int) -> void:
	player_appearance_index = clampi(value, 0, 3)

func set_office_inventory(value: Dictionary) -> void:
	office_inventory = value.duplicate(true)


func toggle_camera_mode() -> String:
	camera_mode = "cinematic" if camera_mode == "follow" else "follow"
	return "CAMÉRA : CINÉMATIQUE" if camera_mode == "cinematic" else "CAMÉRA : SUIVI"

func get_camera_mode_label() -> String:
	return "CAMÉRA : CINÉMATIQUE" if camera_mode == "cinematic" else "CAMÉRA : SUIVI"

func set_department_focus(room_id: String) -> void:
	var room_centers := {
		"room_architects":Vector3(11.0,0,-4.65),
		"room_technicians":Vector3(15.0,0,-4.65),
		"room_admin":Vector3(11.0,0,0.0),
		"room_finance":Vector3(15.0,0,0.0),
		"room_purchases":Vector3(11.0,0,4.65),
		"room_meeting":Vector3(15.0,0,4.65)
	}
	if not room_centers.has(room_id) or follow_camera == null:
		return
	department_focus_target = room_centers[room_id] + Vector3(0, 0.65, 0)
	department_camera_focus = true
	follow_camera.global_position = department_focus_target + Vector3(0, 5.2, 6.0)
	follow_camera.look_at(department_focus_target, Vector3.UP)

func set_office_expansion_level(value: int) -> void:
	office_expansion_level = clampi(value, 0, 1)

func set_expansion_construction_status(active: bool, days_remaining: int) -> void:
	expansion_under_construction = active
	expansion_days_remaining = maxi(days_remaining, 0)

func set_hired_staff(value: Array) -> void:
	hired_staff_data = value.duplicate(true)

func set_move_direction(_direction: Vector2) -> void:
	# Le déplacement manuel est désactivé : le dirigeant suit les itinéraires automatiques.
	move_direction = Vector2.ZERO

func _process(delta: float) -> void:
	delta *= GameSimulation.speed
	elapsed += delta
	if tutorial_marker != null and tutorial_marker.visible and tutorial_guide_actor != null and not tutorial_guide_talk_animation:
		var guide_limbs: Array = tutorial_guide_actor.get_meta("limbs", [])
		if guide_limbs.size() == 4:
			guide_limbs[0].rotation.x = -1.05 + sin(elapsed * 2.0) * 0.10
			guide_limbs[0].rotation.z = 0.24
			guide_limbs[1].rotation.x = 0.10 + sin(elapsed * 1.4) * 0.05
			guide_limbs[1].rotation.z = -0.05
		var guide_head := tutorial_guide_actor.get_node_or_null("Head") as MeshInstance3D
		if guide_head != null:
			guide_head.rotation.x = sin(elapsed * 1.8) * 0.025
	if tutorial_marker != null:
		var pulse := 1.0 + sin(elapsed * 3.2) * 0.12
		tutorial_marker_ring.scale = Vector3.ONE * pulse
		tutorial_marker_ring.rotation.y += delta * 0.65
		tutorial_marker_orb.position.y = 2.05 + sin(elapsed * 2.4) * 0.16
	if construction_mixer_drum != null:
		construction_mixer_drum.rotate_z(delta * 1.8)
	if construction_hoist_load != null:
		construction_hoist_load.position.y = 1.35 + sin(elapsed * 1.25) * 0.42
	if reception_enabled and not reception_call_ready and elapsed >= next_reception_call:
		reception_call_ready = true
	if reception_phone_indicator != null:
		reception_phone_indicator.visible = reception_call_ready and fposmod(elapsed, 0.9) < 0.48
	if reception_enabled and not reception_mail_ready and elapsed >= next_reception_mail:
		reception_mail_ready = true
	if reception_mail_indicator != null:
		reception_mail_indicator.visible = reception_mail_ready and fposmod(elapsed, 1.1) < 0.58
	if receptionist != null:
		_animate_person(receptionist, elapsed * 1.35, 0.06)
		var concierge_limbs: Array = receptionist.get_meta("limbs", [])
		if concierge_limbs.size() == 4:
			concierge_limbs[0].rotation.x = 0.22 + sin(elapsed * 1.1) * 0.08
			concierge_limbs[1].rotation.x = 0.18 - sin(elapsed * 1.1) * 0.06
		var concierge_head := receptionist.get_node_or_null("Head") as MeshInstance3D
		if concierge_head != null:
			concierge_head.rotation.y = sin(elapsed * 0.55) * 0.12
	if waiting_visitor != null and is_instance_valid(waiting_visitor):
		if visitor_is_arriving:
			waiting_visitor.position = waiting_visitor.position.move_toward(visitor_target_position, delta * 1.25)
			var arrival_direction := visitor_target_position - waiting_visitor.position
			if arrival_direction.length() > 0.08:
				waiting_visitor.rotation.y = atan2(arrival_direction.x, arrival_direction.z)
				_animate_person(waiting_visitor, elapsed * 4.5, 0.42)
			else:
				waiting_visitor.position = visitor_target_position
				visitor_is_arriving = false
				waiting_visitor.rotation.y = PI
				_apply_sitting_pose(waiting_visitor, true)
				_add_interaction("Client en attente • présenter son projet", visitor_target_position, "visitor", Vector3(-3.2, 0, 5.35), -PI / 2.0)
		elif waiting_visitor == engaged_worker:
			var visitor_look := player.global_position - waiting_visitor.global_position
			visitor_look.y = 0.0
			if visitor_look.length() > 0.1:
				waiting_visitor.rotation.y = lerp_angle(waiting_visitor.rotation.y, atan2(visitor_look.x, visitor_look.z), minf(delta * 4.0, 1.0))
			_animate_meeting_pose(waiting_visitor, elapsed)
		else:
			_animate_person(waiting_visitor, elapsed * 1.1, 0.035)
	elif reception_enabled and elapsed >= next_visitor_arrival:
		_spawn_reception_visitor()
	interaction_cooldown = maxf(interaction_cooldown - delta, 0.0)
	if player != null:
		var direction := Vector3.ZERO
		if action_state == "driving" and personal_car != null:
			if personal_car_route_pause > 0.0:
				personal_car_route_pause = maxf(personal_car_route_pause - delta, 0.0)
				driving_speed = move_toward(driving_speed, 0.0, delta * 5.0)
			else:
				var car_target := personal_car_route_targets[personal_car_route_index]
				var car_offset := car_target - personal_car.position
				car_offset.y = 0.0
				if car_offset.length() < 0.85:
					personal_car_route_index = (personal_car_route_index + 1) % personal_car_route_targets.size()
					personal_car_route_pause = 0.55
				else:
					var car_heading := atan2(-car_offset.x, -car_offset.z)
					personal_car.rotation.y = lerp_angle(personal_car.rotation.y, car_heading, minf(delta * 2.4, 1.0))
					driving_speed = move_toward(driving_speed, 3.8, delta * 2.8)
					var car_forward := -personal_car.global_transform.basis.z
					personal_car.position += car_forward * driving_speed * delta
			personal_car.position.x = clampf(personal_car.position.x, 7.5, 22.0)
			personal_car.position.z = clampf(personal_car.position.z, -5.0, 13.0)
			player.position = personal_car.position + Vector3(0, 0.1, 0)
			for wheel in personal_car_wheels:
				wheel.rotate_x(driving_speed * delta / 0.36)
			for point_index in range(interaction_points.size()):
				if str(interaction_points[point_index].get("kind", "")) == "personal_car":
					interaction_points[point_index]["position"] = personal_car.position + Vector3(-1.8, 0, 0)
					interaction_points[point_index]["action_position"] = personal_car.position + Vector3(-1.8, 0, 0)
		elif action_state == "walking_to_action":
			var target_position: Vector3 = pending_interaction.get("action_position", pending_interaction.get("position", player.position))
			if str(pending_interaction.get("kind", "")) == "staff":
				var target_actor := pending_interaction.get("actor") as Node3D
				if target_actor != null and is_instance_valid(target_actor):
					target_position = target_actor.position + Vector3(0, 0, 1.15)
			var offset := target_position - player.position
			offset.y = 0.0
			if offset.length() <= 0.55:
				var arrived_interaction := pending_interaction.duplicate()
				pending_interaction.clear()
				action_state = "idle"
				nearby_interaction = arrived_interaction
				interaction_cooldown = 0.0
				call_deferred("interact")
			else:
				direction = _navigation_direction(target_position)
		elif action_state == "idle":
			if move_direction.length() > 0.05:
				var camera_basis := follow_camera.global_transform.basis if follow_camera != null else Basis.IDENTITY
				var forward := -camera_basis.z
				var right := camera_basis.x
				forward.y = 0.0
				right.y = 0.0
				direction = (right.normalized() * move_direction.x + forward.normalized() * -move_direction.y).normalized()
			else:
				direction = _director_auto_direction(delta)
		if action_state != "driving" and direction.length() > 0.05:
			player.position += direction * 3.5 * delta
			_keep_player_inside_compound()
			player.rotation.y = lerp_angle(player.rotation.y, atan2(direction.x, direction.z), minf(delta * 10.0, 1.0))
			walk_clock += delta * 9.0
			_animate_person(player, walk_clock, 1.0)
		elif action_state == "working":
			_animate_work_pose(player, elapsed)
		elif action_state == "meeting":
			_animate_meeting_pose(player, elapsed)
		else:
			_animate_person(player, elapsed, 0.12)
		_keep_player_inside_compound()
		_update_follow_camera(delta)
		_update_interaction_hint()
	for i in range(staff.size()):
		var worker: Dictionary = staff[i]
		var actor: Node3D = worker["actor"]
		if meeting_active:
			_animate_meeting_pose(actor, elapsed + float(worker["offset"]))
			continue
		if bool(worker.get("working", false)):
			var work_position: Vector3 = worker.get("work_position", actor.position)
			var staff_clock := elapsed + float(worker["offset"]) + float(i) * 28.0
			var break_phase := fposmod(staff_clock, 150.0)
			var should_take_break := int(office_inventory.get("canteen", 0)) > 0 and break_phase >= 95.0 and break_phase < 120.0
			var break_seats := [Vector3(4.0,0,3.9),Vector3(6.4,0,3.9),Vector3(4.0,0,6.1),Vector3(6.4,0,6.1)]
			var break_position: Vector3 = break_seats[i % break_seats.size()]
			var target_position: Vector3 = break_position if should_take_break else work_position
			if bool(worker.get("break_mode", false)) != should_take_break:
				worker["break_mode"] = should_take_break
				if not should_take_break:
					_apply_sitting_pose(actor, false)
			var distance_to_target := actor.position.distance_to(target_position)
			if distance_to_target > 0.14:
				var direction_to_target := target_position - actor.position
				direction_to_target.y = 0.0
				actor.position = actor.position.move_toward(target_position, delta * 1.15)
				if direction_to_target.length() > 0.08:
					actor.rotation.y = lerp_angle(actor.rotation.y, atan2(direction_to_target.x, direction_to_target.z), minf(delta * 4.0, 1.0))
				_animate_person(actor, elapsed * 3.0 + float(worker["offset"]), 0.35)
			else:
				actor.position = target_position
				if should_take_break:
					_apply_sitting_pose(actor, true)
					actor.position.y = 0.0
					actor.rotation.y = sin(elapsed * 0.35 + float(worker["offset"])) * 0.04
				else:
					_animate_employee_role_pose(actor, elapsed + float(worker["offset"]), str(worker.get("role", "")))
			staff[i] = worker
			continue
		if actor == engaged_worker:
			var toward_player := player.global_position - actor.global_position
			toward_player.y = 0.0
			if toward_player.length() > 0.1:
				actor.rotation.y = lerp_angle(actor.rotation.y, atan2(toward_player.x, toward_player.z), minf(delta * 4.0, 1.0))
			_animate_person(actor, elapsed * 4.0, 0.25)
			continue
		var phase := elapsed * float(worker["speed"]) + float(worker["offset"])
		var target: Vector3 = worker["points"][int(phase / 5.0) % worker["points"].size()]
		var next_position := actor.position.move_toward(target, delta * 1.0)
		actor.position = next_position
		var flat := target - actor.position
		if flat.length() > 0.08:
			actor.rotation.y = atan2(flat.x, flat.z)
			_animate_person(actor, elapsed * 3.0 + float(worker["offset"]), 0.55)
		else:
			var role_name := str(worker.get("role", ""))
			if role_name.to_lower().contains("ouvrier") or role_name.to_lower().contains("maçon") or role_name.to_lower().contains("chantier"):
				_animate_worksite_role_pose(actor, elapsed + float(worker["offset"]), role_name)
			else:
				_animate_person(actor, elapsed * 3.0 + float(worker["offset"]), 0.08)
	for vehicle in city_traffic:
		var car: Node3D = vehicle["actor"]
		car.position.z += float(vehicle["speed"]) * delta
		if car.position.z > 18.0:
			car.position.z = -18.0
	for pedestrian in city_pedestrians:
		var passerby: Node3D = pedestrian["actor"]
		passerby.position.z += float(pedestrian["speed"]) * delta
		if float(pedestrian["speed"]) >= 0.0 and passerby.position.z > 17.0:
			passerby.position.z = -17.0
		elif float(pedestrian["speed"]) < 0.0 and passerby.position.z < -17.0:
			passerby.position.z = 17.0
		_animate_person(passerby, elapsed * 4.0 + float(pedestrian["offset"]), 0.45)

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#31516E")
	sky_material.sky_horizon_color = Color("#B8C7D0")
	sky_material.ground_bottom_color = Color("#3A4147")
	sky_material.ground_horizon_color = Color("#A3A9AA")
	sky_material.sun_angle_max = 18.0
	sky_material.use_debanding = true
	sky.sky_material = sky_material
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.36
	environment.ambient_light_color = Color("#AEB7B5")
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 0.80
	environment.glow_enabled = true
	environment.glow_intensity = 0.22
	environment.glow_strength = 0.55
	environment.glow_bloom = 0.04
	world_env.environment = environment
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 0.76
	sun.light_color = Color("#E8DCC8")
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 55.0
	sun.light_angular_distance = 0.35
	add_child(sun)


func _build_city_exterior() -> void:
	# Modern Kandora skyline, visible through the headquarters glass facade.
	_add_box("City avenue", Vector3(-13.2, -0.10, -1.0), Vector3(5.8, 0.18, 34.0), Color("#343B43"))
	_add_box("Avenue center marking", Vector3(-13.2, 0.005, -1.0), Vector3(0.10, 0.02, 34.0), Color("#E5D8A8"))
	for mark_index in range(12):
		_add_box("Broken road lane marking", Vector3(-13.2, 0.012, -16.0 + float(mark_index) * 3.0), Vector3(0.07, 0.025, 1.25), Color("#E8E3D1"))
	_add_box("Road edge line", Vector3(-10.75, 0.012, -1.0), Vector3(0.055, 0.025, 34.0), Color("#D6DCE0"))
	_add_box("Road edge line", Vector3(-15.65, 0.012, -1.0), Vector3(0.055, 0.025, 34.0), Color("#D6DCE0"))
	_add_box("City sidewalk", Vector3(-9.9, 0.02, -1.0), Vector3(1.0, 0.12, 34.0), Color("#AEB6BC"))
	_add_box("Opposite sidewalk", Vector3(-16.5, 0.02, -1.0), Vector3(0.8, 0.12, 34.0), Color("#AEB6BC"))
	var building_data := [
		{"x": -20.0, "z": -9.0, "w": 5.0, "d": 8.0, "h": 13.0, "c": Color("#8999A7"), "district": "BUSINESS"},
		{"x": -21.0, "z": 2.0, "w": 5.5, "d": 7.0, "h": 9.0, "c": Color("#C0C6C9"), "district": "RESIDENTIAL"},
		{"x": -27.0, "z": -5.0, "w": 6.0, "d": 9.0, "h": 18.0, "c": Color("#657989"), "district": "BUSINESS"},
		{"x": -27.0, "z": 8.0, "w": 5.0, "d": 7.0, "h": 11.0, "c": Color("#B5AFA6"), "district": "RESIDENTIAL"}
	]
	for index in range(building_data.size()):
		var data: Dictionary = building_data[index]
		var center := Vector3(float(data["x"]), float(data["h"]) * 0.5, float(data["z"]))
		_add_box("Modern city building %d" % index, center, Vector3(float(data["w"]), float(data["h"]), float(data["d"])), data["c"])
		_add_box("Building roof edge %d" % index, center + Vector3(0, float(data["h"]) * 0.5 + 0.12, 0), Vector3(float(data["w"]) + 0.25, 0.24, float(data["d"]) + 0.25), Color("#303B46"))
		_add_box("Building podium %d" % index, Vector3(float(data["x"]), 0.65, float(data["z"])), Vector3(float(data["w"]) + 0.12, 1.3, float(data["d"]) + 0.12), Color("#56616A"))
		# Contemporary curtain-wall rhythm: reflective glass, mullions and slab bands.
		for floor_index in range(int(float(data["h"]) / 2.5)):
			var floor_y := 1.4 + float(floor_index) * 2.5
			_add_box("Facade slab band", Vector3(float(data["x"]) + float(data["w"]) * 0.5 + 0.055, floor_y + 0.82, float(data["z"])), Vector3(0.12, 0.10, float(data["d"]) + 0.10), Color("#D0D4D5"))
			for window_index in range(3):
				var window_z := float(data["z"]) - float(data["d"]) * 0.36 + float(window_index) * float(data["d"]) * 0.36
				var glass := _add_box("City facade glazing", Vector3(float(data["x"]) + float(data["w"]) * 0.5 + 0.045, floor_y, window_z), Vector3(0.055, 1.25, 0.92), Color("#426477"))
				glass.material_override = _surface_material(Color("#63899B", 0.82), 0.16, 0.42, true)
				_add_box("Window vertical mullion", Vector3(float(data["x"]) + float(data["w"]) * 0.5 + 0.09, floor_y, window_z - 0.49), Vector3(0.10, 1.38, 0.055), Color("#303C48"))
		for fin_index in range(4):
			var fin_z := float(data["z"]) - float(data["d"]) * 0.42 + float(fin_index) * float(data["d"]) * 0.28
			_add_box("Facade vertical fin", Vector3(float(data["x"]) + float(data["w"]) * 0.5 + 0.10, float(data["h"]) * 0.5, fin_z), Vector3(0.16, float(data["h"]), 0.12), Color("#394A58"))
		_add_box("Roof mechanical room", Vector3(float(data["x"]), float(data["h"]) + 0.9, float(data["z"])), Vector3(float(data["w"]) * 0.38, 1.5, float(data["d"]) * 0.35), Color("#707C83"))
		_add_box("Roof parapet", Vector3(float(data["x"]), float(data["h"]) + 0.18, float(data["z"]) + float(data["d"]) * 0.48), Vector3(float(data["w"]), 0.38, 0.12), Color("#303B46"))
		# Distinct roof language separates office towers from residential blocks.
		if str(data["district"]) == "RESIDENTIAL":
			_add_box("Residential rooftop terrace", Vector3(float(data["x"]), float(data["h"]) + 0.34, float(data["z"])), Vector3(float(data["w"]) * 0.72, 0.10, float(data["d"]) * 0.62), Color("#8E8A80"))
			_add_box("Residential rooftop water tank", Vector3(float(data["x"]) - float(data["w"]) * 0.22, float(data["h"]) + 1.0, float(data["z"]) - float(data["d"]) * 0.18), Vector3(0.85, 1.25, 0.85), Color("#697D88"))
			for solar_index in range(2):
				var panel := _add_box("Residential solar panel", Vector3(float(data["x"]) + float(solar_index) * 0.9, float(data["h"]) + 0.48, float(data["z"]) + float(data["d"]) * 0.18), Vector3(0.72, 0.06, 1.0), Color("#263F55"))
				panel.rotation.x = -0.16
		else:
			for hvac_index in range(3):
				_add_box("Office rooftop HVAC unit", Vector3(float(data["x"]) - 1.0 + float(hvac_index) * 0.9, float(data["h"]) + 0.62, float(data["z"])), Vector3(0.62, 0.72, 0.72), Color("#AAB4BA"))
		# Ground-floor retail frontage facing the avenue: glazing, doors and orange sign fascia.
		var frontage_x := float(data["x"]) + float(data["w"]) * 0.5 + 0.16
		for shop_index in range(2):
			var shop_z := float(data["z"]) - float(data["d"]) * 0.25 + float(shop_index) * float(data["d"]) * 0.5
			_add_box("Retail glass frontage", Vector3(frontage_x, 1.05, shop_z), Vector3(0.06, 1.65, 1.55), Color("#52798A"))
			_add_box("Retail entrance door", Vector3(frontage_x + 0.045, 0.95, shop_z - 0.52), Vector3(0.045, 1.45, 0.42), Color("#344B59"))
			_add_box("Retail sign fascia", Vector3(frontage_x + 0.10, 2.05, shop_z), Vector3(0.12, 0.34, 1.68), Color("#E67E3C") if shop_index == 0 else Color("#344A5B"))
			_add_box("Retail sign inset", Vector3(frontage_x + 0.17, 2.05, shop_z), Vector3(0.025, 0.12, 1.25), Color("#F4E8D7"))
			var shop_label := Label3D.new()
			shop_label.name = "Street retail sign lettering"
			shop_label.text = "CAFÉ" if shop_index == 0 else "BOUTIQUE"
			shop_label.font_size = 30
			shop_label.pixel_size = 0.006
			shop_label.modulate = Color("#FFF4E5")
			shop_label.position = Vector3(frontage_x + 0.19, 2.05, shop_z)
			shop_label.rotation.y = PI * 0.5
			shop_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			shop_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			add_child(shop_label)
		# Selected upper floors receive shallow balconies with visible railings.
		if float(data["h"]) > 10.0:
			for balcony_index in range(2):
				var balcony_y := 4.1 + float(balcony_index) * 3.0
				var balcony_z := float(data["z"]) + float(data["d"]) * 0.30
				_add_box("Balcony slab", Vector3(frontage_x + 0.28, balcony_y, balcony_z), Vector3(0.72, 0.12, 1.45), Color("#9AA6AA"))
				_add_box("Balcony glass railing", Vector3(frontage_x + 0.62, balcony_y + 0.48, balcony_z), Vector3(0.045, 0.85, 1.4), Color("#7899A6"))
				for rail_post in [-0.66, 0.66]:
					_add_box("Balcony railing post", Vector3(frontage_x + 0.62, balcony_y + 0.48, balcony_z + rail_post), Vector3(0.07, 0.9, 0.07), Color("#394A58"))
		# Exterior split air-conditioning units and discreet service conduits.
		for ac_index in range(2):
			var ac_z := float(data["z"]) - float(data["d"]) * 0.32 + float(ac_index) * float(data["d"]) * 0.64
			_add_box("Exterior AC condenser", Vector3(frontage_x + 0.18, 2.85, ac_z), Vector3(0.32, 0.42, 0.58), Color("#D5DADD"))
			_add_box("AC grille", Vector3(frontage_x + 0.35, 2.85, ac_z), Vector3(0.025, 0.26, 0.38), Color("#667780"))
	# Street furniture and planted trees along the avenue.
	for lamp_index in range(4):
		var z_pos := -13.0 + float(lamp_index) * 8.0
		_add_box("Streetlight pole", Vector3(-10.5, 2.0, z_pos), Vector3(0.10, 4.0, 0.10), Color("#424C57"))
		_add_box("Streetlight arm", Vector3(-10.9, 3.9, z_pos), Vector3(0.9, 0.08, 0.08), Color("#424C57"))
		var lamp := _add_box("Streetlight", Vector3(-11.3, 3.82, z_pos), Vector3(0.45, 0.12, 0.24), Color("#F6D98A"))
		var lamp_material := lamp.material_override as StandardMaterial3D
		lamp_material.emission_enabled = true
		lamp_material.emission = Color("#D7B96D")
	for tree_index in range(5):
		var tree_z := -14.0 + float(tree_index) * 6.0
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.10
		trunk_mesh.bottom_radius = 0.17
		trunk_mesh.height = 2.0
		trunk.mesh = trunk_mesh
		trunk.position = Vector3(-10.0, 1.0, tree_z)
		trunk.material_override = _material(Color("#76563E"))
		add_child(trunk)
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 1.0
		crown_mesh.height = 1.8
		crown.mesh = crown_mesh
		crown.position = Vector3(-10.0, 2.6, tree_z)
		crown.material_override = _material(Color("#527A61"))
		add_child(crown)
	# Slow background traffic and pedestrians make the street feel inhabited.
	_create_city_car(Vector3(-13.2, 0.18, -12.0), Color("#B9C4CC"), 2.4)
	_create_city_car(Vector3(-13.2, 0.18, 4.0), Color("#8B4E3F"), 1.8)
	var pedestrian_a := _create_person("Passant", Color("#8B5E43"), Color("#E7E8E6"), Vector3(-10.0, 0, -10.0), 0.78, false)
	var pedestrian_b := _create_person("Passante", Color("#A56F50"), Color("#4B596C"), Vector3(-10.0, 0, 3.0), 0.78, false)
	city_pedestrians.append({"actor": pedestrian_a, "speed": 0.65, "offset": 0.0})
	city_pedestrians.append({"actor": pedestrian_b, "speed": -0.48, "offset": 2.0})
	# Public-realm details: pedestrian crossing, bus shelter, seating and waste bins.
	for stripe_index in range(7):
		_add_box("Pedestrian crossing stripe", Vector3(-15.35 + float(stripe_index) * 0.72, 0.018, 11.2), Vector3(0.42, 0.025, 2.2), Color("#E8E9E6"))
	_add_box("Bus shelter base", Vector3(-9.72, 0.12, -4.0), Vector3(0.95, 0.18, 3.2), Color("#737E86"))
	_add_box("Bus shelter rear glass", Vector3(-9.30, 1.35, -4.0), Vector3(0.06, 2.25, 3.0), Color("#6D93A5"))
	_add_box("Bus shelter roof", Vector3(-9.72, 2.55, -4.0), Vector3(1.15, 0.14, 3.35), Color("#303B46"))
	for shelter_post_z in [-5.48, -2.52]:
		_add_box("Bus shelter support", Vector3(-9.72, 1.3, shelter_post_z), Vector3(0.10, 2.5, 0.10), Color("#3B4650"))
	_add_box("Bus shelter bench seat", Vector3(-9.92, 0.62, -4.0), Vector3(0.38, 0.12, 1.75), Color("#805A3B"))
	_add_box("Bus shelter bench back", Vector3(-10.08, 1.0, -4.0), Vector3(0.10, 0.68, 1.75), Color("#805A3B"))
	_add_box("Bus stop information panel", Vector3(-9.25, 1.65, -5.1), Vector3(0.08, 1.15, 0.62), Color("#E67E3C"))
	for bin_index in range(2):
		var bin_z := 6.0 + float(bin_index) * 5.0
		_add_box("Street waste bin body", Vector3(-9.72, 0.48, bin_z), Vector3(0.42, 0.88, 0.42), Color("#46565C"))
		_add_box("Street waste bin lid", Vector3(-9.72, 0.94, bin_z), Vector3(0.48, 0.10, 0.48), Color("#E67E3C"))
	for planter_index in range(3):
		var planter_z := -12.0 + float(planter_index) * 10.0
		_add_box("Sidewalk planter", Vector3(-9.75, 0.28, planter_z), Vector3(0.62, 0.52, 1.35), Color("#77736A"))
		var planter_green := _add_box("Planter foliage", Vector3(-9.75, 0.78, planter_z), Vector3(0.46, 0.62, 1.05), Color("#527A61"))
	# The company name is physically displayed on a sign fixed to the HQ facade.
	_add_box("Headquarters company sign backing", Vector3(-9.48, 3.35, -1.2), Vector3(0.18, 1.05, 5.4), Color("#202832"))
	_add_box("Headquarters company sign gold trim", Vector3(-9.37, 3.35, -1.2), Vector3(0.06, 0.08, 5.45), GOLD_MAT)
	var sign_text := Label3D.new()
	sign_text.name = "Company name facade sign"
	sign_text.text = company_display_name.to_upper()
	sign_text.font_size = clampi(88 - company_display_name.length() * 2, 30, 64)
	sign_text.pixel_size = 0.012
	sign_text.modulate = Color("#F4F6F8")
	sign_text.outline_size = 8
	sign_text.outline_modulate = Color("#151A20")
	sign_text.position = Vector3(-9.34, 3.35, -1.2)
	sign_text.rotation.y = PI * 0.5
	sign_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sign_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(sign_text)




func _build_personal_property() -> void:
	var owns_car := false
	var owns_land := false
	var owns_house := false
	var house_under_construction := false
	for asset in owned_personal_assets:
		var asset_id := str(asset.get("id", ""))
		if asset_id == "used_car" or asset_id == "new_car":
			owns_car = true
		if asset_id == "urban_land":
			owns_land = true
		if asset_id == "starter_house":
			owns_house = true
		if asset_id == "build_house":
			if str(asset.get("status", "")) == "Livré":
				owns_house = true
			else:
				house_under_construction = true
	if not owns_car and not owns_land and not owns_house and not house_under_construction:
		return
	personal_property_root = Node3D.new()
	personal_property_root.name = "Personal property district"
	add_child(personal_property_root)
	_add_box_to(personal_property_root, "Private access road", Vector3(12.0, -0.02, 1.0), Vector3(9.0, 0.08, 5.8), Color("#454C52"))
	_add_box_to(personal_property_root, "Parking bay", Vector3(10.0, 0.025, 1.0), Vector3(4.2, 0.08, 3.6), Color("#777D80"))
	for line_z in [-0.78, 2.78]:
		_add_box_to(personal_property_root, "Parking marking", Vector3(10.0, 0.075, line_z), Vector3(4.2, 0.025, 0.07), Color("#E8E5D8"))
	if owns_car:
		_create_personal_car(Vector3(10.0, 0.12, 1.0), Color("#D87936") if _has_personal_asset("new_car") else Color("#7C8992"))
		_add_interaction("Inspecter ton véhicule", Vector3(8.4, 0, 1.0), "personal_car", Vector3(8.4, 0, 1.0), 0.0)
	if owns_land or owns_house or house_under_construction:
		_add_box_to(personal_property_root, "Private residential plot", Vector3(18.0, 0.015, -1.5), Vector3(9.0, 0.08, 8.0), Color("#82916D"))
		for edge in [-5.5, 2.5]:
			_add_box_to(personal_property_root, "Plot boundary", Vector3(18.0, 0.42, edge), Vector3(9.0, 0.8, 0.12), Color("#D0C8B8"))
		for edge_x in [13.5, 22.5]:
			_add_box_to(personal_property_root, "Plot side boundary", Vector3(edge_x, 0.42, -1.5), Vector3(0.12, 0.8, 8.0), Color("#D0C8B8"))
		if owns_house:
			_create_personal_house(Vector3(18.0, 0.08, -1.5), false)
		elif house_under_construction:
			_create_personal_house(Vector3(18.0, 0.08, -1.5), true)
	var property_label := Label3D.new()
	property_label.text = "TON PATRIMOINE"
	property_label.font_size = 38
	property_label.pixel_size = 0.008
	property_label.modulate = Color("#F2A900")
	property_label.position = Vector3(15.0, 2.8, 4.0)
	personal_property_root.add_child(property_label)
	if owns_house:
		_add_interaction("Entrer dans ta maison", Vector3(18.0, 0, -4.0), "property", Vector3(18.0, 0, -3.35), 0.0)
	elif owns_land or house_under_construction:
		_add_interaction("Visiter ton terrain", Vector3(18.0, 0, 3.0), "property_land", Vector3(18.0, 0, 3.0), 0.0)


func _has_personal_asset(asset_id: String) -> bool:
	for asset in owned_personal_assets:
		if str(asset.get("id", "")) == asset_id:
			return true
	return false



func _enter_personal_house() -> void:
	if property_inside:
		return
	property_inside = true
	var interior := personal_property_root.get_node_or_null("Personal house interior") as Node3D
	if interior == null:
		interior = Node3D.new()
		interior.name = "Personal house interior"
		interior.position = Vector3(18.0, 0.08, -1.5)
		personal_property_root.add_child(interior)
		_add_box_to(interior, "Interior floor", Vector3(0, 0.08, 0), Vector3(7.2, 0.16, 5.8), Color("#C7BBA7"))
		_add_box_to(interior, "Interior back wall", Vector3(0, 1.55, -2.85), Vector3(7.2, 3.0, 0.16), Color("#E5DED1"))
		_add_box_to(interior, "Interior left wall", Vector3(-3.55, 1.55, 0), Vector3(0.16, 3.0, 5.8), Color("#E5DED1"))
		_add_box_to(interior, "Interior right wall", Vector3(3.55, 1.55, 0), Vector3(0.16, 3.0, 5.8), Color("#E5DED1"))
		_add_box_to(interior, "Interior ceiling", Vector3(0, 3.05, 0), Vector3(7.2, 0.14, 5.8), Color("#F0EADF"))
		_add_box_to(interior, "Bedroom divider", Vector3(0.15, 1.35, 0.65), Vector3(0.14, 2.5, 2.7), Color("#D7CFC1"))
		_add_box_to(interior, "Kitchen counter", Vector3(-2.45, 0.72, -1.8), Vector3(1.4, 0.18, 1.25), Color("#777F83"))
		_add_box_to(interior, "Kitchen cabinet", Vector3(-2.45, 0.38, -1.8), Vector3(1.4, 0.62, 1.2), Color("#795C43"))
		_add_box_to(interior, "Kitchen sink", Vector3(-2.45, 0.84, -1.8), Vector3(0.58, 0.06, 0.48), Color("#AEB9BC"))
		_add_box_to(interior, "Dining table", Vector3(-1.0, 0.78, 1.95), Vector3(1.35, 0.12, 0.85), Color("#79583F"))
		for chair_x in [-1.8, -0.2]:
			_add_box_to(interior, "Dining chair seat", Vector3(chair_x, 0.48, 1.95), Vector3(0.48, 0.12, 0.48), Color("#6A5140"))
			_add_box_to(interior, "Dining chair back", Vector3(chair_x, 0.85, 2.15), Vector3(0.48, 0.75, 0.12), Color("#6A5140"))
		_add_box_to(interior, "Living room rug", Vector3(-1.0, 0.18, 0.4), Vector3(3.0, 0.06, 2.0), Color("#9B7658"))
		_add_box_to(interior, "Living room sofa", Vector3(-1.0, 0.62, -0.45), Vector3(2.8, 0.78, 0.85), Color("#687D78"))
		_add_box_to(interior, "Sofa back", Vector3(-1.0, 1.0, -0.82), Vector3(2.8, 0.8, 0.22), Color("#526963"))
		_add_box_to(interior, "Coffee table", Vector3(-1.0, 0.48, 1.0), Vector3(1.6, 0.12, 0.8), Color("#76543C"))
		_add_box_to(interior, "Television console", Vector3(2.55, 0.42, -1.9), Vector3(1.3, 0.75, 0.5), Color("#684B37"))
		_add_box_to(interior, "Television screen", Vector3(2.55, 1.45, -2.55), Vector3(1.55, 1.0, 0.10), Color("#202A33"))
		_add_box_to(interior, "Bedroom bed base", Vector3(1.7, 0.35, 1.45), Vector3(2.4, 0.55, 1.65), Color("#765B4D"))
		_add_box_to(interior, "Bedroom mattress", Vector3(1.7, 0.72, 1.45), Vector3(2.35, 0.25, 1.6), Color("#E6E2D8"))
		_add_box_to(interior, "Bedroom headboard", Vector3(1.7, 1.05, 2.25), Vector3(2.5, 1.0, 0.16), Color("#604A3D"))
		_add_box_to(interior, "Wardrobe", Vector3(-2.65, 1.15, 2.0), Vector3(1.0, 2.2, 0.65), Color("#795A42"))
		_add_box_to(interior, "Ceiling light", Vector3(0, 2.9, 0), Vector3(1.0, 0.08, 0.45), Color("#F5DFA4"))
		_add_interaction("Sortie de la maison", Vector3(0, 0, 2.3) + interior.position, "property_exit", Vector3(0, 0, 2.3) + interior.position, PI)
		interior.visible = false
	var exterior_house := personal_property_root.get_node_or_null("Owned family house") as Node3D
	if exterior_house != null:
		exterior_house.visible = false
	interior.visible = true
	player.position = Vector3(18.0, 0, -3.35)
	player.rotation.y = 0.0
	nearby_interaction = {"label":"Sortie de la maison","kind":"property_exit","position":player.position}


func _exit_personal_house() -> void:
	property_inside = false
	var interior := personal_property_root.get_node_or_null("Personal house interior") as Node3D
	if interior != null:
		interior.visible = false
	var exterior_house := personal_property_root.get_node_or_null("Owned family house") as Node3D
	if exterior_house != null:
		exterior_house.visible = true
	player.position = Vector3(18.0, 0, -4.0)
	player.rotation.y = 0.0
	nearby_interaction = {"label":"Entrer dans ta maison","kind":"property","position":Vector3(18.0, 0, -4.0)}


func _create_personal_car(position: Vector3, paint: Color) -> void:
	var car := Node3D.new()
	car.name = "Owned personal vehicle"
	car.position = position
	personal_property_root.add_child(car)
	var body := _add_box_to(car, "Car body", Vector3(0, 0.58, 0), Vector3(1.9, 0.62, 3.8), paint)
	body.material_override = _surface_material(paint, 0.28, 0.32)
	var cabin := _add_box_to(car, "Car cabin", Vector3(0, 1.12, -0.18), Vector3(1.48, 0.72, 1.95), Color("#344B5A"))
	cabin.material_override = _surface_material(Color("#52788A", 0.88), 0.16, 0.28, true)
	_add_box_to(car, "Front windshield", Vector3(0, 1.13, -1.18), Vector3(1.36, 0.52, 0.035), Color("#9BBAC5"))
	_add_box_to(car, "Rear windshield", Vector3(0, 1.13, 0.82), Vector3(1.36, 0.52, 0.035), Color("#9BBAC5"))
	for side in [-1.0, 1.0]:
		for axle in [-1.25, 1.25]:
			var wheel := MeshInstance3D.new()
			var mesh := CylinderMesh.new()
			mesh.top_radius = 0.36
			mesh.bottom_radius = 0.36
			mesh.height = 0.18
			wheel.mesh = mesh
			wheel.position = Vector3(side * 0.96, 0.36, axle)
			wheel.rotation.z = PI * 0.5
			wheel.name = "Wheel " + str(side) + " " + str(axle)
			wheel.material_override = _material(Color("#202328"))
			car.add_child(wheel)
	for side in [-1.0, 1.0]:
		_add_box_to(car, "Headlamp", Vector3(side * 0.62, 0.58, -1.92), Vector3(0.38, 0.18, 0.06), Color("#F4E9C8"))
		_add_box_to(car, "Rear lamp", Vector3(side * 0.62, 0.58, 1.92), Vector3(0.34, 0.18, 0.06), Color("#B84E43"))
	personal_car = car
	personal_car_wheels.clear()
	for wheel_node in car.get_children():
		if wheel_node is MeshInstance3D and str(wheel_node.name).begins_with("Wheel"):
			personal_car_wheels.append(wheel_node)
	personal_car_door = Node3D.new()
	personal_car_door.name = "Driver door hinge"
	personal_car_door.position = Vector3(-0.92, 0.88, -0.35)
	car.add_child(personal_car_door)
	_add_box_to(personal_car_door, "Driver door", Vector3(-0.42, 0, 0), Vector3(0.88, 0.62, 0.12), paint)
	_add_box_to(personal_car_door, "Driver door window", Vector3(-0.42, 0.42, 0), Vector3(0.78, 0.36, 0.08), Color("#83A9B9"))


func _create_personal_house(position: Vector3, under_construction: bool) -> void:
	var house := Node3D.new()
	house.name = "Owned family house"
	house.position = position
	personal_property_root.add_child(house)
	var wall_color := Color("#B9B7AE") if not under_construction else Color("#8C9292")
	_add_box_to(house, "House foundation", Vector3(0, 0.18, 0), Vector3(5.2, 0.36, 4.8), Color("#777D80"))
	_add_box_to(house, "House walls", Vector3(0, 1.65, 0), Vector3(5.0, 2.7, 4.6), wall_color)
	_add_box_to(house, "House front door", Vector3(0, 1.1, -2.32), Vector3(0.85, 2.0, 0.08), Color("#644936"))
	for window_x in [-1.55, 1.55]:
		var window := _add_box_to(house, "House window", Vector3(window_x, 1.75, -2.34), Vector3(1.0, 0.92, 0.06), Color("#6D9AAE"))
		window.material_override = _surface_material(Color("#83B0C1", 0.85), 0.18, 0.2, true)
	var roof := _add_box_to(house, "House roof", Vector3(0, 3.15, 0), Vector3(5.7, 0.28, 5.2), Color("#7C4638") if not under_construction else Color("#555D62"))
	roof.rotation.z = 0.0
	_add_box_to(house, "Roof ridge", Vector3(0, 3.38, 0), Vector3(0.16, 0.25, 5.3), Color("#303941"))
	if under_construction:
		for column_x in [-2.35, 2.35]:
			_add_box_to(house, "Unfinished concrete column", Vector3(column_x, 2.0, 2.0), Vector3(0.22, 3.8, 0.22), Color("#92999A"))
		for scaffold_x in [-2.8, 2.8]:
			_add_box_to(house, "Construction scaffold", Vector3(scaffold_x, 1.8, 0), Vector3(0.12, 3.4, 0.12), Color("#D29A3D"))

func _create_city_car(position: Vector3, paint: Color, speed: float) -> void:
	var car := Node3D.new()
	car.name = "City traffic vehicle"
	car.position = position
	add_child(car)
	var paint_material := _material(paint)
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(1.45, 0.52, 2.65)
	body.mesh = body_mesh
	body.position.y = 0.42
	body.material_override = paint_material
	car.add_child(body)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.18, 0.48, 1.25)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 0.88, -0.12)
	cabin.material_override = _surface_material(Color("#527184", 0.72), 0.12, 0.35, true)
	car.add_child(cabin)
	_add_box_to(car, "Front bumper", Vector3(0, 0.30, -1.32), Vector3(1.40, 0.16, 0.12), Color("#30363D"))
	_add_box_to(car, "Front grille", Vector3(0, 0.46, -1.34), Vector3(0.48, 0.15, 0.035), Color("#20262C"))
	for side in [-1.0, 1.0]:
		_add_box_to(car, "Headlamp", Vector3(side * 0.51, 0.52, -1.34), Vector3(0.24, 0.15, 0.045), Color("#F7E8B7"))
		_add_box_to(car, "Rear lamp", Vector3(side * 0.52, 0.52, 1.34), Vector3(0.22, 0.15, 0.045), Color("#B84E43"))
		_add_box_to(car, "Side mirror", Vector3(side * 0.68, 0.78, -0.55), Vector3(0.16, 0.10, 0.22), paint)
	for side in [-1.0, 1.0]:
		for axle in [-0.82, 0.82]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.28
			wheel_mesh.bottom_radius = 0.28
			wheel_mesh.height = 0.16
			wheel.mesh = wheel_mesh
			wheel.position = Vector3(side * 0.73, 0.28, axle)
			wheel.rotation.z = PI * 0.5
			wheel.material_override = _material(Color("#202328"))
			car.add_child(wheel)
	city_traffic.append({"actor": car, "speed": speed})

func _build_office() -> void:
	# Le siège est un plateau nu ; les espaces intérieurs ne sont aménagés qu’après achat.
	_add_box("Floor", Vector3(0, -0.18, 0), Vector3(18, 0.35, 14), FLOOR_MAT)
	_add_box("Back wall", Vector3(0, 2.0, -7.0), Vector3(18, 4.2, 0.25), WALL_MAT)
	_add_box("Left wall", Vector3(-9.0, 2.0, 0), Vector3(0.25, 4.2, 14), WALL_MAT)
	if office_expansion_level > 0:
		# Le mur séparatif conserve deux retours, mais laisse un passage central réellement ouvert.
		_add_box("Passage extension - retour nord", Vector3(9.0, 2.0, -4.6), Vector3(0.25, 4.2, 4.8), WALL_MAT)
		_add_box("Passage extension - retour sud", Vector3(9.0, 2.0, 4.6), Vector3(0.25, 4.2, 4.8), WALL_MAT)
		_add_box("Linteau passage extension", Vector3(9.0, 4.0, 0), Vector3(0.28, 0.28, 4.25), DARK_MAT)
		_add_box("Seuil passage extension", Vector3(9.0, 0.015, 0), Vector3(0.75, 0.035, 4.0), GOLD_MAT)
		var passage_sign := Label3D.new()
		passage_sign.text = "EXTENSION"
		passage_sign.font_size = 30
		passage_sign.pixel_size = 0.006
		passage_sign.modulate = GOLD_MAT
		passage_sign.position = Vector3(9.0, 3.55, -0.02)
		passage_sign.rotation.y = PI * 0.5
		passage_sign.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(passage_sign)
		_add_box("Expansion floor", Vector3(13.0, -0.18, 0), Vector3(8.0, 0.35, 14), FLOOR_MAT)
		_add_box("Expansion rear wall", Vector3(13.0, 2.0, -7.0), Vector3(8.0, 4.2, 0.25), WALL_MAT)
		_add_box("Expansion outer wall", Vector3(17.0, 2.0, 0), Vector3(0.25, 4.2, 14), WALL_MAT)
		_add_box("Expansion glass frontage", Vector3(16.84, 2.3, 2.4), Vector3(0.06, 2.2, 5.0), GLASS_MAT)
		_add_box("Expansion sign", Vector3(13.0, 3.4, -6.82), Vector3(3.2, 0.55, 0.12), DARK_MAT)
		# L'extension reçoit son propre éclairage pour éviter une aile visuellement sombre.
		for light_index in range(2):
			var light_x := 10.5 + float(light_index) * 4.0
			var expansion_light := OmniLight3D.new()
			expansion_light.name = "Expansion warm ceiling light %d" % light_index
			expansion_light.position = Vector3(light_x, 3.65, -0.4)
			expansion_light.light_color = Color("#FFE6BF")
			expansion_light.light_energy = 0.52
			expansion_light.omni_range = 8.0
			expansion_light.shadow_enabled = light_index == 0
			add_child(expansion_light)
		var expansion_sign := Label3D.new()
		expansion_sign.text = "ESPACE AGRANDI"
		expansion_sign.font_size = 44
		expansion_sign.modulate = GOLD_MAT
		expansion_sign.position = Vector3(13.0, 3.4, -6.72)
		expansion_sign.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(expansion_sign)
	else:
		_add_box("Right half wall", Vector3(9.0, 1.2, 0), Vector3(0.25, 2.4, 14), WALL_MAT)
		if expansion_under_construction:
			_build_expansion_construction_site()
	# Un siège loué ou acheté reste un plateau vide tant qu’aucun service n’a été aménagé.
	if not _has_purchased_department():
		player = _create_director()
		return
	_add_box("Window glass", Vector3(-8.84, 2.5, -1.2), Vector3(0.06, 1.8, 4.2), GLASS_MAT)
	_add_box("Window frame", Vector3(-8.78, 2.5, -1.2), Vector3(0.12, 0.08, 4.35), DARK_MAT)
	_add_box("Meeting room divider", Vector3(2.2, 1.3, -3.0), Vector3(0.12, 2.6, 7.2), GLASS_MAT)
	# Cadres aluminium et bande de sécurité : le vitrage est lisible en mouvement.
	for divider_z in [-6.45, -4.65, -2.85, -1.05]:
		_add_box("Meeting glass vertical aluminium mullion", Vector3(2.12, 1.35, divider_z), Vector3(0.10, 2.72, 0.055), Color("#394954"))
	for rail_y in [0.12, 2.58]:
		_add_box("Meeting glass horizontal aluminium rail", Vector3(2.12, rail_y, -3.0), Vector3(0.10, 0.07, 7.28), Color("#394954"))
	_add_box("Meeting glass frosted privacy band", Vector3(2.105, 1.42, -3.0), Vector3(0.035, 0.34, 7.12), Color("#D6E0E2", 0.72))
	_add_box("Meeting room door handle", Vector3(2.02, 1.05, -0.05), Vector3(0.055, 0.42, 0.055), GOLD_MAT)
	# Signalétique intérieure : les espaces restent lisibles même lorsque le bureau est équipé.
	_add_office_wall_sign("DIRECTION & ADMINISTRATION", Vector3(-5.45, 3.18, -6.82), 4.8, GOLD_MAT)
	_add_office_wall_sign("ÉTUDES & TECHNIQUE", Vector3(-0.65, 3.18, -6.82), 3.7, Color("#78AFC2"))
	_add_office_wall_sign("RÉUNIONS & PROJETS", Vector3(5.45, 3.18, -6.82), 4.5, Color("#91B99A"))
	# Finitions architecturales et éclairage intégré du siège.
	for light_index in range(4):
		var light_x := -6.0 + float(light_index) * 4.0
		var office_light := OmniLight3D.new()
		office_light.name = "Warm office ceiling light %d" % light_index
		office_light.position = Vector3(light_x, 3.65, -0.4)
		office_light.light_color = Color("#FFE6BF")
		office_light.light_energy = 0.52
		office_light.omni_range = 8.0
		office_light.shadow_enabled = light_index == 1
		add_child(office_light)
	_add_box("Main circulation floor inlay", Vector3(0.0, 0.012, 0.8), Vector3(1.35, 0.025, 10.5), Color("#B9B2A7"))
	_add_box("Meeting room privacy band", Vector3(2.12, 1.55, -3.0), Vector3(0.035, 0.42, 6.9), Color("#A6B1B2"))
	_add_box("Office entrance feature panel", Vector3(-8.78, 2.0, 4.7), Vector3(0.10, 2.9, 3.2), DARK_MAT)
	_add_box("Entrance feature orange accent", Vector3(-8.70, 2.0, 3.12), Vector3(0.06, 2.9, 0.10), GOLD_MAT)
	_build_purchased_rooms()

	if true:
		# Bureau fermé de direction préexistant : vitrage, entrée dégagée et mobilier dédié.
		_add_box("CEO office glass front left", Vector3(-6.45, 1.55, -2.72), Vector3(4.3, 2.9, 0.07), GLASS_MAT)
		_add_box("CEO office glass side", Vector3(-3.18, 1.55, -4.75), Vector3(0.07, 2.9, 4.0), GLASS_MAT)
		_add_box("CEO office privacy band", Vector3(-6.45, 2.25, -2.66), Vector3(4.3, 0.34, 0.045), Color("#D7E1E4"))
		_add_box("CEO office nameplate", Vector3(-6.35, 2.75, -2.61), Vector3(1.65, 0.32, 0.08), DARK_MAT)
		var ceo_sign := Label3D.new()
		ceo_sign.text = "DIRECTION"
		ceo_sign.font_size = 24
		ceo_sign.pixel_size = 0.006
		ceo_sign.modulate = GOLD_MAT
		ceo_sign.position = Vector3(-6.35, 2.75, -2.54)
		ceo_sign.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(ceo_sign)
		_add_box("CEO executive desk", Vector3(-6.25, 0.82, -5.15), Vector3(2.5, 0.16, 1.25), WOOD_MAT)
		_add_box("CEO desk pedestal left", Vector3(-7.15, 0.4, -5.15), Vector3(0.42, 0.78, 0.95), DARK_MAT)
		_add_box("CEO desk pedestal right", Vector3(-5.35, 0.4, -5.15), Vector3(0.42, 0.78, 0.95), DARK_MAT)
		_add_chair(Vector3(-6.25, 0, -3.95))
		_add_chair(Vector3(-4.65, 0, -5.25))
		_add_chair(Vector3(-4.65, 0, -4.05))
		_add_box("CEO monitor", Vector3(-6.25, 1.2, -5.48), Vector3(0.92, 0.62, 0.08), DARK_MAT)
		_add_box("CEO monitor screen", Vector3(-6.25, 1.21, -5.43), Vector3(0.8, 0.48, 0.025), GLASS_MAT)
		_add_box("CEO office credenza", Vector3(-8.15, 0.75, -4.9), Vector3(0.48, 1.45, 1.45), DARK_MAT)
		_add_interaction("Bureau du dirigeant • gérer l’entreprise", Vector3(-4.25, 0, -3.65), "ceo_office", Vector3(-4.25, 0, -3.2), PI)
	# Le service d’accueil de base est inclus dans tout siège social.
	# Accueil vivant : concierge derrière le comptoir, téléphone et espace d'attente.
	reception_enabled = true
	_add_box("Reception counter body", Vector3(-6.2, 0.62, 4.65), Vector3(2.8, 1.2, 0.85), Color("#343E49"))
	_add_box("Reception counter top", Vector3(-6.2, 1.27, 4.65), Vector3(2.95, 0.12, 0.95), WOOD_MAT)
	_add_box("Reception front accent", Vector3(-6.2, 0.72, 5.09), Vector3(1.45, 0.42, 0.035), GOLD_MAT)
	_add_box("Reception monitor", Vector3(-6.2, 1.68, 4.38), Vector3(0.82, 0.58, 0.08), DARK_MAT)
	_add_box("Reception screen", Vector3(-6.2, 1.69, 4.33), Vector3(0.7, 0.44, 0.025), GLASS_MAT)
	_add_box("Reception telephone base", Vector3(-7.18, 1.38, 4.42), Vector3(0.34, 0.10, 0.26), DARK_MAT)
	_add_box("Reception telephone display", Vector3(-7.18, 1.45, 4.42), Vector3(0.19, 0.025, 0.11), GLASS_MAT)
	_add_box("Reception telephone handset", Vector3(-7.18, 1.51, 4.34), Vector3(0.36, 0.07, 0.08), Color("#171B20"))
	reception_phone_indicator = _add_box("Incoming call amber indicator", Vector3(-7.02, 1.49, 4.48), Vector3(0.055, 0.035, 0.055), GOLD_MAT)
	_add_box("Official mail tray", Vector3(-5.35, 1.37, 4.48), Vector3(0.48, 0.10, 0.34), DARK_MAT)
	_add_box("Official envelope", Vector3(-5.35, 1.44, 4.46), Vector3(0.34, 0.025, 0.24), Color("#E7E1D3"))
	_add_box("Official envelope seal", Vector3(-5.35, 1.46, 4.46), Vector3(0.06, 0.018, 0.06), GOLD_MAT)
	reception_mail_indicator = _add_box("Official mail amber indicator", Vector3(-5.08, 1.48, 4.54), Vector3(0.055, 0.035, 0.055), GOLD_MAT)
	next_reception_mail = elapsed + 15.0
	next_reception_call = elapsed + 8.0
	_add_chair(Vector3(-4.2, 0, 3.75))
	_add_chair(Vector3(-4.2, 0, 5.35))
	receptionist = _create_person("Concierge • Accueil", Color("#A66F4D"), Color("#34485A"), Vector3(-6.2, 0, 3.55), 0.88)
	receptionist.rotation.y = 0.0
	_add_interaction("Concierge • accueil et orientation", Vector3(-4.55, 0, 4.65), "reception", Vector3(-4.9, 0, 4.65), -PI / 2.0)
	_add_interaction("Téléphone • appels entrants", Vector3(-7.15, 0, 4.65), "reception_call", Vector3(-7.5, 0, 5.45), PI)
	_add_interaction("Courrier officiel • notes et documents", Vector3(-5.35, 0, 4.65), "reception_mail", Vector3(-5.0, 0, 5.45), PI)
	var reception_sign := Label3D.new()
	reception_sign.text = company_display_name.to_upper() + " • ACCUEIL"
	reception_sign.font_size = 25
	reception_sign.pixel_size = 0.006
	reception_sign.modulate = GOLD_MAT
	reception_sign.position = Vector3(-6.2, 1.0, 5.14)
	reception_sign.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(reception_sign)
	next_visitor_arrival = elapsed + 3.0
	# Le siège livré dispose déjà de postes complets : le joueur achète des services, pas des chaises.
	var base_workstations := [
		Vector3(-4.6, 0, -2.0), Vector3(-0.8, 0, -2.0), Vector3(5.0, 0, -4.5),
		Vector3(-4.6, 0, 1.0), Vector3(0.0, 0, 3.0), Vector3(5.0, 0, 1.0)
	]
	for base_position in base_workstations:
		_add_desk_structure(base_position)
		_add_computer(base_position)
		_add_chair(base_position + Vector3(0, 0, 0.95))
		_add_interaction("Poste de travail", base_position + Vector3(0, 0, -0.45), "desk", base_position + Vector3(0, 0, 0.85), 0.0)

	player = _create_director()
	# Chaque salarié occupe un poste métier identifiable ; pas de déambulation aléatoire.
	var workstations: Array[Dictionary] = []
	# Les postes des services aménagés passent en priorité : chaque équipe rejoint son bureau dédié.
	if office_expansion_level > 0:
		var department_stations := [
			{"id":"room_architects","role":"architecte","center":Vector3(11.0,0,-4.65)},
			{"id":"room_technicians","role":"technicien","center":Vector3(15.0,0,-4.65)},
			{"id":"room_admin","role":"administratif","center":Vector3(11.0,0,0.0)},
			{"id":"room_finance","role":"comptable","center":Vector3(15.0,0,0.0)},
			{"id":"room_purchases","role":"achats","center":Vector3(11.0,0,4.65)}
		]
		for department in department_stations:
			if int(office_inventory.get(str(department["id"]), 0)) <= 0:
				continue
			var center: Vector3 = department["center"]
			for station_offset in [Vector3(-0.9,0,-0.25), Vector3(0.9,0,-0.25), Vector3(0,0,1.1)]:
				workstations.append({"role":str(department["role"]),"position":center + station_offset})
	workstations.append_array([
		{"role":"Conducteur de travaux","position":Vector3(-4.6,0,-2.0)},
		{"role":"Collaborateur","position":Vector3(-0.8,0,-2.0)},
		{"role":"Chef d’équipe","position":Vector3(5.0,0,-4.5)},
		{"role":"Administratif","position":Vector3(-4.6,0,1.0)},
		{"role":"Comptable","position":Vector3(0.0,0,3.0)},
		{"role":"Achats","position":Vector3(5.0,0,1.0)}
	])
	var skin_tones := [Color("#D0A16D"), Color("#8D5E42"), Color("#A66F4D"), Color("#C68E68")]
	var clothing := [Color("#314E66"), Color("#7A4055"), Color("#496B53"), Color("#3E4658")]
	var occupied_stations: Array[int] = []
	var desk_total := workstations.size()
	var chair_total := workstations.size()
	var computer_total := workstations.size()
	var computers_assigned := 0
	for i in range(hired_staff_data.size()):
		var employee: Dictionary = hired_staff_data[i]
		var role := str(employee.get("role", "Collaborateur"))
		var role_lower := role.to_lower()
		var needs_computer := role_lower.contains("études") or role_lower.contains("ingénieur") or role_lower.contains("administr") or role_lower.contains("comptab") or role_lower.contains("achat")
		var preferred_index := -1
		for j in range(mini(workstations.size(), mini(desk_total, chair_total))):
			var station_role := str(workstations[j]["role"]).to_lower()
			var role_matches_station := station_role in role_lower or role_lower in station_role
			match station_role:
				"architecte":
					role_matches_station = role_lower.contains("architect") or role_lower.contains("étude") or role_lower.contains("dessin") or role_lower.contains("ingénieur")
				"technicien":
					role_matches_station = role_lower.contains("technicien") or role_lower.contains("conducteur") or role_lower.contains("chantier") or role_lower.contains("méthode") or role_lower.contains("maçon")
				"administratif":
					role_matches_station = role_lower.contains("administr") or role_lower.contains("secrét") or role_lower.contains("ressources humaines")
				"comptable":
					role_matches_station = role_lower.contains("comptab") or role_lower.contains("finance")
				"achats":
					role_matches_station = role_lower.contains("achat") or role_lower.contains("approvision")
			if role_matches_station and not occupied_stations.has(j):
				preferred_index = j
				break
		var chosen_index := -1
		if preferred_index >= 0:
			chosen_index = preferred_index
		else:
			for j in range(mini(workstations.size(), mini(desk_total, chair_total))):
				if not occupied_stations.has(j):
					chosen_index = j
					break
		var equipped := chosen_index >= 0 and desk_total > occupied_stations.size() and chair_total > occupied_stations.size()
		if needs_computer:
			equipped = equipped and computers_assigned < computer_total
		if chosen_index >= 0:
			occupied_stations.append(chosen_index)
			if equipped and needs_computer:
				computers_assigned += 1
		var position: Vector3
		if chosen_index >= 0:
			position = workstations[chosen_index]["position"]
		else:
			# Pas de poste acheté : le salarié attend dans une zone libre, sans se déplacer au hasard.
			position = Vector3(-7.0 + float(i % 3) * 1.1, 0, 5.2 - float(i / 3) * 0.9)
		var actor := _create_person(str(employee.get("name", "Salarié")), skin_tones[i % skin_tones.size()], clothing[i % clothing.size()], position, 0.9)
		staff.append({"actor":actor,"points":[position],"speed":0.0,"offset":float(i)*1.7,"work_position":position,"working":equipped,"role":role,"waiting_for_equipment":not equipped})
		if equipped:
			_animate_employee_role_pose(actor, float(i), role)


	_build_headquarters_compound()


func _build_headquarters_compound() -> void:
	# Parcelle bornée : l'extension agrandit le terrain utile, sans laisser le siège flotter dans un décor vide.
	var west := -10.4
	var east := 18.4 if office_expansion_level > 0 else 10.4
	var back := -8.5
	var front := 11.4
	var fence_color := Color("#46535D")
	var wall_color := Color("#879092")
	_add_box("Headquarters forecourt paving", Vector3((west + east) * 0.5, -0.075, 9.15), Vector3(east - west, 0.16, 4.5), Color("#737B7E"))
	_add_box("Property rear boundary wall", Vector3((west + east) * 0.5, 0.62, back), Vector3(east - west, 1.24, 0.24), wall_color)
	_add_box("Property front boundary wall left", Vector3(west + (east - west) * 0.22, 0.52, front), Vector3((east - west) * 0.44, 1.04, 0.24), wall_color)
	_add_box("Property front boundary wall right", Vector3(east - (east - west) * 0.22, 0.52, front), Vector3((east - west) * 0.44, 1.04, 0.24), wall_color)
	_add_box("Property east boundary wall", Vector3(east, 0.62, (back + front) * 0.5), Vector3(0.24, 1.24, front - back), wall_color)
	_add_box("Property west boundary wall rear", Vector3(west, 0.62, (back + 2.8) * 0.5), Vector3(0.24, 1.24, 2.8 - back), wall_color)
	_add_box("Property west boundary wall front", Vector3(west, 0.62, (front + 6.3) * 0.5), Vector3(0.24, 1.24, front - 6.3), wall_color)
	for x in range(int(ceil(west)), int(floor(east)) + 1, 2):
		for z in [back, front]:
			_add_box("Compound fence post", Vector3(float(x), 1.45, z), Vector3(0.12, 1.05, 0.12), fence_color)
	for z_index in range(10):
		var fence_z := back + 1.0 + float(z_index) * 1.9
		_add_box("Compound east fence post", Vector3(east, 1.45, fence_z), Vector3(0.12, 1.05, 0.12), fence_color)
	for z in [back + 0.2, back + 0.72, front - 0.2, front - 0.72]:
		_add_box("Compound fence rail", Vector3((west + east) * 0.5, 1.45, z), Vector3(east - west, 0.07, 0.07), fence_color)
	for z in [2.8, 6.3]:
		_add_box("Headquarters entrance gate pillar", Vector3(west, 1.3, z), Vector3(0.42, 2.6, 0.42), DARK_MAT)
		_add_box("Headquarters gate pillar cap", Vector3(west, 2.65, z), Vector3(0.58, 0.16, 0.58), GOLD_MAT)
	_add_box("Sliding entrance gate upper rail", Vector3(west + 0.08, 2.0, 4.55), Vector3(0.12, 0.12, 3.0), fence_color)
	_add_box("Sliding entrance gate lower rail", Vector3(west + 0.08, 0.65, 4.55), Vector3(0.12, 0.12, 3.0), fence_color)
	for bar_index in range(9):
		_add_box("Sliding entrance gate vertical bar", Vector3(west + 0.08, 1.32, 3.15 + float(bar_index) * 0.35), Vector3(0.12, 1.25, 0.055), fence_color)
	for bay_index in range(2):
		var bay_x := -0.8 + float(bay_index) * 3.2
		_add_box("Headquarters parking bay left line", Vector3(bay_x - 1.25, 0.018, 9.0), Vector3(0.045, 0.025, 3.2), Color("#E8E4D8"))
		_add_box("Headquarters parking bay right line", Vector3(bay_x + 1.25, 0.018, 9.0), Vector3(0.045, 0.025, 3.2), Color("#E8E4D8"))
	# Cheminement piéton depuis le portail jusqu'à l'entrée du siège.
	for tile_index in range(5):
		var tile := MeshInstance3D.new()
		tile.name = "Entrance pedestrian paving tile"
		var tile_mesh := BoxMesh.new()
		tile_mesh.size = Vector3(0.72, 0.055, 0.72)
		tile.mesh = tile_mesh
		tile.position = Vector3(-9.45 + float(tile_index) * 0.72, 0.035, 4.55)
		tile.material_override = _material(Color("#C9C5BA"))
		add_child(tile)
	# Massifs compacts placés en bordure de parcelle, sans empiéter sur les zones de travail.
	var garden_x := east - 1.0
	for garden_index in range(3):
		var garden_z := -5.8 + float(garden_index) * 6.2
		_add_box("Headquarters planted border", Vector3(garden_x, 0.12, garden_z), Vector3(1.25, 0.24, 2.25), Color("#5B5143"))
		var trunk := MeshInstance3D.new()
		trunk.name = "Headquarters ornamental tree trunk"
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.13
		trunk_mesh.bottom_radius = 0.19
		trunk_mesh.height = 1.65
		trunk.mesh = trunk_mesh
		trunk.position = Vector3(garden_x, 1.0, garden_z)
		trunk.material_override = _material(Color("#76533A"))
		add_child(trunk)
		var crown := MeshInstance3D.new()
		crown.name = "Headquarters ornamental tree crown"
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 0.78
		crown_mesh.height = 1.45
		crown.mesh = crown_mesh
		crown.position = Vector3(garden_x, 2.0, garden_z)
		crown.material_override = _material(Color("#58765A"))
		add_child(crown)
	# Bornes lumineuses basses pour rendre le cheminement extérieur lisible.
	for light_index in range(4):
		var light_z := -4.5 + float(light_index) * 4.2
		_add_box("Headquarters courtyard bollard", Vector3(-7.4, 0.48, light_z), Vector3(0.22, 0.9, 0.22), DARK_MAT)
		_add_box("Headquarters bollard light", Vector3(-7.4, 0.94, light_z), Vector3(0.25, 0.12, 0.25), GOLD_MAT)
	_add_box("Headquarters compound sign backing", Vector3((west + east) * 0.5, 1.95, front + 0.15), Vector3(4.8, 0.85, 0.18), DARK_MAT)
	var compound_sign := Label3D.new()
	compound_sign.name = "Headquarters property sign"
	compound_sign.text = company_display_name.to_upper()
	compound_sign.font_size = 30
	compound_sign.pixel_size = 0.006
	compound_sign.modulate = GOLD_MAT
	compound_sign.position = Vector3((west + east) * 0.5, 1.95, front + 0.27)
	compound_sign.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(compound_sign)


func _build_architectural_finishings() -> void:
	# Finitions PBR du siège : socles, habillage de façade, brise-soleil et entrée couverte.
	var graphite := _surface_material(Color("#26323B"), 0.34, 0.42)
	var anodized := _surface_material(Color("#56636A"), 0.30, 0.62)
	var concrete := _surface_material(Color("#777F7E"), 0.82, 0.04)
	var bronze := _surface_material(Color("#B47B3D"), 0.30, 0.58)
	var glass_trim := _surface_material(Color("#7897A0"), 0.20, 0.48)
	# Socle minéral continu et couvertines sombres : le bâtiment paraît ancré au sol.
	var left_plinth := _add_box("HQ architectural west stone plinth", Vector3(-9.17, 0.25, 0), Vector3(0.16, 0.48, 13.9), Color("#777F7E"))
	left_plinth.material_override = concrete
	var rear_plinth := _add_box("HQ architectural rear stone plinth", Vector3(0, 0.25, -7.17), Vector3(18.0, 0.48, 0.16), Color("#777F7E"))
	rear_plinth.material_override = concrete
	var rear_coping := _add_box("HQ rear parapet coping", Vector3(0, 4.14, -7.18), Vector3(18.35, 0.16, 0.42), Color("#26323B"))
	rear_coping.material_override = graphite
	var west_coping := _add_box("HQ west parapet coping", Vector3(-9.17, 4.14, 0), Vector3(0.42, 0.16, 14.2), Color("#26323B"))
	west_coping.material_override = graphite
	# Lames verticales en aluminium thermolaqué sur le mur arrière.
	for fin_index in range(9):
		var fin_x := -7.7 + float(fin_index) * 1.92
		var fin := _add_box("HQ rear facade vertical aluminium fin", Vector3(fin_x, 2.12, -7.19), Vector3(0.105, 3.55, 0.12), Color("#56636A"))
		fin.material_override = anodized
	# Panneau architectural anthracite et lignes métalliques autour de l'enseigne intérieure.
	var feature_panel := _add_box("HQ rear architectural feature panel", Vector3(0, 2.55, -7.205), Vector3(5.7, 2.35, 0.07), Color("#26323B"))
	feature_panel.material_override = graphite
	for trim_index in range(3):
		var trim := _add_box("HQ rear bronze facade accent", Vector3(-2.1 + float(trim_index) * 2.1, 2.55, -7.255), Vector3(0.035, 2.0, 0.025), Color("#B47B3D"))
		trim.material_override = bronze
	# Habillage latéral en panneaux verticaux, en laissant les vitrages dégagés.
	for fin_z in [-6.0, -4.3, 1.35, 3.05, 6.0]:
		var side_fin := _add_box("HQ west facade aluminium blade", Vector3(-9.18, 2.0, fin_z), Vector3(0.13, 3.55, 0.16), Color("#56636A"))
		side_fin.material_override = anodized
	# Auvent d'entrée fin, sous-face bois sombre et supports métalliques.
	var canopy := _add_box("HQ entrance floating canopy", Vector3(-8.28, 3.52, 4.7), Vector3(1.9, 0.18, 3.7), Color("#26323B"))
	canopy.material_override = graphite
	var canopy_underside := _add_box("HQ entrance canopy warm soffit", Vector3(-8.28, 3.415, 4.7), Vector3(1.72, 0.035, 3.48), Color("#805A3B"))
	canopy_underside.material_override = _surface_material(Color("#805A3B"), 0.42, 0.12)
	for support_z in [3.15, 6.25]:
		var support := _add_box("HQ entrance canopy steel support", Vector3(-7.42, 1.78, support_z), Vector3(0.10, 3.45, 0.10), Color("#56636A"))
		support.material_override = anodized
	# Vitrage d'entrée souligné par des montants métalliques.
	for mullion_z in [-3.2, -1.2, 0.8]:
		var mullion := _add_box("HQ west window aluminium mullion", Vector3(-8.79, 2.5, mullion_z), Vector3(0.12, 1.9, 0.075), Color("#56636A"))
		mullion.material_override = anodized
	# Luminaires linéaires visibles sous l'auvent et éclairage indirect chaud.
	var soffit_light := _add_box("HQ entrance linear LED", Vector3(-8.28, 3.385, 4.7), Vector3(0.055, 0.025, 2.45), Color("#F4D6A4"))
	var led_material := StandardMaterial3D.new()
	led_material.albedo_color = Color("#F4D6A4")
	led_material.emission_enabled = true
	led_material.emission = Color("#F4C982")
	led_material.emission_energy_multiplier = 1.25
	soffit_light.material_override = led_material
	var entrance_light := OmniLight3D.new()
	entrance_light.name = "HQ entrance warm architectural light"
	entrance_light.position = Vector3(-7.75, 3.0, 4.7)
	entrance_light.light_color = Color("#FFD9A3")
	entrance_light.light_energy = 0.48
	entrance_light.omni_range = 5.0
	entrance_light.shadow_enabled = true
	add_child(entrance_light)
	# Plinthes intérieures et éclairage de circulation pour renforcer la lecture des volumes.
	var rear_skirt := _add_box("HQ interior rear skirting", Vector3(0, 0.10, -6.82), Vector3(17.7, 0.20, 0.07), Color("#303844"))
	rear_skirt.material_override = graphite
	var west_skirt := _add_box("HQ interior west skirting", Vector3(-8.82, 0.10, 0), Vector3(0.07, 0.20, 13.7), Color("#303844"))
	west_skirt.material_override = graphite
	for light_index in range(3):
		var light_x := -5.8 + float(light_index) * 5.8
		var fixture := _add_box("HQ suspended linear architectural light", Vector3(light_x, 3.82, -0.1), Vector3(2.15, 0.055, 0.12), Color("#E9D8B9"))
		var fixture_material := StandardMaterial3D.new()
		fixture_material.albedo_color = Color("#E9D8B9")
		fixture_material.emission_enabled = true
		fixture_material.emission = Color("#FFE2B5")
		fixture_material.emission_energy_multiplier = 0.85
		fixture.material_override = fixture_material
		var ceiling_light := OmniLight3D.new()
		ceiling_light.name = "HQ architectural indirect light %d" % light_index
		ceiling_light.position = Vector3(light_x, 3.55, -0.1)
		ceiling_light.light_color = Color("#FFE4C2")
		ceiling_light.light_energy = 0.34
		ceiling_light.omni_range = 6.5
		ceiling_light.shadow_enabled = light_index == 1
		add_child(ceiling_light)
	# Jardinières structurées et végétation basse autour de la façade.
	for planter_x in [-6.6, 6.6]:
		var planter := _add_box("HQ entrance architectural planter", Vector3(planter_x, 0.32, 7.1), Vector3(1.55, 0.62, 0.72), Color("#343F43"))
		planter.material_override = graphite
		for shrub_index in range(3):
			var shrub := MeshInstance3D.new()
			shrub.name = "HQ entrance ornamental shrub"
			var shrub_mesh := SphereMesh.new()
			shrub_mesh.radius = 0.32
			shrub_mesh.height = 0.55
			shrub.mesh = shrub_mesh
			shrub.position = Vector3(planter_x - 0.42 + float(shrub_index) * 0.42, 0.78, 7.1)
			shrub.material_override = _surface_material(Color("#45644C"), 0.88, 0.0)
			add_child(shrub)

func _build_camera() -> void:
	follow_camera = Camera3D.new()
	follow_camera.position = Vector3(0, 10.0, 9.0)
	follow_camera.fov = 48.0
	follow_camera.current = true
	add_child(follow_camera)
	follow_camera.global_position = player.global_position + Vector3(0, 10.0, 9.0)
	follow_camera.look_at(player.global_position + Vector3(0, 0.6, 0), Vector3.UP)
	status_label = Label3D.new()
	status_label.text = "Approche-toi d’un poste pour interagir."
	status_label.font_size = 32
	status_label.pixel_size = 0.006
	status_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	status_label.position = Vector3(0, 3.0, 0)
	player.add_child(status_label)

func _create_director() -> Node3D:
	var skin_tones: Array[Color] = [Color("#A66F4D"), Color("#8D5E42"), Color("#C18A65"), Color("#A96F4D")]
	var outfit_colors: Array[Color] = [Color("#252D38"), Color("#263E57"), Color("#7A4055"), Color("#3C5949")]
	return _create_person("Dirigeant", skin_tones[player_appearance_index], outfit_colors[player_appearance_index], Vector3(-2.0, 0, 3.0), 1.0)

func _build_navigation_planner() -> void:
	navigation_planner = AutonomousPathfinder.new()
	var width := 26.0 if office_expansion_level > 0 else 18.0
	navigation_planner.rebuild(self, Rect2(Vector2(-9.0, -7.0), Vector2(width, 14.0)), 0.5)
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

func _setup_director_auto_route() -> void:
	director_auto_targets.clear()
	if not _has_purchased_department():
		director_auto_targets = [Vector3(-2.0,0,3.0), Vector3(3.0,0,3.0), Vector3(3.0,0,-3.0), Vector3(-3.0,0,-3.0)]
	else:
		director_auto_targets.append(Vector3(-4.25,0,-3.2))
		for room_id in ["room_architects","room_technicians","room_admin","room_finance","room_purchases","room_meeting"]:
			if int(office_inventory.get(room_id, 0)) > 0 and office_expansion_level > 0:
				var centers := {"room_architects":Vector3(11.0,0,-4.65),"room_technicians":Vector3(15.0,0,-4.65),"room_admin":Vector3(11.0,0,0.0),"room_finance":Vector3(15.0,0,0.0),"room_purchases":Vector3(11.0,0,4.65),"room_meeting":Vector3(15.0,0,4.65)}
				director_auto_targets.append(centers[room_id])
		if director_auto_targets.size() == 1:
			director_auto_targets.append(Vector3(0.0,0,2.0))
	director_auto_target_index = 0
	director_auto_pause = 0.8

func _director_auto_direction(delta: float) -> Vector3:
	if director_auto_targets.is_empty():
		return Vector3.ZERO
	if director_auto_pause > 0.0:
		director_auto_pause = maxf(0.0, director_auto_pause - delta)
		return Vector3.ZERO
	var target := director_auto_targets[director_auto_target_index]
	var offset := target - player.position
	offset.y = 0.0
	if offset.length() < 0.22:
		director_auto_target_index = (director_auto_target_index + 1) % director_auto_targets.size()
		director_auto_pause = 1.4
		return Vector3.ZERO
	return _navigation_direction(target)

func _keep_player_inside_compound() -> void:
	if player == null or property_inside:
		return
	# Les limites suivent l'emprise réelle du siège et de son extension.
	var west := -10.4
	var east := 18.4 if office_expansion_level > 0 else 10.4
	var back := -8.5
	var front := 11.4
	player.position.x = clampf(player.position.x, west + 0.85, east - 0.85)
	player.position.z = clampf(player.position.z, back + 0.85, front - 0.85)

func _update_follow_camera(delta: float) -> void:
	if follow_camera == null or player == null:
		return
	if department_camera_focus and camera_mode == "follow":
		var focused_position := department_focus_target + Vector3(0, 5.2, 6.0)
		follow_camera.global_position = follow_camera.global_position.lerp(focused_position, minf(delta * 4.0, 1.0))
		follow_camera.look_at(department_focus_target, Vector3.UP)
		return
	var camera_target := player.global_position + Vector3(0, 0.6, 0)
	var desired: Vector3
	if camera_mode == "cinematic":
		var behind := player.global_transform.basis * Vector3(0, 4.2, 7.2)
		desired = player.global_position + behind
		camera_target += player.global_transform.basis * Vector3(0, 0.9, -1.2)
		follow_camera.fov = lerpf(follow_camera.fov, 64.0, minf(delta * 2.0, 1.0))
	else:
		desired = player.global_position + Vector3(0, 10.0, 9.0)
		follow_camera.fov = lerpf(follow_camera.fov, 70.0, minf(delta * 2.0, 1.0))
	follow_camera.global_position = follow_camera.global_position.lerp(desired, minf(delta * (3.2 if camera_mode == "cinematic" else 5.0), 1.0))
	follow_camera.look_at(camera_target, Vector3.UP)

func _add_interaction(label: String, position: Vector3, kind: String, action_position: Vector3, facing: float) -> void:
	interaction_points.append({"label": label, "position": position, "kind": kind, "action_position": action_position, "facing": facing})

func _update_interaction_hint() -> void:
	var nearest: Dictionary = {}
	var nearest_distance := 2.0
	for point in interaction_points:
		var distance := Vector2(player.position.x, player.position.z).distance_to(Vector2(point["position"].x, point["position"].z))
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = point
	for worker in staff:
		var actor: Node3D = worker["actor"]
		var distance := Vector2(player.position.x, player.position.z).distance_to(Vector2(actor.position.x, actor.position.z))
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = {"label": actor.name, "kind": "staff", "actor": actor}
	nearby_interaction = nearest
	if status_label != null:
		status_label.text = "INTERAGIR : " + str(nearest.get("label", "")) if not nearest.is_empty() else "Approche d’un poste ou d’un collègue"

func interact() -> String:
	if interaction_cooldown > 0.0:
		return "Patiente un instant avant une autre action."
	interaction_cooldown = 0.65
	if action_state == "walking_to_action":
		pending_interaction.clear()
		action_state = "idle"
		return "Tu annules le déplacement vers cette interaction."
	if action_state == "driving":
		action_state = "idle"
		player.visible = true
		player.position = personal_car.position + Vector3(-1.8, 0, 0)
		personal_car_door_open = true
		if personal_car_door != null:
			personal_car_door.rotation.y = -0.95
		driving_speed = 0.0
		return "Tu descends du véhicule."
	if action_state != "idle":
		_stand_up()
		return "Tu te relèves et reprends tes déplacements."
	if nearby_interaction.is_empty():
		return "Aucune interaction à portée. Approche-toi d’un poste ou d’un collègue."
	var kind := str(nearby_interaction.get("kind", ""))
	var destination: Vector3 = nearby_interaction.get("action_position", nearby_interaction.get("position", player.position))
	if kind == "staff":
		var target_actor := nearby_interaction.get("actor") as Node3D
		if target_actor != null and is_instance_valid(target_actor):
			destination = target_actor.position + Vector3(0, 0, 1.15)
	var distance_to_action := Vector2(player.position.x, player.position.z).distance_to(Vector2(destination.x, destination.z))
	if distance_to_action > 1.25:
		pending_interaction = nearby_interaction.duplicate()
		action_state = "walking_to_action"
		return "Tu te diriges vers " + str(nearby_interaction.get("label", "l'interaction")) + "."
	if kind == "staff":
		engaged_worker = nearby_interaction.get("actor") as Node3D
		if engaged_worker != null:
			var direction := engaged_worker.global_position - player.global_position
			player.rotation.y = atan2(direction.x, direction.z)
			action_state = "talking"
			return "Tu échanges avec " + engaged_worker.name + ". Appuie de nouveau sur INTERAGIR pour terminer la discussion."
	if kind == "meeting":
		_start_meeting()
		return "Réunion en cours : l’équipe rejoint la table. Appuie sur INTERAGIR pour clôturer la réunion."
	var action_position: Vector3 = nearby_interaction.get("action_position", player.position)
	var action_offset := action_position - player.position
	action_offset.y = 0.0
	if action_offset.length() > 0.05:
		player.rotation.y = atan2(action_offset.x, action_offset.z)
	else:
		player.rotation.y = float(nearby_interaction.get("facing", 0.0))
	if kind == "desk":
		action_state = "working"
		_apply_sitting_pose(player, true)
		return "Tu t’installes au bureau et travailles sur l’ordinateur. Appuie sur INTERAGIR pour te lever."
	if kind == "canteen":
		action_state = "break"
		_apply_sitting_pose(player, true)
		return "Tu prends une pause au réfectoire. Appuie sur INTERAGIR pour reprendre ta journée."
	if kind == "board":
		action_state = "reviewing"
		return "Tu consultes le planning et les échéances de l’entreprise. Appuie sur INTERAGIR pour repartir."
	if kind == "reception":
		action_state = "talking"
		engaged_worker = receptionist
		return "Concierge : Bonjour Monsieur. Je m’occupe des visiteurs et des appels. Les demandes simples sont traitées par les services ; les projets importants et les courriers officiels sont transmis à votre bureau."
	if kind == "reception_mail":
		if not reception_mail_ready:
			return "Concierge : Aucun nouveau courrier officiel n'est arrivé. Je vous remettrai les prochaines notes dès leur réception."
		reception_mail_ready = false
		next_reception_mail = elapsed + 50.0
		var official_case := {
			"type": "ministry",
			"source": "Courrier officiel remis à la conciergerie",
			"contact": "Ministère des Infrastructures de Kandora",
			"subject": "Note officielle • demande de références de l'entreprise",
			"details": "Un courrier officiel du ministère demande la présentation des références, des moyens humains et des capacités techniques de l'entreprise. Le dossier doit être examiné par la direction avant toute réponse.",
			"budget": 0,
			"department": "Administration",
			"priority": "Haute"
		}
		reception_case_received.emit(official_case)
		action_state = "talking"
		return "Concierge : Nous venons de recevoir une note officielle du Ministère des Infrastructures. Je l'ai enregistrée et je vous la transmets pour examen et réponse."
	if kind == "reception_call":
		if not reception_call_ready:
			return "Concierge : La ligne est calme pour le moment. Je vous signalerai le prochain appel entrant."
		reception_call_ready = false
		next_reception_call = elapsed + 35.0
		var call_case := {
			"type": "client_question",
			"source": "Appel téléphonique reçu à la conciergerie",
			"contact": "Société Horizon BTP",
			"subject": "Demande de renseignements sur les prestations",
			"details": "La société appelle le siège pour connaître les prestations de l'entreprise et solliciter un rendez-vous commercial.",
			"budget": 0,
			"department": "Administration",
			"priority": "Normale"
		}
		reception_case_received.emit(call_case)
		action_state = "talking"
		return "Concierge : Je viens de recevoir un appel de la Société Horizon BTP. Elle souhaite des renseignements et un rendez-vous. J’ai enregistré la demande et je la transmets à l’administration."
	if kind == "visitor":
		if waiting_visitor == null or visitor_is_arriving:
			return "Le visiteur est encore en train d'arriver. La concierge va vous prévenir dès qu'il sera installé."
		visitor_counter += 1
		var visitor_names := ["Mme Bamba", "M. Kouassi", "Mme N’Guessan", "M. Traoré", "Mme Koné"]
		var visitor_name: String = str(visitor_names[(visitor_counter - 1) % visitor_names.size()])
		var visitor_projects := [
			{"subject":"Construction d’un immeuble résidentiel R+4","details":"Le client présente un programme de logements avec parking, réseaux, cages d’escalier et finitions. Il attend une étude de faisabilité, un devis détaillé et un planning.","budget":48000000},
			{"subject":"Construction d’un entrepôt logistique","details":"Le projet comprend un dallage industriel, une charpente métallique, des quais de livraison et une aire de manœuvre pour poids lourds.","budget":72000000},
			{"subject":"Extension d’un groupe scolaire","details":"Le client souhaite ajouter quatre salles de classe, rénover les sanitaires, mettre aux normes les installations électriques et reprendre la cour.","budget":26500000},
			{"subject":"Construction d’un ensemble de 12 logements","details":"Le programme comprend douze logements, les VRD, une clôture, l’assainissement et des espaces communs. Le promoteur souhaite comparer les offres techniques et financières.","budget":89500000},
			{"subject":"Réhabilitation d’un marché couvert","details":"Les travaux concernent la couverture, la réorganisation des étals, le drainage des eaux pluviales et la sécurisation des installations électriques.","budget":38500000}
		]
		var visitor_project: Dictionary = visitor_projects[(visitor_counter - 1) % visitor_projects.size()]
		var project_case := {
			"type": "client_project",
			"source": "Visite au siège • reçu par la concierge",
			"contact": visitor_name,
			"subject": str(visitor_project["subject"]),
			"details": str(visitor_project["details"]),
			"budget": int(visitor_project["budget"]),
			"department": "Bureau d'études",
			"priority": "Haute"
		}
		reception_case_received.emit(project_case)
		waiting_visitor.queue_free()
		waiting_visitor = null
		visitor_is_arriving = false
		for point_index in range(interaction_points.size() - 1, -1, -1):
			if str(interaction_points[point_index].get("kind", "")) == "visitor":
				interaction_points.remove_at(point_index)
		next_visitor_arrival = elapsed + 35.0
		action_state = "talking"
		return visitor_name + " : Bonjour. Je viens vous proposer un projet de construction. Je souhaite connaître vos conditions pour l'étude et la réalisation.\n\nLa concierge a enregistré la demande et l'a transmise à votre bureau."
	if kind == "ceo_office":
		action_state = "reviewing"
		return "Tu t’installes dans ton bureau de direction pour examiner les résultats, les décisions et les priorités de l’entreprise. Appuie sur INTERAGIR pour repartir."
	if kind == "property":
		if property_inside:
			_exit_personal_house()
			return "Tu sors de ta maison et retournes dans la cour."
		_enter_personal_house()
		return "Tu entres chez toi. Tu peux parcourir le séjour et la chambre, puis utiliser INTERAGIR près de la sortie."
	if kind == "property_exit":
		_exit_personal_house()
		return "Tu sors de ta maison et retournes dans la cour."
	if kind == "personal_car":
		if action_state == "driving":
			action_state = "idle"
			player.visible = true
			player.position = personal_car.position + Vector3(-1.8, 0, 0)
			personal_car_door_open = true
			if personal_car_door != null:
				personal_car_door.rotation.y = -0.95
			driving_speed = 0.0
			return "Tu descends du véhicule."
		if personal_car_door_open:
			action_state = "driving"
			player.visible = false
			player.position = personal_car.position + Vector3(0, 0.1, 0)
			personal_car_door.rotation.y = 0.0
			personal_car_door_open = false
			personal_car_route_index = 0
			personal_car_route_pause = 0.0
			return "Tu prends place dans le véhicule. Il circule automatiquement sur le parcours privé du siège ; appuie sur INTERAGIR pour descendre."
		personal_car_door_open = true
		if personal_car_door != null:
			personal_car_door.rotation.y = -0.95
		return "Portière ouverte. Appuie encore sur INTERAGIR pour prendre le volant."
	if kind == "property_land":
		return "Tu visites ta parcelle. La construction de ta maison sera possible dès que tu auras financé le projet."
	return "Action effectuée."


func _spawn_reception_visitor() -> void:
	if not reception_enabled or (waiting_visitor != null and is_instance_valid(waiting_visitor)):
		return
	var visitor_skins := [Color("#8D5E42"), Color("#C68E68"), Color("#A66F4D")]
	var visitor_clothes := [Color("#536C80"), Color("#66506F"), Color("#526A55")]
	var index := visitor_counter % visitor_skins.size()
	waiting_visitor = _create_person("Client en visite", visitor_skins[index], visitor_clothes[index], Vector3(-8.2, 0, 5.9), 0.90, false)
	waiting_visitor.rotation.y = PI / 2.0
	visitor_is_arriving = true
	visitor_target_position = Vector3(-4.2, 0, 5.35)



func _start_meeting() -> void:
	action_state = "meeting"
	meeting_active = true
	engaged_worker = null
	player.position = Vector3(5.2, 0, 2.75)
	player.rotation.y = 0.0
	_apply_sitting_pose(player, true)
	var seats := [Vector3(4.2, 0, 2.0), Vector3(6.2, 0, 2.0), Vector3(5.2, 0, 0.0)]
	for i in range(staff.size()):
		var actor: Node3D = staff[i]["actor"]
		actor.position = seats[i % seats.size()]
		actor.rotation.y = 0.0
		_apply_sitting_pose(actor, true)

func _stand_up() -> void:
	if action_state == "meeting":
		meeting_active = false
		for worker in staff:
			var actor: Node3D = worker["actor"]
			_apply_sitting_pose(actor, false)
			actor.position = worker["points"][0]
	elif action_state == "talking":
		engaged_worker = null
	if action_state == "working" or action_state == "meeting" or action_state == "break":
		_apply_sitting_pose(player, false)
	action_state = "idle"

func _apply_sitting_pose(actor: Node3D, sitting: bool) -> void:
	if CharacterAnimationDriver.play(actor, "sit" if sitting else "idle"):
		return
	var body := actor.get_node_or_null("Body") as MeshInstance3D
	var head := actor.get_node_or_null("Head") as MeshInstance3D
	if sitting:
		if body != null:
			body.position.y = 0.94
		if head != null:
			head.position.y = 1.62
		var limbs: Array = actor.get_meta("limbs", [])
		if limbs.size() == 4:
			limbs[0].rotation.x = 0.85
			limbs[1].rotation.x = 0.85
			limbs[2].rotation.x = 1.25
			limbs[3].rotation.x = 1.25
	else:
		if body != null:
			body.position.y = 1.15
		if head != null:
			head.position.y = 1.95
		var limbs: Array = actor.get_meta("limbs", [])
		if limbs.size() == 4:
			for limb in limbs:
				limb.rotation = Vector3.ZERO

func _add_box_to(parent: Node3D, label: String, position: Vector3, dimensions: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.position = position
	instance.material_override = _material(color)
	parent.add_child(instance)
	return instance

func _surface_material(color: Color, roughness: float, metallic: float, transparent: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	if transparent:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
	return material



func _build_purchased_rooms() -> void:
	if office_expansion_level <= 0:
		return
	# Six pièces professionnelles réparties sur un plan lisible de deux colonnes et trois travées.
	var room_defs := [
		{"id":"room_architects","title":"BUREAU DES ARCHITECTES","x":11.0,"z":-4.65,"color":Color("#C6D5D8"),"kind":"architects"},
		{"id":"room_technicians","title":"BUREAU DES TECHNICIENS","x":15.0,"z":-4.65,"color":Color("#C8D5CB"),"kind":"technicians"},
		{"id":"room_admin","title":"ADMINISTRATION","x":11.0,"z":0.0,"color":Color("#D8D0BF"),"kind":"admin"},
		{"id":"room_finance","title":"COMPTABILITÉ & FINANCES","x":15.0,"z":0.0,"color":Color("#D0C9D8"),"kind":"finance"},
		{"id":"room_purchases","title":"ACHATS & APPROVISIONNEMENT","x":11.0,"z":4.65,"color":Color("#D8CDBD"),"kind":"purchases"},
		{"id":"room_meeting","title":"SALLE DE RÉUNION","x":15.0,"z":4.65,"color":Color("#D8D3C8"),"kind":"meeting"}
	]
	var install_index := 0
	for room in room_defs:
		if int(office_inventory.get(str(room["id"]), 0)) <= 0:
			continue
		var center := Vector3(float(room["x"]), 0, float(room["z"]))
		var room_name := str(room["title"])
		_add_box(room_name + " floor", center + Vector3(0, 0.025, 0), Vector3(3.7, 0.05, 4.35), room["color"])
		# Cloisons vitrées basses, portes ouvertes côté circulation : les volumes restent visibles.
		_add_box(room_name + " rear glass partition", center + Vector3(0, 0.88, -2.18), Vector3(3.7, 1.75, 0.10), GLASS_MAT)
		_add_box(room_name + " front glass partition", center + Vector3(0, 0.88, 2.18), Vector3(3.7, 1.75, 0.10), GLASS_MAT)
		_add_box(room_name + " left glass partition", center + Vector3(-1.85, 0.88, 0), Vector3(0.10, 1.75, 4.35), GLASS_MAT)
		_add_box(room_name + " right glass partition", center + Vector3(1.85, 0.88, 0), Vector3(0.10, 1.75, 4.35), GLASS_MAT)
		# Menuiserie fine des cloisons : montants, rails et vitrage intimité.
		for side_x in [-1.82, 1.82]:
			_add_box(room_name + " aluminium side jamb", center + Vector3(side_x, 0.90, 0), Vector3(0.065, 1.82, 4.28), Color("#394954"))
		for front_z in [-2.14, 2.14]:
			_add_box(room_name + " aluminium horizontal rail", center + Vector3(0, 1.73, front_z), Vector3(3.68, 0.065, 0.065), Color("#394954"))
			_add_box(room_name + " frosted glass privacy strip", center + Vector3(0, 0.92, front_z - 0.055), Vector3(3.58, 0.28, 0.025), Color("#D6E0E2", 0.68))
		for mullion_x in [-0.92, 0.92]:
			_add_box(room_name + " front glass mullion", center + Vector3(mullion_x, 0.90, 2.12), Vector3(0.045, 1.78, 0.055), Color("#394954"))
		_add_box(room_name + " threshold brass inlay", center + Vector3(0, 0.055, 2.22), Vector3(1.05, 0.025, 0.10), GOLD_MAT)
		var label := Label3D.new()
		label.text = room_name
		label.font_size = 21
		label.pixel_size = 0.008
		label.modulate = GOLD_MAT
		label.position = center + Vector3(0, 1.92, -1.88)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(label)
		var furniture_group := Node3D.new()
		furniture_group.name = "Complete turnkey fitout • " + room_name
		furniture_group.position = center
		add_child(furniture_group)
		var first_furniture_child := get_child_count()
		match str(room["kind"]):
			"architects":
				for dx in [-0.95, 0.95]:
					_add_desk_structure(center + Vector3(dx, 0, -0.35))
					_add_computer(center + Vector3(dx, 0, -0.35))
					_add_chair(center + Vector3(dx, 0, 0.62))
				_add_desk_structure(center + Vector3(0, 0, 1.0))
				_add_computer(center + Vector3(0, 0, 1.0))
				_add_chair(center + Vector3(0, 0, 1.8))
				_add_whiteboard(center + Vector3(0, 0, -1.55))
				_add_cabinet(center + Vector3(1.35, 0, 1.45))
			"technicians":
				for dx in [-0.95, 0.95]:
					_add_desk_structure(center + Vector3(dx, 0, -0.35))
					_add_computer(center + Vector3(dx, 0, -0.35))
					_add_chair(center + Vector3(dx, 0, 0.62))
				_add_desk_structure(center + Vector3(0, 0, 1.0))
				_add_computer(center + Vector3(0, 0, 1.0))
				_add_chair(center + Vector3(0, 0, 1.8))
				_add_whiteboard(center + Vector3(0, 0, -1.55))
				_add_cabinet(center + Vector3(1.35, 0, 1.45))
			"admin", "finance", "purchases":
				for dx in [-0.95, 0.95]:
					_add_desk_structure(center + Vector3(dx, 0, -0.35))
					_add_computer(center + Vector3(dx, 0, -0.35))
					_add_chair(center + Vector3(dx, 0, 0.62))
				_add_desk_structure(center + Vector3(0, 0, 1.0))
				_add_computer(center + Vector3(0, 0, 1.0))
				_add_chair(center + Vector3(0, 0, 1.8))
				_add_cabinet(center + Vector3(1.35, 0, 1.45))
			"meeting":
				_add_meeting_table(center)
				_add_whiteboard(center + Vector3(0, 0, -1.65))
		var new_furniture: Array[Node] = []
		for child_index in range(first_furniture_child, get_child_count()):
			new_furniture.append(get_child(child_index))
		for furniture_node in new_furniture:
			var saved_transform: Transform3D = furniture_node.global_transform
			remove_child(furniture_node)
			furniture_group.add_child(furniture_node)
			furniture_node.global_transform = saved_transform
		furniture_group.scale = Vector3(0.84, 0.84, 0.84)
		furniture_group.position = center + Vector3(0, -0.18, 0)
		var install_tween := create_tween()
		install_tween.tween_interval(float(install_index) * 0.25)
		install_tween.set_trans(Tween.TRANS_BACK)
		install_tween.set_ease(Tween.EASE_OUT)
		install_tween.tween_property(furniture_group, "scale", Vector3.ONE, 0.55)
		install_tween.parallel().tween_property(furniture_group, "position", center, 0.55)
		install_index += 1


func _build_expansion_construction_site() -> void:
	# Aile en chantier : fondations, poteaux, échafaudage et matériaux restent visibles sans toiture.
	_add_box("Expansion worksite slab", Vector3(13.0, -0.02, 0), Vector3(8.0, 0.18, 14), Color("#9B9B93"))
	for x in [9.8, 13.0, 16.2]:
		for z in [-5.5, 0.0, 5.5]:
			_add_box("Expansion concrete column", Vector3(x, 1.65, z), Vector3(0.32, 3.3, 0.32), Color("#B7B8B2"))
	for x in [9.8, 13.0, 16.2]:
		_add_box("Expansion unfinished beam", Vector3(x, 3.35, -5.5), Vector3(0.32, 0.32, 11.0), Color("#A9AAA4"))
	for x in [10.0, 12.6, 15.2]:
		for y in [0.9, 2.0, 3.1]:
			_add_box("Expansion scaffold horizontal", Vector3(x, y, 6.35), Vector3(2.6, 0.07, 0.07), Color("#D59B3E"))
		_add_box("Expansion scaffold upright", Vector3(x - 1.2, 1.8, 6.35), Vector3(0.07, 3.6, 0.07), DARK_MAT)
		_add_box("Expansion scaffold upright", Vector3(x + 1.2, 1.8, 6.35), Vector3(0.07, 3.6, 0.07), DARK_MAT)
	_add_box("Cement bags pallet", Vector3(11.0, 0.28, 3.8), Vector3(1.5, 0.5, 0.9), Color("#C8B99B"))
	_add_box("Sand stack", Vector3(14.7, 0.32, 4.2), Vector3(1.8, 0.55, 1.3), Color("#C6A66F"))
	_add_box("Construction tool chest", Vector3(15.8, 0.45, -3.8), Vector3(0.9, 0.8, 0.7), Color("#D79B35"))
	# Bétonnière en rotation : le chantier reste vivant même sans interaction du joueur.
	var mixer_base := _add_box("Concrete mixer frame", Vector3(12.0, 0.48, 4.8), Vector3(1.25, 0.72, 0.85), DARK_MAT)
	mixer_base.rotation.z = -0.12
	construction_mixer_drum = MeshInstance3D.new()
	construction_mixer_drum.name = "Animated concrete mixer drum"
	var drum_mesh := CylinderMesh.new()
	drum_mesh.top_radius = 0.48
	drum_mesh.bottom_radius = 0.62
	drum_mesh.height = 0.95
	construction_mixer_drum.mesh = drum_mesh
	construction_mixer_drum.position = Vector3(12.0, 1.18, 4.8)
	construction_mixer_drum.rotation.z = PI * 0.5
	construction_mixer_drum.material_override = _material(Color("#D58B32"))
	add_child(construction_mixer_drum)
	# Charge suspendue qui monte et descend doucement au-dessus de la zone de travaux.
	construction_hoist_load = Node3D.new()
	construction_hoist_load.name = "Animated construction hoist load"
	construction_hoist_load.position = Vector3(16.0, 1.35, -1.8)
	add_child(construction_hoist_load)
	_add_box("Hoist cable", Vector3(16.0, 2.65, -1.8), Vector3(0.035, 2.2, 0.035), DARK_MAT)
	var suspended_materials := _add_box("Suspended material pallet", Vector3.ZERO, Vector3(0.95, 0.42, 0.75), Color("#C7B18D"))
	remove_child(suspended_materials)
	construction_hoist_load.add_child(suspended_materials)
	var hoist_hook := _add_box("Hoist hook", Vector3(0, -0.28, 0), Vector3(0.12, 0.32, 0.12), GOLD_MAT)
	remove_child(hoist_hook)
	construction_hoist_load.add_child(hoist_hook)
	_add_staff("Ouvrier maçon", Color("#9A694B"), Color("#E2A12F"), Vector3(11.0, 0, 2.0), [Vector3(11.0,0,2.0), Vector3(12.3,0,3.0)], 0.8, 0.4)
	_add_staff("Ouvrier chantier", Color("#B67C58"), Color("#D66D3B"), Vector3(14.2, 0, 1.0), [Vector3(14.2,0,1.0), Vector3(15.2,0,2.5)], 0.7, 2.1)


func _add_office_wall_sign(label_text: String, position: Vector3, width: float, accent: Color) -> void:
	_add_box("Department sign backing " + label_text, position, Vector3(width, 0.58, 0.12), DARK_MAT)
	_add_box("Department sign accent " + label_text, position + Vector3(-width * 0.5 + 0.07, 0, 0.075), Vector3(0.10, 0.42, 0.035), accent)
	var sign_label := Label3D.new()
	sign_label.name = "Department sign lettering " + label_text
	sign_label.text = label_text
	sign_label.font_size = 22
	sign_label.pixel_size = 0.006
	sign_label.modulate = Color("#F5F2EA")
	sign_label.position = position + Vector3(0.08, 0, 0.085)
	sign_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sign_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(sign_label)

func _add_box(label: String, position: Vector3, dimensions: Vector3, color: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.position = position
	mesh_instance.material_override = _material(color)
	add_child(mesh_instance)
	return mesh_instance

func _build_canteen() -> void:
	# Petit espace de pause distinct du plateau de travail.
	_add_box("Canteen table", Vector3(5.2, 0.78, 5.0), Vector3(3.4, 0.14, 1.6), WOOD_MAT)
	for x in [4.0, 6.4]:
		for z in [4.5, 5.5]:
			_add_box("Canteen table leg", Vector3(x, 0.38, z), Vector3(0.1, 0.76, 0.1), DARK_MAT)
	for x in [4.0, 6.4]:
		for z in [3.9, 6.1]:
			_add_chair(Vector3(x, 0, z))
	_add_box("Canteen counter", Vector3(7.7, 0.95, 5.4), Vector3(1.8, 1.8, 0.75), Color("#D1D5D8"))
	_add_box("Water dispenser", Vector3(7.7, 1.95, 5.4), Vector3(0.42, 0.45, 0.42), Color("#8EB6C5"))
	_add_interaction("Réfectoire • prendre une pause", Vector3(5.2, 0, 6.0), "canteen", Vector3(5.2, 0, 5.0), 0.0)


func _add_desk_structure(position: Vector3) -> void:
	_add_box("Desk top", position + Vector3(0, 0.78, 0), Vector3(2.2, 0.14, 1.15), WOOD_MAT)
	for x in [-0.9, 0.9]:
		for z in [-0.42, 0.42]:
			_add_box("Desk leg", position + Vector3(x, 0.36, z), Vector3(0.09, 0.72, 0.09), DARK_MAT)

func _add_computer(position: Vector3) -> void:
	_add_box("Computer monitor", position + Vector3(0, 1.18, -0.22), Vector3(0.95, 0.65, 0.08), DARK_MAT)
	var screen := _add_box("Monitor screen", position + Vector3(0, 1.19, -0.17), Vector3(0.82, 0.51, 0.025), GLASS_MAT)
	screen.material_override = _surface_material(Color("#6E9BAA"), 0.18, 0.18)
	_add_box("Monitor lower bezel", position + Vector3(0, 0.91, -0.16), Vector3(0.95, 0.055, 0.055), Color("#252A30"))
	_add_box("Monitor stand neck", position + Vector3(0, 0.84, -0.18), Vector3(0.09, 0.16, 0.09), Color("#737D82"))
	_add_box("Monitor stand foot", position + Vector3(0, 0.80, -0.18), Vector3(0.38, 0.035, 0.22), Color("#737D82"))
	_add_box("Keyboard", position + Vector3(0, 0.89, 0.32), Vector3(0.75, 0.035, 0.24), Color("#252A30"))
	_add_box("Keyboard spacebar", position + Vector3(0, 0.912, 0.37), Vector3(0.22, 0.012, 0.025), Color("#899398"))
	_add_box("Wireless mouse", position + Vector3(0.53, 0.91, 0.29), Vector3(0.13, 0.055, 0.19), Color("#343B42"))
	_add_box("Mouse scroll wheel", position + Vector3(0.53, 0.94, 0.29), Vector3(0.018, 0.012, 0.055), GOLD_MAT)
	_add_box("Desktop computer tower", position + Vector3(-0.91, 0.48, -0.12), Vector3(0.32, 0.78, 0.62), Color("#343B42"))
	_add_box("Desktop tower power light", position + Vector3(-0.91, 0.76, 0.198), Vector3(0.035, 0.035, 0.018), Color("#65B8A4"))
	_add_box("Document tray", position + Vector3(0.84, 0.88, -0.12), Vector3(0.32, 0.07, 0.38), Color("#58636B"))
	_add_box("Document stack", position + Vector3(0.84, 0.94, -0.12), Vector3(0.26, 0.045, 0.32), Color("#E6E2D8"))

func _add_chair(position: Vector3) -> void:
	_add_box("Chair seat", position + Vector3(0, 0.55, 0), Vector3(0.72, 0.16, 0.7), DARK_MAT)
	_add_box("Chair back", position + Vector3(0, 1.0, 0.3), Vector3(0.72, 0.85, 0.13), DARK_MAT)
	_add_box("Chair lumbar cushion", position + Vector3(0, 0.91, 0.375), Vector3(0.48, 0.22, 0.035), Color("#596575"))
	_add_box("Chair stem", position + Vector3(0, 0.27, 0), Vector3(0.12, 0.48, 0.12), Color("#777F88"))
	_add_box("Chair five star base", position + Vector3(0, 0.12, 0), Vector3(0.62, 0.055, 0.62), Color("#777F88"))
	for wheel_x in [-0.25, 0.25]:
		for wheel_z in [-0.25, 0.25]:
			var caster := MeshInstance3D.new()
			caster.name = "Chair caster"
			var caster_mesh := SphereMesh.new()
			caster_mesh.radius = 0.075
			caster_mesh.height = 0.15
			caster.mesh = caster_mesh
			caster.position = position + Vector3(wheel_x, 0.075, wheel_z)
			caster.material_override = _material(Color("#252A30"))
			add_child(caster)

func _add_meeting_table(position: Vector3) -> void:
	_add_box("Meeting table", position + Vector3(0, 0.82, 0), Vector3(3.2, 0.16, 1.55), WOOD_MAT)
	_add_box("Meeting table leather inset", position + Vector3(0, 0.91, 0), Vector3(2.65, 0.025, 1.12), Color("#35444B"))
	_add_box("Meeting table brass edge", position + Vector3(0, 0.905, -0.76), Vector3(3.08, 0.025, 0.025), GOLD_MAT)
	for x in [-1.35, 1.35]:
		_add_box("Meeting table leg", position + Vector3(x, 0.4, 0), Vector3(0.12, 0.8, 1.2), DARK_MAT)
	for x in [-1.0, 1.0]:
		_add_chair(position + Vector3(x, 0, 1.0))
		_add_chair(position + Vector3(x, 0, -1.0))
	# Chaque place possède un dossier, un bloc-notes et un équipement de présentation.
	for seat_index in range(4):
		var x_pos := -1.05 + float(seat_index % 2) * 2.1
		var z_pos := -0.38 if seat_index < 2 else 0.38
		_add_box("Meeting attendee document folder", position + Vector3(x_pos, 0.955, z_pos), Vector3(0.52, 0.045, 0.36), Color("#526B78") if seat_index % 2 == 0 else Color("#785D43"))
		_add_box("Meeting attendee paper", position + Vector3(x_pos, 0.982, z_pos), Vector3(0.43, 0.012, 0.29), Color("#E8E5DB"))
		_add_box("Meeting attendee pen", position + Vector3(x_pos + 0.16, 0.997, z_pos + 0.02), Vector3(0.025, 0.018, 0.22), GOLD_MAT)
	# Écran de visioconférence central et haut-parleur de table.
	_add_box("Meeting conference speaker", position + Vector3(0, 0.99, 0), Vector3(0.42, 0.10, 0.18), Color("#252D33"))
	_add_box("Meeting speaker status light", position + Vector3(0, 1.045, 0.09), Vector3(0.08, 0.018, 0.018), Color("#65B8A4"))


func _add_cabinet(position: Vector3) -> void:
	_add_box("Filing cabinet", position + Vector3(0, 1.0, 0), Vector3(1.1, 2.0, 0.65), DARK_MAT)
	for y in [0.45, 1.0, 1.55]:
		_add_box("Cabinet drawer", position + Vector3(0, y, 0.34), Vector3(0.88, 0.42, 0.035), Color("#596575"))

func _add_whiteboard(position: Vector3) -> void:
	_add_box("Planning board frame", position + Vector3(0, 2.0, 0), Vector3(0.12, 1.6, 2.5), DARK_MAT)
	_add_box("Planning board", position + Vector3(-0.08, 2.0, 0), Vector3(0.04, 1.42, 2.3), Color("#F0F1EC"))
	for i in range(4):
		_add_box("Planning note", position + Vector3(-0.05, 2.4 - i * 0.25, -0.55 + i * 0.32), Vector3(0.025, 0.12, 0.3), GOLD_MAT)

func _add_plant(position: Vector3) -> void:
	var pot := _add_box("Plant pot", position + Vector3(0, 0.3, 0), Vector3(0.55, 0.6, 0.55), WOOD_MAT)
	var foliage := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.58
	sphere.height = 1.2
	foliage.mesh = sphere
	foliage.position = position + Vector3(0, 1.15, 0)
	foliage.material_override = _material(Color("#527B55"))
	add_child(foliage)

func _create_person(person_name: String, skin: Color, clothing: Color, position: Vector3, scale_factor: float, formal: bool = true, worksite_gear: bool = false) -> Node3D:
	var rigged_actor := HumanoidAssetLoader.instantiate_character("res://assets/characters/office_humanoid.glb", person_name, position, scale_factor)
	if rigged_actor != null:
		add_child(rigged_actor)
		return rigged_actor
	var root := Node3D.new()
	root.name = person_name
	root.position = position
	root.scale = Vector3.ONE * scale_factor
	add_child(root)
	var identity_seed := absi(person_name.hash())
	if person_name == "Dirigeant":
		identity_seed = [0, 1, 5, 6][player_appearance_index]
	var body_variant := identity_seed % 4
	var shoulder_width: float = [0.52, 0.58, 0.48, 0.55][body_variant]
	var torso_width: float = [0.46, 0.50, 0.44, 0.48][body_variant]
	_add_person_mesh(root, "Body", CapsuleMesh.new(), Vector3(0, 1.15, 0), Vector3(torso_width, 0.9, 0.3), clothing)
	_add_person_mesh(root, "Chest volume", SphereMesh.new(), Vector3(0, 1.48, 0.015), Vector3(torso_width * 0.98, 0.30, 0.32), clothing)
	_add_person_mesh(root, "Pelvis", SphereMesh.new(), Vector3(0, 0.78, 0), Vector3(0.42, 0.24, 0.29), clothing.darkened(0.08))
	_add_person_mesh(root, "Left shoulder", SphereMesh.new(), Vector3(-shoulder_width * 0.52, 1.48, 0), Vector3(0.19, 0.22, 0.20), clothing)
	_add_person_mesh(root, "Right shoulder", SphereMesh.new(), Vector3(shoulder_width * 0.52, 1.48, 0), Vector3(0.19, 0.22, 0.20), clothing)
	_add_person_mesh(root, "Neck", CapsuleMesh.new(), Vector3(0, 1.68, 0), Vector3(0.13, 0.28, 0.13), skin)
	_add_person_mesh(root, "Head", SphereMesh.new(), Vector3(0, 1.95, 0), Vector3(0.27, 0.31, 0.27), skin)
	# Sept silhouettes capillaires déterministes pour que les employés soient reconnaissables.
	var hairstyle := identity_seed % 7
	var hair_color: Color = [Color("#211B18"), Color("#34251F"), Color("#17191B"), Color("#4A3025"), Color("#292522"), Color("#241A17"), Color("#3B2922")][hairstyle]
	_add_person_mesh(root, "Hair cap", SphereMesh.new(), Vector3(0, 2.105, -0.025), Vector3(0.285, 0.19, 0.285), hair_color)
	match hairstyle:
		0:
			_add_person_mesh(root, "Short hairline", SphereMesh.new(), Vector3(0, 2.105, 0.155), Vector3(0.235, 0.105, 0.14), hair_color)
		1:
			_add_person_mesh(root, "Swept fringe", SphereMesh.new(), Vector3(0.035, 2.075, 0.16), Vector3(0.24, 0.09, 0.14), hair_color)
		2:
			_add_person_mesh(root, "Natural textured hair", SphereMesh.new(), Vector3(0, 2.16, -0.015), Vector3(0.31, 0.19, 0.30), hair_color)
		3:
			_add_person_mesh(root, "Curled hairline", SphereMesh.new(), Vector3(0, 2.11, 0.14), Vector3(0.27, 0.13, 0.17), hair_color)
			_add_person_mesh(root, "Short beard", SphereMesh.new(), Vector3(0, 1.84, 0.16), Vector3(0.19, 0.105, 0.12), hair_color)
		4:
			_add_person_mesh(root, "Side swept hair", SphereMesh.new(), Vector3(-0.08, 2.13, 0.04), Vector3(0.22, 0.13, 0.24), hair_color)
		5:
			# Chevelure longue avec mèches latérales visibles en vue trois-quarts.
			_add_person_mesh(root, "Long hair back", CapsuleMesh.new(), Vector3(0, 1.91, -0.10), Vector3(0.27, 0.42, 0.18), hair_color)
			_add_person_mesh(root, "Long hair left strand", CapsuleMesh.new(), Vector3(-0.225, 1.88, 0.035), Vector3(0.075, 0.32, 0.09), hair_color)
			_add_person_mesh(root, "Long hair right strand", CapsuleMesh.new(), Vector3(0.225, 1.88, 0.035), Vector3(0.075, 0.32, 0.09), hair_color)
		6:
			# Cheveux attachés : queue arrière et attache discrète.
			_add_person_mesh(root, "Ponytail", CapsuleMesh.new(), Vector3(0, 1.94, -0.25), Vector3(0.095, 0.28, 0.11), hair_color)
			_add_person_mesh(root, "Ponytail tie", SphereMesh.new(), Vector3(0, 2.06, -0.18), Vector3(0.09, 0.055, 0.08), Color("#9B7044"))
	_add_person_mesh(root, "Hair side left", SphereMesh.new(), Vector3(-0.235, 2.02, 0.015), Vector3(0.075, 0.18, 0.12), hair_color)
	_add_person_mesh(root, "Hair side right", SphereMesh.new(), Vector3(0.235, 2.02, 0.015), Vector3(0.075, 0.18, 0.12), hair_color)
	if formal:
		_add_person_mesh(root, "Shirt front", BoxMesh.new(), Vector3(0, 1.43, 0.158), Vector3(0.19, 0.46, 0.035), Color("#E6E8E9"))
		var tie_colors: Array[Color] = [Color("#B58A35"), Color("#7E3038"), Color("#263E57"), Color("#3C5949")]
		var tie_color: Color = tie_colors[identity_seed % tie_colors.size()]
		_add_person_mesh(root, "Tie", BoxMesh.new(), Vector3(0, 1.38, 0.185), Vector3(0.075, 0.34, 0.035), tie_color)
		_add_person_mesh(root, "Tie knot", BoxMesh.new(), Vector3(0, 1.59, 0.205), Vector3(0.09, 0.09, 0.045), tie_color)
		_add_person_mesh(root, "Jacket pocket", BoxMesh.new(), Vector3(0.15, 1.49, 0.177), Vector3(0.12, 0.10, 0.025), clothing.darkened(0.12))
		_add_person_mesh(root, "Pocket square", BoxMesh.new(), Vector3(0.15, 1.535, 0.195), Vector3(0.075, 0.035, 0.018), Color("#E6E8E9"))
		_add_person_mesh(root, "Jacket button upper", SphereMesh.new(), Vector3(0.04, 1.34, 0.18), Vector3(0.025, 0.025, 0.018), Color("#C7A66B"))
		_add_person_mesh(root, "Left shirt collar", BoxMesh.new(), Vector3(-0.075, 1.62, 0.19), Vector3(0.12, 0.13, 0.045), Color("#F3F4F2"))
		_add_person_mesh(root, "Right shirt collar", BoxMesh.new(), Vector3(0.075, 1.62, 0.19), Vector3(0.12, 0.13, 0.045), Color("#F3F4F2"))
		_add_person_mesh(root, "Jacket waist button", SphereMesh.new(), Vector3(0.0, 1.18, 0.165), Vector3(0.035, 0.035, 0.025), Color("#D6B56D"))
		_add_person_mesh(root, "Left lapel", BoxMesh.new(), Vector3(-0.13, 1.48, 0.17), Vector3(0.10, 0.40, 0.045), clothing.darkened(0.12))
		_add_person_mesh(root, "Right lapel", BoxMesh.new(), Vector3(0.13, 1.48, 0.17), Vector3(0.10, 0.40, 0.045), clothing.darkened(0.12))

	else:
		_add_person_mesh(root, "Casual shirt pocket", BoxMesh.new(), Vector3(0.13, 1.40, 0.16), Vector3(0.12, 0.16, 0.025), clothing.lightened(0.12))
		_add_person_mesh(root, "Casual shirt seam", BoxMesh.new(), Vector3(0, 1.16, 0.16), Vector3(0.015, 0.32, 0.02), clothing.darkened(0.10))
	_add_person_mesh(root, "Mouth", BoxMesh.new(), Vector3(0, 1.865, 0.258), Vector3(0.085, 0.018, 0.018), Color("#75483D"))
	if worksite_gear:
		# Casque de chantier : calotte, visière et jugulaire avec teinte variant selon l'identité.
		var helmet_colors: Array[Color] = [Color("#F2C230"), Color("#F1F0E8"), Color("#D95B3F"), Color("#3E9A75")]
		var helmet_color: Color = helmet_colors[identity_seed % helmet_colors.size()]
		_add_person_mesh(root, "Safety helmet shell", SphereMesh.new(), Vector3(0, 2.205, -0.015), Vector3(0.305, 0.135, 0.30), helmet_color)
		_add_person_mesh(root, "Safety helmet brim", BoxMesh.new(), Vector3(0, 2.155, 0.035), Vector3(0.66, 0.035, 0.39), helmet_color)
		_add_person_mesh(root, "Safety helmet front ridge", BoxMesh.new(), Vector3(0, 2.285, 0.015), Vector3(0.075, 0.035, 0.30), helmet_color.lightened(0.12))
		_add_person_mesh(root, "Helmet chin strap", BoxMesh.new(), Vector3(0, 1.91, 0.19), Vector3(0.24, 0.018, 0.025), Color("#30343A"))
		# Gilet haute visibilité orange avec bandes rétro-réfléchissantes sur le torse.
		_add_person_mesh(root, "High visibility vest front", BoxMesh.new(), Vector3(0, 1.39, 0.185), Vector3(0.39, 0.57, 0.045), Color("#F07824"))
		_add_person_mesh(root, "Vest reflective chest band", BoxMesh.new(), Vector3(0, 1.52, 0.213), Vector3(0.40, 0.065, 0.018), Color("#E9E5CF"))
		_add_person_mesh(root, "Vest reflective waist band", BoxMesh.new(), Vector3(0, 1.19, 0.213), Vector3(0.40, 0.065, 0.018), Color("#E9E5CF"))
		_add_person_mesh(root, "Vest left reflective shoulder", BoxMesh.new(), Vector3(-0.16, 1.65, 0.18), Vector3(0.055, 0.19, 0.025), Color("#E9E5CF"))
		_add_person_mesh(root, "Vest right reflective shoulder", BoxMesh.new(), Vector3(0.16, 1.65, 0.18), Vector3(0.055, 0.19, 0.025), Color("#E9E5CF"))
		_add_person_mesh(root, "Work belt", BoxMesh.new(), Vector3(0, 0.91, 0.17), Vector3(0.43, 0.075, 0.06), Color("#34383B"))
		_add_person_mesh(root, "Work belt buckle", BoxMesh.new(), Vector3(0, 0.91, 0.21), Vector3(0.075, 0.07, 0.025), Color("#B9A36C"))
		# Chaussures renforcées et embouts de sécurité.
		for boot_side in [-1.0, 1.0]:
			_add_person_mesh(root, "Safety boot %s" % boot_side, BoxMesh.new(), Vector3(boot_side * 0.15, 0.12, 0.12), Vector3(0.24, 0.18, 0.42), Color("#34363A"))
			_add_person_mesh(root, "Safety boot toe %s" % boot_side, SphereMesh.new(), Vector3(boot_side * 0.15, 0.14, 0.30), Vector3(0.105, 0.075, 0.10), Color("#777D80"))

	_add_person_mesh(root, "Left trouser crease", BoxMesh.new(), Vector3(-0.15, 0.55, 0.075), Vector3(0.018, 0.52, 0.018), clothing.darkened(0.48))
	_add_person_mesh(root, "Right trouser crease", BoxMesh.new(), Vector3(0.15, 0.55, 0.075), Vector3(0.018, 0.52, 0.018), clothing.darkened(0.48))
	_add_person_mesh(root, "Left shoe sole", BoxMesh.new(), Vector3(-0.15, 0.045, 0.09), Vector3(0.23, 0.045, 0.39), Color("#111418"))
	_add_person_mesh(root, "Right shoe sole", BoxMesh.new(), Vector3(0.15, 0.045, 0.09), Vector3(0.23, 0.045, 0.39), Color("#111418"))
	_add_person_mesh(root, "Left ear", SphereMesh.new(), Vector3(-0.265, 1.95, 0), Vector3(0.07, 0.10, 0.07), skin)
	_add_person_mesh(root, "Right ear", SphereMesh.new(), Vector3(0.265, 1.95, 0), Vector3(0.07, 0.10, 0.07), skin)
	# Yeux en plusieurs couches : blanc, iris brun/noisette et pupille pour éviter le regard peint en un seul point.
	var iris_color: Color = [Color("#3B281D"), Color("#4A3424"), Color("#241D18"), Color("#59432D")][identity_seed % 4]
	for eye_side in [-1.0, 1.0]:
		_add_person_mesh(root, "Eye white %s" % eye_side, SphereMesh.new(), Vector3(eye_side * 0.085, 1.98, 0.237), Vector3(0.052, 0.044, 0.026), Color("#F1E9DE"))
		_add_person_mesh(root, "Iris %s" % eye_side, SphereMesh.new(), Vector3(eye_side * 0.085, 1.98, 0.259), Vector3(0.026, 0.030, 0.012), iris_color)
		_add_person_mesh(root, "Pupil %s" % eye_side, SphereMesh.new(), Vector3(eye_side * 0.085, 1.98, 0.269), Vector3(0.012, 0.019, 0.008), Color("#171412"))
		_add_person_mesh(root, "Eye highlight %s" % eye_side, SphereMesh.new(), Vector3(eye_side * 0.092, 1.991, 0.276), Vector3(0.008, 0.008, 0.006), Color("#FFFFFF"))
	_add_person_mesh(root, "Left eyebrow", BoxMesh.new(), Vector3(-0.085, 2.045, 0.235), Vector3(0.075, 0.018, 0.025), Color("#302720"))
	_add_person_mesh(root, "Right eyebrow", BoxMesh.new(), Vector3(0.085, 2.045, 0.235), Vector3(0.075, 0.018, 0.025), hair_color.lightened(0.04))
	# Variantes faciales supplémentaires : lunettes, barbe courte ou bouc selon l'identité du personnage.
	if identity_seed % 4 == 0:
		var frame_color := Color("#252A2D")
		for lens_side in [-1.0, 1.0]:
			_add_person_mesh(root, "Glasses rim %s" % lens_side, BoxMesh.new(), Vector3(lens_side * 0.085, 1.985, 0.276), Vector3(0.105, 0.075, 0.018), frame_color)
			_add_person_mesh(root, "Glasses lens %s" % lens_side, BoxMesh.new(), Vector3(lens_side * 0.085, 1.985, 0.287), Vector3(0.078, 0.052, 0.006), Color("#B9CDD0", 0.22))
		_add_person_mesh(root, "Glasses bridge", BoxMesh.new(), Vector3(0, 1.99, 0.281), Vector3(0.055, 0.012, 0.012), frame_color)
	elif identity_seed % 4 == 1:
		_add_person_mesh(root, "Trimmed moustache", SphereMesh.new(), Vector3(0, 1.875, 0.266), Vector3(0.105, 0.035, 0.035), hair_color)
	elif identity_seed % 4 == 2:
		_add_person_mesh(root, "Goatee", SphereMesh.new(), Vector3(0, 1.825, 0.25), Vector3(0.095, 0.085, 0.07), hair_color)
	_add_person_mesh(root, "Nose bridge", CapsuleMesh.new(), Vector3(0, 1.94, 0.255), Vector3(0.035, 0.10, 0.035), skin.darkened(0.04))
	_add_person_mesh(root, "Nose tip", SphereMesh.new(), Vector3(0, 1.895, 0.282), Vector3(0.048, 0.040, 0.040), skin.darkened(0.08))
	_add_person_mesh(root, "Left shoe", BoxMesh.new(), Vector3(-0.15, 0.12, 0.08), Vector3(0.22, 0.16, 0.38), Color("#25272B"))
	_add_person_mesh(root, "Right shoe", BoxMesh.new(), Vector3(0.15, 0.12, 0.08), Vector3(0.22, 0.16, 0.38), Color("#25272B"))
	var left_arm := _make_limb(root, "Left arm", Vector3(-shoulder_width * 0.62, 1.48, 0), skin, 0.12, 0.62, clothing)
	var right_arm := _make_limb(root, "Right arm", Vector3(shoulder_width * 0.62, 1.48, 0), skin, 0.12, 0.62, clothing)
	var left_leg := _make_limb(root, "Left leg", Vector3(-0.15, 0.62, 0), clothing.darkened(0.35), 0.14, 0.72)
	var right_leg := _make_limb(root, "Right leg", Vector3(0.15, 0.62, 0), clothing.darkened(0.35), 0.14, 0.72)
	root.set_meta("limbs", [left_arm, right_arm, left_leg, right_leg])
	return root

func _add_person_mesh(parent: Node3D, label: String, mesh: PrimitiveMesh, position: Vector3, dimensions: Vector3, color: Color) -> void:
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

func _make_limb(parent: Node3D, label: String, pivot_position: Vector3, color: Color, radius: float, length: float, sleeve_color: Color = Color(0, 0, 0, 0)) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = label + " pivot"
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
	if sleeve_color.a > 0.0:
		var sleeve := MeshInstance3D.new()
		var sleeve_mesh := CapsuleMesh.new()
		sleeve_mesh.radius = radius * 1.12
		sleeve_mesh.height = length * 0.72
		sleeve.mesh = sleeve_mesh
		sleeve.position = Vector3(0, -length * 0.27, 0)
		sleeve.material_override = _material(sleeve_color)
		pivot.add_child(sleeve)
		var hand := MeshInstance3D.new()
		var hand_mesh := SphereMesh.new()
		hand_mesh.radius = radius * 0.82
		hand_mesh.height = radius * 1.7
		hand.mesh = hand_mesh
		hand.position = Vector3(0, -length * 0.82, 0.015)
		hand.material_override = _material(color)
		pivot.add_child(hand)
	return pivot

func _animate_meeting_pose(actor: Node3D, time_value: float) -> void:
	if CharacterAnimationDriver.play(actor, "talk"):
		return
	var head := actor.get_node_or_null("Head") as MeshInstance3D
	if head != null:
		head.rotation.y = sin(time_value * 0.8) * 0.12
	var limbs: Array = actor.get_meta("limbs", [])
	if limbs.size() == 4:
		var gesture := sin(time_value * 2.1) * 0.06
		limbs[0].rotation.x = 0.85 + gesture
		limbs[1].rotation.x = 0.85 - gesture
	actor.position.y = 0.0

func _animate_employee_role_pose(actor: Node3D, time_value: float, role: String) -> void:
	var normalized_role := role.to_lower()
	var limbs: Array = actor.get_meta("limbs", [])
	if limbs.size() != 4:
		return
	if normalized_role.contains("travaux") or normalized_role.contains("chef"):
		# Le conducteur consulte et désigne les plans ; le chef d'équipe donne des consignes.
		limbs[0].rotation.x = 0.48 + sin(time_value * 1.8) * 0.10
		limbs[1].rotation.x = 0.62 + sin(time_value * 1.2 + 1.0) * 0.12
		limbs[2].rotation.x = 0.0
		limbs[3].rotation.x = 0.0
	elif normalized_role.contains("achat"):
		# Le responsable achats alterne consultation et prise de notes.
		limbs[0].rotation.x = 0.58 + sin(time_value * 2.0) * 0.08
		limbs[1].rotation.x = 0.78 + sin(time_value * 4.0) * 0.12
		limbs[2].rotation.x = 0.0
		limbs[3].rotation.x = 0.0
	else:
		# Études, comptabilité et administration : travail régulier au clavier.
		_animate_work_pose(actor, time_value)
		return
	actor.position.y = 0.0

func _animate_worksite_role_pose(actor: Node3D, time_value: float, role: String) -> void:
	var limbs: Array = actor.get_meta("limbs", [])
	if limbs.size() != 4:
		return
	var normalized_role := role.to_lower()
	var work_cycle := sin(time_value * 2.8)
	# Les gestes sont différenciés : coups de truelle pour le maçon, contrôle du chantier pour l'autre ouvrier.
	if normalized_role.contains("maçon"):
		limbs[0].rotation.x = -0.95 + maxf(work_cycle, 0.0) * 0.78
		limbs[1].rotation.x = 0.28 + sin(time_value * 1.4) * 0.10
		limbs[0].rotation.z = -0.12
		limbs[1].rotation.z = 0.08
		actor.rotation.x = 0.035 + maxf(work_cycle, 0.0) * 0.025
	else:
		limbs[0].rotation.x = 0.38 + sin(time_value * 1.1) * 0.14
		limbs[1].rotation.x = -0.42 + maxf(work_cycle, 0.0) * 0.52
		limbs[0].rotation.z = -0.10
		limbs[1].rotation.z = 0.12
		actor.rotation.x = sin(time_value * 0.8) * 0.018
	var head := actor.get_node_or_null("Head") as MeshInstance3D
	if head != null:
		head.rotation.x = -0.10 + sin(time_value * 0.9) * 0.045
	actor.position.y = absf(sin(time_value * 2.8)) * 0.018

func _attach_worksite_tool(actor: Node3D, role: String) -> void:
	var limbs: Array = actor.get_meta("limbs", [])
	if limbs.size() != 4:
		return
	var hand: Node3D = limbs[0]
	var handle := MeshInstance3D.new()
	handle.name = "Worksite tool handle"
	var handle_mesh := BoxMesh.new()
	handle_mesh.size = Vector3(0.045, 0.62, 0.045)
	handle.mesh = handle_mesh
	handle.position = Vector3(0.015, -0.56, 0.02)
	handle.material_override = _material(Color("#8B633D"))
	hand.add_child(handle)
	var tool_head := MeshInstance3D.new()
	tool_head.name = "Worksite tool head"
	var head_mesh := BoxMesh.new()
	if role.contains("maçon"):
		head_mesh.size = Vector3(0.24, 0.075, 0.09)
	else:
		head_mesh.size = Vector3(0.19, 0.10, 0.13)
	tool_head.mesh = head_mesh
	tool_head.position = Vector3(0.015, -0.84, 0.02)
	tool_head.material_override = _material(Color("#AEB5B8"))
	hand.add_child(tool_head)

func _animate_work_pose(actor: Node3D, time_value: float) -> void:
	if CharacterAnimationDriver.play(actor, "work"):
		return
	var limbs: Array = actor.get_meta("limbs", [])
	if limbs.size() == 4:
		# Alternance légère entre frappe au clavier et consultation des documents.
		var typing := sin(time_value * 13.0) * 0.07
		var document_cycle := sin(time_value * 0.72 + float(actor.get_instance_id() % 11))
		var right_arm_target := 0.85 - typing
		if document_cycle > 0.72:
			right_arm_target = 0.48 + sin(time_value * 2.4) * 0.10
		limbs[0].rotation.x = 0.85 + typing
		limbs[1].rotation.x = right_arm_target
		limbs[0].rotation.z = sin(time_value * 1.7) * 0.035
		limbs[1].rotation.z = -sin(time_value * 1.4) * 0.025
	var head := actor.get_node_or_null("Head") as MeshInstance3D
	if head != null:
		head.rotation.x = sin(time_value * 0.65 + float(actor.get_instance_id() % 7)) * 0.035
	actor.position.y = 0.0

func _animate_person(actor: Node3D, time_value: float, amount: float) -> void:
	if CharacterAnimationDriver.play(actor, "walk" if amount > 0.35 else "idle"):
		return
	var limbs: Array = actor.get_meta("limbs", [])
	if limbs.size() != 4:
		return
	var swing := sin(time_value) * amount * 0.58
	limbs[0].rotation.x = swing
	limbs[1].rotation.x = -swing
	limbs[2].rotation.x = -swing
	limbs[3].rotation.x = swing
	# Les personnages regardent naturellement autour d'eux au lieu de garder une pose figée.
	# Le déphasage par identité évite que tout le personnel tourne la tête simultanément.
	var identity_phase := float(absi(actor.name.hash()) % 19) * 0.31
	var head := actor.get_node_or_null("Head") as MeshInstance3D
	if head != null:
		var look_amplitude := 0.055 if amount > 0.35 else 0.16
		head.rotation.y = sin(time_value * 0.52 + identity_phase) * look_amplitude
		head.rotation.x = sin(time_value * 0.78 + identity_phase * 0.7) * 0.028
	actor.position.y = absf(sin(time_value * 2.0)) * amount * 0.035

func _add_staff(role: String, skin: Color, clothing: Color, position: Vector3, points: Array[Vector3], speed: float, offset: float) -> void:
	var normalized_role := role.to_lower()
	var requires_ppe := normalized_role.contains("ouvrier") or normalized_role.contains("maçon") or normalized_role.contains("chantier") or normalized_role.contains("travaux") or normalized_role.contains("chef d\u0027équipe")
	var actor := _create_person(role, skin, clothing, position, 0.9, not requires_ppe, requires_ppe)
	if requires_ppe:
		_attach_worksite_tool(actor, normalized_role)
	staff.append({"actor": actor, "points": points, "speed": speed, "offset": offset, "role": role})

func _material(color: Color) -> StandardMaterial3D:
	var key := color.to_html(true)
	if material_cache.has(key):
		return material_cache[key] as StandardMaterial3D
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.58
	material.metallic = 0.035
	if color.is_equal_approx(GLASS_MAT):
		material.albedo_color.a = 0.34
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.roughness = 0.16
		material.metallic = 0.12
	material_cache[key] = material
	return material


func _build_hq_public_realm() -> void:
	# Façade vitrée côté avenue : trame aluminium, allèges minérales et entrée monumentale.
	var glass := _surface_material(Color("#78A8B8", 0.42), 0.12, 0.38, true)
	var frame := _surface_material(Color("#26343E"), 0.28, 0.72)
	var stone := _surface_material(Color("#A9AAA3"), 0.76, 0.05)
	for panel_index in range(6):
		var z := -5.25 + float(panel_index) * 1.75
		if z > 2.2 and z < 6.0:
			continue
		var pane := _add_box("HQ west curtain wall glass panel %d" % panel_index, Vector3(-9.24, 2.45, z), Vector3(0.055, 2.85, 1.62), Color("#78A8B8", 0.42))
		pane.material_override = glass
		var mullion := _add_box("HQ west curtain wall vertical mullion %d" % panel_index, Vector3(-9.29, 2.45, z + 0.84), Vector3(0.12, 3.05, 0.075), Color("#26343E"))
		mullion.material_override = frame
		var sill := _add_box("HQ west curtain wall stone sill %d" % panel_index, Vector3(-9.25, 0.78, z), Vector3(0.22, 0.18, 1.7), Color("#A9AAA3"))
		sill.material_override = stone
	# Portique monumental qui signale clairement l'entrée du siège.
	for z in [2.65, 6.75]:
		var pier := _add_box("HQ monumental entrance stone pier", Vector3(-9.42, 2.15, z), Vector3(0.42, 4.3, 0.42), Color("#A9AAA3"))
		pier.material_override = stone
		var pier_cap := _add_box("HQ entrance pier bronze cap", Vector3(-9.42, 4.35, z), Vector3(0.58, 0.16, 0.58), Color("#B47B3D"))
		pier_cap.material_override = _surface_material(Color("#B47B3D"), 0.26, 0.68)
	var portal_header := _add_box("HQ monumental entrance header", Vector3(-9.42, 4.25, 4.7), Vector3(0.42, 0.32, 4.45), Color("#26343E"))
	portal_header.material_override = frame
	var portal_text := Label3D.new()
	portal_text.name = "HQ monumental entrance lettering"
	portal_text.text = company_display_name.to_upper()
	portal_text.font_size = 26
	portal_text.pixel_size = 0.006
	portal_text.modulate = Color("#F2C47D")
	portal_text.position = Vector3(-9.66, 3.95, 4.7)
	portal_text.rotation.y = -PI * 0.5
	portal_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(portal_text)

	# Hall d'accueil : tapis, assises visiteurs et éclairage architectural chaleureux.
	var lobby_rug := _add_box("HQ monumental lobby rug", Vector3(-2.5, 0.025, 4.55), Vector3(4.8, 0.035, 2.8), Color("#343F49"))
	lobby_rug.material_override = _surface_material(Color("#343F49"), 0.96, 0.0)
	_add_box("HQ lobby rug brass border", Vector3(-2.5, 0.048, 3.18), Vector3(4.65, 0.018, 0.035), GOLD_MAT)
	_add_box("HQ lobby lounge sofa", Vector3(-1.1, 0.48, 5.05), Vector3(2.5, 0.48, 0.78), Color("#465D69"))
	_add_box("HQ lobby sofa back", Vector3(-1.1, 0.95, 5.38), Vector3(2.5, 0.72, 0.20), Color("#344A56"))
	for cushion_index in range(3):
		_add_box("HQ lobby sofa cushion", Vector3(-1.92 + float(cushion_index) * 0.82, 0.78, 4.98), Vector3(0.68, 0.12, 0.58), Color("#B47B3D") if cushion_index == 1 else Color("#7D9297"))
	_add_box("HQ lobby coffee table", Vector3(1.25, 0.48, 5.0), Vector3(1.25, 0.12, 0.72), WOOD_MAT)
	for leg_x in [0.78, 1.72]:
		for leg_z in [4.75, 5.25]:
			_add_box("HQ lobby coffee table leg", Vector3(leg_x, 0.23, leg_z), Vector3(0.07, 0.46, 0.07), DARK_MAT)
	for column_z in [-5.6, -2.0, 1.6, 7.0]:
		var column := _add_box("HQ lobby architectural column", Vector3(7.95, 2.0, column_z), Vector3(0.34, 4.0, 0.34), Color("#899398"))
		column.material_override = _surface_material(Color("#899398"), 0.42, 0.28)
		_add_box("HQ lobby column base", Vector3(7.95, 0.18, column_z), Vector3(0.58, 0.36, 0.58), DARK_MAT)
		_add_box("HQ lobby column capital", Vector3(7.95, 3.88, column_z), Vector3(0.58, 0.24, 0.58), GOLD_MAT)
	var lobby_light := OmniLight3D.new()
	lobby_light.name = "HQ monumental lobby chandelier light"
	lobby_light.position = Vector3(0.0, 3.45, 3.8)
	lobby_light.light_color = Color("#FFE0B0")
	lobby_light.light_energy = 0.72
	lobby_light.omni_range = 9.0
	add_child(lobby_light)

	# Parking visiteurs : places numérotées, butées, chemin PMR et deux véhicules stationnés.
	for bay_index in range(4):
		var bay_x := -1.7 + float(bay_index) * 3.15
		_add_box("HQ visitor parking bay number %d" % (bay_index + 1), Vector3(bay_x, 0.019, 10.65), Vector3(0.045, 0.025, 3.1), Color("#F0E8D4"))
		_add_box("HQ parking wheel stop %d" % bay_index, Vector3(bay_x, 0.10, 9.45), Vector3(1.35, 0.16, 0.12), Color("#D6D1C3"))
		if bay_index < 2:
			var parked_car := Node3D.new()
			parked_car.name = "HQ visitor parked vehicle %d" % bay_index
			parked_car.position = Vector3(bay_x + 0.72, 0.0, 10.55)
			add_child(parked_car)
			var body := _add_box_to(parked_car, "Visitor car body", Vector3.ZERO, Vector3(1.35, 0.48, 2.25), Color("#596C79") if bay_index == 0 else Color("#8A5A46"))
			body.position.y = 0.62
			var cabin := _add_box_to(parked_car, "Visitor car cabin", Vector3(0, 1.0, -0.12), Vector3(1.05, 0.48, 1.18), Color("#52788A"))
			cabin.material_override = _surface_material(Color("#52788A", 0.72), 0.16, 0.35, true)
			for wheel_x in [-0.68, 0.68]:
				for wheel_z in [-0.72, 0.72]:
					var wheel := MeshInstance3D.new()
					wheel.name = "Visitor car wheel"
					var wheel_mesh := CylinderMesh.new()
					wheel_mesh.top_radius = 0.22
					wheel_mesh.bottom_radius = 0.22
					wheel_mesh.height = 0.14
					wheel.mesh = wheel_mesh
					wheel.rotation.z = PI * 0.5
					wheel.position = Vector3(wheel_x, 0.35, wheel_z)
					wheel.material_override = _material(Color("#20252B"))
					parked_car.add_child(wheel)
	# Passage piéton sécurisé et rampe d'accès au hall.
	_add_box("HQ accessible parking path", Vector3(5.85, 0.025, 9.1), Vector3(1.2, 0.04, 4.0), Color("#D6D4CB"))
	_add_box("HQ accessible parking symbol base", Vector3(5.85, 0.052, 10.2), Vector3(0.65, 0.025, 0.65), Color("#426F8A"))
	_add_box("HQ pedestrian crossing stripe 1", Vector3(-5.0, 0.025, 8.0), Vector3(0.55, 0.03, 1.5), Color("#E9E5D8"))
	_add_box("HQ pedestrian crossing stripe 2", Vector3(-4.1, 0.025, 8.0), Vector3(0.55, 0.03, 1.5), Color("#E9E5D8"))
	_add_box("HQ pedestrian crossing stripe 3", Vector3(-3.2, 0.025, 8.0), Vector3(0.55, 0.03, 1.5), Color("#E9E5D8"))

	# Salle du conseil : écran de présentation, panneau acoustique et table éclairée.
	if office_expansion_level > 0 and int(office_inventory.get("room_meeting", 0)) > 0:
		var boardroom_display := _add_box("HQ boardroom presentation display", Vector3(15.0, 1.75, 2.55), Vector3(2.35, 1.25, 0.08), DARK_MAT)
		var display_screen := _add_box("HQ boardroom active presentation screen", Vector3(15.0, 1.78, 2.49), Vector3(2.12, 0.98, 0.025), Color("#416C7D"))
		display_screen.material_override = _surface_material(Color("#416C7D"), 0.18, 0.12, false)
		_add_box("HQ boardroom acoustic wall panel", Vector3(15.0, 2.35, 2.72), Vector3(3.0, 2.35, 0.08), Color("#34414A"))
		for panel_line in range(11):
			_add_box("HQ boardroom acoustic timber slat", Vector3(13.65 + float(panel_line) * 0.27, 2.35, 2.66), Vector3(0.035, 2.15, 0.045), WOOD_MAT)
		for pendant_index in range(3):
			var pendant := OmniLight3D.new()
			pendant.name = "HQ boardroom pendant %d" % pendant_index
			pendant.position = Vector3(14.0 + float(pendant_index), 3.2, 4.6)
			pendant.light_color = Color("#FFE2B8")
			pendant.light_energy = 0.34
			pendant.omni_range = 3.8
			add_child(pendant)
