extends Node2D

@export var projectile_scene: PackedScene = preload("res://Player/Attack/ice_spear_projectile.tscn")
@export var attack_speed := 1.5
@export var base_ammo := 1
@export var level := 1

@onready var timer: Timer = $Timer
@onready var projectile_container: Node2D = $ProjectileContainer
var player: Node2D
var ammo := 0

func _ready():
	pass

func init(_player: Node2D):
	player = _player
	timer.wait_time = attack_speed
	timer.one_shot = false 
	if not timer.timeout.is_connected(_on_timer_timeout):
		timer.timeout.connect(_on_timer_timeout)
	timer.start()



func shoot():
	if ammo <= 0 or not is_instance_valid(player):
		return
	var target_pos = player.get_random_target()
	
	if target_pos == Vector2.UP:
		return
	
	var proj = projectile_scene.instantiate()
	proj.global_position = player.global_position
	proj.target = target_pos
	proj.level = level
	projectile_container.add_child(proj)
	ammo -= 1
	
	# If there's still ammo, schedule another shot
	if ammo > 0:
		await get_tree().create_timer(0.1).timeout
		shoot()

func _on_timer_timeout() -> void:
	ammo += base_ammo
	shoot()
