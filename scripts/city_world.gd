extends Node3D

const AutonomousPathfinder = preload("res://scripts/autonomous_pathfinder.gd")

const HumanoidAssetLoader = preload("res://scripts/humanoid_asset_loader.gd")

signal economy_action_requested(action_id: String, amount: int)
signal social_interaction_requested(contact_name: String)
var player: Node3D
var navigation_planner
var navigation_path: Array[Vector3] = []
var navigation_path_index := 0
var navigation_destination := Vector3.INF
var camera: Camera3D
var camera_mode := "follow"
var car: Node3D
var pedestrians: Array[Dictionary] = []
var move_direction := Vector2.ZERO
var nearby := ""
var nearby_npc_name := ""
var pending_city_interaction: Dictionary = {}
var conversation_npc_name := ""
var conversation_timer := 0.0
var conversation_bubble: Node3D
var conversation_bubble_timer := 0.0
var ambient_reply_timer := 0.0
var ambient_reply_actor: Node3D
var ambient_reply_message := ""
var socialized_npcs: Array[String] = []
var city_seats: Array[Dictionary] = []
var sitting := false
var seat_position := Vector3.ZERO
var seat_rotation := 0.0
var driving := false
var car_owned := false
var personal_cash := 0
var clock := 0.0
var city_environment: Environment
var city_sun: DirectionalLight3D
var street_lamps: Array[OmniLight3D] = []
var traffic_signal_groups: Array = []
var tree_crowns: Array[MeshInstance3D] = []
var city_clouds: Array[Node3D] = []
var vehicle_headlights: Array[OmniLight3D] = []
var traffic_vehicles: Array[Dictionary] = []
var player_appearance_index := 0
var material_cache: Dictionary = {}
var lighting_refresh_timer := 0.0
var signal_refresh_timer := 0.0
var ambient_refresh_timer := 0.0
var auto_route_targets: Array[Vector3] = [Vector3(0,0,3), Vector3(0,0,10), Vector3(3,0,17), Vector3(7,0,18), Vector3(4,0,10)]
var auto_route_index := 0
var auto_route_pause := 0.8

func _ready() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#263F59")
	sky_material.sky_horizon_color = Color("#C8D1D2")
	sky_material.ground_bottom_color = Color("#343A3E")
	sky_material.ground_horizon_color = Color("#A8B0AE")
	sky_material.use_debanding = true
	sky.sky_material = sky_material
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.82
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.08
	env.glow_enabled = false
	city_environment = env
	world.environment = city_environment
	add_child(world)
	city_sun = DirectionalLight3D.new()
	city_sun.rotation_degrees = Vector3(-48, -32, 0)
	city_sun.light_energy = 1.18
	city_sun.light_color = Color("#FFF1DD")
	city_sun.shadow_enabled = true
	city_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	city_sun.directional_shadow_max_distance = 42.0
	city_sun.light_angular_distance = 0.45
	add_child(city_sun)
	_build_city()
	if car != null:
		car.set_meta("navigation_dynamic", true)
	_build_navigation_planner()
	var player_skins: Array[Color] = [Color("#A66F4D"), Color("#8D5E42"), Color("#C18A65"), Color("#A96F4D")]
	var player_outfits: Array[Color] = [Color("#252D38"), Color("#263E57"), Color("#7A4055"), Color("#3C5949")]
	player = _person("Joueur-%d" % player_appearance_index, player_skins[player_appearance_index], player_outfits[player_appearance_index])
	player.position = Vector3(0, 0, 3)
	add_child(player)
	camera = Camera3D.new()
	camera.fov = 67
	camera.current = true
	add_child(camera)
	camera.global_position = player.global_position + Vector3(0, 7, 10)
	camera.look_at(player.global_position + Vector3(0, 1, 0))
	_build_people()
	_build_vehicle_lights()
	_build_traffic()

func _build_navigation_planner() -> void:
	navigation_planner = AutonomousPathfinder.new()
	navigation_planner.rebuild(self, Rect2(Vector2(-40.0, -40.0), Vector2(80.0, 80.0)), 0.5)
	navigation_path.clear()
	navigation_path_index = 0
	navigation_destination = Vector3.INF

func _navigation_direction(target: Vector3) -> Vector3:
	if player == null or navigation_planner == null:
		var fallback := target - player.position if player != null else Vector3.ZERO
		fallback.y = 0.0
		return fallback.normalized()
	if navigation_path.is_empty() or navigation_destination.distance_to(target) > 0.8:
		navigation_destination = target
		navigation_path = navigation_planner.find_path(player.position, target)
		navigation_path_index = 0
	if navigation_path.is_empty():
		var direct := target - player.position
		direct.y = 0.0
		return direct.normalized()
	while navigation_path_index < navigation_path.size() and player.position.distance_to(navigation_path[navigation_path_index]) < 0.55:
		navigation_path_index += 1
	if navigation_path_index >= navigation_path.size():
		return Vector3.ZERO
	var waypoint_offset := navigation_path[navigation_path_index] - player.position
	waypoint_offset.y = 0.0
	return waypoint_offset.normalized()

func set_player_appearance(value: int) -> void:
	player_appearance_index = clampi(value, 0, 3)

func set_personal_state(balance: int, owns_car: bool) -> void:
	personal_cash = balance
	car_owned = owns_car
	if car != null:
		car.visible = true

func set_socialized_contacts(contacts: Array) -> void:
	socialized_npcs.clear()
	for contact in contacts:
		var contact_name := str(contact).strip_edges()
		if not contact_name.is_empty() and not socialized_npcs.has(contact_name):
			socialized_npcs.append(contact_name)

func toggle_camera_mode() -> String:
	camera_mode = "cinematic" if camera_mode == "follow" else "follow"
	return get_camera_mode_label()

func get_camera_mode_label() -> String:
	return "CAMÉRA : CINÉMATIQUE" if camera_mode == "cinematic" else "CAMÉRA : SUIVI"

func set_move_direction(_direction: Vector2) -> void:
	# Aucun contrôle directionnel : le personnage suit son parcours automatique.
	move_direction = Vector2.ZERO

