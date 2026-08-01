extends CharacterBody2D

@export var animator: AnimatedSprite2D;
@export var audioPlayer: AudioStreamPlayer2D;
@export var jumpAudio: AudioStream;
@export var dieAudio: AudioStream;
@export var spawnAudio: AudioStream;

const SPEED = 200.0
const JUMP_VELOCITY = -300.0

var currentAnim = "Stand"
var startOverPosition = Vector2.ZERO
var isPlayerDead = false
var respawnTime = 0

func _ready() -> void:
	print("hello")
	startOverPosition = global_position

# when a player dies, they will respawn in 5 seconds (which is 5000 milliseconds)
func _die() -> void:
	isPlayerDead = true
	respawnTime = Time.get_ticks_msec() + 5000
	animator.play("Die")
	currentAnim = "Die"
	audioPlayer.stream = dieAudio
	audioPlayer.play()
	
# when the player restarts we reset their animation and play the sound effect
func _restart() -> void:
	isPlayerDead = false
	animator.play("Stand")
	currentAnim = "Stand"
	global_position = startOverPosition
	audioPlayer.stream = spawnAudio
	audioPlayer.play()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	# If the player is dead, we check if we should respawn them
	if isPlayerDead:
		if respawnTime < Time.get_ticks_msec():
			_restart()
		# since the player is dead we stop here and don't allow them to do any other logic (jumping etc)
		return

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		animator.play("Jump")
		currentAnim = "Jump"
		audioPlayer.stream = jumpAudio
		audioPlayer.play()
		
	# Check if the player stepped on deadly tile, and if they did, then they die.
	if is_on_floor():
		var underFootPosition = global_position + Vector2(0,24)
		var collision = get_last_slide_collision()
		if collision != null:
			var hitObject = collision.get_collider()
			if hitObject is TileMapLayer:
				var tileMapLayer = hitObject as TileMapLayer
				var localPosition = tileMapLayer.to_local(underFootPosition)
				var mapPosition = tileMapLayer.local_to_map(localPosition)
				var tileData = tileMapLayer.get_cell_tile_data(mapPosition)
				if (tileData != null):
					var isDeadly = tileData.get_custom_data("IsDeadly")
					if (isDeadly) :
						_die()
						return

	# Get the input direction and handle the movement/deceleration.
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
