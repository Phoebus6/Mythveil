extends Button 

signal clicked

@onready var lbl_title = $HBoxContainer/Title
@onready var lbl_desc = $HBoxContainer/Description
@onready var lbl_cost = $HBoxContainer/Cost

func setup(data: ShrineOptionData):
	lbl_title.text = data.title
	lbl_desc.text = data.description
	
	# Handling Colors
	if data.is_curse:
		lbl_title.modulate = Color.RED
	else:
		lbl_title.modulate = Color.WHITE
		
	# Handling Costs (Future Proofing)
	if data.cost_amount > 0:
		lbl_cost.text = "Cost: %d %s" % [data.cost_amount, _get_cost_name(data.cost_type)]
		# Logic to disable button if player can't afford it goes here
	else:
		lbl_cost.text = ""

func _get_cost_name(type):
	match type:
		1: return "Gold"
		2: return "HP"
		3: return "Max HP"
		_: return ""

func _on_pressed():
	clicked.emit()