func _process(delta: float) -> void:
	delta *= GameSimulation.speed
	clock += delta
	lighting_refresh_timer -= delta
	if lighting_refresh_timer <= 0.0:
		lighting_refresh_timer = 0.25
		_update_city_lighting()
	signal_refresh_timer -= delta
	if signal_refresh_timer <= 0.0:
		signal_refresh_timer = 0.5
		_update_traffic_signals()
	if player == null: return
	var forward := -camera.global_transform.basis.z
	var right := camera.global_transform.basis.x
	forward.y = 0
	right.y = 0
	var dir := Vector3.ZERO
	if not pending_city_interaction.is_empty():
		dir = _pending_city_interaction_direction()
	elif move_direction.length() > 0.05:
		dir = (right.normalized() * move_direction.x + forward.normalized() * -move_direction.y).normalized()
	elif not sitting:
		dir = _auto_city_direction(delta)
	if dir.length() > 0.05 and not sitting:
		var travel := dir * (10.0 if driving else 4.2) * delta
		var candidate := player.position + travel
		candidate.x = clampf(candidate.x, -36, 36)
		candidate.z = clampf(candidate.z, -34, 34)
		if not _is_city_obstacle(candidate, driving):
			player.position = candidate
		else:
			var slide_x := Vector3(candidate.x,player.position.y,player.position.z)
			var slide_z := Vector3(player.position.x,player.position.y,candidate.z)
			if not _is_city_obstacle(slide_x,driving): player.position.x = slide_x.x
			if not _is_city_obstacle(slide_z,driving): player.position.z = slide_z.z
		if driving and car != null:
			for part in car.get_children():
				if part is MeshInstance3D and part.name == "Roue":
					part.rotation.x += delta * 13.0 * (1.0 if move_direction.y <= 0.0 else -1.0)
		player.rotation.y = lerp_angle(player.rotation.y, atan2(dir.x, dir.z), delta * 8)
		if driving and car != null:
			car.position = player.position
			car.rotation.y = player.rotation.y
	_animate_actor(player, clock, dir.length() > 0.05 and not driving and not sitting)
	if sitting:
		player.position = seat_position
		player.rotation.y = seat_rotation
		_set_sitting_pose()
	var camera_target := player.global_position + Vector3(0, 1, 0)
	var camera_offset: Vector3
	if camera_mode == "cinematic":
		camera_offset = player.global_transform.basis * (Vector3(0, 5.2, 10.5) if driving else Vector3(0, 3.8, 6.2))
		camera_target += player.global_transform.basis * Vector3(0, 0.8, -1.4)
		camera.fov = lerpf(camera.fov, 61.0 if driving else 64.0, minf(delta * 2.0, 1.0))
	else:
		camera_offset = Vector3(0, 8, 13) if driving else Vector3(0, 7, 10)
		camera.fov = lerpf(camera.fov, 67.0, minf(delta * 2.0, 1.0))
	camera.global_position = camera.global_position.lerp(player.global_position + camera_offset, minf(delta * (3.0 if camera_mode == "cinematic" else 4.0), 1.0))
	camera.look_at(camera_target)
	_update_nearby()
	ambient_refresh_timer -= delta
	if ambient_refresh_timer <= 0.0:
		ambient_refresh_timer = 0.10
		for crown in tree_crowns:
			if is_instance_valid(crown):
				crown.rotation.z = sin(clock * 0.7 + crown.position.x) * 0.018
		for cloud in city_clouds:
			if is_instance_valid(cloud):
				cloud.position.x += 0.042
				if cloud.position.x > 48.0:
					cloud.position.x = -48.0
	for vehicle in traffic_vehicles:
		var traffic_car: Node3D = vehicle["actor"]
		traffic_car.position.x += float(vehicle["speed"]) * delta
		if float(vehicle["speed"]) > 0.0 and traffic_car.position.x > 40.0:
			traffic_car.position.x = -40.0
		elif float(vehicle["speed"]) < 0.0 and traffic_car.position.x < -40.0:
			traffic_car.position.x = 40.0
		for part in traffic_car.get_children():
			if part is MeshInstance3D and part.name == "TrafficWheel":
				part.rotation.x += delta * float(vehicle["speed"]) * 1.6
	conversation_timer = maxf(0.0, conversation_timer - delta)
	if conversation_bubble_timer > 0.0:
		conversation_bubble_timer = maxf(0.0, conversation_bubble_timer - delta)
		if conversation_bubble_timer <= 0.0 and is_instance_valid(conversation_bubble):
			conversation_bubble.queue_free()
			conversation_bubble = null
	if ambient_reply_timer > 0.0:
		ambient_reply_timer = maxf(0.0, ambient_reply_timer - delta)
		if ambient_reply_timer <= 0.0 and is_instance_valid(ambient_reply_actor) and not ambient_reply_message.is_empty():
			_show_conversation_bubble(ambient_reply_actor, ambient_reply_message)
			ambient_reply_actor = null
			ambient_reply_message = ""
	for p in pedestrians:
		var actor: Node3D = p["actor"]
		if actor.name == conversation_npc_name and conversation_timer > 0.0:
			p["pause"] = maxf(float(p["pause"]), delta * 1.5)
			var toward_player := player.position - actor.position
			actor.rotation.y = lerp_angle(actor.rotation.y, atan2(toward_player.x, toward_player.z), delta * 7.0)
			_animate_actor(actor, clock + float(p["target"]), false)
			var greeting_arm := actor.get_node_or_null("ArmRight") as Node3D
			if greeting_arm != null:
				greeting_arm.rotation.x = -0.55 + sin(clock * 5.0) * 0.18
				greeting_arm.rotation.z = -0.28
			continue
		if float(p["pause"]) > 0.0:
			p["pause"] = maxf(0.0, float(p["pause"]) - delta)
			_animate_actor(actor, clock + float(p["target"]), false)
			var partner_name := str(p.get("ambient_partner", ""))
			if not partner_name.is_empty():
				var partner := _find_pedestrian(partner_name)
				if partner != null:
					var toward_partner := partner.position - actor.position
					actor.rotation.y = lerp_angle(actor.rotation.y, atan2(toward_partner.x, toward_partner.z), delta * 5.0)
					var gesture_arm := actor.get_node_or_null("ArmRight") as Node3D
					if gesture_arm != null:
						gesture_arm.rotation.x = -0.48 + sin(clock * 4.2 + float(p["target"])) * 0.16
						gesture_arm.rotation.z = -0.24
			if bool(p.get("sitting", false)):
				_set_npc_sitting_pose(actor, clock)
			continue
		if bool(p.get("sitting", false)):
			p["sitting"] = false
			var torso := actor.get_node_or_null("Corps") as Node3D
			if torso != null: torso.rotation = Vector3.ZERO
		var points: Array = p["points"]
		var target: Vector3 = points[int(p["target"])]
		actor.position = actor.position.move_toward(target, delta * float(p["speed"]))
		var walking := actor.position.distance_to(target) >= 0.2
		_animate_actor(actor, clock + float(p["target"]), walking)
		if not walking:
			p["target"] = (int(p["target"]) + 1) % points.size()
			if bool(p.get("cafe_guest", false)) and int(p["target"]) == 0:
				p["pause"] = 5.5
				p["sitting"] = true
			else:
				p["pause"] = 0.45 + float((int(p["target"]) + int(p["speed"] * 100.0)) % 4) * 0.22
		else:
			var v := target - actor.position
			actor.rotation.y = lerp_angle(actor.rotation.y, atan2(v.x, v.z), delta * 5.0)
	_update_ambient_social(delta)

func _find_pedestrian(actor_name: String) -> Node3D:
	for pedestrian in pedestrians:
		var candidate := pedestrian["actor"] as Node3D
		if candidate != null and candidate.name == actor_name:
			return candidate
	return null

func _update_ambient_social(delta: float) -> void:
	# Les habitants peuvent se saluer spontanément lorsqu'ils se croisent.
	for i in range(pedestrians.size()):
		pedestrians[i]["social_cooldown"] = maxf(0.0, float(pedestrians[i].get("social_cooldown", 0.0)) - delta)
	for i in range(pedestrians.size()):
		var first: Node3D = pedestrians[i]["actor"]
		if float(pedestrians[i].get("social_cooldown", 0.0)) > 0.0 or float(pedestrians[i]["pause"]) > 0.0:
			continue
		if bool(pedestrians[i].get("sitting", false)) or (first.name == conversation_npc_name and conversation_timer > 0.0):
			continue
		for j in range(i + 1, pedestrians.size()):
			var second: Node3D = pedestrians[j]["actor"]
			if float(pedestrians[j].get("social_cooldown", 0.0)) > 0.0 or float(pedestrians[j]["pause"]) > 0.0:
				continue
			if bool(pedestrians[j].get("sitting", false)) or (second.name == conversation_npc_name and conversation_timer > 0.0):
				continue
			if Vector2(first.position.x-second.position.x, first.position.z-second.position.z).length() <= 1.35:
				pedestrians[i]["pause"] = 2.25
				pedestrians[j]["pause"] = 2.25
				pedestrians[i]["ambient_partner"] = second.name
				pedestrians[j]["ambient_partner"] = first.name
				pedestrians[i]["social_cooldown"] = 22.0
				pedestrians[j]["social_cooldown"] = 22.0
				var greetings := [
					"Salut ! Comment se passent tes activités ?",
					"Bonjour ! Le quartier est animé aujourd'hui.",
					"Tu as entendu parler des nouveaux projets ?",
					"À bientôt ! Bonne journée à toi."
				]
				var greeting_index := absi(first.name.hash() + second.name.hash()) % greetings.size()
				var replies := [
					"Ça va bien, merci ! Et toi ?",
					"Oui, il y a beaucoup de monde aujourd’hui.",
					"Oui, ça bouge dans le secteur du bâtiment !",
					"Merci, à la prochaine !"
				]
				_show_conversation_bubble(first, greetings[greeting_index])
				ambient_reply_actor = second
				ambient_reply_message = replies[greeting_index]
				ambient_reply_timer = 1.35
				break

