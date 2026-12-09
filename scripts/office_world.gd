extends Node3D
## First playable 3D office slice: procedural furniture, people and continuous animation.

const FLOOR_MAT := Color("#A9A49A")
const WALL_MAT := Color("#D9DDE0")
const DARK_MAT := Color("#303844")
const WOOD_MAT := Color("#805A3B")
const GOLD_MAT := Color("#F2A900")
const GLASS_MAT := Color("#6E9BAA")
const PLAYER_MAT := Color("#D89A55")

var player: Node3D
var staff: Array[Dictionary] = []
var move_direction := Vector2.ZERO
var walk_clock := 0.0
var elapsed := 0.0
var status_label: Label3D
var follow_camera: Camera3D
var interaction_points: Array[Dictionary] = []
var nearby_interaction: Dictionary = {}
var interaction_cooldown := 0.0

func _ready() -> void:
	_build_environment()
	_build_office()
	_build_camera()

func set_move_direction(direction: Vector2) -> void:
	move_direction = direction.normalized()

func _process(delta: float) -> void:
	elapsed += delta
	interaction_cooldown = maxf(interaction_cooldown - delta, 0.0)
	if player != null:
		var direction := Vector3.ZERO
		if move_direction.length() > 0.05:
			var camera_basis := follow_camera.global_transform.basis if follow_camera != null else Basis.IDENTITY
			var forward := -camera_basis.z
			var right := camera_basis.x
			forward.y = 0.0
			right.y = 0.0
			direction = (right.normalized() * move_direction.x + forward.normalized() * -move_direction.y).normalized()
		if direction.length() > 0.05:
			player.position += direction * 3.5 * delta
			player.position.x = clampf(player.position.x, -7.2, 7.2)
			player.position.z = clampf(player.position.z, -5.7, 5.7)
			player.rotation.y = lerp_angle(player.rotation.y, atan2(direction.x, direction.z), minf(delta * 10.0, 1.0))
			walk_clock += delta * 9.0
			_animate_person(player, walk_clock, 1.0)
		else:
			_animate_person(player, elapsed, 0.12)
		_update_follow_camera(delta)
		_update_interaction_hint()
	for i in range(staff.size()):
		var worker: Dictionary = staff[i]
		var actor: Node3D = worker["actor"]
		var phase := elapsed * float(worker["speed"]) + float(worker["offset"])
		var target: Vector3 = worker["points"][int(phase / 5.0) % worker["points"].size()]
		var next_position := actor.position.move_toward(target, delta * 1.0)
		actor.position = next_position
		var flat := target - actor.position
		if flat.length() > 0.08:
			actor.rotation.y = atan2(flat.x, flat.z)
		_animate_person(actor, elapsed * 3.0 + float(worker["offset"]), 0.55 if actor.position.distance_to(target) > 0.1 else 0.08)

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#8D9BA6")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#DCE4EA")
	environment.ambient_light_energy = 0.8
	world_env.environment = environment
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

