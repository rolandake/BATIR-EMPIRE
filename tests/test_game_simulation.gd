extends SceneTree

func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var simulation_script = load("res://scripts/game_simulation.gd")
	assert(simulation_script != null, "GameSimulation script must load")
	var simulation = simulation_script.new()
	root.add_child(simulation)
	simulation.set_process(false)

	simulation.start_new_game(1)
	simulation.tick(120.0)
	assert(simulation.current_day == 1, "A half-day must not advance the calendar")
	simulation.tick(120.0)
	assert(simulation.current_day == 2, "A complete simulated day must advance the calendar")

	simulation.set_speed(2.0)
	simulation.tick(120.0)
	assert(simulation.current_day == 3, "2x speed must advance one day in half the real time")

	simulation.set_paused(true)
	simulation.tick(600.0)
	assert(simulation.current_day == 3, "Paused simulation must not advance")
	simulation.set_paused(false)

	var saved_state: Dictionary = simulation.export_state()
	var restored = simulation_script.new()
	root.add_child(restored)
	restored.set_process(false)
	restored.restore_state(saved_state)
	assert(restored.current_day == simulation.current_day, "Save restore must preserve the day")
	assert(is_equal_approx(restored.elapsed_in_day, simulation.elapsed_in_day), "Save restore must preserve time within the day")
	assert(is_equal_approx(restored.speed, simulation.speed), "Save restore must preserve the selected speed")

	print("GAME_SIMULATION_TESTS: PASS")
	quit(0)
