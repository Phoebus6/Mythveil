extends Area2D

var level = 1
var damage = 10
var knockback_amount = 150
var speed = 400.0
var max_distance = 500.0

var target_position = Vector2.ZERO
var direction = Vector2.ZERO
var distance_traveled = 0.0
var hit_enemies = []

@onready var sprite = $Sprite2D
@onready var collision = $CollisionShape2D

var initialized := false

func _ready():
	add_to_group("attack")

func initialize(dir_already_set := false):
	initialized = true
	if not dir_already_set:
		direction = global_position.direction_to(target_position)
	rotation = direction.angle()


func _physics_process(delta):
	
	if not initialized:
		return
	
	var movement = direction * speed * delta
	global_position += movement
	distance_traveled += movement.length()
	
	if distance_traveled >= max_distance:
		queue_free()



func can_hit_enemy(enemy_id) -> bool:
	return not hit_enemies.has(enemy_id)

func enemy_hit(charge := 1, enemy_id = null):
	if enemy_id != null:
		hit_enemies.append(enemy_id)
		# Ray can only hit one enemy
		queue_free()
