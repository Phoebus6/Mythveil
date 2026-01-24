extends Area2D

var level = 1
var damage = 8
var speed = 600.0
var max_distance = 1000.0
var crit_chance = 0.0
var crit_damage = 0.0

# --- ROOT LOGIC ---
# 1.0 = 100% Slow = Root
var slow_amount = 1.0 
var slow_duration = 3.0 
# ------------------

var direction = Vector2.ZERO
var distance_traveled = 0.0
var hit_enemies = [] 
var has_hit_target = false 
# -----------------

@onready var sprite = $Sprite2D
@onready var collision = $CollisionShape2D

func _ready():
	add_to_group("attack")
	rotation = direction.angle()
	
	# --- CALCULATE CRIT ON SPAWN ---
	# Since this arrow hits once, we decide NOW if it is a crit.
	# The Hurtbox will just read 'damage' and get the big number.
	if randf() < crit_chance:
		var multiplier = 2.0 + crit_damage
		damage *= multiplier
		# Optional: Make it look different?
		modulate = Color(2, 2, 2) # Make it glow bright!
		scale *= 1.2

func _physics_process(delta):
	var movement = direction * speed * delta
	position += movement
	distance_traveled += movement.length()
	
	if distance_traveled >= max_distance:
		queue_free()

func can_hit_enemy(enemy_id) -> bool:
	# 1. If we already decided we hit someone this frame, say NO to everyone else
	if has_hit_target:
		return false
		
	return not hit_enemies.has(enemy_id)

func enemy_hit(_charge := 1, enemy_id = null):
	# 2. Double check just in case
	if has_hit_target:
		return

	if enemy_id != null:
		# 3. Lock the latch immediately
		has_hit_target = true 
		
		hit_enemies.append(enemy_id)
		queue_free()
