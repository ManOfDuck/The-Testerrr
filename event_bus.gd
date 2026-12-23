extends Node

signal drag_started(data: Variant)
signal drag_ended(data: Variant, success: bool)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_BEGIN:
		drag_started.emit(get_viewport().gui_get_drag_data())
	elif what == NOTIFICATION_DRAG_END:
		drag_ended.emit(get_viewport().gui_get_drag_data(), get_viewport().gui_is_drag_successful())
