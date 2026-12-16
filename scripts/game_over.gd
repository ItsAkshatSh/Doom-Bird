extends CanvasLayer

signal restart

func _ready() -> void:
	$RestartButton.pressed.connect(_on_button_pressed)

func _on_button_pressed():
	restart.emit()

func set_score(value : int) -> void:
	$ScoreLabel.text = "SCORE: " + str(value)
