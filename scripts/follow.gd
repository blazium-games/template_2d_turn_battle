extends Node2D

const Rules = preload("res://scripts/rules.gd")
const FOE_DELAY := 0.7
const TOP_POINTS := 8
const ACCENT := Color(0.851, 0.6, 1)
const FOE_RED := Color(1, 0.45, 0.45)
const HEAL_GREEN := Color(0.5, 1, 0.55)
var rules = Rules.new()
var last := ""
var seen_a := 6
var seen_b := 6

@onready var hero: AnimatedSprite2D = $FighterA
@onready var foe: AnimatedSprite2D = $FighterB
@onready var lens: Camera2D = $SheetLens
@onready var hero_home := hero.position
@onready var foe_home := foe.position

# You play side a. Side b is the foe and acts on its own after a short delay.
func _ready() -> void:
	lens.make_current()
	_start_tune()
	create_tween().tween_property($Hud/Fade, "color:a", 0.0, 0.4)
	rules.use_vial("a")
	_show_vial()
	_paint()

func _unhandled_input(event: InputEvent) -> void:
	if last == "win":
		if event.is_action_pressed("primary"):
			rules.reset_fight()
			last = "again"
			_fresh_fight()
		return
	if event.is_action_pressed("primary"):
		_take(rules.act("a", "strike"))
	elif event.is_action_pressed("leap"):
		_take(rules.act("a", "guard"))
	elif event.is_action_pressed("stride_east"):
		_take(rules.mend("a"))

func _take(outcome: String) -> void:
	last = outcome
	_cue("a", outcome)
	_paint()
	if outcome != "skipped" and outcome != "win" and rules.side == "b":
		await get_tree().create_timer(FOE_DELAY, false).timeout
		_foe_turn()

func _foe_turn() -> void:
	if rules.side != "b" or last == "win":
		return
	last = rules.act("b", "strike")
	_cue("b", last)
	_paint()

# Sound and motion for one outcome. Point changes are shown in _paint.
func _cue(who: String, outcome: String) -> void:
	var mover := hero if who == "a" else foe
	match outcome:
		"struck", "win":
			_lunge(mover, 1.0 if who == "a" else -1.0)
		"guarded":
			$Sfx/Guard.play()
			_puff_at(hero.position)
			_float_words(hero.position, "Guard", ACCENT)
		"mended":
			$Sfx/Mend.play()
		"skipped":
			$Sfx/Skip.play()
			_float_words(hero.position, "Not your turn", FOE_RED)
			_wobble($Hud/NoteBox)
	if outcome == "win":
		var jingle: AudioStreamPlayer = $Sfx/Win if rules.points_b <= 0 else $Sfx/Lose
		jingle.play()

func _paint() -> void:
	_react(hero, rules.points_a - seen_a)
	_react(foe, rules.points_b - seen_b)
	seen_a = rules.points_a
	seen_b = rules.points_b
	_fill_card($Hud/HeroCard, rules.points_a)
	_fill_card($Hud/FoeCard, rules.points_b)
	_mark_turn()
	$Hud/NoteBox/Note.text = _note()

# A drop means a hit landed on that side; a rise means a heal.
func _react(who: AnimatedSprite2D, change: int) -> void:
	if (rules.points_a if who == hero else rules.points_b) <= 0:
		who.modulate = Color(0.45, 0.45, 0.5)
		if who == hero:
			hero.play("down")
	if change < 0:
		$Sfx/Hit.play()
		_cut_at(who.position)
		_float_words(_words_spot(who), str(change), FOE_RED)
		_flash(who, Color(1, 0.3, 0.3))
		_shake(6.0 if who == hero else 4.0)
		if who == foe:
			foe.play("hurt")
			if not foe.animation_finished.is_connected(_foe_rest):
				foe.animation_finished.connect(_foe_rest, CONNECT_ONE_SHOT)
	elif change > 0:
		_float_words(_words_spot(who), "+%d" % change, HEAL_GREEN)
		_flash(who, Color(0.5, 1, 0.5))

# Hit and heal numbers float beside each fighter, clear of the turn arrow.
func _words_spot(who: AnimatedSprite2D) -> Vector2:
	return who.position + (Vector2(-52, 24) if who == foe else Vector2(-44, 20))

func _foe_rest() -> void:
	foe.play("idle")

func _fill_card(card: Control, points: int) -> void:
	var shown := maxi(points, 0)
	var bar: ProgressBar = card.get_node("Row/Info/Bar")
	create_tween().tween_property(bar, "value", float(shown), 0.3)
	card.get_node("Row/Info/Points").text = "%d / %d" % [shown, TOP_POINTS]

# Turn banner and the arrow over whoever acts next.
func _mark_turn() -> void:
	var banner: Label = $Hud/Turn
	var marker: Sprite2D = $Marker
	var before := banner.text
	marker.visible = last != "win"
	if last == "win":
		var won: bool = rules.points_b <= 0
		banner.text = "VICTORY" if won else "DEFEAT"
		banner.modulate = ACCENT if won else FOE_RED
	elif rules.side == "a":
		banner.text = "YOUR TURN"
		banner.modulate = ACCENT
	else:
		banner.text = "FOE'S TURN"
		banner.modulate = FOE_RED
	marker.position = hero_home + Vector2(0, -38) if rules.side == "a" else foe_home + Vector2(0, -56)
	if banner.text != before:
		banner.scale = Vector2(1.25, 1.25)
		create_tween().tween_property(banner, "scale", Vector2.ONE, 0.2)

