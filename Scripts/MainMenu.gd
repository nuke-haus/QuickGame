extends Control

@export var startButton: Button;

var level = preload("res://Scenes/Game.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	startButton.pressed.connect(_startPressed)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _startPressed() -> void:
	get_tree().change_scene_to_packed(level)
	
