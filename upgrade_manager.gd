extends Node

# Reference to the player (Set this when Player spawns)
var player_ref = null

const MAX_WEAPONS = 6

# IN JAIL FOR NOW
#preload("res://Player/Attack/ice_spear.tscn"),
#preload("res://Player/Attack/tornado_weapon.tscn"),
#preload("res://Player/Attack/javelin_weapon.tscn"),

var weapon_pool: Array[PackedScene] = [
preload("res://Player/Attack/sunbath_weapon.tscn"),
preload("res://Player/Attack/bident_weapon.tscn"),
preload("res://Player/Attack/aegis_weapon.tscn"),
preload("res://Player/Attack/bloodlust_weapon.tscn"),
preload("res://Player/Attack/winters_breath_weapon.tscn"),
preload("res://Player/Attack/silver_bow_weapon.tscn"),
preload("res://Player/Attack/thunderbolt_weapon.tscn"),
preload("res://Player/Attack/argus_eyes_weapon.tscn")
]

const RARITY_CONFIG = {
	"Common":    {"count": 1, "mult": 1.0},
	"Uncommon":  {"count": 1, "mult": 1.5},
	"Rare":      {"count": 2, "mult": 1.0},
	"Epic":      {"count": 2, "mult": 1.5},
	"Legendary": {"count": 3, "mult": 1.5}
}

const RARITY_CHANCE = {
	"Common": 50,
	"Uncommon": 80, # Cumulative (50-80)
	"Rare": 95,     # Cumulative (80-95)
	"Epic": 99,     # Cumulative (95-99)
	"Legendary": 100
}

func get_level_up_options(amount: int) -> Array:
	if not is_instance_valid(player_ref): return []
	
	var all_options = []
	
	# 1. Create UPGRADE Options (For weapons we already have)
	for weapon in player_ref.weapons:
		var upgrade_card = _generate_upgrade_card(weapon)
		all_options.append(upgrade_card)
		
	# 2. Create NEW WEAPON Options (For weapons we don't have)
	if player_ref.weapons.size() < MAX_WEAPONS:
		for weapon_scene in weapon_pool:
			# Check if player already has this weapon
			if not player_has_weapon(weapon_scene):
				var new_weapon_card = _generate_new_weapon_card(weapon_scene)
				all_options.append(new_weapon_card)
	
	# 3. Shuffle and Pick
	all_options.shuffle()
	
	var picked_options = []
	var pick_count = min(amount, all_options.size())
	
	for i in range(pick_count):
		picked_options.append(all_options[i])
		
	return picked_options

func player_has_weapon(scene_to_check: PackedScene) -> bool:
	for w in player_ref.weapons:
		# Check if the filename matches (simplest way for now)
		if w.scene_file_path == scene_to_check.resource_path:
			return true
	return false

func _generate_new_weapon_card(scene: PackedScene) -> Dictionary:
	# Instantiate temporarily just to get the name/stats (or hardcode names later)
	var temp_instance = scene.instantiate()
	var w_name = temp_instance.name.replace("Weapon", "").replace("_", " ")
	temp_instance.queue_free() # Clean up immediately
	
	return {
		"card_type": "new_weapon", # Tag to tell UI what to do
		"weapon_scene": scene,
		"rarity": "New!", # Special display text
		"name": w_name,
		"description": "Unlock this new weapon."
	}

# This is a helper function that takes a SPECIFIC weapon and rolls stats
func _generate_upgrade_card(weapon) -> Dictionary:
	# 1. Roll Rarity
	var roll = randi() % 100
	var rarity = "Common"
	if roll >= 50 and roll < 80: rarity = "Uncommon"
	elif roll >= 80 and roll < 95: rarity = "Rare"
	elif roll >= 95 and roll < 99: rarity = "Epic"
	elif roll >= 99: rarity = "Legendary"
	
	var config = RARITY_CONFIG[rarity]
	
	# 2. Get Stats & Shuffle
	var upgrade_info = weapon.get_upgrade_info()
	var available_stats = upgrade_info.keys()
	available_stats.shuffle()
	
	var stats_list = []
	var pick_count = min(config.count, available_stats.size())
	
	for i in range(pick_count):
		var stat_type = available_stats[i]
		var base_val = upgrade_info[stat_type]
		var final_val = base_val * config.mult
		
		stats_list.append({
			"type": stat_type,
			"value": final_val
		})
	
	return {
		"card_type": "upgrade",
		"weapon_ref": weapon,
		"rarity": rarity,
		"stats": stats_list
	}


func apply_upgrade(data):
	if data["card_type"] == "new_weapon":
		# Add the new weapon to the player
		player_ref.add_weapon(data["weapon_scene"])
		print("Unlocked new weapon: ", data["name"])
		
	elif data["card_type"] == "upgrade":
		# Existing logic
		var weapon = data["weapon_ref"]
		var stats_list = data["stats"]
		for stat_entry in stats_list:
			weapon.apply_upgrade(stat_entry["type"], stat_entry["value"])
