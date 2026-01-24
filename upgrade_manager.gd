extends Node

# Reference to the player (Set this when Player spawns)
var player_ref = null

const MAX_WEAPONS = 6
const MAX_RELICS = 6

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

var relic_pool: Array[PackedScene] = [
	preload("res://Player/Relics/beast_claw.tscn"),
	preload("res://Player/Relics/commanders_staff.tscn"),
	preload("res://Player/Relics/empty_hourglass.tscn"),
	preload("res://Player/Relics/eternal_flame.tscn"),
	preload("res://Player/Relics/hunters_talisman.tscn"),
	preload("res://Player/Relics/hydras_teeth.tscn"),
	preload("res://Player/Relics/prism_shard.tscn"),
	preload("res://Player/Relics/speedsters_sandals.tscn")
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
	
	# --- 1. WEAPON UPGRADES (Existing) ---
	for weapon in player_ref.weapons:
		# Check for Max Level/Evolution here later
		var card = _generate_upgrade_card(weapon)
		all_options.append(card)
		
	# --- 2. RELIC UPGRADES (New!) ---
	# We assume player has a 'relics' array, similar to 'weapons'
	for relic in player_ref.relics:
		var card = _generate_upgrade_card(relic)
		all_options.append(card)
	
	# --- 3. NEW WEAPONS (Existing) ---
	if player_ref.weapons.size() < MAX_WEAPONS:
		for weapon_scene in weapon_pool:
			if not player_has_item(weapon_scene, player_ref.weapons):
				var card = _generate_new_item_card(weapon_scene, "weapon")
				all_options.append(card)
				
	# --- 4. NEW RELICS (New!) ---
	if player_ref.relics.size() < MAX_RELICS:
		for relic_scene in relic_pool:
			if not player_has_item(relic_scene, player_ref.relics):
				var card = _generate_new_item_card(relic_scene, "relic")
				all_options.append(card)

	# 5. Shuffle and Pick
	all_options.shuffle()
	
	var picked_options = []
	var pick_count = min(amount, all_options.size())
	for i in range(pick_count):
		picked_options.append(all_options[i])
		
	return picked_options

# Generic helper for both lists
func player_has_item(scene_to_check: PackedScene, inventory_list: Array) -> bool:
	for item in inventory_list:
		if item.scene_file_path == scene_to_check.resource_path:
			return true
	return false

# Updated New Card Generator (Generic)
func _generate_new_item_card(scene: PackedScene, type: String) -> Dictionary:
	var temp_instance = scene.instantiate()
	var display_name = ""
	
	if "item_name" in temp_instance:
		display_name = temp_instance.item_name
	else:
		display_name = temp_instance.name.replace("Weapon", "").replace("_", " ")
		
	temp_instance.queue_free()
	
	return {
		"card_type": "new_" + type,
		"item_ref": null, # New items don't have a reference yet
		"scene": scene,   # <--- Keep this consistent
		"rarity": "New!",
		"name": display_name,
		"description": "Unlock this new item."
	}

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
func _generate_upgrade_card(item) -> Dictionary:
	# 1. Roll Rarity
	var roll = randi() % 100
	var rarity = "Common"
	if roll >= 50 and roll < 80: rarity = "Uncommon"
	elif roll >= 80 and roll < 95: rarity = "Rare"
	elif roll >= 95 and roll < 99: rarity = "Epic"
	elif roll >= 99: rarity = "Legendary"
	
	var config = RARITY_CONFIG[rarity]
	
	# 2. Get Stats & Shuffle
	var upgrade_info = item.get_upgrade_info()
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
		"item_ref": item,
		"rarity": rarity,
		"stats": stats_list
	}


func apply_upgrade(data):
	if data["card_type"] == "new_weapon":
		player_ref.add_weapon(data["scene"])
		
	elif data["card_type"] == "new_relic":
		player_ref.add_relic(data["scene"])
		
	elif data["card_type"] == "upgrade":
		var item = data["item_ref"] # <--- Updated Key
		var stats_list = data["stats"]
		
		for stat_entry in stats_list:
			item.apply_upgrade(stat_entry["type"], stat_entry["value"])
