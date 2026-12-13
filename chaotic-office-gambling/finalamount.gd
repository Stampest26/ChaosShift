extends Label

func _ready() -> void:
	# Hide initially
	modulate.a = 0.0

func slap_text(new_text: String) -> void:
	text = new_text
	
	# Recalculate pivot in case text size changed
	pivot_offset = size / 2.0
	
	# Start huge, slightly tilted, and invisible
	scale = Vector2(3.5, 3.5)
	rotation_degrees = randf_range(-8.0, 8.0)
	modulate.a = 0.0
	
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	# Run scale, fade, and rotation at the same time
	tween.set_parallel(true)
	
	# Slam down to normal size (TRANS_BOUNCE or TRANS_BACK gives impact)
	tween.tween_property(self, "scale", Vector2.ONE, 0.25)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)
		
	# Fade in quickly
	tween.tween_property(self, "modulate:a", 1.0, 0.1)
	
	# Straighten out (or leave tilted for a stamp look)
	tween.tween_property(self, "rotation_degrees", 0.0, 0.2)
