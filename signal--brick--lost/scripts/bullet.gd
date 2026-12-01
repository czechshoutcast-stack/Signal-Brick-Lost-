extends Area2D

# Projectile movement speed
@export var speed: float = 400.0


# Move upward and despawn once off-screen
func _process(delta: float) -> void:
	position.y -= speed * delta

	if position.y < -20.0:
		queue_free()


# Trigger hit on target and destroy the projectile
func _on_area_entered(area: Area2D) -> void:
	if area.has_method("hit"):
		area.hit()
		queue_free()