func _build_city() -> void:
	_box("Sol urbain", Vector3(0,-0.4,0), Vector3(80,0.8,80), Color("#9A9B83"))
	_box("Avenue", Vector3(0,0.02,0), Vector3(80,0.08,12), Color("#303841"))
	_box("Rue transversale", Vector3(0,0.03,-19), Vector3(12,0.08,42), Color("#303841"))
	for x in range(-36,37,4):
		_box("Marquage", Vector3(float(x),0.08,0), Vector3(2,0.025,0.12), Color("#E8E2C9"))
	for z in [-6.3,6.3]:
		_box("Trottoir", Vector3(0,0.16,z), Vector3(80,0.28,1.3), Color("#C4C5BF"))
	# Passage piéton sécurisé à l'intersection de l'avenue et de la rue transversale.
	for x in range(-5,6):
		_box("Passage piéton", Vector3(float(x),0.09,-19), Vector3(0.62,0.035,3.2), Color("#F0EEE5"))
	for x in [-32,-16,0,16,32]:
		_streetlight(Vector3(float(x),0, -7.1))
		_streetlight(Vector3(float(x),0, 7.1))
	_build_block("TOUR KANDORA", Vector3(-25,0,-16), Vector3(12,18,13), Color("#C5D0D5"))
	_build_block("CENTRE FINANCIER", Vector3(22,0,-16), Vector3(13,14,13), Color("#AABBC3"))
	_build_block("RÉSIDENCE DES JARDINS", Vector3(-25,0,18), Vector3(13,10,13), Color("#D4C9B7"))
	_build_block("GALERIE COMMERCIALE", Vector3(23,0,18), Vector3(15,8,13), Color("#D5D9D5"))
	# Extension du quartier résidentiel : rues secondaires, immeubles bas et espaces verts.
	_box("Rue résidentielle nord",Vector3(0,0.025,-26.5),Vector3(72,0.08,5.5),Color("#394149"))
	_box("Rue résidentielle sud",Vector3(0,0.025,26.5),Vector3(72,0.08,5.5),Color("#394149"))
	for x in [-30,-18,18,30]:
		_build_block("RÉSIDENCE KANDORA",Vector3(float(x),0,-32.5),Vector3(7.5,7.5,6.5),Color("#C9BDAE") if x<0 else Color("#B8C8C2"))
		_build_block("IMMEUBLE DES ACACIAS",Vector3(float(x),0,32.5),Vector3(7.5,8.5,6.5),Color("#C7C9BD") if x<0 else Color("#C6B7A8"))
	for x in [-34,-26,-18,-10,10,18,26,34]:
		_tree(Vector3(float(x),0,-23.5))
		_tree(Vector3(float(x),0,23.5))
	_box("Jardin résidentiel",Vector3(0,0.12,32.5),Vector3(10,0.2,5.5),Color("#82977A"))
	_bench(Vector3(-2,0.28,32.5),0.0)
	_bench(Vector3(2,0.28,32.5),PI)
	_shop("CAFÉ KANDORA", Vector3(-9,0,-11), Color("#8A5639"), true)
	_shop("ÉPICERIE DU CENTRE", Vector3(8,0,-11), Color("#557D63"), false)
	_shop("AUTO OCCASION", Vector3(9,0,13), Color("#3F647C"), false)
	_shop("BOUTIQUE", Vector3(-9,0,13), Color("#A66C48"), false)
	car = Node3D.new()
	car.position = Vector3(14,0,9)
	add_child(car)
	_box_child(car,"Carrosserie",Vector3(0,0.7,0),Vector3(2,0.65,4),Color("#B64F3F"))
	_box_child(car,"Habitacle",Vector3(0,1.25,-0.15),Vector3(1.55,0.75,2),Color("#6E9BAA"))
	for x in [-0.92,0.92]:
		for z in [-1.3,1.3]:
			var wheel := MeshInstance3D.new()
			wheel.name = "Roue"
			var wm := CylinderMesh.new()
			wm.top_radius = 0.34
			wm.bottom_radius = 0.34
			wm.height = 0.22
			wheel.mesh = wm
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(x,0.38,z)
			wheel.material_override = _mat(Color("#24272A"))
			car.add_child(wheel)
	_box_child(car,"Pare-brise",Vector3(0,1.27,0.83),Vector3(1.48,0.68,0.06),Color("#83AAB8"))
	_box_child(car,"Lunette arrière",Vector3(0,1.27,-1.12),Vector3(1.45,0.62,0.06),Color("#83AAB8"))
	for x in [-0.72,0.72]:
		_box_child(car,"Phare avant",Vector3(x,0.82,2.02),Vector3(0.38,0.2,0.08),Color("#F3E7B2"))
		_box_child(car,"Feu arrière",Vector3(x,0.82,-2.02),Vector3(0.32,0.25,0.08),Color("#C84D42"))
		_box_child(car,"Rétroviseur",Vector3(x*1.45,1.28,0.68),Vector3(0.22,0.16,0.32),Color("#343D44"))
	_box_child(car,"Pare-chocs avant",Vector3(0,0.48,2.06),Vector3(1.7,0.18,0.16),Color("#9DA6A9"))
	_box_child(car,"Pare-chocs arrière",Vector3(0,0.48,-2.06),Vector3(1.7,0.18,0.16),Color("#9DA6A9"))
	_box_child(car,"Calandre avant",Vector3(0,0.78,2.045),Vector3(0.82,0.28,0.035),Color("#30383D"))
	_box_child(car,"Plaque avant",Vector3(0,0.53,2.14),Vector3(0.62,0.16,0.035),Color("#E6E6DC"))
	for side in [-1,1]:
		_box_child(car,"Poignée de porte",Vector3(float(side)*1.02,1.0,0.0),Vector3(0.06,0.09,0.42),Color("#D5D8D5"))
		_box_child(car,"Bas de caisse",Vector3(float(side)*0.98,0.48,0),Vector3(0.12,0.16,2.25),Color("#6B7378"))
	for x in [-0.92,0.92]:
		for z in [-1.3,1.3]:
			var rim := MeshInstance3D.new()
			var rim_mesh := CylinderMesh.new()
			rim_mesh.top_radius = 0.18
			rim_mesh.bottom_radius = 0.18
			rim_mesh.height = 0.24
			rim.mesh = rim_mesh
			rim.rotation_degrees.z = 90
			rim.position = Vector3(x*1.015,0.38,z)
			rim.material_override = _mat(Color("#AEB6B8"))
			car.add_child(rim)
	for x in [-34,-20,-4,12,26,36]:
		_tree(Vector3(x,0,-7.6))
		_tree(Vector3(x,0,7.6))
	_box("Place piétonne",Vector3(0,0.12,19),Vector3(12,0.2,8),Color("#B9B7A8"))
	_bus_stop(Vector3(15,0,7.4))
	_bench(Vector3(-4,0.28,18),0.0)
	_bench(Vector3(4,0.28,18),PI)
	# Deux assises extérieures devant le café pour prendre une pause dans le quartier.
	_bench(Vector3(-13.0,0.28,-7.2),0.0)
	_bench(Vector3(-5.0,0.28,-7.2),PI)
	_traffic_signal(Vector3(6,0,-12.5))
	_traffic_signal(Vector3(-6,0,-25.5))
	_build_clouds()
	_build_skyline()
	_build_street_furniture()

func _build_block(label: String, pos: Vector3, size: Vector3, tint: Color) -> void:
	_box(label,pos+Vector3(0,size.y*0.55,0),Vector3(size.x,size.y,size.z),tint)
	# Façade structurée : trames, baies vitrées, encadrements et balcons.
	for floor in range(1,int(size.y/2.5)):
		var y := float(floor)*2.5
		_box("Bandeau architectural",pos+Vector3(0,y,size.z*0.51),Vector3(size.x*0.99,0.13,0.12),tint.lightened(0.18))
		for k in range(3):
			var wx := -size.x*0.3+float(k)*size.x*0.3
			_box("Encadrement baie",pos+Vector3(wx,y+0.92,size.z*0.516),Vector3(size.x*0.215,1.62,0.10),Color("#E7E8E3"))
			_box("Vitrage réfléchissant",pos+Vector3(wx,y+0.94,size.z*0.526),Vector3(size.x*0.18,1.42,0.045),Color("#527F91"))
			_box("Montant fenêtre",pos+Vector3(wx,y+0.94,size.z*0.553),Vector3(0.055,1.4,0.035),Color("#D6E0E2"))
			if floor > 1 and k != 1:
				_box("Dalle balcon",pos+Vector3(wx,y+0.05,size.z*0.59),Vector3(size.x*0.24,0.12,0.85),Color("#B8C1C2"))
				_box("Garde-corps balcon",pos+Vector3(wx,y+0.62,size.z*0.66),Vector3(size.x*0.24,0.08,0.07),Color("#DDE3E2"))
				for rail in range(4):
					_box("Barreau balcon",pos+Vector3(wx-size.x*0.1+float(rail)*size.x*0.067,y+0.35,size.z*0.66),Vector3(0.035,0.55,0.045),Color("#DDE3E2"))
	# Pilastres verticaux pour donner une lecture plus réaliste des volumes.
	for side in [-1,1]:
		_box("Pilastre façade",pos+Vector3(float(side)*size.x*0.48,size.y*0.53,size.z*0.515),Vector3(0.18,size.y*0.94,0.14),tint.lightened(0.12))
	_box("Acrotère",pos+Vector3(0,size.y+0.12,0),Vector3(size.x+0.3,0.22,size.z+0.3),tint.lightened(0.1))
	if size.y >= 12:
		_cylinder(pos+Vector3(size.x*0.28,size.y+0.85,-size.z*0.18),0.72,1.35,Color("#AAB7B8"))
		_cylinder(pos+Vector3(-size.x*0.28,size.y+0.55,-size.z*0.18),0.48,0.8,Color("#89999D"))
		_box("Local technique toiture",pos+Vector3(0,size.y+0.7,0),Vector3(2.4,1.2,2.2),tint.darkened(0.12))

