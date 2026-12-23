class_name Card extends Panel

signal dragged

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _get_drag_data(at_position: Vector2) -> Variant:
	var preview: Card = self.duplicate()
	preview.offset_transform_enabled = true
	preview.offset_transform_position = -at_position
	preview.modulate = Color(Color.WHITE, 0.5)
	set_drag_preview(preview)
	visible = false
	EventBus.drag_ended.connect(_on_dropped.unbind(2))
	return self


func _on_dropped() -> void:
	visible = true
	EventBus.drag_ended.disconnect(_on_dropped)
