extends Node

signal style_popup(text:String)
signal style_changed
signal health_changed(current: float, maximum: float)
signal wave_changed(number: int)
signal enemies_changed(remaining: int)
signal points_changed(total: int)
signal kills_changed(total: int)
signal stats_changed
signal intermission_changed(seconds_left: float, active: bool)
signal player_hurt
signal shop_toggled(open: bool)
signal inventory_toggled(open: bool)
signal chest_toggled(open: bool, rarity: int)
signal game_over_started
signal q_action
signal enemy_died(enemy:Node)
signal damage_player_s(amount: float, source: Node)

var current_island = 0 #0 forest 1 ice 2 volcano
var wave_locked = false
var style_mult_mult = 1
var boss_name = ["ELDER GOBLIN", "FORSAKEN YETI", "GRAND PHOENIX"]
var threat = 0
var run_time := 0.0
var style = 0
var kind = 3
var music_volume = -14
var sfx_volume = -8
enum Stat {HEALTH, SPEED, DAMAGE, STYLE }
var q_active = true

var in_played = false
var out_played = false

var aurora_sky =preload("res://SnowBiomeme/aurora.tres")
var forest_sky = preload("res://terrain/sky.tres")
var volcano_sky = preload("res://Volcano_biome/new_shader_material.tres")

@export var threat1 = 8
@export var threat2 = 20
const cannon_shot=preload("res://audio/cannonshot.mp3")
const forest = preload("res://scenes/terrain.tscn")
const ice = preload("res://scenes/snow_terrain.tscn")
const volcano = preload("res://scenes/volcano_terrain.tscn")
const biome_terrains: Array[PackedScene] = [forest,ice,volcano] 
@export_group("Snow Biome")
@export var wolf_scene: PackedScene
@export var ice_spike_scene: PackedScene
@export var snowball_scene: PackedScene
@export var yeti_boss_scene: PackedScene
@export var ice_bat_scene: PackedScene
@export var ice_slime_scene: PackedScene
@export_group("lava")
@export var golem_scene: PackedScene
@export var tornado_scene: PackedScene
@export var fireball_scene: PackedScene
@export var phoenix_boss_scene: PackedScene
@export var baby_phoenix_scene: PackedScene
@export var lava_slime_scene: PackedScene
@export_group("enemies")
@export var slime_scene: PackedScene
@export var goblin_scene: PackedScene
@export var bat_scene: PackedScene
@export var goblinboss_scene: PackedScene
@export var spawn_interval := 0.7
@export var spawn_radius_min := 16.0
@export var spawn_radius_max := 26.0
@export var arena_limit := 62.0

@export_group("waves")
@export var first_wave_delay := 5.0
@export var intermission_time := 10.0
@export var intermission_time_boss := 30.0

@export var base_enemy_count := 4
@export var enemies_per_wave := 3

@export_group("player")
@export var style_per_enemy = 5
@export var base_base_style_mult = 0.1 #whatever man
@export var base_style_mult = 0.1
@export var base_max_health := 100.0
@export var base_speed_multiplier := 1.5
@export var speed_per_level := 0.15
@export var base_damage := 5.0
@export var damage_per_level := 6.0
@export var style_mult_per_level := 0.1
@export var health_per_level := 50
@export var upgrade_cost_step := 4

#base stats for apply stats
var _ball_base_bounces 
var _ball_base_flight  
var _ball_base_restitution  
var _ball_base_gravity  
var _ball_base_enemy_restitution  

var _ability_miss_cooldown 
var _ability_hit_cooldown 
var _ability_min_launch_speed 
var _ability_max_launch_speed 
var _ability_min_charge_time 
var _ability_max_charge_time 
var _ability_max_dashes 

@export var base_max_dashes = 1
var max_dashes = base_max_dashes
var parry_kb = 0
var debug = false

@export_group("Flow")
@export var menu_scene := "res://scenes/menu.tscn"
@export var fade_time := 1.4


var parry_damage = 1
var style_per_parry = 10
var style_mult = 0.0

var max_health = base_max_health
var health := 100.0
var wave = 0
var points = 0
var kills = 0
var levels = {Stat.HEALTH: 1, Stat.SPEED: 1, Stat.DAMAGE: 1, Stat.STYLE: 1}
var alive = 0
var over = false
var shop_open = false
var inventory_open= false
var chest_open = false 
var in_intermission = true
var glassed = false

var _queue: Array[int] = []
var _spawn_timer := 0.0
var _intermission_left := 20.0
var _player: CharacterBody3D
var _ability: Node
var _ball: CharacterBody3D
var _world: Node3D
@onready var sfx_charge: AudioStreamPlayer = $SfxCharge
@onready var sfx_land: AudioStreamPlayer = $SfxLand
@onready var sfx_damage: AudioStreamPlayer = $SfxDamage
@onready var sfx_goblin_attack: AudioStreamPlayer = $SfxGoblinAttack
@onready var sfx_goblin_death: AudioStreamPlayer = $SfxGoblinDeath
@onready var sfx_bat_death: AudioStreamPlayer = $SfxBatDeath
@onready var sfx_slime_death: AudioStreamPlayer = $SfxSlimeDeath
@onready var sfx_parry: AudioStreamPlayer = $SfxParry

@onready var sfx_bounce = preload("res://audio/bounce.mp3")
@onready var sfx_explode = preload("res://audio/explode.mp3")

@onready var forest1 = preload("res://audio/forest1.mp3")
@onready var forest2 = preload("res://audio/forest2.mp3")
@onready var forest3 = preload("res://audio/forest3.mp3")
@onready var ice1 = preload("res://audio/ice1.mp3")
@onready var ice2 = preload("res://audio/ice2.mp3")
@onready var ice3 = preload("res://audio/ice3.mp3")
@onready var volcano1 = preload("res://audio/volcano1.mp3")
@onready var volcano2 = preload("res://audio/volcano2.mp3")
@onready var volcano3 = preload("res://audio/volcano3.mp3")

