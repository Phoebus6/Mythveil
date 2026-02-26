extends Area2D

@export var gold_value = 1
var target = null
var speed = -1 # Start static

func _physics_process(delta):
	if target:
		global_position = global_position.move_toward(target.global_position, speed)
		speed += 3.0 * delta # Accelerate towards player

func collect():
	return gold_value

func _on_area_entered(area):
	if area.name == "GrabArea": # Or whatever your magnet is called
		target = area.get_parent()
