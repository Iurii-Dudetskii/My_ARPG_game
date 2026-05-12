extends CharacterBody2D

#ДОБАВЛЯЕМ ВСЯКИЕ ПЕРЕМЕННЫЕ
@export var health: int = 100
@export var speed: int = 50
@export var damage: int = 10
var armor_class = 0.6
var player = null
var player_in_zone = false
var player_under_attack = false
var slime_attack_damage = 10
var slime_push_forse = 30
@onready var animated_sprite = $AnimatedSprite2D
@onready var animation_player := $AnimationPlayer
var direction: Vector2
#ВЫПОЛНЯЕТСЯ ПЕРЕД НАЧАЛОМ ЗАПУСКА, ПРОИГРЫВАЕМ АНИМАЦИЮ СТОЯНИЯ НА МЕСТЕ И СМОТРЕНИЯ ВНИЗ
func _ready():
	animated_sprite.play("look_down")

func _physics_process(delta):
	if player_in_zone and player and ((player.position - position).length() > 15): #ПРОВЕРЯЕМ НАШ "ФЛАГ" НА ПРЕДМЕТ, ВОШЁЛ ЛИ ИГРОК В ЗОНУ detection_area (настолько я понял, проверка двойная, типа просто если player = false, то ничего не стработает) a
		update_direction()  #вызываем ф-цию
		if health >= 0:
			velocity = direction * speed # Это вектор движения с учётом направления и скорости
		else:
			velocity = Vector2.ZERO
	else:
		velocity = Vector2.ZERO #Если игрок вне зоны, то сбрасываем вектор направления движения в ноль
	move_and_slide() # производим движение, вызывается всегда и заставляет слизня двигаться или стоять на месте в зависимости от velocity
	update_animation() # Обновляем анимацию за пределами блока иф, чтобы всегда играть актуальную анимацию, иначе они начинают "залипать"
	if player_under_attack:
		hert_player()

func update_direction(): # Тут мы устанавливаем вектор направления движения
	direction = (player.position - position).normalized()  # Это вектор НАПРАВЛЕНИЯ движения, благодаря normalized, его модуль всегда единица

func update_animation(): # Ну тут в целом понятно, что мы обновляем анимации
	if health >= 0:
		if velocity:
			if abs(direction.y) < 0.5:
				animated_sprite.play("move_side")
				animated_sprite.flip_h = direction.x < 0
			else:
				animated_sprite.flip_h = false
				if direction.y < 0:
					animated_sprite.play("move_up")
				else:
					animated_sprite.play("move_down")
		else:
			animated_sprite.flip_h = false
			animated_sprite.play("look_down")
	else:
		animated_sprite.play("death")

func _on_detection_area_body_entered(body): #Проверяем, вошёл игрок в зону или вышел
	if body.has_method("player"):
		print("ИГРОК В ЗОНЕ")
		player = body
		player_in_zone = true
func _on_detection_area_body_exited(body):
	if body.has_method("player"):
		print("ИГРОК НЕ В ЗОНЕ")
		player_in_zone = false
func _on_hitbox_body_entered(body):
	if body.has_method("player"):
		print("ИГРОКА АТАКУЮТ")
		player = body
		player_under_attack = true
func _on_hitbox_body_exited(body):
	if body.has_method("player"):
		print("ИГРОКА НЕ АТАКУЮТ")
		player_under_attack = false

func take_damage(damage_amount: int):
	health -= damage_amount * (1 - armor_class)
	print("Слизень получил урон! Здоровье: ", health)
	animation_player.play("blink")
	if health <= 0:
		die()
func die():
	print("Слизень умер!")
	await get_tree().create_timer(1).timeout 
	queue_free()  # Удаляем слизня со сцены
#ЛОЛ У ТЕБЯ ТВОЙ ПУШ ФОРС НИГДЕ НЕ ИСПОЛЬЗУЕТСЯ
func push_top(push_forse):
	position.y = player.position.y - 50
func push_bottom(push_forse):
	position.y = player.position.y + 50
func push_left(push_forse):
	position.x = player.position.x - 65
func push_right(push_forse):
	position.x = player.position.x + 65
	
	
func hert_player():
	if player_under_attack:
		if player.has_method("recive_damage"):
			player.recive_damage(slime_attack_damage)
			player.recive_push(direction, slime_push_forse)