@onready var fmusic=[forest1,forest2,forest3]
@onready var imusic=[ice1,ice2,ice3]
@onready var vmusic=[volcano1,volcano2,volcano3]

@onready var musics = [fmusic,imusic,vmusic]
@onready var cmusic = [forest1,forest2,forest3]
var current_terrain
@export var style_requirement= 2000000
@export var points_to_style_mult = 10
const timegod_revive = preload("res://audio/timegod_revive.mp3")

func play_death():
	$Cutscene/AnimatedSprite2D.visible = true
	$Cutscene/AnimatedSprite2D.frame = 0
	$Cutscene/AnimatedSprite2D.play("default")
	$Cutscene/AnimatedSprite2D.animation_finished.connect(stop_death,CONNECT_ONE_SHOT)
	sound(timegod_revive)
func stop_death():
	$Cutscene/AnimatedSprite2D.visible = false
	$Cutscene/AnimatedSprite2D.stop()
	_restart()

var fought_phoenix = false
var cmusicv 

func play_out():
	
	print("1")
	if not out_played:
		cmusicv=music_volume
		print("2")
		out_played = true
		get_tree().paused = true
		change_volume(-1000,true)
		if ((style_mult_mult * (points*points_to_style_mult + style)*(1.0+style_mult+stat_value(3)))) > style_requirement:
			$Cutscene/AnimatedSprite2D.visible = true
			$Cutscene/AnimatedSprite2D.frame = 0
			$Cutscene/AnimatedSprite2D.play("out")
			$Cutscene/AnimatedSprite2D.animation_finished.connect(stop_out,CONNECT_ONE_SHOT)
			
			win = true
		else:
			print("3")

			$Cutscene/AnimatedSprite2D.visible = true
			$Cutscene/AnimatedSprite2D.frame = 0
			$Cutscene/AnimatedSprite2D.play("out_fake")
			$Cutscene/AnimatedSprite2D.animation_finished.connect(stop_fake,CONNECT_ONE_SHOT)
			win = false

func stop_out():
	change_volume(80+cmusicv,true)
	get_tree().paused = false
	$Cutscene/AnimatedSprite2D.visible = false
	$Cutscene/AnimatedSprite2D.stop()
	win = true
func stop_fake():
	change_volume(80+cmusicv,true)
	get_tree().paused = false
	$Cutscene/AnimatedSprite2D.visible = false
	$Cutscene/AnimatedSprite2D.stop()
var win	= false 

	

func unstuck():
	var randx = randf()*10-5
	var randy = randf()*10
	var randz = randf()*10-5
	#good nuff
	_player.position = Vector3(_player.position.x+randx,_player.position.y+randy,_player.position.z+randz)
func change_biome(i: int) -> void:
	if i == 3:
		i=0
	if biome_terrains[i]: 
		wave_locked = false
		_world.remove_child(current_terrain) #cant use name,, idk why but need direct access
		current_terrain.queue_free()
		current_terrain = biome_terrains[i].instantiate()
		current_terrain.name = "Terrain"
		_world.add_child(current_terrain)

		cmusic = musics[i]
		mus1.stream = cmusic[0]
		mus2.stream = cmusic[1]
		mus3.stream = cmusic[2]
		update_threat()
		
		for p in [mus1, mus2, mus3]:
			var mus = p.stream
			mus.loop = true
			p.stop()
			p.play(0.0)
		await get_tree().physics_frame
		var spawn = current_terrain.get_node_or_null("PlayerSpawn")
		if spawn == null:
				spawn = current_terrain.find_child("PlayerSpawn", true, false) #incase efail
		_ability._begin_transform_in()
		_player.global_position = spawn.global_position
		_player.global_rotation = spawn.global_rotation
		_player.velocity = Vector3(0,0,0)
		for e in get_tree().get_nodes_in_group("enemies"):
			if not e.dead:
				e._die()
		for e in get_tree().get_nodes_in_group("chests"):
			e.queue_free()
		for e in get_tree().get_nodes_in_group("cannons"):
			e.queue_free()
		current_island = i
		get_tree().paused = false #for cutscene if we have time
		Engine.time_scale = 1.0
		await get_tree().create_timer(0.1).timeout
		_start_intermission()
		var env = _world.get_node_or_null("WorldEnvironment")
		if env:
			var envi: Environment = env.environment
			match i:
				0:  #orest
					envi.background_mode = Environment.BG_SKY
					envi.sky.sky_material = forest_sky
					envi.ambient_light_color = Color(1.0, 1.0, 1.0, 1.0)
					envi.fog_light_color = Color(0.605, 0.867, 0.595, 1.0)
				1:  #snow
					envi.background_mode = Environment.BG_SKY
					envi.sky.sky_material = aurora_sky
					envi.ambient_light_color = Color(0.121, 0.0, 0.279, 1.0)
					envi.fog_light_color = Color(0.034, 0.132, 0.168, 1.0)
				2:  #volcano
					envi.ambient_light_color = Color(1.0, 0.433, 0.282, 1.0)
					envi.fog_light_color = Color(1.0, 0.385, 0.343, 1.0)
					envi.fog_enabled = false
					envi.volumetric_fog_enabled = false
					envi.background_mode = Environment.BG_SKY
					envi.sky.sky_material = volcano_sky
					envi.background_color = Color(0.619, 0.345, 0.207, 1.0)

func cannon_entered(trans,marker):
	_player.position = marker.global_position
	_ability._begin_transform_in()
	_ball.position = marker.global_position
	await get_tree().create_timer(0.5).timeout
	sound(cannon_shot)
	_ball.position = marker.global_position
	_player.position = marker.global_position
	_ball.velocity = trans.basis.z.normalized()*100 + Vector3(0,100,0) 
	await $HUD.fade(1.0,5)
	$HUD.fade(0.0,0.5)
	change_biome(current_island+1) 


