extends CharacterBody3D
class_name CityPlayer

@export var walk_speed := 7.0
@export var sprint_speed := 11.0
@export var jump_velocity := 5.5
@export var mouse_sensitivity := 0.0025

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_yaw := 0.0
var camera_pitch := -0.22
var active_vehicle: CityCar
var nearby_vehicle: CityCar
var camera_pivot: Node3D
var camera: Camera3D
var visual: Node3D

func _ready() -> void:
    _build_character()
    _build_camera()
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_character() -> void:
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.8
    var collider := CollisionShape3D.new()
    collider.shape = shape
    collider.position.y = 0.9
    add_child(collider)
    visual = Node3D.new()
    visual.name = "PlayerVisual"
    add_child(visual)
    var body := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.4
    mesh.height = 1.75
    body.mesh = mesh
    body.position.y = 0.9
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.12, 0.48, 0.82)
    body.material_override = material
    visual.add_child(body)
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.23
    head_mesh.height = 0.46
    head.mesh = head_mesh
    head.position.y = 1.82
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color(0.78, 0.58, 0.42)
    head.material_override = skin
    visual.add_child(head)

func _build_camera() -> void:
    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 1.55, 0)
    add_child(camera_pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0, 1.0, 5.5)
    camera.current = true
    camera.fov = 75.0
    camera_pivot.add_child(camera)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        camera_yaw -= event.relative.x * mouse_sensitivity
        camera_pitch = clamp(camera_pitch - event.relative.y * mouse_sensitivity, -0.85, 0.35)
        camera_pivot.rotation = Vector3(camera_pitch, camera_yaw, 0)
    if event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    if event is InputEventMouseButton and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    if event.is_action_pressed("interact"):
        _toggle_vehicle()

func _physics_process(delta: float) -> void:
    if active_vehicle != null:
        global_position = active_vehicle.global_position + Vector3.UP * 1.2
        camera_pivot.global_position = global_position
        if active_vehicle.is_destroyed:
            active_vehicle = null
        return
    if not is_on_floor():
        velocity.y -= gravity * delta
    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_velocity
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var forward := Vector3(sin(camera_yaw), 0, cos(camera_yaw))
    var right := Vector3(-forward.z, 0, forward.x)
    var direction := (right * input_dir.x + forward * input_dir.y).normalized()
    var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
    if direction.length() > 0.01:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        visual.rotation.y = atan2(direction.x, direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 25.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 25.0 * delta)
    move_and_slide()
    _find_nearby_vehicle()

func _find_nearby_vehicle() -> void:
    nearby_vehicle = null
    var best_distance := 4.0
    for node in get_tree().get_nodes_in_group("vehicles"):
        if not is_instance_valid(node):
            continue
        var distance := global_position.distance_to(node.global_position)
        if distance < best_distance:
            best_distance = distance
            nearby_vehicle = node

func _toggle_vehicle() -> void:
    if active_vehicle != null:
        var car := active_vehicle
        active_vehicle = null
        car.exit_driver()
        global_position = car.global_position + car.global_basis.x * 2.0 + Vector3.UP * 0.2
        return
    if nearby_vehicle != null:
        active_vehicle = nearby_vehicle
        nearby_vehicle.enter_driver(self)

func is_driving() -> bool:
    return active_vehicle != null
