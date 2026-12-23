extends CharacterBody3D

@export var cruise_speed: float = 10.0
@export var turn_speed: float = 3.0
var route: Array[Vector3] = []
var target_index: int = 0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
    add_to_group("traffic")
    add_to_group("vehicles")
    _build_vehicle()

func _build_vehicle() -> void:
    var body_shape := BoxShape3D.new()
    body_shape.size = Vector3(1.8, 1.0, 3.5)
    var collider := CollisionShape3D.new()
    collider.shape = body_shape
    collider.position.y = 0.65
    add_child(collider)

    var body := MeshInstance3D.new()
    var body_mesh := BoxMesh.new()
    body_mesh.size = Vector3(1.8, 0.65, 3.5)
    body.mesh = body_mesh
    body.position.y = 0.65
    body.material_override = _material(Color(0.18, 0.42, 0.68))
    add_child(body)

    var cabin := MeshInstance3D.new()
    var cabin_mesh := BoxMesh.new()
    cabin_mesh.size = Vector3(1.45, 0.6, 1.65)
    cabin.mesh = cabin_mesh
    cabin.position = Vector3(0, 1.25, -0.1)
    cabin.material_override = _material(Color(0.1, 0.17, 0.22))
    add_child(cabin)

func _physics_process(delta: float) -> void:
    if route.size() < 2:
        return
    var target := route[target_index]
    var offset := target - global_position
    offset.y = 0.0
    if offset.length() < 3.0:
        target_index = (target_index + 1) % route.size()
        target = route[target_index]
        offset = target - global_position
        offset.y = 0.0
    if offset.length() > 0.1:
        var desired_yaw := atan2(-offset.x, -offset.z)
        rotation.y = rotate_toward(rotation.y, desired_yaw, turn_speed * delta)
    var forward := -global_basis.z
    velocity.x = forward.x * cruise_speed
    velocity.z = forward.z * cruise_speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    return material