func change_volume(valuediff:float,music:bool)->void:
	if music:
		music_volume=maxf(-80.0,music_volume+valuediff)
		for player in get_children():
			if player is AudioStreamPlayer and player == active:
				player.volume_db=music_volume
	else:
		for player in get_children():
			if player is AudioStreamPlayer and not player in [mus1,mus2,mus3]:
				player.volume_db=sfx_volume
		sfx_volume+=valuediff
		
func sound(stream: AudioStream) -> void: #random pitch
	var player = AudioStreamPlayer.new()
	player.stream = stream
	player.pitch_scale = randf_range(0.8, 1.2)
	player.volume_db = sfx_volume
	add_child(player)
	player.finished.connect(player.queue_free) 
	player.play()

func unfade():
	$HUD/ColorRect.visible = true
	await create_tween().tween_property($HUD/ColorRect, "modulate:a", 0.0, 2.0).finished
	$HUD/ColorRect.visible = false


var active

func _ready() -> void:
	
	
	mus1.volume_db = -14.0
	mus2.volume_db = -80.0
	mus3.volume_db = -80.0
	mus1.play(0.0)
	mus2.play(0.0)
	mus3.play(0.0)
	active = mus1
	
	unfade()
	randomize()
	_world = get_parent()
	current_terrain = _world.get_node_or_null("Terrain")
	_player = _world.get_node("Player")
	_ability = _player.get_node("SpiritAbility")
	_ball = _ability.get_node("SpiritBall")
	_ball_base_bounces = _ball.max_bounces
	_ball_base_flight = _ball.max_flight_time
	_ball_base_restitution = _ball.restitution
	_ball_base_gravity = _ball.gravity
	_ball_base_enemy_restitution = _ball.enemy_restitution
	
	_ability_miss_cooldown = _ability.miss_cooldown
	_ability_hit_cooldown = _ability.hit_cooldown
	_ability_min_launch_speed = _ability.min_launch_speed
	_ability_max_launch_speed = _ability.max_launch_speed
	_ability_max_charge_time= _ability.max_charge_time
	_ability_min_charge_time=_ability.min_charge_time
	_ability_max_dashes = _ability.max_dashes 
	
	health = max_health
	_ability.charge_started.connect(_on_charge_started)
	_ability.charge_ended.connect(_on_charge_ended)
	_ability.ball_bounced.connect(_on_ball_bounced)
	_ability.ball_hit_enemy.connect(_on_ball_hit_enemy)
	_ball.finished.connect(_on_ball_finished)
	var stream := mus1.stream as AudioStreamMP3
	if stream:
		stream.loop = true
	mus1.play()
	_apply_stats()
	in_intermission = true
	_intermission_left = first_wave_delay
	_emit_all.call_deferred()


func _emit_all() -> void:
	health_changed.emit(health, max_health)
	wave_changed.emit(wave)
	enemies_changed.emit(0)
	points_changed.emit(points)
	kills_changed.emit(kills)
	stats_changed.emit()


func player_target() -> Vector3:
	return _ability.target_position()


func player_vulnerable() -> bool:
	return not over and _ability.is_vulnerable()


func ability() -> Node: #why does this exist      im not touching this
	return _ability


func stat_value(stat: Stat) -> float: #updates stat
	var level: int = levels[stat]
	match stat:
		Stat.SPEED:
			return base_speed_multiplier + speed_per_level * float(level - 1)
		Stat.DAMAGE:
			return base_damage + damage_per_level * float(level - 1)
		Stat.HEALTH:
			return base_max_health + health_per_level * float(level - 1)
		_:
			return 1.0 + style_mult_per_level * float(level - 1)


func stat_text(stat: Stat) -> String: #returns the stat in text form eg 2m/s
	match stat:
		Stat.SPEED:
			return "%.1f m/s" % (_player.run_speed * stat_value(stat))
		Stat.DAMAGE:
			return "%d dmg" % int(stat_value(stat))
		Stat.HEALTH:
			return "%d hp" % int(stat_value(stat))
		_:
			return "%d x %.2f = %d" % [style,(style_mult+stat_value(stat)),style_mult_mult * style*(1.0+style_mult+stat_value(stat))]


func upgrade_cost(stat: Stat) -> int:
	return upgrade_cost_step * int(levels[stat])


func try_upgrade(stat: Stat) -> bool:
	var cost := upgrade_cost(stat)
	if points < cost:
		return false
	points -= cost
	levels[stat] = int(levels[stat]) + 1
	_apply_stats()
	points_changed.emit(points)
	stats_changed.emit()
	health_changed.emit(health, max_health)
	style_changed.emit()
	return true

@onready var manager = $"../Player/ItemManage"
#stats: health, damage, damage_mult, speed_mult, bounces, cooldown_mult, 
#draw_mult, gravity_mult, restitution_mult, extra_dash, combo_mult, charge_power_mult, style_mult

#i dont like this implementation of stats but im too lazy to rewrite it so enjoy this mess
# x=y + z  where x is the stat, y is the base value, or value from the shop stat, and z is value from upgrades
#multipliers * instead so 50% is 0.5

