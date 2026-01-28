extends Node2D

@export var breath_scene: PackedScene = preload("res://Player/Attack/winters_breath.tscn")
@export var level = 1
@export var attack_cooldown := 5.0
@export var damage = 5.0
@export var attack_size = 1.0
@export var duration = 1.0
@export var hit_reset_interval = 0.5
@export var slow_amount = 0.3 # 30% Slow
@export var slow_duration = 3.0 # Lasts 1 second (refreshed constantly while inside)


@onready var attack_timer: Timer = $AttackTimer

var player: Node2D

func init(_player: Node2D):
	player = _player
	update_timer()
	if not attack_timer.timeout.is_connected(_on_attack_timer_timeout):
		attack_timer.timeout.connect(_on_attack_timer_timeout)
	attack_timer.start()

func update_timer():
	if not is_instance_valid(player): return
	var final_cooldown = attack_cooldown * (1.0 - player.cooldown_reduction_modifier)
	attack_timer.wait_time = max(0.1, final_cooldown)

func _on_attack_timer_timeout():
	spawn_breath()

func spawn_breath():
	if not is_instance_valid(player): return
	
	var breath = breath_scene.instantiate()
	breath.level = level
	breath.player_ref = player
	
	# --- PASS STATS (Base * Global) ---
	breath.damage = damage * (1.0 + player.damage_modifier)
	breath.attack_size = attack_size * (1.0 + player.area_modifier)
	breath.duration = duration * (1.0 + player.duration_modifier)
	
	# Interval behaves like cooldown (reduction)
	var final_interval = hit_reset_interval * (1.0 - player.cooldown_reduction_modifier)
	breath.hit_reset_interval = max(0.1, final_interval)
	
	breath.slow_amount = slow_amount
	breath.slow_duration = slow_duration # Could scale this with duration_modifier too if desired
	# ----------------------------------
	
	var direction = player.last_movement
	if direction == Vector2.ZERO: direction = Vector2.RIGHT
	breath.setup_breath(direction.normalized())
	
	get_tree().current_scene.call_deferred("add_child", breath)

func get_upgrade_info() -> Dictionary:
	return {
		GameEnums.Stat.DAMAGE: 2.5,
		GameEnums.Stat.COOLDOWN: 0.1,
		GameEnums.Stat.DURATION: 0.1,
		GameEnums.Stat.AREA: 0.1,
		GameEnums.Stat.INTERVAL: 0.1,
		GameEnums.Stat.SLOW_AMOUNT: 0.12,
	}

func apply_upgrade(stat: int, value: float):
	match stat:
		GameEnums.Stat.DAMAGE:
			damage += value
		GameEnums.Stat.COOLDOWN:
			attack_cooldown = attack_cooldown * (1.0 - value)
			update_timer() # Recalculate
		GameEnums.Stat.DURATION:
			duration += value
		GameEnums.Stat.AREA: # Added AREA support
			attack_size += value
		GameEnums.Stat.INTERVAL:
			hit_reset_interval = hit_reset_interval * (1.0 - value)
		GameEnums.Stat.SLOW_AMOUNT:
			slow_amount += value
			slow_amount = min(0.9, slow_amount)
