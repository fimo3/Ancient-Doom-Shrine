extends Control

@onready var back = $Back
@onready var segmentvalueplaceholder = $SegmentValue
@onready var segmentslider = $Segments
func _ready() -> void:
	back.pressed.connect(back_to_main)
	segmentslider.value_changed.connect(_on_segment_slider_value_changed)
	Autoload.segment_count = segmentslider.value
	print(Autoload.segment_count)
	_on_segment_slider_value_changed(segmentslider.value)
func back_to_main() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_screen.tscn")
func _on_segment_slider_value_changed(value: float) -> void:
	segmentvalueplaceholder.text = str(int(value))
