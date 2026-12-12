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
	director.free()
	city.free()

	print("WORLD_CAMERA_NAVIGATION_TESTS: PASS")
	quit(0)
