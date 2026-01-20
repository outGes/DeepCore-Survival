extends CharacterBody2D

const SPEED = 500
var direction = null

func _ready():
	z_index = 1000

func _physics_process(delta):
	var collision = move_and_collide(direction * delta * SPEED)
	if collision:
		var collider = collision.get_collider()
		if collider.has_method("take_damage"):
			collider.take_damage(20)
		queue_free()
