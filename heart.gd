#extends CharacterBody3D

@export var speed = 30

func _physics_process(delta):
	# Get the camera's forward and right vectors.
	var cam = get_viewport().get_camera_3d()
	var forward_vector = -cam.global_transform.basis.z
	var right_vector = cam.global_transform.basis.x
	
	# Get the input direction and flatten it on the XZ plane.
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	
	# Calculate the movement direction relative to the camera.
	var direction = (forward_vector * input_dir.y + right_vector * input_dir.x).normalized()
	
	# Set the velocity. The y-component is kept at 0 since there is no jumping or gravity.
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
	# Print the velocity to the Output panel for debugging
		print("Velocity: ", velocity)
	
	move_and_slide()
