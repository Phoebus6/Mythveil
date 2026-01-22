extends Node2D

@export var bolt_scene: PackedScene = preload("res://Player/Attack/thunderbolt.tscn")
@export var level := 1
@export var attack_cooldown := 3.0
@export var damage := 6
@export var bounce_count := 2
@export var base_ammo := 1
@export var local_crit_chance := 0.1
@export var local_crit_damage := 0.3

# --- RANGES ---
@export var max_range := 180.0  # Range to find the FIRST target
@export var bounce_range := 80.0 # Range for the chain to jump
# --------------

@onready var timer = $AttackTimer
var player: Node2D
var current_ammo := 0

func init(_player: Node2D):
	player = _player
	timer.wait_time = attack_cooldown
	if not timer.timeout.is_connected(_on_timer_timeout):
		timer.timeout.connect(_on_timer_timeout)
	timer.start()

func _on_timer_timeout():
	current_ammo = base_ammo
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
	
	bolt.global_position = player.global_position
	bolt.target_node = target_node
	
	bolt.damage = damage
	bolt.bounces_left = bounce_count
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
			attack_cooldown = max(0.1, attack_cooldown)
			if "timer" in self and timer:
				timer.wait_time = attack_cooldown
			
		GameEnums.Stat.CRIT_CHANCE:
			local_crit_chance += value # e.g. +0.05
			
		GameEnums.Stat.CRIT_DAMAGE:
			local_crit_damage += value # e.g. +0.20
