extends Node2D

@export var level_number: int = 1
@export var time_of_day: String = "18:30"
@export var next_scene: String
@export var world_width: int = 3000
@onready var player = $Player
@onready var hud = $HUD
@onready var background_art: Sprite2D = $Background/Art
const TEA_FULL = preload("res://assets/decor/tea_full.png")
const TEA_EMPTY = preload("res://assets/decor/tea_empty.png")

var respawn_position: Vector2
var checkpoint_active = false
var finished = false
var message_time = 0.0
var lives: int = 5
var damage_cooldown = 0.0
var cloud_time = 0.0
var far_color: Color
var near_color: Color
var activated_checkpoints = []
var reunion_time = 0.0
var reunion_active = false
var rain = preload("res://scripts/rain.gd").new()
var tents = preload("res://scripts/tents.gd").new()

func _ready():
	JourneyAudio.play_stage(level_number)
	if level_number <= 2:
		background_art.material = ShaderMaterial.new()
		background_art.material.shader = load("res://scripts/daylight.gdshader")
	tents.name = "Tents"
	add_child(tents)
	tents.build($Platforms, level_number)
	rain.tents = tents
	rain.name = "Rain"
	hud.add_child(rain)
	hud.move_child(rain, 0)
	respawn_position = player.position
	far_color = $Background/AtlasFar.modulate
	near_color = $Background/AtlasNear.modulate
	player.get_node("Camera2D").limit_right = world_width
	Game.level_start_money = Game.money
	var total = 10 * ($Gifts.get_child_count() + $SavingsPouches.get_child_count())
	for coin in $Coins.get_children():
		total += coin.value
	Game.begin_stage(level_number, next_scene, total)
	for spot in [$BonusPlatforms/Bonus01, $BonusPlatforms/Bonus03]:
		var atay = preload("res://scripts/atay.gd").new()
		atay.name = "Atay"
		atay.position = Vector2(36, -35)
		spot.add_child(atay)
	Game.current_level_path = scene_file_path
	$Checkpoint.body_entered.connect(activate_checkpoint.bind($Checkpoint))
	for checkpoint in $ExtraCheckpoints.get_children():
		checkpoint.body_entered.connect(activate_checkpoint.bind(checkpoint))
	$Finish.body_entered.connect(finish_level)
	for hazard in $Hazards.get_children():
		hazard.body_entered.connect(touch_hazard)
	for hazard in $AnimalHazards.get_children():
		hazard.body_entered.connect(touch_hazard)
	hud.get_node("Menu").pressed.connect(go_menu)
	if level_number == 5:
		hud.get_node("ViewScore").pressed.connect(show_score)
	update_tea_glasses()
	show_message("Collect dirhams and return home!" if level_number == 5 else "Jump under gold boxes for +10 DH!", 3.5)

func _process(delta):
	hud.get_node("Title").text = "Level %d  |  %s" % [level_number, time_of_day]
	hud.get_node("Money").text = "%d DH   |   Falls: %d" % [Game.money, Game.falls]
	# The camera moves faster than the distant scenery (parallax).
	var view_size = get_viewport_rect().size
	var texture_size = background_art.texture.get_size()
	var zoom = maxf(view_size.y / texture_size.y, view_size.x * 1.4 / texture_size.x)
	background_art.scale = Vector2(zoom, zoom)
	background_art.position.y = view_size.y - texture_size.y * zoom - view_size.y * 0.18
	var camera_x = player.get_node("Camera2D").get_screen_center_position().x
	var progress = clampf((camera_x - view_size.x / 2.0) / maxf(1.0, world_width - view_size.x), 0.0, 1.0)
	background_art.position.x = -progress * (texture_size.x * zoom - view_size.x)
	time_of_day = $Background/Night.advance(level_number, progress, view_size)
	var dusk = $Background/Night.modulate.a
	# The rain follows the same sky as the clock.
	var route = $Background/Night.journey
	if level_number <= 2:
		background_art.material.set_shader_parameter("daylight", 1.0 - smoothstep(0.22, 0.40, route))
	JourneyAudio.wind_target = 1.0 - smoothstep(0.15, 0.46, route)
	rain.intensity = smoothstep(0.66, 0.83, route) if level_number >= 4 else 0.0
	JourneyAudio.rain_target = rain.intensity
	JourneyAudio.under_cover = tents.covers(player.global_position)
	$Background/AtlasFar.modulate = far_color.lerp(Color(0.32, 0.40, 0.70), dusk)
	$Background/AtlasNear.modulate = near_color.lerp(Color(0.28, 0.32, 0.57), dusk)
	# Clouds drift independently of the mountains.
	cloud_time += delta
	var clouds = $Background/Clouds
	var clouds_next = $Background/CloudsNext
	var cloud_scale = view_size.x / clouds.texture.get_width()
	clouds.scale = Vector2(cloud_scale, cloud_scale)
	clouds_next.scale = clouds.scale
	var cloud_x = -fposmod(cloud_time * 8.0 + camera_x * 0.08, view_size.x)
	clouds.position.x = cloud_x
	clouds_next.position.x = cloud_x + view_size.x
	# Three independent parallax speeds: sky, distant Atlas and nearby foothills.
	for layer in [$Background/AtlasFar, $Background/AtlasNear]:
		var factor = 1.40 if layer.name == "AtlasFar" else 1.65
		var zoom_x = view_size.x * factor / layer.texture.get_width()
		var zoom_y = minf(zoom_x, view_size.y * 0.90 / layer.texture.get_height())
		layer.scale = Vector2(zoom_x, zoom_y)
		layer.position = Vector2(-progress * (layer.texture.get_width() * zoom_x - view_size.x), view_size.y - layer.texture.get_height() * zoom_y)
	hud.get_node("RouteProgress").value = clampf(player.position.x / world_width, 0.0, 1.0)
	if level_number == 5 and not finished:
		$Wife.scale.y = 0.055 + sin(cloud_time * 2.5) * 0.0012
	if reunion_active:
		reunion_time += delta
		$Hug.scale.y = 0.064 + sin(reunion_time * 3.0) * 0.0015
		for i in range($Love.get_child_count()):
			var heart = $Love.get_child(i)
			var phase = fposmod(reunion_time * 0.45 + i * 0.2, 1.0)
			heart.position = Vector2(sin(phase * TAU + i) * 21.0, -phase * 92.0)
			heart.modulate.a = minf(1.0, (1.0 - phase) * 4.0)
	if message_time > 0:
		message_time -= delta
	else:
		hud.get_node("Message").text = ""
	damage_cooldown = maxf(0.0, damage_cooldown - delta)
	if not finished and (player.position.y > 680 or Input.is_action_just_pressed("restart")):
		respawn()

