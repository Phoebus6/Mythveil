extends Node2D

@export var bident_scene: PackedScene = preload("res://Player/Attack/bident.tscn")
@export var attack_cooldown := 5.0  # High cooldown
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
	attack_timer.wait_time = attack_cooldown
	attack_timer.one_shot = false
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	attack_timer.start()
	
	# First attack immediately
	spawn_bident()

func spawn_bident():
	var bident = bident_scene.instantiate()
	bident.level = level
	bident.player_ref = player
	bident.global_position = player.global_position
	add_child(bident)

func _on_attack_timer_timeout():
	spawn_bident()

func level_up():
	level += 1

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
			attack_cooldown = attack_cooldown * (1.0 - value)
			attack_cooldown = max(0.1, attack_cooldown)
			if "attack_timer" in self and attack_timer:
				attack_timer.wait_time = attack_cooldown
			
		GameEnums.Stat.CRIT_CHANCE:
			local_crit_chance += value # e.g. +0.05
			
