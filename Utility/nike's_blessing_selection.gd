extends CanvasLayer

@onready var ui_root = $"." # Or whatever your main container is named

func _ready():
	# Start hidden
	ui_root.visible = false

func _input(event):
	if event.is_action_pressed("nikes_blessing_menu"): # TAB
		toggle_menu()

func toggle_menu():
	# Flip the state
	var new_state = !ui_root.visible
	
	ui_root.visible = new_state
	get_tree().paused = new_state # FREEZE THE GAME
	
	# Optional: Play open/close sound
	
func _on_blessing_button_pressed(blessing_id):
	# Logic to select the blessing goes here...
	print("Picked Blessing: ", blessing_id)
	
	# Close the menu
	toggle_menu()
