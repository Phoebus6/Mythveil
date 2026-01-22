extends Node2D

@export var breath_scene: PackedScene = preload("res://Player/Attack/winters_breath.tscn")
@export var level = 1
@export var attack_cooldown := 5.0
@export var damage = 5
@export var attack_size = 1.0
@export var duration = 1.0
@export var hit_reset_interval = 0.5
@export var slow_amount = 0.3 # 30% Slow
@export var slow_duration = 3.0 # Lasts 1 second (refreshed constantly while inside)


@onready var attack_timer: Timer = $AttackTimer

var player: Node2D

func init(_player: Node2D):
	player = _player
	attack_timer.wait_time = attack_cooldown
	attack_timer.one_shot = false
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	attack_timer.start()

func _on_attack_timer_timeout():
	spawn_breath()

func spawn_breath():
	if not is_instance_valid(player):
		return
	
	var breath = breath_scene.instantiate()
	breath.level = level
	breath.player_ref = player
	
	# Use player's last movement direction
	var direction = player.last_movement
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT  # Default if not moving
	
	breath.setup_breath(direction.normalized())
	add_child(breath)

func get_upgrade_info() -> Dictionary:
	return {
		GameEnums.Stat.DAMAGE: 2.5,
		GameEnums.Stat.COOLDOWN: 0.1,
		GameEnums.Stat.DURATION: 0.1,
		GameEnums.Stat.INTERVAL: 0.1,
		GameEnums.Stat.SLOW_AMOUNT: 0.12,
	}

func apply_upgrade(stat: int, value: float):
	match stat:
		GameEnums.Stat.DAMAGE:
			damage += value
			
		GameEnums.Stat.COOLDOWN:
			attack_cooldown = attack_cooldown * (1.0 - value)
			attack_cooldown = max(0.1, attack_cooldown)
			attack_timer.wait_time = attack_cooldown
			
		GameEnums.Stat.DURATION:
			duration += value
			
		GameEnums.Stat.INTERVAL:
			hit_reset_interval = hit_reset_interval * (1.0 - value)
			hit_reset_interval = max(0.1, hit_reset_interval)
			
		GameEnums.Stat.SLOW_AMOUNT:
			slow_amount += value
			slow_amount = min(0.9, slow_amount) # Cap at 90%
