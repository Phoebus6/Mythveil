extends CanvasLayer

@onready var experience_bar: TextureProgressBar = %ExperienceBar
@onready var label_level: Label = %LabelLevel
@onready var level_up: Panel = %LevelUp
@onready var upgrade_options: VBoxContainer = %UpgradeOptions
@onready var sound_level_up: AudioStreamPlayer = $GUI/LevelUp/Sound_LevelUp
@onready var item_options = preload("res://Utility/item_option.tscn")
@onready var health_bar = %HealthBar
@onready var gold_label = $HBoxContainer/GoldLabel


var experience_manager = null
var level_up_hidden_position = Vector2(220, -300)  # Off-screen position
var level_up_shown_position = Vector2(220, 50)     # On-screen position
var time_elapsed = 0.0

var bonus_levels_queued = 0

func _ready():
	experience_manager = get_tree().get_first_node_in_group("experience_manager")
	if experience_manager:
		experience_manager.experience_changed.connect(_on_experience_changed)
		experience_manager.level_up.connect(_on_level_up)
	
	# Initialize panel off-screen
	level_up.position = level_up_hidden_position
	level_up.visible = false
	
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.gold_updated.connect(_on_gold_updated)
		
	_on_gold_updated(0)

func _process(delta):
	if get_tree().paused: return
	
	time_elapsed += delta
	update_timer_display()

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
	# 1. ALWAYS Apply the upgrade the player just clicked
	UpgradeManager.apply_upgrade(upgrade_data)
	
	# 2. CHECK FOR BONUS (Zeus Logic)
	if bonus_levels_queued > 0:
		bonus_levels_queued -= 1
		print("Granting Bonus Level Up! Remaining: ", bonus_levels_queued)
		
		# Refresh the UI for the new choice
		show_bonus_options()
		
		# CRITICAL: Return here so we don't close the menu
		return
	
	# 3. IF NO BONUS, Close the Menu (Original Logic)
	var tween = level_up.create_tween()
	tween.tween_property(level_up, "position", level_up_hidden_position, 0.2).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	await tween.finished
	
	level_up.visible = false
	get_tree().paused = false
	
	if experience_manager:
		experience_manager.on_level_up_ui_closed()

# New Helper Function to redraw cards without closing menu
func show_bonus_options():
	sound_level_up.play()
	
	# Clear old options
	for child in upgrade_options.get_children():
		child.queue_free()
	
	# Timer so it doesnt fucking double click aaa I lost so many time with this
	await get_tree().create_timer(0.3).timeout
	
	# Generate new options
	var options_data = UpgradeManager.get_level_up_options(3)
	
	for card_data in options_data:
		var option_choice = item_options.instantiate()
		upgrade_options.add_child(option_choice)
		
		option_choice.set_upgrade_data(card_data)
		option_choice.selected_upgrade.connect(upgrade_character)

func update_timer_display():
	var minutes = int(time_elapsed / 60)
	var seconds = int(time_elapsed) % 60
	
	# "%02d" forces "05" instead of "5"
	$TimerLabel.text = "%02d:%02d" % [minutes, seconds]
	
	# Optional: Win Condition
	if minutes >= 30:
		get_tree().quit()

func _on_player_health_changed(current, max_hp):
	if health_bar:
		health_bar.max_value = max_hp
		health_bar.value = current

func queue_bonus_level():
	bonus_levels_queued += 1

func _on_gold_updated(amount):
	if gold_label:
		gold_label.text = str(int(amount))
