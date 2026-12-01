extends CharacterBody3D
signal entered(pos,angle)
var island_to_go_to


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.has_method("_setup_input") or body.has_method("bounce_velocity"):
		entered.emit(position,rotation)
