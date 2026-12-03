extends Node2D

@onready var spawn_locations: Array = []

func _ready() -> void:
	for spawner in self.get_children():
		spawn_locations.append(spawner)

func _spawn_enemies(mobs: Dictionary):
	if mobs.has("Skeletons"):
		var skeleton_ammount = mobs["Skeletons"]
		for i in skeleton_ammount:
			for spawn in spawn_locations:
				await get_tree().create_timer(0.4).timeout
				_spawn_skeleton(spawn.global_position)
	if mobs.has("Big Skeletons"):
		var big_skellies_ammount = mobs["Big Skeletons"]
		for i in big_skellies_ammount:
			for spawn in spawn_locations:
				await get_tree().create_timer(5).timeout
				_spawn_big_skeleton(spawn.global_position)

# Spawn Enemies
# _create() parameters are: HP, Attack Damage, Attack Speed, Armor, Max Speed, Acceleration, Attack Size, Monster Type

func _spawn_skeleton(location: Vector2):
	var skeleton
	skeleton = Monster._create_skeleton()
	skeleton.global_position = location
	get_node("../Enemies").add_child(skeleton)

func _spawn_big_skeleton(location: Vector2):
	var big_skeleton
	big_skeleton = Monster._create_big_skelly()
	big_skeleton.global_position = location
	get_node("../Enemies").add_child(big_skeleton)
