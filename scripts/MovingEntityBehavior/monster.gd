class_name Monster
extends CharacterEntity

var monster_type

@onready var player = get_tree().get_first_node_in_group("player")

var is_player_in_range = false
var is_attacking = false
var attack_cooldown = 0
var stun_duration = 0

var can_be_kbed

var can_move = true
var can_attack = true

func _process(delta: float) -> void:
	if stun_duration > 0:
		stun_duration -= 1
		can_attack = false
	else:
		can_attack = true
	if invulnerability_frames > 0:
		invulnerability_frames -= 1
	if attack_cooldown > 0:
		attack_cooldown -= delta
	
	if stun_duration > 0 or is_attacking:
		can_move = false
	else:
		can_move = true
	
	if is_player_in_range and attack_cooldown <= 0:
		_attack()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if player:
		var direction = global_position.direction_to(player.global_position)

		if can_move:
			velocity.x = direction.x * max_speed
		else:
			velocity.x = 0
			
		if invulnerability_frames > 0 and can_be_kbed:
			var knockback_tween = create_tween()
			var kb_position = global_position.x - (direction.x * 50)
			var target_position = Vector2(kb_position, global_position.y)
			knockback_tween.tween_property(self, "global_position", target_position, 0.5)
		
		if velocity.x > 0:
			$Sprite.flip_h = true
			$AttackHitboxes.scale.x = -1.0
		elif velocity.x < 0:
			$Sprite.flip_h = false
			$AttackHitboxes.scale.x = 1.0

	move_and_slide()


func _attack():
	if monster_type == "Skeleton":
		is_attacking = true
		attack_cooldown = 1
		$Sprite.play("attack_windup")
		
		await get_tree().create_timer(0.4).timeout
		$SFX/WindupSFX.play()
		await get_tree().create_timer(0.2).timeout
		$SFX/AttackSFX.play()
		$AttackHitboxes/AttackHitbox/AnimatedSprite2D.show()
		$AttackHitboxes/AttackHitbox/AnimatedSprite2D.play("default")
		$Sprite.play("attacking")
		$AttackHitboxes/AttackHitbox/Attack.disabled = false
		
		await get_tree().create_timer(1.15).timeout
		
		$AttackHitboxes/AttackHitbox/Attack.disabled = true
		$AttackHitboxes/AttackHitbox/AnimatedSprite2D.hide()
		
		is_attacking = false
		$Sprite.play("default")
		
	if monster_type == "Big Skeleton":
		is_attacking = true
		attack_cooldown = 2
		$Sprite.play("attack_windup")
		await get_tree().create_timer(0.8).timeout
		$SFX/WindupSFX.play
		await get_tree().create_timer(0.2).timeout
		$SFX/AttackSFX.play()
		$AttackHitboxes/AttackHitbox/AnimatedSprite2D.show()
		$AttackHitboxes/AttackHitbox/AnimatedSprite2D.play("default")
		$Sprite.play("attacking")
		$AttackHitboxes/AttackHitbox/Attack.disabled = false
		
		await get_tree().create_timer(0.1).timeout
		
		$AttackHitboxes/AttackHitbox/Attack.disabled = true
		$AttackHitboxes/AttackHitbox/AnimatedSprite2D.hide()
		
		is_attacking = false
		$Sprite.play("default")


func _took_skill_damage(damage_amount: int):
	_take_damage(damage_amount)
	
	if player.skill_can_stun == true:
		is_attacking = false
		$AttackHitboxes/AttackHitbox/Attack.set_deferred("disabled", true)
		$AttackHitboxes/AttackHitbox/AnimatedSprite2D.hide()
		$Sprite.play("default")
		stun_duration = player.stun_apply_duration
	
func _take_damage(damage_amount: int):
	current_health_points -= damage_amount
	$SFX/HitSFX.pitch_scale = 2.0
	$SFX/HitSFX.play()
	
	if current_health_points <= 0:
		$SFX/HitSFX.pitch_scale = 1
		$SFX/HitSFX.play()
		
		stun_duration = 300
		
		await get_tree().create_timer(0.2).timeout
		
		Globals._enemy_slain()
		queue_free()

	invulnerability_frames = 10


func _heal(heal_amount: int):
	
	current_health_points += heal_amount
	
	if current_health_points > max_health_points:
		current_health_points = max_health_points


func _player_in_range(body: Node2D) -> void:
	if body.is_in_group("player"):
		is_player_in_range = true


func _player_exited_range(body: Node2D) -> void:
	if body.is_in_group("player"):
		is_player_in_range = false


func _player_hit_us(area: Area2D) -> void:
	print("getting hit")
	if area.is_in_group("player") and invulnerability_frames <= 0 and area.name == "Basic_Attack":
		_take_damage(player.attack_damage)
	elif area.is_in_group("player") and invulnerability_frames <= 0 and area.name == "Perfect_Block":
		_perfect_blocked()
	elif area.is_in_group("player") and invulnerability_frames <= 0 and area.name == "Skill_Attack":
		_take_damage(player.skill_damage)


func _perfect_blocked():
	print("GOT PERFECTED!")
	is_attacking = false
	$AttackHitboxes/AttackHitbox/Attack.set_deferred("disabled", true)
	$AttackHitboxes/AttackHitbox/AnimatedSprite2D.hide()
	$Sprite.play("default")
	stun_duration = player.stun_apply_duration
	_take_damage(player.stun_damage)



# Creators


static func _create_skeleton() -> Monster:
	var skeleton: Monster = preload("res://objects/skeleton.tscn").instantiate()
	skeleton.monster_type = "Skeleton"
	skeleton.max_health_points = 20
	skeleton.current_health_points = skeleton.max_health_points
	skeleton.attack_damage = 1
	skeleton.attack_speed = 1
	skeleton.armor = 0
	skeleton.max_speed = 200
	skeleton.attack_size = 1
	skeleton.invulnerability_frames = 0
	skeleton.can_be_kbed = true
	return skeleton

static func _create_big_skelly() -> Monster:
	var skeleton: Monster = preload("res://objects/big_skelly.tscn").instantiate()
	skeleton.monster_type = "Big Skeleton"
	skeleton.max_health_points = 100
	skeleton.current_health_points = skeleton.max_health_points
	skeleton.attack_damage = 1
	skeleton.attack_speed = 1
	skeleton.armor = 0
	skeleton.max_speed = 50
	skeleton.attack_size = 1
	skeleton.invulnerability_frames = 0
	skeleton.can_be_kbed = false
	return skeleton
