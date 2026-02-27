extends InteractiveStructure

func trigger_interaction():
	# Pass THIS object (self) so the UI calls handle_choice on us
	StructureUIManager.open(self, title, flavor_text, options)

func handle_choice(option_id: String):
	# Override this in child scripts
	print("Selected: ", option_id)
	_close_sequence()

func _close_sequence():
	# The UX Polish: Sound -> Wait -> Close
	# $AudioStreamPlayer.play()
	# await get_tree().create_timer(0.5).timeout
	super.disable_structure()