func _build_office() -> void:
	_add_box("Floor", Vector3(0, -0.18, 0), Vector3(18, 0.35, 14), FLOOR_MAT)
	_add_box("Back wall", Vector3(0, 2.0, -7.0), Vector3(18, 4.2, 0.25), WALL_MAT)
	_add_box("Left wall", Vector3(-9.0, 2.0, 0), Vector3(0.25, 4.2, 14), WALL_MAT)
	_add_box("Right half wall", Vector3(9.0, 1.2, 0), Vector3(0.25, 2.4, 14), WALL_MAT)
	_add_box("Window glass", Vector3(-8.84, 2.5, -1.2), Vector3(0.06, 1.8, 4.2), GLASS_MAT)
	_add_box("Window frame", Vector3(-8.78, 2.5, -1.2), Vector3(0.12, 0.08, 4.35), DARK_MAT)
	_add_box("Meeting room divider", Vector3(2.2, 1.3, -3.0), Vector3(0.12, 2.6, 7.2), GLASS_MAT)
	_add_box("Reception counter", Vector3(-5.6, 0.65, 4.8), Vector3(3.2, 1.3, 0.85), WOOD_MAT)
	_add_box("Reception top", Vector3(-5.6, 1.34, 4.8), Vector3(3.35, 0.12, 0.95), DARK_MAT)
	_add_desk(Vector3(-4.6, 0, -2.0), true)
	_add_desk(Vector3(-0.8, 0, -2.0), false)
	_add_desk(Vector3(5.0, 0, -4.5), true)
	_add_meeting_table(Vector3(5.2, 0, 1.0))
	_add_cabinet(Vector3(-7.3, 0, -5.3))
	_add_cabinet(Vector3(0.0, 0, -6.1))
	_add_whiteboard(Vector3(7.8, 0, -2.0))
	_add_plant(Vector3(-7.5, 0, 5.7))
	_add_plant(Vector3(7.2, 0, 5.6))
	player = _create_person("Dirigeant", PLAYER_MAT, Color("#252D38"), Vector3(-2.0, 0, 3.0), 1.0)
	_add_staff("Conducteur de travaux", Color("#D0A16D"), Color("#314E66"), Vector3(-2.5, 0, -1.0), [Vector3(-2.5, 0, -1.0), Vector3(-0.8, 0, 1.0), Vector3(0.8, 0, -1.0)], 0.8, 0.0)
	_add_staff("Assistante", Color("#8D5E42"), Color("#7A4055"), Vector3(-5.0, 0, 3.0), [Vector3(-5.0, 0, 3.0), Vector3(-3.2, 0, 1.8), Vector3(-5.0, 0, 3.0)], 0.55, 2.0)
	_add_staff("Ingénieure", Color("#A66F4D"), Color("#496B53"), Vector3(5.0, 0, -3.0), [Vector3(5.0, 0, -3.0), Vector3(5.5, 0, 0.0), Vector3(6.5, 0, -3.0)], 0.65, 4.0)
	_add_interaction("Ordinateur de direction", Vector3(-4.6, 0, -0.45), "Tu consultes les comptes, les appels d’offres et les décisions de l’entreprise.")
	_add_interaction("Poste de travail", Vector3(-0.8, 0, -0.45), "Tu prends connaissance des rapports techniques et des dossiers en cours.")
	_add_interaction("Table de réunion", Vector3(5.2, 0, 2.25), "Réunion d’équipe : les priorités et les retards sont passés en revue.")
	_add_interaction("Tableau de planification", Vector3(6.7, 0, -2.0), "Planning : tu vérifies les échéances et l’avancement des chantiers.")

func _build_camera() -> void:
	follow_camera = Camera3D.new()
	follow_camera.position = Vector3(0, 5.2, 7.4)
	follow_camera.fov = 62.0
	follow_camera.current = true
	add_child(follow_camera)
	follow_camera.global_position = player.global_position + Vector3(0, 5.2, 7.4)
	follow_camera.look_at(player.global_position + Vector3(0, 1.0, 0), Vector3.UP)
	status_label = Label3D.new()
	status_label.text = "Approche-toi d’un poste pour interagir."
	status_label.font_size = 32
	status_label.pixel_size = 0.006
	status_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	status_label.position = Vector3(0, 3.0, 0)
	player.add_child(status_label)

func _update_follow_camera(delta: float) -> void:
	if follow_camera == null or player == null:
		return
	var desired := player.global_position + Vector3(0, 5.2, 7.4)
	follow_camera.global_position = follow_camera.global_position.lerp(desired, minf(delta * 5.0, 1.0))
	follow_camera.look_at(player.global_position + Vector3(0, 1.0, 0), Vector3.UP)

func _add_interaction(label: String, position: Vector3, description: String) -> void:
	interaction_points.append({"label": label, "position": position, "description": description})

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
			nearest = {"label": actor.name, "description": "Tu échanges avec " + actor.name + " sur les priorités de l’entreprise."}
	nearby_interaction = nearest
	if status_label != null:
		status_label.text = "INTERAGIR : " + str(nearest.get("label", "")) if not nearest.is_empty() else "Approche d’un poste pour interagir"

func interact() -> String:
	if nearby_interaction.is_empty() or interaction_cooldown > 0.0:
		return "Aucune interaction à portée. Approche-toi d’un bureau ou du tableau."
	interaction_cooldown = 1.0
	var message := str(nearby_interaction.get("description", "Interaction effectuée."))
	if status_label != null:
		status_label.text = message
	return message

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

