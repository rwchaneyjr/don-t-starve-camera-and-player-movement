# LetterFollowerWithAnim.gd
extends Node3D

@export var target: Node3D          # previous letter to follow
@export var heart: Node3D           # drag your Heart here (optional)
@export var next_letter: Node3D     # the next letter (optional)
@export var follow_distance := 3.4   # index into history buffer
@export var speed: float = 20
@export var disappear_distance: float = 8
@export var history_length := 12
@export var face_target := false    # yaw-only facing (no forward vectors)
@export var yaw_lerp := 8.0

# animation
@export var animation_name: String = "TextAction"
@export var random_start := true

var history: Array[Vector3] = []
var is_disappearing := false  # Prevent duplicate calls

func _ready():
	# hook collisions if there is an Area3D child
	var area := get_node_or_null("Area3D")
	if area:
		area.area_entered.connect(_on_collision)
		area.body_entered.connect(_on_collision)
	
	# START ANIMATION - find AnimationPlayer directly in THIS node
	_play_text_action_on_self()

func _process(delta: float) -> void:
	if not target or is_disappearing:
		return
	
	# record trail
	history.insert(0, target.global_position)
	if history.size() > history_length:
		history.pop_back()
	
	# follow older position (snake delay), no forward vectors
	if history.size() > follow_distance:
		var follow_pos := history[follow_distance - 1]
		global_position = global_position.move_toward(follow_pos, speed * delta)
		
		if face_target:
			var to := follow_pos - global_position
			var yaw := atan2(to.x, to.z)                # yaw from positions only
			rotation.y = lerp_angle(rotation.y, yaw, clamp(yaw_lerp * delta, 0.0, 1.0))
	
	# absorb by distance
	if heart and global_position.distance_to(heart.global_position) < disappear_distance:
		_disappear_next_letter()

func _on_collision(body: Node) -> void:
	if body.is_in_group("heartGoodCPY") and not is_disappearing:
		_disappear_next_letter()

func _disappear_next_letter():
	# Prevent multiple calls and infinite recursion
	if is_disappearing:
		return
	
	is_disappearing = true
	
	# Collect all letters in the chain first (non-recursively)
	var letters_to_remove: Array[Node3D] = []
	var current = next_letter
	var visited: Array[Node3D] = [self]  # Track visited nodes to prevent loops
	
	# Follow the chain and collect letters
	while current and is_instance_valid(current) and current not in visited:
		letters_to_remove.append(current)
		visited.append(current)
		
		# Get the next letter in chain - use get() instead of has()
		var next_in_chain = current.get("next_letter")
		if next_in_chain and next_in_chain is Node3D:
			current = next_in_chain
		else:
			break
	
	# Now remove all collected letters
	for letter in letters_to_remove:
		if is_instance_valid(letter):
			# Mark them as disappearing too if they have the property
			if "is_disappearing" in letter:
				letter.is_disappearing = true
			letter.queue_free()
	
	# Finally remove this letter
	queue_free()

# --- animation helper ---
func _play_text_action_on_self() -> void:
	# Search for AnimationPlayer in this node's children
	for child in get_children():
		if child is AnimationPlayer:
			var ap := child as AnimationPlayer
			if ap.has_animation(animation_name):
				# Random start offset if enabled
				if random_start:
					ap.seek(randf() * ap.get_animation(animation_name).length, true)
				
				ap.play(animation_name)
				
				# Loop the animation when it finishes
				ap.animation_finished.connect(
					func(anim_name):
						if anim_name == animation_name and ap.has_animation(animation_name):
							ap.play(animation_name)
				)
				return  # Found and started animation, we're done
	
	# If no AnimationPlayer found as direct child, search deeper
	_find_and_play_animation_recursive(self)

func _find_and_play_animation_recursive(node: Node) -> bool:
	for child in node.get_children():
		if child is AnimationPlayer:
			var ap := child as AnimationPlayer
			if ap.has_animation(animation_name):
				if random_start:
					ap.seek(randf() * ap.get_animation(animation_name).length, true)
				
				ap.play(animation_name)
				ap.animation_finished.connect(
					func(anim_name):
						if anim_name == animation_name and ap.has_animation(animation_name):
							ap.play(animation_name)
				)
				return true
		
		# Recursively search this child's children
		if _find_and_play_animation_recursive(child):
			return true
	
	return false
