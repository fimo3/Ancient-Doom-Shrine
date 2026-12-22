extends Control

@onready var animation = $"AnimationPlayer"

func _process(delta: float) -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	animation.play("change background color")

func _on_retry_button_down() -> void:
	get_tree().change_scene_to_file(Autoload.lastlevelscene)
	pass
