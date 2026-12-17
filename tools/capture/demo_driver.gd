extends Node

# Scripted demo of the opener and the fight, for README media and a quick smoke check.
# Run: blazium --path . res://tools/capture/capture.tscn
# It feeds input actions to the real scenes and prints DEMO lines to stdout.
# Opening this scene in the editor does nothing until you press Play.
# Set DEMO_NO_CAPTIONS=1 to hide the caption band (clean frames for the header).
# Real mouse and key events are dropped while it runs so recordings repeat.

const OPENER := "res://scenes/opener.tscn"
const FIGHT := "res://scenes/fight.tscn"
const FOE_WAIT := 1.0

var game: Node = null
var caption: Label = null
var passed := 0
var failed := 0

func _ready() -> void:
	_build_caption()
	caption.get_parent().visible = OS.get_environment("DEMO_NO_CAPTIONS") != "1"
	_start.call_deferred()

func _start() -> void:
	# The opener becomes the current scene, so change_scene_to_file swaps it
	# for the fight while this driver stays alive under the root.
	game = load(OPENER).instantiate()
	get_tree().root.add_child(game)
	get_tree().current_scene = game
	await _wait(0.6)
	await _run()

func _input(event: InputEvent) -> void:
	if event is InputEventMouse or event is InputEventKey or event is InputEventJoypadButton:
		get_viewport().set_input_as_handled()

func _run() -> void:
	_say("Opener: you are the ninja, the cyclops waits up north. Three steps start the fight.")
	await _wait(1.4)
	# The third step swaps scenes, so keep the opener rules in hand.
	var walk = game.rules
	for i in 3:
		await _press("stride_north")
		_check("step %d counted" % (i + 1), walk.trek == i + 1)
		await _wait(0.8)
	await _wait(0.4)
	var now: Node = get_tree().current_scene
	_check("fight scene loaded", now != null and now.scene_file_path == FIGHT)
	if now == null or now.scene_file_path != FIGHT:
		_finish()
		return
	game = now
	_check("vial used at start, you have 8", game.rules.points_a == 8 and game.rules.points_b == 6)
	_say("Fight: the vial lifts you to 8. You move first; F strikes for 2.")
	await _wait(1.4)

	await _press("primary")
	_check("strike lands, foe at 4", game.last == "struck" and game.rules.points_b == 4)
	await _wait(0.2)
	_say("F again before the foe moves: an action on the other side is skipped.")
	await _press("primary")
	_check("out of turn strike is skipped", game.last == "skipped" and game.rules.points_b == 4)
	await _wait(FOE_WAIT + 0.6)
	_check("foe strikes back, you at 6", game.rules.points_a == 6 and game.rules.side == "a")

	_say("Space guards: it passes your turn.")
	await _press("leap")
	_check("guard passes the turn", game.last == "guarded" and game.rules.side == "b")
	await _wait(FOE_WAIT + 0.4)
	_check("foe hits, you at 4", game.rules.points_a == 4)

	_say("D mends 1 point on your side.")
	await _press("stride_east")
	_check("mend heals to 5", game.last == "mended" and game.rules.points_a == 5)
	await _wait(FOE_WAIT + 0.4)

	_say("Strike until the foe runs out of points.")
	await _press("primary")
	await _wait(FOE_WAIT + 0.4)
	await _press("primary")
	await _wait(0.3)
	_check("foe at 0 is a win", game.last == "win" and game.rules.points_b <= 0)
	await _wait(2.0)

	_say("F after the win starts a fresh fight.")
	await _press("primary")
	_check("rematch resets points", game.rules.points_a == 6 and game.rules.points_b == 6 and game.rules.side == "a")
	await _wait(1.6)
	_finish()

func _finish() -> void:
	print("DEMO done: pass=%d fail=%d" % [passed, failed])
	_say("Demo done: %d checks passed, %d failed." % [passed, failed])
	await _wait(1.5)
	get_tree().quit()

func _check(text: String, ok: bool) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
	print("DEMO %s: %s" % ["PASS" if ok else "FAIL", text])

func _press(input_name: String) -> void:
	var down: InputEventAction = InputEventAction.new()
	down.action = input_name
	down.pressed = true
	Input.parse_input_event(down)
	await get_tree().process_frame
	var up: InputEventAction = InputEventAction.new()
	up.action = input_name
	up.pressed = false
	Input.parse_input_event(up)
	await get_tree().process_frame

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func _build_caption() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var band: ColorRect = ColorRect.new()
	band.color = Color(0, 0, 0, 0.6)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.position = Vector2(0, 664)
	band.size = Vector2(1280, 56)
	layer.add_child(band)
	caption = Label.new()
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.position = Vector2(24, 672)
	caption.size = Vector2(1232, 32)
	caption.add_theme_font_size_override("font_size", 32)
	layer.add_child(caption)

func _say(text: String) -> void:
	caption.text = text
	print("DEMO caption: " + text)
