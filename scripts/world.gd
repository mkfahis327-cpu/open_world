extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const CAR_SCRIPT = preload("res://scripts/car.gd")
const TRAFFIC_SCRIPT = preload("res://scripts/traffic_car.gd")
const PEDESTRIAN_SCRIPT = preload("res://scripts/pedestrian.gd")
const TRAFFIC_SIGNAL_SCRIPT = preload("res://scripts/traffic_signal.gd")
const FOLIAGE_SHADER = preload("res://shaders/foliage_wind.gdshader")
const WATER_SHADER = preload("res://shaders/water_surface.gdshader")
const WEATHERED_SHADER = preload("res://shaders/weathered_pbr.gdshader")

class MiniMap extends Control:
    var target: Node3D
    var marker_position := Vector3(55, 0, -55)
    var map_extent := 190.0

    func _process(_delta: float) -> void:
        queue_redraw()

    func _draw() -> void:
        draw_rect(Rect2(Vector2.ZERO, size), Color(0.025, 0.04, 0.055, 0.88), true)
        draw_rect(Rect2(Vector2.ZERO, size), Color(0.35, 0.65, 0.75, 0.9), false, 2.0)
        var center := size * 0.5
        for i in range(-5, 6):
            var offset := float(i) / 5.0 * center.x
            draw_line(Vector2(center.x + offset, 5), Vector2(center.x + offset, size.y - 5), Color(0.35, 0.38, 0.4, 0.9), 4.0)
            draw_line(Vector2(5, center.y + offset), Vector2(size.x - 5, center.y + offset), Color(0.35, 0.38, 0.4, 0.9), 4.0)
        var mission_point := _world_to_map(marker_position, center)
        draw_circle(mission_point, 5.0, Color(1.0, 0.72, 0.08))
        if is_instance_valid(target):
            var player_point := _world_to_map(target.global_position, center)
            draw_circle(player_point, 6.0, Color(0.2, 0.85, 1.0))
            draw_line(player_point, player_point + Vector2(0, -12), Color(0.2, 0.85, 1.0), 2.0)

    func _world_to_map(world_position: Vector3, center: Vector2) -> Vector2:
        var scale_x: float = clampf(world_position.x / map_extent, -1.0, 1.0)
        var scale_z: float = clampf(world_position.z / map_extent, -1.0, 1.0)
        return center + Vector2(scale_x * (center.x - 9.0), scale_z * (center.y - 9.0))


var player: CityPlayer
var mission_complete := false
var mission_marker: MeshInstance3D
var hud_label: Label
var mission_label: Label
var district_label: Label
var minimap: MiniMap
var traffic_signal: Node3D
var city_size := 5
var block_size := 34.0
var road_width := 12.0
var city_extent := 190.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.randomize()
    _create_environment()
    _create_ground_and_roads()
    _create_waterfront()
    _generate_city_blocks()
    _create_street_furniture()
    _spawn_player()
    _spawn_cars()
    _spawn_traffic_signal()
    _spawn_traffic()
    _spawn_pedestrians()
    _create_mission()
    _create_hud()

func _create_environment() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.12, 0.25, 0.42)
    sky_material.sky_horizon_color = Color(0.62, 0.72, 0.82)
    sky_material.ground_bottom_color = Color(0.12, 0.16, 0.18)
    sky_material.ground_horizon_color = Color(0.48, 0.52, 0.5)
    sky.sky_material = sky_material
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.62, 0.7, 0.82)
    env.ambient_light_energy = 0.72
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.fog_enabled = true
    env.fog_light_color = Color(0.58, 0.68, 0.76)
    env.fog_density = 0.0025
    env.ssao_enabled = true
    env.ssao_radius = 1.4
    env.ssao_intensity = 1.35
    env.ssil_enabled = true
    env.ssil_radius = 4.0
    env.ssil_intensity = 0.55
    env.glow_enabled = true
    env.glow_intensity = 0.35
    env.glow_bloom = 0.08
    env.adjustment_enabled = true
    env.adjustment_brightness = 1.0
    env.adjustment_contrast = 1.08
    env.adjustment_saturation = 1.06
    env.volumetric_fog_enabled = true
    env.volumetric_fog_density = 0.012
    env.volumetric_fog_albedo = Color(0.58, 0.68, 0.76)
    env.volumetric_fog_length = 96.0
    world_env.environment = env
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -30, 0)
    sun.light_color = Color(1.0, 0.91, 0.78)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
    sun.directional_shadow_max_distance = 180.0
    sun.directional_shadow_blend_splits = true
    sun.light_angular_distance = 0.6
    add_child(sun)

