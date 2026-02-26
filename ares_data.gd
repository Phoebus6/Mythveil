extends Node

# --- CONFIG ---
@export var god_name = "Ares"
@export var base_hp := 90.0
@export var base_speed := 50.0
@export var starting_weapon = preload("res://Player/Attack/bloodlust_weapon.tscn")
#@export var portrait = preload("res://Assets/Portraits/ares.png") # Optional

# --- PASSIVE: WARCRY ---
var fervor_stacks = 0
var max_stacks = 50
var damage_per_stack = 0.02 # 2%
var armor_per_stack = 0.01 # 1%
var current_might_bonus = 0.0
var current_armor_bonus = 0.0
var decay_amount = 10

@onready var decay_delay_timer = $DecayDelayTimer
@onready var decay_tick_timer = $DecayTickTimer
var player = null

func init(_player):
	player = _player
	
	player.max_hp = base_hp
	player.hp = base_hp
	player.movement_speed = base_speed # Assuming you have this var
	player.add_weapon(starting_weapon)
	
	
	GameEvents.enemy_died.connect(_on_enemy_killed)
	decay_tick_timer.timeout.connect(_on_decay_tick)
	
	
	
	
	
	print("Ares Initialized")

func _physics_process(_delta):
	if not is_instance_valid(player): return
	
	# Check Movement
	if player.velocity.length() > 0:
		# Moving: Reset decay timer
		decay_delay_timer.start() # Resets to 3.0s
		if not decay_tick_timer.is_stopped():
			decay_tick_timer.stop()
	else:
		# Stopped: Wait for delay, then start ticking
		if decay_delay_timer.is_stopped() and decay_tick_timer.is_stopped():
			decay_tick_timer.start()

func _on_enemy_killed(_pos):
	if fervor_stacks < max_stacks:
		add_stack(1)

func _on_decay_tick():
	if fervor_stacks > 0:
		remove_stack(decay_amount)
	else:
		decay_tick_timer.stop()

func add_stack(amount):
	fervor_stacks = min(fervor_stacks + amount, max_stacks)
	update_player_stats()
	print("Fervor: ", fervor_stacks)

func remove_stack(amount):
	fervor_stacks = max(fervor_stacks - amount, 0)
	update_player_stats()
	print("Fervor Decayed: ", fervor_stacks)

func update_player_stats():
	if not is_instance_valid(player): return
	
	# 1. Calculate Target Bonus
	var target_might = fervor_stacks * damage_per_stack
	var target_armor = fervor_stacks * armor_per_stack
	
	# 2. Calculate Delta (Difference)
	var might_diff = target_might - current_might_bonus
	var armor_diff = target_armor - current_armor_bonus
	
	# 3. Apply Delta to Player
	# Assuming player uses 'damage_modifier' and 'temp_damage_reduction' variables
	if "damage_modifier" in player:
		player.damage_modifier += might_diff
		
	if "temp_damage_reduction" in player:
		player.temp_damage_reduction += armor_diff
	
	# 4. Update Trackers
	current_might_bonus = target_might
	current_armor_bonus = target_armor
	
	player.stats_updated.emit()
