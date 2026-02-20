extends Area2D

@export_enum("Cooldown","HitOnce","DisableHitBox") var HurtBoxType = 0

@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var disableTimer: Timer = $DisableTimer

signal hurt(damage, angle, knockback)

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("attack"):
		# We check if it has damage OR get_damage_payload method
		if area.get("damage") != null or area.has_method("get_damage_payload"):
			var enemy = get_parent()
			var enemy_id = enemy.get_instance_id()
			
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
			
			# --- DAMAGE CALCULATION ---
			var damage = 0.0
			var crit_chance = 0.0
			var crit_damage = 0.0
			
			# 1. Try Dynamic Calculation (New System)
			if area.has_method("get_damage_payload"):
				# Pass current global position so projectile knows distance
				var payload = area.get_damage_payload(global_position)
				damage = payload["amount"]
				crit_chance = payload.get("crit_chance", 0.0)
				crit_damage = payload.get("crit_damage", 0.0)
				
			# 2. Fallback to Static Variable (Old System)
			elif area.get("damage") != null:
				damage = area.damage
				if area.get("crit_chance") != null:
					crit_chance = area.crit_chance
				if area.get("crit_damage") != null:
					crit_damage = area.crit_damage
			# --------------------------
			
			var angle = Vector2.ZERO
			var knockback = 1
			
			if area.get("direction") != null:
				angle = area.direction
			else:
				angle = area.global_position.direction_to(enemy.global_position)
			
			if not area.get("knockback_amount") == null:
				knockback = area.knockback_amount
			
			if area.get("slow_amount") != null:
				var slow_duration = 1.0 
				if area.get("slow_duration") != null:
					slow_duration = area.slow_duration
				if enemy.has_method("apply_slow"):
					enemy.apply_slow(area.slow_amount, slow_duration)
			
			# Emit signal (Visuals/Knockback)
			emit_signal("hurt", damage, angle, knockback)
			
			# Apply Real Damage (HP / Death)
			if enemy.has_method("take_damage"):
				enemy.take_damage(damage, crit_chance, crit_damage) 
			
			if area.has_method("enemy_hit"):
				area.enemy_hit(1, enemy_id)

func _on_disable_timer_timeout() -> void:
	collision.call_deferred("set", "disabled", false)
