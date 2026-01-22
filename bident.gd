extends Area2D

var level = 1
var damage = 15
var knockback_amount = 200
var attack_size = 1.0
var attack_duration = 0.3
var windup_time = 0.15

var player_ref = null
var hit_enemies = []
var is_winding_up = true
var locked_direction = Vector2.RIGHT

@onready var sprite = $Sprite2D
@onready var collision = $CollisionShape2D
@onready var duration_timer = $DurationTimer
@onready var windup_timer = $WindupTimer

func _ready():
	add_to_group("attack")
	collision.disabled = true  # Disabled during windup
	sprite.visible = false  # INVISIBLE during windup
	update_stats()
	
	# Start windup
	windup_timer.wait_time = windup_time
	windup_timer.one_shot = true
	windup_timer.timeout.connect(_on_windup_end)
	windup_timer.start()


func update_stats():
	match level:
		1:
			damage = 15
			knockback_amount = 200
			attack_size = 1.0
			attack_duration = 0.3
	
	scale = Vector2.ONE * attack_size

func _physics_process(delta):
	if not is_instance_valid(player_ref):
		queue_free()
		return
	
	# Always stay at player position
	global_position = player_ref.global_position
	
	# During windup, keep updating direction (doesn't rotate yet)
	if is_winding_up:
		if player_ref.last_movement != Vector2.ZERO:
			locked_direction = player_ref.last_movement
	# After windup, rotation is locked

func _on_windup_end():
	is_winding_up = false
	rotation = locked_direction.angle()
	collision.disabled = false
	sprite.visible = true  # NOW VISIBLE

	# Start attack duration timer
	duration_timer.wait_time = attack_duration
	duration_timer.one_shot = true
	duration_timer.timeout.connect(_on_duration_end)	
	duration_timer.start()

func can_hit_enemy(enemy_id) -> bool:
	return not hit_enemies.has(enemy_id)

func enemy_hit(charge := 1, enemy_id = null):
	if enemy_id != null:
		hit_enemies.append(enemy_id)

func _on_duration_end():
	queue_free()
