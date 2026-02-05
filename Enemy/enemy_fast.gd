extends "res://Enemy/enemy.gd"

func _ready():
	#anim.play("walk")
	var hitbox = $HitBox
	var hurtbox = $HurtBox 
	if hurtbox and not hurtbox.hurt.is_connected(_on_hurt_box_hurt):
		hurtbox.hurt.connect(_on_hurt_box_hurt)
	
	hitbox.base_damage = base_damage
	
	# --- TIMERS ---
	slow_timer = Timer.new()
	slow_timer.one_shot = true
	slow_timer.timeout.connect(_on_slow_timeout)
	add_child(slow_timer)
	
	weaken_timer = Timer.new()
	weaken_timer.one_shot = true
	weaken_timer.timeout.connect(_on_weaken_timeout)
	add_child(weaken_timer)
	
	burn_timer = Timer.new()
	burn_timer.wait_time = 0.5 # Tick every half second
	burn_timer.timeout.connect(_on_burn_tick)
	add_child(burn_timer)
