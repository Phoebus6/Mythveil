extends Node2D

@export var bolt_scene: PackedScene = preload("res://Player/Attack/thunderbolt.tscn")
@export var level := 1
@export var attack_cooldown := 3.0
@export var damage := 6.0
@export var bounce_count := 2.0
@export var base_ammo := 1.0
@export var local_crit_chance := 0.1
@export var local_crit_damage := 0.3

# --- RANGES ---
@export var max_range := 200.0  # Range to find the FIRST target
@export var bounce_range := 100.0 # Range for the chain to jump
# --------------

@onready var timer = $AttackTimer
var player: Node2D
var current_ammo := 0

func init(_player: Node2D):
	player = _player
	update_timer()
	timer.timeout.connect(_on_timer_timeout)
	timer.start()

func _on_timer_timeout():
	current_ammo = int(base_ammo + player.attack_count_modifier)
	if current_ammo < 1: current_ammo = 1
	shoot_burst()

func shoot_burst():
	if current_ammo <= 0 or not is_instance_valid(player):
		return
		
	# UPDATED: Now gets a random valid target
	var target = get_random_enemy_in_range()
	
	if target:
		spawn_first_bolt(target)
		current_ammo -= 1
		
		if current_ammo > 0:
			await get_tree().create_timer(0.1).timeout
			shoot_burst()

func spawn_first_bolt(target_node):
	var bolt = bolt_scene.instantiate()
	
	bolt.player_ref = player # Essential for Artemis check!
	bolt.global_position = player.global_position
	bolt.target_node = target_node
	
	# --- PASS STATS ---
	# Calculate FINAL values here (Base + Global)
	
	# Damage
	bolt.damage = damage * (1.0 + player.damage_modifier)
	
	# Crit (Local from Upgrades + Global from Player)
	bolt.crit_chance = local_crit_chance + player.global_crit_chance
	bolt.crit_damage = local_crit_damage + player.global_crit_damage 
	# ------------------
	
	bolt.bounces_left = int(bounce_count)
	bolt.bounce_range = bounce_range
	bolt.hit_history = [target_node.get_instance_id()]
	
	get_tree().current_scene.call_deferred("add_child", bolt)

# --- NEW TARGETING LOGIC ---
func get_random_enemy_in_range():
	var enemies = get_tree().get_nodes_in_group("enemies")
	if enemies.is_empty(): return null
	
	var valid_targets = []
	var range_sq = max_range * max_range
	
	# Filter enemies to find only those close enough
	for enemy in enemies:
		var dist_sq = player.global_position.distance_squared_to(enemy.global_position)
		
		if dist_sq <= range_sq:
			valid_targets.append(enemy)
	
	if valid_targets.is_empty():
		return null
		
	# Pick one at random
	return valid_targets.pick_random()

func update_timer():
	# Calculate final cooldown
	var final_cooldown = attack_cooldown * (1.0 - player.cooldown_reduction_modifier)
	final_cooldown = max(0.1, final_cooldown)
	timer.wait_time = final_cooldown

func get_upgrade_info() -> Dictionary:
	return {
		GameEnums.Stat.DAMAGE: 5.0,
		GameEnums.Stat.ATTACK_COUNT: 1,
		GameEnums.Stat.BOUNCE: 1,
		GameEnums.Stat.COOLDOWN: 0.1,
		GameEnums.Stat.CRIT_CHANCE: 0.05,
		GameEnums.Stat.CRIT_DAMAGE: 0.15
	}

func apply_upgrade(stat: int, value: float):
	match stat:
		GameEnums.Stat.DAMAGE:
			damage += value
			
		GameEnums.Stat.ATTACK_COUNT:
			base_ammo += value
			
		GameEnums.Stat.BOUNCE:
			bounce_count += value
			
			
		GameEnums.Stat.COOLDOWN:
			attack_cooldown = attack_cooldown * (1.0 - value)
			update_timer()
			
		GameEnums.Stat.CRIT_CHANCE:
			local_crit_chance += value # e.g. +0.05
			
		GameEnums.Stat.CRIT_DAMAGE:
			local_crit_damage += value # e.g. +0.20