func _shop(label: String, pos: Vector3, tint: Color, cafe: bool) -> void:
	var shop := Node3D.new()
	shop.position = pos
	add_child(shop)
	_box_child(shop,"Bâtiment commerce",Vector3(0,1.8,0),Vector3(10,3.6,5.2),Color("#D9D8D0"))
	_box_child(shop,"Vitrine",Vector3(0,1.75,2.64),Vector3(6.5,2.1,0.08),Color("#6E9BAA"))
	_box_child(shop,"Auvent",Vector3(0,3.35,2.9),Vector3(10.3,0.32,0.8),tint)
	_box_child(shop,"Enseigne",Vector3(0,2.95,2.72),Vector3(8,0.65,0.12),tint.darkened(0.1))
	var sign := Label3D.new()
	sign.text = label
	sign.font_size = 34
	sign.pixel_size = 0.008
	sign.position = Vector3(0,3.0,2.82)
	shop.add_child(sign)
	_box_child(shop,"Porte",Vector3(3.9,1.1,2.68),Vector3(1,2.2,0.12),Color("#394C57"))
	if cafe:
		_box_child(shop,"Comptoir",Vector3(0,0.8,-1.3),Vector3(5,1.3,0.7),Color("#704A36"))
		_box_child(shop,"Plan de travail",Vector3(0,1.48,-1.3),Vector3(5.15,0.12,0.82),Color("#D0B99A"))
		_box_child(shop,"Machine café",Vector3(-1.5,1.8,-1.5),Vector3(1,0.9,0.8),Color("#333A40"))
		_box_child(shop,"Menu mural",Vector3(0.6,2.35,-2.54),Vector3(2.5,0.9,0.08),Color("#263A36"))
		for x in [-2.5,2.3]:
			_box_child(shop,"Table",Vector3(x,0.65,0),Vector3(1.3,0.12,1.3),Color("#79563E"))
			for leg_x in [-0.48,0.48]:
				for leg_z in [-0.48,0.48]:
					_box_child(shop,"Pied table",Vector3(x+leg_x,0.32,leg_z),Vector3(0.09,0.62,0.09),Color("#42413B"))
			for chair_x in [-0.72,0.72]:
				_box_child(shop,"Chaise assise",Vector3(x+chair_x,0.42,0),Vector3(0.55,0.12,0.55),Color("#A8794E"))
				_box_child(shop,"Chaise dossier",Vector3(x+chair_x,0.78,-0.22),Vector3(0.55,0.68,0.1),Color("#A8794E"))
	elif label == "ÉPICERIE DU CENTRE":
		for shelf_z in [-1.9,-0.6,0.7]:
			_box_child(shop,"Rayonnage épicerie",Vector3(-2.2,1.25,shelf_z),Vector3(0.35,2.2,0.75),Color("#8C765D"))
			for level in range(3):
				_box_child(shop,"Étagère produits",Vector3(-1.95,0.65+float(level)*0.62,shelf_z),Vector3(0.65,0.08,0.82),Color("#C9B99D"))
				for item in range(3):
					var product_color: Color = [Color("#D7A64A"),Color("#779A75"),Color("#B76C57")][(level+item)%3]
					_box_child(shop,"Produit en rayon",Vector3(-1.9+float(item)*0.18,0.83+float(level)*0.62,shelf_z+0.12),Vector3(0.13,0.32,0.24),product_color)
		_box_child(shop,"Comptoir caisse",Vector3(2.1,0.65,-1.45),Vector3(2.0,1.2,0.8),Color("#6B5544"))
		_box_child(shop,"Écran caisse",Vector3(2.1,1.38,-1.45),Vector3(0.55,0.42,0.1),Color("#293D48"))
	else:
		for rack_z in [-1.5,0.1,1.5]:
			_box_child(shop,"Présentoir boutique",Vector3(-2.2,1.35,rack_z),Vector3(0.28,2.35,0.65),Color("#80634E"))
			for shelf in range(3):
				_box_child(shop,"Tablette présentoir",Vector3(-1.95,0.62+float(shelf)*0.68,rack_z),Vector3(0.62,0.08,0.72),Color("#D0C2AA"))

func _bus_stop(pos: Vector3) -> void:
	# Abribus vitré avec banc et panneau d'information.
	_box("Socle abribus",pos+Vector3(0,0.12,0),Vector3(4.8,0.24,1.8),Color("#B9BFC0"))
	for x in [-2.2,2.2]:
		_box("Poteau abribus",pos+Vector3(x,1.45,0),Vector3(0.09,2.9,0.09),Color("#46545D"))
	_box("Toit abribus",pos+Vector3(0,2.95,0),Vector3(5.0,0.16,2.0),Color("#394B57"))
	_box("Paroi vitrée abribus",pos+Vector3(0,1.45,-0.82),Vector3(4.3,2.65,0.055),Color("#7898A1"))
	_box("Banc abribus",pos+Vector3(0,0.62,0.42),Vector3(2.5,0.12,0.48),Color("#795C45"))
	_box("Panneau horaires",pos+Vector3(1.55,1.75,0.9),Vector3(0.58,1.25,0.1),Color("#E5E7E2"))

func _bench(pos: Vector3, angle: float) -> void:
	var bench := Node3D.new()
	bench.position = pos
	bench.rotation.y = angle
	add_child(bench)
	_box_child(bench,"Assise banc",Vector3(0,0.42,0),Vector3(2.1,0.12,0.55),Color("#805B40"))
	_box_child(bench,"Dossier banc",Vector3(0,0.85,-0.22),Vector3(2.1,0.72,0.12),Color("#805B40"))
	for x in [-0.78,0.78]:
		_box_child(bench,"Pied banc",Vector3(x,0.2,0),Vector3(0.12,0.42,0.48),Color("#48535A"))
	city_seats.append({"position": pos + Vector3(0,0,0.08), "rotation": angle})

func _traffic_signal(pos: Vector3) -> void:
	_cylinder(pos+Vector3(0,1.8,0),0.07,3.6,Color("#424A50"))
	_box("Boîtier feu tricolore",pos+Vector3(0,3.25,0.12),Vector3(0.42,1.05,0.32),Color("#242B31"))
	var bulbs: Array[MeshInstance3D] = []
	for i in range(3):
		var lamp := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.115
		sphere.height = 0.23
		lamp.mesh = sphere
		lamp.position = pos+Vector3(0,3.58-float(i)*0.32,0.31)
		var material := _mat([Color("#D84A43"),Color("#E4B84F"),Color("#65A879")][i])
		material.emission_enabled = true
		material.emission = Color("#17191B")
		lamp.material_override = material
		add_child(lamp)
		bulbs.append(lamp)
	traffic_signal_groups.append(bulbs)

