extends Node2D

@export var asteroid_scene: PackedScene
@export var spawn_rate: float = 1.0


# Start the infinite spawn loop on scene ready
func _ready() -> void:
	_spawn_loop()


# Periodically spawns waves of asteroids while the game is active
func _spawn_loop() -> void:
	while true:
		var current_scene := get_tree().current_scene
		if current_scene and current_scene.game_started:
			var spawn_count: int = 1 + current_scene.bonus_bricks
			
			for i in range(spawn_count):
				spawn_asteroid()
		
		await get_tree().create_timer(spawn_rate).timeout


# Instantiates a single asteroid above the screen with current speed multiplier
func spawn_asteroid() -> void:
	if asteroid_scene == null:
		return
	
	var asteroid := asteroid_scene.instantiate()
	
	asteroid.position = Vector2(
		randf_range(0.0, 1024.0),
		-50.0
	)
	asteroid.speed *= get_tree().current_scene.asteroid_speed_multiplier
	
	get_parent().add_child.call_deferred(asteroid)
