extends CharacterBody2D

# --- STATS RECEIVED FROM WEAPON ---
var damage := 5.0
var attack_range := 100.0
var beams_per_shot := 1.0 
var projectile_speed := 600.0
var life_duration := 10.0
var move_speed: float = 10.0 

var player_ref = null
var beam_scene = preload("res://Player/Attack/argus_beam.tscn")

@onready var attack_timer = $AttackTimer
@onready var notifier = $VisibleOnScreenNotifier2D
# Note: You must add a Timer node named "DurationTimer" to the scene!
@onready var duration_timer = $DurationTimer 

func _ready():
	if not attack_timer.timeout.is_connected(_on_attack_timer_timeout):
		attack_timer.timeout.connect(_on_attack_timer_timeout)

	if not duration_timer.timeout.is_connected(queue_free):
		duration_timer.timeout.connect(queue_free)
	duration_timer.start()
	
	if not notifier.screen_exited.is_connected(_on_screen_exited):
		notifier.screen_exited.connect(_on_screen_exited)

func _physics_process(_delta):
	if not is_instance_valid(player_ref): return
	
	# Slow movement towards player
	var dir = global_position.direction_to(player_ref.global_position)
	velocity = dir * move_speed
	move_and_slide()

func _on_attack_timer_timeout():
	start_shooting_routine()

func start_shooting_routine():
	var count = int(beams_per_shot)
	if count < 1: count = 1
	
	for i in range(count):
		var target = get_nearest_enemy()
		
		if target:
			shoot_beam(target)
		else:
			break 
		
		if i < count - 1:
			await get_tree().create_timer(0.1).timeout

func shoot_beam(target):
	var beam = beam_scene.instantiate()
	beam.global_position = global_position
	beam.target_position = target.global_position # Ensure beam script has this var
	beam.damage = damage
	beam.speed = projectile_speed
	get_tree().current_scene.call_deferred("add_child", beam)

func get_nearest_enemy():
	var enemies = get_tree().get_nodes_in_group("enemies")
	var nearest = null
	var min_dist = INF
	
	for enemy in enemies:
		var dist = global_position.distance_to(enemy.global_position)
		if dist < min_dist and dist <= attack_range:
			min_dist = dist
			nearest = enemy
	return nearest

func _on_screen_exited():
	if is_instance_valid(player_ref):
		global_position = player_ref.global_position + Vector2(randf_range(-150, 150), randf_range(-150, 150))

# Call this from the weapon controller to recycle the eye
func refresh_eye(new_stats: Dictionary):
	
	# 2. Update Stats (In case player leveled up while this eye was alive)
	damage = new_stats["damage"]
	attack_range = new_stats["range"]
	beams_per_shot = new_stats["ammo"]
	projectile_speed = new_stats["speed"]
	life_duration = new_stats["duration"]
	
	# 3. Restart Life Timer
	duration_timer.start(life_duration)
	
	# 4. Reset Attack Timer (Optional, creates a "ready to fire" feel)
	# attack_timer.start(1.5)
