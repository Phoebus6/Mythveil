extends Area2D

var level = 1
var base_damage = 8.0
var speed = 600.0
var max_distance = 1000.0
var crit_chance = 0.0
var crit_damage = 0.0
var player_ref = null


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

func get_damage_payload(target_pos: Vector2) -> Dictionary:
	var current_dmg = base_damage
	var current_crit_chance = crit_chance
	if is_instance_valid(player_ref) and player_ref.is_in_group("artemis_hunter"):
		var distance = player_ref.global_position.distance_to(target_pos)
		var bonus_crit = distance * 0.001
		current_crit_chance += bonus_crit
		
	return {"amount": current_dmg, "crit_chance": current_crit_chance, "crit_damage": crit_damage}
