extends Control


const s1 = preload("res://audio/hover.ogg")
const s2 = preload("res://audio/confirm.ogg")
const s4 = preload("res://audio/unhover.ogg")
@onready var game = $"../../../.."

func _on_musicup_mouse_entered() -> void:
	game.sound(s1)


func _on_musicup_mouse_exited() -> void:
	game.sound(s4)


func _on_musicup_pressed() -> void:
	game.sound(s2)
	game.change_volume(1,true)



func _on_muicdown_mouse_entered() -> void:
	game.sound(s1)


func _on_muicdown_mouse_exited() -> void:
	game.sound(s4)

func _on_muicdown_pressed() -> void:
	game.sound(s2)
	game.change_volume(-1,true)

func _on_sfxdown_mouse_entered() -> void:
	game.sound(s1)


func _on_sfxdown_mouse_exited() -> void:
	game.sound(s4)


func _on_sfxdown_pressed() -> void:
	game.sound(s2)
	game.change_volume(-1,false)


func _on_sfxup_mouse_entered() -> void:
	game.sound(s1)


func _on_sfxup_mouse_exited() -> void:
	game.sound(s4)


func _on_sfxup_pressed() -> void:
	game.sound(s2)
	game.change_volume(1,false)


func _on_quit_mouse_entered() -> void:
	game.sound(s1)


func _on_quit_mouse_exited() -> void:
	game.sound(s4)


func _on_quit_pressed() -> void:
	game.sound(s2)
	game.set_inventory_open(false)
	game._return_to_menu()
	



func _on_unstuck_mouse_entered() -> void:
	game.sound(s1)


func _on_unstuck_mouse_exited() -> void:
	game.sound(s4)



func _on_unstuck_pressed() -> void:
	game.unstuck()
	game.sound(s2)
	




func _on_unstuckenemeis_pressed() -> void:
	game.sound(s2)
	game.unstuck_enemies()


func _on_unstuckenemeis_mouse_entered() -> void:
	game.sound(s1)


func _on_unstuckenemeis_mouse_exited() -> void:
	game.sound(s4)
