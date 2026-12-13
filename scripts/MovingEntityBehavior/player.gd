extends CharacterEntity

@onready var sfx_player: AudioStreamPlayer = $SFX

const swing_sfx = preload("res://assets/sfx/swipe.wav")
const skill_sfx = preload("res://assets/sfx/sword_slice.wav")

# BASE MOVEMENT VARIABLES
var jump_velocity
var facing_direction

# DASH VARIABLES
var dash_velocity
var is_dashing
var dash_timer
var dash_duration
var dash_max_charges
var dash_current_charges
var dash_current_cooldown
var dash_cooldown

var dash_gives_iframes = false

var can_perfect_dodge = false
var perfect_dodge_window
var perfect_dodge_timer
var is_perfect_dodging

# BASIC ATTACK VARIABLES

var attack_cooldown = 1
var attack_cooling_value = 0
var is_attacking = false
var attack_duration = 0

# SKILL VARIABLES

var is_blocking = false
var block_max_cooldown 
var block_current_cooldown
var block_max_duration
var block_duration
var perfect_block_window
var is_perfect_blocking = false
var perfect_block_timing
var can_move_while_blocking = false

var stun_apply_duration
var stun_damage

var is_using_skill = false
var skill_damage
var skill_max_cooldown
var skill_current_cooldown
var skill_max_duration
var skill_current_duration
var skill_can_stun = false

func _ready() -> void:
	if not SignalBus.player_upgrade.is_connected(_upgrade_received):
		SignalBus.player_upgrade.connect(_upgrade_received)
	
	max_health_points = 3
	current_health_points = 3
	attack_damage = 10
	attack_speed = 1.0
	armor = 0
	speed = 300.0
	invulnerability_frames = 0

	# BASE MOVEMENT VARIABLES
	jump_velocity = -400.0

	# DASH VARIABLES
	dash_velocity = 600
	is_dashing = false
	dash_timer = 0.0
	dash_duration = 0.2
	dash_max_charges = 2
	dash_current_charges = 2
	dash_current_cooldown = 0.0
	dash_cooldown = 1

	# Basic Attack

	attack_cooldown = 1
	attack_cooling_value = 0
	is_attacking = false
	attack_duration = 0

	# Block

	block_max_cooldown = 90
	block_current_cooldown = 0
	block_duration = 0
	block_max_duration = 60
	perfect_block_window = 20
	perfect_block_timing = 0

	stun_apply_duration = 60
	stun_damage = 0

	# Skill
	
	is_using_skill = false
	skill_damage = 15
	skill_max_cooldown = 200
	skill_current_cooldown = 0
	skill_max_duration = 30
	skill_current_duration = 0


func _physics_process(delta: float) -> void: # need to move some stuff away from here, like attacks and shit
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	# Get the input direction and handle the movement/deceleration.
	var direction := Input.get_axis("move_left", "move_right")
	var mouse_pos = get_global_mouse_position()

	# DASH AND MOVEMENT
	
	if is_blocking:
		velocity.x = 0
	
	# checks for dash input
	if is_dashing and direction != 0:
		velocity.x = direction * dash_velocity
	elif is_dashing and direction == 0:
		if facing_direction == "RIGHT":
			velocity.x = -1 * dash_velocity
		elif facing_direction == "LEFT":
			velocity.x = 1 * dash_velocity

	if is_dashing: # handles dash cooldown and status
		set_collision_mask_value(3, false)
		dash_current_cooldown = dash_cooldown
		dash_timer -= delta
		if dash_timer <= 0:
			is_dashing = false
			velocity.x = move_toward(velocity.x, 0, 200) # slows down
			set_collision_mask_value(3, true)
	elif not is_dashing and not is_blocking or not is_dashing and is_blocking and can_move_while_blocking: # part of the is_dashing if, needs to move somewhere else as it handles movement
		if direction:
			if facing_direction == "RIGHT":
				if direction > 0:
					velocity.x = direction * speed # positive is right
				else:
					velocity.x = direction * (speed / 2) # positive is right
			elif facing_direction == "LEFT":
				if direction > 0:
					velocity.x = direction * (speed / 2) # positive is right
				else:
					velocity.x = direction * speed # positive is right
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
	if dash_current_charges < dash_max_charges:
		dash_current_cooldown -= delta # better to move this to a _process function
		if dash_current_cooldown <= 0 and dash_current_charges < dash_max_charges:
			dash_current_charges += 1
			dash_current_cooldown = dash_cooldown
	
	move_and_slide()
	
	# sprite direction handling WILL PROBABLY MOVE THIS LATER
	
	if mouse_pos.x > global_position.x:
		facing_direction = "RIGHT"
		$AnimatedSprite2D.flip_h = false
		$AttackHitboxes.scale.x = -1
	else:
		facing_direction = "LEFT"
		$AnimatedSprite2D.flip_h = true
		$AttackHitboxes.scale.x = 1

	# attacks
	
