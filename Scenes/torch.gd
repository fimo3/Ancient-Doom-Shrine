extends Node2D

@onready var light = $PointLight2D
@export var circle_size = 600
@export var noise_size = 600
@export var seed = 0

func _ready() -> void:
	light.set_deferred("visible", true)
	var gradient_n = Gradient.new()
	gradient_n.set_color(0, Color("3d3d3dff"))
	gradient_n.set_color(1, Color("a3a3a3ff"))
	var noise = FastNoiseLite.new()
	noise.seed = seed
	noise.noise_type = FastNoiseLite.TYPE_PERLIN
	noise.frequency = 0.01

	var noise_texture = NoiseTexture2D.new()
	noise_texture.noise = noise
	noise_texture.width = noise_size
	noise_texture.height = noise_size
	noise_texture.normalize = true

	await noise_texture.changed
	var noise_image = noise_texture.get_image()

	var gradient_r = Gradient.new()
	gradient_r.set_color(0, Color.WHITE)
	gradient_r.set_color(1, Color("000000"))
	
	var radial = GradientTexture2D.new()
	radial.gradient = gradient_r
	radial.width = circle_size
	radial.height = circle_size
	radial.fill = GradientTexture2D.FILL_RADIAL
	radial.fill_from = Vector2(0.5, 0.5)
	radial.fill_to = Vector2(0.0, 0.692)

	var radial_image = radial.get_image()
	var result = Image.create(noise_size, noise_size, false, Image.FORMAT_RGBA8)

	for y in range(noise_size):
		for x in range(noise_size):
			var n = noise_image.get_pixel(int(x * noise_size / circle_size), int(y * noise_size / circle_size))
			var r = radial_image.get_pixel(x, y)
			var v = n.r * r.r
			result.set_pixel(x, y, Color(v, v, v, v))

	light.texture = ImageTexture.create_from_image(result)
	light.energy = 3.0

func _process(delta: float) -> void:
	pass
