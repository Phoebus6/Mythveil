extends CanvasLayer

@onready var experience_bar: TextureProgressBar = %ExperienceBar
@onready var label_level: Label = %LabelLevel
@onready var level_up: Panel = %LevelUp
@onready var upgrade_options: VBoxContainer = %UpgradeOptions
@onready var sound_level_up: AudioStreamPlayer = $GUI/LevelUp/Sound_LevelUp
@onready var item_options = preload("res://Utility/item_option.tscn")

var experience_manager = null
var level_up_hidden_position = Vector2(220, -300)  # Off-screen position
var level_up_shown_position = Vector2(220, 50)     # On-screen position

func _ready():
	experience_manager = get_tree().get_first_node_in_group("experience_manager")
	if experience_manager:
		experience_manager.experience_changed.connect(_on_experience_changed)
		experience_manager.level_up.connect(_on_level_up)
	
	# Initialize panel off-screen
	level_up.position = level_up_hidden_position
	level_up.visible = false

func _on_experience_changed(current_exp: int, required_exp: int):
	experience_bar.max_value = required_exp
	experience_bar.value = current_exp

func _on_level_up(new_level: int):
	print("Showing level up UI for level: ", new_level)
	
	sound_level_up.play()
	label_level.text = str("Level ", new_level)
	
	# Reset position
	level_up.position = level_up_hidden_position
	level_up.visible = true
	
	# Animate in
	var tween = level_up.create_tween()
	tween.tween_property(level_up, "position", level_up_shown_position, 0.2).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN)
	tween.play()
	
	# Clear old options
	for child in upgrade_options.get_children():
		child.queue_free()
	
	# --- CHANGED SECTION ---
	# Generate 3 Unique Cards
		# 1. Get the list of 3 Unique Options at once
	var options_data = UpgradeManager.get_level_up_options(3)
	
	# 2. Loop through the data list
	for card_data in options_data:
		var option_choice = item_options.instantiate()
		upgrade_options.add_child(option_choice)
		
		option_choice.set_upgrade_data(card_data)
		option_choice.selected_upgrade.connect(upgrade_character)
	
	get_tree().paused = true

func upgrade_character(upgrade_data):
	# Animate out (Same as before)
	var tween = level_up.create_tween()
	tween.tween_property(level_up, "position", level_up_hidden_position, 0.2).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	await tween.finished
	
	level_up.visible = false
	get_tree().paused = false
	
	# --- CHANGED SECTION ---
	# Apply the upgrade logic via Manager
	UpgradeManager.apply_upgrade(upgrade_data)
	# -----------------------
	
	# Resume EXP flow
	if experience_manager:
		experience_manager.on_level_up_ui_closed()