func _apply_stats() -> void: 
	var stats= manager.stats
	
	_player.speed_multiplier = max(0,stat_value(Stat.SPEED) * stats.get("speed_mult",1))
	_ability.damage = (stat_value(Stat.DAMAGE) + stats.get("damage",0)) * stats.get("damage_mult",1) 
	style_mult = stat_value(Stat.STYLE) + stats.get("style",0)
	
	_ball.max_bounces = _ball_base_bounces+ stats.get("bounces",0)
	_ball.gravity =_ball_base_gravity * stats.get("gravity_mult",1)
	_ball.restitution =_ball_base_restitution * stats.get("restitution_mult",1)
	_ability.max_dashes = _ability_max_dashes + stats.get("extra_dash",0)
	_ability.miss_cooldown = _ability_miss_cooldown * stats.get("cooldown_mult",1)
	_ability.hit_cooldown = _ability_hit_cooldown* stats.get("cooldown_mult",1)
	_ability.max_charge_time = _ability_max_charge_time* stats.get("draw_mult",1)
	_ability.min_charge_time= _ability_min_charge_time* stats.get("draw_mult",1)
	_ability.min_launch_speed = _ability_min_launch_speed * stats.get("charge_power",1)
	_ability.max_launch_speed = _ability_max_launch_speed * stats.get("charge_power",1)
	
	#_player.max_dashes = max_dashes
	parry_kb = stats.get("parry_kb",0)
	max_dashes=base_max_dashes+ stats.get("extra_dash",0)
	base_style_mult = base_base_style_mult + stats.get("combo_mult",1)
	
	
	var mult:float = max_health
	max_health = (int(stat_value(Stat.HEALTH)) + stats.get("health",0)) * stats.get("health_mult",1)
	health *= max_health  / mult
	health_changed.emit(health,max_health)

@onready var mus1 = $Music
@onready var mus2 = $Music2
@onready var mus3 = $Music3

func find_closest_enemy(cpos,r,exclude)->Node3D:
	var closest = null
	var closest_dist = 999
	for e in get_tree().get_nodes_in_group("enemies"):
		if not e in exclude:
			var dist = cpos.distance_squared_to(e.global_position)
			if dist < r:
				if dist < closest_dist:
					closest_dist=dist
					closest = e 
	return closest
			


func change_music(m)->void:
	if m != active:
		var tween = create_tween().set_parallel( true)
		tween.tween_property(m,"volume_db", music_volume,0.5)
		tween.tween_property(active,"volume_db", -80.0,2)
		active=m

		
func _process(delta: float) -> void:
		
	if get_tree().paused: #dual purpose of ensuring run tiume is accurate, and not incrmenting wave times in menus
		return
		
	run_time += delta
	$Inventory.refresh_time()
	
	if in_intermission:
		_intermission_left -= delta
		intermission_changed.emit(maxf(_intermission_left, 0.0), wave > 0)
		if _intermission_left <= 0.0:
			_start_wave()
		return
	if _queue.size() > 0:
		_spawn_timer -= delta
		if _spawn_timer <= 0.0:
			_spawn_timer = spawn_interval
			_spawn(_queue.pop_back())
	elif alive <= 0:
		_start_intermission()
	
func start_bar()->void:
	$HUD/Root/BossBar.visible = true
	create_tween().tween_property($HUD/Root/BossBar,"position",Vector2(0,0),0.3)
	$HUD/Root/WaveLabel.visible =false
	$HUD/Root/EnemiesLabel.visible =false
	$HUD/Root/BossBar/TextureProgressBar.value = 100
	$HUD/Root/BossBar/Label.text = boss_name[current_island]
func stop_bar()->void:
	await create_tween().tween_property($HUD/Root/BossBar,"position",Vector2(0,-114),0.3).finished
	$HUD/Root/BossBar.visible = false
	$HUD/Root/WaveLabel.visible =true
	$HUD/Root/EnemiesLabel.visible =true
	
func update_bar(h,max)->void:
	start_bar()
	$HUD/Root/BossBar/TextureProgressBar.value = h/max * 100
func _start_intermission() -> void:
	in_intermission = true
	if wave > 0 and wave % 10 == 0:
		_intermission_left = intermission_time_boss
		$HUD/Root/Notice.text = "Enter the Cannon!"
	else:
		_intermission_left = intermission_time
	intermission_changed.emit(_intermission_left, true)
	
func update_threat()->void:
	threat = ((wave - 1) % 10) + 1 + (1.0/((health/max_health)*(health/max_health)))*3
	if wave % 10 == 0 and wave > 0:
		change_music(mus3)
	elif threat > threat2:
		change_music(mus3)
	elif threat > threat1:
		change_music(mus2)
	else:
		change_music(mus1)
	print("threat:",threat)
	

func _start_wave() -> void:
	update_threat()
	if shop_open:
		set_shop_open(false)
	in_intermission = false
	if not wave_locked:
		wave += 1
	_queue = _compose(wave)
	_spawn_timer = 0.0
	intermission_changed.emit(0.0, false)
	wave_changed.emit(wave)
	enemies_changed.emit(_queue.size() + alive)


func _compose(number: int) -> Array[int]: #someone help im pullig an all nigher
	var total = base_enemy_count + enemies_per_wave * (number - 1)
	var bats = 0
	var goblins = 0
	var wolves = 0
	var ice_bats = 0
	var ice_slimes = 0
	var goblinboss = 0
	var yeti = 0
	var slimes = 0
	var lava_slimes = 0
	var baby_phoenix = 0
	var golems = 0
	var phoenix = 0
	
	if current_island == 0:
		if number >= 2:
			goblins = int(round(float(total) * minf(0.2 + 0.05 * float(number - 2), 0.45)))
		if number >= 3:
			bats = int(round(float(total) * minf(0.15 + 0.04 * float(number - 3), 0.3)))
		if number % 10 == 0:
			goblinboss = 1
			wave_locked=true
		slimes = maxi(total - goblins - bats, 1)
			
	elif current_island == 1: 
		
		wolves = int(round(float(total) * minf(0.25 + 0.04 * float(number - 11), 0.45)))
		ice_bats = int(round(float(total) * minf(0.15 + 0.04 * float(number - 3), 0.3)))
		if number % 10 == 0:
			yeti = 1
			wave_locked=true
		ice_slimes = maxi(total - wolves - ice_bats, 1)
		
	elif current_island == 2:
		golems = int(round(float(total) * minf(0.25 + 0.04 * float(number - 11), 0.45)))
		baby_phoenix = int(round(float(total) * minf(0.15 + 0.04 * float(number - 3), 0.3)))
		if number % 10 == 0:
			phoenix = number / wave
			wave_locked=true
		lava_slimes = maxi(total - golems - baby_phoenix , 1)
		
	var list: Array[int] = []
	for i in slimes:
		list.append(0)
	for i in goblins:
		list.append(1)
	for i in bats:
		list.append(2)
	for i in goblinboss:
		list.append(3)
	for i in wolves:
		list.append(4)
	for i in ice_bats:
		list.append(5)
	for i in ice_slimes:
		list.append(6)
	for i in yeti:
		list.append(7)
	
	for i in lava_slimes:
		list.append(8)
	for i in golems:
		list.append(9)
	for i in baby_phoenix:
		list.append(10)
	for i in phoenix:
		list.append(11)
	list.shuffle()
	return list

