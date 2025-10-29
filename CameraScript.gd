extends Node3D

@export var player_node: Node3D
@export var follow_speed: float = 5.0
@export var rotation_speed: float = 5.0

var target_rotation_y: float = 0.0

func _ready():
	# Make sure we have a player to follow
	if player_node:
		global_position = player_node.global_position

func _process(delta):
	# Smoothly follow the player's position
	if player_node:
		global_position = lerp(global_position, player_node.global_position, follow_speed * delta)
	
	# Handle camera rotation input
	if Input.is_action_just_pressed("rotate_right"):
		target_rotation_y += deg_to_rad(90)
	if Input.is_action_just_pressed("rotate_left"):
		target_rotation_y -= deg_to_rad(90)
	
	# Smoothly rotate to the target angle
	rotation.y = lerp_angle(rotation.y, target_rotation_y, rotation_speed * delta)
