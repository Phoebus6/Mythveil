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

var blue_timer: Timer
@onready var blue_aura = $BlueAura
var blue_active = false
var blue_duration = 10.1
var blue_damage = 5.0
var blue_tick_timer = 0.0

var purple_timer: Timer
@onready var purple_aura = $PurpleAura
var purple_duration = 4.0

var red_timer: Timer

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
	
	red_timer = Timer.new()
	red_timer.one_shot = true
	red_timer.timeout.connect(_on_red_end)
	add_child(red_timer)
	
	blue_timer = Timer.new()
	blue_timer.one_shot = true
	blue_timer.timeout.connect(_on_blue_end)
	add_child(blue_timer)
	
	purple_timer = Timer.new()
	purple_timer.one_shot = true
	purple_timer.timeout.connect(_on_purple_end)
	add_child(purple_timer)
	
	
	
	#charge_blue = 100.0
	#charge_green = 100.0
	#charge_purple = 100.0
	#charge_red = 100.0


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
		if blue_aura:
			blue_aura.global_position = player.global_position
		blue_tick_timer -= delta
		if blue_tick_timer <= 0:
			blue_tick_timer = 2.0 # Tick every 2.0s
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
	charge_blue += damage * 3.0 
	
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

func try_activate_blessing(index: int) -> bool:
	match index:
		0: # RED
			if charge_red >= 100:
				activate_red()
				charge_red = 0.0
				return true
		1: # ORANGE
			if charge_orange >= 100:
				# activate_orange() # Not implemented yet
				charge_orange = 0.0
				return true
		2: # YELLOW
			if charge_yellow >= 100:
				# activate_yellow()
				charge_yellow = 0.0
				return true
		3: # GREEN
			if charge_green >= 100:
				activate_green()
				return true
		4: # BLUE
			if charge_blue >= 100:
				activate_blue()
				return true
		5: # PURPLE
			if charge_purple >= 100:
				activate_purple()
				return true
				
	return false

func activate_green():
	if charge_green < 100: return
	
	charge_green = 0.0
	green_active = true
	
	player.heal(50)
	player.temp_damage_reduction += 0.3 # +30% Resistance
	
	green_timer.start(green_duration)
	print("Green Blessing Active!")

func _on_green_end():
	green_active = false
	player.temp_damage_reduction -= 0.3 # Remove Buff
	print("Green Blessing Ended")

func activate_blue():
	if charge_blue < 100: return
	charge_blue = 0.0
	blue_active = true
	
	# Enable Aura
	blue_aura.monitoring = true
	blue_aura.visible = true
	blue_tick_timer = 0.0
	blue_timer.start(blue_duration)

func pulse_blue_damage():
	# Get all enemies currently in the aura
	var enemies = blue_aura.get_overlapping_bodies() # or areas depending on setup
	for body in enemies:
		if body.is_in_group("enemies"):
			# Apply Damage
			if body.has_method("take_damage"):
				body.take_damage(blue_damage)
			
			# Apply Debuffs (Slow/Weaken)
			# Assuming enemy has these functions from our previous work
			if body.has_method("apply_slow"):
				body.apply_slow(0.6, 3.0) # 60% Slow, refreshed every tick
			if body.has_method("apply_weaken"):
				body.apply_weaken(0.3, 3.0) # -30% Damage dealt

func _on_blue_end():
	blue_active = false
	blue_aura.monitoring = false
	blue_aura.visible = false

func activate_purple():
	if charge_purple < 100: return
	charge_purple = 0.0
	
	# 1. Enter Statue Mode
	player.is_statue_active = true
	player.damage_absorbed = 0.0 # Reset counter
	player.modulate = Color(0.5, 0, 1, 0.8) # Turn Purple/Ghostly
	
	purple_timer.start(purple_duration)

func _on_purple_end():
	print("Purple End! Releasing Shockwave: ", player.damage_absorbed)
	
	# 3. Release the Shockwave
	fire_purple_shockwave(player.damage_absorbed * 1.0) # 100% return
	
	# 4. Reset Player
	player.is_statue_active = false
	player.modulate = Color.WHITE

func fire_purple_shockwave(damage_amount):
	# Enable the Area2D for one frame to hit everything
	purple_aura.global_position = player.global_position
	purple_aura.visible = true
	purple_aura.monitoring = true
	
	# Get enemies
	# We need to wait a tiny bit for physics to register overlaps
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	var enemies = purple_aura.get_overlapping_bodies()
	for body in enemies:
		if body.is_in_group("enemy") or body.is_in_group("enemies"):
			# Deal Damage
			if body.has_method("take_damage"):
				body.take_damage(damage_amount)
			
			# Apply MASSIVE Knockback
			var dir = (body.global_position - player.global_position).normalized()
			if "knockback" in body:
				body.knockback = dir * 300.0 # Huge push
	
	# Hide Aura
	purple_aura.monitoring = false
	purple_aura.visible = false

func activate_red():
	if charge_red < 100: return
	charge_red = 0.0
	player.is_wrath_active = true
	red_timer.start(10.0)

func _on_red_end():
	player.is_wrath_active = false
