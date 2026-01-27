extends Node

# Charge values (0.0 to 100.0)
var charge_red = 0.0
var charge_orange = 0.0
var charge_yellow = 0.0
var charge_green = 0.0
var charge_blue = 0.0
var charge_purple = 0.0

# Settings
var damage_free_timer = 0.0 # Tracks how long since last hit (for Green)

@onready var player = get_parent() # Assumes this is a child of Player

func _ready():
	# 1. Connect RED (Global Signal)
	GameEvents.enemy_died.connect(_on_enemy_died)
	
	# 2. Connect YELLOW and BLUE (Player Signals)
	if player:
		player.exp_collected.connect(_on_exp_collected)
		player.player_hit.connect(_on_player_hit)

func _physics_process(delta):
	if not is_instance_valid(player): return
	
	# --- ORANGE (Moving) vs PURPLE (Standing) ---
	if player.velocity.length() > 0:
		# Moving: Charge Orange
		charge_orange += 5.0 * delta 
	else:
		# Standing Still: Charge Purple
		charge_purple += 5.0 * delta
	
	# --- GREEN (Not taking damage) ---
	damage_free_timer += delta
	if damage_free_timer > 5.0: # Charge if safe for 5 second
		charge_green += 3.0 * delta
		
	# Clamp all values to 100
	clamp_charges()

# --- TRIGGER CALLBACKS ---

func _on_enemy_died(_pos):
	# RED Trigger
	charge_red += 2.0 # Adjust value for balance
	clamp_charges()

func _on_exp_collected(amount):
	# YELLOW Trigger
	charge_yellow += amount * 0.5 # Scale based on XP amount
	clamp_charges()

func _on_player_hit(damage):
	# BLUE Trigger (Gain charge on hit)
	charge_blue += damage * 2.0 
	
	# GREEN Trigger (Reset safety timer)
	damage_free_timer = 0.0
	
	clamp_charges()

func clamp_charges():
	charge_red = min(charge_red, 100.0)
	charge_orange = min(charge_orange, 100.0)
	charge_yellow = min(charge_yellow, 100.0)
	charge_green = min(charge_green, 100.0)
	charge_blue = min(charge_blue, 100.0)
	charge_purple = min(charge_purple, 100.0)
	
	# Optional: Print for debug
	print("Red: ", charge_red, " | Orange: ", charge_orange)
	print("Yellow: ", charge_yellow, " | Green: ", charge_green)
	print("Blue: ", charge_blue, " | Purple: ", charge_purple)
