extends Node3D
var damage
func setup(dmg,amount):
	damage = dmg
	$GPUParticles3D.amount = amount*8
	

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("enemies"):
		body.take_hit(damage,Vector3(0,0,0),0)
