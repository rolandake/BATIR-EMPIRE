extends RefCounted
class_name HumanoidAssetLoader
## Optional GLB scene loader. Returns null when no approved rigged asset is installed,
## allowing callers to retain their existing procedural fallback without changing gameplay.

static func instantiate_character(asset_path: String, character_name: String, position: Vector3, scale_factor: float = 1.0) -> Node3D:
	if asset_path.is_empty() or not ResourceLoader.exists(asset_path):
		return null
	var packed := load(asset_path) as PackedScene
	if packed == null:
		push_warning("Humanoid asset is not an importable PackedScene: %s" % asset_path)
		return null
	var instance := packed.instantiate()
	if not instance is Node3D:
		push_warning("Humanoid asset root must inherit Node3D: %s" % asset_path)
		instance.queue_free()
		return null
	var actor := instance as Node3D
	actor.name = character_name
	actor.position = position
	actor.scale = Vector3.ONE * scale_factor
	if actor.find_children("*", "AnimationPlayer", true, false).is_empty():
		push_warning("Humanoid asset has no AnimationPlayer; procedural animation fallback will be used: %s" % asset_path)
	return actor
