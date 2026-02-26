extends "res://Enemy/enemy.gd"

# --- STATES ---
enum State { CHASE, PREPARE, CHARGE, COOLDOWN }
var current_state = State.CHASE

# --- SETTINGS ---
@export var charge_prep_time: float = 2.0  # Stop and warn
@export var charge_duration: float = 2.0   # How long they dash
@export var charge_speed_mult: float = 4.0 # 4x Speed during charge
@export var charge_cooldown: float = 2.0   # Time between charges

var state_timer: Timer

func _ready():
	super._ready() # Run the base _ready (animation setup etc)
	
	# Setup internal timer
	state_timer = Timer.new()
	state_timer.one_shot = true
	state_timer.timeout.connect(_on_state_timer_timeout)
	add_child(state_timer)
	
	# Start the loop
	start_chase()

# OVERRIDE the base physics process
func _physics_process(_delta):
	# Calculate Knockback (Keep base logic)
	knockback = knockback.move_toward(Vector2.ZERO, knockback_recovery)
	
	match current_state:
		State.CHASE:
			# Normal movement (Use base logic or copy minimal part)
			var direction = global_position.direction_to(player.global_position)
			velocity = direction * movement_speed * speed_modifier
			velocity += knockback
			# Check distance? Or just rely on timer to trigger charge?
			# For now, let's just trigger charge cycle randomly or on timer
			
		State.PREPARE:
			velocity = Vector2.ZERO
			velocity += knockback
			
		State.CHARGE:
			pass 
			
		State.COOLDOWN:
			# Move slowly or normal speed while tired
			var direction = global_position.direction_to(player.global_position)
			velocity = direction * (movement_speed * 0.8) * speed_modifier
			velocity += knockback
	
	move_and_slide()
	
	# Flip sprite (Reuse logic)
	if velocity.x > 0.1: sprite.flip_h = true
	elif velocity.x < -0.1: sprite.flip_h = false

# --- STATE LOGIC ---

func start_chase():
	current_state = State.CHASE
	# Charge after 3-5 seconds of chasing
	state_timer.start(randf_range(3.0, 5.0))

func start_prepare():
	current_state = State.PREPARE
	# Indicate attack (e.g. Turn Red)
	modulate = Color(0.835, 0.149, 1.0, 1.0) 
	state_timer.start(charge_prep_time)

func start_charge():
	current_state = State.CHARGE
	modulate = Color(0.603, 0.0, 0.173, 1.0)
	
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	set_collision_layer_value(3, false)
	set_collision_mask_value(3, false)
	
	# Lock direction towards player NOW
	var dir = global_position.direction_to(player.global_position)
	velocity = dir * movement_speed * charge_speed_mult
	
	state_timer.start(charge_duration)

func start_cooldown():
	current_state = State.COOLDOWN
	modulate = Color.WHITE # Reset Color
	
	set_collision_layer_value(1, true)
	set_collision_mask_value(1, true)
	set_collision_layer_value(3, true)
	set_collision_mask_value(3, true)
	
	state_timer.start(charge_cooldown)

func _on_state_timer_timeout():
	match current_state:
		State.CHASE:
			start_prepare()
		State.PREPARE:
			start_charge()
		State.CHARGE:
			start_cooldown()
		State.COOLDOWN:
			start_chase()
