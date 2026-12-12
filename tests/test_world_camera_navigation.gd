extends SceneTree

func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var world_paths := [
		"res://scripts/office_world.gd",
		"res://scripts/city_world.gd",
		"res://scripts/site_world.gd"
	]
	for path in world_paths:
		var world_script = load(path)
		assert(world_script != null, "World script must load: " + path)
		var world = world_script.new()
		assert(world.get_camera_mode_label() == "CAMÉRA : SUIVI", "World must start in follow camera: " + path)
		assert(world.toggle_camera_mode() == "CAMÉRA : CINÉMATIQUE", "World must switch to cinematic camera: " + path)
		assert(world.toggle_camera_mode() == "CAMÉRA : SUIVI", "World must switch back to follow camera: " + path)
		world.free()

	var city_script = load("res://scripts/city_world.gd")
	var city = city_script.new()
	var director := Node3D.new()
	city.set("player", director)
	director.position = Vector3(-3.0, 0.0, -11.0)
	city.set("auto_route_targets", [Vector3(-9.0, 0.0, -11.0)])
	city.set("auto_route_index", 0)
	city.set("auto_route_pause", 0.0)
	var detour: Vector3 = city.call("_auto_city_direction", 0.016)
	assert(detour.length() > 0.5, "City navigation must find a detour when a building blocks the direct route")
	assert(not bool(city.call("_is_city_obstacle", director.position + detour * 0.95, false)), "Chosen city detour must not step into a building")
	director.position = Vector3(0.0, 0.0, 3.0)
	city.set("pending_city_interaction", {"kind":"coffee", "position":Vector3(-3.0, 0.0, -11.0), "npc_name":""})
	var city_action_direction: Vector3 = city.call("_pending_city_interaction_direction")
	assert(city_action_direction.length() > 0.5, "City destination selection must produce autonomous movement")

	director.free()
	city.free()

	var site_script = load("res://scripts/site_world.gd")
	var site = site_script.new()
	var site_director := Node3D.new()
	site.set("player", site_director)
	site_director.position = Vector3.ZERO
	site.set("pending_interaction", {"kind":"machine", "position":Vector3(3.0, 0.0, 0.0)})
	var site_action_direction: Vector3 = site.call("_pending_action_direction")
	assert(site_action_direction.x > 0.9, "Worksite interaction must walk toward the selected machine")
	site_director.free()
	site.free()

	print("WORLD_CAMERA_NAVIGATION_TESTS: PASS")
	quit(0)
