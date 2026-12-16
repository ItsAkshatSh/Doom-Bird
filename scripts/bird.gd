extends CharacterBody2D

const GRAVITY : int = 1000
const MAX_VEL : int = 600
const FLAP_SPEED : int = -500
const START_POS : Vector2 = Vector2(100, 400)

var flying : bool = false
var falling : bool = false

@onready var anim_sprite : AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	reset()

func reset() -> void:
	falling = false
	flying = false
	velocity = Vector2.ZERO
	position = START_POS
	rotation = 0.0
	anim_sprite.stop()

func _physics_process(delta : float) -> void:
	if flying or falling:
		velocity.y += GRAVITY * delta
		if velocity.y > MAX_VEL:
			velocity.y = MAX_VEL

	if flying:
		rotation = deg_to_rad(velocity.y * 0.05)
		if not anim_sprite.is_playing():
			anim_sprite.play()
	elif falling:
		rotation = PI / 2
		anim_sprite.stop()
	else:
		anim_sprite.stop()

	if flying or falling:
		move_and_collide(velocity * delta)

func flap() -> void:
	flying = true
	falling = false
	velocity.y = FLAP_SPEED