func _build_people() -> void:
	var skin_tones := [Color("#8D5A3C"),Color("#A96F4D"),Color("#C18A65"),Color("#70452F")]
	var outfits := [Color("#344F68"),Color("#8D573B"),Color("#5C765B"),Color("#6B547B"),Color("#B1A18A")]
	for i in range(10):
		# Deux flux de piétons répartis sur les trottoirs de l'avenue.
		var start := Vector3(-30.0+float(i)*4.0,0,5.7 if i%2==0 else -5.7)
		var npc := _person("Passant %02d" % (i+1),skin_tones[i%skin_tones.size()],outfits[i%outfits.size()])
		npc.scale = Vector3(0.92+float(i%3)*0.07,0.94+float(i%4)*0.04,0.92+float(i%3)*0.07)
		npc.position = start
		add_child(npc)
		var side_offset := 0.75 if i%2==0 else -0.75
		var route := [start,start+Vector3(2.8,0,side_offset),start+Vector3(5.6,0,0),start+Vector3(2.8,0,-side_offset)]
		pedestrians.append({"actor":npc,"points":route,"target":1,"speed":0.72+float(i%4)*0.12,"pause":float(i%3)*0.18})
	# Vie de quartier : petits flux piétons autour de la place et des commerces.
	var plaza_routes := [
		[Vector3(-4.8,0,16.5),Vector3(-2.0,0,18.2),Vector3(1.0,0,17.0),Vector3(-1.5,0,15.8)],
		[Vector3(4.8,0,21.0),Vector3(2.0,0,19.2),Vector3(-1.0,0,20.4),Vector3(1.5,0,21.8)],
		[Vector3(-3.5,0,21.5),Vector3(-1.5,0,19.8),Vector3(1.8,0,21.0),Vector3(3.4,0,19.3)],
		[Vector3(3.8,0,15.8),Vector3(1.6,0,17.2),Vector3(-1.8,0,16.0),Vector3(-3.6,0,18.0)]
	]
	for i in range(mini(plaza_routes.size(), 2)):
		var route: Array = plaza_routes[i]
		var npc := _person("Habitant place %02d" % (i+1),skin_tones[(i+1)%skin_tones.size()],outfits[(i+2)%outfits.size()])
		npc.scale = Vector3(0.94,0.98,0.94)
		npc.position = route[0]
		add_child(npc)
		pedestrians.append({"actor":npc,"points":route,"target":1,"speed":0.48+float(i%3)*0.1,"pause":0.7+float(i)*0.35})
	var cafe_routes := [
		[Vector3(-13.0,0,-7.5),Vector3(-11.0,0,-7.1),Vector3(-10.0,0,-8.0),Vector3(-12.0,0,-8.2)],
		[Vector3(-5.0,0,-7.3),Vector3(-7.0,0,-7.0),Vector3(-8.0,0,-8.0),Vector3(-6.0,0,-8.2)]
	]
	for i in range(cafe_routes.size()):
		var route: Array = cafe_routes[i]
		var npc := _person("Client café %02d" % (i+1),skin_tones[(i+2)%skin_tones.size()],outfits[(i+3)%outfits.size()])
		npc.position = route[0]
		add_child(npc)
		pedestrians.append({"actor":npc,"points":route,"target":1,"speed":0.38+float(i)*0.12,"pause":1.1+float(i)*0.5,"cafe_guest":true,"sitting":false})

func _person(label: String, skin: Color, clothes: Color) -> Node3D:
	var rigged_actor := HumanoidAssetLoader.instantiate_character("res://assets/characters/city_humanoid.glb", label, Vector3.ZERO)
	if rigged_actor != null:
		return rigged_actor
	var actor := Node3D.new()
	actor.name = label
	var body := MeshInstance3D.new()
	var bm := CapsuleMesh.new()
	bm.radius = 0.34
	bm.height = 1.05
	body.name = "Corps"
	body.mesh = bm
	body.position.y = 0.95
	body.material_override = _mat(clothes)
	actor.add_child(body)
	var collar := MeshInstance3D.new()
	var collar_mesh := BoxMesh.new()
	collar_mesh.size = Vector3(0.34,0.16,0.18)
	collar.mesh = collar_mesh
	collar.position = Vector3(0,1.43,0.16)
	collar.material_override = _mat(Color("#D9D5C9"))
	actor.add_child(collar)
	var belt := MeshInstance3D.new()
	var belt_mesh := BoxMesh.new()
	belt_mesh.size = Vector3(0.57,0.1,0.38)
	belt.mesh = belt_mesh
	belt.position = Vector3(0,0.59,0)
	belt.material_override = _mat(Color("#40352D"))
	actor.add_child(belt)
	for shoe_side in [-1,1]:
		var shoe := MeshInstance3D.new()
		var shoe_mesh := BoxMesh.new()
		shoe_mesh.size = Vector3(0.27,0.15,0.42)
		shoe.mesh = shoe_mesh
		shoe.position = Vector3(float(shoe_side)*0.17,0.09,0.08)
		shoe.material_override = _mat(Color("#25282A"))
		actor.add_child(shoe)
	var neck := MeshInstance3D.new()
	var neck_mesh := CylinderMesh.new()
	neck_mesh.top_radius = 0.105
	neck_mesh.bottom_radius = 0.12
	neck_mesh.height = 0.22
	neck.mesh = neck_mesh
	neck.position = Vector3(0,1.48,0)
	neck.material_override = _mat(skin)
	actor.add_child(neck)
	var head := MeshInstance3D.new()
	var hm := SphereMesh.new()
	hm.radius = 0.24
	hm.height = 0.48
	head.name = "Tete"
	head.mesh = hm
	head.position.y = 1.72
	head.material_override = _mat(skin)
	actor.add_child(head)
	var identity_seed := absi(label.hash())
	var hairstyle := identity_seed % 5
	var hair_colors := [Color("#292622"),Color("#3C2A22"),Color("#17191C"),Color("#5A4030"),Color("#211C1A")]
	var hair_color: Color = hair_colors[hairstyle]
	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.245
	hair_mesh.height = 0.22
	hair.mesh = hair_mesh
	hair.scale = Vector3(1.0,0.62,1.0)
	hair.position = Vector3(0,1.91,-0.025)
	hair.material_override = _mat(hair_color)
	actor.add_child(hair)
	var fringe := MeshInstance3D.new()
	var fringe_mesh := SphereMesh.new()
	fringe.mesh = fringe_mesh
	fringe.position = Vector3(0.025 if hairstyle % 2 == 0 else -0.035, 1.865, 0.15)
	fringe.scale = Vector3(0.88,0.34,0.62) if hairstyle != 2 else Vector3(1.08,0.48,0.72)
	fringe.material_override = _mat(hair_color)
	actor.add_child(fringe)
	if hairstyle == 3:
		var beard := MeshInstance3D.new()
		var beard_mesh := SphereMesh.new()
		beard.mesh = beard_mesh
		beard.position = Vector3(0,1.57,0.16)
		beard.scale = Vector3(0.68,0.34,0.52)
		beard.material_override = _mat(hair_color)
		actor.add_child(beard)
	for ear_x in [-0.235,0.235]:
		var ear := MeshInstance3D.new()
		var ear_mesh := SphereMesh.new()
		ear_mesh.radius = 0.075
		ear_mesh.height = 0.13
		ear.mesh = ear_mesh
		ear.position = Vector3(float(ear_x),1.72,0.015)
		ear.material_override = _mat(skin)
		actor.add_child(ear)
	var iris_colors := [Color("#3B281D"),Color("#4A3424"),Color("#241D18"),Color("#59432D")]
	var iris_color: Color = iris_colors[identity_seed % iris_colors.size()]
	for eye_x in [-0.085,0.085]:
		var eye_white := MeshInstance3D.new()
		eye_white.name = "EyeLeft" if eye_x < 0 else "EyeRight"
		var white_mesh := SphereMesh.new()
		white_mesh.radius = 0.034
		white_mesh.height = 0.052
		eye_white.mesh = white_mesh
		eye_white.scale = Vector3(1.25,0.82,0.62)
		eye_white.position = Vector3(float(eye_x),1.77,0.218)
		eye_white.material_override = _mat(Color("#F1E9DE"))
		actor.add_child(eye_white)
		var iris := MeshInstance3D.new()
		var iris_mesh := SphereMesh.new()
		iris_mesh.radius = 0.019
		iris_mesh.height = 0.032
		iris.mesh = iris_mesh
		iris.position = Vector3(float(eye_x),1.77,0.239)
		iris.material_override = _mat(iris_color)
		actor.add_child(iris)
		var pupil := MeshInstance3D.new()
		var pupil_mesh := SphereMesh.new()
		pupil_mesh.radius = 0.009
		pupil_mesh.height = 0.018
		pupil.mesh = pupil_mesh
		pupil.position = Vector3(float(eye_x),1.77,0.253)
		pupil.material_override = _mat(Color("#171412"))
		actor.add_child(pupil)
		var brow := MeshInstance3D.new()
		var brow_mesh := BoxMesh.new()
		brow_mesh.size = Vector3(0.085,0.025,0.035)
		brow.mesh = brow_mesh
		brow.position = Vector3(float(eye_x),1.825,0.225)
		brow.material_override = _mat(hair_color)
		actor.add_child(brow)
	var mouth := MeshInstance3D.new()
	var mouth_mesh := BoxMesh.new()
	mouth_mesh.size = Vector3(0.105,0.025,0.025)
	mouth.mesh = mouth_mesh
	mouth.position = Vector3(0,1.615,0.235)
	mouth.material_override = _mat(Color("#70483E"))
	actor.add_child(mouth)
	var nose := MeshInstance3D.new()
	var nose_mesh := SphereMesh.new()
	nose_mesh.radius = 0.045
	nose_mesh.height = 0.075
	nose.mesh = nose_mesh
	nose.position = Vector3(0,1.69,0.235)
	nose.material_override = _mat(skin.darkened(0.08))
	actor.add_child(nose)
	for side in [-1, 1]:
		var arm := MeshInstance3D.new()
		arm.name = "ArmLeft" if side < 0 else "ArmRight"
		var arm_mesh := CapsuleMesh.new()
		arm_mesh.radius = 0.105
		arm_mesh.height = 0.72
		arm.mesh = arm_mesh
		arm.position = Vector3(float(side) * 0.39, 1.02, 0)
		arm.rotation.z = deg_to_rad(float(side) * -9.0)
		arm.material_override = _mat(skin)
		actor.add_child(arm)
		var hand := MeshInstance3D.new()
		var hand_mesh := SphereMesh.new()
		hand_mesh.radius = 0.105
		hand_mesh.height = 0.19
		hand.mesh = hand_mesh
		hand.position = Vector3(float(side)*0.4,0.64,0)
		hand.material_override = _mat(skin)
		actor.add_child(hand)
		var leg := MeshInstance3D.new()
		leg.name = "LegLeft" if side < 0 else "LegRight"
		var leg_mesh := CapsuleMesh.new()
		leg_mesh.radius = 0.14
		leg_mesh.height = 0.78
		leg.mesh = leg_mesh
		leg.position = Vector3(float(side) * 0.17, 0.38, 0)
		leg.material_override = _mat(Color("#27313A"))
		actor.add_child(leg)
	return actor

