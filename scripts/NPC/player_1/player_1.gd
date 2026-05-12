extends CharacterBody2D ###########
@export var speed := 100.0
@onready var animated_sprite := $AnimatedSprite2D
var last_input_dir := Vector2.DOWN
var attack_damage = 100
var enemy = null
var play_attack = false
var can_attack = true
var push_forse = 10 #ЛОЛ У ТЕБЯ ТВОЙ ПУШ ФОРС НИГДЕ НЕ ИСПОЛЬЗУЕТСЯ
@export var my_armor_class = 0.1
@export var health = 300
@onready var animation_player = $AnimationPlayer
# ПЕРЕМЕННЫЕ ПРО ЗОНЫ
var enemy_in_zone_top = false
var enemy_in_zone_bottom = false
var enemy_in_zone_left = false
var enemy_in_zone_right = false
var look_at_top = false
var look_at_bottom = false
var look_at_left = false
var look_at_right = false

func _ready():
	animated_sprite.play("default")
	disable_all_attack_zones()

func _physics_process(delta):
	var input_dir := Input.get_vector("left", "right", "up", "down")
	if !play_attack:
		velocity = input_dir * speed
	move_and_slide()
	if input_dir.length() > 0.1:
		last_input_dir = input_dir
		_update_animations(input_dir)
	else:
		_play_idle_animation()
	update_attack_zone()
	if Input.is_action_just_pressed("attack") and can_attack and input_dir.length() < 0.2:
		attack()
		play_attack = true

func _update_animations(dir: Vector2):
		if dir.y < -0.1:
			animated_sprite.play("walk_up")
		elif dir.y > 0.1:
			animated_sprite.play("walk_down")
		elif abs(dir.x) > 0.1:
			animated_sprite.play("walk_left_right")
			animated_sprite.flip_h = dir.x < 0

func _play_idle_animation():
	if !play_attack:
		if last_input_dir.y > 0.1:
			animated_sprite.play("default")
		elif last_input_dir.y < -0.1:
			animated_sprite.play("up")
		elif abs(last_input_dir.x) > 0.1:
			animated_sprite.play("rigth_left")
			animated_sprite.flip_h = last_input_dir.x < 0
	else:
		if last_input_dir.y > 0.1:
			animated_sprite.play("attack_down")
		elif last_input_dir.y < -0.1:
			animated_sprite.play("attack_up")
		elif abs(last_input_dir.x) > 0.1:
			animated_sprite.play("attack_left_rigt")
			animated_sprite.flip_h = last_input_dir.x < 0

func player():
	pass
#ПОДКЛЮЧИМ СИГНАЛЫ К КАЖДОЙ ИЗ НАШИХ 4-Х ЗОН АТАКИ
func _on_attack_zone_top_body_entered(body):
	if body.has_method("take_damage"):
		print("ВРАГ В ЗОНЕ ВЕРХНЕЙ АТАКИ")
		enemy = body 
		enemy_in_zone_top = true
func _on_attack_zone_top_body_exited(body):
	if body.has_method("take_damage"):
		print("ВРАГ НЕ В ЗОНЕ АТАКИ")
		enemy_in_zone_top = false
		disable_all_attack_zones()
func _on_attack_zone_bottom_body_entered(body):
	if body.has_method("take_damage"):
		print("ВРАГ В ЗОНЕ НИЖНЕЙ АТАКИ")
		enemy = body 
		enemy_in_zone_bottom = true
func _on_attack_zone_bottom_body_exited(body):
	if body.has_method("take_damage"):
		print("ВРАГ НЕ В ЗОНЕ АТАКИ")
		enemy_in_zone_bottom = false
		disable_all_attack_zones()
func _on_attack_zone_left_body_entered(body):
	if body.has_method("take_damage"):
		print("ВРАГ В ЗОНЕ ЛЕВОЙ АТАКИ")
		enemy = body 
		enemy_in_zone_left = true
func _on_attack_zone_left_body_exited(body):
	if body.has_method("take_damage"):
		print("ВРАГ НЕ В ЗОНЕ АТАКИ")
		enemy_in_zone_left = false
		disable_all_attack_zones()
func _on_attack_zone_right_body_entered(body):
	if body.has_method("take_damage"):
		print("ВРАГ В ЗОНЕ ЛЕВОЙ АТАКИ")
		enemy = body 
		enemy_in_zone_right = true
func _on_attack_zone_right_body_exited(body):
	if body.has_method("take_damage"):
		print("ВРАГ НЕ В ЗОНЕ АТАКИ")
		enemy_in_zone_right = false
		disable_all_attack_zones()

func update_attack_zone():
	look_at_top = false
	look_at_bottom = false
	look_at_left = false
	look_at_right = false
	if abs(last_input_dir.y) < abs(last_input_dir.x):
		if last_input_dir.x < 0:
			look_at_left = true
		elif last_input_dir.x > 0:
			look_at_right = true
	elif last_input_dir.y > 0:
		look_at_bottom = true
	elif last_input_dir.y <0:
		look_at_top = true

func disable_all_attack_zones():
	enemy_in_zone_top = false
	enemy_in_zone_bottom = false
	enemy_in_zone_left = false
	enemy_in_zone_right = false

func attack():
	can_attack = false
	print("Атака!")
	if enemy_in_zone_top and look_at_top:
		if enemy.has_method("take_damage"):
			enemy.take_damage(attack_damage)
			enemy.push_top(push_forse) #ЛОЛ У ТЕБЯ ТВОЙ ПУШ ФОРС НИГДЕ НЕ ИСПОЛЬЗУЕТСЯ
			print("Попал по врагу!")
	elif  enemy_in_zone_bottom and look_at_bottom:
		if enemy.has_method("take_damage"):
			enemy.take_damage(attack_damage)
			enemy.push_bottom(push_forse) #ЛОЛ У ТЕБЯ ТВОЙ ПУШ ФОРС НИГДЕ НЕ ИСПОЛЬЗУЕТСЯ
			print("Попал по врагу!")
	elif enemy_in_zone_left and look_at_left:
		if enemy.has_method("take_damage"):
			enemy.take_damage(attack_damage)
			enemy.push_left(push_forse) #ЛОЛ У ТЕБЯ ТВОЙ ПУШ ФОРС НИГДЕ НЕ ИСПОЛЬЗУЕТСЯ
			print("Попал по врагу!")
	elif enemy_in_zone_right and look_at_right:
		if enemy.has_method("take_damage"):
			enemy.take_damage(attack_damage)
			enemy.push_right(push_forse) #ЛОЛ У ТЕБЯ ТВОЙ ПУШ ФОРС НИГДЕ НЕ ИСПОЛЬЗУЕТСЯ
			print("Попал по врагу!")
	await get_tree().create_timer(0.5).timeout
	play_attack = false
	await get_tree().create_timer(3).timeout
	can_attack = true

func recive_damage(damage_amount: int):
	health -= damage_amount * (1 - my_armor_class)
	animation_player.play("new_animation")

func recive_push(dir, recive_push_forse):
	position += dir*(recive_push_forse)
	print(dir)
	print(position)
	
#ПРИМЕРНО НА ЭТОМ МЕСТЕ БОЕВАЯ СИСТЕМА ДЛЯ ИГРОКА ЗАКАНЧИВАЕТСЯ
