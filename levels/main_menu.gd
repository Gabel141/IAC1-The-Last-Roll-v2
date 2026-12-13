extends Node2D

@onready var UI: CanvasLayer = $"/root/Ui"

var default_color: Color = Color("8b2943")
var hover_color: Color = Color("c28462")

func _on_start_mouse_entered() -> void:
	$Control/ColorRect.color = hover_color

func _on_start_mouse_exited() -> void:
	$Control/ColorRect.color = default_color


func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://levels/level_1.tscn")

func _ready() -> void:
	if UI.visible:
		UI.hide()
	if get_tree().paused:
		get_tree().paused = not get_tree().paused
		UI.get_node("PauseScreen").hide()
