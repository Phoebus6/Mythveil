extends InteractiveStructure

func _ready():
	super._ready() # In case base class needs it
	title = "Shrine of Blood"
	flavor_text = "A dark altar demands a sacrifice."
	
	var opt1 = ShrineOptionData.new()
	opt1.id = "accept"
	opt1.title = "Blood Pact"
	opt1.description = "Sacrifice HP for +30% Damage."
	opt1.is_curse = true
	
	var opt2 = ShrineOptionData.new()
	opt2.id = "leave"
	opt2.title = "Leave"
	opt2.description = "Walk away."
	
	var typed_opts: Array[ShrineOptionData] = []
	typed_opts.append(opt1)
	typed_opts.append(opt2)
	options = typed_opts

func handle_choice(id: String):
	if id == "accept":
		if player_in_range and player_in_range.hp > 10:
			# Reusing the existing logic for getting hurt
			player_in_range._on_hurt_box_hurt(25, 0, 0)
			player_in_range.damage_modifier += 0.30
			print("Blood Sacrifice Accepted!")
			disable_structure()
		else:
			print("Not enough HP!")
	elif id == "leave":
		print("Left Shrine of Blood")