func _set_npc_sitting_pose(actor: Node3D, phase: float) -> void:
	var torso := actor.get_node_or_null("Corps") as Node3D
	if torso != null:
		torso.rotation.x = -0.12
	for side in [-1, 1]:
		var sign := float(side)
		var arm := actor.get_node_or_null("ArmLeft" if side < 0 else "ArmRight") as Node3D
		var leg := actor.get_node_or_null("LegLeft" if side < 0 else "LegRight") as Node3D
		if arm != null:
			arm.rotation.x = -0.42 + sin(phase * 1.7 + sign) * 0.035
			arm.rotation.z = sign * -0.10
		if leg != null:
			leg.rotation.x = -1.05
	actor.position.y = 0.0

func _animate_actor(actor: Node3D, phase: float, moving: bool) -> void:
	if CharacterAnimationDriver.play(actor, "walk" if moving else "idle"):
		return
	# Les piétons secondaires sont animés à fréquence réduite ; le joueur reste fluide.
	if actor != player and fposmod(clock, 0.10) > 0.045:
		return
	var stride := sin(phase * 7.0) * (0.48 if moving else 0.035)
	var head := actor.get_node_or_null("Tete") as Node3D
	# Clignement discret des yeux pour rendre les visages moins statiques.
	var blink := sin(phase * 2.15 + float(actor.name.hash() % 17))
	for eye_name in ["EyeLeft","EyeRight"]:
		var eye := actor.get_node_or_null(eye_name) as Node3D
		if eye != null:
			eye.scale.y = 0.12 if blink > 0.985 else 1.0
	if head != null:
		# Petits regards latéraux pour casser l'effet de mannequins figés.
		head.rotation.y = sin(phase * 1.35) * (0.12 if moving else 0.22)
		head.rotation.x = sin(phase * 0.8) * 0.035
	var torso := actor.get_node_or_null("Corps") as Node3D
	if torso != null:
		torso.rotation.z = sin(phase * 7.0) * (0.025 if moving else 0.008)
	for side in [-1, 1]:
		var sign := float(side)
		var arm := actor.get_node_or_null("ArmLeft" if side < 0 else "ArmRight") as Node3D
		var leg := actor.get_node_or_null("LegLeft" if side < 0 else "LegRight") as Node3D
		if arm != null:
			arm.rotation.x = stride * sign * -0.75
			arm.rotation.z = sign * deg_to_rad(-9.0) + sin(phase * 3.5 + sign) * (0.035 if moving else 0.012)
		if leg != null:
			leg.rotation.x = stride * sign
	actor.position.y = absf(sin(phase * 14.0)) * (0.045 if moving else 0.008)

func _update_city_lighting() -> void:
	# Cycle jour/nuit de 4 minutes, indépendant du calendrier de carrière.
	var daylight := (sin(clock * TAU / 240.0 - PI / 2.0) + 1.0) * 0.5
	if city_sun != null:
		city_sun.light_energy = lerpf(0.08,1.25,daylight)
		city_sun.rotation_degrees = Vector3(lerpf(-8.0,-58.0,daylight),-32,0)
	if city_environment != null:
		city_environment.background_color = Color("#172538").lerp(Color("#91AFC1"),daylight)
		city_environment.ambient_light_color = Color("#53647D").lerp(Color("#E7E8E4"),daylight)
		city_environment.ambient_light_energy = lerpf(0.32,0.95,daylight)
	for lamp in street_lamps:
		if is_instance_valid(lamp):
			lamp.light_energy = lerpf(0.82,0.025,daylight)
	for headlight in vehicle_headlights:
		if is_instance_valid(headlight):
			headlight.light_energy = lerpf(1.8,0.0,daylight) if driving else 0.0

func _update_traffic_signals() -> void:
	for group_index in range(traffic_signal_groups.size()):
		var bulbs: Array = traffic_signal_groups[group_index]
		var phase := fposmod(clock + float(group_index) * 7.0,24.0)
		var active_index := 0
		if phase >= 12.0 and phase < 21.0:
			active_index = 2
		elif phase >= 21.0:
			active_index = 1
		for i in range(bulbs.size()):
			var bulb := bulbs[i] as MeshInstance3D
			if bulb == null: continue
			var material := bulb.material_override as StandardMaterial3D
			if material == null: continue
			var base_color: Color = [Color("#D84A43"),Color("#E4B84F"),Color("#65A879")][i]
			var lit := i == active_index
			material.albedo_color = base_color if lit else base_color.darkened(0.72)
			material.emission = base_color if lit else base_color.darkened(0.92)

func _streetlight(pos: Vector3) -> void:
	_cylinder(pos+Vector3(0,2.2,0),0.075,4.4,Color("#424A50"))
	_box("Bras lampadaire",pos+Vector3(0.42,4.25,0),Vector3(0.9,0.09,0.12),Color("#424A50"))
	_box("Luminaire",pos+Vector3(0.82,4.18,0),Vector3(0.42,0.16,0.34),Color("#E9DDAF"))
	var glow := OmniLight3D.new()
	glow.position = pos+Vector3(0.82,4.0,0)
	glow.light_color = Color("#FFE4A8")
	glow.light_energy = 0.35
	glow.omni_range = 9.0
	glow.shadow_enabled = false
	add_child(glow)
	street_lamps.append(glow)

func _build_traffic() -> void:
	var configs := [
		{"x":-28.0,"z":-2.2,"speed":4.0,"color":Color("#D6D9D7")},
		{"x":4.0,"z":2.2,"speed":-3.2,"color":Color("#456A85")},
		{"x":31.0,"z":-2.2,"speed":3.6,"color":Color("#B58A43")}
	]
	for config in configs:
		var vehicle := Node3D.new()
		vehicle.position = Vector3(float(config["x"]),0,float(config["z"]))
		vehicle.rotation.y = -PI/2.0 if float(config["speed"]) > 0.0 else PI/2.0
		add_child(vehicle)
		_box_child(vehicle,"TrafficBody",Vector3(0,0.62,0),Vector3(1.8,0.58,3.5),config["color"])
		_box_child(vehicle,"TrafficCabin",Vector3(0,1.12,-0.15),Vector3(1.48,0.62,1.75),Color("#6F929E"))
		_box_child(vehicle,"TrafficWindshield",Vector3(0,1.12,0.78),Vector3(1.3,0.45,0.06),Color("#91B2BE"))
		for wheel_x in [-0.94,0.94]:
			for wheel_z in [-1.1,1.1]:
				var wheel := MeshInstance3D.new()
				wheel.name = "TrafficWheel"
				var mesh := CylinderMesh.new()
				mesh.top_radius = 0.28
				mesh.bottom_radius = 0.28
				mesh.height = 0.18
				wheel.mesh = mesh
				wheel.rotation_degrees.z = 90
				wheel.position = Vector3(wheel_x,0.32,wheel_z)
				wheel.material_override = _mat(Color("#25282A"))
				vehicle.add_child(wheel)
		traffic_vehicles.append({"actor":vehicle,"speed":float(config["speed"])})

func _build_vehicle_lights() -> void:
	if car == null: return
	for x in [-0.68,0.68]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(x,0.9,2.15)
		lamp.light_color = Color("#FFE9B5")
		lamp.light_energy = 0.0
		lamp.omni_range = 13.0
		lamp.omni_attenuation = 1.6
		lamp.shadow_enabled = false
		car.add_child(lamp)
		vehicle_headlights.append(lamp)

