@tool
class_name Spring
extends Node2D
## A spring rail: a straight wall whose top side (local -Y, the teal band) kicks
## the ball like a trampoline. Its back is an ordinary wall. Rotate the node to
## aim it; set `length` for its size. Every hit sends the ball off at least `kick`.

const BAND := Color("#2ec4b6")         ## Palette.TEAL
const BAND_DEEP := Color("#1f9488")

@export var length := 160.0:
	set(v): length = v; queue_redraw()
@export var kick := 600.0   ## px/s: the slowest the ball can leave the bouncy side

var _hit_at := -10.0
var _hit_x := 0.0     ## where along the rail (local x) it was hit
var _time := 0.0


func _init() -> void:
	z_index = 4


## `local_pos`: where it was hit, in this node's coordinates.
func hit(local_pos: Vector2) -> void:
	_hit_at = _time
	_hit_x = clampf(local_pos.x, -length / 2.0, length / 2.0)


func _process(dt: float) -> void:
	if Engine.is_editor_hint():
		return
	_time += dt
	if _time - _hit_at < 1.0:
		queue_redraw()


func _draw() -> void:
	var half := length / 2.0
	var w := Wall.WIDTH
	var down := Vector2(0, 5).rotated(-global_rotation)   # shadow always falls screen-down
	draw_line(Vector2(-half, 0) + down, Vector2(half, 0) + down, Palette.shadow(0.15), w, true)
	draw_circle(Vector2(-half, 0) + down, w / 2.0, Palette.shadow(0.15))
	draw_circle(Vector2(half, 0) + down, w / 2.0, Palette.shadow(0.15))
	draw_line(Vector2(-half, 0), Vector2(half, 0), Palette.WHITE, w, true)
	draw_circle(Vector2(-half, 0), w / 2.0, Palette.WHITE)
	draw_circle(Vector2(half, 0), w / 2.0, Palette.WHITE)
	# The bouncy band: bows in where it was hit, then wobbles back.
	var age := _time - _hit_at
	var amp := sin(age * 34.0) * exp(-age * 6.0) * 7.0 if age < 1.0 else 0.0
	var pts := PackedVector2Array()
	var n := 16
	for k in n + 1:
		var x := lerpf(-half + 4.0, half - 4.0, float(k) / n)
		var spread := maxf(length * 0.45, 30.0)
		var bow := amp * exp(-pow((x - _hit_x) / spread, 2.0))
		pts.append(Vector2(x, -4.0 + bow))
	draw_polyline(pts, BAND_DEEP, 7.0, true)
	var top := PackedVector2Array()
	for p in pts:
		top.append(p + Vector2(0, -1.5))
	draw_polyline(top, BAND, 4.5, true)
	# Little coil marks along the band.
	for k in range(2, n - 1, 3):
		var p: Vector2 = pts[k]
		draw_line(p + Vector2(0, -3), p + Vector2(0, 3.5), Color(1, 1, 1, 0.8), 2.0, true)
