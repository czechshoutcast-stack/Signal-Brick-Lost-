extends Node2D

# Game state variables
var game_started = false
var score = 0
var high_score = 0
var is_game_over = false
var new_high_score = false

# Difficulty scaling variables
var difficulty_level = 0
var bonus_bricks = 0
var asteroid_speed_multiplier = 1.0

# UI and audio node references
@onready var score_label = $ui/ScoreLabel
@onready var game_over_label = $ui/GameOverLabel
@onready var high_score_label = $ui/HighScoreLabel
@onready var restart_button = $ui/RestartButton
@onready var hp_label = $ui/HPLabel
@onready var best_score_label = $ui/BestScoreLabel
@onready var music_player = $MusicPlayer
@onready var bomb_label = get_node_or_null("ui/BombLabel")
@onready var main_menu = $MainMenu
@onready var high_score_screen = $Hiscore
@onready var credits_screen = $CreditsScreen
@onready var menu_music = $MenuMusic


# Save high score to local user storage
func save_high_score():
	var file = FileAccess.open("user://save.dat", FileAccess.WRITE)
	if file:
		file.store_32(high_score)


# Load high score from local user storage
func load_high_score():
	if FileAccess.file_exists("user://save.dat"):
		var file = FileAccess.open("user://save.dat", FileAccess.READ)
		if file:
			high_score = file.get_32()


# Initialize menus, audio, and score displays
func _ready():
	menu_music.play()
	load_high_score()
	
	score_label.text = "Score: 0"
	best_score_label.text = "Hi-score: " + str(high_score)
	high_score_label.text = "High Score: " + str(high_score)
	
	main_menu.visible = true
	high_score_screen.visible = false
	credits_screen.visible = false
	$StartScreen.visible = false


# Reset session state and switch from menu to active gameplay
func start_game():
	game_started = true
	new_high_score = false
	is_game_over = false
	score = 0
	
	$Player.visible = true
	$ui/UIstat.visible = true
	score_label.visible = true
	best_score_label.visible = true
	hp_label.visible = true
	if bomb_label:
		bomb_label.visible = true
	$StartScreen.visible = false
	
	menu_music.stop()
	music_player.play()


# Update bomb counter in HUD
func update_bombs(value):
	if bomb_label:
		bomb_label.text = "Bombs: " + str(value)


# Update player health counter in HUD
func update_hp(value):
	hp_label.text = "HP: " + str(value)


# Add points, scale difficulty every 1000 points, and track high score
func add_score(points):
	score += points
	score_label.text = "Score: " + str(score)
	
	var new_level = int(score / 1000)
	if new_level > difficulty_level:
		difficulty_level = new_level
		asteroid_speed_multiplier += 0.15
		bonus_bricks += 1
	
	if score > high_score:
		high_score = score
		new_high_score = true
	
	best_score_label.text = "Hi-score: " + str(high_score)


# Handle game over state, save new record, and display final UI
func game_over():
	if is_game_over:
		return
	
	is_game_over = true
	game_over_label.visible = true
	restart_button.visible = true
	high_score_label.visible = true
	
	if new_high_score:
		save_high_score()
		high_score_label.text = "NEW HIGH SCORE: " + str(high_score)
	else:
		high_score_label.text = "High Score: " + str(high_score)


# Reload the scene to return to the main menu
func _on_restart_button_pressed():
	get_tree().reload_current_scene()
