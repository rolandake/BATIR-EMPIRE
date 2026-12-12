extends SceneTree

const Driver = preload("res://scripts/character_animation_driver.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var actor := Node3D.new()
	root.add_child(actor)
	var player := AnimationPlayer.new()
	actor.add_child(player)

	var library := AnimationLibrary.new()
	for clip_name in ["Idle", "Walk_Cycle", "Conversation"]:
		var animation := Animation.new()
		animation.length = 1.0
		library.add_animation(clip_name, animation)
	player.add_animation_library("", library)

	assert(Driver.play(actor, "idle"), "Idle clip should resolve.")
	assert(player.is_playing(), "Idle clip should start playback.")
	assert(Driver.play(actor, "walk"), "Walk_Cycle alias should resolve.")
	assert(player.current_animation.ends_with("Walk_Cycle"), "Walk clip should be active.")
	assert(Driver.play(actor, "talk"), "Conversation alias should resolve.")
	assert(player.current_animation.ends_with("Conversation"), "Talk clip should be active.")
	assert(not Driver.play(actor, "unknown"), "Unknown semantic states must safely fall back.")

	var procedural_actor := Node3D.new()
	root.add_child(procedural_actor)
	assert(not Driver.play(procedural_actor, "idle"), "Actors without AnimationPlayer must use procedural fallback.")

	print("CHARACTER_ANIMATION_DRIVER_TESTS: PASS")
	quit(0)
