extends Node

signal clock_changed(day: int, hour: int, minute: int)
signal day_advanced(day: int)
signal pause_changed(is_paused: bool)
signal speed_changed(speed: float)

const DAY_DURATION_SECONDS := 240.0
const START_MINUTES := 7 * 60
const ALLOWED_SPEEDS := [1.0, 2.0, 4.0]

var current_day := 1
var elapsed_in_day := 0.0
var speed := 1.0
var is_paused := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_emit_clock()


func _process(delta: float) -> void:
	tick(delta)


func tick(real_delta: float) -> void:
	if is_paused or real_delta <= 0.0:
		return
	elapsed_in_day += real_delta * speed
	while elapsed_in_day >= DAY_DURATION_SECONDS:
		elapsed_in_day -= DAY_DURATION_SECONDS
		current_day += 1
		day_advanced.emit(current_day)
	_emit_clock()


func start_new_game(day: int = 1) -> void:
	_set_tree_paused(false)
	current_day = maxi(day, 1)
	elapsed_in_day = 0.0
	speed = 1.0
	is_paused = false
	pause_changed.emit(false)
	speed_changed.emit(speed)
	_emit_clock()


func restore_state(state: Dictionary) -> void:
	_set_tree_paused(false)
	current_day = maxi(int(state.get("day", 1)), 1)
	elapsed_in_day = clampf(float(state.get("elapsed_in_day", 0.0)), 0.0, DAY_DURATION_SECONDS - 0.001)
	speed = _validated_speed(float(state.get("speed", 1.0)))
	is_paused = false
	pause_changed.emit(false)
	speed_changed.emit(speed)
	_emit_clock()


func export_state() -> Dictionary:
	return {
		"day": current_day,
		"elapsed_in_day": elapsed_in_day,
		"speed": speed
	}


func set_paused(value: bool) -> void:
	if is_paused == value:
		return
	is_paused = value
	_set_tree_paused(value)
	pause_changed.emit(is_paused)


func toggle_pause() -> void:
	set_paused(not is_paused)


func set_speed(value: float) -> void:
	speed = _validated_speed(value)
	speed_changed.emit(speed)


func get_clock_text() -> String:
	var total_minutes := START_MINUTES + int(floor(elapsed_in_day / DAY_DURATION_SECONDS * 1440.0))
	total_minutes = posmod(total_minutes, 1440)
	return "JOUR %d • %02d:%02d" % [current_day, int(total_minutes / 60), total_minutes % 60]


func _validated_speed(value: float) -> float:
	for allowed in ALLOWED_SPEEDS:
		if is_equal_approx(value, float(allowed)):
			return float(allowed)
	return 1.0


func _set_tree_paused(value: bool) -> void:
	var tree := get_tree()
	if tree != null:
		tree.paused = value


func _emit_clock() -> void:
	var total_minutes := START_MINUTES + int(floor(elapsed_in_day / DAY_DURATION_SECONDS * 1440.0))
	total_minutes = posmod(total_minutes, 1440)
	clock_changed.emit(current_day, int(total_minutes / 60), total_minutes % 60)
