extends StaticBody2D
class_name InteractiveStructure

@onready var prompt_ui = $InteractionUI
var player_in_range = null
var is_active = true

func _ready():
	prompt_ui.visible = false
	$InteractionArea.body_entered.connect(_on_body_entered)
	$InteractionArea.body_exited.connect(_on_body_exited)

func _input(event):
	if not is_active: return
	if player_in_range and event.is_action_pressed("interact"): # 'E' key
		trigger_interaction()

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_in_range = body
		prompt_ui.visible = true

func _on_body_exited(body):
	if body == player_in_range:
		player_in_range = null
		prompt_ui.visible = false

# Override this in child scripts!
func trigger_interaction():
	print("Base interaction triggered")
	disable_structure()

func disable_structure():
	is_active = false
	prompt_ui.visible = false
	modulate = Color.GRAY # Visual feedback that it's used
