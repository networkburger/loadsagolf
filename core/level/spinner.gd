@tool
class_name Spinner
extends Node2D
## A slowly turning obstacle: `arms` white rails around a hub, like a turnstile.
## The node's rotation sets where the arms start; `speed` is degrees per second
## (negative turns anticlockwise). The arms push resting balls out of the way.

const HUB := 18.0
const HUB_COL := Color("#8b5cf6")      ## Palette.PURPLE
const HUB_DEEP := Color("#6a3fd1")

@export var arm_length := 90.0:
	set(v): arm_length = v; queue_redraw()
@export_range(1, 4) var arms := 2:
	set(v): arms = v; queue_redraw()
@export var speed := 40.0

var _rotor: Node2D
var _hit_at := -10.0
var _time := 0.0


func _init() -> void:
	z_index = 4


func _ready() -> void:
	_rotor = Node2D.new()
	_rotor.draw.connect(_draw_rotor)
	add_child(_rotor, false, Node.INTERNAL_MODE_FRONT)


## Radius the arms sweep, edge included.
func reach() -> float:
	return arm_length + Wall.WIDTH / 2.0


## Game: put the arms where the sim has them (sim time in seconds).
func show_time(t: float) -> void:
	if _rotor:
		_rotor.rotation = deg_to_rad(speed) * t


func hit() -> void:
	_hit_at = _time


func _process(dt: float) -> void:
	_time += dt
	if _rotor:
		_rotor.queue_redraw()
	if Engine.is_editor_hint():
		queue_redraw()


func _draw() -> void:
	if Engine.is_editor_hint():
		draw_arc(Vector2.ZERO, reach(), 0, TAU, 64, Color(1, 1, 1, 0.35), 2.0, true)


func _draw_rotor() -> void:
	var c := _rotor
	var w := Wall.WIDTH
	var down := Vector2(0, 5).rotated(-c.global_rotation)
	for pass_i in 2:
		var off := down if pass_i == 0 else Vector2.ZERO
		var col := Palette.shadow(0.15) if pass_i == 0 else Palette.WHITE
		for k in arms:
			var tip := Vector2.from_angle(TAU * k / arms) * arm_length
			c.draw_line(off, tip + off, col, w, true)
			c.draw_circle(tip + off, w / 2.0, col)
	var age := _time - _hit_at
	var wob := sin(age * 30.0) * exp(-age * 8.0) * 3.0 if age < 0.8 else 0.0
	var hr := HUB + wob
	c.draw_circle(down, hr + 4.0, Palette.shadow(0.15))
	c.draw_circle(Vector2.ZERO, hr + 4.0, Palette.WHITE)
	c.draw_circle(Vector2(0, 3).rotated(-c.global_rotation), hr - 1.0, HUB_DEEP)
	c.draw_circle(Vector2.ZERO, hr - 2.5, HUB_COL)
	c.draw_circle(Vector2(-hr * 0.3, -hr * 0.35).rotated(-c.global_rotation), hr * 0.25, Color(1, 1, 1, 0.5))