func _create_ground_and_roads() -> void:
    _static_box("CityGround", Vector3(420, 1, 420), Vector3(0, -0.6, 0), Color(0.16, 0.27, 0.19))
    var road_length := block_size * float(city_size * 2 + 1)
    for i in range(-city_size, city_size + 1):
        var coordinate := float(i) * block_size
        _static_box("NorthSouthRoad", Vector3(road_width, 0.14, road_length), Vector3(coordinate, 0.02, 0), Color(0.095, 0.105, 0.12))
        _static_box("EastWestRoad", Vector3(road_length, 0.14, road_width), Vector3(0, 0.025, coordinate), Color(0.095, 0.105, 0.12))
        _static_box("NorthSouthSidewalk", Vector3(2.0, 0.24, road_length), Vector3(coordinate - 7.1, 0.12, 0), Color(0.48, 0.48, 0.44))
        _static_box("NorthSouthSidewalk", Vector3(2.0, 0.24, road_length), Vector3(coordinate + 7.1, 0.12, 0), Color(0.48, 0.48, 0.44))
        _static_box("EastWestSidewalk", Vector3(road_length, 0.24, 2.0), Vector3(0, 0.12, coordinate - 7.1), Color(0.48, 0.48, 0.44))
        _static_box("EastWestSidewalk", Vector3(road_length, 0.24, 2.0), Vector3(0, 0.12, coordinate + 7.1), Color(0.48, 0.48, 0.44))
        _add_road_markings(coordinate, road_length)

func _add_road_markings(coordinate: float, _road_length: float) -> void:
    var dash_material := Color(0.82, 0.78, 0.58)
    for n in range(-city_size * 2, city_size * 2 + 1):
        var along := float(n) * 18.0
        _visual_box(Vector3(0.18, 0.025, 5.0), Vector3(coordinate, 0.105, along), dash_material, null)
        _visual_box(Vector3(5.0, 0.025, 0.18), Vector3(along, 0.11, coordinate), dash_material, null)


func _create_waterfront() -> void:
    var water_mesh := PlaneMesh.new()
    water_mesh.size = Vector2(420.0, 34.0)
    water_mesh.subdivide_width = 100
    water_mesh.subdivide_depth = 12
    var water_node := MeshInstance3D.new()
    water_node.name = "ProceduralWater"
    water_node.mesh = water_mesh
    water_node.position = Vector3(0, 0.0, -193.0)
    var noise := FastNoiseLite.new()
    noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
    noise.frequency = 0.035
    var noise_texture := NoiseTexture2D.new()
    noise_texture.noise = noise
    noise_texture.width = 256
    noise_texture.height = 256
    var water_material := ShaderMaterial.new()
    water_material.shader = WATER_SHADER
    water_material.set_shader_parameter("noise_texture", noise_texture)
    water_node.material_override = water_material
    add_child(water_node)

func _generate_city_blocks() -> void:
    var palettes := [
        [Color(0.55, 0.57, 0.59), Color(0.65, 0.48, 0.34), Color(0.34, 0.43, 0.5)],
        [Color(0.7, 0.68, 0.59), Color(0.35, 0.38, 0.4), Color(0.48, 0.42, 0.38)],
        [Color(0.38, 0.48, 0.5), Color(0.63, 0.61, 0.54), Color(0.5, 0.46, 0.42)]
    ]
    for x in range(-city_size, city_size):
        for z in range(-city_size, city_size):
            var center := Vector3((float(x) + 0.5) * block_size, 0, (float(z) + 0.5) * block_size)
            var district := _district_for(center)
            if _is_park_block(x, z):
                _create_park(center)
            elif x == 0 and z == 0:
                _create_city_hall(center)
            else:
                var palette_index := 0 if district == "DOWNTOWN" else (1 if district == "INDUSTRIAL" else 2)
                _create_building_block(center, palettes[palette_index], district)