func _build_skyline() -> void:
	# Silhouette de quartier en arrière-plan pour éviter une ville qui s'arrête brusquement.
	var positions := [
		Vector3(-37,0,-30),Vector3(-20,0,-36),Vector3(0,0,-37),
		Vector3(20,0,-36),Vector3(37,0,-28),Vector3(-37,0,29),
		Vector3(0,0,37),Vector3(36,0,30)
	]
	for i in range(positions.size()):
		var width := 5.5+float(i%3)*1.6
		var depth := 5.0+float(i%2)*1.4
		var height := 8.0+float((i*7)%5)*2.2
		var base: Color = [Color("#8C9CA4"),Color("#B3B8B2"),Color("#9B8E83"),Color("#718894")][i%4]
		_box("Immeuble skyline",positions[i]+Vector3(0,height*0.5,0),Vector3(width,height,depth),base)
		for floor in range(1,int(height/2.2)):
			for window in range(2):
				var wx := -width*0.24+float(window)*width*0.48
				_box("Fenêtre skyline",positions[i]+Vector3(wx,float(floor)*2.2,depth*0.51),Vector3(width*0.25,0.95,0.06),Color("#7899A6"))
		_box("Couronnement skyline",positions[i]+Vector3(0,height+0.12,0),Vector3(width+0.25,0.24,depth+0.25),base.lightened(0.12))

func _build_street_furniture() -> void:
	for x in [-12,-4,4,12]:
		for z in [-7.2,7.2]:
			_cylinder(Vector3(float(x),0.52,z),0.13,1.04,Color("#51585A"))
	for pos in [Vector3(-15,0,7.0),Vector3(15,0,-7.0),Vector3(-15,0,-7.0),Vector3(15,0,7.0)]:
		_box("Corbeille urbaine",pos+Vector3(0,0.55,0),Vector3(0.58,1.1,0.58),Color("#4F625C"))
		_box("Couvercle corbeille",pos+Vector3(0,1.12,0),Vector3(0.66,0.12,0.66),Color("#303A3B"))
	for pos in [Vector3(-18,0,8.1),Vector3(18,0,-8.1)]:
		_box("Panneau directionnel",pos+Vector3(0,2.2,0),Vector3(1.6,0.72,0.12),Color("#2D6654"))
		var sign := Label3D.new()
		sign.text = "KANDORA"
		sign.font_size = 28
		sign.pixel_size = 0.009
		sign.position = pos+Vector3(0,2.2,0.08)
		add_child(sign)

func _build_clouds() -> void:
	var cloud_material := StandardMaterial3D.new()
	cloud_material.albedo_color = Color(0.94,0.96,0.98,0.82)
	cloud_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cloud_material.roughness = 1.0
	for i in range(4):
		var cloud := Node3D.new()
		cloud.position = Vector3(-42.0+float(i)*28.0,23.0+float(i%2)*3.0,-22.0+float(i%3)*19.0)
		add_child(cloud)
		for part in range(4):
			var puff := MeshInstance3D.new()
			var puff_mesh := SphereMesh.new()
			puff_mesh.radius = 2.2 if part == 0 else 1.65
			puff_mesh.height = puff_mesh.radius * 1.1
			puff.mesh = puff_mesh
			puff.position = Vector3(float(part-1)*1.65,0.0 if part%2==0 else 0.45,0)
			puff.scale = Vector3(1.35,0.52,0.78)
			puff.material_override = cloud_material
			cloud.add_child(puff)
		city_clouds.append(cloud)

func _tree(pos: Vector3) -> void:
	_box("Bac arbre",pos+Vector3(0,0.18,0),Vector3(1.8,0.36,1.8),Color("#9B9B8C"))
	_cylinder(pos+Vector3(0,1.15,0),0.18,2.0,Color("#76543A"))
	for offset in [Vector3(0,2.65,0),Vector3(-0.55,2.35,0.18),Vector3(0.52,2.38,-0.12)]:
		var crown := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.92 if offset.x == 0 else 0.72
		mesh.height = mesh.radius * 1.9
		crown.mesh = mesh
		crown.position = pos+offset
		crown.material_override = _mat(Color("#52785A") if offset.x == 0 else Color("#638663"))
		add_child(crown)
		tree_crowns.append(crown)

func _is_city_obstacle(point: Vector3, vehicle: bool) -> bool:
	# Collision simplifiée des volumes bâtis : le personnage et la voiture ne traversent plus les façades.
	var radius := 1.15 if vehicle else 0.48
	var buildings := [
		[Vector2(-25,-16),Vector2(6.0,6.5)],
		[Vector2(22,-16),Vector2(6.5,6.5)],
		[Vector2(-25,18),Vector2(6.5,6.5)],
		[Vector2(23,18),Vector2(7.5,6.5)],
		[Vector2(-9,-11),Vector2(5.0,2.6)],
		[Vector2(8,-11),Vector2(5.0,2.6)],
		[Vector2(9,13),Vector2(5.0,2.6)],
		[Vector2(-9,13),Vector2(5.0,2.6)],
		[Vector2(-30,-32.5),Vector2(4.2,3.8)],
		[Vector2(-18,-32.5),Vector2(4.2,3.8)],
		[Vector2(18,-32.5),Vector2(4.2,3.8)],
		[Vector2(30,-32.5),Vector2(4.2,3.8)],
		[Vector2(-30,32.5),Vector2(4.2,3.8)],
		[Vector2(-18,32.5),Vector2(4.2,3.8)],
		[Vector2(18,32.5),Vector2(4.2,3.8)],
		[Vector2(30,32.5),Vector2(4.2,3.8)]
	]
	for obstacle in buildings:
		var center: Vector2 = obstacle[0]
		var half_size: Vector2 = obstacle[1]
		if absf(point.x-center.x) < half_size.x+radius and absf(point.z-center.y) < half_size.y+radius:
			return true
	return false

func _auto_city_direction(delta: float) -> Vector3:
	if auto_route_targets.is_empty():
		return Vector3.ZERO
	if auto_route_pause > 0.0:
		auto_route_pause = maxf(0.0, auto_route_pause - delta)
		return Vector3.ZERO
	var target := auto_route_targets[auto_route_index]
	var offset := target - player.position
	offset.y = 0.0
	if offset.length() < 0.55:
		auto_route_index = (auto_route_index + 1) % auto_route_targets.size()
		auto_route_pause = 2.0
		return Vector3.ZERO
	var desired := _navigation_direction(target)
	return _avoid_city_obstacle(desired, 1.6 if driving else 0.95)


func _avoid_city_obstacle(desired: Vector3, probe_distance: float) -> Vector3:
	if not _is_city_obstacle(player.position + desired * probe_distance, driving):
		return desired
	var best_direction := Vector3.ZERO
	var best_score := -INF
	for angle_degrees in [-120, -90, -60, -35, 35, 60, 90, 120, 180]:
		var candidate_direction := desired.rotated(Vector3.UP, deg_to_rad(float(angle_degrees))).normalized()
		var probe := player.position + candidate_direction * probe_distance
		if _is_city_obstacle(probe, driving):
			continue
		var score := candidate_direction.dot(desired) - absf(float(angle_degrees)) * 0.0008
		if score > best_score:
			best_score = score
			best_direction = candidate_direction
	return best_direction

func _city_interaction_destination() -> Vector3:
	match nearby:
		"person":
			for pedestrian in pedestrians:
				var actor: Node3D = pedestrian["actor"]
				if actor.name == nearby_npc_name:
					return actor.position + Vector3(0, 0, 1.1)
		"seat":
			return seat_position
		"coffee":
			return Vector3(-3.0, 0.0, -11.0)
		"dealer":
			return Vector3(3.0, 0.0, 13.0)
		"enter_car":
			return Vector3(14.0, 0.0, 9.0)
		"grocery":
			return Vector3(2.0, 0.0, -11.0)
	return player.position

func _city_interaction_label(kind: String) -> String:
	match kind:
		"seat": return "le banc"
		"coffee": return "le café"
		"dealer": return "le concessionnaire"
		"enter_car": return "ta voiture"
		"grocery": return "l'épicerie"
	return "le lieu choisi"

