extends "res://Structures/structure_base.gd"

func handle_choice(id):
	if id == "heal":
		print("Healing Player!")
		player_in_range.heal(30)
		super.disable_structure()
