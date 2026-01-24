extends ColorRect

signal selected_upgrade(upgrade_data)

var mouse_over = false
var upgrade_data = null

# Ensure these match the node names in your Scene Tree!
@onready var lbl_name = $LabelName
@onready var lbl_description = $LabelDesc
@onready var lbl_level = $LabelLevel
@onready var lbl_rarity = $LabelRarity

func _ready():
	pass

func _input(event):
	if event.is_action("click"):
		if mouse_over == true:
			# Pass the full data dictionary back to the UI
			selected_upgrade.emit(upgrade_data)

# This function is called by GUILayer to fill in the info
func set_upgrade_data(data):
	upgrade_data = data
	
	# NEW ITEM LOGIC
	if "new_" in data["card_type"]:
		lbl_name.text = data["name"]
		lbl_description.text = data["description"]
		lbl_rarity.text = "New!"
		color = Color("ff9900")
		return

	# UPGRADE LOGIC
	var item = data["item_ref"] # <--- Updated Key
	
	# Handle Name (Check if it's a Weapon or Relic)
	if "item_name" in item:
		lbl_name.text = item.item_name
	else:
		lbl_name.text = item.name.replace("Weapon", "").replace("_", " ")
	
	# 2. Set Description (Loop through ALL stats)
	var description_text = ""
	
	# The manager sends "stats": [ {type: ..., value: ...}, {type: ..., value: ...} ]
	var stats_list = data["stats"] 
	
	for stat_entry in stats_list:
		# Convert Enum to String
		var stat_key = stat_entry["type"]
		var stat_name = GameEnums.Stat.keys()[stat_key]
		stat_name = stat_name.replace("_", " ")
		
		# Format Value
		var val_str = str(snapped(stat_entry["value"], 0.01))
		
		# Append to text with a new line
		description_text += "+%s %s\n" % [val_str, stat_name]
	
	lbl_description.text = description_text
	
	# 3. Set Rarity & Colors
	var rarity = data["rarity"]
	lbl_rarity.text = rarity
	
	match rarity:
		"Common":
			color = Color("808080") # Grey
		"Uncommon":
			color = Color("4caf50") # Green
		"Rare":
			color = Color("2196f3") # Blue
		"Epic":
			color = Color("9c27b0") # Purple
		"Legendary":
			color = Color("ffeb3b") # Gold

func _on_mouse_entered() -> void:
	mouse_over = true

func _on_mouse_exited() -> void:
	mouse_over = false
