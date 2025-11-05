extends Node3D

@export var target: Node3D          # previous letter to follow
@export var heart: Node3D           # drag the heart node here
@export var next_letter: Node3D     # the letter after this one (optional)

@export var follow_distance := 2    # index into the history buffer
@export var speed: float = 10.0
@export var disappear_distance: float = 2.0
@export var history_length := 12    # higher = smoother trail
@export var face_target := false    # set true if you want gentle yaw facing
@export var yaw_lerp := 8.0         # higher = snappier yaw

var history: Array[Vector3] = []

func _ready():
	var area := get_node_or_null("Area3D")
	if area:
		area.area_entered.connect(_on_collision)
		area.body_entered.connect(_on_collision)
	_loop_anim("TextAction")

func _process(delta: float) -> void:
	if not target:
		return

	# Record target position history (front of list = newest)
	history.insert(0, target.global_position)
	if history.size() > history_length:
		history.pop_back()

	# Follow an earlier position for snake delay
	if history.size() > follow_distance:
		var follow_pos: Vector3 = history[follow_distance - 1]
		var step := speed * delta
		global_position = global_position.move_toward(follow_pos, step)

		# Optional: face via yaw only (no forward vectors used)
		if face_target:
			var to := follow_pos - global_position
			var yaw := atan2(to.x, to.z)        # XZ-plane angle
			var cur := rotation.y
			rotation.y = lerp_angle(cur, yaw, clamp(yaw_lerp * delta, 0.0, 1.0))

	# Distance check to heart (absorb)
	if heart and global_position.distance_to(heart.global_position) < disappear_distance:
		_disappear_next_letter()

func _on_collision(body: Node) -> void:
	if body.is_in_group("heart"):
		_disappear_next_letter()

func _disappear_next_letter() -> void:
	if next_letter and is_instance_valid(next_letter):
		next_letter.queue_free()
	queue_free()  # remove self too; delete this line if you want this letter to stay

# --- Helpers ---
func _loop_anim(name: String) -> void:
	var ap := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if ap and ap.has_animation(name):
		ap.play(name)
		ap.animation_finished.connect(func(n):
			if n == name: ap.play(name))
	# also try direct children
	for c in get_children():
		var cap := c.get_node_or_null("AnimationPlayer") as AnimationPlayer
		if cap and cap.has_animation(name):
			cap.play(name)
			cap.animation_finished.connect(func(n):
				if n == name: cap.play(name))

# for convenience if you wire targets in code
func set_target(t: Node3D) -> void:
	target = t
