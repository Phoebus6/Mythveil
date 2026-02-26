extends Node

signal level_up(new_level)
signal experience_changed(current_exp, required_exp)

var experience := 0
var experience_level := 1
var collected_experience := 0
var pending_level_ups := []  # Queue of levels to show UI for
var exp_cap := 0.0

func _ready():
	add_to_group("experience_manager")

func calculate_experience(gem_exp: int):
	var exp_required = calculate_experience_cap()
	collected_experience += gem_exp
	
	# Handle multiple level ups
	while experience + collected_experience >= exp_required:
		collected_experience -= exp_required - experience
		experience_level += 1
		experience = 0
		exp_required = calculate_experience_cap()
		
		# Add to pending queue instead of emitting immediately
		pending_level_ups.append(experience_level)
	
	# Add remaining experience
	experience += collected_experience
	collected_experience = 0
	
	emit_signal("experience_changed", experience, calculate_experience_cap())
	
	# Emit the first pending level up (if any)
	if pending_level_ups.size() > 0:
		var next_level = pending_level_ups.pop_front()
		emit_signal("level_up", next_level)

func on_level_up_ui_closed():
	print("on_level_up_ui_closed called. Pending levels: ", pending_level_ups.size())
	
	# Check if there are more level ups pending
	if pending_level_ups.size() > 0:
		var next_level = pending_level_ups.pop_front()
		print("Emitting next level up: ", next_level)
		emit_signal("level_up", next_level)
	else:
		print("No more pending level ups")

func calculate_experience_cap() -> float:
	exp_cap = experience_level
	if experience_level < 20:
		exp_cap = ( experience_level * 7 ) / 2.0
	elif experience_level < 40:
		exp_cap = ( 95 + (experience_level - 19) * 15 ) / 2.0
	else:
		exp_cap = ( 255 + (experience_level - 39) * 25 ) / 2.0
	return exp_cap

func get_current_level() -> int:
	return experience_level

func get_current_experience() -> float:
	return experience
