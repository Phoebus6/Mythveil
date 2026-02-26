extends InteractiveStructure

var buff_duration = 20.0
var speed_bonus = 0.5 # 50%
var buff_timer: Timer
var target = null

func _ready():
	super._ready()
	buff_timer = Timer.new()
	buff_timer.one_shot = true
	buff_timer.timeout.connect(_on_buff_end)
	add_child(buff_timer)

func trigger_interaction():
	if not player_in_range: return
	target = player_in_range
	
	var roll = randi() % 100
	print("Number: ", roll)
	if roll <= 49:
		target.movement_speed_modifier += speed_bonus
		print("Speed Buff Applied!")
		buff_timer.start(buff_duration)
	else:
		target.add_gold(20)
		print("Got gold yay!")
	
	
	
	# Disable Interaction (but keep object alive for timer)
	super.disable_structure()

func _on_buff_end():
	if is_instance_valid(target):
		target.movement_speed_modifier -= speed_bonus
		print("Speed Buff Ended.")
