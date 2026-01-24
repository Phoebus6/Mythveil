extends Node2D

@export var bident_scene: PackedScene = preload("res://Player/Attack/bident.tscn")
@export var attack_cooldown := 5.0
@export var level = 1
@export var damage = 15
@export var knockback_amount = 200
@export var attack_size = 1.0
@export var attack_duration = 0.3
@export var windup_time = 0.15
@export var local_crit_chance = 0.07

@onready var attack_timer: Timer = $AttackTimer
var player: Node2D

func init(_player: Node2D):
	player = _player
	update_timer()
	if not attack_timer.timeout.is_connected(_on_attack_timer_timeout):
		attack_timer.timeout.connect(_on_attack_timer_timeout)
	attack_timer.start()

	# First attack immediately
	spawn_bident()

func update_timer():
	if not is_instance_valid(player): return
	var final_cd = attack_cooldown * (1.0 - player.cooldown_reduction_modifier)
	attack_timer.wait_time = max(0.1, final_cd)

func _on_attack_timer_timeout():
	spawn_bident()

func spawn_bident():
	if not is_instance_valid(player): return
	
	var bident = bident_scene.instantiate()
	bident.level = level
	bident.player_ref = player
	bident.global_position = player.global_position

	# --- PASS STATS (Base * Global) ---
	bident.damage = damage * (1.0 + player.damage_modifier)
	bident.knockback_amount = knockback_amount
	bident.attack_size = attack_size * (1.0 + player.area_modifier)
	bident.attack_duration = attack_duration
	bident.windup_time = windup_time

	# --- CRIT ---
	bident.crit_chance = local_crit_chance + player.global_crit_chance
	bident.crit_damage = player.global_crit_damage
	# ------------

	add_child(bident)

func get_upgrade_info() -> Dictionary:
	return {
		GameEnums.Stat.DAMAGE: 10.0,
		GameEnums.Stat.AREA: 0.05,
		GameEnums.Stat.COOLDOWN: 0.05,
		GameEnums.Stat.CRIT_CHANCE: 0.05,
	}

func apply_upgrade(stat: int, value: float):
	match stat:
		GameEnums.Stat.DAMAGE:
			damage += value
		GameEnums.Stat.AREA:
			attack_size += value
		GameEnums.Stat.COOLDOWN:
			attack_cooldown *= (1.0 - value)
			update_timer()
		GameEnums.Stat.CRIT_CHANCE:
			local_crit_chance += value
