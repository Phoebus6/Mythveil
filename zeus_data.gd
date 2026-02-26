extends Node

# --- CONFIG ---
@export var god_name = "Zeus"
@export var base_hp := 65.0
@export var base_speed := 60.0
@export var starting_weapon = preload("res://Player/Attack/thunderbolt_weapon.tscn")

var levels_gained = 0

func init(player):
	player.max_hp = base_hp
	player.hp = base_hp
	player.movement_speed = base_speed
	player.add_weapon(starting_weapon)
	
	# Connect to the Level Manager via the Group system
	var exp_manager = player.get_tree().get_first_node_in_group("experience_manager")
	if exp_manager:
		exp_manager.level_up.connect(_on_level_up)

func _on_level_up(_new_level):
	levels_gained += 1
	
	if levels_gained % 3 == 0:
		print("Zeus Passive Triggered!")
		# We need to tell the Game/UI to queue a free upgrade.
		schedule_bonus_upgrade()

func schedule_bonus_upgrade():
	# Check if this actually finds the node
	var gui = get_tree().get_first_node_in_group("gui")
	
	if gui:
		gui.queue_bonus_level()
		print("DEBUG: Called queue_bonus_level on GUI.")
	else:
		print("ERROR: Zeus cannot find GUI in group 'gui'")
