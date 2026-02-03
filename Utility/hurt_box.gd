extends Area2D

@export_enum("Cooldown","HitOnce","DisableHitBox") var HurtBoxType = 0

@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var disableTimer: Timer = $DisableTimer

signal hurt(damage, angle, knockback)

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("attack"):
		if not area.get("damage") == null:
			var enemy = get_parent()
			var enemy_id = enemy.get_instance_id()
			
			# ... (Your existing hit checks and HurtBoxType logic) ...
			if area.has_method("can_hit_enemy"):
				if not area.can_hit_enemy(enemy_id):
					return
			
			match HurtBoxType:
				0:
					collision.call_deferred("set", "disabled", true)
					disableTimer.start()
				1:
					pass
				2:
					if area.has_method("tempdisable"):
						area.tempdisable()
			
			# ... (Your existing damage/knockback logic) ...
			var damage = area.damage
			var angle = Vector2.ZERO
			var knockback = 1
			
			if area.get("direction") != null:
				angle = area.direction
			else:
				angle = area.global_position.direction_to(enemy.global_position)
			
			if not area.get("knockback_amount") == null:
				knockback = area.knockback_amount
			
			# --- NEW: SLOW LOGIC ---
			# Check if the weapon has a 'slow_amount' variable
			if area.get("slow_amount") != null:
				# Default to 1 second duration if the weapon doesn't specify
				var slow_duration = 1.0 
				if area.get("slow_duration") != null:
					slow_duration = area.slow_duration
				
				# Call the function we just wrote on the Enemy
				if enemy.has_method("apply_slow"):
					enemy.apply_slow(area.slow_amount, slow_duration)
			# -----------------------
			emit_signal("hurt", damage, angle, knockback)
			
			if enemy.has_method("take_damage"):
				enemy.take_damage(damage)
			
			if area.has_method("enemy_hit"):
				area.enemy_hit(1, enemy_id)

func _on_disable_timer_timeout() -> void:
	collision.call_deferred("set", "disabled", false)
