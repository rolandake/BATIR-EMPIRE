extends SceneTree

const Pathfinder = preload("res://scripts/autonomous_pathfinder.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var floor_mesh := MeshInstance3D.new()
	var floor := BoxMesh.new()
	floor.size = Vector3(12.0, 0.2, 12.0)
	floor_mesh.mesh = floor
	floor_mesh.position = Vector3(0.0, -0.12, 0.0)
	world.add_child(floor_mesh)
	var wall := MeshInstance3D.new()
	var wall_mesh := BoxMesh.new()
	wall_mesh.size = Vector3(0.8, 2.2, 8.0)
	wall.mesh = wall_mesh
	wall.position = Vector3(0.0, 1.1, 0.0)
	world.add_child(wall)

	var planner = Pathfinder.new()
	planner.rebuild(world, Rect2(Vector2(-6.0, -6.0), Vector2(12.0, 12.0)), 0.25)
	var path: Array[Vector3] = planner.find_path(Vector3(-4.0, 0.0, 0.0), Vector3(4.0, 0.0, 0.0))
	assert(path.size() > 2, "A route around a wall should contain intermediate waypoints")
	var crossed_wall := false
	for point in path:
		if absf(point.x) < 0.8 and absf(point.z) < 4.0:
			crossed_wall = true
	assert(not crossed_wall, "The planned path must not cross the blocking wall")
	assert(path[0].distance_to(Vector3(-4.0, 0.0, 0.0)) < 0.6, "Path should begin near the start")
	assert(path[-1].distance_to(Vector3(4.0, 0.0, 0.0)) < 0.6, "Path should end near the destination")
	world.free()
	print("AUTONOMOUS_PATHFINDER_TESTS: PASS")
	quit(0)