func unstuck_enemies():
	for e in get_tree().get_nodes_in_group("enemies"):
		e.position = _player.position + Vector3(0,10,0)

func _spawn_point(flying: bool) -> Vector3: #i dont understand this
	var space := _world.get_world_3d().direct_space_state
	var center := _player.global_position
	for attempt in 12:
		var angle := randf() * TAU
		var radius := randf_range(spawn_radius_min, spawn_radius_max)
		var spot := center + Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		spot.x = clampf(spot.x, -arena_limit, arena_limit)
		spot.z = clampf(spot.z, -arena_limit, arena_limit)
		var query := PhysicsRayQueryParameters3D.create(spot + Vector3.UP * 60.0, spot + Vector3.DOWN * 60.0)
		query.collision_mask = 1
		var hit := space.intersect_ray(query)
		if hit and hit.normal.y > 0.8 and hit.position.y < 3.0 and hit.position.y > -1.0:
			if flying:
				return hit.position + Vector3.UP * 5.0
			return hit.position + Vector3.UP * 0.3
	return center + Vector3(spawn_radius_min, 4.0, 0.0)


func _spawn(k: int) -> void:
	var scene := slime_scene
	if k == 1:
		scene = goblin_scene
	elif k == 2:
		scene = bat_scene
	elif k == 3:
		scene = goblinboss_scene
	elif k == 4:
		scene = wolf_scene
	elif k == 5:
		scene = ice_bat_scene
	elif k == 6:
		scene = ice_slime_scene
	elif k == 7:
		scene = yeti_boss_scene
	elif k == 8:
		scene = lava_slime_scene
	elif k == 9:
		scene = golem_scene
	elif k == 10:
		scene = baby_phoenix_scene
	elif k == 11:
		scene = phoenix_boss_scene
	

		
	if scene == null:
		return
		
	var enemy: CharacterBody3D = scene.instantiate()
	enemy.game = self
	_world.add_child(enemy)
	enemy.global_position = _spawn_point(enemy.flying)
	enemy.scale_for_wave(wave)
	enemy.died.connect(_on_enemy_died)
	if enemy.has_signal("SummonBats"):
		enemy.SummonBats.connect(SpawnBats)
	if enemy.has_signal("Stomps"):
		enemy.Stomps.connect(SpawnRocks)
	if enemy.has_signal("HurtPlayer"):
		enemy.HurtPlayer.connect(BossBounce)
		
	if enemy.has_signal("SummonWolves"):
		enemy.SummonWolves.connect(SpawnWolves)
	if enemy.has_signal("IceSlam"):
		enemy.IceSlam.connect(SpawnIceSpikes)
	if enemy.has_signal("Snowball"):
		enemy.Snowball.connect(SpawnSnowball)
	if enemy.has_signal("SummonPhoenix"):
		enemy.SummonPhoenix.connect(SpawnBabyPhoenix)
	if enemy.has_signal("Tornado"):
		enemy.Tornado.connect(SpawnTornado)
	if enemy.has_signal("Fireball"):
		enemy.Fireball.connect(SpawnFireball)
	alive += 1
	enemies_changed.emit(_queue.size() + alive)

@export var common_rate = 0.05
@export var rare_rate = 0.03
@export var leg_rate = 0
@onready var boing = preload("res://audio/bioing.mp3")
const golem_death=preload("res://audio/golem_deathj.mp3")
const slime_death=preload("res://audio/slime_death.mp3")
const flinx_death=preload("res://audio/flinx_death.mp3")
const wolf_death = preload("res://audio/wolf_death.mp3")
const phoenix_death=preload("res://audio/phoenixbaby_death.mp3")
const boss_death = preload("res://audio/slice.mp3")

func _on_enemy_died(enemy: Node) -> void:

	enemy_died.emit(enemy)
	if randf() < common_rate:
		spawn_chest(enemy.position, 0)
	if randf() < rare_rate:
		spawn_chest(enemy.position, 1)
		
	if enemy.is_boss():
		spawn_chest(enemy.position, 2)
		spawn_chest(enemy.position, 1)
		spawn_chest(enemy.position, 0)
		spawn_chest(enemy.position, 0)
		if current_island == 2 and not fought_phoenix:
			
			$HUD/Root/freeplay.visible = true
			print("outro")
			fought_phoenix=true #so cant abuse freeplay
			play_out()
			var t
			if win:
				t = "\nRestart to get a different end, or continue in freeplay!"
			else:
				t = "\nRestart to get the good end, or continue in freeplay!"
			$HUD/Root/freeplay.text = "Freeplay Activated!" + " Style acheived: " + str((style_mult_mult * (points*points_to_style_mult + style)*(1.0+style_mult+stat_value(3)))) + "/" + str(style_requirement)+t
	alive = max(alive-1,0)
	kills += 1
	points += int(enemy.points)
	style+= style_per_enemy
	match int(enemy.kind):  #death sounds
		0:
			sound(slime_death)
		1:
			sfx_goblin_death.play()
		2:
			sfx_bat_death.play()
		3:
			pass
		4:
			sound(wolf_death)
		5:
			sfx_bat_death.play()
		6:
			sound(slime_death)
		7:
			pass
		8:
			sound(slime_death)
		9:
			sound(golem_death)
		10:
			sound(phoenix_death)
		11:
			pass
	if enemy.is_boss(): 
		sound(boss_death)
		stop_bar()
		style_popup.emit("Boss killed! +10")
	else:
		style_popup.emit("Enemy killed +5")
	kills_changed.emit(kills)
	points_changed.emit(points)
	style_changed.emit()

	enemies_changed.emit(_queue.size() + alive)
	

