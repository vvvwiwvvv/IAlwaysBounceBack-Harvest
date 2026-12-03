extends Node3D

@export var speed = 3

var damage = 5
func setup(dmg):
	damage = dmg
	
func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("enemies"):
		if not body.dead:
			body.take_hit(damage,Vector3(0,0,0),0)
func _process(delta:float)->void:
	rotation.y += delta*speed
