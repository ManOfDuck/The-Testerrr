@tool
extends EditorScenePostImport

# Set components to -INF to leave unchanged
var target_wheel_rotation := Vector3(-INF, 0.0, 0.0)
# Set components to -INF to set to center of wheels
var center_of_mass_override := Vector3(-INF, -0.5, -INF)

func _post_import(scene: Node) -> Object:
	# Handle wheels
	var wheels: Array[VehicleWheel3D] = []
	for node in scene.get_children():
		if node is VehicleWheel3D:
			wheels.append(node)
		
		if "-shape" in node.name:
			if node is MeshInstance3D:
				var mesh: Mesh = node.mesh
				var collision_shape = CollisionShape3D.new()
				collision_shape.name = "GeneratedShape"
				collision_shape.shape = mesh.create_convex_shape()
				scene.add_child(collision_shape)
				collision_shape.owner = scene
				collision_shape.transform = node.transform
				scene.move_child(collision_shape, 0)
				node.queue_free()
	
	var wheels_center := _setup_wheels(wheels)
	if scene is VehicleBody3D:
		scene.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
		var center_of_mass = wheels_center
		center_of_mass.x = center_of_mass_override.x if center_of_mass_override.x != -INF else center_of_mass.x
		center_of_mass.y = center_of_mass_override.y if center_of_mass_override.y != -INF else center_of_mass.y
		center_of_mass.z = center_of_mass_override.z if center_of_mass_override.z != -INF else center_of_mass.z
		scene.center_of_mass = center_of_mass
	
			
	
	return scene


func _setup_wheels(wheels: Array[VehicleWheel3D]) -> Vector3:
	if wheels.size() != 4:
		push_warning("There are not 4 wheels here!")
		return Vector3.ZERO

	# Align X
	var center_x = _align_values(wheels, ^"position:x", 2)
	var left_x = wheels[0].position.x
	# Align Z
	var center_z = _align_values(wheels, ^"position:z", 2)
	var front_z = wheels[0].position.z
	# Align Y
	var center_y = _align_values(wheels, ^"position:y", 1)
	
	for wheel in wheels:
		# Name and set steering/traction for each wheel
		if is_equal_approx(wheel.position.z, front_z):
			wheel.name = "Left Front Wheel" if wheel.position.x == left_x else "Right Front Wheel"
			wheel.use_as_steering = true
		else:
			wheel.name = "Left Back Wheel" if wheel.position.x == left_x else "Right Back Wheel"
			wheel.use_as_traction = true
		
		
		var child_transforms: Dictionary[Node3D, Transform3D] = {}
		for child: Node3D in wheel.get_children():
			child_transforms.set(child, wheel.transform * child.transform)
		
		if target_wheel_rotation.x != -INF:
			wheel.rotation_degrees.x = target_wheel_rotation.x
		if target_wheel_rotation.y != -INF:
			wheel.rotation_degrees.y = target_wheel_rotation.y
		if target_wheel_rotation.z != -INF:
			wheel.rotation_degrees.z = target_wheel_rotation.z
		
		var inv_wheel_transform := wheel.transform.affine_inverse()
		for child: Node3D in wheel.get_children():
			child.transform = inv_wheel_transform * child_transforms[child]
			child.rotation_degrees.z = target_wheel_rotation.z
		
		wheel.wheel_roll_influence = 1.0
		wheel.wheel_rest_length = 0.01
		wheel.wheel_friction_slip = 1.0
		wheel.suspension_stiffness = 30
		wheel.damping_compression = 0.3
		wheel.damping_relaxation = 0.5
	return Vector3(center_x, center_y, center_z)


func _align_values(objects: Array[Variant], property: NodePath, sections: int) -> Variant:
	objects.sort_custom(
		func(object1: Variant, object2: Variant):
			return object1.get_indexed(property) < object2.get_indexed(property)
	)
	
	var section_values := []
	@warning_ignore("integer_division")
	var objects_per_section := objects.size()/sections
	for section in range(sections):
		
		var objects_in_section := []
		for object_index in range(section * objects_per_section, (section + 1) * objects_per_section):
			if object_index < objects.size():
				objects_in_section.append(objects[object_index])
		if objects_in_section.size() == 0:
			continue
		
		var average_value = _get_average_property_value(objects_in_section, property)
		
		for object in objects_in_section:
			object.set_indexed(property, average_value)
		section_values.append(average_value)
	
	return _get_average_value(section_values)


func _get_average_value(values: Array[Variant]) -> Variant:
	var total_value: Variant = values.reduce(
		func(accum, value): return accum + value, 0
	)
	if values.size() == 0:
		push_warning("_get_average_value() called with array of length 0!")
		return 0
	return total_value / values.size()


func _get_average_property_value(objects: Array[Variant], property: NodePath) -> Variant:
	var total_value: Variant = objects.reduce(
		func(accum, object): return accum + object.get_indexed(property), 0
	)
	if objects.size() == 0:
		push_warning("_get_average_property_value() called with array of length 0!")
		return 0
	return total_value / objects.size()
