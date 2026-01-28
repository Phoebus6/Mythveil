extends Area2D

@export var base_damage = 1
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var disableTimer: Timer = $DisableHitBoxTimer


var damage: float:
	get:
		# Ask parent for modifier if possible
		var parent = get_parent()
		if parent and "damage_output_modifier" in parent:
			return base_damage * parent.damage_output_modifier
		return float(base_damage)


func tempdisable():
	collision.call_deferred("set", "disabled", true)
	disableTimer.emit()


func _on_disable_hit_box_timer_timeout() -> void:
	collision.call_deferred("set", "disabled", false)