func update_tea_glasses():
	for i in range(5):
		hud.get_node("TeaGlasses/Glass%d" % (i + 1)).texture = TEA_FULL if i < lives else TEA_EMPTY
		var glass = hud.get_node("TeaGlasses/Glass%d" % (i + 1))
		glass.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		glass.modulate = Color.WHITE if i < lives else Color(0.52,0.42,0.54,0.45)

func show_message(message: String, duration: float):
	hud.get_node("Message").text = message
	message_time = duration

func touch_hazard(body):
	if body == player:
		respawn()

func respawn():
	if finished or damage_cooldown > 0:
		return
	damage_cooldown = 0.35
	Game.lose_money()
	lives -= 1
	update_tea_glasses()
	if lives <= 0:
		finished = true
		get_tree().call_deferred("change_scene_to_file", "res://scenes/GameOver.tscn")
		return
	player.position = respawn_position
	player.velocity = Vector2.ZERO
	player.get_node("Camera2D").reset_smoothing()
	show_message("-1 atay  |  -5 DH", 2.5)

func activate_checkpoint(body, checkpoint):
	if body != player or checkpoint in activated_checkpoints or finished:
		return
	activated_checkpoints.append(checkpoint)
	checkpoint_active = true
	respawn_position = checkpoint.global_position + Vector2(0, -10)
	lives = 5
	update_tea_glasses()
	checkpoint.get_node("Saved").show()
	show_message("Checkpoint saved! Atay refilled.", 2.5)

func finish_level(body):
	if body != player or finished:
		return
	finished = true
	if level_number == 5:
		call_deferred("welcome_home")
	else:
		get_tree().call_deferred("change_scene_to_file", "res://scenes/Victory.tscn")

func welcome_home():
	# Keep the scene visible until the player chooses to view the score.
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	player.position = Vector2($Wife.position.x - 52, $Wife.position.y - 29)
	player.sprite.flip_h = false
	player.sprite.play("idle")
	$Wife.play("welcome")
	var cheer = create_tween()
	cheer.tween_property($Wife, "scale", Vector2(0.057, 0.059), 0.25)
	cheer.tween_property($Wife, "scale", Vector2(0.055, 0.055), 0.25)
	show_message("Mr7ba alf mr7ba!   •   %d DH" % Game.money, 99999.0)
	await get_tree().create_timer(0.9).timeout
	if not is_inside_tree():
		return
	player.sprite.hide()
	$Wife.hide()
	$Hug.show()
	$Love.show()
	reunion_active = true
	hud.get_node("ViewScore").show()

func show_score():
	get_tree().change_scene_to_file(next_scene)

func go_menu():
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _exit_tree():
	JourneyAudio.rain_target = 0.0
	JourneyAudio.wind_target = 0.0
	JourneyAudio.under_cover = false