func _process(delta: float) -> void:
	if skill_current_cooldown > 0:
		skill_current_cooldown -= 1
	if skill_current_duration > 0:
		skill_current_duration -= 1
	else:
		is_using_skill = false
	if block_current_cooldown > 0:
		block_current_cooldown -= 1
	if block_duration > 0:
		block_duration -= 1
	else:
		is_blocking = false
	if perfect_block_timing > 0:
		perfect_block_timing -= 1
	if invulnerability_frames > 0:
		invulnerability_frames -= 1
	if attack_cooling_value > 0:
		attack_cooling_value -= delta
	if attack_duration > 0:
		attack_duration -= delta

	if is_dashing and dash_gives_iframes:
		invulnerability_frames = 10

	if is_blocking:
		$AnimatedSprite2D.play("blocking")
	elif is_using_skill:
		$AnimatedSprite2D.play("skill")
	elif is_attacking:
		$AnimatedSprite2D.play("basic_attack")
	elif velocity.x != 0:
		$AnimatedSprite2D.play("walking")
	else:
		$AnimatedSprite2D.play("default")

	if attack_duration <= 0:
		is_attacking = false
		$AttackHitboxes/Basic_Attack/CollisionShape2D.disabled = true
		$AttackHitboxes/Basic_Attack/BasicAttackAnim.play("default")

	if skill_current_duration <= 0:
		$AttackHitboxes/Skill_Attack/CollisionShape2D.set_deferred("disabled", true)
		$AttackHitboxes/Skill_Attack/SkillAnim.hide()

	if Input.is_action_pressed("attack") and not is_attacking and attack_cooling_value <= 0 and not is_blocking and not is_using_skill:
		_attack()
		
	if $"/root/Ui":
		var UI: CanvasLayer = $"/root/Ui"
		
		UI.get_node("Dashes").text = "Dashes: " + str(dash_current_charges) + " / " + str(dash_max_charges)
		
		match current_health_points:
			1:
				UI.get_node("HealthBar").get_child(0).show()
				UI.get_node("HealthBar").get_child(1).hide()
				UI.get_node("HealthBar").get_child(2).hide()
				UI.get_node("HealthBar").get_child(3).hide()
				UI.get_node("HealthBar").get_child(4).hide()
			2:
				UI.get_node("HealthBar").get_child(0).show()
				UI.get_node("HealthBar").get_child(1).show()
				UI.get_node("HealthBar").get_child(2).hide()
				UI.get_node("HealthBar").get_child(3).hide()
				UI.get_node("HealthBar").get_child(4).hide()
			3:
				UI.get_node("HealthBar").get_child(0).show()
				UI.get_node("HealthBar").get_child(1).show()
				UI.get_node("HealthBar").get_child(2).show()
				UI.get_node("HealthBar").get_child(3).hide()
				UI.get_node("HealthBar").get_child(4).hide()
			4:
				UI.get_node("HealthBar").get_child(0).show()
				UI.get_node("HealthBar").get_child(1).show()
				UI.get_node("HealthBar").get_child(2).show()
				UI.get_node("HealthBar").get_child(3).show()
				UI.get_node("HealthBar").get_child(4).hide()
			5:
				UI.get_node("HealthBar").get_child(0).show()
				UI.get_node("HealthBar").get_child(1).show()
				UI.get_node("HealthBar").get_child(2).show()
				UI.get_node("HealthBar").get_child(3).show()
				UI.get_node("HealthBar").get_child(4).show()
			_:
				UI.get_node("HealthBar").get_child(0).hide()
				UI.get_node("HealthBar").get_child(1).hide()
				UI.get_node("HealthBar").get_child(2).hide()
				UI.get_node("HealthBar").get_child(3).hide()
				UI.get_node("HealthBar").get_child(4).hide()


