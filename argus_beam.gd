extends Area2D

var level = 1
var damage = 5
var speed = 600.0
var max_distance = 600.0

# This is the variable argus_eye.gd was looking for!
var target_position = Vector2.ZERO 

var direction = Vector2.ZERO
var distance_traveled = 0.0
var hit_enemies = []

func _ready():
	add_to_group("attack")
	# Calculate direction once on spawn
	direction = global_position.direction_to(target_position)
	rotation = direction.angle()

func _physics_process(delta):
	var movement = direction * speed * delta
	position += movement
	distance_traveled += movement.length()
	
	if distance_traveled >= max_distance:
		queue_free()

func can_hit_enemy(enemy_id) -> bool:
	return not hit_enemies.has(enemy_id)

func enemy_hit(_charge := 1, enemy_id = null):
	if enemy_id != null:
		hit_enemies.append(enemy_id)
		queue_free()
