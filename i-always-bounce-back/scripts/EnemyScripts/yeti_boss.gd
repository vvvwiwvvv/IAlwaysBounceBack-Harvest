
extends "res://scripts/enemy.gd"

signal SummonWolves
signal IceSlam(Position: Vector3)
signal Snowball(Position: Vector3)
signal HurtPlayer(Amount: float)

enum State {Chase, Rest, Snowball, IceSlam}

var CurrentState := State.Chase
@export var RandomTimer = 10.0
@export var RestTime = 5.0
@export var AttackTime = 0.8
@export var BounceDamage = 15.0
var CoolDown = RandomTimer
var StateTimer = 0.0
const grunt = preload("res://audio/grunt.mp3")
const ice = preload("res://audio/ice.mp3")
const elk = preload("res://audio/elk.mp3")
const snowball = preload("res://audio/snowball.mp3")

var NormalSpeed = 0.0
var NormalDamage = 0.0
var NormalRange = 0.0
var NormalCooldown = 0.0

func _ready() -> void:
	super()
	kind = 7
	game.start_bar()
	CoolDown = RandomTimer
	_animation.play("Walking") # anim names must match the AnimationPlayer tho


func _physics_process(delta: float) -> void:
	if dead:
		super(delta)
		return

	match CurrentState:
		State.Chase:
			super(delta)
			if _attack_timer >= attack_cooldown - 0.05 and _attack_timer <= attack_cooldown + 0.05: #before was == might miss
				_animation.play("Attack")
				_animation.queue("Walking")
			CoolDown -= delta
			if CoolDown <= 0.0:
				CoolDown = RandomTimer
				SaveStats()
				var attack = SpecialAttack()
				if attack == "Snowball":
					DoSnowball()
				elif attack == "IceSlam":
					DoIceSlam()
				elif attack == "Summon":
					DoSummon()

		State.Snowball:
			super(delta)
			StateTimer -= delta
			if StateTimer <= 0.0:
				Snowball.emit(global_position)
				Rest()

		State.IceSlam:
			super(delta)
			StateTimer -= delta
			if StateTimer <= 0.0:
				IceSlam.emit(global_position)
				Rest()

		State.Rest:
			super(delta)
			StateTimer -= delta
			if StateTimer <= 0.0:
				LoadStats()
				CurrentState = State.Chase
				_animation.play("Walking")


func take_hit(amount: float, impulse: Vector3, force: float = 5, ignore_iframes = false) -> bool:
	if CurrentState != State.Rest:
		if impulse.length() > 0.1 and _hurt_timer <= 0.0 and not game.player_vulnerable(): #added impulse check if it do kb it will reflect
			_hurt_timer = 0.5
			HurtPlayer.emit(BounceDamage)
			game.sound(game.boing)
		return false
	amount = amount * 2
	game.update_bar(health - amount, max_health)
	return super(amount, impulse, force, ignore_iframes)


func SpecialAttack() -> String:
	var attacks = ["Snowball", "IceSlam", "Summon"]
	return attacks.pick_random()


func SaveStats() -> void:
	NormalSpeed = move_speed
	NormalDamage = damage
	NormalRange = attack_range
	NormalCooldown = attack_cooldown


func LoadStats() -> void:
	move_speed = NormalSpeed
	damage = NormalDamage
	attack_range = NormalRange
	attack_cooldown = NormalCooldown


func Rest() -> void:
	game.sound(grunt)
	CurrentState = State.Rest
	StateTimer = RestTime
	move_speed = 0.0
	attack_range = 0.0
	_animation.queue("Walking")


func DoSnowball() -> void:
	game.sound(snowball)
	CurrentState = State.Snowball
	StateTimer = AttackTime
	move_speed = 0.0
	attack_range = 0.0
	_animation.play("SnowBall")


func DoIceSlam() -> void:
	game.sound(ice)
	CurrentState = State.IceSlam
	StateTimer = AttackTime
	move_speed = 0.0
	attack_range = 0.0
	_animation.play("StoneWall")


func DoSummon() -> void:
	game.sound(elk)
	_animation.play("Summon")
	SummonWolves.emit()
	Rest()
