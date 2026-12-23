extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const CAR_SCRIPT = preload("res://scripts/car.gd")
var player: CityPlayer
var mission_active := false
var mission_complete := false
var mission_marker: MeshInstance3D
var hud_label: Label
var mission_label: Label
var city_size := 5
var block_size := 34.0
var road_width := 12.0

func _ready() -> void:
    randomize()
    _create_environment()
    _generate_city()
    _spawn_player()
    _spawn_cars()
    _create_mission()
    _create_hud()

func _create_environment() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.62, 0.7, 0.82)
    env.ambient_light_energy = 0.7
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = env
    add_child(world_env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -30, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)
    _static_box("Ground", Vector3(420, 1, 420), Vector3(0, -0.6, 0), Color(0.18, 0.31, 0.2))

func _generate_city() -> void:
    var rng := RandomNumberGenerator.new()
    rng.randomize()
    for x in range(-city_size, city_size + 1):
        for z in range(-city_size, city_size + 1):
            var center := Vector3(x * block_size, 0, z * block_size)
            _static_box("Road", Vector3(road_width, 0.12, block_size), center + Vector3(0, 0.02, 0), Color(0.105, 0.115, 0.13))
            _static_box("Road", Vector3(block_size, 0.12, road_width), center + Vector3(0, 0.025, 0), Color(0.105, 0.115, 0.13))
            _static_box("Sidewalk", Vector3(2.0, 0.25, block_size), center + Vector3(7, 0.1, 0), Color(0.48, 0.48, 0.45))
            _static_box("Sidewalk", Vector3(2.0, 0.25, block_size), center + Vector3(-7, 0.1, 0), Color(0.48, 0.48, 0.45))
            _static_box("Sidewalk", Vector3(block_size, 0.25, 2.0), center + Vector3(0, 0.1, 7), Color(0.48, 0.48, 0.45))
            _static_box("Sidewalk", Vector3(block_size, 0.25, 2.0), center + Vector3(0, 0.1, -7), Color(0.48, 0.48, 0.45))
            if abs(x) < city_size and abs(z) < city_size and rng.randf() > 0.12:
                var bx := rng.randf_range(-7.0, 7.0)
                var bz := rng.randf_range(-7.0, 7.0)
                var width := rng.randf_range(8.0, 13.0)
                var depth := rng.randf_range(8.0, 13.0)
                var height := rng.randf_range(9.0, 34.0)
                var palette := [Color(0.55,0.57,0.59), Color(0.65,0.48,0.34), Color(0.34,0.43,0.5), Color(0.7,0.68,0.59), Color(0.35,0.38,0.4)]
                _static_box("Building", Vector3(width, height, depth), center + Vector3(bx, height / 2.0, bz), palette[rng.randi_range(0, palette.size()-1)])
                _add_windows(center + Vector3(bx, height / 2.0, bz), width, height, depth)

func _add_windows(center: Vector3, width: float, height: float, depth: float) -> void:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.18, 0.65, 0.78)
    mat.metallic = 0.25
    for y in range(2, int(height) - 1, 4):
        for side in [-1.0, 1.0]:
            for i in range(1, int(width / 2.5)):
                var win := MeshInstance3D.new()
                var mesh := BoxMesh.new()
                mesh.size = Vector3(1.0, 1.3, 0.08)
                win.mesh = mesh
                win.material_override = mat
                win.position = center + Vector3((float(i) - width / 5.0) * 2.0, y - height / 2.0, side * (depth / 2.0 + 0.05))
                add_child(win)

func _static_box(label: String, size: Vector3, pos: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = label
    body.position = pos
    var mesh_node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_node.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    mesh_node.material_override = material
    body.add_child(mesh_node)
    var shape_node := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    shape_node.shape = shape
    body.add_child(shape_node)
    add_child(body)

func _spawn_player() -> void:
    player = CityPlayer.new()
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 1.2, 3)
    add_child(player)

func _spawn_cars() -> void:
    var positions := [Vector3(4, 0.3, 2), Vector3(34, 0.3, 5), Vector3(-32, 0.3, -6), Vector3(70, 0.3, 3)]
    for i in range(positions.size()):
        var car := CityCar.new()
        car.set_script(CAR_SCRIPT)
        car.position = positions[i]
        car.paint = [Color(0.8,0.12,0.1), Color(0.1,0.3,0.8), Color(0.85,0.65,0.08), Color(0.12,0.55,0.3)][i]
        add_child(car)

func _create_mission() -> void:
    mission_marker = MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = 1.5
    mesh.bottom_radius = 1.5
    mesh.height = 0.2
    mission_marker.mesh = mesh
    mission_marker.position = Vector3(55, 0.25, -55)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(1.0, 0.72, 0.08)
    mat.emission_enabled = true
    mat.emission = Color(0.9, 0.45, 0.02)
    mission_marker.material_override = mat
    add_child(mission_marker)

func _create_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := ColorRect.new()
    panel.color = Color(0.025, 0.04, 0.06, 0.78)
    panel.position = Vector2(20, 20)
    panel.size = Vector2(330, 112)
    layer.add_child(panel)
    hud_label = Label.new()
    hud_label.position = Vector2(36, 30)
    hud_label.add_theme_font_size_override("font_size", 17)
    hud_label.add_theme_color_override("font_color", Color(0.9, 0.94, 1))
    layer.add_child(hud_label)
    mission_label = Label.new()
    mission_label.position = Vector2(36, 82)
    mission_label.add_theme_font_size_override("font_size", 15)
    mission_label.add_theme_color_override("font_color", Color(1, 0.78, 0.2))
    layer.add_child(mission_label)
    var controls := Label.new()
    controls.text = "WASD Move  |  SHIFT Sprint  |  E Enter/Exit  |  SPACE Jump/Brake  |  ESC Mouse"
    controls.position = Vector2(22, -38)
    controls.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    controls.add_theme_font_size_override("font_size", 14)
    controls.add_theme_color_override("font_color", Color(0.92, 0.94, 0.98))
    layer.add_child(controls)

func _process(delta: float) -> void:
    if not is_instance_valid(player):
        return
    mission_marker.rotate_y(delta * 0.8)
    var driving := player.is_driving()
    hud_label.text = "OPEN WORLD  /  PORT CITY\n%s\nPosition: %d, %d" % ["DRIVING" if driving else "ON FOOT", int(player.global_position.x), int(player.global_position.z)]
    if mission_complete:
        mission_label.text = "MISSION COMPLETE  -  Nice driving!"
    else:
        var distance := player.global_position.distance_to(mission_marker.global_position)
        mission_label.text = "MISSION: Reach the GOLD marker  (%dm)" % int(distance)
        if distance < 4.0:
            mission_complete = true
            mission_marker.visible = false
