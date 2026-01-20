extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0
var health = 300

func _ready():
	z_index = 1000
	
func take_damage(attack_damage):
	health -= attack_damage
	if health <= 0:
		destroy()
		return true  # Возвращаем true если сундук уничтожен
	
	return false  # Возвращаем false если сундук еще жив

func destroy():
	print("💀 Враг ", name, " уничтожен! АЫФХАЪХФАЫ)")
	
	# Создаем лут на месте сундука
	
	# Удаляем сундук через короткую задержку
	await get_tree().create_timer(0.2).timeout
	queue_free()


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
