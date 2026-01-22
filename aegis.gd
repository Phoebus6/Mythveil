extends Area2D

var level = 1
var damage = 5
var knockback_amount = 30
var attack_size = 1.0
var ray_cooldown = 1.0
var orbit_radius = 80.0
var orbit_speed = 2.0

var player_ref = null
var orbit_angle = 0.0
var shield_index = 0
var total_shields = 1

var can_shoot_ray = true
var hit_enemies = {} 

@onready var sprite = $Sprite2D
@onready var collision = $CollisionShape2D
@onready var ray_cooldown_timer = $RayCooldownTimer
@onready var ray_scene = preload("res://Player/Attack/aegis_ray.tscn")

func _ready():
	add_to_group("attack")
	z_index = -1  # Behind player
	update_stats()
	
	ray_cooldown_timer.wait_time = ray_cooldown
	ray_cooldown_timer.one_shot = true
	ray_cooldown_timer.timeout.connect(_on_ray_cooldown_end)

func update_stats():
	match level:
		1:
			damage = 5
			knockback_amount = 30
			attack_size = 1.0
			ray_cooldown = 1.0
	
	scale = Vector2.ONE * attack_size

func setup_orbit(index: int, total: int):
	shield_index = index
	total_shields = total
	orbit_angle = (TAU / total) * index 

func _physics_process(delta):
	if not is_instance_valid(player_ref):
		queue_free()
		return
	
	orbit_angle += orbit_speed * delta
	var orbit_pos = player_ref.global_position + Vector2(
		cos(orbit_angle) * orbit_radius,
		sin(orbit_angle) * orbit_radius
	)
	global_position = orbit_pos
	
	rotation = orbit_angle + deg_to_rad(90)

func can_hit_enemy(enemy_id) -> bool:
	var now = Time.get_ticks_msec()
	
	if hit_enemies.has(enemy_id):
		if now - hit_enemies[enemy_id] < int(ray_cooldown * 1000):
			return false
	   
	return true



func enemy_hit(charge := 1, enemy_id = null):
	if enemy_id == null:
		return
	
	if not can_hit_enemy(enemy_id):
		return
	
	hit_enemies[enemy_id] = Time.get_ticks_msec()
	if not can_shoot_ray:
		return
	
	var enemy = instance_from_id(enemy_id)
	if is_instance_valid(enemy):
		shoot_ray(enemy)


func shoot_ray(target_enemy):
	can_shoot_ray = false
	ray_cooldown_timer.start()
	var ray = ray_scene.instantiate()
	get_tree().current_scene.call_deferred("add_child", ray)
	ray.global_position = global_position
	var outward_dir = (global_position - player_ref.global_position).normalized()
	ray.direction = outward_dir
	ray.rotation = outward_dir.angle()
	ray.damage = damage
	ray.knockback_amount = knockback_amount
	ray.level = level
	ray.initialize(true)



func _on_ray_cooldown_end():
	can_shoot_ray = true
