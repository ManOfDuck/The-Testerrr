extends HBoxContainer

@onready var drop_spacer: Card = %Drop_Spacer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	EventBus.drag_started.connect(_on_drag_started)
	EventBus.drag_ended.connect(_on_drag_ended)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if data is not Card:
		return false
	move_child(drop_spacer, _get_drop_index(at_position, data))
	drop_spacer.visible = true
	return true


func _drop_data(at_position: Vector2, data: Variant) -> void:
	var card := data as Card
	move_child(data as Card, _get_drop_index(at_position, data))
	#for child: Control in get_children():
		#if at_position.x < child.position.x + child.size.x/2:
			#print(at_position.x, " < ", child.position.x, ", dropping at index ", child.get_index())
			#print("original_index: ", card.get_index(), " target index: ", child.get_index())
			#var index := child.get_index() if card.get_index() > child.get_index() else child.get_index() -1
			#move_child(card, index)
			#return
	#move_child(card, get_child_count())


func _get_drop_index(drop_position: Vector2, drop_data: Variant) -> int:
	var card := drop_data as Card
	for child: Control in get_children():
		if drop_position.x < child.position.x + child.size.x/2:
			#print(drop_position.x, " < ", child.position.x, ", dropping at index ", child.get_index())
			#print("original_index: ", card.get_index(), " target index: ", child.get_index())
			var index := child.get_index() if card.get_index() > child.get_index() else child.get_index() -1
			return index
	return get_child_count() - 1


func _on_drag_started(drag_data: Variant) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	for card: Card in get_children():
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _on_drag_ended(drag_data: Variant, success: bool) -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	drop_spacer.visible = false
	for card: Card in get_children():
		if card == drop_spacer: 
			continue
		card.mouse_filter = Control.MOUSE_FILTER_PASS
