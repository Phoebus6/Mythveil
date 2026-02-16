extends Control


func _on_play_pressed():
	# For now, just load the game scene directly. 
	# Later, this will go to Character Select.
	get_tree().change_scene_to_file("res://Title/character_select.tscn")

func _on_quit_pressed():
	get_tree().quit()
