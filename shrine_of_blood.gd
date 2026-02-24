extends InteractiveStructure

func trigger_interaction():
	# 1. Logic
	if player_in_range.hp > 10:
		player_in_range._on_hurt_box_hurt(25, 0, 0)
		player_in_range.damage_modifier += 0.30 # Reward
		print("Blood Sacrifice Accepted!")
		
		# 2. Cleanup
		super.disable_structure()
	else:
		print("Not enough HP!")
