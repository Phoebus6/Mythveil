extends Node2D

# Stats passed from Weapon
var damage = 5
var bounces_left = 0
var bounce_range = 80.0
var crit_chance = 0.0
var crit_damage = 0.0
var hit_history = [] # Stores Instance IDs of enemies hit in this chain

# Setup variables
var target_node: Node2D = null
var start_pos = Vector2.ZERO

# Visual Settings
var displacement = 20.0 # How jagged the line is
var segments = 6 # How many points in the line

@onready var line = $Line2D
@onready var anim = $AnimationPlayer

func _ready():
	# 1. Validation
	if not is_instance_valid(target_node):
		queue_free()
		return
	
	# 2. Draw the jagged line
	# We use 'to_local' because Line2D draws relative to this node's position
	var local_end_pos = to_local(target_node.global_position)
	create_lightning_geometry(Vector2.ZERO, local_end_pos)
	
	# 3. Visuals
	anim.play("flash")
	
	# 4. Damage
	apply_damage(target_node)
	
	# 5. Chain Logic
	if bounces_left > 0:
		# Add current victim to history so we don't bounce back to them
		hit_history.append(target_node.get_instance_id())
		call_deferred("chain_to_next")

func create_lightning_geometry(start: Vector2, end: Vector2):
	line.clear_points()
	line.add_point(start)
	
	var direction = (end - start).normalized()
	var distance = start.distance_to(end)
	
	for i in range(1, segments):
		# Calculate a point along the path
		var fraction = float(i) / float(segments)
		var center = start + (direction * distance * fraction)
		
		# Calculate perpendicular offset
		var perpendicular = Vector2(-direction.y, direction.x)
		var offset = perpendicular * randf_range(-displacement, displacement)
		
		line.add_point(center + offset)
	
	line.add_point(end)

func apply_damage(enemy):
	# Calculate Crit Here!
	var final_damage = damage
	var is_crit = false
	
	if randf() < crit_chance:
		# If crit_damage is 0.0 (bonus), we assume base is 2x. 
		# Or if crit_damage is total multiplier (e.g. 2.0), just multiply.
		# Assuming 'crit_damage' variable holds the BONUS (e.g. +0.5).
		# Base Crit is usually 2.0. So Total = 2.0 + Bonus.
		var total_mult = 2.0 + crit_damage
		final_damage *= total_mult
		is_crit = true
		# Optional: Spawn "CRIT!" text here later
	
	if enemy.has_method("_on_hurt_box_hurt"):
		# Pass final_damage instead of 'damage'
		enemy._on_hurt_box_hurt(final_damage, Vector2.ZERO, 0)

func chain_to_next():
	if not is_instance_valid(target_node): return
	
	var next_target = get_nearest_enemy_except_history(target_node.global_position)
	
	if next_target:
		# Load self to create the next link
		var next_link = load("res://Player/Attack/thunderbolt.tscn").instantiate()
		
		# Setup next link
		next_link.global_position = target_node.global_position # Start at current victim
		next_link.target_node = next_target
		
		# Pass Stats
		next_link.damage = damage
		next_link.crit_chance = crit_chance
		next_link.crit_damage = crit_damage
		next_link.bounce_range = bounce_range
		next_link.hit_history = hit_history.duplicate() # Pass the blacklist
		
		get_tree().current_scene.call_deferred("add_child", next_link)

func get_nearest_enemy_except_history(search_pos):
	var enemies = get_tree().get_nodes_in_group("enemies")
	var nearest = null
	var min_dist = INF
	
	for enemy in enemies:
		# Skip if already hit in this specific chain
		if hit_history.has(enemy.get_instance_id()):
			continue
			
		var dist = search_pos.distance_squared_to(enemy.global_position)
		
		if dist < min_dist and dist < (bounce_range * bounce_range):
			min_dist = dist
			nearest = enemy
			
	return nearest
