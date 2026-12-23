extends Node3D

enum SignalPhase { HORIZONTAL_GREEN, HORIZONTAL_YELLOW, VERTICAL_GREEN, VERTICAL_YELLOW }

@export var green_duration: float = 7.0
@export var yellow_duration: float = 2.0
var phase: SignalPhase = SignalPhase.HORIZONTAL_GREEN
var phase_timer: float = 0.0
var horizontal_lamp: MeshInstance3D
var vertical_lamp: MeshInstance3D

func _ready() -> void:
    add_to_group("traffic_signals")
    _build_signal()
    _refresh_lamps()

func _process(delta: float) -> void:
    phase_timer += delta
    var duration := yellow_duration if phase == SignalPhase.HORIZONTAL_YELLOW or phase == SignalPhase.VERTICAL_YELLOW else green_duration
    if phase_timer >= duration:
        phase_timer = 0.0
        match phase:
            SignalPhase.HORIZONTAL_GREEN:
                phase = SignalPhase.HORIZONTAL_YELLOW
            SignalPhase.HORIZONTAL_YELLOW:
                phase = SignalPhase.VERTICAL_GREEN
            SignalPhase.VERTICAL_GREEN:
                phase = SignalPhase.VERTICAL_YELLOW
            SignalPhase.VERTICAL_YELLOW:
                phase = SignalPhase.HORIZONTAL_GREEN
        _refresh_lamps()

func can_pass(horizontal: bool) -> bool:
    if horizontal:
        return phase == SignalPhase.HORIZONTAL_GREEN
    return phase == SignalPhase.VERTICAL_GREEN

func _build_signal() -> void:
    var pole := MeshInstance3D.new()
    var pole_mesh := CylinderMesh.new()
    pole_mesh.top_radius = 0.12
    pole_mesh.bottom_radius = 0.16
    pole_mesh.height = 5.0
    pole.mesh = pole_mesh
    pole.position.y = 2.5
    pole.material_override = _material(Color(0.12, 0.14, 0.16))
    add_child(pole)

    horizontal_lamp = _make_lamp(Vector3(0.0, 4.7, 0.0))
    vertical_lamp = _make_lamp(Vector3(0.0, 3.7, 0.0))

func _make_lamp(pos: Vector3) -> MeshInstance3D:
    var lamp := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 0.32
    mesh.height = 0.64
    lamp.mesh = mesh
    lamp.position = pos
    add_child(lamp)
    return lamp

func _refresh_lamps() -> void:
    if not is_instance_valid(horizontal_lamp) or not is_instance_valid(vertical_lamp):
        return
    horizontal_lamp.material_override = _material(Color(0.12, 0.9, 0.25) if phase == SignalPhase.HORIZONTAL_GREEN else (Color(1.0, 0.65, 0.08) if phase == SignalPhase.HORIZONTAL_YELLOW else Color(0.45, 0.04, 0.03)))
    vertical_lamp.material_override = _material(Color(0.12, 0.9, 0.25) if phase == SignalPhase.VERTICAL_GREEN else (Color(1.0, 0.65, 0.08) if phase == SignalPhase.VERTICAL_YELLOW else Color(0.45, 0.04, 0.03)))

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.emission_enabled = true
    material.emission = color
    return material