func parry(amount:float, source: Node)->void:
	$HUD/Parry.visible = true
	get_tree().paused = true
	await get_tree().create_timer(0.2).timeout
	$HUD/Parry.visible = false
	get_tree().paused = false
	sfx_parry.play()
	source.take_hit(amount+parry_damage,-_player.global_basis.z.normalized(),10+parry_kb) #it doesnt work well but goodnuff
	#cant even debug beaucse .basis z just returns 1.0????????
	style_popup.emit("Parry +10")
	style+= style_per_parry
		
var damage_label = preload("res://scenes/damage_numbers.tscn")
func damage_numbers(source:Node,amount:float)->void:
	if source:
		var n = damage_label.instantiate()
		get_tree().current_scene.add_child(n)
		n.global_position = source.global_position+Vector3(0,2,0)
		n.damage(amount)
func damage_player(amount: float, source: Node) -> void:
	if over or not _ability.is_vulnerable():
		return
	#thank you random reddit thread
	if source:
		var f =$"../Player"._model.global_basis.z #what does this mean
		var t= source.global_position - $"../Player".global_position
		f.y = 0
		t.y = 0
		if $"../Player"._shot_active("slash_shot") and rad_to_deg(f.angle_to(t)) < 45.0: #checks if in front for parry
			parry(amount, source)
			return
	if manager.is_shield():
		return
	damage_player_s.emit(amount, source)
	update_threat()
	damage_numbers($"../Player",amount)
	health = maxf(health - amount, 0.0)
	health_changed.emit(health, max_health)
	player_hurt.emit()
	sfx_damage.play()
	if source and int(source.kind) == 1: #doesnt play on parry
		sfx_goblin_attack.play()
	if health <= 0.0:
		if manager.effects.has("revive"):
			if manager.effects["revive"].count > 0:
				manager.effects["revive"].count-=1
				sound(_rewind)
				heal_player(100)
				update_threat()
				return
		_game_over()

func heal_player(amount: float) -> void:
	health = minf(health+amount,max_health)
	health_changed.emit(health, max_health)

func _on_charge_started() -> void:
	sfx_charge.play()


func _on_charge_ended() -> void:
	sfx_charge.stop()


func _on_ball_bounced() -> void:
	sound(sfx_bounce)


func _on_ball_hit_enemy(_killed: bool) -> void:
	sound(sfx_bounce)
	
func _on_ball_finished()->void:
	sfx_land.play()
var cannon_scene=preload("res://scenes/cannon.tscn")
func _unhandled_input(event: InputEvent) -> void:
	if over:
		return
	if event is InputEventKey and event.pressed and not event.echo:

		if event.physical_keycode == KEY_B and (in_intermission or shop_open or debug) and wave > 0:
			set_shop_open(not shop_open)
		elif event.physical_keycode == KEY_ESCAPE and shop_open:
			set_shop_open(false)
		if event.physical_keycode == KEY_Q: 
			q()
		if event.is_action_pressed("inventory"):
			set_inventory_open(not inventory_open)
			
		if event.physical_keycode == KEY_F1: # -------------------------------------------------------------
			debug = not debug
			$HUD/Root/DebugLabel.visible = debug
		if event.physical_keycode == KEY_T and debug: # -------------------------------------------------------------
			change_music(mus1)
		if event.physical_keycode == KEY_Y and debug: # -------------------------------------------------------------
			change_music(mus2)
		if event.physical_keycode == KEY_U and debug: # -------------------------------------------------------------
			change_music(mus3)
		if event.physical_keycode == KEY_I and debug: # -------------------------------------------------------------
			set_chest_open(not chest_open,0)
		if event.physical_keycode == KEY_O and debug: # -------------------------------------------------------------
			set_chest_open(not chest_open,1)
		if event.physical_keycode == KEY_P and debug: # -------------------------------------------------------------
			set_chest_open(not chest_open,2)
		if event.physical_keycode == KEY_K and debug: # -------------------------------------------------------------
			for e in get_tree().get_nodes_in_group("enemies"):
				e._die()
		if event.physical_keycode == KEY_8 and debug:# -------------------------------------------------------------
			spawn_chest(_player.position + Vector3(0,10,0), 0)
		if event.physical_keycode == KEY_9 and debug:# -------------------------------------------------------------
			spawn_chest(_player.position + Vector3(0,10,0), 1)
		if event.physical_keycode == KEY_0 and debug:# -------------------------------------------------------------
			spawn_chest(_player.position + Vector3(0,10,0), 2)
		if event.physical_keycode == KEY_7 and debug:# -------------------------------------------------------------
			var cannon = cannon_scene.instantiate()
			_world.add_child(cannon)
			cannon.global_position = _player.global_position+Vector3(0,10,0)
			cannon.entered.connect(cannon_entered)
		if event.physical_keycode == KEY_J and debug:# -------------------------------------------------------------
			points = 9999999999
		if event.physical_keycode == KEY_H and debug:# -------------------------------------------------------------
			style = 9999999999
		if event.physical_keycode == KEY_L and debug: # -------------------------------------------------------------
			damage_player(10,null)
		if event.physical_keycode == KEY_G and debug: # -------------------------------------------------------------
					q_up()
		if event.physical_keycode == KEY_1 and debug: # -------------------------------------------------------------
					_spawn(0)
		if event.physical_keycode == KEY_2 and debug: # -------------------------------------------------------------
					match current_island:
						0:
							_spawn(3)
						1:
							_spawn(7)
						_:
							_spawn(11)
		if event.physical_keycode == KEY_3 and debug: # -------------------------------------------------------------
					change_biome(current_island+1)
		if event.physical_keycode == KEY_4 and debug: # -------------------------------------------------------------
					style=9999999999
		if event.physical_keycode == KEY_5 and debug: # -------------------------------------------------------------
					_queue=[]
				
		