func _district_for(position: Vector3) -> String:
    if abs(position.x) < 65.0 and abs(position.z) < 65.0:
        return "DOWNTOWN"
    if position.x > 65.0:
        return "INDUSTRIAL"
    if position.z > 65.0:
        return "OLD TOWN"
    if position.z < -65.0:
        return "WATERFRONT"
    return "RESIDENTIAL"

func _is_park_block(x: int, z: int) -> bool:
    return (x == -4 and z == 2) or (x == 2 and z == -4) or (x == 3 and z == 3) or (x == -2 and z == -3)

func _create_building_block(center: Vector3, palette: Array, district: String) -> void:
    var count := rng.randi_range(1, 2)
    if district == "INDUSTRIAL":
        count = 1
    for index in range(count):
        var width := rng.randf_range(8.0, 12.0)
        var depth := rng.randf_range(8.0, 12.0)
        var height := rng.randf_range(10.0, 28.0)
        if district == "DOWNTOWN":
            height = rng.randf_range(24.0, 48.0)
        elif district == "INDUSTRIAL":
            height = rng.randf_range(8.0, 16.0)
        var offset := Vector3(rng.randf_range(-4.0, 4.0), height / 2.0, rng.randf_range(-4.0, 4.0))
        var building_center := center + offset
        var color: Color = palette[rng.randi_range(0, palette.size() - 1)]
        _static_box("Building", Vector3(width, height, depth), building_center, color)
        _add_building_windows(building_center, width, height, depth, color)
        if district == "INDUSTRIAL":
            _visual_box(Vector3(width + 1.0, 1.2, depth + 1.0), building_center + Vector3(0, height / 2.0 + 0.6, 0), Color(0.24, 0.27, 0.28), null)

func _add_building_windows(center: Vector3, width: float, height: float, depth: float, _base_color: Color) -> void:
    var window_material := StandardMaterial3D.new()
    window_material.albedo_color = Color(0.12, 0.34, 0.43)
    window_material.metallic = 0.25
    window_material.roughness = 0.28
    var rows := int(height / 4.0)
    var columns: int = maxi(2, int(width / 3.0))
    for row in range(1, rows):
        for column in range(columns):
            var x_offset := (float(column) - float(columns - 1) / 2.0) * (width / float(columns))
            for side in [-1.0, 1.0]:
                var window_mesh := MeshInstance3D.new()
                var box := BoxMesh.new()
                box.size = Vector3(1.0, 1.25, 0.08)
                window_mesh.mesh = box
                window_mesh.material_override = window_material
                window_mesh.position = center + Vector3(x_offset, float(row) * 3.2 - height / 2.0, side * (depth / 2.0 + 0.055))
                add_child(window_mesh)

func _create_park(center: Vector3) -> void:
    _static_box("ParkGrass", Vector3(21.0, 0.28, 21.0), center + Vector3(0, 0.08, 0), Color(0.19, 0.39, 0.22))
    for i in range(6):
        var tree_position := center + Vector3(rng.randf_range(-8.0, 8.0), 0, rng.randf_range(-8.0, 8.0))
        _create_tree(tree_position, rng.randf_range(0.85, 1.25))
    _static_box("ParkPath", Vector3(2.0, 0.08, 18.0), center + Vector3(0, 0.25, 0), Color(0.62, 0.57, 0.46))
    _static_box("ParkPath", Vector3(18.0, 0.08, 2.0), center + Vector3(0, 0.26, 0), Color(0.62, 0.57, 0.46))

