extends Control

# Shows "Paused" while BootGuard has the tree halted (Escape or Start).

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

func _process(_delta: float) -> void:
	visible = get_tree().paused
