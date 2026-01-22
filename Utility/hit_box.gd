extends Area2D

@export var damage = 1
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var disableTimer: Timer = $DisableHitBoxTimer

func tempdisable():
	collision.call_deferred("set", "disabled", true)
	disableTimer.emit()


func _on_disable_hit_box_timer_timeout() -> void:
	collision.call_deferred("set", "disabled", false)
