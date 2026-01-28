extends Node

# Charge values (0.0 to 100.0)
var charge_red = 0.0
var charge_orange = 0.0
var charge_yellow = 0.0
var charge_green = 0.0
var charge_blue = 0.0
var charge_purple = 0.0

@onready var green_timer = Timer.new()
var green_active = false
var green_duration = 8.0
var green_regen_rate = 5.0 # HP per second

@onready var blue_aura = $BlueAura
var blue_active = false
var blue_duration = 6.0
var blue_damage = 5.0
var blue_tick_timer = 0.0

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
	
	green_timer.one_shot = true
	green_timer.timeout.connect(_on_green_end)
	add_child(green_timer)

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
	
	if green_active:
		player.heal(green_regen_rate * delta)
	
	if blue_active:
		# Manual Damage Tick Logic
		blue_tick_timer -= delta
		if blue_tick_timer <= 0:
			blue_tick_timer = 0.5 # Tick every 0.5s
			pulse_blue_damage()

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


func activate_green():
	if charge_green < 100: return
	
	charge_green = 0.0
	green_active = true
	
	player.heal(50)
	player.temp_damage_reduction += 0.2 # +20% Resistance
	
	green_timer.start(green_duration)
	print("Green Blessing Active!")

func _on_green_end():
	green_active = false
	player.temp_damage_reduction -= 0.2 # Remove Buff
	print("Green Blessing Ended")

func activate_blue():
	if charge_blue < 100: return
	charge_blue = 0.0
	blue_active = true
	
	# Enable Aura
	blue_aura.monitoring = true
	blue_aura.visible = true
	
	# Start Duration Timer (reuse a timer or create one)
	get_tree().create_timer(blue_duration).timeout.connect(_on_blue_end)

func pulse_blue_damage():
	# Get all enemies currently in the aura
	var enemies = blue_aura.get_overlapping_bodies() # or areas depending on setup
	for body in enemies:
		if body.is_in_group("enemy"):
			# Apply Damage
			if body.has_method("take_damage"):
				body.take_damage(blue_damage)
			
			# Apply Debuffs (Slow/Weaken)
			# Assuming enemy has these functions from our previous work
			if body.has_method("apply_slow"):
				body.apply_slow(0.4, 1.0) # 40% Slow, refreshed every tick
			if body.has_method("apply_weaken"):
				body.apply_weaken(0.2, 1.0) # -20% Damage dealt

func _on_blue_end():
	blue_active = false
	blue_aura.monitoring = false
	blue_aura.visible = false
