extends Node

@onready var player: CharacterBody3D = $".."
@onready var ability: Node = $"../SpiritAbility"
@onready var ball: CharacterBody3D=$"../SpiritAbility/SpiritBall"
@onready var game = $"../../Game"

var items  = []
var stats = {}
var effects = {}

func _ready() -> void:
	pass
func _process(delta: float) -> void:
	if effects.has("slow_and_steady"):
		_slow_and_steady(delta)
	
func add_item(item: Dictionary) -> void:
	items.append(item)
	apply_effects(item)
	accumulate_stat(item)
	game._apply_stats()
	
#stats: health, damage, damage_mult, speed_mult, bounces, cooldown_mult, 
#draw_mult, gravity_mult, restitution_mult, extra_dash, combo_mult, charge_power_mult, style_mult



func accumulate_stat(item: Dictionary) -> void:
	for stat in ["speed", "damage", "health", "bounces", "extra_dash", "parry_kb"]:
		if item.has(stat):
			stats[stat] = stats.get(stat,0)+item[stat]
	for stat in ["health_mult","charge_power_mult","speed_mult","damage_mult", "cooldown_mult","draw_mult","gravity_mult","restitution_mult","combo_mult","style_mult"]:
		if item.has(stat):
			stats[stat] = stats.get(stat,1)*item[stat]
			print(stats) 
	
							   
func apply_effects(item: Dictionary) -> void: #holy mess
	if item.has("effect"):
		if not effects.has(item.effect): #see if first pickup
			effects[item.effect]={"count":0,"value":0.0} #add to effestcs list
			if item.effect in repeated_effects:
				repeated(item)   #hook repeated ones to whatever
		effects[item.effect].count+=1
		effects[item.effect].value+=item.get("effect_value",0.0) # add values and ocunt (using get so no crash)
		one_off(item)  #should be okay to do aslong as its not in both functions (applies oneoff functions)
		
				
func one_off(item:Dictionary): #one off can stay unstacked so remmeber not do do funky things for one offs
		match item.effect:
			"glass": 
				game.max_health = 50
				game.health = 50
				game.glassed = true
				game.health_changed.emit(game.health, game.max_health)
			"shureiken":
				_spawn_shureiken()
			"shield":
				_spawn_shield()
				
				
const _explosion = preload("res://scenes/explosion.tscn")
const _fire = preload("res://scenes/fire_debuff.tscn")
const _health = preload("res://audio/healprayer.mp3")
const _healthv = preload("res://audio/vampheal.mp3")
const _bolt  = preload("res://audio/electric.mp3")
const _pound = preload("res://audio/pound.mp3")
const _ignite = preload("res://audio/ignite.mp3")
const _freeze = preload("res://audio/freeze.mp3")
const _stop = preload("res://audio/stop.mp3")
const confuse = preload("res://audio/confuse.mp3")
const _shieldbreak = preload("res://audio/shieldbeak.wav")
const _shieldup = preload("res://audio/shieldup.wav")
const _click = preload("res://audio/click.mp3")
const _dice = preload("res://audio/crit.mp3")
const _swoosh = preload("res://audio/swoosh.mp3")
const _energise = preload("res://audio/energise.mp3")
const _cut = preload("res://audio/cut.mp3")
const _sparkle = preload("res://audio/sparkle.mp3")
const _electric = preload("res://audio/electric.mp3")
#spree,cursed,greed,stalwart_shield,crit,keybrand,slow_and_steady,armour_pierce,revive,q_nuke,sporebound,
#close_call,pierce,time_stop,heal,earthquake_on_land,overcharge,damage_trail,auto_bounce,
#shureiken,lightning_on_hit,shield,ice_debuff,fire_debuff,glass,heal_on_hit,confuse,explode_bounce,speed_hit,thorns



var repeated_effects = ["pierce","earthquake_on_land","revive","slow_and_steady","damage_trail","overcharge",
"stalwart_shield","cursed","greed","close_call","thorns","heal_on_hit","explode_bounce","chain_bolt","fire_debuff",
"ice_debuff","speed_hit","auto_bounce","confuse","heal","time_stop","armour_pierce","crit","keybrand","q_nuke",
"sporebound","spree","energiser"]


