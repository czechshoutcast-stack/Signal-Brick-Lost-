extends Node2D

# Space background scrolling settings
@export var scroll_speed: float = 50.0
@export var bg_height: float = 1024.0

@onready var bg1: Node2D = $BG1
@onready var bg2: Node2D = $BG2


# Set initial tile positions
func _ready() -> void:
	bg1.position = Vector2(576.0, 512.0)
	bg2.position = Vector2(-576.0, -512.0)


# Scroll background tiles seamlessly while the game is running
func _physics_process(delta: float) -> void:
	if not get_tree().current_scene.game_started:
		return
	
	bg1.position.y += scroll_speed * delta
	bg2.position.y += scroll_speed * delta
	
	if bg1.position.y >= 512.0 + bg_height:
		bg1.position.y = bg2.position.y - bg_height
	
	if bg2.position.y >= 512.0 + bg_height:
		bg2.position.y = bg1.position.y - bg_height
