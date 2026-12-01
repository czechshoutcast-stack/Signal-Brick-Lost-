extends Control


# Open the high score screen and refresh the displayed score
func _on_hig_score_buton_pressed() -> void:
	visible = false
	get_parent().get_node("Hiscore").visible = true
	get_parent().get_node("Hiscore").update_high_score_screen()


# Hide the main menu and start a new game session
func _on_new_game_button_pressed() -> void:
	visible = false
	get_parent().start_game()


# Open the credits screen
func _on_credits_button_pressed() -> void:
	get_parent().get_node("CreditsScreen").visible = true
