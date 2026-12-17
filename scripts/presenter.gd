extends Node2D

const Rules = preload("res://scripts/rules.gd")
const STEP_SIZE := 20.0
const STEP_TIME := 0.25
var rules = Rules.new()
var steps := 0
var fighting := false

@onready var fighter_a: AnimatedSprite2D = $FighterA
@onready var fighter_b: AnimatedSprite2D = $FighterB
@onready var note: Label = $Hud/NoteBox/Note

func _ready() -> void:
	$SheetLens.make_current()
	_hint()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("stride_north") and not fighting:
		steps = rules.note_trek()
		_walk()
		_hint()
		if rules.may_fight():
			fighting = true
			_enter_fight()

# One step north: slide the ninja up while the walk cycle plays.
func _walk() -> void:
	$Step.play()
	fighter_a.play("walk_up")
	var slide := create_tween()
	slide.tween_property(fighter_a, "position:y", fighter_a.position.y - STEP_SIZE, STEP_TIME)
	slide.tween_callback(fighter_a.play.bind("idle_up"))

func _hint() -> void:
	if rules.may_fight():
		note.text = "The cyclops blocks the path. Fight!"
		return
	note.text = "Press W to walk north toward the foe. Steps: %d / 3" % steps

# The foe hops, the screen flashes, then the fight scene loads.
func _enter_fight() -> void:
	var hop := create_tween()
	hop.tween_property(fighter_b, "position:y", fighter_b.position.y - 6.0, 0.1)
	hop.tween_property(fighter_b, "position:y", fighter_b.position.y, 0.1)
	var flash := create_tween()
	flash.tween_interval(0.2)
	flash.tween_property($Hud/Fade, "color:a", 1.0, 0.25)
	await flash.finished
	_go("res://scenes/fight.tscn")

func _go(next_path: String) -> void:
	get_tree().change_scene_to_file(next_path)
