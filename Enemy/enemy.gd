extends CharacterBody2D

@export var movement_speed = 30.0
@export var hp = 10.0
@export var knockback_recovery = 1.5
@export var experience = 1
var knockback = Vector2.ZERO

# --- NEW VARIABLES ---
var speed_modifier = 1.0
var slow_timer: Timer
# ---------------------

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
	
	# --- NEW: Setup Slow Timer dynamically ---
	slow_timer = Timer.new()
	slow_timer.one_shot = true
	slow_timer.timeout.connect(_on_slow_timeout)
	add_child(slow_timer)
	# -----------------------------------------

func _physics_process(delta):
	knockback = knockback.move_toward(Vector2.ZERO, knockback_recovery)
	var direction = global_position.direction_to(player.global_position)
	
	# --- UPDATED: Apply Speed Modifier ---
	velocity = direction * movement_speed * speed_modifier
	velocity += knockback
	move_and_slide()
	
	if direction.x > 0.1:
		sprite.flip_h = true
	elif direction.x < -0.1:
		sprite.flip_h = false

# --- NEW FUNCTIONS ---
func apply_slow(amount: float, duration: float):
	# Amount should be between 0.0 and 1.0 (e.g. 0.2 is a 20% slow)
	speed_modifier = 1.0 - amount
	
	# Restart the timer. If already slowed, this extends the duration.
	slow_timer.start(duration)

func _on_slow_timeout():
	speed_modifier = 1.0
# ---------------------

func death():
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
	popup.set_values(damage, false) # 'false' for crit until we fix the pipeline
	get_tree().current_scene.call_deferred("add_child", popup)
	
	if hp <= 0:
		death()
