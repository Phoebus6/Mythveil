extends Node2D

@export var arrow_scene: PackedScene = preload("res://Player/Attack/silver_bow.tscn")
@export var level := 1
@export var damage := 8.0
@export var slow_amount = 1.0 
@export var slow_duration = 3.0 
@export var attack_cooldown := 4.0
@export var base_ammo := 1 
@export var local_crit_chance := 0.1
@export var local_crit_damage := 0.3


@onready var timer = $Timer
var player: Node2D
var current_ammo := 0

func init(_player: Node2D):
	player = _player
	timer.wait_time = attack_cooldown
	if not timer.timeout.is_connected(_on_timer_timeout):
		timer.timeout.connect(_on_timer_timeout)
	timer.start()

func _on_timer_timeout():
	# Reload ammo and start firing sequence
	current_ammo = base_ammo
	shoot()

func shoot():
	# Safety checks
	if current_ammo <= 0 or not is_instance_valid(player):
		return
	
	# Find target (Retargets for every arrow in the burst!)
	var target = get_nearest_enemy()
	
	if target:
		spawn_arrow(target)
		current_ammo -= 1
		
		# If we still have ammo, wait 0.1s and shoot again
		if current_ammo > 0:
			await get_tree().create_timer(0.1).timeout
			shoot()

func spawn_arrow(target_node):
	var arrow = arrow_scene.instantiate()
	
	var dir = (target_node.global_position - player.global_position).normalized()
	arrow.direction = dir
	
	arrow.level = level
	arrow.global_position = player.global_position
	
	get_tree().current_scene.call_deferred("add_child", arrow)

func get_nearest_enemy():
	var enemies = get_tree().get_nodes_in_group("enemies") # Ensure group name matches
	if enemies.is_empty():
		return null
		
	var nearest = null
	var min_dist = INF
	
	for enemy in enemies:
		var dist = player.global_position.distance_squared_to(enemy.global_position)
		if dist < min_dist:
			min_dist = dist
			nearest = enemy
	return nearest

func level_up():
	level += 1
	# Example Upgrade: Every 2 levels, get +1 Arrow
	if level % 2 == 0:
		base_ammo += 1
	else:
		# On other levels, maybe reduce cooldown
		timer.wait_time = max(0.5, timer.wait_time - 0.2)

func get_upgrade_info() -> Dictionary:
	return {
		GameEnums.Stat.DAMAGE: 4.0,
		GameEnums.Stat.COOLDOWN: 0.05,
		GameEnums.Stat.ATTACK_COUNT: 1.0,
		GameEnums.Stat.CC_DURATION: 0.1,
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
			attack_cooldown = max(0.1, attack_cooldown)
			if "timer" in self and timer:
				timer.wait_time = attack_cooldown
			
		GameEnums.Stat.CRIT_CHANCE:
			local_crit_chance += value # e.g. +0.05
			
		GameEnums.Stat.CRIT_DAMAGE:
			local_crit_damage += value # e.g. +0.20
