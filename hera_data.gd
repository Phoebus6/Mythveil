extends Node

# --- CONFIG ---
@export var god_name = "Hera"
@export var base_hp := 50.0
@export var base_speed := 60.0
@export var starting_weapon = preload("res://Player/Attack/argus_eyes_weapon.tscn")

var player = null
var active_summon_count = 0
var last_damage_bonus = 0.0
var last_duration_bonus = 0.0

# Settings
var damage_per_unit = 0.05   # 5%
var duration_per_unit = 0.05 # 5%

func init(_player):
	player = _player
	player.max_hp = base_hp
	player.hp = base_hp
	player.movement_speed = base_speed
	player.add_weapon(starting_weapon)
	
	# 1. Base Passive: +1 Max Summons
	player.summon_count_modifier += 1.0
	
	# 2. Connect Signals
	GameEvents.summon_created.connect(_on_summon_created)
	GameEvents.summon_died.connect(_on_summon_died)

func _on_summon_created():
	active_summon_count += 1
	update_player_buffs()

func _on_summon_died():
	active_summon_count -= 1
	if active_summon_count < 0:
		active_summon_count = 0 # Safety
	update_player_buffs()

func update_player_buffs():
	if not is_instance_valid(player): return
	
	# 1. Calculate New Bonus
	var new_damage = active_summon_count * damage_per_unit
	var new_duration = active_summon_count * duration_per_unit
	
	# 2. Remove Old Bonus
	player.damage_modifier -= last_damage_bonus
	player.duration_modifier -= last_duration_bonus
	
	# 3. Add New Bonus
	player.damage_modifier += new_damage
	player.duration_modifier += new_duration
	
	# 4. Store
	last_damage_bonus = new_damage
	last_duration_bonus = new_duration
	
	# 5. Notify Weapons
	# (Crucial so Argus Eyes update their damage instantly)
	player.stats_updated.emit()
