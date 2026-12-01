extends Node2D

var play_sound := true

@onready var particles = $GPUParticles2D
@onready var anim = $AnimatedSprite2D
@onready var explosion_sound = $ExplosionSound


# Trigger particles, sound, and animation on spawn
func _ready():
	particles.emitting = true
	if play_sound:
		explosion_sound.play()
	anim.play("explosion")


# Remove the explosion node once the animation finishes
func _on_animated_sprite_2d_finished():
	queue_free()
