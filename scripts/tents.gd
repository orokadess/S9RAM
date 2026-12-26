extends Node2D

var roofs = []
var trees = []

func build(platforms, stage):
	# Everything here sits behind neighbours and has no collision.
	z_index = -3
	var cloth = load("res://assets/decor/shelter.png")
	var solid = ShaderMaterial.new()
	solid.shader = load("res://scripts/pixel_cutout.gdshader")
	var olive = load("res://assets/decor/olive.png")
	var argan = load("res://assets/decor/argan.png")
	var citrus = load("res://assets/decor/citrus.png")
	var cactus = load("res://assets/decor/cactus.png")
	var index = 0
	for ledge in platforms.get_children():
		if ledge is AnimatableBody2D:
			continue
		var width = ledge.get_node("CollisionShape2D").shape.size.x
		if width < 180:
			continue
		var ground = ledge.position - Vector2(0, 12)
		var prop = Sprite2D.new()
		prop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(prop)
		# Leave open stretches between tents so the Atlas stays visible.
		if stage >= 4 and index in [0, 10, 21] and ledge != platforms.get_child(-1):
			width = minf(265.0, width * 0.80)
			var height = 182.0
			prop.name = "Shelter%d" % index
			prop.texture = cloth
			prop.material = solid
			prop.region_enabled = true
			prop.region_rect = Rect2(0, 76, 1536, 855)
			prop.scale = Vector2(width, height) / prop.region_rect.size
			var shift = -48.0 if index == 0 else 0.0
			ground.x += shift
			prop.position = ground - Vector2(0, height / 2)
			prop.modulate = Color("dac3ec") if stage == 4 else Color("b1b5e4")
			roofs.append(Rect2(ground - Vector2(width/2-9, height-35), Vector2(width-18, height-35)))
		elif ledge != platforms.get_child(-1) and index % 7 != 5:
			var variant = (index + stage) % 8
			var height = 106.0
			if variant in [0, 4]:
				prop.name = "Cactus%d" % index
				prop.texture = cactus
				height = 68.0 if variant == 0 else 93.0
			elif variant in [2, 7] and width >= 245:
				prop.name = "Argan%d" % index
				prop.texture = argan
				height = minf(230, width * 0.76)
			else:
				if variant in [3,5]:
					prop.name = "Citrus%d" % index
					prop.texture = citrus
					height = 118.0
				else:
					prop.name = "Olive%d" % index
					prop.texture = olive
					height = 187.0
			prop.scale = Vector2.ONE * height / prop.texture.get_height()
			var side = -1 if index % 2 == 0 else 1
			prop.flip_h = side > 0
			var shift = maxf(0, minf(width * 0.29, (width - prop.texture.get_width()*prop.scale.x)/2))
			prop.position = ground + Vector2(side * shift, -height/2.0 + (height * 0.098 if prop.texture == olive or prop.texture == argan else 5.0))
			prop.modulate = [Color("ffdebe"),Color("f7c5ba"),Color("e5b7cf"),Color("b494bb"),Color("8680ac")][stage-1]
			trees.append(prop)
		else:
			prop.queue_free()
		index += 1

func covers(point):
	for area in roofs:
		if area.has_point(point):
			return true
	return false
