extends Area2D

signal hit
signal scored

const PIPE_TEXTURE_WIDTH : float = 58.0
const PIPE_TEXTURE_X : float = 3.0
const PIPE_CENTER_X : float = -0.5
const COLLISION_WIDTH : float = 56.0
const GAP : float = 116.0
# Extra length past the screen top and the ground, so no gap shows.
const OVERSHOOT : float = 24.0

# Texture rows of the pipe image. Rows 0..5 and 245..255 are transparent.
const TOP_CAP_TOP : float = 6.0
const TOP_CAP_HEIGHT : float = 50.0
const MID_TOP_TOP : float = 56.0
const MID_TOP_HEIGHT : float = 54.0
const SKULL_TOP : float = 110.0
const SKULL_HEIGHT : float = 29.0
const MID_BOTTOM_TOP : float = 139.0
const MID_BOTTOM_HEIGHT : float = 75.0
const BOTTOM_CAP_TOP : float = 214.0
const BOTTOM_CAP_HEIGHT : float = 31.0
const FIXED_HEIGHT : float = 50.0 + 31.0 + 29.0
const STRETCH_HEIGHT : float = 54.0 + 75.0

@export var pipe_texture : Texture2D
# Y position of the top of the ground in world coordinates.
var ground_y : float = 768.0

func _ready() -> void:
	add_to_group("pipes")
	body_entered.connect(_on_body_entered)
	$ScoreArea.body_entered.connect(_on_score_area_body_entered)
	_build()

func _build() -> void:
	var top_local : float = -global_position.y
	var ground_local : float = ground_y - global_position.y
	var gap_top : float = -GAP / 2.0
	var gap_bottom : float = GAP / 2.0

	# Upper pipe: from the top of the screen down to the gap.
	_add_side(top_local, gap_top, true)
	_add_collision(top_local, gap_top)
	# Lower pipe: from the gap down to the ground.
	_add_side(gap_bottom, ground_local, false)
	_add_collision(gap_bottom, ground_local)
	_add_score_area()

func _add_collision(top : float, bottom : float) -> void:
	var length : float = bottom - top
	if length <= 0.0:
		return
	var shape : CollisionShape2D = CollisionShape2D.new()
	var rect : RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(COLLISION_WIDTH, length)
	shape.shape = rect
	shape.position = Vector2(PIPE_CENTER_X, (top + bottom) / 2.0)
	add_child(shape)

func _add_side(top : float, bottom : float, flipped : bool) -> void:
	# Extend only the far end past the screen edge. The gap edge stays exact.
	var draw_top : float = top - (OVERSHOOT if flipped else 0.0)
	var draw_bottom : float = bottom + (0.0 if flipped else OVERSHOOT)
	var length : float = draw_bottom - draw_top
	if length <= 0.0:
		return

	var gap_cap_h : float = TOP_CAP_HEIGHT
	var far_cap_h : float = BOTTOM_CAP_HEIGHT
	var skull_h : float = SKULL_HEIGHT
	var mid_top_h : float = 0.0
	var mid_bottom_h : float = 0.0

	if length >= FIXED_HEIGHT:
		var free : float = length - FIXED_HEIGHT
		mid_top_h = free * MID_TOP_HEIGHT / STRETCH_HEIGHT
		mid_bottom_h = free - mid_top_h
	else:
		var factor : float = length / FIXED_HEIGHT
		gap_cap_h *= factor
		far_cap_h *= factor
		skull_h *= factor

	if flipped:
		# Gap is at the bottom of this side. The texture is mirrored vertically.
		var y : float = draw_top
		y = _add_piece(y, far_cap_h, BOTTOM_CAP_TOP, BOTTOM_CAP_HEIGHT, true)
		y = _add_piece(y, mid_bottom_h, MID_BOTTOM_TOP, MID_BOTTOM_HEIGHT, true)
		y = _add_piece(y, skull_h, SKULL_TOP, SKULL_HEIGHT, true)
		y = _add_piece(y, mid_top_h, MID_TOP_TOP, MID_TOP_HEIGHT, true)
		y = _add_piece(y, gap_cap_h, TOP_CAP_TOP, TOP_CAP_HEIGHT, true)
	else:
		var y : float = draw_top
		y = _add_piece(y, gap_cap_h, TOP_CAP_TOP, TOP_CAP_HEIGHT, false)
		y = _add_piece(y, mid_top_h, MID_TOP_TOP, MID_TOP_HEIGHT, false)
		y = _add_piece(y, skull_h, SKULL_TOP, SKULL_HEIGHT, false)
		y = _add_piece(y, mid_bottom_h, MID_BOTTOM_TOP, MID_BOTTOM_HEIGHT, false)
		y = _add_piece(y, far_cap_h, BOTTOM_CAP_TOP, BOTTOM_CAP_HEIGHT, false)

func _add_piece(top : float, height : float, region_top : float, region_h : float, flip : bool) -> float:
	var h : float = maxf(height, 1.0)
	var sprite : Sprite2D = Sprite2D.new()
	sprite.texture = pipe_texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.region_enabled = true
	sprite.region_rect = Rect2(PIPE_TEXTURE_X, region_top, PIPE_TEXTURE_WIDTH, region_h)
	sprite.flip_v = flip
	sprite.position = Vector2(PIPE_CENTER_X, top + h / 2.0)
	sprite.scale = Vector2(1.0, h / region_h)
	add_child(sprite)
	return top + h

func _add_score_area() -> void:
	var shape : CollisionShape2D = CollisionShape2D.new()
	var rect : RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(10.0, GAP)
	shape.shape = rect
	shape.position = Vector2(PIPE_CENTER_X + COLLISION_WIDTH / 2.0 + 5.0, 0.0)
	$ScoreArea.add_child(shape)

func _on_body_entered(body : Node2D) -> void:
	if body is CharacterBody2D:
		hit.emit()

func _on_score_area_body_entered(body : Node2D) -> void:
	if body is CharacterBody2D:
		scored.emit()
