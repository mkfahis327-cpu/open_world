extends CharacterBody3D
class_name CityCar

@export var acceleration := 24.0
@export var max_speed := 32.0
@export var steering_speed := 1.7
var driver: CityPlayer
var is_destroyed := false
var speed := 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var paint := Color(0.78, 0.16, 0.12)

func _ready() -> void:
    add_to_group("vehicles")
    _build_car()

func _build_car() -> void:
    var body_shape := BoxShape3D.new()
    body_shape.size = Vector3(1.9, 1.0, 3.8)
    var collider := CollisionShape3D.new()
    collider.shape = body_shape
    collider.position.y = 0.7
    add_child(collider)
    _box(Vector3(1.9, 0.65, 3.8), Vector3(0, 0.7, 0), paint)
    _box(Vector3(1.55, 0.65, 1.8), Vector3(0, 1.28, -0.15), Color(0.12, 0.2, 0.27))
    for x in [-0.92, 0.92]:
        for z in [-1.25, 1.25]:
            var wheel := MeshInstance3D.new()
            var wheel_mesh := CylinderMesh.new()
            wheel_mesh.top_radius = 0.38
            wheel_mesh.bottom_radius = 0.38
            wheel_mesh.height = 0.22
            wheel.mesh = wheel_mesh
            wheel.rotation.z = PI / 2
            wheel.position = Vector3(x, 0.4, z)
            var rubber := StandardMaterial3D.new()
            rubber.albedo_color = Color(0.035, 0.035, 0.04)
            wheel.material_override = rubber
            add_child(wheel)

func _box(size: Vector3, pos: Vector3, color: Color) -> void:
    var mesh_node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_node.mesh = mesh
    mesh_node.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mesh_node.material_override = mat
    add_child(mesh_node)

func enter_driver(player: CityPlayer) -> void:
    driver = player
    visible = true

func exit_driver() -> void:
    driver = null

func _physics_process(delta: float) -> void:
    if driver == null:
        velocity.x = move_toward(velocity.x, 0.0, 2.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 2.0 * delta)
        if not is_on_floor():
            velocity.y -= gravity * delta
        move_and_slide()
        return
    var throttle := Input.get_axis("move_back", "move_forward")
    var steer := Input.get_axis("move_left", "move_right")
    speed = move_toward(speed, throttle * max_speed, acceleration * delta)
    if Input.is_action_pressed("jump"):
        speed = move_toward(speed, 0.0, 45.0 * delta)
    rotate_y(-steer * steering_speed * delta * clamp(abs(speed) / 8.0, 0.0, 1.0))
    var forward := -global_basis.z
    velocity.x = forward.x * speed
    velocity.z = forward.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    move_and_slide()
