extends Control

signal joystick_moved(value: Vector2)

@export var radius := 90.0

var output := Vector2.ZERO
var touch_index := -1


func _ready():
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()


func _draw():
	var center := size / 2.0

	# Joystick base
	draw_circle(
		center,
		radius,
		Color(1, 1, 1, 0.20)
	)

	# Joystick knob
	draw_circle(
		center + output * radius,
		radius * 0.45,
		Color(1, 1, 1, 0.50)
	)


func _gui_input(event):
	if event is InputEventScreenTouch:
		if event.pressed and touch_index == -1:
			touch_index = event.index
			update_joystick(event.position)

		elif not event.pressed and event.index == touch_index:
			touch_index = -1
			#avoid the player to continue moves if joystick
			#is release
			output = Vector2.ZERO
			joystick_moved.emit(output)
			queue_redraw()

	elif event is InputEventScreenDrag:
		if event.index == touch_index:
			update_joystick(event.position)

	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				touch_index = 0
				update_joystick(event.position)
			else: # for mouse release
				touch_index = -1
				output = Vector2.ZERO
				joystick_moved.emit(output)
				queue_redraw()

	elif event is InputEventMouseMotion:
		if touch_index == 0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			update_joystick(event.position)


func update_joystick(position: Vector2):
	var center := size / 2.0
	var offset := position - center

	if offset.length() > radius:
		offset = offset.normalized() * radius

	output = offset / radius

	joystick_moved.emit(output)

	queue_redraw()
