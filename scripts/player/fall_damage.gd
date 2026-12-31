class_name FallDamage
extends RefCounted
## Dano gradual: até SAFE_BLOCKS não machuca; depois, um tanto por bloco inteiro.

const SAFE_BLOCKS: int = 5
const DAMAGE_PER_BLOCK: int = 12  # mata com vida cheia a partir de 14 blocos


## height em blocos. A folga absorve a fração de pixel do pouso.
static func for_height(height: float) -> int:
	return maxi(floori(height + 0.05) - SAFE_BLOCKS, 0) * DAMAGE_PER_BLOCK
