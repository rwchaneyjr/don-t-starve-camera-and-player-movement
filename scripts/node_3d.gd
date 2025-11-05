extends CharacterBody3D

@export var speed = 5.0
@export var jump_velocity = 4.5

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _physics_process(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Handle Jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	
	# Get the camera's forward and right vectors.
	var cam = get_viewport().get_camera_3d()
	var forward_vector = -cam.global_transform.basis.z
	var right_vector = cam.global_transform.basis.x
	
	# Get the input direction and flatten it on the XZ plane.
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	
	# Calculate the movement direction relative to the camera.
	var direction = (forward_vector * input_dir.y + right_vector * input_dir.x).normalized()
	
	# Set the horizontal velocity.
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()
