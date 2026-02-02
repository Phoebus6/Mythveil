extends CharacterBody2D

@export var movement_speed = 30.0
@export var hp = 10.0
@export var knockback_recovery = 1.5
@export var experience = 1
var knockback = Vector2.ZERO

# --- MODIFIERS ---
var speed_modifier = 1.0
var damage_output_modifier = 1.0 # The variable Hitbox reads!
var is_burning = false
var burn_damage_per_tick = 4.0 # Or scale with player stats
var burn_timer: Timer


var slow_timer: Timer
var weaken_timer: Timer
# -----------------

@onready var player = get_tree().get_first_node_in_group("player")
@onready var sprite: Sprite2D = $Sprite2D
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var loot_base = get_tree().get_first_node_in_group("loot")

var exp_gem = preload("res://Objects/experience_gem.tscn")
var damage_num_scene = preload("res://Utility/damage_number.tscn")

func _ready():
	anim.play("walk")
	var hurtbox = $HurtBox 
	if hurtbox and not hurtbox.hurt.is_connected(_on_hurt_box_hurt):
		hurtbox.hurt.connect(_on_hurt_box_hurt)
	
	# --- TIMERS ---
	slow_timer = Timer.new()
	slow_timer.one_shot = true
	slow_timer.timeout.connect(_on_slow_timeout)
	add_child(slow_timer)
	
	weaken_timer = Timer.new()
	weaken_timer.one_shot = true
	weaken_timer.timeout.connect(_on_weaken_timeout)
	add_child(weaken_timer)
	
	burn_timer = Timer.new()
	burn_timer.wait_time = 0.5 # Tick every half second
	burn_timer.timeout.connect(_on_burn_tick)
	add_child(burn_timer)
	# --------------

func _physics_process(delta):
	knockback = knockback.move_toward(Vector2.ZERO, knockback_recovery)
	var direction = global_position.direction_to(player.global_position)
	
	# Apply Slow
	velocity = direction * movement_speed * speed_modifier
	velocity += knockback
	move_and_slide()
	
	if direction.x > 0.1:
		sprite.flip_h = true
	elif direction.x < -0.1:
		sprite.flip_h = false

# --- DEBUFF FUNCTIONS ---
func apply_slow(amount: float, duration: float):
	speed_modifier = 1.0 - amount
	slow_timer.start(duration)
	# Optional: Visual (Blue)
	sprite.modulate = Color(0.8, 0.8, 1.0) 

func _on_slow_timeout():
	speed_modifier = 1.0
	# sprite.modulate = Color.WHITE

func apply_weaken(amount: float, duration: float):
	damage_output_modifier = 1.0 - amount
	weaken_timer.start(duration)
	# Optional: Visual (Grey/Purple)
	sprite.modulate = Color(0.7, 0.6, 0.8) 

func _on_weaken_timeout():
	damage_output_modifier = 1.0
	sprite.modulate = Color.WHITE

func apply_burn(duration: float, damage: float):
	if not is_burning:
		is_burning = true
		sprite.modulate = Color(1, 0.5, 0) # Orange Turn
	
	burn_damage_per_tick = damage
	burn_timer.start(0.5) # Start ticking
	
	# Optional: Set a duration timer to stop burning, 
	# OR just let it burn until death (simpler for Wrath Mode)
	get_tree().create_timer(duration).timeout.connect(func(): is_burning = false; sprite.modulate = Color.WHITE)

func _on_burn_tick():
	if is_burning:
		take_damage(burn_damage_per_tick)

# ------------------------

func death():
	if is_burning:
		var explosion = preload("res://Textures/Items/Nike's Blessings/redexplosion.tscn").instantiate()
		explosion.global_position = global_position
		explosion.damage = 6.0 # Explosion Damage
		get_tree().current_scene.call_deferred("add_child", explosion)
	
	var new_gem = exp_gem.instantiate()
	new_gem.global_position = global_position
	new_gem.experience = experience
	loot_base.call_deferred("add_child", new_gem)
	GameEvents.enemy_died.emit(global_position)
	queue_free()

func _on_hurt_box_hurt(damage, angle, knockback_amount):
	hp -= damage
	knockback = angle * knockback_amount
	
	var popup = damage_num_scene.instantiate()
	popup.position = global_position
	popup.set_values(damage, false)
	get_tree().current_scene.call_deferred("add_child", popup)
	
	if hp <= 0:
		death()

func take_damage(amount: float):
	hp -= amount
	
	
	
	print("Enemy took damage. Wrath Active: ", player.is_wrath_active)
	
	
	
	if player.is_wrath_active:
		apply_burn(3.0, 4.0)
	# Optional: Show damage number
	var popup = damage_num_scene.instantiate()
	popup.position = global_position
	popup.set_values(amount, false)
	get_tree().current_scene.call_deferred("add_child", popup)
	
	if hp <= 0:
		death()