func _pending_city_interaction_direction() -> Vector3:
	if pending_city_interaction.is_empty() or player == null:
		return Vector3.ZERO
	var target_position: Vector3 = pending_city_interaction.get("position", player.position)
	if str(pending_city_interaction.get("kind", "")) == "person":
		var target_name := str(pending_city_interaction.get("npc_name", ""))
		for pedestrian in pedestrians:
			var actor: Node3D = pedestrian["actor"]
			if actor.name == target_name and is_instance_valid(actor):
				target_position = actor.position + Vector3(0, 0, 1.1)
				break
	var offset := target_position - player.position
	offset.y = 0.0
	if offset.length() <= 1.35:
		nearby = str(pending_city_interaction.get("kind", ""))
		nearby_npc_name = str(pending_city_interaction.get("npc_name", ""))
		pending_city_interaction.clear()
		call_deferred("interact")
		return Vector3.ZERO
	return _avoid_city_obstacle(_navigation_direction(target_position), 0.95)

func _update_nearby() -> void:
	var p := player.position
	nearby_npc_name = ""
	if driving:
		nearby = "exit_car"
		return
	if sitting:
		nearby = "seat"
		return
	var closest_distance := 8.0
	for pedestrian in pedestrians:
		var actor: Node3D = pedestrian["actor"]
		var distance := Vector2(p.x - actor.position.x, p.z - actor.position.z).length()
		if distance < closest_distance:
			closest_distance = distance
			nearby_npc_name = actor.name
	if not nearby_npc_name.is_empty():
		nearby = "person"
		return
	var nearest_seat_distance := 1.8
	var has_nearby_seat := false
	for seat in city_seats:
		var seat_pos: Vector3 = seat["position"]
		var seat_distance := Vector2(p.x-seat_pos.x,p.z-seat_pos.z).length()
		if seat_distance < nearest_seat_distance:
			nearest_seat_distance = seat_distance
			seat_position = seat_pos
			seat_rotation = float(seat["rotation"])
			has_nearby_seat = true
	if has_nearby_seat:
		nearby = "seat"
	elif Vector2(p.x+9,p.z+11).length()<7:
		nearby = "coffee"
	elif Vector2(p.x-9,p.z-13).length()<7:
		nearby = "dealer"
	elif car_owned and Vector2(p.x-14,p.z-9).length()<4:
		nearby = "enter_car"
	elif Vector2(p.x-8,p.z+11).length()<7:
		nearby = "grocery"
	else:
		nearby = ""

func _set_sitting_pose() -> void:
	var body := player.get_node_or_null("Corps") as Node3D
	if body != null:
		body.rotation.x = -0.10
	for side in [-1,1]:
		var arm := player.get_node_or_null("ArmLeft" if side < 0 else "ArmRight") as Node3D
		var leg := player.get_node_or_null("LegLeft" if side < 0 else "LegRight") as Node3D
		if arm != null:
			arm.rotation.x = -0.72
			arm.rotation.z = float(side) * -0.12
		if leg != null:
			leg.rotation.x = -1.15

func _show_conversation_bubble(actor: Node3D, message: String) -> void:
	if is_instance_valid(conversation_bubble):
		conversation_bubble.queue_free()
	conversation_bubble = Node3D.new()
	conversation_bubble.name = "BulleConversation"
	conversation_bubble.position = Vector3(0,2.75,0)
	actor.add_child(conversation_bubble)
	var panel := MeshInstance3D.new()
	var panel_mesh := PlaneMesh.new()
	panel_mesh.size = Vector2(3.5,0.92)
	panel.mesh = panel_mesh
	panel.position = Vector3(0,0,0.02)
	var panel_material := StandardMaterial3D.new()
	panel_material.albedo_color = Color("#202832")
	panel_material.roughness = 0.9
	panel_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	panel.material_override = panel_material
	conversation_bubble.add_child(panel)
	var caption := Label3D.new()
	caption.name = "TexteConversation"
	caption.text = message
	caption.font_size = 36
	caption.pixel_size = 0.0052
	caption.width = 3.15
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.modulate = Color("#FFFFFF")
	caption.outline_size = 9
	caption.outline_modulate = Color("#111820")
	caption.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	caption.position = Vector3(0,0.02,0.04)
	conversation_bubble.add_child(caption)
	conversation_bubble_timer = 5.2

func interact() -> String:
	if not pending_city_interaction.is_empty():
		pending_city_interaction.clear()
		return "Déplacement vers l'interaction annulé."
	if not sitting and nearby != "" and nearby != "exit_car":
		var destination := _city_interaction_destination()
		var offset := destination - player.position
		offset.y = 0.0
		if offset.length() > 1.5:
			pending_city_interaction = {"kind": nearby, "position": destination, "npc_name": nearby_npc_name}
			return "Tu te diriges automatiquement vers " + (nearby_npc_name if nearby == "person" else _city_interaction_label(nearby)) + "."
	match nearby:
		"seat":
			if sitting:
				sitting = false
				var body := player.get_node_or_null("Corps") as Node3D
				if body != null: body.rotation = Vector3.ZERO
				return "Tu te relèves et reprends ta promenade dans Kandora."
			sitting = true
			move_direction = Vector2.ZERO
			player.position = seat_position
			player.rotation.y = seat_rotation
			_set_sitting_pose()
			return "Tu t'installes pour te reposer quelques instants. Tu peux profiter de la place et observer la vie du quartier. Appuie de nouveau sur INTERAGIR pour te relever."
		"person":
			conversation_npc_name = nearby_npc_name
			conversation_timer = 3.2
			var npc: Node3D = null
			for pedestrian in pedestrians:
				var candidate: Node3D = pedestrian["actor"]
				if candidate.name == nearby_npc_name:
					npc = candidate
					break
			if socialized_npcs.has(nearby_npc_name):
				var repeat_message := "Content de te revoir ! Comment avancent tes projets ?"
				if npc != null:
					_show_conversation_bubble(npc, repeat_message)
				return nearby_npc_name + " — " + repeat_message
			socialized_npcs.append(nearby_npc_name)
			social_interaction_requested.emit(nearby_npc_name)
			var conversation_types := [
				"Un chantier démarre bientôt. Surveille les appels d'offres !",
				"Les entreprises du quartier cherchent des spécialistes en rénovation.",
				"Je connais un fournisseur local. Compare bien les prix et la qualité.",
				"Ravi de faire ta connaissance. Restons en contact pour tes prochaines missions."
			]
			var conversation_index := absi(nearby_npc_name.hash()) % conversation_types.size()
			var dialogue: String = conversation_types[conversation_index]
			if npc != null:
				_show_conversation_bubble(npc, dialogue)
			return nearby_npc_name + " — " + dialogue
		"coffee":
			economy_action_requested.emit("coffee",1500)
			return "CAFÉ KANDORA — Commande d'un café : 1,5 k. Tu peux faire une pause et rencontrer les habitués."
		"dealer":
			if car_owned: return "AUTO OCCASION — Tu possèdes déjà une voiture. Elle est stationnée sur le parking."
			economy_action_requested.emit("used_car",3500000)
			return "AUTO OCCASION — Berline d'occasion proposée à 3,5 M. L'achat sera confirmé selon ton compte personnel."
		"enter_car":
			driving = true
			player.visible = false
			car.position = player.position
			car.rotation.y = player.rotation.y
			car.visible = true
			auto_route_index = 0
			auto_route_pause = 0.4
			return "Tu prends place dans le véhicule. Le trajet en ville se déroule automatiquement ; tu peux observer Kandora sans commandes directionnelles."
		"exit_car":
			driving = false
			player.visible = true
			player.position += Vector3(1.8,0,0)
			return "Tu as garé la voiture et tu es descendu."
		"grocery":
			economy_action_requested.emit("grocery",5000)
			return "ÉPICERIE DU CENTRE — Panier de provisions : 5 k. Le montant sera prélevé uniquement sur ton compte personnel."
		_:
			return "Explore Kandora à pied. Approche-toi du café, de l'épicerie ou du concessionnaire pour interagir."

func confirm_purchase(action_id: String, success: bool, balance: int) -> void:
	personal_cash = balance
	if action_id == "used_car" and success:
		car_owned = true
		car.visible = true

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = pos
	node.material_override = _mat(color)
	add_child(node)

func _box_child(parent: Node3D,label: String,pos: Vector3,size: Vector3,color: Color) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = pos
	node.material_override = _mat(color)
	parent.add_child(node)

func _cylinder(pos: Vector3,radius: float,height: float,color: Color) -> void:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	node.mesh = mesh
	node.position = pos
	node.material_override = _mat(color)
	add_child(node)

func _mat(color: Color) -> StandardMaterial3D:
	var key := color.to_html(true)
	if material_cache.has(key):
		return material_cache[key] as StandardMaterial3D
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.62
	m.metallic = 0.035
	material_cache[key] = m
	return m
