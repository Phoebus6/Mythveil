extends Node2D

@export var bloodlust_scene: PackedScene = preload("res://Player/Attack/bloodlust.tscn")
@export var attack_cooldown := 2.0
@export var level := 1
@export var damage = 10
@export var knockback_amount = 0
@export var attack_size = 1.0
@export var lifetime = 0.4
@export var attack_range = 30.0
@export var base_ammo := 1.0  # Total spears per attack cycle
@export var local_crit_chance := 0.07

@onready var attack_timer: Timer = $AttackTimer

var player: Node2D
var ammo := 0  # Available spears to shoot

func init(_player: Node2D):
	player = _player
	update_timer() # Use helper
	if not attack_timer.timeout.is_connected(_on_attack_timer_timeout):
		attack_timer.timeout.connect(_on_attack_timer_timeout)
	attack_timer.start()

func update_timer():
	if not is_instance_valid(player): return
	var final_cooldown = attack_cooldown * (1.0 - player.cooldown_reduction_modifier)
	attack_timer.wait_time = max(0.1, final_cooldown)

func _on_attack_timer_timeout():
	# Update Ammo with Global Stat
	ammo = int(base_ammo + player.attack_count_modifier)
	if ammo < 1: ammo = 1
	attack()

func attack():
	if not is_instance_valid(player) or ammo <= 0:
		return
	
	# Find closest enemy
	var closest_enemy = get_closest_enemy()
	if not closest_enemy:
		return
	
	# Calculate how many spears to shoot this volley (max 5)
	var spears_this_volley = min(ammo, 5)
	ammo -= spears_this_volley
	
	# Calculate angle offsets for up to 5 spears
	var base_offsets = [
		0.0,              # Center
		deg_to_rad(-30),  # Left
		deg_to_rad(30),   # Right
		deg_to_rad(-60),  # Far left
		deg_to_rad(60)    # Far right
	]
	
	# Spawn this volley's spears
	for i in range(spears_this_volley):
		var angle_offset = base_offsets[i]
		spawn_spear(closest_enemy, angle_offset)
	
	# If there's still ammo, schedule next volley
	if ammo > 0:
		await get_tree().create_timer(0.2).timeout
		attack()  # Recursive call for next volley

func spawn_spear(enemy, angle_offset: float):
	var spear = bloodlust_scene.instantiate()
	spear.level = level
	spear.player_ref = player
	
	# --- PASS STATS ---
	spear.damage = damage * (1.0 + player.damage_modifier)
	spear.knockback_amount = knockback_amount # You can add global knockback modifier if you want
	spear.attack_size = attack_size * (1.0 + player.area_modifier)
	# Lifetime/Range logic...
	
	spear.crit_chance = local_crit_chance + player.global_crit_chance
	spear.crit_damage = 0.0 + player.global_crit_damage # (Assuming base is handled in spear)
	# ------------------
	
	spear.setup_spear(enemy, angle_offset)
	# Use call_deferred add_child to be safe, or just add_child since it's not physics-dependent immediately
	add_child(spear)

func get_closest_enemy() -> Node2D:
	if not is_instance_valid(player):
		return null
	
	var enemies = get_tree().get_nodes_in_group("enemies")
	if enemies.is_empty():
		return null
	
	var closest = null
	var closest_distance = INF
	
	for enemy in enemies:
		if is_instance_valid(enemy):
			var distance = player.global_position.distance_to(enemy.global_position)
			if distance < closest_distance:
				closest_distance = distance
				closest = enemy
	
	return closest

func level_up():
	level += 1

func add_spear():
	base_ammo += 1

func get_upgrade_info() -> Dictionary:
	return {
		GameEnums.Stat.DAMAGE: 5.0,
		GameEnums.Stat.COOLDOWN: 0.05,
		GameEnums.Stat.ATTACK_COUNT: 1.0,
		GameEnums.Stat.CRIT_CHANCE: 0.05
	}

func apply_upgrade(stat: int, value: float):
	match stat:
		GameEnums.Stat.DAMAGE:
			damage += value
		GameEnums.Stat.ATTACK_COUNT:
			base_ammo += value
		GameEnums.Stat.COOLDOWN:
			attack_cooldown = attack_cooldown * (1.0 - value)
			update_timer() # Recalculate
		GameEnums.Stat.CRIT_CHANCE:
			local_crit_chance += value
