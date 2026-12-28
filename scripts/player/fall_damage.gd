class_name FallDamage
extends RefCounted

const SAFE_SPEED: float = 380.0  # queda de cerca de 5 tiles
const DAMAGE_PER_SPEED: float = 1.0  # a partir de ~8 tiles mata com vida cheia


static func for_speed(speed: float) -> int:
	return roundi(maxf(speed - SAFE_SPEED, 0.0) * DAMAGE_PER_SPEED)
