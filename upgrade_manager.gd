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

# --- WEAPON RARITY (Multi-Stat Spread) ---
const WEAPON_RARITY_CONFIG = {
	"Common":    {"count": 1, "mult": 1.0},
	"Uncommon":  {"count": 1, "mult": 1.5},
	"Rare":      {"count": 2, "mult": 1.0},
	"Epic":      {"count": 2, "mult": 1.5},
	"Legendary": {"count": 3, "mult": 1.5}
}

# --- RELIC RARITY (Single-Stat Concentration) ---
# Multipliers are tuned to prevent "Hydra's Teeth" from giving +4.5 projectiles
const RELIC_RARITY_CONFIG = {
	"Common":    {"count": 1, "mult": 1.0},
	"Uncommon":  {"count": 1, "mult": 1.25},
	"Rare":      {"count": 1, "mult": 1.5},
	"Epic":      {"count": 1, "mult": 2.0},
	"Legendary": {"count": 1, "mult": 2.5}
}
# Note: For Relics, we force "count: 1" but increase "mult" directly. 
# This is cleaner than looping twice for the same stat.

const RARITY_CHANCE = {
	"Common": 50,
	"Uncommon": 80, 
	"Rare": 95,     
	"Epic": 99,     
	"Legendary": 100
}

func get_level_up_options(amount: int) -> Array:
	if not is_instance_valid(player_ref): return []
	
	var all_options = []
	
	# 1. UPGRADE CARDS (Owned Items)
	# Merge weapons and relics into one list to process
	var inventory = player_ref.weapons + player_ref.relics
	
	for item in inventory:
		var card = _generate_upgrade_card(item)
		all_options.append(card)
		
	# 2. NEW WEAPON CARDS
	if player_ref.weapons.size() < MAX_WEAPONS:
		for weapon_scene in weapon_pool:
			if not player_has_item(weapon_scene, player_ref.weapons):
				var card = _generate_new_item_card(weapon_scene, "weapon")
				all_options.append(card)
				
	# 3. NEW RELIC CARDS
	if player_ref.relics.size() < MAX_RELICS:
		for relic_scene in relic_pool:
			if not player_has_item(relic_scene, player_ref.relics):
				var card = _generate_new_item_card(relic_scene, "relic")
				all_options.append(card)

	# 4. Shuffle and Pick
	all_options.shuffle()
	
	var picked_options = []
	var pick_count = min(amount, all_options.size())
	for i in range(pick_count):
		picked_options.append(all_options[i])
		
	return picked_options

func player_has_item(scene_to_check: PackedScene, inventory_list: Array) -> bool:
	for item in inventory_list:
		if item.scene_file_path == scene_to_check.resource_path:
			return true
	return false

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
		"item_ref": null,
		"scene": scene,  
		"rarity": "New!",
		"name": display_name,
		"description": "Unlock this new item."
	}

# --- THE MAIN GENERATION LOGIC ---
func _generate_upgrade_card(item) -> Dictionary:
	# 1. Roll Rarity
	var roll = randi() % 100
	var rarity = "Common"
	if roll >= 50 and roll < 80: rarity = "Uncommon"
	elif roll >= 80 and roll < 95: rarity = "Rare"
	elif roll >= 95 and roll < 99: rarity = "Epic"
	elif roll >= 99: rarity = "Legendary"
	
	# 2. Detect Item Type & Get Config
	var config = {}
	if item is PassiveItem: # Check class_name
		config = RELIC_RARITY_CONFIG[rarity]
	else:
		config = WEAPON_RARITY_CONFIG[rarity]
	
	# 3. Get Stats
	var upgrade_info = item.get_upgrade_info()
	var available_stats = upgrade_info.keys()
	available_stats.shuffle()
	
	var stats_list = []
	
	# 4. Pick Stats Logic
	# For Weapons: Pick 'count' distinct stats
	# For Relics: We forced 'count' to 1 in config, so it picks the only stat with high multiplier
	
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
		var item = data["item_ref"]
		var stats_list = data["stats"]
		
		for stat_entry in stats_list:
			item.apply_upgrade(stat_entry["type"], stat_entry["value"])
			
		print("Applied ", data["rarity"], " Upgrade to ", item.name)
