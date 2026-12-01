extends Camera2D

# Current screen shake intensity
var shake_strength: float = 0.0


# Trigger or override screen shake with a stronger impulse
func add_shake(amount: float) -> void:
	shake_strength = max(shake_strength, amount)


# Apply random camera offset and smoothly decay the shake over time
func _process(delta: float) -> void:
	if shake_strength > 0.05:
		offset = Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)
		shake_strength = lerp(shake_strength, 0.0, 5.0 * delta)
	else:
		shake_strength = 0.0
		offset = Vector2.ZERO
