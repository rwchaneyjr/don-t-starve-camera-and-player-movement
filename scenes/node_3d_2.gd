# LetterFollower.gd
extends Node3D

@export var target: Node3D          # previous letter to follow
@export var heart: Node3D           # drag the heart here (optional)
@export var next_letter: Node3D     # the letter after this one (optional)

@export var follow_distance := 2    # index into history buffer
@export var speed: float = 10.0
@export var disappear_distance: float = 2.0
@export var history_length := 12
@export var animation_name := "TextAction"
@export var random_start := true
@export var face_target := false    # set true if you want gentle yaw only
@export var yaw_lerp := 8.0

var history: Array[Vector3] = []

func _ready():
	# connect collisions if there is an Area3D child
	var area := get_node_or_null("Area3D")
	if area:
		area.area_entered.connect(_on_collision)
		area.body_entered.connect(_on_collision)
	_loop_anim(animation_name)

func _process(delta: float) -> void:
	if not target:
		return

	# record target trail
	history.insert(0, target.global_position)
	if history.size() > history_length:
		history.pop_back()

	# follow older positions (snake delay)
	if history.size() > follow_distance:
		var follow_pos := history[follow_distance - 1]
		global_position = global_position.move_toward(follow_pos, speed * delta)

		if face_target:
			var to := follow_pos - global_position
			var yaw := atan2(to.x, to.z)   # yaw only; no forward vectors used
			rotation.y = lerp_angle(rotation.y, yaw, clamp(yaw_lerp * delta, 0.0, 1.0))

	# absorb on distance
	if heart and global_position.distance_to(heart.global_position) < disappear_distance:
		_disappear_next_letter()

func _on_collision(body: Node) -> void:
	if body.is_in_group("heart"):
		_disappear_next_letter()

func _disappear_next_letter():
	if next_letter and is_instance_valid(next_letter):
		next_letter.queue_free()
	queue_free()  # remove this letter too; delete this line if you want it to stay

# animation helper
func _loop_anim(name: String) -> void:
	var ap := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if not ap or not ap.has_animation(name):
		return
	if random_start:
		var len := ap.get_animation(name).length
		ap.seek(randf_range(0.0, len), true)
	ap.play(name)
	ap.animation_finished.connect(func(n):
		if n == name:
			ap.play(name))

func set_target(t: Node3D) -> void:
	target = t
