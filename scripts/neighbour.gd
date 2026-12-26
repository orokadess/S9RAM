extends Sprite2D

var clock = 0.0
var bubble: Label
var pair = false
var laughing = false
var row = 0
var home_x = 0.0
var partner: Sprite2D
var art: Sprite2D
# Centres and foot positions in each row of the animation atlas.
const CENTRES = [[183,480,772,1062],[182,460,770,1073],[177,469,766,1060],[179,480,781,1065]]
const FEET = [296,604,918,1227]

func person():
	var sprite = Sprite2D.new()
	sprite.texture = load("res://assets/decor/locals.png")
	sprite.region_enabled = true
	sprite.material = material
	sprite.scale = Vector2.ONE * 0.242
	sprite.position.y = -3
	add_child(sprite)
	return sprite

func pose(sprite, step):
	sprite.region_rect = Rect2(CENTRES[row][step] - 108, FEET[row] - 274, 216, 274)

func _ready():
	home_x = position.x
	clock = home_x * 0.04
	var number = int(name.trim_prefix("Neighbour"))
	row = [0, 1, 2, 3, 0, 1][number]
	pair = row >= 2
	laughing = row == 2
	texture = null
	scale = Vector2.ONE
	art = person()
	if pair:
		partner = person()
		partner.flip_h = true
		partner.self_modulate = Color("ffc695") if laughing else Color("a8d4ff")
		art.position.x = -41
		partner.position.x = 4
	if row == 1:
		bubble = Label.new()
		add_child(bubble)
		bubble.z_index = 8
		bubble.text = "Lay yrdi 3lik assi S9ram!"
		bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bubble.add_theme_font_size_override("font_size", 16)
		bubble.add_theme_color_override("font_color", Color("412035"))
		var box = StyleBoxFlat.new()
		box.bg_color = Color("fff1ce")
		box.set_corner_radius_all(11)
		box.set_border_width_all(2)
		box.border_color = Color("b35b37")
		box.set_content_margin_all(8)
		bubble.add_theme_stylebox_override("normal", box)
		bubble.position = Vector2(-52,-92)
		bubble.hide()

func _process(delta):
	clock += delta
	var distance = get_parent().get_parent().player.global_position - global_position
	var beat = int(clock * 5) % 6
	var cycle = [0,1,2,3,2,1]
	if pair:
		pose(art, cycle[beat])
		pose(partner, cycle[(beat + (1 if laughing else 3)) % 6])
	elif row == 1:
		art.flip_h = distance.x < 0
		bubble.visible = abs(distance.x) < 115 and abs(distance.y) < 95
		pose(art, cycle[beat] if bubble.visible else 0)
	else:
		position.x = home_x - 11 + sin(clock * 1.6) * 14
		art.flip_h = cos(clock * 1.6) < 0
		pose(art, int(clock * 5) % 4)