func repeated(item:Dictionary): #just binds functions bcus persistent should stack effect value
		match item.effect:
			"damage_trail":
				ability.dash_started.connect(_trail_damage)
				ball.finished.connect(__trail_damage)
			"overcharge":
				pass #external
			"slow_and_steady":
				pass #external
			"revive":
				pass #external
			"pierce":
				pass #external
			"spree":
				ball.enemy_hit.connect(_spree)
				ball.finished.connect(__spree)
			"earthquake_on_land":
				if stats.has("extra_dash"):
					stats["extra_dash"]=0
				can_bounce = false
				ball.finished.connect(_earthquake_on_bounce)
				ball.enemy_hit.connect(_earthquake_on_bounce)
			"energiser":
				game.q_action.connect(_energiser)
			"stalwart_shield":
				game.damage_player_s.connect(_stalwart_shield)
			"cursed":
				game.damage_player_s.connect(_cursed2)
				game.enemy_died.connect(_cursed)
			"greed":
				game.enemy_died.connect(_greed)
			"close_call":
				ball.enemy_hit.connect(_close_call)
			"thorns":
				game.damage_player_s.connect(_thorns)
			"heal_on_hit":
				ball.enemy_hit.connect(_heal)
			"explode_bounce":
				ball.bounced.connect(_explode)
				ball.enemy_hit.connect(_explode2)
			"chain_bolt":
				ball.enemy_hit.connect(_chain_bolt)
			"fire_debuff":
				ball.enemy_hit.connect(_fire_debuff)
			"ice_debuff":
				ball.enemy_hit.connect(_ice_debuff)
			"speed_hit":
				ball.enemy_hit.connect(_speed_hit)
			"auto_bounce":
				ball.enemy_hit.connect(_auto_bounce)
			"confuse":
				game.q_action.connect(_confuse)
			"heal":
				heals_left += 3
				game.q_action.connect(_heal2)
			"time_stop":
				game.q_action.connect(_time_stop)
			"speed_hit":
				ball.enemy_hit.connect(_speed_hit)
			"armour_pierce":
				ball.enemy_hit.connect(_armour_pierce)
			"crit":
				ball.enemy_hit.connect(_crit)
			"keybrand":
				pass #external
			"q_nuke":
				game.q_action.connect(_q_nuke)
			"sporebound":
				game.enemy_died.connect(_sporebound)
			


#spree,cursed,greed,stalwart_shield,,keybrand,slow_and_steady,revive,q_nuke,sporebound,
#close_call,pierce,earthquake_on_land,overcharge,damage_trail,auto_bounce,
#shureiken,lightning_on_hit


#effect functions remember to match parameters and use unused names (xyzabc) AND USE _ BECAUSE DEBUGGER WONT STFU

	
var trail_scene = preload("res://scenes/effervescence.tscn")
var trail
func _trail_damage():
	if not trail:
		game.sound(_sparkle)
		print("create")
		trail = trail_scene.instantiate()
		player.add_child(trail)
		trail.setup(effects["damage_trail"].value, effects["damage_trail"].count)
func __trail_damage():
	
	if trail:
		print("destroy")
		trail.queue_free()
var can_bounce = true
func _earthquake_on_bounce(_x=null,_y=null):
	game.sound(_pound)
	var radius = effects["earthquake_on_land"].count * 10
	var count = effects["earthquake_on_land"].count * 10
	var damage = (game.stat_value(1)*stats.get("damage_mult",1.0)) * effects["earthquake_on_land"].value
	var rock_damage = damage*2
	for e in get_tree().get_nodes_in_group("enemies"):
		var distance = Vector2(e.position.x - ball.position.x, e.position.z - ball.position.z).length()
		if distance < radius:
			e.take_hit(damage, Vector3(0,0,0),0,true)
	var spots = _random_spots(ball.position,radius,count,1)   
	for spot in spots:
		game.SpawnPlayerRock(spot,rock_damage)
		
func _random_spots(cpos,radius,count,exclusion)->Array:
	var spots = []
	for i in count:
		var d = lerpf(exclusion, radius, sqrt(randf())) #so no clup in center -> more rndom
		var a = randf() * TAU
		spots.append(cpos+Vector3(cos(a)*d, 0.0, sin(a)*d))
	return spots
var timer = 0 #cant use timers becus it checks every frame and dont want to create a billion timers each second
func _slow_and_steady(delta):
	if player.velocity.length() < 0.5 and not ability.is_ball():
		timer += delta
		if timer > 1:
			timer = 0
			game.heal_player(2*effects["slow_and_steady"].count)
	else:
		timer = 0
		
var sprees = 0
func _spree(enemy,killed):
	enemy.take_hit(effects["spree"].value*sprees,Vector3(0,0,0),0,true)
	if killed:
		sprees+=effects["spree"].count*3
		game._apply_stats()

func __spree():
	sprees=0

func _chain_bolt(enemy,_z):
	game.sound(_electric)
	var e =enemy
	var exclude = [e]
	var pos =e.global_position
	for i in effects["chain_bolt"].value:
		enemy = game.find_closest_enemy(pos,30,exclude)
		if enemy:
			exclude.append(enemy)
			_spawn_bolt(pos,enemy.global_position,1)
			enemy.take_hit(effects["chain_bolt"].count*5,Vector3(0,0,0),0,true)
			pos = enemy.position
		else:
			return
		
