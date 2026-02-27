extends CanvasLayer

@onready var container = %OptionsContainer
@onready var title_label = %TitleLabel
@onready var flavor_label = %FlavorLabel
@onready var button_scene = preload("res://button.tscn")

var current_callback_target = null

func _ready():
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# FORCE RESET LAYOUT
	if $Control:
		$Control.set_anchors_preset(Control.PRESET_FULL_RECT)
		$Control.position = Vector2.ZERO

func open(target, title_text: String, flavor: String, options_list: Array[ShrineOptionData]):
	print("Opening UI with ", options_list.size(), " options.")
	current_callback_target = target
	title_label.text = title_text # Set the title!
	flavor_label.text = flavor
	
	# Clear old buttons only (ignore internal labels)
	for child in container.get_children():
		if child is Button:
			child.queue_free()
	
	# Build new
	for option in options_list:
		var btn = button_scene.instantiate()
		container.add_child(btn)
		
		# Configure the complex button (Title, Desc, Cost)
		btn.setup(option)
		
		# Connect click
		btn.clicked.connect(_on_option_selected.bind(option.id))
	
	visible = true
	get_tree().paused = true

func _on_option_selected(id):
	# 1. Feedback (Sound/Visual)
	# play_select_sound()
	
	# 2. Hand logic back to the shrine
	if current_callback_target:
		current_callback_target.handle_choice(id)
	
	# 3. Close
	visible = false
	get_tree().paused = false
