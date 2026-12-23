extends CharacterBody3D

@export var walk_speed: float = 2.0
var route: Array[Vector3] = []
var target_index: int = 0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
    add_to_group("pedestrians")
    _build_character()

func _build_character() -> void:
    var shape := CapsuleShape3D.new()
    shape.radius = 0.28
    shape.height = 1.45
    var collider := CollisionShape3D.new()
    collider.shape = shape
    collider.position.y = 0.72
    add_child(collider)

    var torso := MeshInstance3D.new()
    var torso_mesh := CapsuleMesh.new()
    torso_mesh.radius = 0.27
    torso_mesh.height = 1.35
    torso.mesh = torso_mesh
    torso.position.y = 0.72
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.72, 0.48, 0.25)
    torso.material_override = material
    add_child(torso)

    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.2
    head_mesh.height = 0.4
    head.mesh = head_mesh
    head.position.y = 1.55
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color(0.72, 0.53, 0.39)
    head.material_override = skin
    add_child(head)

func _physics_process(delta: float) -> void:
    if route.size() < 2:
        return
    var target := route[target_index]
    var offset := target - global_position
    offset.y = 0.0
    if offset.length() < 1.0:
        target_index = (target_index + 1) % route.size()
        target = route[target_index]
        offset = target - global_position
        offset.y = 0.0
    if offset.length() > 0.1:
        var direction := offset.normalized()
        rotation.y = rotate_toward(rotation.y, atan2(direction.x, direction.z), 4.0 * delta)
        velocity.x = direction.x * walk_speed
        velocity.z = direction.z * walk_speed
    else:
        velocity.x = 0.0
        velocity.z = 0.0
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()
