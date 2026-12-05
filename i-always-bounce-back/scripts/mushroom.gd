extends Node3D

func _ready():
	await get_tree().create_timer(60).timeout
	queue_free()
var dps = 1
var timer=0

func _process(_delta:float)->void:
	timer-=_delta
	if timer < 0:
		for e in $Area3D.get_overlapping_bodies():
			if e.is_in_group("enemies"):
				if not e.dead: 
					e.take_hit(dps,Vector3.ZERO,0,true) 
