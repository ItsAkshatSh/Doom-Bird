extends Node

@export var pipe_scene : PackedScene

const SCROLL_SPEED : float = 240.0
const PIPE_DELAY : int = 100
const PIPE_RANGE : int = 110
const PIPE_GAP : float = 116.0
const MIN_PIPE_LENGTH : float = 150.0
const PIPE_CLEANUP_X : float = -150.0

var game_running : bool = false
var game_over : bool = false
var scroll : float = 0.0
var score : int = 0
var screen_size : Vector2i
var ground_top : float = 768.0
var pipes : Array = []

func _ready() -> void:
	screen_size = Vector2i(get_viewport().get_visible_rect().size)
	ground_top = _find_ground_top()
	$PipeTimer.timeout.connect(_on_pipe_timer_timeout)
	$Ground.hit.connect(_on_ground_body_entered)
	$GameOver.restart.connect(_on_game_over_restart)
	$MainMenu.start.connect(_on_main_menu_start)
	show_menu()

func _find_ground_top() -> float:
	var ground := get_node_or_null("Ground") as Area2D
	if ground and ground.has_node("Sprite2D"):
		var sprite := ground.get_node("Sprite2D") as Sprite2D
		if sprite and sprite.texture:
			var half_height : float = sprite.texture.get_height() * absf(sprite.scale.y) / 2.0
			return ground.global_position.y + sprite.position.y + sprite.offset.y - half_height
	return float(screen_size.y) - 168.0

func show_menu() -> void:
	game_running = false
	game_over = false
	score = 0
	scroll = 0.0
	$ScoreLabel.hide()
	$GameOver.hide()
	$MainMenu.show()
	$PipeTimer.stop()
	get_tree().call_group("pipes", "queue_free")
	pipes.clear()
	$Ground.position.x = 0.0
	$Bird.reset()

func new_game() -> void:
	game_running = false
	game_over = false
	score = 0
	scroll = 0.0
	$MainMenu.hide()
	$GameOver.hide()
	$ScoreLabel.text = "SCORE: 0"
	$ScoreLabel.show()
	$PipeTimer.stop()
	get_tree().call_group("pipes", "queue_free")
	pipes.clear()
	$Ground.position.x = 0.0
	generate_pipes()
	$Bird.reset()

func start_game() -> void:
	game_running = true
	$Bird.flying = true
	$Bird.flap()
	$PipeTimer.start()

func _input(event : InputEvent) -> void:
	if game_over or $MainMenu.visible:
		return
	if event.is_action_pressed("jump"):
		if not game_running:
			start_game()
		elif $Bird.flying:
			$Bird.flap()

func _process(delta : float) -> void:
	if game_running:
		var step : float = SCROLL_SPEED * delta
		scroll += step
		if scroll >= screen_size.x:
			scroll -= screen_size.x
		$Ground.position.x = -scroll

		for i in range(pipes.size() - 1, -1, -1):
			var pipe = pipes[i]
			if not is_instance_valid(pipe):
				pipes.remove_at(i)
				continue
			pipe.position.x -= step
			if pipe.position.x < PIPE_CLEANUP_X:
				pipe.queue_free()
				pipes.remove_at(i)

		check_top()

func _on_pipe_timer_timeout() -> void:
	generate_pipes()

func generate_pipes() -> void:
	if not pipe_scene:
		push_warning("pipe_scene is not assigned in the Inspector.")
		return

	var pipe = pipe_scene.instantiate()
	pipe.position.x = screen_size.x + PIPE_DELAY
	var min_y : float = PIPE_GAP / 2.0 + MIN_PIPE_LENGTH
	var max_y : float = ground_top - PIPE_GAP / 2.0 - MIN_PIPE_LENGTH
	pipe.position.y = clampf(ground_top / 2.0 + randi_range(-PIPE_RANGE, PIPE_RANGE), min_y, max_y)
	pipe.ground_y = ground_top
	pipe.hit.connect(bird_hit)
	pipe.scored.connect(scored)
	add_child(pipe)
	pipes.append(pipe)

func scored() -> void:
	score += 1
	$ScoreLabel.text = "SCORE: " + str(score)

func check_top() -> void:
	if $Bird.position.y < 0:
		$Bird.falling = true
		stop_game()

func stop_game() -> void:
	if game_over:
		return
	$PipeTimer.stop()
	$GameOver.set_score(score)
	$GameOver.show()
	$Bird.flying = false
	game_running = false
	game_over = true

func bird_hit() -> void:
	$Bird.falling = true
	stop_game()

func _on_ground_body_entered() -> void:
	$Bird.falling = false
	$Bird.rotation = PI / 2.0
	# Rest the bird on the ground instead of sinking into it.
	$Bird.position.y = minf($Bird.position.y, ground_top - 22.0)
	stop_game()

func _on_game_over_restart() -> void:
	new_game()
	start_game()

func _on_main_menu_start() -> void:
	new_game()
	start_game()