func _create_tree(tree_position: Vector3, scale_factor: float) -> void:
    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.18 * scale_factor
    trunk_mesh.bottom_radius = 0.28 * scale_factor
    trunk_mesh.height = 2.5 * scale_factor
    trunk.mesh = trunk_mesh
    trunk.position = tree_position + Vector3(0, 1.25 * scale_factor, 0)
    trunk.material_override = _material(Color(0.28, 0.17, 0.1))
    add_child(trunk)
    _create_tree_branch(tree_position + Vector3(0, 1.45 * scale_factor, 0), Vector3(0.8, 0.9, 0.15), 1.8 * scale_factor, 0.12 * scale_factor)
    _create_tree_branch(tree_position + Vector3(0, 1.65 * scale_factor, 0), Vector3(-0.75, 0.85, -0.2), 1.7 * scale_factor, 0.11 * scale_factor)
    _create_tree_branch(tree_position + Vector3(0, 2.0 * scale_factor, 0), Vector3(0.15, 0.95, 0.75), 1.5 * scale_factor, 0.09 * scale_factor)
    var crown := MeshInstance3D.new()
    var crown_mesh := SphereMesh.new()
    crown_mesh.radius = 1.35 * scale_factor
    crown_mesh.height = 2.6 * scale_factor
    crown.mesh = crown_mesh
    crown.position = tree_position + Vector3(0, 3.0 * scale_factor, 0)
    var foliage_material := ShaderMaterial.new()
    foliage_material.shader = FOLIAGE_SHADER
    foliage_material.set_shader_parameter("leaf_tint", Color(0.12, 0.31 + rng.randf_range(0.0, 0.12), 0.16, 1.0))
    foliage_material.set_shader_parameter("wind_strength", rng.randf_range(0.035, 0.085))
    crown.material_override = foliage_material
    add_child(crown)


func _create_tree_branch(start: Vector3, direction: Vector3, length: float, radius: float) -> void:
    var branch := MeshInstance3D.new()
    var branch_mesh := CylinderMesh.new()
    branch_mesh.top_radius = radius * 0.55
    branch_mesh.bottom_radius = radius
    branch_mesh.height = length
    branch.mesh = branch_mesh
    branch.position = start + direction.normalized() * length * 0.5
    branch.quaternion = Quaternion(Vector3.UP, direction.normalized())
    branch.material_override = _material(Color(0.25, 0.15, 0.09))
    add_child(branch)

func _create_city_hall(center: Vector3) -> void:
    _static_box("CivicPlaza", Vector3(20, 0.25, 20), center + Vector3(0, 0.1, 0), Color(0.42, 0.43, 0.41))
    _static_box("CityHall", Vector3(12, 25, 12), center + Vector3(0, 12.5, 0), Color(0.62, 0.61, 0.55))
    _static_box("CityHallRoof", Vector3(14, 1.2, 14), center + Vector3(0, 25.6, 0), Color(0.25, 0.31, 0.34))
    _visual_box(Vector3(3, 4, 0.25), center + Vector3(0, 14, -6.2), Color(0.12, 0.3, 0.38), null)

func _create_street_furniture() -> void:
    for i in range(-city_size, city_size + 1):
        for step in range(-city_size * 2, city_size * 2 + 1):
            if step % 2 != 0:
                continue
            var along := float(step) * block_size / 2.0
            var x := float(i) * block_size
            _create_lamp(Vector3(x - 8.3, 0, along))
            _create_lamp(Vector3(x + 8.3, 0, along))
            var z := float(i) * block_size
            _create_lamp(Vector3(along, 0, z - 8.3))
            _create_lamp(Vector3(along, 0, z + 8.3))

func _create_lamp(lamp_position: Vector3) -> void:
    var pole := MeshInstance3D.new()
    var pole_mesh := CylinderMesh.new()
    pole_mesh.top_radius = 0.07
    pole_mesh.bottom_radius = 0.1
    pole_mesh.height = 5.0
    pole.mesh = pole_mesh
    pole.position = lamp_position + Vector3(0, 2.5, 0)
    pole.material_override = _material(Color(0.16, 0.18, 0.2), 0.7)
    add_child(pole)
    _visual_box(Vector3(0.55, 0.16, 0.55), lamp_position + Vector3(0, 5.0, 0), Color(1.0, 0.78, 0.38), null)

