@tool
class_name JumpPad
extends Node2D
## A jump pad: rolling onto it flings the ball along its arrows (local +X; rotate
## the node to aim) and through the air for `distance` px, over water, sand and
## the hole. The ball leaves at its own speed, or `min_speed` if that's faster.
## In the editor a ring shows where a ball crossing the middle of the pad lands.

const PAD := Color("#ffc93c")          ## Palette.YELLOW
const PAD_DEEP := Color("#e0a514")

@export var size := Vector2(64, 112):   ## x runs along the arrows
	set(v): size = v; queue_redraw()
@export var distance := 280.0:
	set(v): distance = v; queue_redraw()
@export var min_speed := 650.0

var _hit_at := -10.0
var _time := 0.0


func _init() -> void:
	z_index = 1


## Where a ball entering from the back edge lands, in local coordinates.
func landing_local() -> Vector2:
	return Vector2(-size.x / 2.0 + distance, 0)


func hit() -> void:
	_hit_at = _time


func _process(dt: float) -> void:
	_time += dt
	queue_redraw()


func _draw() -> void:
	var r := Rect2(-size / 2.0, size)
	var down := Vector2(0, 4).rotated(-global_rotation)
	var age := _time - _hit_at
	var bump := exp(-age * 8.0) * 0.12 if age < 0.8 else 0.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * (1.0 + bump))
	draw_style_box(_box(Palette.shadow(0.15), 14), Rect2(r.position + down, r.size))
	draw_style_box(_box(Palette.WHITE, 14), r.grow(4))
	draw_style_box(_box(PAD_DEEP, 12), r)
	draw_style_box(_box(PAD, 12), Rect2(r.position, r.size - Vector2(0, 4)))
	# Three chevrons, lighting up one after another toward the front.
	var h := minf(size.y * 0.28, 22.0)
	for k in 3:
		var x := lerpf(-size.x * 0.28, size.x * 0.28, k / 2.0)
		var glow := 0.5 + 0.5 * sin(_time * 5.0 - k * 1.2)
		var col := Color(1, 1, 1, lerpf(0.45, 1.0, glow))
		draw_polyline(PackedVector2Array([Vector2(x - 7, -h), Vector2(x + 7, 0), Vector2(x - 7, h)]), col, 6.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if Engine.is_editor_hint():
		# Flight preview: dotted hop from the back edge to the landing ring.
		var from := Vector2(-size.x / 2.0, 0)
		var to := landing_local()
		for k in range(1, 12):
			var f := k / 12.0
			var p := from.lerp(to, f) + Vector2(0, -sin(PI * f) * 40.0).rotated(-global_rotation)
			draw_circle(p, 3.0, Color(1, 1, 1, 0.8))
		draw_arc(to, 14.0, 0, TAU, 24, Color(1, 1, 1, 0.9), 3.0, true)


func _box(col: Color, radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(radius)
	s.anti_aliasing = true
	s.corner_detail = 8
	return s
