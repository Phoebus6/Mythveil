extends Node2D

func set_values(value: float, is_crit: bool = false, is_heal: bool = false):
	$Label.text = str(int(value))
	
	if is_heal:
		$Label.modulate = Color(0, 1, 0) # Green
		$Label.text = "+" + $Label.text
		scale *= 1.2
	elif is_crit:
		$Label.modulate = Color(1, 1, 0) # Yellow
		scale *= 1.5
	else:
		$Label.modulate = Color(1, 1, 1) # White
		
	# Simple Tween animation
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "position:y", position.y - 50, 0.5).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, 0.5).set_ease(Tween.EASE_IN).set_delay(0.2)
	tween.chain().tween_callback(queue_free)