const s2 = preload("res://audio/activate.mp3")
const _rewind = preload("res://audio/rewind.mp3")
func q():
	
	q_action.emit()

const s1 = preload("res://audio/refresh.mp3")
func q_up():
	sound(s1)
	q_active = true
	$HUD/Root/Notice.text = "Ability Up"
	await get_tree().create_timer(5).timeout
	$HUD/Root/Notice.text = ""

func set_chest_open(open: bool,rarity:int)->void:
	if open != chest_open:
		chest_open = open
		get_tree().paused = open
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED
		chest_toggled.emit(open,rarity)

func set_shop_open(open: bool) -> void:
	if open != shop_open:
		shop_open = open
		get_tree().paused = open
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED
		shop_toggled.emit(open)
	
func set_inventory_open(open: bool) -> void:
	if open != inventory_open:
		inventory_open = open
		get_tree().paused = open
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED
		inventory_toggled.emit(open)

func _game_over() -> void:
	$HUD/Root/BossBar.visible = false
	$GameOver/Root/hand.modulate.a=0.5
	$GameOver/Root/clock.modulate.a=0.5
	over = true
	_ability.cancel()
	_player.control_locked = true
	sfx_charge.stop()
	game_over_started.emit()
	await get_tree().create_timer(fade_time + 0.4, true, false, true).timeout
	game_over()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$GameOver/AudioStreamPlayer.play()
	create_tween().tween_property($GameOver/Dim,"modulate:a",0.0, 2.0)
	
	$GameOver.visible = true
	$Minimap.visible = false
	$HUD/Root/Style.visible = false

func game_over()->void:
	create_tween().tween_property(mus1, "volume_db", -80.0, 1.0)
	create_tween().tween_property(mus2, "volume_db", -80.0, 1.0)
	await create_tween().tween_property(mus3, "volume_db", -80.0, 1.0).finished
	mus1.stop()
	mus2.stop()
	mus3.stop()
	create_tween().tween_property($GameOver/AudioStreamPlayer, "volume_db", 0.0, 2.0)
	$GameOver/Root/Timer.start()
	
func _restart()->void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	Engine.physics_ticks_per_second = 60
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	
func _return_to_menu() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	Engine.physics_ticks_per_second = 60
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file(menu_scene)

var chest_scene = preload("res://scenes/chest.tscn")

func spawn_chest(pos,rarity)->void:
	var chest = chest_scene.instantiate()
	_world.add_child(chest)
	chest.setup(rarity)
	chest.position = pos
	chest.opened.connect(open_chest)

func open_chest(rarity):
	set_chest_open(true, rarity)


var rock_scene = preload("res://scenes/Rock.tscn")

func SpawnBats() -> void:
	var PlayerPos = player_target()
	for i in 5:
		var angle: float = TAU * i / 5
		var spot = PlayerPos + Vector3(cos(angle) * 6.0, 3.0, sin(angle) * 6.0)
		var bat = bat_scene.instantiate()
		bat.game = self
		_world.add_child(bat)
		bat.global_position = spot
		bat.died.connect(_on_enemy_died)
		alive += 1
	enemies_changed.emit(_queue.size() + alive)


func SpawnRocks(Position: Vector3) -> void:
	var PlayerPos = player_target()
	var direction = Vector3(PlayerPos.x - Position.x, 0.0, PlayerPos.z - Position.z).normalized()
	await get_tree().create_timer(0.5).timeout
	for i in 10:
		var spot = Position + direction * (2.0 + i * 7.5)
		SpawnOneRock(spot)
		await get_tree().create_timer(0.2).timeout

func SpawnOneRock(spot: Vector3) -> void:
	var rock = rock_scene.instantiate()
	_world.add_child(rock)
	rock.global_position = spot + Vector3(0.0, -2.0, 0.0)

	var tween = create_tween()
	tween.tween_property(rock, "global_position", spot, 0.15)
	tween.tween_interval(0.8)
	tween.tween_property(rock, "global_position", spot + Vector3(0.0, -2.0, 0.0), 0.4)
	tween.tween_callback(rock.queue_free)

	await get_tree().create_timer(0.15).timeout
	var PlayerPos = player_target()
	var distance = Vector2(PlayerPos.x - spot.x, PlayerPos.z - spot.z).length()
	if distance < 1.2:
		damage_player(15.0, null)
		
func SpawnPlayerRock(spot: Vector3,amount) -> void:
	var rock = rock_scene.instantiate()
	_world.add_child(rock)
	rock.global_position = spot + Vector3(0.0, -2.0, 0.0)
	rock.scale = Vector3(2,2,2)

	var tween = create_tween()
	tween.tween_property(rock, "global_position", spot, 0.15)
	tween.tween_interval(0.8)
	tween.tween_property(rock, "global_position", spot + Vector3(0.0, -2.0, 0.0), 0.4)
	tween.tween_callback(rock.queue_free)

	await get_tree().create_timer(0.15).timeout
	for e in get_tree().get_nodes_in_group("enemies"):
		var distance = Vector2(e.position.x - spot.x, e.position.z - spot.z).length()
		if distance < 1.2:
			e.take_hit(amount, Vector3(0,0,0),0)
		
