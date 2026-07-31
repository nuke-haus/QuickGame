extends CharacterBody2D

@export var animator: AnimatedSprite2D;
@export var audioPlayer: AudioStreamPlayer2D;
@export var jumpAudio: AudioStream;

const SPEED = 200.0
const JUMP_VELOCITY = -300.0

var currentAnim = "Stand"

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		animator.play("Jump")
		currentAnim = "Jump"
		audioPlayer.stream = jumpAudio
		audioPlayer.play()

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
		if currentAnim != "Run" and is_on_floor():
			animator.play("Run")
			currentAnim = "Run"
		if direction > 0:
			animator.flip_h = false
		else:
			animator.flip_h = true
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		if currentAnim != "Stand" and velocity.x == 0 and is_on_floor():
			animator.play("Stand")
			currentAnim = "Stand"

	move_and_slide()
