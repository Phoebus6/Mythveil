extends Area2D

var level = 1
var damage = 5
var knockback_amount = 0
var attack_size = 1.0
var duration = 1.0
var hit_reset_interval = 0.5
var slow_amount = 0.4 # 30% Slow
var slow_duration = 2.0 # Lasts 1 second (refreshed constantly while inside)

var player_ref = null
var locked_direction = Vector2.RIGHT
var hit_enemies = []

@onready var sprite = $Sprite2D
@onready var collision = $CollisionPolygon2D # Make sure this matches your node name
@onready var duration_timer = $DurationTimer
@onready var hit_reset_timer = $HitResetTimer

func _ready():
	add_to_group("attack")
	# Ensure collision is on at start
	collision.call_deferred("set", "disabled", false)
	update_stats()
	
	duration_timer.wait_time = duration
	duration_timer.one_shot = true
	duration_timer.timeout.connect(_on_duration_end)
	duration_timer.start()
	
	hit_reset_timer.wait_time = hit_reset_interval
	hit_reset_timer.one_shot = false
	hit_reset_timer.timeout.connect(_on_hit_reset)
	hit_reset_timer.start()

func update_stats():
	match level:
		1:
			damage = 5
			knockback_amount = 0
			attack_size = 1.0
			duration = 1.0
	
	scale = Vector2.ONE * attack_size

func setup_breath(direction: Vector2):
	# Safety check: if direction is zero (player standing still), default to Right
	if direction == Vector2.ZERO:
		locked_direction = Vector2.RIGHT
	else:
		locked_direction = direction
	
	rotation = locked_direction.angle()

func _physics_process(delta):
	if not is_instance_valid(player_ref):
		queue_free()
		return
	
	# Follow player position, but KEEP locked rotation
	# The offset (* 30) ensures it doesn't spawn inside the player sprite
	global_position = player_ref.global_position + (locked_direction * 5)

func can_hit_enemy(enemy_id) -> bool:
	return not hit_enemies.has(enemy_id)

func enemy_hit(charge := 1, enemy_id = null):
	if enemy_id != null:
		hit_enemies.append(enemy_id)

func _on_hit_reset():
	# 1. Clear the memory of who we hit
	hit_enemies.clear()
	
	# 2. THE FIX: Blink the collision off and on.
	# This forces enemies already inside to trigger 'area_entered' again.
	collision.disabled = true
	
	# Wait for 1 physics frame to let the engine process the "disable"
	await get_tree().physics_frame
	
	# Turn it back on (if we haven't been destroyed yet)
	if is_instance_valid(collision):
		collision.disabled = false

func _on_duration_end():
	queue_free()
