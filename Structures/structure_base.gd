extends StaticBody2D
class_name InteractiveStructure

# --- NEW: Export Array for Inspector Editing ---
@export var options: Array[ShrineOptionData] = []
@export_multiline var flavor_text: String = "Description..."
@export var title: String = "Structure Name"

var player_in_range = null
var is_active = true

func _ready():
	$InteractionArea.body_entered.connect(_on_body_entered)
	$InteractionArea.body_exited.connect(_on_body_exited)

func _input(event):
	if not is_active: return
	if player_in_range and event.is_action_pressed("interact"):
		trigger_interaction()

# --- THE BIG CHANGE ---
func trigger_interaction():
	# Instead of handling UI here, we hand off to the Manager
	StructureUIManager.open(self, title, flavor_text, options)

# This is called BACK by the Manager when a button is clicked
func handle_choice(option_id: String):
	print("Base class choice: ", option_id)
	# Child scripts (e.g. shrine_of_blood.gd) will override this
	disable_structure()

func disable_structure():
	is_active = false
	modulate = Color.GRAY

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_in_range = body

func _on_body_exited(body):
	if body == player_in_range:
		player_in_range = null
