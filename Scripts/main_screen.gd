extends Control

@onready var start_button = $"title+buttons/Container/Start"
@onready var options_button = $"title+buttons/Container/Options"
@onready var quit_button = $"title+buttons/Container/Quit"
@onready var animation = $AnimationPlayer

func _ready() -> void:
	start_button.pressed.connect(start_game)
	options_button.pressed.connect(open_options)
	quit_button.pressed.connect(quit_game)
	animation.play("title")
	
func start_game() -> void:
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func open_options() -> void:
	get_tree().change_scene_to_file("res://Scenes/options.tscn")

func quit_game() -> void:
	get_tree().quit()
