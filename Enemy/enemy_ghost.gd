extends "res://Enemy/enemy.gd"

enum State { SOLID, GHOST }
var current_state = State.SOLID

# Settings
@export var solid_duration = 3.0
@export var ghost_duration = 6.0
@export var ghost_speed_mult = 0.5

@onready var hurtbox_col = $HurtBox/CollisionShape2D
var phase_timer: Timer

func _ready():
	super._ready()
	
	phase_timer = Timer.new()
	phase_timer.one_shot = true
	phase_timer.timeout.connect(_on_phase_timeout)
	add_child(phase_timer)
	
	become_solid() # Start solid

func _physics_process(_delta):
	# Keep normal movement logic (reuse base)
	knockback = knockback.move_toward(Vector2.ZERO, knockback_recovery)
	var direction = global_position.direction_to(player.global_position)
	
	# Determine speed based on state
	var speed_mult = 1.0
	if current_state == State.GHOST:
		speed_mult = ghost_speed_mult
		
	velocity = direction * movement_speed * speed_modifier * speed_mult
	velocity += knockback
	move_and_slide()
	
	if velocity.x > 0.1: sprite.flip_h = true
	elif velocity.x < -0.1: sprite.flip_h = false

func become_solid():
	current_state = State.SOLID
	
	# Enable Hurtbox
	hurtbox_col.call_deferred("set", "disabled", false)
	
	# Visuals: Normal
	modulate.a = 1.0 # Fully Opaque
	modulate = Color.WHITE
	
	phase_timer.start(solid_duration)

func become_ghost():
	current_state = State.GHOST
	
	# Disable Hurtbox (Invincible)
	hurtbox_col.call_deferred("set", "disabled", true)
	
	# Visuals: Ghostly
	modulate.a = 0.5 # Transparent
	modulate = Color(0.5, 0.5, 1.0, 0.5) # Blue tint
	
	phase_timer.start(ghost_duration)

func _on_phase_timeout():
	if current_state == State.SOLID:
		become_ghost()
	else:
		become_solid()

# Override the base take_damage function
func take_damage(amount: float, crit_chance: float = 0.0, crit_damage: float = 0.0):
	if current_state == State.GHOST:
		return # IGNORE DAMAGE
		
	# Otherwise, pass it to the normal logic
	super.take_damage(amount, crit_chance, crit_damage)

# Override the apply_slow/weaken functions if you want ghosts to be immune to CC too!
func apply_slow(amount, duration):
	if current_state == State.GHOST: return
	super.apply_slow(amount, duration)
