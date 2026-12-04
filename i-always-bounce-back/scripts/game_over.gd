extends CanvasLayer

@onready var game = $".."
var rot = TAU/60
var rot2 = TAU*32.0/(360*60.0)
var on = true
var to_reset = 60
var ticks = 0
func _on_startagain_pressed() -> void:
	create_tween().tween_property($AudioStreamPlayer, "volume_db", -80.0, 2.0)
	await create_tween().tween_property($Dim,"modulate:a",1.0, 2.0).finished
	game.play_death()
	game.change_biome(0)


func _on_giveup_pressed() -> void:
	create_tween().tween_property($AudioStreamPlayer, "volume_db", -80.0, 2.0)
	await create_tween().tween_property($Dim,"modulate:a",1.0, 2.0).finished
	game._return_to_menu()


func _on_timer_timeout() -> void:
	if on:
		$AudioStreamPlayer.stream = load("res://audio/tick_on.mp3")
	else:
		$AudioStreamPlayer.stream = load("res://audio/tick_off.mp3")
	on=not on
	$AudioStreamPlayer.play()
	$Root/hand.rotation += rot
	$Root/hand2.rotation += rot2
	ticks+=1
	if ticks == to_reset:
		$AudioStreamPlayer.stream = load("res://audio/tick_done.mp3")
		rot = 0
		$AudioStreamPlayer.play()
		create_tween().tween_property($AudioStreamPlayer, "volume_db", -80.0, 2.0)
		await create_tween().tween_property($Dim,"modulate:a",1.0, 2.0).finished
		game._return_to_menu()
