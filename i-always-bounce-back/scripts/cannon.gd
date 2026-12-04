extends CharacterBody3D
signal entered(trans,marker)
@export var ylimit := -15.0
var island_to_go_to
func _ready() -> void:
	add_to_group("cannons")
var triggered = false
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if global_position.y < ylimit:
		var player = get_tree().get_first_node_in_group("players")
		position = player.position+Vector3(0,10,0)
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()


func _on_area_3d_body_entered(body: Node3D) -> void:
	if not triggered:
		if body.has_method("_setup_input") or body.has_method("bounce_velocity") or body.has_method("_stop_charge_effects"):
			triggered=true
			entered.emit(global_transform,$player)
