extends Camera2D

@export var randomStrength = 30.0
@export var shakefade = 5.0
var rng = RandomNumberGenerator.new()
var shake_strength = 0.0
func apply_shake():
	shake_strength = randomStrength
func _process(delta: float) -> void:
	if shake_strength >0:
		shake_strength = lerpf(shake_strength, 0, shakefade*delta)
	offset = randomOffset()
	position = get_viewport_rect().size / 2.0
func randomOffset():
	return Vector2(rng.randf_range(-shake_strength, shake_strength),rng.randf_range(-shake_strength, shake_strength))
