extends Area2D

var level = 1
var damage = 15.0
var knockback_amount = 200
var attack_size = 1.0
var attack_duration = 0.3
var windup_time = 0.15

# --- CRIT VARIABLES ---
var crit_chance = 0.0
var crit_damage = 0.0
# ---------------------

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
	collision.disabled = true
	sprite.visible = false
	
	# --- CRIT ROLL (ONCE PER SWING) ---
	if randf() < crit_chance:
		damage *= (2.0 + crit_damage)
		# Optional juice
		modulate = Color(2.2, 1.7, 1.7)
		scale *= 1.2
	# ---------------------------------

	update_stats()
	
	# Windup
	windup_timer.wait_time = windup_time
	windup_timer.one_shot = true
	windup_timer.timeout.connect(_on_windup_end)
	windup_timer.start()

func update_stats():
	# NO match level — weapon already injected stats
	scale = Vector2.ONE * attack_size

func _physics_process(delta):
	if not is_instance_valid(player_ref):
		queue_free()
		return
	
	global_position = player_ref.global_position
	
	if is_winding_up:
		if player_ref.last_movement != Vector2.ZERO:
			locked_direction = player_ref.last_movement

func _on_windup_end():
	is_winding_up = false
	rotation = locked_direction.angle()
	collision.disabled = false
	sprite.visible = true
	
	duration_timer.wait_time = attack_duration
	duration_timer.one_shot = true
	duration_timer.timeout.connect(_on_duration_end)
	duration_timer.start()

func can_hit_enemy(enemy_id) -> bool:
	return not hit_enemies.has(enemy_id)

func enemy_hit(_charge := 1, enemy_id = null):
	if enemy_id != null:
		hit_enemies.append(enemy_id)

func _on_duration_end():
	queue_free()
