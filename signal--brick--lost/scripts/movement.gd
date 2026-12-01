extends CharacterBody2D

# Movement and combat settings for the player ship
var speed = 200.0
var hp = 3
var max_hp = 5
var invincible = false

var bullet_scene = preload("res://sceny/bullet.tscn")
var shoot_cooldown = 0.2
var shoot_timer = 0.0
var bombs = 3

@onready var shoot_sound = $ShootSound
@onready var explosion_sound = $ExplosionSound


# Defer bomb UI initialization until the main scene is ready
func _ready():
	call_deferred("init_bomb_ui")


# Sync initial bomb count with the HUD
func init_bomb_ui():
	if get_tree().current_scene.has_method("update_bombs"):
		get_tree().current_scene.update_bombs(bombs)


# Briefly slow down time for impact feedback
func hitstop(time := 0.05):
	Engine.time_scale = 0.1
	await get_tree().create_timer(time, true, false, true).timeout
	Engine.time_scale = 1.0


# Restore player health up to max_hp
func heal(amount):
	hp = min(hp + amount, max_hp)
	get_tree().current_scene.update_hp(hp)


# Handle incoming damage, feedback effects, invincibility frames, and death
func hit():
	if invincible:
		return
	
	invincible = true
	
	# TODO: Add hit sound effect when available
	
	var cam = get_viewport().get_camera_2d()
	if cam:
		cam.add_shake(8.0)
	
	hp -= 1
	get_tree().current_scene.update_hp(hp)
	
	# Visual damage flash and hitstop
	modulate = Color.RED
	await hitstop(0.05)
	await get_tree().create_timer(0.1).timeout
	modulate = Color.WHITE
	
	if hp <= 0:
		die()
		return
	
	# Remaining invincibility cooldown
	await get_tree().create_timer(0.8).timeout
	invincible = false


# Reset time scale, trigger game over, and remove the player ship
func die():
	Engine.time_scale = 1.0
	get_tree().current_scene.game_over()
	queue_free()


# Handle player movement, shooting, and bomb activation
func _physics_process(delta):
	var current_scene = get_tree().current_scene
	if not current_scene.game_started or current_scene.is_game_over:
		return
	
	# Movement input
	var direction = Vector2.ZERO
	if Input.is_action_pressed("ui_right"):
		direction.x += 1
	if Input.is_action_pressed("ui_left"):
		direction.x -= 1
	if Input.is_action_pressed("ui_down"):
		direction.y += 1
	if Input.is_action_pressed("ui_up"):
		direction.y -= 1
	
	velocity = direction.normalized() * speed
	move_and_slide()
	
	# Weapon cooldown and firing
	shoot_timer -= delta
	if Input.is_action_pressed("ui_accept") and shoot_timer <= 0:
		shoot()
		shoot_timer = shoot_cooldown
	
	# Bomb activation
	if Input.is_action_just_pressed("bomb"):
		use_bomb()


# Consume a bomb to destroy all active asteroids without splitting
func use_bomb():
	if bombs <= 0:
		return
	
	bombs -= 1
	get_tree().current_scene.update_bombs(bombs)
	explosion_sound.play()
	
	for asteroid in get_tree().get_nodes_in_group("asteroids"):
		asteroid.hit(false, false)


# Instantiate and fire a projectile above the ship
func shoot():
	var bullet = bullet_scene.instantiate()
	bullet.global_position = global_position + Vector2(0, -10)
	get_parent().add_child(bullet)
	shoot_sound.play()


# Trigger damage when an enemy or obstacle enters the player's hitbox
func _on_hitbox_area_entered(area):
	if area.has_method("hit"):
		hit()
