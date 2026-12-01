extends Node3D

@onready var fire = $GPUParticles3D3
@onready var smoke = $GPUParticles3D
@onready var area = $Area3D

func start(dmg) -> void:
	fire.emitting = true
	smoke.emitting = true
	print("1")
	await get_tree().physics_frame #otherwise it doesnt detect, something about intit
	await get_tree().physics_frame
	for e in area.get_overlapping_bodies():
		print("2")
		if e.is_in_group("enemies") and e.has_method("take_hit"):
			print("3")
			e.take_hit(scale.x*dmg,Vector3(0,0,0),0,true) #scales on oxplosion size 
		
	await fire.finished
	queue_free()
	
