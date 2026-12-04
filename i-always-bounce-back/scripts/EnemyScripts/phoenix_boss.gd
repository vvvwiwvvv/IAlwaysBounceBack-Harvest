
extends "res://scripts/enemy.gd"

signal SummonPhoenix
signal Tornado(Position: Vector3)
signal Fireball(Position: Vector3)
signal HurtPlayer(Amount: float)

enum State {Chase, Rest, Fireball, Tornado}

var CurrentState := State.Chase
@export var RandomTimer = 10.0
@export var RestTime = 3.0
@export var AttackTime = 0.8
@export var BounceDamage = 15.0
var CoolDown = RandomTimer
var StateTimer = 0.0

const spawns = preload("res://audio/spawn.mp3")
const rest = preload("res://audio/resr.mp3")
const tornado = preload("res://audio/tornado.mp3")
const summoning = preload("res://audio/call.mp3")
const fireball = preload("res://audio/fireball.mp3")

var NormalSpeed = 0.0
var NormalDamage = 0.0
var NormalRange = 0.0
var NormalCooldown = 0.0

func _ready() -> void:
	super()
	kind = 11
	game.start_bar()
	game.sound(spawns)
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
				if attack == "Fireball":
					DoFireball()
				elif attack == "Tornado":
					DoTornado()
				elif attack == "Summon":
					DoSummon()

		State.Fireball:
			super(delta)
			StateTimer -= delta
			if StateTimer <= 0.0:
				Fireball.emit(global_position)
				Rest()

		State.Tornado:
			super(delta)
			StateTimer -= delta
			if StateTimer <= 0.0:
				Tornado.emit(global_position)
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
		if _hurt_timer <= 0.0 and not game.player_vulnerable():
			_hurt_timer = 0.5
			HurtPlayer.emit(BounceDamage)
		return false
	amount = amount * 2
	game.update_bar(health - amount, max_health)
	return super(amount, impulse, force, ignore_iframes)


func SpecialAttack() -> String:
	var attacks = ["Fireball", "Tornado", "Summon"]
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
	game.sound(rest)
	CurrentState = State.Rest
	StateTimer = RestTime
	move_speed = 0.0
	attack_range = 0.0
	_animation.queue("Walking")


func DoFireball() -> void:
	game.sound(fireball)
	CurrentState = State.Fireball
	StateTimer = AttackTime
	move_speed = 0.0
	attack_range = 0.0
	_animation.play("Fireball")


func DoTornado() -> void:
	game.sound(tornado)
	CurrentState = State.Tornado
	StateTimer = AttackTime
	move_speed = 0.0
	attack_range = 0.0
	_animation.play("Tornado")


func DoSummon() -> void:
	game.sound(summoning)
	_animation.play("Summon")
	SummonPhoenix.emit()
	Rest()
