extends Node

# --- CONFIG ---
@export var god_name = "Artemis"
@export var base_hp = 55
@export var base_speed = 70 # Fast and fragile
@export var starting_weapon = preload("res://Player/Attack/silver_bow_weapon.tscn")
# @export var portrait = preload("res://Assets/Portraits/artemis.png")

func init(player):
	player.max_hp = base_hp
	player.hp = base_hp
	player.movement_speed = base_speed
	player.add_weapon(starting_weapon)
	
	player.add_to_group("artemis_hunter")
	
	player.global_crit_chance += 0.05
	
	print("Artemis Initialized: Hunt Begins")
