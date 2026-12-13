extends Node2D

@onready var spawner: Node2D = $EnemySpawner
@onready var UI: CanvasLayer = $"/root/Ui"

var next_wave_button
var next_wave_label

var enemy_waves: Array = [
	{
		"Total Enemies": 0,
		"Skeletons": 0
	},
	{
		"Total Enemies": 10,
		"Skeletons": 5
	},
	{
		"Total Enemies": 20,
		"Skeletons": 10
	},
	{
		"Total Enemies": 22,
		"Skeletons": 10,
		"Big Skeletons": 1
	},
	{
		"Total Enemies": 26,
		"Skeletons": 12,
		"Big Skeletons": 1
	},
	{
		"Total Enemies": 4,
		"Big Skeletons": 2
	},
	{
		"Total Enemies": 44,
		"Skeletons": 20,
		"Big Skeletons": 2
	}
]

var is_player_dead = false

func _process(_delta: float) -> void:
	if (Globals.total_enemy_count - Globals.enemies_slain) > 0:
		UI.get_node("EnemiesLeft").text = "Enemies Left: " + str(Globals.total_enemy_count - Globals.enemies_slain)


func _ready() -> void:
	Ui.show()
	SignalBus.wave_completed.connect(_wave_completed)
	SignalBus.player_died.connect(_player_died)
	if UI:
		UI.get_node("PauseScreen/ReturnMainMenu/ReturnButton").connect("pressed", _back_to_menu)
		next_wave_button = UI.get_node("NextWaveGroup").get_node("NextWaveButton")
		next_wave_label = next_wave_button.get_node("ColorRect/LabelContainer/Label")
		next_wave_label.text = "Start?"
		next_wave_button.connect("pressed", _start_game)
		UI.get_node("PauseGroup").get_node("PauseButton").connect("pressed", _pause_button_pressed)

func _start_game():
	print("game start")
	_begin_next_wave()
	next_wave_button.disconnect("pressed", _start_game)
	next_wave_button.connect("pressed", _begin_next_wave)
	UI.get_node("Debug").get_node("Button").connect("pressed", _force_end_wave)
	next_wave_label.text = "Next Wave?"

func _wave_completed():
	UI.get_node("EnemiesLeft").text = "Wave Completed"
	next_wave_button.show()


func _begin_next_wave():
	if is_player_dead:
		next_wave_label.text = "Start?"
		next_wave_button.connect("pressed", _start_game)
		UI.get_node("WaveCounter").hide()
		Globals.current_wave = 0
		Globals.total_enemies_slain = 0
		Globals.total_enemy_count = 0
		Globals.enemies_slain = 0
		UI.get_node("HealthBar").show()
		UI.get_node("Died").hide()
		get_tree().reload_current_scene()
	else:
		UI.get_node("UpgradeSelection").hide()
		print("begin next")
		Globals.current_wave += 1
		UI.get_node("WaveCounter").text = "Current Wave: " + str(Globals.current_wave)
		UI.get_node("WaveCounter").show()
		next_wave_button.hide()
		if Globals.current_wave >= enemy_waves.size():
			var last_wave = enemy_waves.size() - 1
			Globals.is_last_wave = true
			Globals.total_enemy_count = enemy_waves[last_wave]["Total Enemies"]
			spawner._spawn_enemies(enemy_waves[last_wave])
		else:
			spawner._spawn_enemies(enemy_waves[Globals.current_wave])
			Globals.total_enemy_count = enemy_waves[Globals.current_wave]["Total Enemies"]


func _player_died():
	Globals._reset_upgrades()
	Globals.is_last_wave = false
	is_player_dead = true
	next_wave_label.text = "Play Again?"
	next_wave_button.show()
	UI.get_node("WaveCounter").hide()
# I want Levels to pass dict values solely, move the above code somewhere reusable

func _force_end_wave():
	for enemy in $Enemies.get_children():
		enemy.queue_free()
	Globals._all_enemies_slain()


func _pause_button_pressed():
	get_tree().paused = not get_tree().paused
	if get_tree().paused:
		UI.get_node("PauseScreen").show()
	else:
		UI.get_node("PauseScreen").hide()


func _back_to_menu():
	Globals._reset_values()
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")