func _use_skill():
	sfx_player.stream = skill_sfx
	sfx_player.play()
	skill_current_duration = skill_max_duration
	skill_current_cooldown = skill_max_cooldown
	is_using_skill = true
	$AttackHitboxes/Skill_Attack/SkillAnim.show()
	$AttackHitboxes/Skill_Attack/SkillAnim.play("default")
	$AttackHitboxes/Skill_Attack/CollisionShape2D.set_deferred("disabled", false)


func _block():
	block_duration = block_max_duration
	perfect_block_timing = perfect_block_window
	is_blocking = true
	block_current_cooldown = block_max_cooldown
	$AnimatedSprite2D.play("blocking")
	print("blocking!")
	

func _perfect_block():
	print("PERFECT!")
	invulnerability_frames = 10
	is_blocking = false
	$AttackHitboxes/Perfect_Block/CollisionShape2D.set_deferred("disabled", false)
	$AttackHitboxes/Perfect_Block/BlockAnim.show()
	$AttackHitboxes/Perfect_Block/BlockAnim.play("blocking")
	
	await get_tree().create_timer(0.2).timeout
	$AttackHitboxes/Perfect_Block/CollisionShape2D.set_deferred("disabled", true)
	await get_tree().create_timer(0.2).timeout
	$AttackHitboxes/Perfect_Block/BlockAnim.hide()


func _attack():
	is_attacking = true
	sfx_player.stream = swing_sfx
	sfx_player.play()
	attack_duration = 0.35
	attack_cooling_value = attack_cooldown
	if is_attacking:
		$AttackHitboxes/Basic_Attack/CollisionShape2D.disabled = false
		$AttackHitboxes/Basic_Attack/BasicAttackAnim.play("attacking")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("dash") and not is_dashing and dash_current_charges > 0:
		if is_blocking:
			is_blocking = false
			block_duration = 0
		print("DASHED")
		dash_current_charges -= 1
		is_dashing = true
		dash_timer = dash_duration
		
	if event.is_action_pressed("block") and block_current_cooldown <= 0:
		_block()
		
	if event.is_action_pressed("skill") and not is_blocking and skill_current_cooldown <= 0:
		_use_skill()

func _take_damage(damage_amount: int):
	print("ow")
	current_health_points -= damage_amount
	invulnerability_frames = 30
	SignalBus.player_hit.emit()
	if current_health_points <= 0:
		SignalBus.player_died.emit()
		$"/root/Ui".get_node("HealthBar").hide()
		$"/root/Ui".get_node("Died").show()
		queue_free()

func _heal(heal_amount: int):
	
	current_health_points += heal_amount
	
	if current_health_points > max_health_points:
		current_health_points = max_health_points

func _player_was_hit(area: Area2D):
	if area.is_in_group("enemies") and invulnerability_frames <= 0 and area.name == "AttackHitbox":
		var attacking_enemy = area.get_parent().get_parent()
		if is_blocking and perfect_block_timing > 0:
			_perfect_block()
		elif is_blocking:
			print("BLOCKED!")
		else:
			print("Player took " + str(attacking_enemy.attack_damage) +  " damage!")
			_take_damage(attacking_enemy.attack_damage)
			$Pain.show()
			
			await get_tree().create_timer(0.5).timeout
			
			$Pain.hide()


func _upgrade_received(path: String, level: int):
	match path:
		"Attack":
			match level:
				0:
					attack_damage = 10
					skill_can_stun = false
					attack_cooldown = 1
				1:
					attack_damage += 5
				2:
					skill_damage += 5
				3:
					attack_cooldown = 0.5
				4:
					skill_can_stun = true
				_:
					pass
		"Defense":
			match level:
				0:
					max_health_points = 3
					current_health_points = 3
					can_move_while_blocking = false
					stun_apply_duration = 60
				1:
					max_health_points = 5
					current_health_points += 2
				2:
					can_move_while_blocking = true
				3:
					stun_apply_duration = 120
				4:
					pass # can heal on wave end
				_:
					pass
		"Utility":
			match level:
				0:
					jump_velocity = -400
					dash_gives_iframes = false
					dash_velocity = 600
					dash_max_charges = 2
				1:
					jump_velocity = -600
				2:
					dash_gives_iframes = true
				3:
					dash_velocity = 1200
				4:
					dash_max_charges += 1
				_:
					pass
