extends CharacterBody3D
signal opened(rarity:int)

@onready var models = [$chestgreen,$chestblue,$chestred] 
@onready var modelsanim = [$chestgreen/AnimationPlayer,$chestblue/AnimationPlayer,$chestred/AnimationPlayer] 
var rarity
var open = false

func setup(r) -> void:
	add_to_group("chests")
	rarity =r
	for i in models.size():
		if i != rarity:
			models[i].queue_free()
	rotation.y = randf()*360 -180
	await get_tree().create_timer(120).timeout
	queue_free()



func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("players"):
		opened.emit(rarity)
		modelsanim[rarity].play("animation")
		open = true
		$Area3D.queue_free()
		
		