func _add_desk(position: Vector3, with_screen: bool) -> void:
	_add_box("Desk top", position + Vector3(0, 0.78, 0), Vector3(2.2, 0.14, 1.15), WOOD_MAT)
	for x in [-0.9, 0.9]:
		for z in [-0.42, 0.42]:
			_add_box("Desk leg", position + Vector3(x, 0.36, z), Vector3(0.09, 0.72, 0.09), DARK_MAT)
	_add_chair(position + Vector3(0, 0, 1.05))
	if with_screen:
		_add_box("Computer monitor", position + Vector3(0, 1.18, -0.22), Vector3(0.95, 0.65, 0.08), DARK_MAT)
		_add_box("Monitor screen", position + Vector3(0, 1.19, -0.17), Vector3(0.82, 0.51, 0.025), GLASS_MAT)
		_add_box("Keyboard", position + Vector3(0, 0.89, 0.32), Vector3(0.75, 0.035, 0.24), Color("#252A30"))

func _add_chair(position: Vector3) -> void:
	_add_box("Chair seat", position + Vector3(0, 0.55, 0), Vector3(0.72, 0.16, 0.7), DARK_MAT)
	_add_box("Chair back", position + Vector3(0, 1.0, 0.3), Vector3(0.72, 0.85, 0.13), DARK_MAT)
	_add_box("Chair stem", position + Vector3(0, 0.27, 0), Vector3(0.12, 0.48, 0.12), Color("#777F88"))

func _add_meeting_table(position: Vector3) -> void:
	_add_box("Meeting table", position + Vector3(0, 0.82, 0), Vector3(3.2, 0.16, 1.55), WOOD_MAT)
	for x in [-1.35, 1.35]:
		_add_box("Meeting table leg", position + Vector3(x, 0.4, 0), Vector3(0.12, 0.8, 1.2), DARK_MAT)
	for x in [-1.0, 1.0]:
		_add_chair(position + Vector3(x, 0, 1.0))
		_add_chair(position + Vector3(x, 0, -1.0))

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

func _create_person(person_name: String, skin: Color, clothing: Color, position: Vector3, scale_factor: float) -> Node3D:
	var root := Node3D.new()
	root.name = person_name
	root.position = position
	root.scale = Vector3.ONE * scale_factor
	add_child(root)
	_add_person_mesh(root, "Body", CapsuleMesh.new(), Vector3(0, 1.15, 0), Vector3(0.48, 0.9, 0.3), clothing)
	_add_person_mesh(root, "Head", SphereMesh.new(), Vector3(0, 1.95, 0), Vector3(0.27, 0.31, 0.27), skin)
	_add_person_mesh(root, "Hair", SphereMesh.new(), Vector3(0, 2.12, -0.035), Vector3(0.28, 0.16, 0.28), Color("#29221E"))
	_add_person_mesh(root, "Left eye", SphereMesh.new(), Vector3(-0.085, 1.98, 0.235), Vector3(0.035, 0.04, 0.025), Color("#25211F"))
	_add_person_mesh(root, "Right eye", SphereMesh.new(), Vector3(0.085, 1.98, 0.235), Vector3(0.035, 0.04, 0.025), Color("#25211F"))
	_add_person_mesh(root, "Nose", SphereMesh.new(), Vector3(0, 1.91, 0.265), Vector3(0.045, 0.055, 0.045), skin.darkened(0.08))
	_add_person_mesh(root, "Left shoe", BoxMesh.new(), Vector3(-0.15, 0.12, 0.08), Vector3(0.22, 0.16, 0.38), Color("#25272B"))
	_add_person_mesh(root, "Right shoe", BoxMesh.new(), Vector3(0.15, 0.12, 0.08), Vector3(0.22, 0.16, 0.38), Color("#25272B"))
	var left_arm := _make_limb(root, "Left arm", Vector3(-0.34, 1.48, 0), skin, 0.12, 0.62)
	var right_arm := _make_limb(root, "Right arm", Vector3(0.34, 1.48, 0), skin, 0.12, 0.62)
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

func _make_limb(parent: Node3D, label: String, pivot_position: Vector3, color: Color, radius: float, length: float) -> Node3D:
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
	return pivot

func _animate_person(actor: Node3D, time_value: float, amount: float) -> void:
	var limbs: Array = actor.get_meta("limbs", [])
	if limbs.size() != 4:
		return
	var swing := sin(time_value) * amount * 0.58
	limbs[0].rotation.x = swing
	limbs[1].rotation.x = -swing
	limbs[2].rotation.x = -swing
	limbs[3].rotation.x = swing
	actor.position.y = absf(sin(time_value * 2.0)) * amount * 0.035

func _add_staff(role: String, skin: Color, clothing: Color, position: Vector3, points: Array[Vector3], speed: float, offset: float) -> void:
	var actor := _create_person(role, skin, clothing, position, 0.9)
	staff.append({"actor": actor, "points": points, "speed": speed, "offset": offset})

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material