func _spawn_player() -> void:
    player = PLAYER_SCRIPT.new() as CityPlayer
    player.position = Vector3(0, 1.2, 3)
    add_child(player)

func _spawn_cars() -> void:
    var positions := [Vector3(4, 0, 2), Vector3(34, 0, 5), Vector3(-32, 0, -6), Vector3(70, 0, 3)]
    var paints := [Color(0.8, 0.12, 0.1), Color(0.1, 0.3, 0.8), Color(0.85, 0.65, 0.08), Color(0.12, 0.55, 0.3)]
    for i in range(positions.size()):
        var car := CAR_SCRIPT.new() as CityCar
        car.position = positions[i]
        car.paint = paints[i]
        add_child(car)


func _spawn_traffic_signal() -> void:
    traffic_signal = TRAFFIC_SIGNAL_SCRIPT.new() as Node3D
    traffic_signal.position = Vector3(0, 0, 0)
    add_child(traffic_signal)

func _spawn_traffic() -> void:
    var road_lanes := [
        [Vector3(-155, 0.25, -5.0), Vector3(155, 0.25, -5.0), Vector3(155, 0.25, -5.0), Vector3(-155, 0.25, -5.0)],
        [Vector3(5.0, 0.25, -155), Vector3(5.0, 0.25, 155), Vector3(5.0, 0.25, 155), Vector3(5.0, 0.25, -155)],
        [Vector3(-155, 0.25, 39.0), Vector3(155, 0.25, 39.0), Vector3(155, 0.25, 39.0), Vector3(-155, 0.25, 39.0)],
        [Vector3(-39.0, 0.25, 155), Vector3(-39.0, 0.25, -155), Vector3(-39.0, 0.25, -155), Vector3(-39.0, 0.25, 155)]
    ]
    var spawn_positions := [
        Vector3(-145, 0.25, -5.0),
        Vector3(145, 0.25, 39.0),
        Vector3(5.0, 0.25, -145),
        Vector3(-39.0, 0.25, 145)
    ]
    for index in range(spawn_positions.size()):
        var traffic_car = TRAFFIC_SCRIPT.new()
        traffic_car.route.assign(road_lanes[index])
        traffic_car.traffic_signal = traffic_signal
        traffic_car.travels_horizontal = index == 0 or index == 2
        traffic_car.position = spawn_positions[index]
        traffic_car.cruise_speed = 8.0 + float(index) * 1.5
        add_child(traffic_car)

func _spawn_pedestrians() -> void:
    var sidewalk_routes := [
        [Vector3(-120, 0.35, -8.3), Vector3(-80, 0.35, -8.3), Vector3(-80, 0.35, -8.3), Vector3(-120, 0.35, -8.3)],
        [Vector3(8.3, 0.35, -120), Vector3(8.3, 0.35, -80), Vector3(8.3, 0.35, -80), Vector3(8.3, 0.35, -120)],
        [Vector3(80, 0.35, 8.3), Vector3(120, 0.35, 8.3), Vector3(120, 0.35, 8.3), Vector3(80, 0.35, 8.3)],
        [Vector3(-8.3, 0.35, 80), Vector3(-8.3, 0.35, 120), Vector3(-8.3, 0.35, 120), Vector3(-8.3, 0.35, 80)],
        [Vector3(-42, 0.35, -8.3), Vector3(-12, 0.35, -8.3), Vector3(-12, 0.35, -8.3), Vector3(-42, 0.35, -8.3)],
        [Vector3(8.3, 0.35, 42), Vector3(8.3, 0.35, 12), Vector3(8.3, 0.35, 12), Vector3(8.3, 0.35, 42)]
    ]
    for index in range(sidewalk_routes.size()):
        var pedestrian = PEDESTRIAN_SCRIPT.new()
        pedestrian.route.assign(sidewalk_routes[index])
        pedestrian.position = sidewalk_routes[index][0]
        pedestrian.walk_speed = 1.5 + float(index % 3) * 0.25
        add_child(pedestrian)

