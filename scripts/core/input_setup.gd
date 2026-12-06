class_name InputSetup
extends RefCounted
## 語意化 InputMap 註冊器（統一支援純鍵盤 WASD／方向鍵與標準手把類比搖桿／按鍵隨插即用）

static var _initialized: bool = false


static func ensure_actions() -> void:
	if _initialized:
		return
	_initialized = true

	_bind_action("move_up", [KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP], JOY_AXIS_LEFT_Y, -1.0)
	_bind_action("move_down", [KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN], JOY_AXIS_LEFT_Y, 1.0)
	_bind_action("move_left", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT], JOY_AXIS_LEFT_X, -1.0)
	_bind_action("move_right", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT], JOY_AXIS_LEFT_X, 1.0)

	_bind_action("act_primary", [KEY_SPACE, KEY_E], [JOY_BUTTON_A])
	_bind_action("act_secondary", [KEY_Q], [JOY_BUTTON_X, JOY_BUTTON_RIGHT_SHOULDER])
	_bind_action("act_undo", [KEY_Z, KEY_BACKSPACE], [JOY_BUTTON_B])
	_bind_action("act_redo", [KEY_Y], [])
	_bind_action("act_overview", [KEY_TAB], [JOY_BUTTON_LEFT_SHOULDER])
	_bind_action("act_reset", [KEY_R], [JOY_BUTTON_BACK])
	_bind_action("act_hint", [KEY_H], [JOY_BUTTON_Y])
	_bind_action("act_menu", [KEY_ESCAPE], [JOY_BUTTON_START])


static func _bind_action(
	action_name: String,
	keys: Array,
	joy_buttons: Array = [],
	joy_axis: JoyAxis = JOY_AXIS_INVALID,
	axis_sign: float = 0.0
) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name, 0.22)

	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k as Key
		if not InputMap.action_has_event(action_name, ev):
			InputMap.action_add_event(action_name, ev)

	for jb in joy_buttons:
		var jv := InputEventJoypadButton.new()
		jv.button_index = jb as JoyButton
		if not InputMap.action_has_event(action_name, jv):
			InputMap.action_add_event(action_name, jv)

	if joy_axis != JOY_AXIS_INVALID and absf(axis_sign) > 0.1:
		var am := InputEventJoypadMotion.new()
		am.axis = joy_axis
		am.axis_value = axis_sign
		if not InputMap.action_has_event(action_name, am):
			InputMap.action_add_event(action_name, am)