const bolt_scene=preload("res://scenes/bolt.tscn")
func _spawn_bolt(from,to,lifetime):
	var dist=(to-from).length()
	var dir = (to-from)/max(dist,0.00001) #division by 0 :pleading_face:
	var bolt = bolt_scene.instantiate()
	game._world.add_child(bolt)
	bolt.global_position = (from+to)*0.5
	bolt.global_basis = Basis(Quaternion(Vector3(0,1,0), dir)) #im not entirely sure what this does
	bolt.scale = Vector3(1,dist,1)
	await get_tree().create_timer(lifetime).timeout
	bolt.queue_free()
	
func _auto_bounce(enemy,_y):
	var exclude =[enemy]
	var target =game.find_closest_enemy(ball.global_position,35,exclude)
	if target:
		var dir = ((target.global_position+Vector3(0,0.5,0))-ball.global_position).normalized()
		var velo = (ability.max_launch_speed)
		ball.velocity = velo*dir
const shureiken_scene = preload("res://scenes/shureiken.tscn")
func _spawn_shureiken():
	game.sound(_cut)
	var shuriken = shureiken_scene.instantiate()
	player.add_child(shuriken)
	shuriken.setup(stats.get("damage_mult",1)*5)
	shuriken.global_position = player.global_position
func _energiser():
	
	if game.q_active:
		game.sound(_energise)
		var fire = _fire.instantiate()
		fire.global_position = player.global_position
		player.add_child(fire)
		(fire.draw_pass_1.surface_get_material(0) as StandardMaterial3D).albedo_color = Color.DARK_RED
		game.q_active = false
		ball.enemy_hit.connect(__energiser)
		await get_tree().create_timer(10).timeout
		fire.queue_free()
		ball.enemy_hit.disconnect(__energiser)
		await get_tree().create_timer(60).timeout
		game.q_up()
func __energiser(enemy,_y):
	enemy.take_hit((game.stat_value(1)*stats.get("damage_mult",1.0))*effects["energiser"].value,Vector3(0,0,0),0,true)
	
func _q_nuke():
	if game.q_active:
		game.q_active = false
		var radius = effects["q_nuke"].value
		for e in get_tree().get_nodes_in_group("enemies"):
			game.sound(game.sfx_explode)
			var nuke = _explosion.instantiate()
			game._world.add_child(nuke)
			nuke.scale = Vector3(radius,radius,radius)
			nuke.global_position = e.global_position
			nuke.start(10*stats.get("damage_mult",1)*effects["q_nuke"].count)
		await get_tree().create_timer(180).timeout
		game.q_up()
		
	
const mushroom = preload("res://scenes/mushroom.tscn")
func _sporebound(enemy):
	var shroom = mushroom.instantiate()
	game._world.add_child(shroom)
	shroom.position = enemy.position
	
func _close_call(enemy,_y):
	var r = game.health/game.max_health
	await get_tree().physics_frame
	enemy.take_hit(0.5/(r),Vector3(0,0,0),0,true)
	
func _greed(_enemy):
	game.points+=effects["greed"].value*effects["greed"].count
	game.style+=effects["greed"].value*effects["greed"].count
func _cursed2(amount,_y):
	game.health -= amount*effects["cursed"].count
	game.health_changed.emit(game.health,game.max_health)
func _cursed(enemy):
	game.points+=enemy.points*effects["cursed"].value
	game.style+=enemy.points*effects["cursed"].value

func _stalwart_shield(amount,_y):
	if effects["stalwart_shield"].count > 2:
		game.heal_player(8)
	elif effects["stalwart_shield"].count > 1:
		game.heal_player(6)
	else:
		game.heal_player(3)
	
func __keybrand(enemy,d):
	game.sound(_swoosh)
	if enemy.max_health == enemy.health+d:
		enemy.take_hit(d,Vector3(0,0,0),0,true)
func _crit(enemy,_y):
	if randf() < 0.05:
		game.sound(_dice)
		enemy.take_hit((game.stat_value(1)*stats.get("damage_mult",2.0))*effects["crit"].count,Vector3(0,0,0),0,true)
		
func _armour_pierce(enemy,_y):
	if enemy.is_boss():
		game.sound(_click)
		enemy.take_hit(game.stat_value(1)*effects["armour_pierce"].count,Vector3(0,0,0),0,true)
		
func _thorns(amount,src):
	if src:
		src.take_hit(amount*effects["thorns"].count,Vector3(0,0,0),0,true)
	
	
var shields = []
var shield_mesh = []
func render_shields():
	for i in shields.size():
		shield_mesh[i].visible = shields[i]
