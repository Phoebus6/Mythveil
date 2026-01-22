extends Area2D

var level = 1
var damage = 10
var knockback_amount = 0
var attack_size = 1.0
var lifetime = 0.4
var attack_range = 30.0

var player_ref = null
var target_enemy = null
var offset_angle = 0.0
var locked_angle = 0.0
var is_setup = false
var hit_enemies = []

@onready var sprite = $Sprite2D
@onready var collision = $CollisionShape2D
@onready var lifetime_timer = $LifetimeTimer

func _ready():
	add_to_group("attack")
	collision.disabled = false
	visible = false
	update_stats()
	
	lifetime_timer.wait_time = lifetime
	lifetime_timer.one_shot = true
	lifetime_timer.timeout.connect(_on_lifetime_end)
	lifetime_timer.start()

func update_stats():
	match level:
		1:
			damage = 10
			knockback_amount = 0
			attack_size = 1.0
			lifetime = 0.4
	
	scale = Vector2.ONE * attack_size

func setup_spear(enemy, angle_offset: float):
	target_enemy = enemy
	offset_angle = angle_offset
	
	# Calculate locked angle now that we have all info
	if is_instance_valid(enemy) and is_instance_valid(player_ref):
		var direction = player_ref.global_position.direction_to(enemy.global_position)
		locked_angle = direction.angle() + angle_offset
		is_setup = true

func _physics_process(delta):
	if not is_instance_valid(player_ref):
		queue_free()
		return
	
	# If not setup yet (shouldn't happen but safety check)
	if not is_setup and is_instance_valid(target_enemy):
		var direction = player_ref.global_position.direction_to(target_enemy.global_position)
		locked_angle = direction.angle() + offset_angle
		is_setup = true
	
	# Position based on locked angle
	if is_setup:
		visible = true
		global_position = player_ref.global_position + Vector2(
			cos(locked_angle) * attack_range,
			sin(locked_angle) * attack_range
		)
		rotation = locked_angle

func can_hit_enemy(enemy_id) -> bool:
	return not hit_enemies.has(enemy_id)

func enemy_hit(charge := 1, enemy_id = null):
	if enemy_id != null:
		hit_enemies.append(enemy_id)

func _on_lifetime_end():
	queue_free()
