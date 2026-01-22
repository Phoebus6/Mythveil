extends Area2D

var level = 1
var speed = 200.0
var damage = 5
var knockback_amount = 100
var attack_size = 1.0
var attack_speed = 4.0
var count = 1

var player_ref = null
var is_attacking = false
var current_target_index = 0
var targets = []
var hit_enemies = []

var spr_jav_reg = preload("res://Textures/Items/Weapons/javelin_3_new.png")
var spr_jav_atk = preload("res://Textures/Items/Weapons/javelin_3_new_attack.png")

@onready var sprite = $Sprite2D
@onready var collision = $CollisionShape2D
@onready var attackTimer = $AttackTimer
@onready var snd_attack = $snd_attack

# Orbit variables
var orbit_angle = 0.0
var orbit_radius = 60.0  # Fixed orbit radius
var orbit_speed = 2.0

func _ready():
	add_to_group("attack")
	collision.disabled = true
	sprite.texture = spr_jav_reg
	
	update_stats()
	
	# Start timers
	attackTimer.wait_time = attack_speed
	attackTimer.timeout.connect(_on_attack_timer_timeout)
	attackTimer.start()
	

func update_stats():
	match level:
		1:
			speed = 200.0
			damage = 5
			knockback_amount = 100
			count = 1
			attack_size = 1.0
			attack_speed = 4.0
	
	scale = Vector2.ONE * attack_size
	if attackTimer:
		attackTimer.wait_time = attack_speed

func _physics_process(delta):
	if not is_instance_valid(player_ref):
		return
	
	if is_attacking and targets.size() > 0:
		# Move toward current target
		var target_pos = targets[current_target_index]
		var direction = global_position.direction_to(target_pos)
		global_position += direction * speed * delta
		rotation = direction.angle() + deg_to_rad(135)
		
		# Check if reached target (increased detection radius)
		if global_position.distance_to(target_pos) < 50:
			next_target()
	else:
		# Orbit around player
		orbit_angle += orbit_speed * delta
		var orbit_pos = player_ref.global_position + Vector2(
			cos(orbit_angle) * orbit_radius,
			sin(orbit_angle) * orbit_radius
		)
		global_position = orbit_pos
		rotation = global_position.direction_to(player_ref.global_position).angle() + deg_to_rad(135)

func start_attack():
	if not is_instance_valid(player_ref):
		return
		
	hit_enemies.clear()
	
	# Gather targets
	targets.clear()
	for i in range(count):
		var target = player_ref.get_random_target()
		if target != Vector2.UP:
			targets.append(target)
	
	if targets.size() > 0:
		print("Javelin attacking with ", targets.size(), " targets")
		is_attacking = true
		current_target_index = 0
		collision.disabled = false
		sprite.texture = spr_jav_atk
		if snd_attack:
			snd_attack.play()
		
	else:
		print("Javelin: No enemies to attack")
		attackTimer.start()

func next_target():
	current_target_index += 1
	if current_target_index >= targets.size():
		# Finished all targets
		end_attack()
	else:
		# Continue to next target
		print("Moving to target ", current_target_index + 1, "/", targets.size())
		if snd_attack:
			snd_attack.play()

func end_attack():
	print("Javelin attack finished, returning to orbit")
	is_attacking = false
	targets.clear()
	current_target_index = 0
	collision.disabled = true
	sprite.texture = spr_jav_reg
	attackTimer.start()



func can_hit_enemy(enemy_id) -> bool:
	return not hit_enemies.has(enemy_id)

func enemy_hit(charge := 1, enemy_id = null):
	if enemy_id != null:
		hit_enemies.append(enemy_id)

func _on_attack_timer_timeout():
	print("Attack timer fired!")
	start_attack()
