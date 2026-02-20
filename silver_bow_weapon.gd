extends Node2D

@export var arrow_scene: PackedScene = preload("res://Player/Attack/silver_bow.tscn")
@export var level := 1

# --- STATS BANK ---
@export var damage := 8.0
@export var slow_amount := 1.0 
@export var slow_duration := 3.0 
@export var attack_cooldown := 4.0
@export var base_ammo := 1.0
@export var local_crit_chance := 0.1
@export var local_crit_damage := 0.3

@onready var timer = $Timer
var player: Node2D
var current_ammo := 0

func init(_player: Node2D):
	player = _player
	update_timer() # Set initial cooldown with player stats
	if not timer.timeout.is_connected(_on_timer_timeout):
		timer.timeout.connect(_on_timer_timeout)
	timer.start()

# Helper to calculate final cooldown
func update_timer():
	if not is_instance_valid(player): return
	
	var final_cooldown = attack_cooldown * (1.0 - player.cooldown_reduction_modifier)
	final_cooldown = max(0.1, final_cooldown)
	timer.wait_time = final_cooldown

func _on_timer_timeout():
	# Calculate Final Ammo (Base + Global)
	current_ammo = int(base_ammo + player.attack_count_modifier)
	if current_ammo < 1: current_ammo = 1
	
	shoot()

func shoot():
	if current_ammo <= 0 or not is_instance_valid(player):
		return
	
	var target = get_nearest_enemy()
	
	if target:
		spawn_arrow(target)
		current_ammo -= 1
		
		if current_ammo > 0:
			await get_tree().create_timer(0.1).timeout
			shoot()

func spawn_arrow(target_node):
	var arrow = arrow_scene.instantiate()
	arrow.player_ref = player 
	
	# --- APPLY GLOBAL STATS HERE ---
	arrow.base_damage = damage * (1.0 + player.damage_modifier)
	arrow.slow_duration = slow_duration * (1.0 + player.duration_modifier) # Optional: Buff Root duration?
	arrow.slow_amount = slow_amount # Root is always 1.0
	
	# Crit Math
	arrow.crit_chance = local_crit_chance + player.global_crit_chance
	arrow.crit_damage = local_crit_damage + player.global_crit_damage
	# -------------------------------

	var dir = (target_node.global_position - player.global_position).normalized()
	arrow.direction = dir
	arrow.level = level
	arrow.global_position = player.global_position
	
	get_tree().current_scene.call_deferred("add_child", arrow)

func get_nearest_enemy():
	var enemies = get_tree().get_nodes_in_group("enemies")
	if enemies.is_empty(): return null
	var nearest = null
	var min_dist = INF
	for enemy in enemies:
		var dist = player.global_position.distance_squared_to(enemy.global_position)
		if dist < min_dist:
			min_dist = dist
			nearest = enemy
	return nearest

# Upgrade Logic (Updated to refresh timer)
func get_upgrade_info() -> Dictionary:
	return {
		GameEnums.Stat.DAMAGE: 4.0,
		GameEnums.Stat.COOLDOWN: 0.05,
		GameEnums.Stat.ATTACK_COUNT: 1.0,
		GameEnums.Stat.CC_DURATION: 0.5,
		GameEnums.Stat.CRIT_CHANCE: 0.05,
		GameEnums.Stat.CRIT_DAMAGE: 0.15
	}

func apply_upgrade(stat: int, value: float):
	match stat:
		GameEnums.Stat.DAMAGE:
			damage += value
		GameEnums.Stat.ATTACK_COUNT:
			base_ammo += value
		GameEnums.Stat.CC_DURATION:
			slow_duration += value
		GameEnums.Stat.COOLDOWN:
			attack_cooldown = attack_cooldown * (1.0 - value)
			update_timer()
		GameEnums.Stat.CRIT_CHANCE:
			local_crit_chance += value 
		GameEnums.Stat.CRIT_DAMAGE:
			local_crit_damage += value
