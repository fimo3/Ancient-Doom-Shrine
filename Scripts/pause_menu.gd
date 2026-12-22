extends CanvasLayer

@export var paused = false
@onready var panel = $Panel
@onready var ornament1 = $Panel/Ornament1
@onready var ornament2 = $Panel/Ornament2
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	ornament1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ornament2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()

func _process(delta: float) -> void:
	var viewport_size = get_viewport().get_visible_rect().size
	panel.position = (viewport_size - panel.size) / 2.0
	var ornament1_size = ornament1.texture.get_size()
	var ornament2_size = ornament2.texture.get_size()
	ornament1.scale.y = viewport_size.y / ornament1_size.y
	ornament2.scale.y = viewport_size.y / ornament2_size.y
	ornament1.scale.x = 1.0
	ornament2.scale.x = 1.0
	ornament1.global_position.y = 0
	ornament2.global_position.y = 0
	ornament1.global_position.x = viewport_size.x/4
	ornament2.global_position.x = -viewport_size.x*19/64

func _input(event: InputEvent):
	if event.is_action_pressed("exit"):
		toggle_pause()

func toggle_pause():
	paused = not paused
	if paused:
		show()
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		get_tree().paused = true
	else:
		hide()
		Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)
		get_tree().paused = false

func _on_resume_button_up():
	paused = false
	hide()
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)
	get_tree().paused = false

func _on_options_button_up():
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file("res://Scenes/options.tscn")

func _on_quit_button_up():
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file("res://Scenes/main_screen.tscn")
