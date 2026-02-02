extends Area2D

var damage = 20.0

@onready var collision = $CollisionShape2D

func _ready():
	# 1. Wait 1 frame to let physics register overlapping bodies
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	# 2. Find everyone inside
	var enemies = get_overlapping_bodies()
	for body in enemies:
		if body.is_in_group("enemy") or body.is_in_group("enemies"):
			if body.has_method("take_damage"):
				body.take_damage(damage)
	
	# 4. Cleanup
	queue_free()
