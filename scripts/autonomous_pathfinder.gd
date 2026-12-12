extends RefCounted
## Grid-based global path planner for procedural worlds whose geometry is generated at runtime.
## It samples BoxMesh obstacles into an AStarGrid2D map; it does not require a baked NavigationMesh.

var grid: AStarGrid2D
var bounds := Rect2()
var cell_size := 0.5
var padding := 0.35

func rebuild(world_root: Node3D, world_bounds: Rect2, requested_cell_size: float = 0.5) -> void:
	bounds = world_bounds
	cell_size = maxf(requested_cell_size, 0.2)
	grid = AStarGrid2D.new()
	var dimensions := Vector2i(
		maxi(2, ceili(bounds.size.x / cell_size)),
		maxi(2, ceili(bounds.size.y / cell_size))
	)
	grid.region = Rect2i(Vector2i.ZERO, dimensions)
	grid.cell_size = Vector2(cell_size, cell_size)
	grid.offset = bounds.position + Vector2(cell_size * 0.5, cell_size * 0.5)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	if world_root != null:
		_mark_obstacles_recursive(world_root)

func _mark_obstacles_recursive(parent: Node) -> void:
	for child in parent.get_children():
		if bool(child.get_meta("navigation_dynamic", false)) or _is_character_root(child):
			continue
		if child is MeshInstance3D:
			_mark_mesh_obstacle(child as MeshInstance3D)
		_mark_obstacles_recursive(child)

func _is_character_root(node: Node) -> bool:
	if not (node is Node3D):
		return false
	var actor_names := [
		"Dirigeant", "Maçon", "Manœuvre", "Chef de chantier",
		"Conducteur d'engin", "Réceptionniste", "Client en attente"
	]
	return actor_names.has(node.name)

func _mark_mesh_obstacle(instance: MeshInstance3D) -> void:
	if grid == null or not (instance.mesh is BoxMesh):
		return
	var box := instance.mesh as BoxMesh
	var scale := instance.global_transform.basis.get_scale().abs()
	var half_x := box.size.x * scale.x * 0.5
	var half_z := box.size.z * scale.z * 0.5
	var center := instance.global_position
	var bottom := center.y - box.size.y * scale.y * 0.5
	var top := center.y + box.size.y * scale.y * 0.5
	# Ignore ground slabs and overhead beams that do not intersect a walking body.
	if top <= 0.18 or bottom >= 1.75 or half_x < 0.035 or half_z < 0.035:
		return
	var min_cell := _world_to_cell(Vector2(center.x - half_x - padding, center.z - half_z - padding))
	var max_cell := _world_to_cell(Vector2(center.x + half_x + padding, center.z + half_z + padding))
	for x in range(mini(min_cell.x, max_cell.x), maxi(min_cell.x, max_cell.x) + 1):
		for y in range(mini(min_cell.y, max_cell.y), maxi(min_cell.y, max_cell.y) + 1):
			var id := Vector2i(x, y)
			if grid.is_in_boundsv(id):
				var point := _cell_to_world(id)
				if absf(point.x - center.x) <= half_x + padding and absf(point.y - center.z) <= half_z + padding:
					grid.set_point_solid(id, true)

func _world_to_cell(world_xz: Vector2) -> Vector2i:
	return Vector2i(
		floori((world_xz.x - bounds.position.x) / cell_size),
		floori((world_xz.y - bounds.position.y) / cell_size)
	)

func _cell_to_world(id: Vector2i) -> Vector2:
	return bounds.position + Vector2((float(id.x) + 0.5) * cell_size, (float(id.y) + 0.5) * cell_size)

func _nearest_open_cell(origin: Vector2i, search_radius: int = 4) -> Vector2i:
	if grid.is_in_boundsv(origin) and not grid.is_point_solid(origin):
		return origin
	var best := Vector2i(-1, -1)
	var best_distance := 999999
	for radius in range(1, search_radius + 1):
		for x in range(-radius, radius + 1):
			for y in range(-radius, radius + 1):
				if absi(x) != radius and absi(y) != radius:
					continue
				var candidate := origin + Vector2i(x, y)
				if not grid.is_in_boundsv(candidate) or grid.is_point_solid(candidate):
					continue
				var distance := x * x + y * y
				if distance < best_distance:
					best = candidate
					best_distance = distance
		if best.x >= 0:
			return best
	return best

func find_path(from_position: Vector3, to_position: Vector3) -> Array[Vector3]:
	var result: Array[Vector3] = []
	if grid == null:
		return result
	var start := _nearest_open_cell(_world_to_cell(Vector2(from_position.x, from_position.z)))
	var finish := _nearest_open_cell(_world_to_cell(Vector2(to_position.x, to_position.z)))
	if start.x < 0 or finish.x < 0:
		return result
	var ids: Array[Vector2i] = grid.get_id_path(start, finish)
	for id in ids:
		var point := _cell_to_world(id)
		result.append(Vector3(point.x, from_position.y, point.y))
	if result.is_empty() and start == finish:
		result.append(Vector3(to_position.x, from_position.y, to_position.z))
	return result
