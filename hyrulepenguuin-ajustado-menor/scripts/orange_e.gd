class_name Enemy extends CharacterBody2D

const SPEED: float = 40.0

@export var damage: int = 5
@export var patrol_enabled: bool = true

@onready var animated: AnimatedSprite2D = $AnimatedSprite2D
@onready var wall_detector: RayCast2D = $WallDetector
@onready var floor_detector: RayCast2D = $FloorDetector

var direction: int = -1


func _ready() -> void:
	update_direction()


func _physics_process(delta: float) -> void:
	# Gravidade
	if not is_on_floor():
		velocity += get_gravity() * delta

	if patrol_enabled:
		patrol()
	else:
		velocity.x = 0

	move_and_slide()


func patrol() -> void:
	# Verifica paredes e bordas
	if wall_detector.is_colliding() or (
		is_on_floor() and not floor_detector.is_colliding()
	):
		direction *= -1
		update_direction()

	velocity.x = direction * SPEED

	if animated.sprite_frames.has_animation("walk"):
		animated.play("walk")


func update_direction() -> void:
	animated.flip_h = direction < 0

	# Posiciona os detectores na direção do movimento
	wall_detector.target_position = Vector2(
		direction * 16, 0
	)

	floor_detector.position.x = direction * 12
	floor_detector.target_position = Vector2(0, 20)


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body is Player:
		body.take_damage(damage)
