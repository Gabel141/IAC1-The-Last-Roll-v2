class_name Globals
extends Node

static var current_wave = 0
static var total_enemy_count = 0
static var enemies_slain = 0
static var total_enemies_slain = 0
static var is_last_wave = false

static var player_attack_level = 0
static var player_defense_level = 0
static var player_utility_level = 0
static var player_upgrade_point = 0

static func _enemy_slain():
	enemies_slain += 1
	total_enemies_slain += 1
	if enemies_slain >= total_enemy_count:
		_all_enemies_slain()


static func _reset_upgrades():
	player_attack_level = 0
	player_defense_level = 0
	player_utility_level = 0
	player_upgrade_point = 0


static func _all_enemies_slain():
	_end_wave()

static func _end_wave():
	total_enemy_count = 0
	enemies_slain = 0
	SignalBus.wave_completed.emit()
	Ui._show_upgrades()
	player_upgrade_point += 1


static func _reset_values():
	current_wave = 0
	total_enemy_count = 0
	enemies_slain = 0
	total_enemies_slain = 0
	is_last_wave = false
	player_attack_level = 0
	player_defense_level = 0
	player_utility_level = 0
	player_upgrade_point = 0
