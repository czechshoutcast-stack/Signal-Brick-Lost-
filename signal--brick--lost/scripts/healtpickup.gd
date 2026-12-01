extends Area2D

# Health pickup fall speed
@export var speed = 100


# Move downward and despawn once off-screen
func _process(delta):
	position.y += speed * delta
	
	if position.y > 800:
		queue_free()


# Heal player when colliding with a physics body
func _on_body_entered(body):
	if body and body.has_method("heal"):
		body.heal(1)
		queue_free()


# Heal player when colliding with player's hitbox area
func _on_area_entered(area):
	var player = area.get_parent()
	if player and player.has_method("heal"):
		player.heal(1)
		queue_free()