func _create_mission() -> void:
    mission_marker = MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = 1.5
    mesh.bottom_radius = 1.5
    mesh.height = 0.2
    mission_marker.mesh = mesh
    mission_marker.position = Vector3(0, 0.25, -102)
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
    panel.color = Color(0.025, 0.04, 0.06, 0.82)
    panel.position = Vector2(20, 20)
    panel.size = Vector2(330, 132)
    layer.add_child(panel)

    hud_label = Label.new()
    hud_label.position = Vector2(36, 30)
    hud_label.add_theme_font_size_override("font_size", 17)
    hud_label.add_theme_color_override("font_color", Color(0.9, 0.94, 1))
    layer.add_child(hud_label)

    mission_label = Label.new()
    mission_label.position = Vector2(36, 91)
    mission_label.add_theme_font_size_override("font_size", 15)
    mission_label.add_theme_color_override("font_color", Color(1, 0.78, 0.2))
    layer.add_child(mission_label)

    district_label = Label.new()
    district_label.position = Vector2(36, 112)
    district_label.add_theme_font_size_override("font_size", 13)
    district_label.add_theme_color_override("font_color", Color(0.48, 0.82, 0.9))
    layer.add_child(district_label)

    minimap = MiniMap.new()
    minimap.custom_minimum_size = Vector2(170, 170)
    minimap.size = Vector2(170, 170)
    minimap.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    minimap.position = Vector2(-190, 20)
    minimap.target = player
    minimap.marker_position = mission_marker.position
    layer.add_child(minimap)

    var controls := Label.new()
    controls.text = "WASD Move / Drive   SHIFT Sprint   E Enter / Exit   SPACE Jump / Brake   ESC Cursor"
    controls.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    controls.position = Vector2(22, -34)
    controls.add_theme_font_size_override("font_size", 13)
    controls.add_theme_color_override("font_color", Color(0.92, 0.94, 0.98))
    layer.add_child(controls)

func _process(delta: float) -> void:
    if not is_instance_valid(player):
        return
    if is_instance_valid(mission_marker):
        mission_marker.rotate_y(delta * 0.8)
    var driving := player.is_driving()
    hud_label.text = "OPEN WORLD  /  PORT CITY\n%s\nPosition: %d, %d" % ["DRIVING" if driving else "ON FOOT", int(player.global_position.x), int(player.global_position.z)]
    district_label.text = "DISTRICT: " + _district_for(player.global_position)
    if mission_complete:
        mission_label.text = "MISSION COMPLETE  -  Nice driving!"
    else:
        var distance := player.global_position.distance_to(mission_marker.global_position)
        mission_label.text = "MISSION: Reach GOLD marker  (%dm)" % int(distance)
        if distance < 4.0:
            mission_complete = true
            mission_marker.visible = false

func _static_box(label: String, box_size: Vector3, pos: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = label
    body.position = pos
    var mesh_node := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = box_size
    mesh_node.mesh = box
    if label == "Building":
        var weathered_material := ShaderMaterial.new()
        weathered_material.shader = WEATHERED_SHADER
        weathered_material.set_shader_parameter("base_tint", color)
        weathered_material.set_shader_parameter("weather_tint", color.darkened(0.42))
        weathered_material.set_shader_parameter("weather_strength", 0.2)
        mesh_node.material_override = weathered_material
    else:
        mesh_node.material_override = _material(color)
    body.add_child(mesh_node)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = box_size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

func _visual_box(box_size: Vector3, pos: Vector3, color: Color, parent: Node) -> void:
    var mesh_node := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = box_size
    mesh_node.mesh = box
    mesh_node.position = pos
    mesh_node.material_override = _material(color)
    if parent == null:
        add_child(mesh_node)
    else:
        parent.add_child(mesh_node)

func _material(color: Color, metallic := 0.0) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.metallic = metallic
    return material
