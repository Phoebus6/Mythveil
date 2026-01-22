extends Area2D

var level = 1
var damage = 4
var attack_size = 1.0
var hit_reset_interval = 1.0

var player_ref = null
var hit_enemies = []

@onready var collision_circle = $CollisionCircle
@onready var collision_north = $CollisionNorth
@onready var collision_south = $CollisionSouth
@onready var collision_east = $CollisionEast
@onready var collision_west = $CollisionWest
@onready var sprite = $Sprite2D

var hit_timer: Timer

func _ready():
	add_to_group("attack")
	
	# Setup the internal timer for the ticks
	hit_timer = Timer.new()
	hit_timer.wait_time = hit_reset_interval
	hit_timer.one_shot = false
	hit_timer.autostart = true
	hit_timer.timeout.connect(_on_hit_timer_timeout)
	add_child(hit_timer)
	
	update_stats()

func update_stats():
	scale = Vector2.ONE * attack_size
	
	# Update timer if interval changed
	if hit_timer:
		hit_timer.wait_time = hit_reset_interval

func _physics_process(delta):
	if is_instance_valid(player_ref):
		global_position = player_ref.global_position
		rotation += delta * 0.5
	else:
		queue_free()

func can_hit_enemy(enemy_id) -> bool:
	# Only allow hit if we haven't hit them *this tick* yet
	return not hit_enemies.has(enemy_id)

func enemy_hit(_charge := 1, enemy_id = null):
	if enemy_id != null:
		hit_enemies.append(enemy_id)

func _on_hit_timer_timeout():
	hit_enemies.clear()
	toggle_collisions(true)
	await get_tree().physics_frame
	toggle_collisions(false)

func toggle_collisions(is_disabled: bool):
	if collision_circle: collision_circle.set_deferred("disabled", is_disabled)
	if collision_north: collision_north.set_deferred("disabled", is_disabled)
	if collision_south: collision_south.set_deferred("disabled", is_disabled)
	if collision_east: collision_east.set_deferred("disabled", is_disabled)
	if collision_west: collision_west.set_deferred("disabled", is_disabled)
