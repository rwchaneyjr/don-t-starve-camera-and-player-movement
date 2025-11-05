extends AnimationPlayer


@export var animation_name: String = "TextAction"  # set in Inspector to match each letter
@export var random_start: bool = true              # optional: start at a random time offset

func _ready():
	# Find the AnimationPlayer in this node or its children
	var anim_player: AnimationPlayer = get_node_or_null("AnimationPlayer")
	if anim_player and anim_player.has_animation(animation_name):
		# Optional random offset for variation between letters
		if random_start:
			var length = anim_player.get_animation(animation_name).length
			anim_player.seek(randf_range(0.0, length), true)

		anim_player.play(animation_name)
		# Loop forever
		anim_player.animation_finished.connect(func(anim_name):
			if anim_name == animation_name:
				anim_player.play(animation_name))
