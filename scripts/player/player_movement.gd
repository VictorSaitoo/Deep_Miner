class_name PlayerMovement
extends RefCounted
## Regras puras de movimentação (sem nós), testáveis isoladamente.

const MAX_SPEED: float = 90.0
const ACCELERATION: float = 800.0
const FRICTION: float = 1000.0
const GRAVITY: float = 900.0
const MAX_FALL_SPEED: float = 500.0
const JUMP_HEIGHT: float = 52.0  # pouco mais de 3 tiles
const COYOTE_TIME: float = 0.1
const JUMP_BUFFER_TIME: float = 0.1


static func horizontal(current: float, direction: float, delta: float, factor: float = 1.0) -> float:
	var rate: float = FRICTION if is_zero_approx(direction) else ACCELERATION
	return move_toward(current, direction * MAX_SPEED * factor, rate * delta)


static func fall(current: float, delta: float) -> float:
	return minf(current + GRAVITY * delta, MAX_FALL_SPEED)


static func jump_velocity(height_factor: float = 1.0) -> float:
	return -sqrt(2.0 * GRAVITY * JUMP_HEIGHT * height_factor)