func _process(_delta: float) -> void:
	$Marker.offset.y = sin(Time.get_ticks_msec() / 160.0) * 2.0

func _note() -> String:
	if last == "win":
		var who := "You win" if rules.points_b <= 0 else "The foe wins"
		return "%s. Press F to fight again." % who
	if last == "skipped":
		return "Skipped: it is the foe's turn, not yours."
	if rules.side == "b":
		if last == "struck":
			return "You hit for 2. Foe's turn..."
		if last == "guarded":
			return "You guard and pass the turn. Foe's turn..."
		if last == "mended":
			return "You mend 1 point. Foe's turn..."
		return "Foe's turn..."
	var head := ""
	if last == "struck":
		head = "The foe hits you for 2. "
	return head + "Your turn: F strike, Space guard, D mend."

func _fresh_fight() -> void:
	seen_a = rules.points_a
	seen_b = rules.points_b
	hero.position = hero_home
	foe.position = foe_home
	hero.modulate = Color.WHITE
	foe.modulate = Color.WHITE
	hero.play("idle_right")
	foe.play("idle")
	_puff_at(hero.position)
	_puff_at(foe.position)
	_paint()

# --- juice -----------------------------------------------------------------

func _start_tune() -> void:
	var tune: AudioStreamPlayer = $Tune
	if tune.stream is AudioStreamOggVorbis:
		tune.stream.loop = true
	tune.play()

func _show_vial() -> void:
	var vial: Sprite2D = $Vial
	vial.position = hero.position + Vector2(0, -24)
	vial.visible = true
	$Sfx/Mend.play()
	var rise := create_tween()
	rise.tween_property(vial, "position:y", vial.position.y - 24.0, 0.8)
	rise.parallel().tween_property(vial, "modulate:a", 0.0, 0.8).set_delay(0.3)
	rise.tween_callback(vial.hide)

func _lunge(mover: AnimatedSprite2D, dir: float) -> void:
	var home := hero_home if mover == hero else foe_home
	if mover == hero:
		$Sfx/Strike.play()
		hero.play("strike_right")
	var step := create_tween()
	step.tween_property(mover, "position:x", home.x + 28.0 * dir, 0.08)
	step.tween_property(mover, "position:x", home.x, 0.18)
	if mover == hero:
		step.tween_callback(_hero_rest)

func _hero_rest() -> void:
	hero.play("down" if rules.points_a <= 0 else "idle_right")

func _cut_at(spot: Vector2) -> void:
	_burst($Slash, spot, "cut")

func _puff_at(spot: Vector2) -> void:
	_burst($Puff, spot + Vector2(0, 8), "puff")

# Plays a copy of a hidden effect sprite once, then frees it.
func _burst(source: AnimatedSprite2D, spot: Vector2, clip: String) -> void:
	var copy := source.duplicate() as AnimatedSprite2D
	copy.position = spot
	copy.visible = true
	add_child(copy)
	copy.animation_finished.connect(copy.queue_free)
	copy.play(clip)

func _flash(who: CanvasItem, tint: Color) -> void:
	var back := who.modulate
	who.modulate = tint
	create_tween().tween_property(who, "modulate", back, 0.25)

func _shake(strength: float) -> void:
	var jolt := create_tween()
	for i in 4:
		jolt.tween_property(lens, "offset", Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength, 0.04)
	jolt.tween_property(lens, "offset", Vector2.ZERO, 0.05)

func _wobble(box: Control) -> void:
	var jolt := create_tween()
	for x in [12.0, -10.0, 6.0, 0.0]:
		jolt.tween_property(box, "rotation_degrees", x * 0.15, 0.04)
	box.modulate = Color(1, 0.6, 0.6)
	create_tween().tween_property(box, "modulate", Color.WHITE, 0.4)

# Floating text in the world, e.g. "-2" over a hit or "+1" over a mend.
func _float_words(spot: Vector2, words: String, tint: Color) -> void:
	var text := Label.new()
	text.theme = preload("res://scenes/hud_theme.tres")
	text.text = words
	text.add_theme_font_size_override("font_size", 32)
	text.scale = Vector2(0.75, 0.75)
	text.add_theme_color_override("font_color", tint)
	text.add_theme_color_override("font_outline_color", Color(0.1, 0.06, 0.16))
	text.add_theme_constant_override("outline_size", 6)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.size = Vector2(160, 36)
	text.position = spot + Vector2(-60, -48)
	text.z_index = 10
	add_child(text)
	var rise := create_tween()
	rise.tween_property(text, "position:y", text.position.y - 18.0, 0.7)
	rise.parallel().tween_property(text, "modulate:a", 0.0, 0.4).set_delay(0.4)
	rise.tween_callback(text.queue_free)
