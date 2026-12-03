extends Node3D

func _ready():
	await get_tree().create_timer(60).timeout
	queue_free()

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("enemies"):
		body.take_hit(1,Vector3(0,0,0),0)

func _process(_delta:float)->void:
	for e in $Area3D.get_overlapping_bodies():
		if e.is_in_group("enemies"):
			if not e.dead:
				damage(e)
func damage(e):
	e.take_hit(1,Vector3(0,0,0),0)
	await get_tree().create_timer(0.2).timeout
