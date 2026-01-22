extends Node2D

@export var aegis_scene: PackedScene = preload("res://Player/Attack/aegis.tscn")
@export var level := 1
@export var damage := 5.0
@export var knockback := 100.0
@export var orbit_speed := 2.0
@export var shield_count := 3.0 
@export var active_duration := 6.0
@export var cooldown_duration := 10.0

var is_evolved := false 

var player: Node2D
var active_shields := []

@onready var duration_timer = $DurationTimer
@onready var cooldown_timer = $CooldownTimer

func _ready():
	if not duration_timer.timeout.is_connected(_on_duration_timeout):
		duration_timer.timeout.connect(_on_duration_timeout)
	if not cooldown_timer.timeout.is_connected(_on_cooldown_timeout):
		cooldown_timer.timeout.connect(_on_cooldown_timeout)

func init(_player: Node2D):
	player = _player
	start_activation_cycle()

func start_activation_cycle():
	spawn_shields()
	if not is_evolved:
		duration_timer.start(active_duration)

func spawn_shields():
	clear_shields()
	for i in range(shield_count):
		var shield = aegis_scene.instantiate()
		shield.level = level
		shield.player_ref = player
		shield.setup_orbit(i, shield_count)
		add_child(shield)
		active_shields.append(shield)

func clear_shields():
	for shield in active_shields:
		if is_instance_valid(shield):
			shield.queue_free()
	active_shields.clear()


func _on_duration_timeout():
	clear_shields()
	cooldown_timer.start(cooldown_duration)


func _on_cooldown_timeout():
	start_activation_cycle()


func level_up():
	level += 1
	for shield in active_shields:
		if is_instance_valid(shield):
			shield.level = level
			shield.update_stats()

func evolve_weapon():
	is_evolved = true
	if cooldown_timer.time_left > 0:
		cooldown_timer.stop()
		start_activation_cycle()
	elif duration_timer.time_left > 0:
		duration_timer.stop()


func get_upgrade_info() -> Dictionary:
	return {
		GameEnums.Stat.DAMAGE: 3.0,
		GameEnums.Stat.KNOCKBACK: 0.1,
		GameEnums.Stat.PROJECTILE_SPEED: 0.1,
		GameEnums.Stat.COOLDOWN: 0.1,
		GameEnums.Stat.DURATION: 0.1,
		GameEnums.Stat.ATTACK_COUNT: 1.0
	}

func apply_upgrade(stat: int, value: float):
	match stat:
		GameEnums.Stat.DAMAGE:
			damage += value
		GameEnums.Stat.KNOCKBACK:
			knockback += value
		GameEnums.Stat.PROJECTILE_SPEED:
			orbit_speed += value
		GameEnums.Stat.ATTACK_COUNT:
			shield_count += value
		GameEnums.Stat.DURATION:
			active_duration += value
		GameEnums.Stat.COOLDOWN:
			cooldown_duration = cooldown_duration * (1.0 - value)
			cooldown_duration = max(2.0, cooldown_duration)
			
	for shield in active_shields:
		if is_instance_valid(shield):
			# You'll need to ensure the shield script has these variables exposed
			shield.damage = damage
			shield.knockback_amount = knockback
			shield.orbit_speed = orbit_speed
			# shield.scale = Vector2.ONE * area (if you add area)
