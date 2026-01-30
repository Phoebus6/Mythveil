extends CanvasLayer

@onready var ui_root = $"." # Or whatever your main container is named
@onready var nikes_blessing = get_tree().get_first_node_in_group("player").get_node("NikesBlessing")

@onready var buttons = [
	$HBoxContainer/RedCard/Button,
	$HBoxContainer/OrangeCard/Button,
	$HBoxContainer/YellowCard/Button,
	$HBoxContainer/GreenCard/Button,
	$HBoxContainer/BlueCard/Button,
	$HBoxContainer/PurpleCard/Button
]

func _ready():
	# Start hidden
	ui_root.visible = false
	
	for i in range(buttons.size()):
		var btn = buttons[i]
		# Bind the index (0=Red, 1=Orange...) to the function
		btn.pressed.connect(_on_blessing_button_pressed.bind(i))

func _input(event):
	if event.is_action_pressed("nikes_blessing_menu"):
		if get_tree().paused and not ui_root.visible:
			return # Someone else (Level Up) paused the game. Do not open.
			
		toggle_menu()

func toggle_menu():
	var new_state = !ui_root.visible
	ui_root.visible = new_state
	get_tree().paused = new_state
	
	if new_state:
		update_button_states() # Check charges when opening

func update_button_states():
	if not nikes_blessing: return
	
	# Check charges and disable buttons if < 100
	var charges = [
		nikes_blessing.charge_red,
		nikes_blessing.charge_orange,
		nikes_blessing.charge_yellow,
		nikes_blessing.charge_green,
		nikes_blessing.charge_blue,
		nikes_blessing.charge_purple
	]
	
	for i in range(buttons.size()):
		buttons[i].disabled = (charges[i] < 100.0)

func _on_blessing_button_pressed(index):
	# Call the manager to activate the skill
	var success = nikes_blessing.try_activate_blessing(index)
	
	if success:
		print("Blessing Activated: ", index)
		toggle_menu() # Close UI and Resume Game
	else:
		print("Not enough charge!")
