extends RefCounted
class_name CharacterAnimationDriver
## Adapts imported humanoid AnimationPlayer clips to the game's semantic animation states.
## Procedural characters remain supported: play() returns false when no compatible rig is present.

const CLIP_ALIASES := {
	"idle": ["idle", "standingidle", "breathingidle", "idleloop"],
	"walk": ["walk", "walking", "walkcycle"],
	"run": ["run", "running", "runcycle"],
	"sit": ["sit", "sitting", "seated", "sittingidle"],
	"work": ["work", "working", "typing", "writing", "computerwork"],
	"talk": ["talk", "talking", "conversation", "talkinggesture"]
}


static func play(actor: Node3D, state: String) -> bool:
	if actor == null or not CLIP_ALIASES.has(state):
		return false

	var players := actor.find_children("*", "AnimationPlayer", true, false)
	if players.is_empty():
		return false

	var player := players[0] as AnimationPlayer
	if player == null:
		return false

	var clip_name := _resolve_clip(player, state)
	if clip_name.is_empty():
		return false

	var previous_state := str(actor.get_meta("rigged_animation_state", ""))
	if previous_state != state or player.current_animation != clip_name or not player.is_playing():
		player.play(clip_name)
		actor.set_meta("rigged_animation_state", state)
	return true


static func _resolve_clip(player: AnimationPlayer, state: String) -> String:
	var aliases: Array = CLIP_ALIASES.get(state, [])
	for animation_name in player.get_animation_list():
		var normalized := str(animation_name).to_lower().replace("_", "").replace("-", "").replace(" ", "").replace(".", "")
		for alias in aliases:
			if normalized == str(alias):
				return str(animation_name)
	for animation_name in player.get_animation_list():
		var normalized := str(animation_name).to_lower().replace("_", "").replace("-", "").replace(" ", "").replace(".", "")
		for alias in aliases:
			if normalized.ends_with(str(alias)) or normalized.begins_with(str(alias)):
				return str(animation_name)
	return ""