const shield_scene = preload("res://scenes/shield.tscn")
func _spawn_shield() -> void:
	game.sound(_shieldup)
	shields.append(true)
	var mesh = shield_scene.instantiate()
	var sphere= mesh.mesh.duplicate()
	sphere.radius = 1.2 + shields.size()-1 * 0.3
	sphere.height = sphere.radius * 2.0
	mesh.mesh = sphere
	mesh.position = Vector3(0.0, 0.9, 0.0)
	player.add_child(mesh)
	shield_mesh.append(mesh)
	render_shields()
func is_shield()->bool:
	for i in shields.size():
		if shields[i]:
			consume_shield(i)
			return true
	return false

func consume_shield(i):
	shields[i] = false
	game.sound(_shieldbreak)
	render_shields()
	await get_tree().create_timer(30).timeout
	render_shields()
	shields[i] = true
	game.sound(_shieldup)
	
func _speed_hit(enemy,_y):
	var dmg = max(player.velocity.length(),ball.velocity.length())*effects["speed_hit"].count
	var damage = (dmg*0.2*(game.stat_value(1)*stats.get("damage_mult",1.0))-(game.stat_value(1)*stats.get("damage_mult",1.0)))
	enemy.take_hit(damage,Vector3(0,0,0),0,true)
	print(damage)
	
func _confuse():
	var fires = []
	if game.q_active:
		game.sound(confuse)
		game.sound(game.s2)
		game.q_active = false
		
		for e in get_tree().get_nodes_in_group("enemies"):
			if e:
				var fire = _fire.instantiate()
				e.add_child(fire)
				fires.append(fire)
				fire.global_position = e.global_position
				(fire.draw_pass_1.surface_get_material(0) as StandardMaterial3D).albedo_color = Color.PURPLE
				e.move_speed *= effects["confuse"].value * -1
		await get_tree().create_timer(effects["confuse"].count * 10).timeout
		for e in get_tree().get_nodes_in_group("enemies"):
			if e:
				e.move_speed *= effects["confuse"].value * -1
		for e in fires:
			if e:
				e.queue_free()
		await get_tree().create_timer(180).timeout
		game.q_up()

func _time_stop():
	if game.q_active:
		game.sound(_stop)
		game.sound(game.s2)
		game.q_active = false
		for e in get_tree().get_nodes_in_group("enemies"):
			if e:
				e.move_speed *=  0.001
		await get_tree().create_timer(effects["time_stop"].count * 20).timeout
		for e in get_tree().get_nodes_in_group("enemies"):
			if e:
				e.move_speed *=  1000
		await get_tree().create_timer(120).timeout
		game.q_up()
		
var heals_left =0
func _heal2():
	if game.q_active and heals_left > 0:
		heals_left -= 1
		game.q_active = false
		game.heal_player(game.max_health / (2.0/effects["heal"].count))
		game.sound(_health)
		await get_tree().create_timer(30).timeout
		game.q_up()
func _ice_debuff(enemy,_y):
	if enemy:
		game.sound(_freeze)
		enemy.move_speed /= effects["ice_debuff"].value
		enemy.frost = true
		await get_tree().create_timer(effects["ice_debuff"].count*10).timeout #stacks x 10 is duration
		if enemy:
			enemy.frost = false
			enemy.move_speed *= effects["ice_debuff"].value
	
func _fire_debuff(enemy,_y):
	if enemy.has_method("take_hit"):
			game.sound(_ignite)
			var amount =  int(effects["fire_debuff"].count)
			var dmg =  int(effects["fire_debuff"].value)
			var fire = _fire.instantiate()
			enemy.add_child(fire)
			fire.global_position = enemy.global_position
			for i in amount*10:
				await get_tree().create_timer(1.0/amount).timeout
				if enemy==null or enemy.dead:
					return
				enemy.take_hit(dmg,Vector3(0,0,0),0,true)
			if enemy:
				fire.queue_free()


func _heal(_x,_y):
	game.heal_player(effects["heal_on_hit"].value) #stackable
	game.sound(_healthv)

func _explode(_x,_y,_z):
	game.sound(game.sfx_explode)
	var radius = effects["explode_bounce"].value
	var explosion = _explosion.instantiate()
	player.add_child(explosion)
	explosion.scale = Vector3(radius,radius,radius)
	explosion.global_position = player.global_position
	explosion.start(stats.get("damage_mult",1))
func _explode2(_x,_z):
	game.sound(game.sfx_explode)
	var radius = effects["explode_bounce"].value
	var explosion = _explosion.instantiate() #create new explosion and add to player (idt nessesary but eh)
	player.add_child(explosion)
	explosion.scale = Vector3(radius,radius,radius)*2
	explosion.global_position = player.global_position
	explosion.start(stats.get("damage_mult",1))