func BossBounce(Amount: float) -> void:
	if over:
		return
	damage_numbers(_player, Amount)
	health = maxf(health - Amount, 0.0)
	health_changed.emit(health, max_health)
	player_hurt.emit()
	sfx_damage.play()
	if health <= 0.0:
		_game_over()
		
#snow #THERES 20 HOURS LEFT HELP MEM ME  MY TEAMATES HAVE ALL GIVEN UP WHY IS IT IN CAMEL CASE



func SpawnWolves() -> void:
	var player_pos = player_target()
	for i in 3:
		var angle: float = TAU * i / 3
		var spot = player_pos + Vector3(cos(angle) * 6.0, 1.0, sin(angle) * 6.0)
		var wolf = wolf_scene.instantiate()
		wolf.game = self
		_world.add_child(wolf)
		wolf.global_position = spot
		wolf.died.connect(_on_enemy_died)
		alive += 1
	enemies_changed.emit(_queue.size() + alive)
	
func SpawnIceSpikes(position: Vector3) -> void:
	for ring in 3:
		var radius = 3.0 + ring * 3.0
		for i in 8:
			var angle: float = TAU * i / 8
			var spot = position + Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
			_spawn_ice_spike(spot)
		await get_tree().create_timer(0.4).timeout

func _spawn_ice_spike(spot: Vector3) -> void:
	var spike = ice_spike_scene.instantiate()
	_world.add_child(spike)
	spike.global_position = spot + Vector3(0.0, -2.0, 0.0)
	var tween = create_tween()
	tween.tween_property(spike, "global_position", spot, 0.15)
	tween.tween_interval(0.8)
	tween.tween_property(spike, "global_position", spot + Vector3(0.0, -2.0, 0.0), 0.4)
	tween.tween_callback(spike.queue_free)
	await get_tree().create_timer(0.15).timeout
	var player_pos = player_target()
	var distance = Vector2(player_pos.x - spot.x, player_pos.z - spot.z).length()
	if distance < 1.2:
		damage_player(15.0, null)
func SpawnSnowball(position: Vector3) -> void:
	var player_pos = player_target()
	var direction = Vector3(player_pos.x - position.x, 0.0, player_pos.z - position.z).normalized()
	var start = position + direction * 3.0 + Vector3(0.0, 2.0, 0.0)
	var ball = snowball_scene.instantiate()
	_world.add_child(ball)
	ball.global_position = start
	var tween = create_tween()
	tween.tween_property(ball, "global_position", start + direction * 30.0, 1.2)
	tween.tween_callback(ball.queue_free)
	for t in 12:
		await get_tree().create_timer(0.1).timeout
		if not is_instance_valid(ball):
			return
		var distance = ball.global_position.distance_to(player_target())
		if distance < 3.0:
			damage_player(20.0, null)
			_player.velocity += direction * 25.0 + Vector3.UP * 6.0
			return
#VOLCANO THERES LIKE 10 HORUS LEFTTTTTTT

func SpawnBabyPhoenix() -> void:
	var player_pos = player_target()
	for i in 3:
		var angle: float = TAU * i / 3
		var spot = player_pos + Vector3(cos(angle) * 6.0, 1.0, sin(angle) * 6.0)
		var phoenix = baby_phoenix_scene.instantiate()
		phoenix.game = self
		_world.add_child(phoenix)
		phoenix.global_position = spot
		phoenix.died.connect(_on_enemy_died)
		alive += 1
	enemies_changed.emit(_queue.size() + alive)

func SpawnTornado(position: Vector3) -> void: 
	var lifetime = 5
	var speed = 10 #subject to change
	for i in 8:
		var angle = TAU*i/8.0 #8 cardinal directions
		var dir = Vector3(cos(angle), 0.0, sin(angle)).normalized()
		_spawn_tornado(position,dir,lifetime,speed)
		
		

func _spawn_tornado(spot: Vector3,dir,lifetime,speed) -> void: #flies in direction
	var torando = tornado_scene.instantiate()
	_world.add_child(torando)
	torando.global_position = spot + Vector3(0.0, -2.0, 0.0)
	var end= spot + dir*(speed*lifetime)
	
	var tween = create_tween()
	tween.tween_property(torando, "global_position", end, lifetime)
	tween.tween_callback(torando.queue_free)
	
	var player_pos = player_target()
	if Vector2(player_pos.x-spot.x,player_pos.z-spot.z).length_squared() < 1.44:
		damage_player(50.0, null)
		
		
		
func SpawnFireball(position):
	var count = 16
	var interval = 0.1
	var spread = deg_to_rad(14.0) #fireball volley attack w spread
	for i in count:
		var player_pos = player_target()
		
		var direction = Vector3(player_pos.x - position.x, 0.0, player_pos.z - position.z).normalized()
		var angle = direction.rotated(Vector3.UP, randf_range(-spread, spread)).normalized()
		angle = angle.rotated(angle.cross(Vector3.UP).normalized(), randf_range(-spread,spread)).normalized() #some bs
		#angle cross for perp y -> y randomiasaition (maybe???)
		var start = position + direction * 3.0 + Vector3(0.0, 2.0, 0.0)
		SpawnOneFireball(start,angle)
		await get_tree().create_timer(interval).timeout
		
	
func SpawnOneFireball(start: Vector3,dir) -> void:
	var ball = fireball_scene.instantiate()
	_world.add_child(ball)
	ball.global_position = start
	var tween = create_tween()
	tween.tween_property(ball, "global_position", start + dir * 30.0, 3)
	tween.tween_callback(ball.queue_free)
	for t in 12:
		await get_tree().create_timer(0.1).timeout
		if not is_instance_valid(ball):
			return
		var distance = ball.global_position.distance_to(player_target())
		if distance < 3.0:
			damage_player(100.0, null)
			_player.velocity += dir * 25.0 + Vector3.UP * 6.0
			return
