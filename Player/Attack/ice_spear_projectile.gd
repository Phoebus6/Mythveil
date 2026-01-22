extends Area2D

var level := 1
var hp := 1
var speed := 100.0
var damage := 5
var knockback_amount := 100
var attack_size := 1.0
var target := Vector2.ZERO
var direction := Vector2.ZERO
var hit_enemies := []

@onready var viewport_size = get_viewport_rect().size
const CULL_MARGIN = 100  # Extra pixels before culling

func _ready():
	add_to_group("attack")
	
	if target != Vector2.ZERO:
		direction = global_position.direction_to(target)
		rotation = direction.angle() + deg_to_rad(135)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	var camera = get_viewport().get_camera_2d()
	if camera:
		var camera_rect = Rect2(
			camera.get_screen_center_position() - get_viewport_rect().size / 2,
			get_viewport_rect().size
		)
		if not camera_rect.grow(CULL_MARGIN).has_point(global_position):
			queue_free()

func can_hit_enemy(enemy_id) -> bool:
	return not hit_enemies.has(enemy_id)

func enemy_hit(charge := 1, enemy_id = null):
	if enemy_id != null:
		hit_enemies.append(enemy_id)
	hp -= charge
	
	if hp <= 0:
		queue_free()

func _on_timer_timeout():
	queue_free()
