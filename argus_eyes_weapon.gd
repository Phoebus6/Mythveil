extends Node2D

@export var eye_scene: PackedScene = preload("res://Player/Attack/argus_eyes.tscn")

# --- STATS BANK ---
@export var damage: float = 5.0
@export var duration: float = 10.0         
@export var attack_range: float = 100.0
@export var spawn_cooldown: float = 0.1 #NEVER CHANGE
@export var max_summon_count: float = 1.0 
@export var base_ammo: float = 1.0        
@export var beam_speed: float = 600.0

@onready var timer = $Timer
var player: Node2D
var active_eyes = []

func init(_player: Node2D):
	player = _player
	timer.wait_time = spawn_cooldown
	if not timer.timeout.is_connected(_on_timer_timeout):
		timer.timeout.connect(_on_timer_timeout)
	timer.start()

func _on_timer_timeout():
	spawn_eye_logic()

func spawn_eye_logic():
	var spawn_pos = player.global_position + Vector2(randf_range(-150, 150), randf_range(-150, 150))
	
	# --- CALCULATE GLOBAL BONUSES ---
	var final_damage = damage * (1.0 + player.damage_modifier)
	var final_duration = duration * (1.0 + player.duration_modifier)
	var final_ammo = base_ammo + player.attack_count_modifier # Attack Count adds beams
	
	# Pack current stats (USING FINAL VALUES)
	var current_stats = {
		"damage": final_damage,
		"range": attack_range,
		"ammo": final_ammo,
		"speed": beam_speed,
		"duration": final_duration
	}
	
	var final_cap = int(max_summon_count + player.summon_count_modifier)
	
	# CHECK: Are we at the cap?
	if active_eyes.size() >= final_cap:
		# --- RECYCLE LOGIC ---
		var oldest_eye = active_eyes.pop_front() 
		
		if is_instance_valid(oldest_eye):
			# Refresh it!
			oldest_eye.refresh_eye(current_stats)
			active_eyes.append(oldest_eye)
		else:
			create_new_eye(spawn_pos, current_stats)
			
	else:
		# --- NEW SPAWN LOGIC ---
		create_new_eye(spawn_pos, current_stats)
		GameEvents.summon_created.emit()

# Helper function updated to take stats dictionary
func create_new_eye(pos, stats):
	var eye = eye_scene.instantiate()
	
	# Pass Stats from Dictionary
	eye.damage = stats["damage"]
	eye.attack_range = stats["range"]
	eye.beams_per_shot = stats["ammo"]
	eye.projectile_speed = stats["speed"]
	eye.life_duration = stats["duration"]
	
	eye.player_ref = player
	eye.global_position = pos
	
	# Track
	active_eyes.append(eye)
	eye.tree_exiting.connect(func(): _on_eye_died(eye))
	
	get_tree().current_scene.call_deferred("add_child", eye)

func _on_eye_died(eye_instance):
	if active_eyes.has(eye_instance):
		active_eyes.erase(eye_instance)
		GameEvents.summon_died.emit()

func get_upgrade_info() -> Dictionary:
	return {
		GameEnums.Stat.DAMAGE: 3.5,
		GameEnums.Stat.SUMMON_COUNT: 1.0,
		GameEnums.Stat.ATTACK_COUNT: 1.0, 
		GameEnums.Stat.RANGE: 20.0
	}

func apply_upgrade(stat: int, value: float):
	match stat:
		GameEnums.Stat.DAMAGE:
			damage += value
		GameEnums.Stat.SUMMON_COUNT:
			max_summon_count += value
		GameEnums.Stat.ATTACK_COUNT:
			base_ammo += value
		GameEnums.Stat.RANGE:
			attack_range += value
