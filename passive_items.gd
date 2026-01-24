extends Node
class_name PassiveItem

@export var item_name: String = "Relic Name"
@export_multiline var description: String = "Description"
@export var texture: Texture2D # For the UI icon

# Config
@export var target_stat: GameEnums.Stat 
@export var base_value: float = 0.1 

var level = 0

func init(_player):
	# Relics might not need to store the player ref if they just apply stats instantly,
	# but having this function prevents the crash.
	# If your relic logic relies on 'get_parent()', this can be empty.
	# Optional: Apply level 1 stats immediately
	apply_upgrade(target_stat, base_value)

func get_upgrade_info() -> Dictionary:
	# Relics usually just buff ONE thing
	return { target_stat: base_value }

func apply_upgrade(stat: int, value: float):
	# This logic assumes the Relic is a child of the Player
	var player = get_parent()
	if not player or not player.has_method("apply_global_stat"):
		return

	# Helper function on Player to keep this script clean
	player.apply_global_stat(stat, value)
	
	level += 1
