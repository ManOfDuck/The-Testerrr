@tool
extends EditorScenePostImport

# Set to -INF to leave unchanged
var target_wheel_x_degrees := -INF
var target_wheel_y_degrees := 0.0
var target_wheel_z_degrees := 0.0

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
		
	_setup_wheels(wheels)
			
	
	return scene


# TODO: This function is massive and in need of less wet code
func _setup_wheels(wheels: Array[VehicleWheel3D]) -> void:
	if wheels.size() != 4:
		push_warning("There are not 4 wheels here!")
		return

	# Align Z
	wheels.sort_custom(
		func(wheel1: VehicleWheel3D, wheel2: VehicleWheel3D):
			return wheel1.position.z < wheel2.position.z
	)
	var front_z: float = (wheels[1].position.z + wheels[0].position.z) / 2
	var back_z: float = (wheels[2].position.z + wheels[3].position.z) / 2
	wheels[0].position.z = front_z
	wheels[1].position.z = front_z
	wheels[2].position.z = back_z
	wheels[3].position.z = back_z
	
	# Find center z
	var center_z := (front_z + back_z) / 2
	
	
	# Align X
	wheels.sort_custom(
		func(wheel1: VehicleWheel3D, wheel2: VehicleWheel3D):
			return wheel1.position.x < wheel2.position.x
	)
	var left_x: float = (wheels[1].position.x + wheels[0].position.x) / 2
	var right_x: float = (wheels[2].position.x + wheels[3].position.x) / 2
	wheels[0].position.x = left_x
	wheels[1].position.x = left_x
	wheels[2].position.x = right_x
	wheels[3].position.x = right_x
	
	# Find center X, maybe return it so the whole thing can be offset
	var center_x := (left_x + right_x) / 2
	
	var average_y: float = wheels.reduce(
		func(accum: float, wheel: VehicleWheel3D): return accum + wheel.position.y, 0.0
	) / wheels.size()
	
	wheels.map(func(wheel: VehicleWheel3D): wheel.position.y = average_y)
	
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
		
		if target_wheel_x_degrees != -INF:
			wheel.rotation_degrees.x = target_wheel_x_degrees
		if target_wheel_y_degrees != -INF:
			wheel.rotation_degrees.y = target_wheel_y_degrees
		if target_wheel_z_degrees != -INF:
			wheel.rotation_degrees.z = target_wheel_z_degrees
		
		var inv_wheel_transform := wheel.transform.affine_inverse()
		for child: Node3D in wheel.get_children():
			child.transform = inv_wheel_transform * child_transforms[child]
			child.rotation_degrees.z = target_wheel_z_degrees
		
		wheel.wheel_roll_influence = 1.0
		wheel.wheel_rest_length = 0.01
		wheel.wheel_friction_slip = 1.0
		wheel.suspension_stiffness = 30
		wheel.damping_compression = 0.3
		wheel.damping_relaxation = 0.5
