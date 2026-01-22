class_name GameEnums

enum Stat {
	# --- Core Stats ---
	DAMAGE,             # Flat damage additions (Weapon Upgrades)
	DAMAGE_PERCENTAGE,  # Multipliers (Relics/Passives)
	AREA,
	COOLDOWN,
	DURATION,
	SPEED,              # Projectile Speed
	
	# --- Quantity Stats ---
	ATTACK_COUNT,       # Projectiles/Strikes per attack
	SUMMON_COUNT,       # Max Minions
	
	# --- Weapon Specifics ---
	PROJECTILE_SPEED,
	PIERCE,
	BOUNCE,
	KNOCKBACK,
	RANGE,
	INTERVAL,           # Tick rate
	
	# --- Status Effects ---
	SLOW_AMOUNT,
	CC_DURATION,
	
	# --- Crit ---
	CRIT_CHANCE,
	CRIT_DAMAGE
}

enum Rarity {
	COMMON,
	UNCOMMON,
	RARE,
	EPIC,
	LEGENDARY
}
