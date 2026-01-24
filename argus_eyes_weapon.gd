extends Node2D

@export var eye_scene: PackedScene = preload("res://Player/Attack/argus_eyes.tscn")

# --- STATS BANK ---
@export var damage: float = 5.0
@export var duration: float = 10.0         # How long they last
@export var attack_range: float = 100.0
@export var spawn_cooldown: float = 0.1   # FIXED: Never changes
@export var max_summon_count: float = 1.0 # The main scaling stat
@export var base_ammo: float = 1.0        # Beams per Eye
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
	
	var final_damage = damage * (1.0 + player.damage_modifier)
	var final_duration = duration * (1.0 + player.duration_modifier)
	var final_ammo = base_ammo + player.attack_count_modifier
	
	# Pack current stats to pass down
	var current_stats = {
		"damage": damage,
		"range": attack_range,
		"ammo": base_ammo,
		"speed": beam_speed,
		"duration": duration
	}
	
	var final_cap = int(max_summon_count + player.summon_count_modifier)
	
	# CHECK: Are we at the cap?
	if active_eyes.size() >= final_cap:
		# --- RECYCLE LOGIC ---
		var oldest_eye = active_eyes.pop_front() # Remove from front (Oldest)
		
		if is_instance_valid(oldest_eye):
			# Refresh it!
			oldest_eye.refresh_eye(current_stats)
			
			# Move to back of line (Newest)
			active_eyes.append(oldest_eye)
		else:
			# Safety: If it died somehow, make a new one
			create_new_eye(spawn_pos)
			
	else:
		# --- NEW SPAWN LOGIC ---
		create_new_eye(spawn_pos)

# Helper function to keep code clean
func create_new_eye(pos):
	var eye = eye_scene.instantiate()
	
	# Pass Stats
	eye.damage = damage
	eye.attack_range = attack_range
	eye.beams_per_shot = base_ammo
	eye.projectile_speed = beam_speed
	eye.life_duration = duration
	
	eye.player_ref = player
	eye.global_position = pos
	
	# Track
	active_eyes.append(eye)
	eye.tree_exiting.connect(func(): _on_eye_died(eye))
	
	get_tree().current_scene.call_deferred("add_child", eye)

func _on_eye_died(eye_instance):
	if active_eyes.has(eye_instance):
		active_eyes.erase(eye_instance)


func get_upgrade_info() -> Dictionary:
	return {
		GameEnums.Stat.DAMAGE: 3.5,
		GameEnums.Stat.SUMMON_COUNT: 1.0,
		GameEnums.Stat.ATTACK_COUNT: 1.0, # No Attack_Count implemented yet on Argus Eyes projectiles.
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
